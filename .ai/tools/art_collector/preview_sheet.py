#!/usr/bin/env python3
"""Render a labelled contact sheet so you can pick the right row/column.

Slicing a sheet blind is how you end up shipping the grass tiles as the
slime. This prints one labelled band per row (first N columns) so the row you
want is obvious, and writes a scaled preview you can open in any image viewer.

    python preview_sheet.py ../a-platformer-in-the-forest/raw/characters.png \
        --cell 16 --cols 6 --scale 4 --out preview.png
"""

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageDraw


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("--cell", type=int, default=16)
    ap.add_argument("--cols", type=int, default=6, help="columns to show per row")
    ap.add_argument("--rows", type=int, help="limit number of rows shown")
    ap.add_argument("--scale", type=int, default=4)
    ap.add_argument("--out", default="preview.png")
    args = ap.parse_args()

    src = Image.open(args.sheet).convert("RGBA")
    cols = src.width // args.cell
    rows = src.height // args.cell
    show_c = min(args.cols, cols)
    show_r = min(args.rows or rows, rows)

    band = args.cell + 10  # sprite cell + label strip
    canvas = Image.new(
        "RGBA", (show_c * args.cell, show_r * band), (25, 25, 35, 255)
    )
    draw = ImageDraw.Draw(canvas)

    for r in range(show_r):
        top = r * band
        strip = src.crop(
            (0, r * args.cell, show_c * args.cell, (r + 1) * args.cell)
        )
        canvas.alpha_composite(strip, (0, top + 10))
        draw.text((2, top + 1), f"row {r}", fill=(255, 235, 0, 255))

    canvas = canvas.resize(
        (canvas.width * args.scale, canvas.height * args.scale), Image.NEAREST
    )
    dest = Path(args.out)
    dest.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(dest)

    print(f"{Path(args.sheet).name}: {cols}x{rows} cells @ {args.cell}px")
    print(f"wrote {dest} ({canvas.width}x{canvas.height}) showing "
          f"rows 0-{show_r - 1}, cols 0-{show_c - 1}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())