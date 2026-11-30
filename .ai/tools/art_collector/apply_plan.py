"""Carry out the moves described by plan.json into Assets/library.

Moves, it does not copies: the staging area shrinks as the library grows, so
there is still exactly one copy of every file. Dry run unless --execute.

Writes Assets/library/.gdignore is NOT created - unlike Assets/_download this
tree is meant to be visible to the Godot importer.
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
import os
from pathlib import Path

ROOT = Path(os.environ.get("ART_SOURCE_ROOT", Path(__file__).resolve().parents[1]))  # art-source
# The library deliberately lives OUTSIDE the Godot project so nothing here is
# ever picked up by the editor's importer.
LIBRARY = Path(os.environ.get("ART_LIBRARY_ROOT", ROOT.parent / "art-library"))  # art-library
PLAN = ROOT / "plan.json"


def free_space_mb(target: Path) -> float:
    usage = shutil.disk_usage(target)
    return usage.free / 1024 / 1024


def human(n: int) -> str:
    return f"{n:,}"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--execute", action="store_true",
                    help="actually move (default: dry run)")
    ap.add_argument("--keep-staging", action="store_true",
                    help="copy instead of move, leaving _download intact")
    args = ap.parse_args()

    plan = json.loads(PLAN.read_text(encoding="utf-8"))
    moves = plan["moves"]

    print(f"target : {LIBRARY}")
    print(f"units  : {len(moves)}   files: {human(plan['total_files'])}")
    print(f"mode   : {'MOVE' if not args.keep_staging else 'COPY'}"
          f"{'' if args.execute else ' (dry run)'}")
    print(f"free   : {free_space_mb(LIBRARY.parent):,.0f} MB\n")

    done = failed = 0
    for m in moves:
        dest = LIBRARY / m["dest"]
        try:
            if m["kind"] in ("bulk", "group"):
                src = ROOT / m["src"]
                if not src.exists():
                    print(f"  MISSING {m['src']}")
                    failed += 1
                    continue
                dest.parent.mkdir(parents=True, exist_ok=True)
                if dest.exists():
                    print(f"  EXISTS {m['dest']} (skipped)")
                    continue
                if args.execute:
                    if args.keep_staging:
                        shutil.copytree(src, dest)
                    else:
                        shutil.move(str(src), str(dest))
                note = f"{human(m['files'])} files"
            elif m["kind"] == "single":
                src = ROOT / m["src"]
                if not src.exists():
                    print(f"  MISSING {m['src']}")
                    failed += 1
                    continue
                dest.parent.mkdir(parents=True, exist_ok=True)
                if dest.exists():
                    print(f"  EXISTS {m['dest']} (skipped)")
                    continue
                if args.execute:
                    if args.keep_staging:
                        shutil.copy2(src, dest)
                    else:
                        shutil.move(str(src), str(dest))
                note = m["size"].get("w", "?")
                note = f"{note}x{m['size'].get('h', '?')}"
            elif m["kind"] == "fileset":
                dest.mkdir(parents=True, exist_ok=True)
                for rel in m["members"]:
                    src = ROOT / rel
                    target = dest / Path(rel).name
                    if not src.exists():
                        print(f"  MISSING {rel}")
                        failed += 1
                        continue
                    if target.exists():
                        continue
                    if args.execute:
                        if args.keep_staging:
                            shutil.copy2(src, target)
                        else:
                            shutil.move(str(src), str(target))
                note = f"{human(m['files'])} files"
            else:
                continue
            print(f"  + {m['dest']:<52} {note}")
            done += 1
        except Exception as exc:  # noqa: BLE001
            print(f"  ! {m['dest']}: {type(exc).__name__}: {exc}")
            failed += 1

    print(f"\n{done} units ok, {failed} failed")
    if not args.execute:
        print("dry run - nothing changed. re-run with --execute to apply.")
        return 0

    # Tidy up empty dirs the moves left behind in the staging area.
    if not args.keep_staging:
        removed = 0
        for d in sorted(ROOT.rglob("*"), key=lambda p: len(p.parts), reverse=True):
            if d.is_dir() and "_tools" not in d.parts and not any(d.iterdir()):
                d.rmdir()
                removed += 1
        print(f"removed {removed} empty directories from staging")

    print(f"library now holds {human(count_images(LIBRARY))} images")
    return 1 if failed else 0


def count_images(root: Path) -> int:
    n = 0
    for p in root.rglob("*"):
        if p.is_file() and p.suffix.lower() in {
            ".png", ".gif", ".jpg", ".jpeg", ".bmp"
        }:
            n += 1
    return n


if __name__ == "__main__":
    sys.exit(main())