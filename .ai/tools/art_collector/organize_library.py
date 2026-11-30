"""Organise the staging area into Assets/library by download unit.

The rule this implements:

  * A directory holding a lot of files from one download is ONE coherent set.
    Move it whole, keep the author's internal folder structure and the original
    filenames. Renaming or splitting those would destroy information - the DCSS
    tiles, for instance, are already filed by the author into dc-dngn / dc-mon /
    item / player / spells / gui, which is better than anything we would invent.
  * Only small sets are worth classifying by hand and renaming, because there
    are few enough to actually look at each one.

Nothing is moved here; this writes plan.json + PLAN.md for review.
`apply_plan.py` performs the moves.
"""

from __future__ import annotations

import json
import re
import shutil
import os
from pathlib import Path

from PIL import Image

ROOT = Path(os.environ.get("ART_SOURCE_ROOT", Path(__file__).resolve().parents[1]))  # art-source
# The library deliberately lives OUTSIDE the Godot project: the project holds
# only the art we actually wire into scenes, and nothing here should ever be
# imported by the editor.
LIBRARY = Path(os.environ.get("ART_LIBRARY_ROOT", ROOT.parent / "art-library"))  # art-library
IMG_EXT = {".png", ".gif", ".jpg", ".jpeg", ".bmp"}

# Below this file count a set is classified file by file; at or above it the
# whole directory is treated as one indivisible set.
INDIVIDUAL_MAX = 200

# ---------------------------------------------------------------------------
# Bulk sets: moved whole, internal structure and filenames untouched.
# Each entry is the directory to move plus where it lands under Assets/library.
# ---------------------------------------------------------------------------
BULK = [
    {
        "name": "dungeon_crawl_32",
        "title": "Dungeon Crawl tiles (Oct-5-2010 pack)",
        "src": "dungeon-crawl-32x32-tiles/extracted/crawl-tiles Oct-5-2010/crawl-tiles Oct-5-2010",
        "dest": "tileset/dungeon_crawl_32",
        "why": "3047 张 32x32 单砖，原作者已按 dc-dngn/dc-mon/item/player/spells 分好",
    },
    {
        "name": "dungeon_crawl_32_full",
        "title": "Dungeon Crawl tiles (Stone Soup Full pack)",
        "src": "dungeon-crawl-32x32-tiles/extracted/Dungeon Crawl Stone Soup Full/Dungeon Crawl Stone Soup Full",
        "dest": "tileset/dungeon_crawl_32_full",
        "why": "6031 张 32x32 单砖，作者按 dungeon/monster/item/player/spells/gui 分好",
    },
    {
        "name": "rpg_icons",
        "title": "700+ RPG Icons",
        "src": "700-rpg-icons/extracted/789_Lorc_RPG_icons/789_Lorc_RPG_icons",
        "dest": "icons/rpg",
        "why": "789 张同规格 400x400 图标，同类整体搬运，保留 Icon.x_y.png 原名",
    },
]

