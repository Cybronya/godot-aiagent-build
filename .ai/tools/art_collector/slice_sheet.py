#!/usr/bin/env python3
"""Turn a downloaded sprite sheet into frames Godot can consume.

OGA sheets are plain grids; Godot wants either loose PNGs or a SpriteFrames
resource. This tool does both, plus the nearest-neighbour rescale needed when
the source grid (usually 16px) does not match the project's frame size.

Examples
--------
Slice the forest character sheet, 16px cells, keep row 0 (the knight):

    python slice_sheet.py A_PLATFORMER pack/characters.png --cell 16 --row 0 \
        --out ../../characters/player

Emit a SpriteFrames .tres matching the animations the project already declares:

    python slice_sheet.py SPRITEFRAMES pack/characters.png --cell 16 --row 3 \
        --anim idle:1-2 --anim run:15-16 --out ../../characters/player/player_frames.tres

Frame indices follow the OGA submission's own numbering. With --row they are
1-based columns inside that row; without it they are 1-based row-major across
the whole sheet.
"""

from __future__ import annotations

import argparse
import json
import re
import os
from pathlib import Path

try:
    from PIL import Image
except ImportError:
    raise SystemExit("Pillow is required: pip install pillow")

PROJECT_FRAME = 32  # the project's placeholder frames are 32x32


def detect_bands(img: Image.Image) -> list[tuple[int, int]]:
    """Find the vertical strips that actually contain sprites.

    Sheets like "A platformer in the forest" are NOT a uniform row grid: the
    horizontal stride is 32px but every character sits at its own y offset with
    a slightly different height. Slicing by a 16px row grid clips heads off, so
    we locate the real bands from fully transparent scanlines instead.
    """
    alpha = img.split()[3].load()
    w, h = img.size

    bands: list[tuple[int, int]] = []
    cursor = 0
    for y in range(h):
        if all(alpha[x, y] == 0 for x in range(w)):
            if y > cursor:
                bands.append((cursor, y - 1))
            cursor = y + 1
    if cursor < h:
        bands.append((cursor, h - 1))
    return bands


def detect_stride(img: Image.Image, band: tuple[int, int]) -> int | None:
    """Infer the horizontal cell size from the spacing between sprites.

    Sprites are not separated by transparent columns on every sheet, so we look
    at the *starts* of contiguous content runs and take the common spacing
    between them - that spacing is the horizontal cell stride.
    """
    alpha = img.split()[3].load()
    w = img.width
    y0, y1 = band

    starts: list[int] = []
    inside = False
    for x in range(w):
        occupied = any(alpha[x, y] != 0 for y in range(y0, y1 + 1))
        if occupied and not inside:
            starts.append(x)
            inside = True
        elif not occupied:
            inside = False

    if len(starts) < 3:
        return None
    deltas = [b - a for a, b in zip(starts, starts[1:]) if b - a > 3]
    if not deltas:
        return None
    common = max(set(deltas), key=deltas.count)
    # Reject jitter: the stride has to explain most of the observed spacing.
    if deltas.count(common) < len(deltas) * 0.5:
        return None
    return common


def grid(img: Image.Image, cell: int) -> tuple[int, int]:
    w, h = img.size
    if w % cell or h % cell:
        raise SystemExit(
            f"{img.size} does not divide evenly by {cell}px cells"
        )
    return w // cell, h // cell


def slice_cell(
    img: Image.Image,
    cell: int,
    col: int,
    y0: int,
    scale: int,
    resample,
    *,
    height: int | None = None,
) -> Image.Image:
    """Crop one cell: column `col` starting at source row `y0`.

    `height` overrides the cell height, which is what non-uniform sheets need -
    their characters are taller than the column stride.
    """
    h = height or cell
    tile = img.crop((col * cell, y0, (col + 1) * cell, y0 + h))
    if scale != 1:
        tile = tile.resize((tile.width * scale, tile.height * scale), resample)
    return tile


def parse_anim(spec: str) -> tuple[str, int | None, list[int]]:
    """Parse an --anim value.

    `name:5`     -> ("name", None, [5])
    `name:2-4`   -> ("name", None, [2, 3, 4])
    `name:4:1-3` -> ("name", 4,    [1, 2, 3])

    Sheets whose rows are separate characters need the explicit row, because
    there the frame numbers are column positions, not row-major indices.
    """
    parts = spec.split(":")
    if len(parts) == 2:
        name, span = parts
        row = None
    elif len(parts) == 3:
        name, row_s, span = parts
        row = int(row_s)
    else:
        raise SystemExit(
            f"bad --anim {spec!r}; expected name:frames or name:row:frames"
        )

    name, span = name.strip(), span.strip()
    if "-" in span:
        a, b = (int(x) for x in span.split("-", 1))
        if b < a:
            raise SystemExit(f"bad --anim {spec!r}: range ends before it starts")
        return name, row, list(range(a, b + 1))
    return name, row, [int(span)]


PROJECT_ROOT = Path(os.environ.get("GODOT_PROJECT_ROOT", Path(__file__).resolve().parents[3]))  # Godot project root


