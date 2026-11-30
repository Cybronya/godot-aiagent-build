"""Build a download ledger so nothing gets silently skipped.

`fetch_oga.py` works from a hardcoded TARGETS list, and MANIFEST.json only
records what finished. Anything that failed or was never attempted therefore
vanishes between runs. This tool walks the search pages in their natural
order, writes every slug it finds into catalog.json with an explicit status,
and cross-references what is already on disk so the next run has a definite
"what is left" answer instead of a guess.
"""

from __future__ import annotations

import argparse
import html
import json
import re
import sys
import time
import urllib.parse
import urllib.request
import os
from pathlib import Path

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) opengameart-fetcher/1.0"
BASE = "https://opengameart.org"
ROOT = Path(os.environ.get("ART_SOURCE_ROOT", Path(__file__).resolve().parents[1]))  # art-source

ART_TYPES = {
    "9": "2D Art",
    "10": "3D Art",
    "7273": "Concept Art",
    "14": "Texture",
    "12": "Music",
    "13": "Sound Effect",
    "11": "Document",
}
SORT = {"count": "Favorites", "created": "Post date", "score": "Relevance"}

ITEM_RE = re.compile(
    r'<span class=[\'"]art-preview-title[\'"]>\s*<a href="([^"]+)"[^>]*>(.*?)</a>',
    re.S,
)
COUNT_RE = re.compile(r"Displaying\s+([\d,]+)\s*-\s*([\d,]+)\s*of\s*([\d,]+)")
LASTPAGE_RE = re.compile(r'class="pager-last last"><a[^>]*page=(\d+)"')


def get(url: str, attempts: int = 5) -> str:
    last = None
    for i in range(attempts):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read().decode("utf-8", "replace")
        except Exception as exc:  # noqa: BLE001
            last = exc
            print(f"  retry {i+1}/{attempts}: {exc}", file=sys.stderr)
            time.sleep(2 + 2 * i)
    raise last  # type: ignore[misc]


def search_url(page: int, per_page: int, art_type: str, sort: str, query: str) -> str:
    q = {
        "keys": query,
        "title": "",
        "field_art_tags_tid_op": "or",
        "field_art_tags_tid": "",
        "name": "",
        "field_art_type_tid[]": art_type,
        "sort_by": sort,
        "sort_order": "DESC",
        "items_per_page": str(per_page),
        "Collection": "",
        "page": str(page),
    }
    return f"{BASE}/art-search-advanced?" + urllib.parse.urlencode(q)


def on_disk(slug: str) -> dict:
    """What we already have for this slug, judged by file sizes not existence."""
    base = ROOT / slug
    raw = base / "raw"
    if not raw.exists():
        return {"downloaded": False, "files": 0, "complete": False}
    files = [p for p in raw.iterdir() if p.is_file()]
    return {
        "downloaded": bool(files),
        "files": len(files),
        "bytes": sum(p.stat().st_size for p in files),
        "complete": (base / "source.json").exists(),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--pages", type=int, default=1, help="search pages to walk")
    ap.add_argument("--per-page", type=int, default=24)
    ap.add_argument("--art-type", default="9", choices=sorted(ART_TYPES))
    ap.add_argument("--sort", default="count", choices=sorted(SORT))
    ap.add_argument("--query", default="", help="free-text search term")
    ap.add_argument(
        "--refresh", action="store_true",
        help="re-read the pages instead of reusing the cached body",
    )
    args = ap.parse_args()

    cache = ROOT / "_tools" / ".search_cache.json"
    cached = {}
    if cache.exists() and not args.refresh:
        try:
            cached = json.loads(cache.read_text(encoding="utf-8"))
        except Exception:  # noqa: BLE001
            cached = {}

    entries: list[dict] = []
    seen: set[str] = set()
    total_hits = None

    for page in range(args.pages):
        key = search_url(page, args.per_page, args.art_type, args.sort, args.query)
        body = cached.get(key)
        if body is None:
            print(f"  fetching page {page} ...", file=sys.stderr)
            body = get(key)
            cached[key] = body
        if total_hits is None:
            m = COUNT_RE.search(body)
            if m:
                total_hits = int(m.group(3).replace(",", ""))
        for href, title in ITEM_RE.findall(body):
            slug = href.rstrip("/").split("/")[-1]
            if slug in seen:
                continue
            seen.add(slug)
            entries.append(
                {
                    "order": len(entries) + 1,
                    "slug": slug,
                    "title": html.unescape(re.sub(r"<[^>]+>", "", title)).strip(),
                    "source_url": f"{BASE}/content/{slug}",
                }
            )

    cache.parent.mkdir(parents=True, exist_ok=True)
    cache.write_text(json.dumps(cached, ensure_ascii=False), encoding="utf-8")

    # Cross-reference with disk and with the in-flight manifest.
    manifest_path = ROOT / "MANIFEST.json"
    manifest = {}
    if manifest_path.exists():
        for m in json.loads(manifest_path.read_text(encoding="utf-8")):
            manifest[m["slug"]] = m

    for e in entries:
        disk = on_disk(e["slug"])
        meta = manifest.get(e["slug"], {})
        e["files_downloaded"] = disk["files"]
        e["bytes_on_disk"] = disk.get("bytes", 0)
        e["licenses"] = meta.get("licenses", [])
        e["author"] = meta.get("author", "")
        if meta:
            e["status"] = "done"
        elif disk["downloaded"]:
            e["status"] = "partial"
        else:
            e["status"] = "pending"

    catalog = {
        "query": {
            "art_type": args.art_type,
            "art_type_label": ART_TYPES[args.art_type],
            "sort": args.sort,
            "sort_label": SORT[args.sort],
            "query": args.query,
            "pages_walked": args.pages,
            "per_page": args.per_page,
        },
        "search_total_reported_by_site": total_hits,
        "entries_found": len(entries),
        "counts": {
            s: sum(1 for e in entries if e["status"] == s)
            for s in ("done", "partial", "pending")
        },
        "entries": entries,
    }
    (ROOT / "catalog.json").write_text(
        json.dumps(catalog, indent=2, ensure_ascii=False), encoding="utf-8"
    )

    print(f"art type : {ART_TYPES[args.art_type]}   sort: {SORT[args.sort]}")
    if total_hits:
        print(f"site reports {total_hits} matching submissions in total")
    print(f"walked {args.pages} page(s), recorded {len(entries)} unique slugs\n")
    w = max((len(e["slug"]) for e in entries), default=10)
    for e in entries:
        mark = {"done": "DONE", "partial": "PART", "pending": "....."}[e["status"]]
        lic = ",".join(e["licenses"]) or "-"
        print(f"{mark}  {e['order']:>3}. {e['slug']:<{w}}  {lic:<28} {e['title'][:38]}")
    c = catalog["counts"]
    print(
        f"\ndone={c['done']} partial={c['partial']} pending={c['pending']}"
        f"  -> catalog.json"
    )
    print("next step: feed the pending slugs to fetch_oga.py TARGETS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())