# ---------------------------------------------------------------------------
# Small sets, classified by eye. `rel` is relative to Assets/_download.
# ---------------------------------------------------------------------------
SMALL = [
    # --- A platformer in the forest (Buch, CC0) ---------------------------
    ("a-platformer-in-the-forest/raw/characters.png",
     "spritesheet/character", "char_forest_knight.png",
     "23列x32px，4 个角色条带（骑士/绿衣/史莱姆），史莱姆已被原图裁掉"),
    ("a-platformer-in-the-forest/raw/sheet.png",
     "spritesheet/props", "props_forest_sheet.png",
     "草、石块、树、栅栏等装饰"),
    ("a-platformer-in-the-forest/raw/swoosh.png",
     "vfx", "vfx_swoosh.png", "挥砍特效，8x2 格"),

    # --- Zelda-like tilesets (ArMM1998, CC0) ------------------------------
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/Overworld.png",
     "spritesheet/tileset", "tiles_overworld_topdown.png",
     "俯视角地形+木屋+水井+市场，40x36 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/Inner.png",
     "spritesheet/tileset", "tiles_interior.png", "室内/洞穴地面，40x25 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/cave.png",
     "spritesheet/tileset", "tiles_cave.png", "洞穴地面，40x25 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/objects.png",
     "spritesheet/props", "props_zelda_objects.png", "俯视角物件，33x20 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/character.png",
     "spritesheet/character", "char_zelda_topdown.png", "俯视角角色，17x16 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/log.png",
     "spritesheet/props", "props_zelda_logs.png", "木头/原木，12x8 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/NPC_test.png",
     "spritesheet/character", "char_zelda_npc.png", "NPC 测试图，4x8 格"),
    ("zelda-like-tilesets-and-sprites/extracted/gfx/gfx/font.png",
     "font", "font_zelda.png", "点阵字体，15x9 格"),

    # --- Tiny 16: Basic (Sharm, CC-BY) ------------------------------------
    ("tiny-16-basic/raw/characters.png",
     "spritesheet/character", "char_tiny16_humanoids_and_slimes.png",
     "12x8 格，前 4 行人形，第 4-7 行是史莱姆挤压序列"),
    ("tiny-16-basic/raw/things.png",
     "spritesheet/props", "props_tiny16_chests_potions.png",
     "宝箱/药瓶/火把，12x8 格"),
    ("tiny-16-basic/raw/basictiles.png",
     "spritesheet/tileset", "tiles_tiny16_basic.png", "基础地形，8x15 格"),
    ("tiny-16-basic/raw/dead.png",
     "spritesheet/character", "char_tiny16_death.png", "死亡帧，3x4 格"),
    ("tiny-16-basic/raw/fontlarge.png", "font", "font_tiny16_large.png", "大号点阵字体"),
    ("tiny-16-basic/raw/fontsmall1.gif", "font", "font_tiny16_small1.png", "小号点阵字体"),
    ("tiny-16-basic/raw/fontsmall2.gif", "font", "font_tiny16_small2.png", "小号点阵字体"),

    # --- DawnLike 16x16 (DragonDePlatino, CC-BY) --------------------------
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Characters/Humanoid0.png",
     "spritesheet/character", "char_dawnlike_humanoid_a.png", "多职业 RPG 角色，8x27 格"),
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Characters/Humanoid1.png",
     "spritesheet/character", "char_dawnlike_humanoid_b.png", "多职业 RPG 角色，8x27 格"),
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Characters/Player0.png",
     "spritesheet/character", "char_dawnlike_player_a.png", "玩家角色，8x15 格"),
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Characters/Player1.png",
     "spritesheet/character", "char_dawnlike_player_b.png", "玩家角色，8x15 格"),
    # NOTE: Reptile*/Avian*/Slime*/Demon*/... are deliberately absent here.
    # They are registered once, as a whole, by the DawnLike/Characters split
    # below - listing them twice made them move twice and report as MISSING.

    # --- Dungeon Crawl big atlases ---------------------------------------
    ("dungeon-crawl-32x32-tiles/raw/DungeonCrawl_ProjectUtumnoTileset.png",
     "spritesheet/tileset", "tiles_dcss_mega_atlas.png",
     "DCSS 混合大图集：怪物+道具+地形+UI，2048x1536"),
    ("dungeon-crawl-32x32-tiles/raw/ProjectUtumno_full.png",
     "spritesheet/tileset", "tiles_dcss_full_atlas.png",
     "DCSS 完整图集，2048x3040"),
]

# Small DawnLike folders that are coherent on their own.
DAWNLIKE_GROUPS = [
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Items",
     "spritesheet/props", "props_dawnlike_weapons_rings"),
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Objects",
     "spritesheet/props", "props_dawnlike_objects"),
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/GUI",
     "spritesheet/ui", "ui_dawnlike_gui"),
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Commissions",
     "spritesheet/props", "props_dawnlike_commissions"),
]

# DawnLike/Characters holds 32 sheets the author filed by species. Only the
# humanoid and player sheets are characters; everything else (Slime, Demon,
# Undead, Quadraped, Pest, Aquatic, Rodent, Elemental, ...) is a monster.
# Verified by looking at Slime0/Demon0/Quadraped0 vs Humanoid0/Player0.
DAWNLIKE_CHARS = ["DawnLike/Characters/Humanoid", "DawnLike/Characters/Player"]


def dawnlike_char_split(src_root: Path) -> tuple[list[Path], list[Path]]:
    char_dir = src_root / "extracted/DawnLike/Characters"
    humans, monsters = [], []
    if not char_dir.exists():
        return humans, monsters
    for p in sorted(char_dir.glob("*.png")):
        key = p.stem
        if any(key.startswith(c.split("/")[-1]) for c in DAWNLIKE_CHARS):
            humans.append(p)
        else:
            monsters.append(p)
    return humans, monsters

# Author's own sample maps: reference material, not runtime art. Names kept.
REFERENCE = [
    ("dawnlike-16x16-universal-rogue-like-tileset-v181/extracted/DawnLike/Examples",
     "reference/dawnlike_examples"),
]


