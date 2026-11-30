#!/usr/bin/env python3
"""Fetch art assets from OpenGameArt.org into Assets/_download/.

For every submission we:
  1. download every attached file into  <slug>/raw/
  2. record title / author / licenses / source url in <slug>/source.json
  3. write a human readable <slug>/ATTRIBUTION.md
  4. extract archives (zip / tar / 7z) into <slug>/extracted/

A combined index is written to Assets/_download/MANIFEST.json.
"""

from __future__ import annotations

import argparse
import html
import json
import re
import shutil
import socket
import subprocess
import sys
import threading
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path

ROOT = Path(os.environ.get("ART_SOURCE_ROOT", Path(__file__).resolve().parents[1]))  # art-source
UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) opengameart-fetcher/1.0"
STALL_TIMEOUT = 30  # seconds without progress before we reconnect

# The OGA origin accepts connections and then stalls on reads often enough that
# every socket needs a ceiling; otherwise a transfer can block indefinitely.
socket.setdefaulttimeout(45)

# Force direct connections.
#
# urllib honours http_proxy / https_proxy *environment variables* only, and on
# Windows it does not read the registry proxy settings, so a client like Karing
# running in system-proxy mode is bypassed anyway - but that is implicit and
# would silently flip if the variable were ever set, or if the client were
# switched to TUN mode. Pinning an empty ProxyHandler makes the choice explicit
# and immune to both. Pass --use-proxy to opt back into the environment.
_OPENER_DIRECT = urllib.request.build_opener(urllib.request.ProxyHandler({}))
_OPENER_ENV = urllib.request.build_opener(urllib.request.ProxyHandler())

USE_PROXY = False


def _opener() -> urllib.request.OpenerDirector:
    return _OPENER_ENV if USE_PROXY else _OPENER_DIRECT

# Slugs to fetch. These are the URL path segments after /content/, and the
# local folder name under Assets/_download/ is the slug verbatim, so a folder
# always maps back to its page on the site.
#
# Use `list_search.py` to see what a search page offers, then extend this list.
TARGETS = [
    "a-platformer-in-the-forest",
    "zelda-like-tilesets-and-sprites",
    "dungeon-crawl-32x32-tiles",
    "tiny-16-basic",
    "700-rpg-icons",
    "dawnlike-16x16-universal-rogue-like-tileset-v181",
]

# Per-file and per-submission ceilings. Anything bigger is skipped and reported
# rather than pulled down, so a stray multi-hundred-MB archive (e.g. the LPC
# Tile Atlas) cannot quietly fill the disk.
MAX_FILE_MB = 100
MAX_PACK_MB = 500
MAX_FILE_BYTES = MAX_FILE_MB * 1024 * 1024
MAX_PACK_BYTES = MAX_PACK_MB * 1024 * 1024


def _sync_limits(args) -> None:  # noqa: ANN001
    global MAX_FILE_BYTES, MAX_PACK_BYTES
    MAX_FILE_BYTES = args.max_file_mb * 1024 * 1024
    MAX_PACK_BYTES = args.max_pack_mb * 1024 * 1024

# The origin throttles each connection to ~12-16 KB/s here but scales almost
# linearly with concurrency, so anything reasonably large is fetched in
# parallel ranged chunks. Small files stay on a single connection because the
# extra round-trips would cost more than they save.
PARALLEL_MIN_BYTES = 1 * 1024 * 1024
PARALLEL_WORKERS = 8
# Chunk sizing is clamped so a small-but-not-tiny file still spreads across
# all workers (throughput tracks connection count, not chunk count), while a
# huge file keeps parts small enough to resume cheaply after an interruption.
PARALLEL_CHUNK_MIN = 256 * 1024
PARALLEL_CHUNK_MAX = 8 * 1024 * 1024


def get(url: str, attempts: int = 6) -> str:
    """Fetch a page, retrying through the origin's stalled/timed-out reads."""
    last: Exception | None = None
    for attempt in range(1, attempts + 1):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with _opener().open(req, timeout=60) as resp:
                return resp.read().decode("utf-8", "replace")
        except Exception as exc:  # noqa: BLE001
            last = exc
            print(f"  . page retry {attempt}/{attempts}: {exc}")
            time.sleep(min(2 ** attempt, 12))
    raise last if last else RuntimeError("fetch failed")


