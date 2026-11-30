#!/usr/bin/env python3
"""Store the art library in SQLite so every asset carries its own usage note.

The library grows past 10k files, so the record lives in a database instead of
a Markdown dump: each image gets one row with pixel size, format, alpha,
whether it is a single picture or a sheet, the cell grid a sheet aligns to, a
generated description and - once a vision pass has run - what the picture
actually shows.

    python asset_db.py init   --db ~/work/art-library/art_assets.db
    python asset_db.py scan   --db ~/work/art-library/art_assets.db --root ~/work/art-library
    python asset_db.py label  --db ... --json labels.json
    python asset_db.py query  --db ... "floor stone" --kind 地板砖块
    python asset_db.py report --db ...

`scan` is incremental: a file is re-analysed only when its mtime or size
changed, so new downloads are cheap to fold in and vision labels survive.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sqlite3
import statistics
import sys
from datetime import datetime, timezone
from pathlib import Path

try:
    from PIL import Image
except ImportError:  # pragma: no cover
    raise SystemExit("Pillow is required: pip install pillow")

LIBRARY = Path(os.environ.get("ART_LIBRARY_ROOT", Path(__file__).resolve().parents[1]))
IMAGE_EXT = {".png", ".gif", ".jpg", ".jpeg", ".webp", ".bmp"}
TILE_SIZES = (8, 16, 24, 32, 48, 64, 96, 128)

SCHEMA = """
CREATE TABLE IF NOT EXISTS meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);