def slug(s: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_") or "unnamed"


def count_imgs(d: Path) -> int:
    return sum(
        1 for p in d.rglob("*")
        if p.is_file() and p.suffix.lower() in IMG_EXT
    )


def probe(p: Path) -> dict:
    try:
        with Image.open(p) as im:
            return {"w": im.width, "h": im.height, "mode": im.mode,
                    "kb": round(p.stat().st_size / 1024, 1)}
    except Exception as exc:  # noqa: BLE001
        return {"error": str(exc)}


def main() -> int:
    moves = []
    claimed: set[Path] = set()

    # 1) bulk sets - whole directories, structure and names preserved
    for b in BULK:
        src = ROOT / b["src"]
        if not src.exists():
            continue
        n = count_imgs(src)
        top = sorted({p.relative_to(src).parts[0] for p in src.rglob("*")
                      if p.is_file() and p.suffix.lower() in IMG_EXT})
        moves.append({
            "kind": "bulk", "name": b["name"], "title": b["title"],
            "src": b["src"], "dest": b["dest"], "files": n, "rename": False,
            "why": b["why"],
            "top_folders": top[:12],
        })
        claimed.update(src.rglob("*"))

    # 2) small sets, one file at a time
    for rel, cat, new_name, why in SMALL:
        src = ROOT / rel
        if not src.exists():
            print(f"  missing: {rel}")
            continue
        moves.append({
            "kind": "single", "src": rel,
            "dest": f"{cat}/{new_name}", "files": 1, "rename": True,
            "why": why, "size": probe(src),
        })
        claimed.add(src)

    # 3) small DawnLike folders kept together under a meaningful name
    for rel, cat, stem in DAWNLIKE_GROUPS:
        src = ROOT / rel
        if not src.exists():
            continue
        moves.append({
            "kind": "group", "src": rel, "dest": f"{cat}/{stem}",
            "files": count_imgs(src), "rename": False,
            "why": "同主题小集合，整体保留内部文件名",
        })
        claimed.update(src.rglob("*"))

    for rel, dest in REFERENCE:
        src = ROOT / rel
        if not src.exists():
            continue
        moves.append({
            "kind": "group", "src": rel, "dest": dest,
            "files": count_imgs(src), "rename": False,
            "why": "作者自带的示例地图，仅作参考不是运行时资源",
        })
        claimed.update(src.rglob("*"))

    # 3b) DawnLike/Characters split by the author's own species naming
    dl_root = ROOT / "dawnlike-16x16-universal-rogue-like-tileset-v181"
    humans, monsters = dawnlike_char_split(dl_root)
    for group, dest, why in (
        (humans, "spritesheet/character/dawnlike_humanoid_player",
         "作者命名为 Humanoid*/Player* 的是人形角色"),
        (monsters, "spritesheet/enemy/dawnlike_bestiary",
         "Slime/Demon/Undead/Quadraped/Pest 等生物图鉴，均为怪物"),
    ):
        if not group:
            continue
        moves.append({
            "kind": "fileset", "dest": dest,
            "files": len(group), "rename": False,
            "members": [p.relative_to(ROOT).as_posix() for p in group],
            "why": why,
        })
        claimed.update(group)

    # 4) anything still unclaimed - must not be silently dropped
    leftover = [
        p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*")
        if p.is_file() and p.suffix.lower() in IMG_EXT
        and p not in claimed and "_tools" not in p.parts
    ]

    total = sum(m["files"] for m in moves)
    plan = {
        "target_root": str(LIBRARY),
        "moves": moves,
        "total_files": total,
        "leftover": leftover,
    }
    (ROOT / "plan.json").write_text(
        json.dumps(plan, indent=2, ensure_ascii=False), encoding="utf-8"
    )

    md = [
        "# 分类整理方案（干跑，未移动任何文件）", "",
        f"目标：`{LIBRARY}`　共 **{total}** 个图片文件，"
        f"分 **{len(moves)}** 个搬运单元", "",
        "> 目标目录在 **Godot 项目之外**，素材不会被编辑器导入。", "",
        "规则：**批量同类整体搬运、保留原作者目录结构与文件名；"
        "只有小体量集合才逐个分类重命名。**", "",
        "## 一、批量集合（整体搬运，不改名）", "",
        "| 名称 | 落点 | 文件数 | 说明 |", "|---|---|---|---|",
    ]
    for m in moves:
        if m["kind"] == "bulk":
            md.append(f"| {m['title']} | `{m['dest']}/` | {m['files']} | {m['why']} |")
    md += ["", "## 二、小集合（分类 + 重命名）", "",
           "| 落点 | 文件 | 识别依据 |", "|---|---|---|"]
    for m in moves:
        if m["kind"] == "single":
            s = m.get("size", {})
            dim = f"{s.get('w')}x{s.get('h')}" if s else "?"
            md.append(f"| `{m['dest']}` | {dim} | {m['why']} |")
    md += ["", "## 三、小文件夹（整体搬运到新名字）", "",
           "| 源 | 落点 | 文件数 |", "|---|---|---|"]
    for m in moves:
        if m["kind"] == "group":
            md.append(f"| `{m['src']}` | `{m['dest']}/` | {m['files']} |")

    if leftover:
        md += ["", "## 未覆盖（需人工确认）", ""] + \
              [f"- `{x}`" for x in leftover[:30]]
        if len(leftover) > 30:
            md.append(f"- ... 共 {len(leftover)} 个")

    (ROOT / "PLAN.md").write_text("\n".join(md), encoding="utf-8")

    print(f"planned {total} files in {len(moves)} moves -> res://Assets/library")
    for kind in ("bulk", "group", "single"):
        sel = [m for m in moves if m["kind"] == kind]
        n = sum(m["files"] for m in sel)
        print(f"  {kind:<7} {len(sel):2} units  {n:5} files")
    print(f"leftover: {len(leftover)}")
    print("wrote plan.json + PLAN.md (nothing moved)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())