def download(url: str, dest: Path, attempts: int = 8) -> int:
    """Download with HTTP Range resume and stall detection.

    The OGA origin regularly stalls mid-transfer on larger archives, so a plain
    urlopen() read can block forever. We resume from the bytes already on disk
    and give up on a connection that produces nothing for STALL_TIMEOUT seconds.
    """
    for attempt in range(1, attempts + 1):
        have = dest.stat().st_size if dest.exists() else 0
        headers = {"User-Agent": UA}
        if have:
            headers["Range"] = f"bytes={have}-"
        try:
            req = urllib.request.Request(url, headers=headers)
            with _opener().open(req, timeout=60) as resp:
                mode = "ab" if (have and resp.status == 206) else "wb"
                if mode == "wb":
                    have = 0
                with open(dest, mode) as fh:
                    last = time.monotonic()
                    while True:
                        chunk = resp.read(1 << 14)
                        if not chunk:
                            break
                        fh.write(chunk)
                        have += len(chunk)
                        if time.monotonic() - last > STALL_TIMEOUT:
                            raise TimeoutError(
                                f"no data for {STALL_TIMEOUT}s at {have} bytes"
                            )
                        last = time.monotonic()
            total = dest.stat().st_size
            print(f"  . {dest.name}: {total/1024:.1f} KB (attempt {attempt})")
            return total
        except Exception as exc:  # noqa: BLE001
            now = dest.stat().st_size if dest.exists() else 0
            print(
                f"  ! {dest.name} interrupted at {now/1024:.1f} KB "
                f"(attempt {attempt}/{attempts}): {exc}"
            )
            if attempt == attempts:
                raise
            time.sleep(min(2 ** attempt, 15))
    raise RuntimeError("unreachable")


def _head_size(url: str, out: list) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": UA}, method="HEAD")
    with _opener().open(req, timeout=30) as resp:
        out.append(int(resp.headers.get("Content-Length", 0)) or None)


def remote_size(url: str) -> int | None:
    """Expected byte count via HEAD, or None when the server won't say.

    The origin sometimes accepts the connection and then never answers, which
    a plain urlopen(timeout=...) does not reliably interrupt, so the request
    runs on a daemon thread under a hard wall-clock deadline.
    """
    box: list = []
    t = threading.Thread(target=_head_size, args=(url, box), daemon=True)
    t.start()
    t.join(25)
    if t.is_alive():
        return None
    return box[0] if box else None


def _fetch_range(
    url: str,
    dest: Path,
    start: int,
    end: int,
    attempts: int,
    label: str,
) -> int:
    """Download bytes [start, end] into dest, resuming from whatever landed.

    Each chunk is an independent, restartable unit, which matters because the
    origin throttles hard per connection and drops transfers without warning.
    """
    want = end - start + 1
    for attempt in range(1, attempts + 1):
        have = dest.stat().st_size if dest.exists() else 0
        if have >= want:
            return have
        headers = {"User-Agent": UA, "Range": f"bytes={start + have}-{end}"}
        try:
            with _opener().open(
                urllib.request.Request(url, headers=headers), timeout=60
            ) as resp:
                with open(dest, "ab") as fh:
                    last = time.monotonic()
                    while True:
                        chunk = resp.read(1 << 14)
                        if not chunk:
                            break
                        fh.write(chunk)
                        have += len(chunk)
                        if time.monotonic() - last > STALL_TIMEOUT:
                            raise TimeoutError(f"stalled at {have}/{want}")
                        last = time.monotonic()
            return dest.stat().st_size
        except Exception as exc:  # noqa: BLE001
            if attempt == attempts:
                raise
            print(
                f"      {label}: {have}/{want} bytes, retry "
                f"{attempt}/{attempts} ({exc})"
            )
            time.sleep(min(2 ** attempt, 10))
    raise RuntimeError("unreachable")