CREATE TABLE IF NOT EXISTS assets(
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    rel_path      TEXT NOT NULL UNIQUE,
    dir           TEXT NOT NULL,
    name          TEXT NOT NULL,
    ext           TEXT NOT NULL,
    format        TEXT,
    width         INTEGER,
    height        INTEGER,
    mode          TEXT,
    has_alpha     INTEGER,
    bytes         INTEGER,
    sha1          TEXT,
    mtime         REAL,
    layout        TEXT,
    cell_w        INTEGER,
    cell_h        INTEGER,
    cols          INTEGER,
    rows          INTEGER,
    tile_count    INTEGER,
    frames        INTEGER,
    category      TEXT,
    pack          TEXT,
    kind          TEXT,
    subject       TEXT,
    auto_desc     TEXT,
    vision_label  TEXT,
    vision_desc   TEXT,
    vision_tags   TEXT,
    vision_model  TEXT,
    vision_at     TEXT,
    vision_source TEXT,
    source_pack      TEXT,
    source_art_type  TEXT,
    source_tags      TEXT,
    source_url       TEXT,
    source_author    TEXT,
    source_license   TEXT,
    source_notice    TEXT,
    scan_at       TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_assets_dir    ON assets(dir);
CREATE INDEX IF NOT EXISTS idx_assets_kind   ON assets(kind);
CREATE INDEX IF NOT EXISTS idx_assets_layout ON assets(layout);
CREATE INDEX IF NOT EXISTS idx_assets_shape  ON assets(width, height);
CREATE INDEX IF NOT EXISTS idx_assets_vision ON assets(vision_source);
"""

# Path segment -> (kind, how to use it). Most specific first.
KIND_RULES = [
    ("dungeon/floor",         "地板砖块",         "地牢地板，按 32px 铺进 TileSet 地板层"),
    ("dungeon/wall",          "墙壁砖块",         "墙体砖块，TileSet 墙体层（含边缘/转角变体）"),
    ("dungeon/water",         "水面砖块",         "水体或岩浆，可静态铺面也可做帧动画"),
    ("dungeon/gateways",      "门与传送口",       "入口、出口与传送门砖块"),
    ("dungeon/",              "地牢砖块",         "地牢场景砖块"),
    ("misc/blood",            "血迹杂项",         "血迹装饰，可叠在地板上"),
    ("misc/brands",           "武器品牌标记",     "武器品牌叠加标记，画在物品图标上"),
    ("misc/",                 "杂项贴图",         "杂项装饰贴图"),
    ("gui/",                  "界面元素",         "界面控件素材，纹理或 NinePatchRect"),
    ("player/",               "玩家纸娃娃部件",   "纸娃娃分层部件，按层叠顺序组合成角色"),
    ("/armour/",              "护甲图标",         "护甲图标，用于拾取物与背包界面"),
    ("monster/",              "怪物立绘",         "单只怪物，Sprite2D 实体或图鉴"),
    ("item/weapon",           "武器图标",         "武器图标，用于拾取物与背包界面"),
    ("item/armor",            "护甲图标",         "护甲图标，用于拾取物与背包界面"),
    ("item/",                 "物品图标",         "物品图标，用于拾取物与背包界面"),
    ("effect/",               "特效帧",           "法术/打击特效帧，配 AnimatedSprite2D"),
    ("spritesheet/character", "角色序列图",       "角色动画序列图，按网格切分后做 AnimatedSprite2D"),
    ("spritesheet/enemy",     "怪物序列图",       "怪物动画序列图，按网格切分后做 AnimatedSprite2D"),
    ("spritesheet/props",     "道具图集",         "道具/物件图集，按网格切分或取子区域"),
    ("spritesheet/ui",        "UI 图集",          "界面图集，按区域切分后做控件纹理"),
    ("spritesheet/tileset",   "图块集图集",       "整张图集，需按网格切分后进 TileSet"),
    ("icons/rpg",             "RPG 图标",         "RPG 图标，用于技能/物品/状态界面"),
    ("icons/",                "图标",             "图标，用于界面"),
    ("tileset/",              "图块集素材",       "图块集素材，进 TileSet"),
    ("font/",                 "位图字体图集",     "位图字体，按字符网格切分，或用 TextureRect 渲染文本"),
    ("vfx/",                  "特效",             "特效素材"),
    ("reference/",            "参考图",           "参考用途，不建议直接进游戏"),
]


def classify(rel: str) -> tuple[str, str]:
    p = rel.replace("\\", "/").lower()
    for needle, kind, usage in KIND_RULES:
        if needle in p:
            return kind, usage
    return "未分类", "按需确认"


def _content_flags(alpha: Image.Image) -> list:
    w, h = alpha.size
    data = alpha.tobytes()
    return [data[y * w:(y + 1) * w].count(0) != w for y in range(h)]


def _runs(flags: list) -> list:
    out = []
    start = None
    for i, v in enumerate(flags):
        if v and start is None:
            start = i
        elif not v and start is not None:
            out.append((start, i - 1))
            start = None
    if start is not None:
        out.append((start, len(flags) - 1))
    return out


def _median_gap(bands: list):
    if len(bands) < 3:
        return None
    starts = [b[0] for b in bands]
    deltas = [b - a for a, b in zip(starts, starts[1:]) if b - a > 1]
    if not deltas:
        return None
    return int(statistics.median(deltas))


def detect_layout(im: Image.Image) -> dict:
    """Decide single picture vs sheet, and the grid a sheet aligns to."""
    w, h = im.size
    out = {"layout": "single", "cell_w": None, "cell_h": None,
           "cols": 1, "rows": 1, "tile_count": 1, "frames": None}

    n_frames = getattr(im, "n_frames", 1)
    if n_frames and n_frames > 1:
        out.update(layout="animation", frames=n_frames, tile_count=1)
        return out

    rgba = im.convert("RGBA")
    alpha = rgba.getchannel("A")
    row_bands = _runs(_content_flags(alpha))
    col_bands = _runs(_content_flags(alpha.transpose(Image.Transpose.TRANSPOSE)))

    # one contiguous blob = one picture (a tile, an icon, a background)
    if len(row_bands) <= 1 and len(col_bands) <= 1:
        return out

    cw = _median_gap(col_bands)
    ch = _median_gap(row_bands)

    # gutters: cells are separated by transparent lines on both axes
    if cw and ch and w % cw == 0 and h % ch == 0 and (w // cw) * (h // ch) >= 4:
        cols, rows = w // cw, h // ch
        out.update(layout="grid", cell_w=cw, cell_h=ch, cols=cols, rows=rows,
                   tile_count=cols * rows)
        return out

    # flush strips: characters stacked in bands, frames side by side
    if len(row_bands) >= 2 and cw:
        out.update(layout="rows", cell_w=cw, rows=len(row_bands),
                   cols=max(1, w // cw),
                   tile_count=max(len(row_bands), w // cw),
                   cell_h=int(statistics.median(b[1] - b[0] + 1 for b in row_bands)))
        return out

    # no gutters but the size is a clean multiple of a common tile grid
    for c in reversed(TILE_SIZES):
        if w % c == 0 and h % c == 0 and (w // c) * (h // c) >= 4:
            cols, rows = w // c, h // c
            out.update(layout="grid", cell_w=c, cell_h=c, cols=cols, rows=rows,
                       tile_count=cols * rows)
            return out

    return out


def auto_description(w: int, h: int, fmt: str, has_alpha: bool, lay: dict,
                     kind: str, usage: str) -> str:
    alpha_txt = "带透明通道" if has_alpha else "无透明通道"
    head = "{0}×{1} {2}，{3}".format(w, h, fmt, alpha_txt)
    if lay["layout"] == "grid":
        body = "图集：{0}×{1} 单元格，{2} 列 × {3} 行，共 {4} 个单元".format(
            lay["cell_w"], lay["cell_h"], lay["cols"], lay["rows"], lay["tile_count"])
    elif lay["layout"] == "rows":
        body = "横向序列图：{0} 行，单行最多约 {1} 帧，帧高约 {2}px".format(
            lay["rows"], lay["cols"], lay["cell_h"])
    elif lay["layout"] == "animation":
        body = "动画 GIF：{0} 帧".format(lay["frames"])
    else:
        body = "单张图片，可直接作为纹理使用"
    return "{0}；{1}，{2}。建议：{3}。".format(head, kind, body, usage)


def sha1_of(path: Path) -> str:
    h = hashlib.sha1()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def analyse(path: Path, root: Path) -> dict:
    rel = path.relative_to(root).as_posix()
    st = path.stat()
    rec = {
        "rel_path": rel,
        "dir": str(Path(rel).parent).replace("\\", "/"),
        "name": path.name,
        "ext": path.suffix.lower(),
        "bytes": st.st_size,
        "mtime": st.st_mtime,
        "sha1": sha1_of(path),
        "scan_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    }
    category = rel.split("/")[0]
    pack = rel.split("/")[1] if rel.count("/") >= 2 else ""
    kind, usage = classify(rel)
    rec.update(category=category, pack=pack, kind=kind,
               subject=Path(path.name).stem.replace("_", " "))
    try:
        with Image.open(path) as im:
            im.load()
            fmt = im.format or path.suffix.lstrip(".").upper()
            lay = detect_layout(im)
            has_alpha = "A" in im.getbands() or (
                im.mode == "P" and "transparency" in im.info)
            rec.update(format=fmt, width=im.width, height=im.height, mode=im.mode,
                       has_alpha=int(bool(has_alpha)), **lay)
            rec["auto_desc"] = auto_description(
                im.width, im.height, fmt, bool(has_alpha), lay, kind, usage)
    except Exception as exc:  # noqa: BLE001 - a broken file must not stop the scan
        rec.setdefault("format", path.suffix.lstrip(".").upper())
        rec["auto_desc"] = "无法读取图像（{0}）；按扩展名 {1} 记录".format(exc, path.suffix)
    return rec


COLUMNS = [
    "rel_path", "dir", "name", "ext", "format", "width", "height", "mode",
    "has_alpha", "bytes", "sha1", "mtime", "layout", "cell_w", "cell_h",
    "cols", "rows", "tile_count", "frames", "category", "pack", "kind",
    "subject", "auto_desc", "scan_at",
]


SOURCE_COLUMNS = [("source_pack", "TEXT"), ("source_art_type", "TEXT"),
                  ("source_tags", "TEXT"), ("source_url", "TEXT"),
                  ("source_author", "TEXT"), ("source_license", "TEXT"),
                  ("source_notice", "TEXT")]

# Library path fragment -> OpenGameArt pack slug (its source.json holds the page metadata).
PACK_PATTERNS = [
    ("tileset/dungeon_crawl", "dungeon-crawl-32x32-tiles"),
    ("tiles_dcss", "dungeon-crawl-32x32-tiles"),
    ("icons/rpg", "700-rpg-icons"),
    ("dawnlike", "dawnlike-16x16-universal-rogue-like-tileset-v181"),
    ("tiny16", "tiny-16-basic"),
    ("zelda", "zelda-like-tilesets-and-sprites"),
    ("forest_knight", "a-platformer-in-the-forest"),
]


def pack_for(rel: str) -> str | None:
    low = rel.lower()
    for needle, slug in PACK_PATTERNS:
        if needle in low:
            return slug
    return None


def _migrate(con: sqlite3.Connection) -> None:
    have = {row[1] for row in con.execute("PRAGMA table_info(assets)")}
    for col, typ in SOURCE_COLUMNS:
        if col not in have:
            con.execute("ALTER TABLE assets ADD COLUMN {0} {1}".format(col, typ))


def connect(db: Path) -> sqlite3.Connection:
    db.parent.mkdir(parents=True, exist_ok=True)
    con = sqlite3.connect(db)
    con.row_factory = sqlite3.Row
    con.executescript(SCHEMA)
    _migrate(con)
    con.execute("INSERT OR REPLACE INTO meta(key, value) VALUES('schema_version', '1')")
    return con


def cmd_init(args) -> int:
    con = connect(Path(args.db))
    con.commit()
    print("initialised {0}".format(args.db))
    return 0


def cmd_scan(args) -> int:
    root = Path(args.root).expanduser().resolve()
    con = connect(Path(args.db))
    known = {r["rel_path"]: (r["mtime"], r["bytes"]) for r in
             con.execute("SELECT rel_path, mtime, bytes FROM assets")}
    files = [p for p in sorted(root.rglob("*"))
             if p.is_file() and p.suffix.lower() in IMAGE_EXT]
    if args.limit:
        files = files[: args.limit]

    added = updated = skipped = failed = 0
    for i, path in enumerate(files, 1):
        rel = path.relative_to(root).as_posix()
        st = path.stat()
        prev = known.get(rel)
        if prev and prev[0] == st.st_mtime and prev[1] == st.st_size:
            skipped += 1
            continue
        try:
            rec = analyse(path, root)
        except Exception as exc:  # noqa: BLE001
            failed += 1
            print("  FAIL {0}: {1}".format(rel, exc), file=sys.stderr)
            continue
        values = [rec.get(c) for c in COLUMNS]
        placeholders = ",".join("?" * len(COLUMNS))
        updates = ",".join("{0}=excluded.{0}".format(c) for c in COLUMNS if c != "rel_path")
        con.execute(
            "INSERT INTO assets({0}) VALUES({1}) ON CONFLICT(rel_path) DO UPDATE SET {2}"
            .format(",".join(COLUMNS), placeholders, updates),
            values,
        )
        if prev:
            updated += 1
        else:
            added += 1
        if i % 500 == 0:
            con.commit()
            print("  {0}/{1} scanned (new {2}, updated {3}, skipped {4})".format(
                i, len(files), added, updated, skipped))
    con.commit()
    total = con.execute("SELECT COUNT(*) FROM assets").fetchone()[0]
    con.execute("INSERT OR REPLACE INTO meta(key,value) VALUES('last_scan', ?)",
                (datetime.now(timezone.utc).isoformat(timespec="seconds"),))
    con.commit()
    print("scan done: new {0}, updated {1}, unchanged {2}, failed {3}".format(
        added, updated, skipped, failed))
    print("database now holds {0} assets -> {1}".format(total, args.db))
    return 0


def cmd_label(args) -> int:
    """Import vision labels: [{rel_path, label, desc, tags, model, source}]."""
    con = connect(Path(args.db))
    data = json.loads(Path(args.json).read_text(encoding="utf-8"))
    if isinstance(data, dict):
        data = data.get("labels") or data.get("items") or []
    now = datetime.now(timezone.utc).isoformat(timespec="seconds")
    done = missing = 0
    for item in data:
        rel = item["rel_path"]
        row = con.execute("SELECT id FROM assets WHERE rel_path=?", (rel,)).fetchone()
        if not row:
            missing += 1
            print("  MISSING {0}".format(rel), file=sys.stderr)
            continue
        tags = item.get("tags") or []
        con.execute(
            "UPDATE assets SET vision_label=?, vision_desc=?, vision_tags=?, "
            "vision_model=?, vision_at=?, vision_source=? WHERE rel_path=?",
            (item.get("label"), item.get("desc"),
             json.dumps(tags, ensure_ascii=False) if tags else None,
             item.get("model", "vision"), now, item.get("source", "image"), rel),
        )
        done += 1
    con.commit()
    labeled = con.execute(
        "SELECT COUNT(*) FROM assets WHERE vision_label IS NOT NULL").fetchone()[0]
    total = con.execute("SELECT COUNT(*) FROM assets").fetchone()[0]
    print("labels imported: {0} (missing {1}); vision coverage {2}/{3}".format(
        done, missing, labeled, total))
    return 0


def cmd_backfill_meta(args) -> int:
    """Attach OpenGameArt page metadata (art type, tags, author, licence) to assets.

    The page is parsed at download time; this spreads that metadata over every
    file of the pack, so each record carries a default label before any vision
    pass and licences become per-file queryable.
    """
    src = Path(args.source_root).expanduser()
    con = connect(Path(args.db))
    packs = {}
    for pack_dir in sorted(p for p in src.iterdir() if p.is_dir()):
        sj = pack_dir / "source.json"
        if not sj.exists():
            continue
        meta = json.loads(sj.read_text(encoding="utf-8"))
        if args.refetch:
            try:
                import fetch_oga
                fresh = fetch_oga.parse(fetch_oga.get(meta["source_url"]))
                for key in ("title", "author", "licenses", "copyright_notice", "art_type", "tags"):
                    if fresh.get(key):
                        meta[key] = fresh[key]
                sj.write_text(json.dumps(meta, indent=2, ensure_ascii=False), encoding="utf-8")
                print("refetched {0}: art_type={1}, tags={2}".format(
                    pack_dir.name, meta.get("art_type") or "-", len(meta.get("tags") or [])))
            except Exception as exc:  # noqa: BLE001 - keep stored metadata on failure
                print("refetch failed for {0}: {1}".format(pack_dir.name, exc), file=sys.stderr)
        packs[pack_dir.name] = meta

    stats, unmatched = {}, 0
    for rid, rel in con.execute("SELECT id, rel_path FROM assets").fetchall():
        slug = pack_for(rel)
        meta = packs.get(slug or "")
        if not meta:
            unmatched += 1
            continue
        con.execute(
            "UPDATE assets SET source_pack=?, source_art_type=?, source_tags=?, "
            "source_url=?, source_author=?, source_license=?, source_notice=? WHERE id=?",
            (slug, meta.get("art_type") or "",
             json.dumps(meta.get("tags") or [], ensure_ascii=False),
             meta.get("source_url") or "", meta.get("author") or "",
             ", ".join(meta.get("licenses") or []),
             (meta.get("copyright_notice") or "")[:400], rid))
        stats[slug] = stats.get(slug, 0) + 1
    con.commit()
    for slug, n in sorted(stats.items(), key=lambda kv: -kv[1]):
        print("  {0:<52} {1}".format(slug, n))
    total = con.execute("SELECT COUNT(*) FROM assets").fetchone()[0]
    print("source metadata attached: {0}/{1} (unmapped {2})".format(
        sum(stats.values()), total, unmatched))
    return 0


def cmd_reclassify(args) -> int:
    """Re-run the path rules without touching pixels (fast after rule edits)."""
    con = connect(Path(args.db))
    rows = con.execute(
        "SELECT id, rel_path, name, width, height, format, has_alpha, layout, "
        "cell_w, cell_h, cols, rows, tile_count, frames FROM assets").fetchall()
    updates = []
    for r in rows:
        kind, usage = classify(r["rel_path"])
        lay = {"layout": r["layout"], "cell_w": r["cell_w"], "cell_h": r["cell_h"],
               "cols": r["cols"], "rows": r["rows"], "tile_count": r["tile_count"],
               "frames": r["frames"]}
        desc = auto_description(r["width"] or 0, r["height"] or 0, r["format"] or "",
                                bool(r["has_alpha"]), lay, kind, usage)
        updates.append((kind, Path(r["name"]).stem.replace("_", " "), desc, r["id"]))
    con.executemany("UPDATE assets SET kind=?, subject=?, auto_desc=? WHERE id=?", updates)
    con.commit()
    print("reclassified {0} assets".format(len(updates)))
    return 0


def cmd_propagate(args) -> int:
    """Copy vision labels from observed assets to their siblings.

    Only a sample of 10k files can be looked at, so an observed label spreads
    to the same directory first, then the same pack+kind, then the same kind.
    vision_source records which basis was used, keeping provenance explicit.
    """
    con = connect(Path(args.db))
    observed = con.execute(
        "SELECT rel_path, dir, pack, kind, vision_label, vision_desc, "
        "vision_tags, vision_model FROM assets "
        "WHERE vision_label IS NOT NULL AND (vision_source IS NULL "
        "OR vision_source NOT LIKE 'family%')").fetchall()
    by_dir, by_pack_kind, by_kind = {}, {}, {}
    for r in observed:
        by_dir.setdefault(r["dir"], r)
        by_pack_kind.setdefault((r["pack"], r["kind"]), r)
        by_kind.setdefault(r["kind"], r)

    now = datetime.now(timezone.utc).isoformat(timespec="seconds")
    updates = []
    stats = {"dir": 0, "pack": 0, "kind": 0, "none": 0}
    for t in con.execute(
            "SELECT id, dir, pack, kind FROM assets WHERE vision_label IS NULL"):
        src, basis = by_dir.get(t["dir"]), "dir"
        if src is None:
            src, basis = by_pack_kind.get((t["pack"], t["kind"])), "pack"
        if src is None:
            src, basis = by_kind.get(t["kind"]), "kind"
        if src is None:
            stats["none"] += 1
            continue
        stats[basis] += 1
        updates.append((src["vision_label"], src["vision_desc"], src["vision_tags"],
                        src["vision_model"], now, "family:" + basis, t["id"]))
    con.executemany(
        "UPDATE assets SET vision_label=?, vision_desc=?, vision_tags=?, "
        "vision_model=?, vision_at=?, vision_source=? WHERE id=?", updates)
    con.commit()
    total = con.execute("SELECT COUNT(*) FROM assets").fetchone()[0]
    labeled = con.execute(
        "SELECT COUNT(*) FROM assets WHERE vision_label IS NOT NULL").fetchone()[0]
    print("propagated: from dir {0}, pack+kind {1}, kind {2}, unlabelled {3}".format(
        stats["dir"], stats["pack"], stats["kind"], stats["none"]))
    print("vision coverage now {0}/{1}".format(labeled, total))
    return 0


def _fmt_row(r) -> str:
    size = "{0}×{1}".format(r["width"], r["height"]) if r["width"] else "?"
    lay = r["layout"] or "?"
    if lay == "grid":
        lay = "图集 {0}×{1} / {2}×{3}".format(r["cell_w"], r["cell_h"], r["cols"], r["rows"])
    elif lay == "rows":
        lay = "序列 {0} 行".format(r["rows"])
    elif lay == "animation":
        lay = "GIF {0} 帧".format(r["frames"])
    else:
        lay = "单张"
    vision = r["vision_label"] or "-"
    src = ""
    keys = r.keys()
    if "source_pack" in keys and r["source_pack"]:
        src = " | 来源: {0} ({1})".format(r["source_pack"], r["source_art_type"] or "?")
    return "{0}\n    {1} {2} | {3} | {4} | 视觉: {5}{6}\n    {7}".format(
        r["rel_path"], size, r["format"], r["kind"], lay, vision, src,
        r["vision_desc"] or r["auto_desc"])


def cmd_query(args) -> int:
    con = connect(Path(args.db))
    sql = "SELECT * FROM assets WHERE 1=1"
    params = []
    if args.text:
        like = "%{0}%".format(args.text)
        sql += (" AND (rel_path LIKE ? OR subject LIKE ? OR auto_desc LIKE ?"
                " OR vision_label LIKE ? OR vision_desc LIKE ? OR vision_tags LIKE ?"
                " OR source_tags LIKE ? OR source_pack LIKE ? OR source_author LIKE ?)")
        params += [like] * 9
    for col, val in (("kind", args.kind), ("layout", args.layout),
                     ("category", args.category), ("pack", args.pack)):
        if val:
            sql += " AND {0} = ?".format(col)
            params.append(val)
    if args.min_size:
        sql += " AND width >= ? AND height >= ?"
        params += [args.min_size, args.min_size]
    if args.vision_only:
        sql += " AND vision_label IS NOT NULL"
    sql += " ORDER BY rel_path"
    if args.limit:
        sql += " LIMIT ?"
        params.append(args.limit)
    rows = con.execute(sql, params).fetchall()
    if args.json:
        print(json.dumps([dict(r) for r in rows], ensure_ascii=False, indent=2))
    else:
        print("{0} asset(s)\n".format(len(rows)))
        for r in rows:
            print(_fmt_row(r))
    return 0 if rows else 1


def cmd_report(args) -> int:
    con = connect(Path(args.db))
    total = con.execute("SELECT COUNT(*) FROM assets").fetchone()[0]
    labeled = con.execute(
        "SELECT COUNT(*) FROM assets WHERE vision_label IS NOT NULL").fetchone()[0]
    pct = (labeled * 100 // total) if total else 0
    print("assets: {0}   vision labelled: {1} ({2}%)".format(total, labeled, pct))

    print("\nby category:")
    for r in con.execute("SELECT category, COUNT(*) c FROM assets GROUP BY category ORDER BY c DESC"):
        print("  {0:<12} {1}".format(r["category"], r["c"]))
    print("\nby kind:")
    for r in con.execute("SELECT kind, COUNT(*) c FROM assets GROUP BY kind ORDER BY c DESC LIMIT 25"):
        print("  {0:<14} {1}".format(r["kind"], r["c"]))
    print("\nby layout:")
    for r in con.execute("SELECT layout, COUNT(*) c FROM assets GROUP BY layout ORDER BY c DESC"):
        print("  {0:<10} {1}".format(r["layout"], r["c"]))
    print("\nshape distribution (top 12):")
    for r in con.execute("SELECT width, height, COUNT(*) c FROM assets "
                         "GROUP BY width, height ORDER BY c DESC LIMIT 12"):
        print("  {0}×{1}  {2}".format(r["width"], r["height"], r["c"]))
    print("\nvision coverage by kind:")
    for r in con.execute(
            "SELECT kind, COUNT(*) c, SUM(CASE WHEN vision_label IS NOT NULL THEN 1 ELSE 0 END) v "
            "FROM assets GROUP BY kind ORDER BY c DESC LIMIT 15"):
        print("  {0:<14} {1}/{2}".format(r["kind"], r["v"], r["c"]))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("init", help="create the database")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.set_defaults(func=cmd_init)

    p = sub.add_parser("scan", help="analyse the library (incremental)")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.add_argument("--root", default=str(LIBRARY))
    p.add_argument("--limit", type=int, default=0)
    p.set_defaults(func=cmd_scan)

    p = sub.add_parser("label", help="import vision labels from JSON")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.add_argument("--json", required=True)
    p.set_defaults(func=cmd_label)

    p = sub.add_parser("backfill-meta", help="attach OGA page metadata")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.add_argument("--source-root", default=os.environ.get(
        "ART_SOURCE_ROOT", str(LIBRARY.parent / "art-source")))
    p.add_argument("--refetch", action="store_true")
    p.set_defaults(func=cmd_backfill_meta)

    p = sub.add_parser("reclassify", help="re-run path rules only")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.set_defaults(func=cmd_reclassify)

    p = sub.add_parser("propagate", help="spread vision labels to siblings")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.set_defaults(func=cmd_propagate)

    p = sub.add_parser("query", help="search assets")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.add_argument("text", nargs="?", default="")
    p.add_argument("--kind")
    p.add_argument("--layout")
    p.add_argument("--category")
    p.add_argument("--pack")
    p.add_argument("--min-size", type=int, default=0)
    p.add_argument("--vision-only", action="store_true")
    p.add_argument("--limit", type=int, default=10)
    p.add_argument("--json", action="store_true")
    p.set_defaults(func=cmd_query)

    p = sub.add_parser("report", help="coverage and distribution")
    p.add_argument("--db", default=str(LIBRARY / "art_assets.db"))
    p.set_defaults(func=cmd_report)

    args = ap.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
