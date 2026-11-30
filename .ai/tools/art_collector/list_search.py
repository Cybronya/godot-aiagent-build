"""List every art entry on an OpenGameArt search page.

Used to confirm how many detail pages a search result exposes and to collect
slugs for bulk downloading. Slugs are the URL path segment after /content/,
which is exactly what we use as the local folder name.
"""

from __future__ import annotations

import html
import re
import sys
import urllib.parse
import urllib.request

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) opengameart-fetcher/1.0"

BASE = "https://opengameart.org"
DEFAULT_QUERY = {
    "keys": "",
    "title": "",
    "field_art_tags_tid_op": "or",
    "field_art_tags_tid": "",
    "name": "",
    "field_art_type_tid[]": "9",  # 2D Art
    "sort_by": "count",
    "sort_order": "DESC",
    "items_per_page": "24",
    "Collection": "",
}

ITEM_RE = re.compile(
    r'<span class=[\'"]art-preview-title[\'"]>\s*<a href="([^"]+)"[^>]*>(.*?)</a>',
    re.S,
)
COUNT_RE = re.compile(r"Displaying\s+([\d,]+)\s*-\s*([\d,]+)\s*of\s*([\d,]+)")


def get(url: str, attempts: int = 5) -> str:
    import time

    last = None
    for i in range(attempts):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read().decode("utf-8", "replace")
        except Exception as exc:  # noqa: BLE001
            last = exc
            print(f"  retry {i + 1}/{attempts}: {exc}", file=sys.stderr)
            time.sleep(2 + 2 * i)
    raise last  # type: ignore[misc]


def main() -> int:
    pages = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    per_page = int(sys.argv[2]) if len(sys.argv) > 2 else 24

    total = 0
    seen: set[str] = set()
    for page in range(pages):
        q = dict(DEFAULT_QUERY, items_per_page=str(per_page), page=str(page))
        url = f"{BASE}/art-search-advanced?" + urllib.parse.urlencode(q)
        body = get(url)

        m = COUNT_RE.search(body)
        if m and page == 0:
            print(
                f"search reports: {m.group(1)}-{m.group(2)} of {m.group(3)} results"
            )

        items = ITEM_RE.findall(body)
        print(f"\n--- page {page} ({len(items)} entries) ---")
        for href, title in items:
            slug = href.rstrip("/").split("/")[-1]
            if slug in seen:
                continue
            seen.add(slug)
            total += 1
            title = html.unescape(re.sub(r"<[^>]+>", "", title)).strip()
            print(f"{total:3}. /{slug:58} {title}")

    print(f"\ncollected {total} unique slugs over {pages} page(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())