def download_parallel(
    url: str,
    dest: Path,
    size: int,
    workers: int = 8,
) -> int:
    """Fetch `size` bytes using several ranged connections at once.

    Measured on this host: a single connection to the OGA origin sustains only
    ~12-16 KB/s regardless of what is being fetched, and throughput scales
    almost linearly with concurrency (4 conns ~47 KB/s, 8 conns ~96 KB/s). So
    the fix is more connections, not a longer timeout.

    Chunks land in `dest.parts/` so an interrupted run resumes instead of
    starting over, and the parts are merged into `dest` only once every chunk
    is complete.
    """
    if size <= PARALLEL_MIN_BYTES or workers < 2:
        return download(url, dest)

    parts_dir = dest.parent / f"{dest.name}.parts"
    parts_dir.mkdir(parents=True, exist_ok=True)

    # Spread the file over as many connections as we have workers, clamped so
    # per-request overhead stays irrelevant and parts stay resumable.
    ideal = -(-size // workers)
    chunk = max(PARALLEL_CHUNK_MIN, min(PARALLEL_CHUNK_MAX, ideal))
    ranges = [
        (i, start, min(start + chunk, size) - 1)
        for i, start in enumerate(range(0, size, chunk))
    ]
    t0 = time.monotonic()

    def task(item: tuple[int, int, int]) -> tuple[int, Path]:
        i, start, end = item
        part = parts_dir / f"part{i:04d}"
        _fetch_range(url, part, start, end, attempts=8, label=f"chunk {i}")
        return i, part

    print(f"  {dest.name}: {len(ranges)} chunks x ~{chunk//1024} KB "
          f"on {workers} connections")
    with ThreadPoolExecutor(max_workers=workers) as ex:
        done = list(ex.map(task, ranges))

    # Only merge once every part is present at full length.
    for i, start, end in ranges:
        part = parts_dir / f"part{i:04d}"
        want = end - start + 1
        if not part.exists() or part.stat().st_size != want:
            raise RuntimeError(f"chunk {i} incomplete: {part}")

    tmp = dest.with_suffix(dest.suffix + ".assembling")
    with open(tmp, "wb") as out:
        for i, _, _ in ranges:
            with open(parts_dir / f"part{i:04d}", "rb") as fh:
                while True:
                    block = fh.read(1 << 20)
                    if not block:
                        break
                    out.write(block)
    if tmp.stat().st_size != size:
        raise RuntimeError(
            f"assembled size mismatch: {tmp.stat().st_size} != {size}"
        )
    tmp.replace(dest)
    shutil.rmtree(parts_dir, ignore_errors=True)
    dt = time.monotonic() - t0
    print(f"  {dest.name}: {size/1024/1024:.2f} MB in {dt:.1f}s "
          f"= {size/1024/max(dt, 0.01):.0f} KB/s")
    return size


def is_complete(url: str, dest: Path) -> bool:
    if not dest.exists() or dest.stat().st_size == 0:
        return False
    expected = remote_size(url)
    if expected is None:
        return True  # cannot verify, assume the cached copy is fine
    return dest.stat().st_size == expected


def parse(page: str) -> dict:
    title = re.search(r"<title>([^<]+?)\s*\|\s*OpenGameArt", page)
    licenses = sorted(
        set(re.findall(r"license-name'>([^<]+)<", page))
    )
    files = []
    for m in re.finditer(
        r'<a href="(https://opengameart\.org/sites/default/files/[^"]+)"[^>]*download="([^"]+)"',
        page,
    ):
        files.append({"url": html.unescape(m.group(1)), "name": html.unescape(m.group(2))})

    # OGA renders the submitter as:
    # <div class="field field-name-author-submitter ..."><span class='username'><a ...>Buch</a>
    author = "unknown"
    m = re.search(
        r'field-name-author-submitter.{0,300}?class=[\'"]username[\'"].{0,200}?<a[^>]*>(.*?)</a>',
        page, re.S,
    )
    if m:
        author = html.unescape(re.sub(r"<[^>]+>", "", m.group(1))).strip()

    submitted = ""
    m = re.search(
        r'field-name-post-date.{0,300}?>(\d{4}-\d{2}-\d{2})<', page, re.S
    )
    if m:
        submitted = m.group(1)

    # The uploader's own attribution wording - must survive into our credits.
    notice = ""
    m = re.search(
        r'field-name-field-copyright-notice.{0,400}?field-item[^>]*>(.*?)</div>',
        page, re.S,
    )
    if m:
        notice = html.unescape(
            re.sub(r"<[^>]+>", " ", m.group(1))
        ).replace("\xa0", " ")
        notice = re.sub(r"\s+", " ", notice).strip()

    # Page taxonomy: art type + tags let every downloaded file be identified
    # before any vision pass, and drive tag-based search later.
    art_type = ""
    m = re.search(
        r'field-name-field-art-type.{0,400}?property="rdfs:label skos:prefLabel"[^>]*>(.*?)</a>',
        page, re.S,
    )
    if m:
        art_type = html.unescape(re.sub(r"<[^>]+>", "", m.group(1))).strip()

    tags = sorted({
        html.unescape(re.sub(r"<[^>]+>", "", tag)).strip()
        for tag in re.findall(r'field_art_tags_tid=[^"]*"[^>]*>(.*?)</a>', page, re.S)
        if tag.strip()
    })

    return {
        "title": html.unescape(title.group(1)) if title else "",
        "author": author,
        "licenses": licenses,
        "submitted": submitted,
        "copyright_notice": notice,
        "source_url": "https://opengameart.org/content/PLACEHOLDER",
        "files": files,
        "art_type": art_type,
        "tags": tags,
    }


ARCHIVE_SUFFIXES = (".zip", ".7z", ".tar", ".gz", ".tgz", ".rar")


def extract(raw_dir: Path, out_dir: Path) -> list[str]:
    out_dir.mkdir(parents=True, exist_ok=True)
    extracted = []
    for f in sorted(raw_dir.iterdir()):
        if f.suffix.lower() not in ARCHIVE_SUFFIXES:
            continue
        target = out_dir / f.stem
        marker = target / ".extracted"
        if marker.exists():
            print(f"  = {f.name} (already extracted)")
            extracted.append(target.name)
            continue
        target.mkdir(parents=True, exist_ok=True)
        # bsdtar handles zip/tar/gz, but its 7z reader has no LZMA codec, so
        # 7z always goes through py7zr when available.
        try:
            if f.suffix.lower() == ".7z":
                _extract_7z(f, target)
            else:
                subprocess.run(
                    ["tar", "-xf", str(f), "-C", str(target)],
                    check=True, capture_output=True, timeout=600,
                )
            marker.write_text("ok", encoding="utf-8")
            count = sum(1 for q in target.rglob("*") if q.is_file())
            print(f"  + {f.name} -> {target.name}/ ({count} files)")
            extracted.append(target.name)
        except Exception as exc:  # noqa: BLE001
            print(f"    ! extract failed for {f.name}: {exc}")
    return extracted


def _extract_7z(archive: Path, target: Path) -> None:
    """Extract a .7z with py7zr (Windows tar.exe cannot read LZMA 7z)."""
    import py7zr  # imported lazily; only needed when a .7z shows up

    with py7zr.SevenZipFile(archive, "r") as z:
        z.extractall(path=target)


ATTR_TEMPLATE = """# {title}

- **Source**: {source_url}
- **Author**: {author}
- **Submitted**: {submitted}
- **License**: {licenses}

## Attribution requirement

{attribution}

## Author's own notice

{copyright_notice}

## Files

{files}

## Skipped for size

{skipped}

## Local layout

```
raw/        original downloads, unmodified
extracted/  archives expanded, ready to be split into Assets/<category>/
```
"""


def attribution_note(licenses: list[str]) -> str:
    joined = ", ".join(licenses)
    if "CC0" in licenses:
        return (
            "**CC0 / public domain** - no attribution required, no restrictions on use. "
            "This is the safest option for the project."
        )
    notes = [f"Creative Commons / OGA terms apply: {joined}."]
    if any(l.startswith("CC-BY") or l.startswith("OGA-BY") for l in licenses):
        notes.append(
            "- **Must credit** the author in the game credits / an ATTRIBUTIONS screen "
            "and keep the notice on redistribution of the raw files."
        )
    if any("SA" in l for l in licenses):
        notes.append(
            "- **ShareAlike**: derivative art must stay under the same licence. "
            "Editing the PNG pixels makes it a derivative - keep the licence header."
        )
    if any(l.startswith("GPL") for l in licenses):
        notes.append(
            "- **GPL**: strong copyleft, avoid for asset pipelines that may be shipped "
            "separately. Prefer a CC/CC0 alternative."
        )
    return "\n".join(notes)


def main() -> int:
    global USE_PROXY

    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--use-proxy", action="store_true",
        help="route through http(s)_proxy / all_proxy environment variables "
             "instead of connecting directly (default: always direct)",
    )
    ap.add_argument("--workers", type=int, default=PARALLEL_WORKERS,
                    help=f"parallel ranged connections (default {PARALLEL_WORKERS})")
    ap.add_argument("--max-file-mb", type=int, default=MAX_FILE_MB,
                    help=f"skip files larger than this (default {MAX_FILE_MB})")
    ap.add_argument("--max-pack-mb", type=int, default=MAX_PACK_MB,
                    help=f"skip beyond this much per submission "
                         f"(default {MAX_PACK_MB})")
    args = ap.parse_args()

    USE_PROXY = args.use_proxy
    _sync_limits(args)
    print(f"network: {'via proxy env' if USE_PROXY else 'direct (proxy bypassed)'}"
          f", {args.workers} parallel connections, "
          f"limits {args.max_file_mb} MB/file + {args.max_pack_mb} MB/pack")

    ROOT.mkdir(parents=True, exist_ok=True)
    manifest = []

    for slug in TARGETS:
        page_url = f"https://opengameart.org/content/{slug}"
        print(f"[{slug}] fetching page ...")
        try:
            meta = parse(get(page_url))
        except Exception as exc:  # noqa: BLE001
            print(f"  ! page failed: {exc}")
            continue

        meta["source_url"] = page_url
        meta["slug"] = slug
        if not meta["files"]:
            print("  ! no downloadable files found, skipping")
            continue

        base = ROOT / slug
        raw = base / "raw"
        raw.mkdir(parents=True, exist_ok=True)

        saved, skipped = [], []
        pack_bytes = 0
        for f in meta["files"]:
            name = Path(f["name"]).name
            dest = raw / name

            if is_complete(f["url"], dest):
                print(f"  = {name} (cached)")
                saved.append(name)
                pack_bytes += dest.stat().st_size
                continue

            # Size gate before pulling anything down. remote_size() already
            # caches nothing, but this is one HEAD per uncached file, which the
            # download path would otherwise do implicitly.
            size = remote_size(f["url"])
            if size and size > MAX_FILE_BYTES:
                skipped.append({"name": name, "reason": "file too large",
                                "bytes": size})
                print(f"  ~ SKIP {name}  ({size/1024/1024:.1f} MB > "
                      f"{MAX_FILE_MB} MB limit)")
                continue
            if size and pack_bytes + size > MAX_PACK_BYTES:
                skipped.append({"name": name, "reason": "pack quota exceeded",
                                "bytes": size})
                print(f"  ~ SKIP {name}  (would exceed {MAX_PACK_MB} MB "
                      f"pack limit)")
                continue

            try:
                if size and size >= PARALLEL_MIN_BYTES:
                    got = download_parallel(
                        f["url"], dest, size, workers=args.workers
                    )
                else:
                    got = download(f["url"], dest)
                print(f"  + {name}  ({got/1024:.1f} KB)")
                saved.append(name)
                pack_bytes += got
            except Exception as exc:  # noqa: BLE001
                print(f"  ! {name} failed: {exc}")
                # A half-written file must not be mistaken for a complete one
                # on the next run; is_complete() checks the size, but dropping
                # the leftovers keeps the cache honest.
                if dest.exists() and not is_complete(f["url"], dest):
                    dest.unlink(missing_ok=True)
        meta["local_files"] = saved
        meta["skipped_files"] = skipped
        if skipped:
            print(f"  ({len(skipped)} file(s) skipped for size)")

        extracted = extract(raw, base / "extracted")
        meta["extracted_dirs"] = extracted

        (base / "source.json").write_text(
            json.dumps(meta, indent=2, ensure_ascii=False), encoding="utf-8"
        )
        (base / "ATTRIBUTION.md").write_text(
            ATTR_TEMPLATE.format(
                title=meta["title"],
                source_url=meta["source_url"],
                author=meta["author"],
                submitted=meta["submitted"] or "unknown",
                licenses=", ".join(meta["licenses"]) or "unspecified",
                attribution=attribution_note(meta["licenses"]),
                copyright_notice=(
                    meta.get("copyright_notice")
                    or "_none stated on the submission page_"
                ),
                files="\n".join(f"- `{n}`" for n in saved) or "- (none)",
                skipped=(
                    "\n".join(
                        f"- `{s['name']}` — {s['reason']}"
                        + (f" ({s['bytes']/1024/1024:.1f} MB)"
                           if s.get("bytes") else "")
                        for s in skipped
                    )
                    if skipped
                    else "_none - everything downloaded_"
                ),
            ),
            encoding="utf-8",
        )
        manifest.append(meta)

    (ROOT / "MANIFEST.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8"
    )

    total_skipped = [
        (m["slug"], s) for m in manifest for s in m.get("skipped_files", [])
    ]
    print(f"\nDONE: {len(manifest)}/{len(TARGETS)} submissions -> {ROOT}")
    if total_skipped:
        print(f"\n{len(total_skipped)} file(s) SKIPPED for size "
              f"(limits: {MAX_FILE_MB} MB/file, {MAX_PACK_MB} MB/pack):")
        for slug, s in total_skipped:
            mb = f"{s['bytes']/1024/1024:.1f} MB" if s.get("bytes") else "?"
            print(f"  {slug}/{s['name']}  {s['reason']}  ({mb})")
        print("  raise MAX_FILE_MB / MAX_PACK_MB in fetch_oga.py to include them")
    else:
        print("no files skipped")
    return 0


if __name__ == "__main__":
    sys.exit(main())