def res_path(p: Path) -> str:
    """Godot only understands res:// URIs, never absolute OS paths."""
    p = Path(p).resolve()
    try:
        return "res://" + p.relative_to(PROJECT_ROOT).as_posix()
    except ValueError:
        raise SystemExit(
            f"{p} is outside the Godot project ({PROJECT_ROOT}); "
            f"--out must point inside Assets/ for a .tres to be loadable"
        )


def build_spriteframes(
    path: Path,
    images: list[Path],
    anims: list[tuple[str, list[int]]],
    loop_names: set[str],
    fps: float,
) -> str:
    """Render a Godot 4 SpriteFrames .tres referencing `images` by frame index."""
    out = [
        f'[gd_resource type="SpriteFrames" load_steps={len(images) + 1} format=3]',
        "",
    ]
    for i, img in enumerate(images):
        out.append(f'[ext_resource type="Texture2D" path="{res_path(img)}" id="{i}_f"]')
    out += ["", "[resource]", "animations = ["]

    entries = []
    for name, frames in anims:
        frags = ",\n".join(
            '{"duration": 1.0,\n"texture": ExtResource("%d_f")}' % i for i in frames
        )
        loop = "true" if name in loop_names else "false"
        entries.append(
            '{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}'
            % (frags, loop, name, fps)
        )

    out.append(",\n".join(entries))
    out.append("]")
    return "\n".join(out) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["DETECT", "SLICE", "SPRITEFRAMES"])
    ap.add_argument("sheet")
    ap.add_argument("--cell", type=int, help="source cell width in px")
    ap.add_argument("--band", help="character band as TOP:HEIGHT, e.g. 41:24. "
                                   "Required for sheets that are not a uniform "
                                   "row grid (see `analyze_assets.py`).")
    ap.add_argument("--band-index", type=int,
                    help="pick a character band by its position in the "
                         "automatically detected band list (0-based)")
    ap.add_argument("--detect", action="store_true",
                    help="same as `DETECT` mode: print detected bands + stride")
    ap.add_argument("--row", type=int, help="row index to slice (SLICE mode)")
    ap.add_argument("--col", type=int, help="single column index (SLICE mode)")
    ap.add_argument("--cols", help="column range a-b or single (SLICE mode)")
    ap.add_argument("--scale", type=int, default=1,
                    help=f"integer upscale; {PROJECT_FRAME}//cell gives the project size")
    ap.add_argument("--prefix", default="frame")
    ap.add_argument("--layout", choices=["project", "flat"], default="project",
                    help="project: <anim>/<prefix>_<anim>_<NN>.png (matches this "
                         "repo's convention); flat: <prefix>_<sheetindex>.png")
    ap.add_argument("--anim", action="append", default=[],
                    help="name:first-last (SPRITEFRAMES mode), repeatable")
    ap.add_argument("--loop", default="idle,run",
                    help="comma separated animation names that loop")
    ap.add_argument("--fps", type=float, default=6.0)
    ap.add_argument("--out")
    args = ap.parse_args()

    sheet = Path(args.sheet)
    img = Image.open(sheet).convert("RGBA")

    if args.mode == "DETECT" or args.detect:
        bands = detect_bands(img)
        print(f"{sheet.name}: {img.width}x{img.height}")
        if not bands:
            print("  no sprite bands found (image may be fully transparent)")
            return 0
        print(f"{len(bands)} character band(s):")
        for i, (y0, y1) in enumerate(bands):
            stride = detect_stride(img, (y0, y1))
            clipped = "   <-- touches image edge (check for clipping)" if (
                y0 == 0 or y1 >= img.height - 1
            ) else ""
            print(
                f"  band {i}: y={y0}..{y1} (h={y1 - y0 + 1}) "
                f"stride={stride} cols={img.width // stride if stride else '?'}{clipped}"
            )
        return 0

    if not args.out:
        raise SystemExit("--out is required for SLICE/SPRITEFRAMES modes")

    bands = detect_bands(img)

    band: tuple[int, int] | None = None
    if args.band_index is not None:
        if not 0 <= args.band_index < len(bands):
            raise SystemExit(
                f"--band-index {args.band_index} out of range "
                f"(detected {len(bands)} bands); run --detect"
            )
        y0, y1 = bands[args.band_index]
        band = (y0, y1)
    elif args.band:
        top, height = (int(x) for x in args.band.split(":", 1))
        band = (top, top + height - 1)
        if band[1] >= img.height:
            raise SystemExit(
                f"--band {args.band} runs past the image height {img.height}; "
                f"the sprite is clipped in the source sheet"
            )

    if not args.cell:
        if band is not None:
            stride = detect_stride(img, band)
            if not stride:
                raise SystemExit(
                    "could not infer the horizontal cell size; pass --cell"
                )
            args.cell = stride
        else:
            raise SystemExit("--cell is required")

    cols, rows = grid(img, args.cell)
    scope = (
        f"band y={band[0]}..{band[1]}" if band else f"{rows} rows"
    )
    print(
        f"{sheet.name}: {img.width}x{img.height} -> {cols} cols @ "
        f"{args.cell}px, {scope}"
    )

    if args.scale > 1:
        print(f"  upscaling {args.scale}x "
              f"({args.cell}px -> {args.cell * args.scale}px)")
    # Integer upscale keeps hard pixel edges; NEAREST avoids colour bleed.
    resample = Image.NEAREST

    if args.mode == "SLICE":
        out_dir = Path(args.out)
        out_dir.mkdir(parents=True, exist_ok=True)

        if args.cols:
            if "-" in args.cols:
                a, b = (int(x) for x in args.cols.split("-", 1))
            else:
                a = b = int(args.cols)
            col_range = range(a, b + 1)
        else:
            col_range = range(cols)

        if band is not None:
            row_range = [(band[0], band[1] - band[0] + 1)]
        else:
            row_range = [
                (args.row * args.cell, args.cell)
                if args.row is not None
                else (r * args.cell, args.cell)
                for r in range(rows)
            ]

        written = []
        for y0, h in row_range:
            for c in col_range:
                tile = slice_cell(
                    img, args.cell, c, y0, args.scale, resample, height=h
                )
                dest = out_dir / f"{args.prefix}_c{c:02d}.png"
                tile.save(dest)
                written.append(dest)
        print(f"  wrote {len(written)} frames -> {out_dir}")

    else:  # SPRITEFRAMES
        if not args.anim:
            raise SystemExit("--anim is required in SPRITEFRAMES mode")

        out_path = Path(args.out)
        out_dir = out_path if args.out.endswith("/") else out_path.parent
        if args.out.endswith("/"):
            out_dir = out_path
            tres_path = out_dir / f"{args.prefix}_frames.tres"
        else:
            tres_path = out_path
        out_dir.mkdir(parents=True, exist_ok=True)
        anims = [parse_anim(a) for a in args.anim]
        loop_names = {s.strip() for s in args.loop.split(",") if s.strip()}

        def locate(i: int, row: int | None) -> tuple[int, int, int]:
            """Resolve a frame number to (source y, column, height).

            With an explicit strip - a detected character band, --row, or a
            per-animation `name:row:frames` - the numbers are 1-based columns
            inside that strip, which is how OGA documents them. Otherwise they
            are 1-based row-major indices across the whole sheet.
            """
            if band is not None:
                strip_y = band[0]
                strip_h = band[1] - band[0] + 1
                limit, what = cols, "band"
            elif row is not None:
                if not 0 <= row < rows:
                    raise SystemExit(
                        f"row {row} out of range (sheet has {rows} rows)"
                    )
                strip_y = row * args.cell
                strip_h = args.cell
                limit, what = cols, f"row {row}"
            elif args.row is not None:
                strip_y = args.row * args.cell
                strip_h = args.cell
                limit, what = cols, f"row {args.row}"
            else:
                limit = cols * rows
                if not 1 <= i <= limit:
                    raise SystemExit(
                        f"frame {i} out of range 1..{limit} (sheet has "
                        f"{cols}x{rows} cells, 1-based row-major)"
                    )
                r, c = divmod(i - 1, cols)
                return r * args.cell, c, args.cell

            if not 1 <= i <= limit:
                raise SystemExit(
                    f"column {i} out of range 1..{limit} ({what})"
                )
            return strip_y, i - 1, strip_h

        if args.layout == "flat":
            images = []
            for i, r in needed:
                y0, c, h = locate(i, r)
                tile = slice_cell(
                    img, args.cell, c, y0, args.scale, resample, height=h
                )
                dest = out_dir / f"{args.prefix}_{i:02d}.png"
                tile.save(dest)
                images.append(dest)
                print(f"  frame {i:3d} -> y{y0} c{c}  {dest.name}")
            index_of = {orig: pos for pos, orig in enumerate(needed)}
            remapped = [
                (n, [index_of[(i, r)] for i in f]) for n, r, f in anims
            ]
            order = images
        else:
            # Project convention: <anim>/<prefix>_<anim>_<NN>.png, NN per anim.
            order: list[Path] = []
            ext_index: dict[Path, int] = {}
            remapped = []
            for name, arow, frames in anims:
                refs = []
                for n, sheet_idx in enumerate(frames):
                    y0, c, h = locate(sheet_idx, arow)
                    tile = slice_cell(
                        img, args.cell, c, y0, args.scale, resample, height=h
                    )
                    dest = out_dir / name / f"{args.prefix}_{name}_{n:02d}.png"
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    tile.save(dest)
                    if dest not in ext_index:
                        ext_index[dest] = len(order)
                        order.append(dest)
                    refs.append(ext_index[dest])
                    print(f"  {name:8} frame {sheet_idx:3d} -> y{y0} c{c}  "
                          f"{dest.relative_to(out_dir).as_posix()}")
                remapped.append((name, refs))

        tres = tres_path
        tres.write_text(
            build_spriteframes(
                tres, order, remapped, loop_names, args.fps
            ),
            encoding="utf-8",
        )
        print(f"  wrote {tres}")

    print(json.dumps({"sheet": sheet.name, "cols": cols, "rows": rows,
                      "cell": args.cell, "scale": args.scale}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
