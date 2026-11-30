#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""godot_kb.py — 游戏知识点知识库（ComfyUI 式节点 / 类型化端口 / 连线）。

落地：.ai/knowledge/godot_knowledge.db（SQLite，可直接用 sqlite3 / DB Browser 打开）

节点 kinds
  code        外部代码片段（catalog.yaml，8570 条，含重复标记）
  feature     本项目 Feature（brick 积木 / snippet 知识点）
  capability  能力类型 = ComfyUI 的端口类型（provides/requires 的词表）
  genre       游戏种类（按 动作/角色扮演/策略/模拟/解谜/叙事/社交 分组）
  context     使用场景（引擎插件、编辑器工具、框架、示例工程、模板）
  recipe      lego 配方
  repo        代码来源仓库
  category    分类节点（parent/contains 构成一棵树）

边 rels
  parent / contains                 树的骨架
  part_of / in_category             代码 → 仓库 / 领域分类
  in_genre / has_context            节点 → 游戏种类 / 使用场景
  duplicate_of                      重复片段 → 代表片段
  provides / requires               能力端口（out / in）
  wires_to                          按端口类型自动推出的可连线（ComfyUI 语义）
  shares_capability                 共享提供能力的网状边
  uses_capability                   种类 → 能力
  composes_with                     feature_graph 的人际关系
  evidence_for                      外部代码 → Feature（弱证据，带权重）
  uses / covers                     配方 → 积木 / 能力
  form_of                           Feature → 形态节点

用法
  python3 tools/godot_kb.py build
  python3 tools/godot_kb.py stats
  python3 tools/godot_kb.py search "dash cooldown"
  python3 tools/godot_kb.py node feature:health
  python3 tools/godot_kb.py neighbors feature:health --rel provides
  python3 tools/godot_kb.py genre all
  python3 tools/godot_kb.py genre shooter
  python3 tools/godot_kb.py tree kb/genre
  python3 tools/godot_kb.py path feature:health genre:roguelike
  python3 tools/godot_kb.py compose health
"""

from __future__ import annotations

import argparse
import json
import re
import sqlite3
import sys
from collections import Counter, defaultdict, deque
from datetime import datetime, timezone
from pathlib import Path

try:
    import yaml
except ImportError:  # pragma: no cover
    yaml = None

ROOT = Path(__file__).resolve().parents[1]
CATALOG_YAML = ROOT / ".ai/skills/foundation/godot-gdscript/code_library/catalog.yaml"
LEGO_INDEX = ROOT / ".ai/context/lego_index.json"
SNIPPET_INDEX = ROOT / ".ai/context/snippet_index.json"
FEATURE_INDEX = ROOT / ".ai/context/feature_index.json"
FEATURE_GRAPH = ROOT / ".ai/context/feature_graph.json"
EXT_INDEX = ROOT / ".ai/learning/external_code/index.json"
EXT_ANALYSIS = ROOT / ".ai/learning/external_code/analysis"
EXT_LINKS = ROOT / ".ai/learning/external_code/feature_links"
RECIPE_DIR = ROOT / "lego"
DEFAULT_DB = ROOT / ".ai/knowledge/godot_knowledge.db"
DOC_PATH = ROOT / "Features/KNOWLEDGE.md"
INDEX_PATH = ROOT / ".ai/context/knowledge_index.json"

SCHEMA_VERSION = "godot_knowledge/v1"

GROUP_LABELS = {
    "action": "动作 / 射击 / 竞速",
    "rpg": "角色扮演 / 战棋 / Roguelike",
    "strategy": "策略 / 塔防 / 桌面卡牌",
    "sim": "模拟 / 生存 / 沙盒 / 放置",
    "puzzle": "解谜 / 益智",
    "narrative": "叙事 / 文字",
    "social": "社交 / 派对",
    "common": "通用 / 不限种类",
}

# slug, group, 中文名, 说明, 关键词
GENRES = [
    ("action_platformer", "action", "动作平台", "横向卷轴、跳跃、重力与平台关卡",
     ["platformer", "platform", "jump", "side scroller", "side scrolling", "2d platform"]),
    ("metroidvania", "action", "银河恶魔城", "能力门禁、地图回环与探索解锁",
     ["metroidvania", "ability gate", "map reveal", "backtrack"]),
    ("shooter", "action", "射击", "弹道、武器、弹幕与远程命中",
     ["shooter", "shmup", "bullet hell", "bullethell", "fps", "twin stick", "gun", "weapon", "projectile", "turret"]),
    ("topdown_action", "action", "俯视角动作", "塞尔达式自由移动、近战与场景交互",
     ["topdown", "top down", "zelda", "hack slash", "action rpg", "arpg"]),
    ("fighting", "action", "格斗", "招式、判定框、连段与帧数据",
     ["fighting", "fighter", "combo", "hitbox", "frame data", "versus"]),
    ("stealth", "action", "潜行", "视野锥、警戒值与隐蔽行动",
     ["stealth", "sneak", "detection", "vision cone", "alert"]),
    ("horror", "action", "恐怖", "理智值、光源与惊吓节奏",
     ["horror", "sanity", "flashlight", "jumpscare"]),
    ("racing", "action", "竞速", "车辆、漂移、圈速与赛道",
     ["racing", "race", "vehicle", "drift", "lap time", "kart"]),
    ("sports", "action", "体育", "球类、比分与规则判定",
     ["sports", "football", "soccer", "golf", "basketball", "tennis"]),
    ("rhythm", "action", "音游", "节拍、谱面与判定窗口",
     ["rhythm", "beatmap", "bpm", "music game", "note chart"]),
    ("rpg", "rpg", "角色扮演", "属性、任务、对话、背包与成长",
     ["rpg", "jrpg", "quest", "dialogue", "inventory", "level up", "skill tree", "party member"]),
    ("tactical_rpg", "rpg", "战棋", "格子战场、回合制与行动序",
     ["tactical", "tactics", "turn based", "grid battle", "srpg"]),
    ("roguelike", "rpg", "Roguelike", "程序化地牢、单局循环与永久死亡",
     ["roguelike", "roguelite", "procedural generation", "dungeon", "permadeath", "run based"]),
    ("rts", "strategy", "即时战略", "单位指挥、资源与战争迷雾",
     ["rts", "real time strategy", "unit command", "base building", "fog of war"]),
    ("tower_defense", "strategy", "塔防", "路径、波次与防御塔升级",
     ["tower defense", "towerdefense", "turret defense", "wave spawner"]),
    ("strategy", "strategy", "策略 / 4X", "回合策略、六边形地图与文明发展",
     ["strategy", "4x", "civilization", "hex grid", "turn based strategy"]),
    ("board_game", "strategy", "桌面 / 棋", "棋盘、回合与规则裁决",
     ["board game", "tabletop", "chess", "checkers", "tile based"]),
    ("card_game", "strategy", "卡牌", "牌库、手牌与抽弃循环",
     ["card game", "deck", "deckbuilder", "tcg", "hand of cards", "draw pile"]),
    ("simulation", "sim", "模拟经营", "经济、生产链与城镇管理",
     ["simulation", "farming", "village", "economy", "tycoon", "management", "city builder"]),
    ("survival", "sim", "生存", "饥饿口渴、采集合成与昼夜循环",
     ["survival", "hunger", "thirst", "crafting", "day night", "resource gathering"]),
    ("sandbox", "sim", "沙盒 / 建造", "体素、地形编辑与自由建造",
     ["sandbox", "voxel", "minecraft", "terrain editing", "world builder", "creative mode"]),
    ("idle_clicker", "sim", "放置 / 点击", "增量数值、转生与离线收益",
     ["idle", "clicker", "incremental", "prestige", "offline progress"]),
    ("puzzle", "puzzle", "解谜 / 益智", "机关、消除与逻辑关卡",
     ["puzzle", "match 3", "match3", "sokoban", "tetris", "brain teaser", "logic grid"]),
    ("visual_novel", "narrative", "视觉小说", "分支对话、立绘演出与好感度",
     ["visual novel", "galgame", "branching dialogue", "dating sim", "choice menu"]),
    ("text_adventure", "narrative", "文字冒险", "指令解析与交互小说",
     ["text adventure", "interactive fiction", "mud", "parser"]),
    ("party_minigame", "social", "派对 / 小游戏", "短局规则、多人同屏与问答",
     ["party game", "minigame", "mini game", "jackbox", "quiz"]),
    ("generic", "common", "通用", "不绑定具体玩法，任何游戏都能用的组件与工具", []),
]

# slug, 中文名, 说明, 关键词（在仓库名/路径里出现）
CONTEXTS = [
    ("engine_plugin", "引擎插件 / Addon", "作为 Godot 插件安装使用",
     ["addon", "addons", "plugin", "gdextension"]),
    ("editor_tool", "编辑器工具", "EditorPlugin、停靠面板、导入器、关卡编辑器",
     ["editor", "dock", "inspector", "importer", "gizmo", "graph edit", "level builder"]),
    ("framework", "框架 / 库", "可被业务代码调用的通用框架或库",
     ["framework", "library", "core", "event bus", "behaviour tree", "behavior tree", "dependency injection"]),
    ("demo_project", "示例 / 官方 Demo", "官方或社区示例工程",
     ["demo", "demos", "example", "examples", "sample", "tutorial"]),
    ("template", "游戏模板", "可直接起步的工程模板",
     ["template", "boilerplate", "starter", "scaffold"]),
    ("general_code", "未归类代码", "没有命中场景关键词的通用代码", []),
]

_COMBAT = [
    "action_platformer", "shooter", "topdown_action", "roguelike", "rpg",
    "tactical_rpg", "fighting", "tower_defense", "survival", "metroidvania",
]
_ACTION = [
    "action_platformer", "metroidvania", "shooter", "topdown_action", "fighting",
    "stealth", "horror", "racing", "sports", "rhythm",
]
_GENERIC = ["generic"]

# Feature → 游戏种类（人工判定；不绑定玩法的用 _GENERIC）
FEATURE_GENRES = {
    "health": _COMBAT,
    "health_bar": _COMBAT + ["simulation"],
    "hit_flash": _COMBAT,
    "i_frames": _COMBAT,
    "knockback": _COMBAT,
    "stun": _COMBAT,
    "cooldown": _COMBAT,
    "contact_damage": _COMBAT,
    "damage_aura": _COMBAT,
    "attack_emitter": ["shooter", "topdown_action", "tower_defense", "roguelike", "action_platformer", "rts"],
    "projectile": ["shooter", "topdown_action", "tower_defense", "action_platformer", "rts"],
    "death_spawner": ["shooter", "topdown_action", "roguelike", "tower_defense", "action_platformer"],
    "chase_movement": ["stealth", "survival", "topdown_action", "action_platformer", "horror", "roguelike"],
    "patrol_movement": ["stealth", "action_platformer", "topdown_action", "survival", "metroidvania"],
    "player_movement": ["action_platformer", "metroidvania", "topdown_action", "racing"],
    "moving_platform": ["action_platformer", "metroidvania", "puzzle"],
    "collect_pickup": _GENERIC,
    "heal_pickup": _COMBAT + ["survival", "simulation"],
    "openable_door": ["metroidvania", "rpg", "puzzle", "horror", "topdown_action"],
    "trigger_switch": ["metroidvania", "puzzle", "rpg", "topdown_action", "action_platformer"],
    "pedestal_interaction": ["rpg", "puzzle", "metroidvania", "topdown_action"],
    "save_game": ["rpg", "roguelike", "survival", "simulation", "visual_novel", "sandbox"],
    "screen_shake": _ACTION,
    "sfx_pool": _GENERIC,
    "audio_player_pool": _GENERIC,
    "pickable_audio": _GENERIC,
    "state_machine": _GENERIC,
    "condition_gate": _GENERIC,
    "blackboard": _GENERIC,
    "anima_behaviour": _GENERIC,
    "flying_letter": ["visual_novel", "party_minigame", "rpg", "puzzle"],
    "attribute_editor": ["rpg", "tactical_rpg", "roguelike", "strategy", "card_game"],
    "clean_copy": _GENERIC,
    "editor_tooling_ply_vertices": [],
}

# 关键词没命中时的领域兜底（权重 0.4，明确标记 genre_domain_hint，不冒充精确匹配）
_DOMAIN_GENRES = {
    "combat": ["topdown_action", "action_platformer"],
    "movement": ["action_platformer", "metroidvania"],
    "ai": ["topdown_action", "stealth"],
    "animation": ["action_platformer"],
    "input": ["action_platformer", "shooter"],
    "save": ["rpg", "roguelike"],
    "state_machine": ["action_platformer"],
    "network": ["party_minigame", "rts"],
    "audio": ["rhythm"],
}

EVIDENCE_WEIGHT = {
    "DIRECT_EVIDENCE": 1.0,
    "INDIRECT_EVIDENCE": 0.6,
    "POTENTIAL_RELEVANCE": 0.35,
    "AMBIGUOUS": 0.2,
    "NO_SUPPORTED_LINK": 0.0,
}


# ─────────────────────────── 小工具 ───────────────────────────

def die(msg: str) -> None:
    print(f"[kb] ERROR: {msg}", file=sys.stderr)
    raise SystemExit(1)


def norm(text: str) -> str:
    s = (text or "").lower()
    s = re.sub(r"[_\-./\s]+", " ", s)
    s = re.sub(r"[^0-9a-z\u4e00-\u9fff ]+", " ", s)
    return " " + re.sub(r"\s+", " ", s).strip() + " "


def kw_hits(text: str, keywords: list[str]) -> int:
    hits = 0
    for kw in keywords:
        k = norm(kw).strip()
        if k and f" {k} " in text:
            hits += 1
    return hits


def load_json(path: Path):
    if not path.is_file():
        return None
    return json.loads(path.read_text(encoding="utf-8"))


def load_yaml(path: Path):
    if yaml is None:
        die("需要 PyYAML：用 ~/py311/bin/python3 运行，或 pip install pyyaml")
    return yaml.safe_load(path.read_text(encoding="utf-8"))


# ─────────────────────────── 建库 ───────────────────────────

SCHEMA = """
CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE nodes(
  id TEXT PRIMARY KEY,
  kind TEXT NOT NULL,
  name TEXT NOT NULL,
  category_path TEXT NOT NULL DEFAULT '',
  summary TEXT NOT NULL DEFAULT '',
  domain TEXT NOT NULL DEFAULT '',
  mode TEXT NOT NULL DEFAULT '',
  context TEXT NOT NULL DEFAULT '',
  file_path TEXT NOT NULL DEFAULT '',
  url TEXT NOT NULL DEFAULT '',
  license TEXT NOT NULL DEFAULT '',
  stars INTEGER NOT NULL DEFAULT 0,
  lines INTEGER NOT NULL DEFAULT 0,
  sha256 TEXT NOT NULL DEFAULT '',
  weight REAL NOT NULL DEFAULT 1.0,
  payload TEXT NOT NULL DEFAULT '{}'
);
CREATE TABLE edges(
  src TEXT NOT NULL,
  dst TEXT NOT NULL,
  rel TEXT NOT NULL,
  weight REAL NOT NULL DEFAULT 1.0,
  port_type TEXT NOT NULL DEFAULT '',
  note TEXT NOT NULL DEFAULT '',
  PRIMARY KEY(src, dst, rel)
);
CREATE TABLE ports(
  node_id TEXT NOT NULL,
  direction TEXT NOT NULL,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  required INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY(node_id, direction, name, type)
);
CREATE TABLE tags(node_id TEXT NOT NULL, tag TEXT NOT NULL, PRIMARY KEY(node_id, tag));
CREATE INDEX idx_edges_src ON edges(src);
CREATE INDEX idx_edges_dst ON edges(dst);
CREATE INDEX idx_edges_rel ON edges(rel);
CREATE INDEX idx_nodes_kind ON nodes(kind);
CREATE INDEX idx_nodes_cat ON nodes(category_path);
CREATE VIRTUAL TABLE nodes_fts USING fts5(
  id UNINDEXED, name, summary, category_path, tokenize='unicode61'
);
"""


class Builder:
    def __init__(self, con: sqlite3.Connection):
        self.con = con
        self.nodes: dict[str, dict] = {}
        self.edges: dict[tuple, dict] = {}
        self.ports: set[tuple] = set()
        self.tags: set[tuple] = set()
        self.cats: dict[str, str] = {}
        self.counts: Counter = Counter()
        self.missing: Counter = Counter()
        self.node("cat:kb", "category", "kb", "kb", "知识库根节点")
        self.cats["kb"] = "cat:kb"

    # -- 结构 --
    def node(self, nid, kind, name, category_path="", summary="", **kw) -> dict:
        if nid in self.nodes:
            return self.nodes[nid]
        rec = {
            "id": nid, "kind": kind, "name": name,
            "category_path": category_path, "summary": summary,
            "domain": kw.get("domain", ""), "mode": kw.get("mode", ""),
            "context": kw.get("context", ""),
            "file_path": kw.get("file_path", ""), "url": kw.get("url", ""),
            "license": kw.get("license", ""),
            "stars": int(kw.get("stars") or 0), "lines": int(kw.get("lines") or 0),
            "sha256": kw.get("sha256", ""), "weight": float(kw.get("weight") or 1.0),
            "payload": json.dumps(kw.get("payload") or {}, ensure_ascii=False, sort_keys=True),
        }
        self.nodes[nid] = rec
        self.counts[f"node:{kind}"] += 1
        return rec

    def ensure_cat(self, path: str) -> str:
        if not path:
            return "cat:kb"
        if path in self.cats:
            return self.cats[path]
        parent = path.rsplit("/", 1)[0] if "/" in path else "kb"
        pid = self.ensure_cat(parent)
        cid = f"cat:{path}"
        self.node(cid, "category", path.split("/")[-1], "kb/categories",
                  f"分类节点 {path}", payload={"path": path})
        self.cats[path] = cid
        self.edge(cid, pid, "parent")
        return cid

    def categorize(self, nid: str, path: str) -> None:
        cid = self.ensure_cat(path)
        if cid:
            self.edge(cid, nid, "contains")

    def edge(self, src, dst, rel, weight=1.0, port_type="", note="") -> None:
        if src not in self.nodes:
            self.missing[f"src:{src}"] += 1
            return
        if dst not in self.nodes:
            self.missing[f"dst:{dst}"] += 1
            return
        key = (src, dst, rel)
        if key in self.edges:
            self.edges[key]["weight"] = max(self.edges[key]["weight"], float(weight))
            return
        self.edges[key] = {"src": src, "dst": dst, "rel": rel,
                           "weight": float(weight), "port_type": port_type,
                           "note": note}

    def port(self, nid, direction, name, type_, required=1):
        self.ports.add((nid, direction, name, type_, int(required)))

    def tag(self, nid, tag):
        self.tags.add((nid, tag))

    def flush(self):
        con = self.con
        con.executemany(
            "INSERT INTO nodes(id,kind,name,category_path,summary,domain,mode,context,"
            "file_path,url,license,stars,lines,sha256,weight,payload) "
            "VALUES(:id,:kind,:name,:category_path,:summary,:domain,:mode,:context,"
            ":file_path,:url,:license,:stars,:lines,:sha256,:weight,:payload)",
            [self.nodes[k] for k in sorted(self.nodes)],
        )
        con.executemany(
            "INSERT INTO edges(src,dst,rel,weight,port_type,note) VALUES(?,?,?,?,?,?)",
            [(e["src"], e["dst"], e["rel"], e["weight"], e["port_type"], e["note"])
             for e in sorted(self.edges.values(), key=lambda x: (x["src"], x["rel"], x["dst"]))],
        )
        con.executemany(
            "INSERT INTO ports(node_id,direction,name,type,required) VALUES(?,?,?,?,?)",
            sorted(self.ports),
        )
        con.executemany("INSERT INTO tags(node_id,tag) VALUES(?,?)", sorted(self.tags))
        con.execute("INSERT INTO nodes_fts(id,name,summary,category_path) "
                    "SELECT id,name,summary,category_path FROM nodes")
        con.commit()


def _genre_hits(repo: str, repo_path: str) -> dict[str, float]:
    rtext, ptext = norm(repo), norm(repo_path)
    out = {}
    for slug, _group, _label, _summary, kws in GENRES:
        score = 3 * kw_hits(rtext, kws) + kw_hits(ptext, kws)
        if score:
            out[slug] = float(score)
    return out


def _context_hits(repo: str, repo_path: str) -> dict[str, float]:
    rtext, ptext = norm(repo), norm(repo_path)
    out = {}
    for slug, _label, _summary, kws in CONTEXTS:
        if not kws:
            continue
        score = 3 * kw_hits(rtext, kws) + kw_hits(ptext, kws)
        if score:
            out[slug] = float(score)
    return out


def _rebuild(con, db_path: Path) -> dict:
    b = Builder(con)

    # 1) 分类树干 + 种类 + 场景
    for group, label in GROUP_LABELS.items():
        b.node(f"cat:group:{group}", "category", label, f"kb/genre/{group}",
               f"游戏种类分组：{label}", payload={"group": group})
        b.edge(f"cat:group:{group}", "cat:kb", "parent")

    for slug, group, label, summary, _kws in GENRES:
        gid = f"genre:{slug}"
        b.node(gid, "genre", label, f"kb/genre/{group}/{slug}", summary,
               domain=group, payload={"slug": slug, "group": group})
        b.edge(gid, f"cat:group:{group}", "parent")

    for slug, label, summary, _kws in CONTEXTS:
        cid = f"context:{slug}"
        b.node(cid, "context", label, f"kb/context/{slug}", summary,
               payload={"slug": slug})

    # 2) catalog → repo 节点
    catalog = load_yaml(CATALOG_YAML) if CATALOG_YAML.is_file() else None
    entries = (catalog or {}).get("snippets", []) if isinstance(catalog, dict) else []
    if not entries:
        die(f"读不到 catalog 条目：{CATALOG_YAML}")

    repo_stats: dict[str, dict] = {}
    for e in entries:
        repo = str(e.get("repo") or "")
        st = repo_stats.setdefault(repo, {"entries": 0, "stars": 0, "license": "",
                                          "domain": Counter(), "paths": []})
        st["entries"] += 1
        st["stars"] = max(st["stars"], int(e.get("stars") or 0))
        st["license"] = st["license"] or str(e.get("license") or "")
        st["domain"][str(e.get("domain") or "general")] += 1
        st["paths"].append(str(e.get("repo_path") or ""))

    for repo in sorted(repo_stats):
        st = repo_stats[repo]
        rid = f"repo:{repo}"
        domain = st["domain"].most_common(1)[0][0]
        hits = _genre_hits(repo, " ".join(st["paths"][:40]))
        primary = max(hits, key=hits.get) if hits else ""
        b.node(rid, "repo", repo, f"kb/repo/{domain}",
               f"{repo}（{st['entries']} 个片段，{st['stars']}★）",
               domain=domain, context=primary, url=f"https://github.com/{repo}",
               license=st["license"], stars=st["stars"],
               payload={"entries": st["entries"], "domains": dict(st["domain"])})
        for slug, w in hits.items():
            b.edge(rid, f"genre:{slug}", "in_genre", w)
        if not hits:
            for slug in _DOMAIN_GENRES.get(domain, []):
                b.edge(rid, f"genre:{slug}", "in_genre", 0.3)
                b.tag(rid, "genre_domain_hint")
        ctx = _context_hits(repo, "")
        for slug, w in ctx.items():
            b.edge(rid, f"context:{slug}", "has_context", w)

    # 3) catalog → code 节点
    dup_edges = 0
    unique = 0
    for e in sorted(entries, key=lambda x: str(x.get("id"))):
        cid = "code:" + str(e.get("id"))
        domain = str(e.get("domain") or "general")
        repo = str(e.get("repo") or "")
        repo_path = str(e.get("repo_path") or "")
        raw_dup = e.get("duplicate_of")
        dup = "" if str(raw_dup) in ("None", "none", "", "null") else str(raw_dup)
        if not dup:
            unique += 1
        ctx = _context_hits(repo, repo_path) or {"general_code": 0.3}
        primary_ctx = max(ctx, key=ctx.get)
        n = b.node(
            cid, "code", Path(repo_path).name or str(e.get("id")),
            f"kb/code/{domain}",
            f"{repo} :: {repo_path}",
            domain=domain, context=primary_ctx, file_path=repo_path,
            url=str(e.get("source_url") or ""), license=str(e.get("license") or ""),
            stars=int(e.get("stars") or 0), lines=int(e.get("lines") or 0),
            sha256=str(e.get("sha256") or ""),
            payload={"repo": repo, "dup": bool(dup),
                     "parse": str(e.get("parse_status") or ""),
                     "commit": str(e.get("commit_sha") or ""),
                     "provenance": str(e.get("provenance_status") or "")},
        )
        b.edge(cid, f"repo:{repo}", "part_of")
        b.ensure_cat(f"kb/code/{domain}")
        b.edge(cid, f"cat:kb/code/{domain}", "in_category")
        if dup:
            b.edge(cid, "code:" + dup, "duplicate_of")
            dup_edges += 1
        hits = _genre_hits(repo, repo_path)
        for slug, w in hits.items():
            b.edge(cid, f"genre:{slug}", "in_genre", w)
        if not hits:
            for slug in _DOMAIN_GENRES.get(domain, []):
                b.edge(cid, f"genre:{slug}", "in_genre", 0.4)
                b.tag(cid, "genre_domain_hint")
        for slug, w in ctx.items():
            b.edge(cid, f"context:{slug}", "has_context", w)
        if hits:
            b.tag(cid, "genre_matched")

    # 4) Feature / 能力 / 形态
    features = load_json(FEATURE_INDEX) or {}
    lego = load_json(LEGO_INDEX) or {}
    lego_map = {}
    for rec in lego.get("bricks", []) + lego.get("snippets", []):
        if isinstance(rec, dict) and rec.get("id"):
            lego_map[rec["id"]] = rec
    snippet_doc = load_json(SNIPPET_INDEX) or {}
    check = snippet_doc.get("snippet_check") or {}

    b.node("form:brick", "form", "积木", "kb/form/brick",
           "有入口场景 + template.yaml，可进配方、参加联合测试")
    b.node("form:snippet", "form", "知识点", "kb/form/snippet",
           "只有脚本，不生成场景、不进配方，只保证自测可跑")

    cap_domain: dict[str, Counter] = defaultdict(Counter)
    cap_kind: dict[str, str] = {}
    feat_ports: dict[str, dict] = {}
    feats = sorted(features.get("features", []), key=lambda x: x["id"])

    # 先建能力节点（端口类型），否则 provides/requires 边会因缺端点被丢
    for f in feats:
        category = str(f.get("category") or "general")
        for cap in f.get("provides") or []:
            cap_domain[str(cap)][category] += 1
            cap_kind.setdefault(str(cap), "output")
        for cap in f.get("requires") or []:
            cap_domain[str(cap)][category] += 1
            cap_kind.setdefault(str(cap), "input")
    for cap in sorted(cap_domain):
        domain = cap_domain[cap].most_common(1)[0][0]
        b.node("cap:" + cap, "capability", cap, f"kb/capability/{domain}",
               f"能力类型 {cap}", domain=domain,
               payload={"features": sum(cap_domain[cap].values()),
                        "role": cap_kind.get(cap, "")})

    for f in feats:
        fid = str(f["id"])
        meta = lego_map.get(fid, {})
        category = str(f.get("category") or "general")
        mode = str(meta.get("mode") or "")
        provides = [str(x) for x in (f.get("provides") or [])]
        requires = [str(x) for x in (f.get("requires") or [])]
        node_id = f"feature:{fid}"
        b.node(
            node_id, "feature", fid, f"kb/feature/{category}",
            str(meta.get("summary") or ""),
            domain=category, mode=mode, file_path=str(meta.get("entry_scene") or ""),
            payload={
                "provides": provides, "requires": requires,
                "usage": str(meta.get("usage") or ""),
                "self_test": str(meta.get("self_test") or ""),
                "composable": bool(meta.get("composable")),
                "why_not_brick": meta.get("not_composable_reasons") or [],
                "template_signals": meta.get("template_signals") or [],
            },
        )
        if mode:
            b.edge(node_id, f"form:{mode}", "form_of")
        for cap in provides:
            b.edge(node_id, "cap:" + cap, "provides")
            b.port(node_id, "out", cap, "cap:" + cap, 1)
            cap_domain[cap][category] += 1
            cap_kind.setdefault(cap, "output")
        for cap in requires:
            b.edge(node_id, "cap:" + cap, "requires")
            b.port(node_id, "in", cap, "cap:" + cap, 1)
            cap_domain[cap][category] += 1
            cap_kind.setdefault(cap, "input")
        for slug in dict.fromkeys(FEATURE_GENRES.get(fid, [])):
            b.edge(node_id, f"genre:{slug}", "in_genre", 1.0)
        feat_ports[fid] = {"provides": provides, "requires": requires}

    # 5) 种类 → 能力（只保留在该种类内占比 >=50% 的能力，避免每个种类长得一样）
    providers: dict[str, set[str]] = defaultdict(set)
    for feature_id, ports in feat_ports.items():
        for cap in ports["provides"]:
            providers[cap].add(feature_id)
    all_slugs = {s for ids in FEATURE_GENRES.values() for s in ids}
    for slug in sorted(all_slugs):
        genre_feats = {fid for fid, slugs in FEATURE_GENRES.items() if slug in slugs}
        for cap in sorted(providers):
            inter = providers[cap] & genre_feats
            if not inter:
                continue
            share = len(inter) / len(providers[cap])
            if share >= 0.5:
                b.edge(f"genre:{slug}", "cap:" + cap, "uses_capability", share,
                       note=f"{len(inter)}/{len(providers[cap])} 个提供者属于该种类")

    # 6) feature_graph 关系
    graph = load_json(FEATURE_GRAPH) or {}
    rel_map = {"works_with": "composes_with", "commonly_used_with": "composes_with"}
    for e in graph.get("edges", []):
        a, c = f"feature:{e.get('from')}", f"feature:{e.get('to')}"
        rel = rel_map.get(str(e.get("type")), str(e.get("type")))
        b.edge(a, c, rel, 1.0)

    # 7) 端口连线（ComfyUI 语义）
    wires = 0
    for a, pa in feat_ports.items():
        for c, pc in feat_ports.items():
            if a == c:
                continue
            shared = sorted(set(pa["provides"]) & set(pc["requires"]))
            if shared:
                b.edge(f"feature:{a}", f"feature:{c}", "wires_to", float(len(shared)),
                       port_type="cap:" + shared[0],
                       note="端口匹配：" + ", ".join(shared))
                wires += 1
    ids = sorted(feat_ports)
    shares = 0
    for i, a in enumerate(ids):
        for c in ids[i + 1:]:
            shared = sorted(set(feat_ports[a]["provides"]) & set(feat_ports[c]["provides"]))
            if shared:
                b.edge(f"feature:{a}", f"feature:{c}", "shares_capability",
                       float(len(shared)), port_type="cap:" + shared[0],
                       note="共同提供：" + ", ".join(shared))
                shares += 1

    # 8) 外部代码 → Feature 证据
    ext_index = load_json(EXT_INDEX) or {}
    analysis_ids = {str(a.get("analysis_id")): str(a.get("snippet_id") or "")
                    for a in ext_index.get("analyses", []) if isinstance(a, dict)}
    evidence = 0
    for path in sorted(EXT_LINKS.glob("*.json")) if EXT_LINKS.is_dir() else []:
        try:
            link = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        cls = str(link.get("linkage_classification") or "")
        w = EVIDENCE_WEIGHT.get(cls, 0.0)
        if w <= 0:
            continue
        snippet_id = analysis_ids.get(str(link.get("analysis_id")), "")
        fid = str(link.get("feature_id") or "")
        if not snippet_id or not fid:
            continue
        b.edge("code:" + snippet_id, f"feature:{fid}", "evidence_for", w,
               note=f"{cls}（{len(link.get('evidence_items') or [])} 条证据）")
        evidence += 1

    # 9) 配方
    recipes = 0
    if RECIPE_DIR.is_dir():
        for path in sorted(RECIPE_DIR.glob("*.yaml")):
            data = load_yaml(path)
            if not isinstance(data, dict) or not data.get("id"):
                continue
            rid = f"recipe:{data['id']}"
            bricks = [x for x in (data.get("bricks") or []) if isinstance(x, dict)]
            b.node(rid, "recipe", str(data["id"]), "kb/recipe",
                   str(data.get("summary") or ""),
                   payload={"root": data.get("root"), "frames": data.get("frames"),
                            "bricks": [x.get("id") for x in bricks],
                            "checks": len(data.get("checks") or [])})
            caps = set()
            genres = Counter()
            for brick in bricks:
                fid = str(brick.get("id") or "")
                b.edge(rid, f"feature:{fid}", "uses",
                       note=json.dumps({"node": brick.get("node"),
                                        "params": brick.get("params") or {}},
                                       ensure_ascii=False, sort_keys=True))
                caps |= set(feat_ports.get(fid, {}).get("provides", []))
                for slug in FEATURE_GENRES.get(fid, []):
                    genres[slug] += 1
            for cap in sorted(caps):
                b.edge(rid, "cap:" + cap, "covers")
            for slug, n in genres.items():
                b.edge(rid, f"genre:{slug}", "in_genre", float(n))
            recipes += 1

    b.flush()

    meta = {
        "schema": SCHEMA_VERSION,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "catalog_entries": str(len(entries)),
        "catalog_unique": str(unique),
        "catalog_duplicates": str(dup_edges),
        "features": str(len(features.get("features", []))),
        "recipes": str(recipes),
        "wires_to": str(wires),
        "shares_capability": str(shares),
        "evidence_for": str(evidence),
        "db_bytes": str(db_path.stat().st_size if db_path.exists() else 0),
    }
    con.executemany("INSERT OR REPLACE INTO meta(key,value) VALUES(?,?)",
                    sorted(meta.items()))
    con.commit()
    con.execute("ANALYZE")
    con.execute("VACUUM")
    con.commit()
    summary = {
        "meta": meta,
        "nodes": dict(sorted(b.counts.items())),
        "edges": dict(sorted(Counter(e["rel"] for e in b.edges.values()).items())),
        "missing_refs": dict(b.missing.most_common(10)),
    }
    return summary


def cmd_build(args) -> int:
    db_path = Path(args.db).resolve() if args.db else DEFAULT_DB
    db_path.parent.mkdir(parents=True, exist_ok=True)
    if db_path.exists():
        db_path.unlink()
    con = sqlite3.connect(db_path)
    con.row_factory = sqlite3.Row
    con.executescript(SCHEMA)
    summary = _rebuild(con, db_path)
    # meta.db_bytes 在插入后才准确，再刷一次
    con.execute("INSERT OR REPLACE INTO meta(key,value) VALUES('db_bytes',?)",
                (str(db_path.stat().st_size),))
    con.commit()
    n_nodes = con.execute("SELECT COUNT(*) FROM nodes").fetchone()[0]
    n_edges = con.execute("SELECT COUNT(*) FROM edges").fetchone()[0]
    n_ports = con.execute("SELECT COUNT(*) FROM ports").fetchone()[0]
    print(f"KB BUILD: {n_nodes} nodes, {n_edges} edges, {n_ports} ports -> {db_path}")
    for k, v in sorted(summary["nodes"].items()):
        print(f"  {k:18s} {v}")
    print("  edges by rel:")
    for k, v in sorted(summary["edges"].items(), key=lambda kv: -kv[1]):
        print(f"    {k:20s} {v}")
    if summary["missing_refs"]:
        print("  missing refs (top):")
        for k, v in summary["missing_refs"].items():
            print(f"    {v:4d}  {k}")
    doc = write_doc(con, db_path)
    idx = write_index(con, db_path)
    print(f"KB DOC: {doc}")
    print(f"KB INDEX: {idx}")
    con.close()
    return 0


# ─────────────────────────── 导出 ───────────────────────────

def _counts(con):
    return {r["kind"]: r["n"] for r in con.execute(
        "SELECT kind, COUNT(*) AS n FROM nodes GROUP BY kind ORDER BY n DESC")}


def _genre_rows(con):
    sql = """
    SELECT g.id, g.name, g.summary,
      (SELECT COUNT(*) FROM edges e JOIN nodes n ON n.id=e.src
        WHERE e.dst=g.id AND e.rel='in_genre' AND n.kind='code') AS code_n,
      (SELECT COUNT(*) FROM edges e JOIN nodes n ON n.id=e.src
        WHERE e.dst=g.id AND e.rel='in_genre' AND n.kind='feature') AS feature_n,
      (SELECT COUNT(*) FROM edges e JOIN nodes n ON n.id=e.src
        WHERE e.dst=g.id AND e.rel='in_genre' AND n.kind='recipe') AS recipe_n
    FROM nodes g WHERE g.kind='genre'
    ORDER BY code_n DESC, feature_n DESC, g.name
    """
    return [dict(r) for r in con.execute(sql)]


def _genre_caps(con, gid, limit=4):
    rows = con.execute(
        "SELECT dst, weight FROM edges WHERE src=? AND rel='uses_capability' "
        "ORDER BY weight DESC LIMIT ?", (gid, limit)).fetchall()
    return [r["dst"].split(":", 1)[1] for r in rows]


def adjacency(con):
    adj = defaultdict(list)
    for r in con.execute("SELECT src,dst,rel FROM edges"):
        adj[r["src"]].append((r["dst"], r["rel"]))
        adj[r["dst"]].append((r["src"], r["rel"]))
    return adj


def shortest_path(con, a, b, max_depth=8):
    if a not in {r[0] for r in con.execute("SELECT id FROM nodes WHERE id=?", (a,))}:
        return None
    if a == b:
        return []
    adj = adjacency(con)
    prev = {a: None}
    queue = deque([(a, 0)])
    while queue:
        cur, depth = queue.popleft()
        if depth >= max_depth:
            continue
        for nxt, rel in sorted(adj.get(cur, [])):
            if nxt in prev:
                continue
            prev[nxt] = (cur, rel)
            if nxt == b:
                path = []
                node = b
                while prev[node]:
                    parent, r = prev[node]
                    path.append((parent, r, node))
                    node = parent
                return list(reversed(path))
            queue.append((nxt, depth + 1))
    return None


def _name(con, nid):
    row = con.execute("SELECT name, kind FROM nodes WHERE id=?", (nid,)).fetchone()
    if not row:
        return nid
    return f"{row['name']} [{row['kind']}]"


def write_doc(con, db_path: Path) -> Path:
    meta = {r["key"]: r["value"] for r in con.execute("SELECT key,value FROM meta")}
    kinds = _counts(con)
    rels = {r["rel"]: r["n"] for r in con.execute(
        "SELECT rel, COUNT(*) n FROM edges GROUP BY rel ORDER BY n DESC")}
    genres = _genre_rows(con)
    domains = [(r["domain"], r["n"]) for r in con.execute(
        "SELECT domain, COUNT(*) n FROM nodes WHERE kind='code' GROUP BY domain "
        "ORDER BY n DESC LIMIT 14")]
    top_caps = [(r["type"].split(":", 1)[1], r["n"]) for r in con.execute(
        "SELECT type, COUNT(*) n FROM ports GROUP BY type ORDER BY n DESC LIMIT 14")]
    contexts = [(r["label"], r["n"]) for r in con.execute(
        "SELECT c.name AS label, COUNT(*) n FROM nodes n "
        "JOIN nodes c ON c.id='context:'||n.context "
        "WHERE n.kind='code' GROUP BY n.context ORDER BY n DESC")]
    wires = con.execute(
        "SELECT src,dst,note FROM edges WHERE rel='wires_to' "
        "ORDER BY weight DESC, src LIMIT 8").fetchall()
    recipes = [dict(r) for r in con.execute(
        "SELECT id, name, summary FROM nodes WHERE kind='recipe' ORDER BY name")]

    lines = []
    add = lines.append
    add("# 知识点知识库（KNOWLEDGE）")
    add("")
    add("> 按**游戏种类**整理的知识点数据库。落地为 SQLite，结构借鉴 ComfyUI：")
    add("> 节点（node）+ 类型化端口（port）+ 连线（edge）。分类节点是树，能力/证据/连线是网。")
    add("")
    add(f"- 数据库：`.ai/knowledge/godot_knowledge.db`（{int(meta.get('db_bytes', 0)) / 1048576:.1f} MB，"
        f"schema `{meta.get('schema', SCHEMA_VERSION)}`）")
    add(f"- 构建时间：{meta.get('generated_at', '')}")
    add(f"- 规模：**{sum(kinds.values())} 个节点 / {sum(rels.values())} 条边 / "
        f"{con.execute('SELECT COUNT(*) FROM ports').fetchone()[0]} 个端口**")
    add("")
    add("## 三种形态，各有各的位置")
    add("")
    add("| 形态 | 判定 | 参与配方 | 联合测试 | 本库中的位置 |")
    add("| --- | --- | --- | --- | --- |")
    add(f"| 积木 brick | 有入口场景 + template.yaml | ✅ | ✅ | `kind='feature'`，`mode='brick'` |")
    add(f"| 知识点 snippet | 只有脚本 | ❌ | 只跑自身 self_test | `kind='feature'`，`mode='snippet'` |")
    add(f"| 代码片段 code | 外部仓库收录的原始实现 | ❌ | 只做静态 parse | `kind='code'` + `evidence_for` 弱证据 |")
    add("")
    add("## 按游戏种类")
    add("")
    add("每个种类是一个 `genre` 节点，挂在 动作/角色扮演/策略/模拟/解谜/叙事/社交 分组下；")
    add("代码片段按仓库名 + 路径关键词多标签挂接（同一条代码可以属于多个种类，这就是网状）；")
    add("纯领域代码（如 `combat`）在没有关键词命中时，会以 `genre_domain_hint`、权重 0.4 兜底挂到相关种类。")
    add("")
    add("因此「代码知识点」一列是「关键词命中 + 领域兜底」的总数，精确命中可用 `in_genre` 边的 weight 过滤。")
    add("")
    add("| 游戏种类 | 说明 | 代码知识点 | 积木/知识点 | 配方 | 主要能力 |")
    add("| --- | --- | ---: | ---: | ---: | --- |")
    for g in genres:
        caps = "、".join(f"`{c}`" for c in _genre_caps(con, g["id"])) or "—"
        add(f"| {g['name']} | {g['summary']} | {g['code_n']} | {g['feature_n']} | "
            f"{g['recipe_n']} | {caps} |")
    add("")
    add("## 领域分布（代码节点）")
    add("")
    add("| 领域 | 片段数 |")
    add("| --- | ---: |")
    for d, n in domains:
        add(f"| `{d}` | {n} |")
    add("")
    add("## 端口：能力类型就是连线类型")
    add("")
    add("Feature 的 `provides` 是输出端口，`requires` 是输入端口，类型都是 `capability` 节点。")
    add("两端类型相同即可连线，和 ComfyUI 的 IMAGE/LATENT 端口一个道理。")
    add("")
    add("| 能力类型（端口） | 端口数 |")
    add("| --- | ---: |")
    for c, n in top_caps:
        add(f"| `{c}` | {n} |")
    add("")
    add("### 自动推出的可连线")
    add("")
    add("`wires_to` 边：A 的输出能力正好是 B 的输入需求。")
    add("")
    if wires:
        add("| 输出方 | → | 输入方 | 匹配 |")
        add("| --- | --- | --- | --- |")
        for w in wires:
            add(f"| {_name(con, w['src'])} | → | {_name(con, w['dst'])} | {w['note']} |")
    else:
        add("_当前 Feature 的 requires 基本为空，所以没有可推出的连线；补 requires 后会自动出现。_")
    add("")
    add("## 使用场景（代码节点的落地判断）")
    add("")
    add("| 场景 | 片段数 |")
    add("| --- | ---: |")
    for name, n in contexts:
        add(f"| {name} | {n} |")
    add("")
    add("## 配方")
    add("")
    if recipes:
        add("| 配方 | 说明 |")
        add("| --- | --- |")
        for r in recipes:
            add(f"| `{r['name']}` | {r['summary']} |")
    else:
        add("_暂无配方_")
    add("")
    add("## 网状导航示例")
    add("")
    examples = [("feature:projectile", "recipe:hazard_pod"),
                ("genre:shooter", "feature:health"),
                ("genre:roguelike", "cap:death_event")]
    ev = con.execute(
        "SELECT src FROM edges WHERE rel='evidence_for' AND weight>0 "
        "ORDER BY weight DESC, src LIMIT 1").fetchone()
    if ev:
        examples.insert(0, (ev["src"], "feature:health"))
    for a, b in examples:
        path = shortest_path(con, a, b)
        if not path:
            continue
        chain = " → ".join([_name(con, a)] + [f"{_name(con, n)}" for _p, _r, n in path])
        add(f"- `{a}` 到 `{b}`：{len(path)} 跳")
        add(f"  - {chain}")
    add("")
    add("## 命令")
    add("")
    add("```bash")
    add("export GODOT_BIN=$HOME/work/godot")
    add("~/py311/bin/python3 tools/godot_kb.py build      # 重建数据库 + 本文件 + JSON 索引")
    add("~/py311/bin/python3 tools/godot_kb.py stats")
    add("~/py311/bin/python3 tools/godot_kb.py search \"dash\"")
    add("~/py311/bin/python3 tools/godot_kb.py genre shooter")
    add("~/py311/bin/python3 tools/godot_kb.py genre all")
    add("~/py311/bin/python3 tools/godot_kb.py node feature:health")
    add("~/py311/bin/python3 tools/godot_kb.py neighbors feature:health --rel provides")
    add("~/py311/bin/python3 tools/godot_kb.py tree kb/genre/action")
    add("~/py311/bin/python3 tools/godot_kb.py path feature:health genre:roguelike")
    add("~/py311/bin/python3 tools/godot_kb.py compose health")
    add("```")
    add("")
    add("## 数据来源与维护")
    add("")
    add("| 来源 | 用途 |")
    add("| --- | --- |")
    add("| `.ai/skills/foundation/godot-gdscript/code_library/catalog.yaml` | 8570 条外部代码片段 |")
    add("| `.ai/context/feature_index.json` | Feature 能力端口与依赖 |")
    add("| `.ai/context/lego_index.json` / `snippet_index.json` | 形态、用法、自测 |")
    add("| `.ai/context/feature_graph.json` | Feature 关系 |")
    add("| `.ai/learning/external_code/feature_links/` | 代码 → Feature 弱证据 |")
    add("| `lego/*.yaml` | 配方 |")
    add("")
    add("数据库是**生成物**：由 `tools/godot_kb.py build` 全量重建，不手工改。")
    add("`Features/LEGO.md` 只讲积木，`Features/SNIPPETS.md` 只讲知识点，")
    add("本文件负责「按游戏种类找东西」和「看它们怎么连」。")
    add("")
    DOC_PATH.write_text("\n".join(lines), encoding="utf-8")
    return DOC_PATH


def write_index(con, db_path: Path) -> Path:
    meta = {r["key"]: r["value"] for r in con.execute("SELECT key,value FROM meta")}
    kinds = _counts(con)
    genres = []
    for g in _genre_rows(con):
        genres.append({
            "slug": g["id"].split(":", 1)[1],
            "label": g["name"],
            "group": con.execute("SELECT domain FROM nodes WHERE id=?", (g["id"],)).fetchone()[0],
            "code": g["code_n"], "features": g["feature_n"], "recipes": g["recipe_n"],
            "capabilities": _genre_caps(con, g["id"], 6),
        })
    caps = [{"id": r["id"].split(":", 1)[1], "features": r["n"]}
            for r in con.execute(
                "SELECT dst AS id, COUNT(*) n FROM edges WHERE rel='provides' "
                "GROUP BY dst ORDER BY n DESC")]
    contexts = [{"slug": r["slug"], "code": r["n"]} for r in con.execute(
        "SELECT context AS slug, COUNT(*) n FROM nodes WHERE kind='code' "
        "GROUP BY context ORDER BY n DESC")]
    payload = {
        "schema": SCHEMA_VERSION,
        "generated_at": meta.get("generated_at", ""),
        "db": str(db_path.relative_to(ROOT)).replace("\\", "/"),
        "db_bytes": int(meta.get("db_bytes", 0)),
        "nodes_total": sum(kinds.values()),
        "edges_total": con.execute("SELECT COUNT(*) FROM edges").fetchone()[0],
        "kinds": kinds,
        "rels": {r["rel"]: r["n"] for r in con.execute(
            "SELECT rel, COUNT(*) n FROM edges GROUP BY rel ORDER BY n DESC")},
        "genres": genres,
        "capabilities": caps,
        "contexts": contexts,
        "recipes": [dict(r) for r in con.execute(
            "SELECT name, summary FROM nodes WHERE kind='recipe' ORDER BY name")],
        "note": "由 tools/godot_kb.py build 生成，勿手工维护。",
    }
    INDEX_PATH.parent.mkdir(parents=True, exist_ok=True)
    INDEX_PATH.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
                          encoding="utf-8")
    return INDEX_PATH


# ─────────────────────────── 查询命令 ───────────────────────────

def open_db(args):
    path = Path(args.db).resolve() if getattr(args, "db", None) else DEFAULT_DB
    if not path.is_file():
        die(f"数据库不存在：{path}（先跑 build）")
    con = sqlite3.connect(path)
    con.row_factory = sqlite3.Row
    return con


def cmd_stats(args) -> int:
    con = open_db(args)
    meta = {r["key"]: r["value"] for r in con.execute("SELECT key,value FROM meta")}
    print(f"KB {meta.get('schema')}  built {meta.get('generated_at')}  "
          f"{int(meta.get('db_bytes', 0)) / 1048576:.1f} MB")
    print("\nnodes:")
    for k, n in _counts(con).items():
        print(f"  {k:12s} {n:6d}")
    print("\nedges:")
    for r in con.execute("SELECT rel, COUNT(*) n FROM edges GROUP BY rel ORDER BY n DESC"):
        print(f"  {r['rel']:20s} {r['n']:6d}")
    print("\ngenres:")
    for g in _genre_rows(con)[:12]:
        print(f"  {g['name']:12s} code={g['code_n']:5d} feature={g['feature_n']:3d} "
              f"recipe={g['recipe_n']}")
    orphan = con.execute(
        "SELECT COUNT(*) FROM nodes WHERE kind='code' AND id NOT IN "
        "(SELECT src FROM edges WHERE rel='in_genre')").fetchone()[0]
    total_code = con.execute("SELECT COUNT(*) FROM nodes WHERE kind='code'").fetchone()[0]
    hints = con.execute(
        "SELECT COUNT(*) FROM tags WHERE tag='genre_domain_hint'").fetchone()[0]
    exact = con.execute(
        "SELECT COUNT(*) FROM nodes WHERE kind='code' AND id IN "
        "(SELECT src FROM edges WHERE rel='in_genre' AND weight>=1)").fetchone()[0]
    print(f"\ncode 覆盖种类: {total_code - orphan}/{total_code} "
          f"({(total_code - orphan) / max(total_code, 1):.0%})；未匹配 {orphan}")
    print(f"  其中关键词精确命中 {exact}，领域兜底 {hints}")
    con.close()
    return 0


def cmd_search(args) -> int:
    con = open_db(args)
    q = args.query.strip()
    kind = args.kind
    limit = args.limit
    rows = []
    if re.search(r"[\u4e00-\u9fff]", q):
        sql = ("SELECT id,name,kind,summary,category_path FROM nodes "
               "WHERE (name LIKE ? OR summary LIKE ?)")
        params = [f"%{q}%", f"%{q}%"]
        if kind:
            sql += " AND kind=?"
            params.append(kind)
        rows = con.execute(sql + " ORDER BY kind, name LIMIT ?", (*params, limit)).fetchall()
    else:
        terms = [t for t in re.findall(r"[0-9A-Za-z_]+", q) if t]
        if not terms:
            die("查询为空")
        fts = " AND ".join(f'"{t}"*' for t in terms)
        sql = ("SELECT n.id,n.name,n.kind,n.summary,n.category_path FROM nodes_fts f "
               "JOIN nodes n ON n.id=f.id WHERE nodes_fts MATCH ?")
        params = [fts]
        if kind:
            sql += " AND n.kind=?"
            params.append(kind)
        try:
            rows = con.execute(sql + " ORDER BY n.kind, n.name LIMIT ?",
                               (*params, limit)).fetchall()
        except sqlite3.OperationalError as exc:
            die(f"FTS 查询失败：{exc}")
    print(f"SEARCH {q!r}: {len(rows)} hit(s)")
    for r in rows:
        print(f"  [{r['kind']}] {r['id']}")
        print(f"      {r['summary'][:110]}  ({r['category_path']})")
    con.close()
    return 0


def _print_node(con, nid, show_edges=True):
    row = con.execute("SELECT * FROM nodes WHERE id=?", (nid,)).fetchone()
    if not row:
        return False
    print(f"{row['id']}  [{row['kind']}] {row['name']}")
    if row["mode"]:
        print(f"  mode      : {row['mode']}")
    if row["category_path"]:
        print(f"  category  : {row['category_path']}")
    if row["summary"]:
        print(f"  summary   : {row['summary']}")
    if row["domain"]:
        print(f"  domain    : {row['domain']}")
    if row["file_path"]:
        print(f"  path      : {row['file_path']}")
    if row["url"]:
        print(f"  url       : {row['url']}")
    if row["license"]:
        print(f"  license   : {row['license']}  stars={row['stars']} lines={row['lines']}")
    payload = json.loads(row["payload"] or "{}")
    if payload:
        print(f"  payload   : {json.dumps(payload, ensure_ascii=False)[:400]}")
    ports = con.execute(
        "SELECT direction,name,type,required FROM ports WHERE node_id=? "
        "ORDER BY direction,name", (nid,)).fetchall()
    if ports:
        print("  ports:")
        for p in ports:
            print(f"    {p['direction']:3s} {p['name']}  ({p['type']})")
    if show_edges:
        out = con.execute(
            "SELECT rel,dst,weight,note FROM edges WHERE src=? ORDER BY rel,dst LIMIT 30",
            (nid,)).fetchall()
        inc = con.execute(
            "SELECT rel,src,weight,note FROM edges WHERE dst=? ORDER BY rel,src LIMIT 30",
            (nid,)).fetchall()
        if out:
            print("  →:")
            for e in out:
                extra = f"  {e['note']}" if e["note"] else ""
                print(f"    -[{e['rel']}]-> {e['dst']}{extra}")
        if inc:
            print("  ←:")
            for e in inc:
                extra = f"  {e['note']}" if e["note"] else ""
                print(f"    <-[{e['rel']}]- {e['src']}{extra}")
    return True


def cmd_node(args) -> int:
    con = open_db(args)
    nid = args.id
    if not _print_node(con, nid):
        matches = con.execute(
            "SELECT id FROM nodes WHERE name=? OR name LIKE ? LIMIT 10",
            (nid, f"%{nid}%")).fetchall()
        if not matches:
            die(f"找不到节点 {nid}")
        print(f"未找到 {nid}，相近节点：")
        for m in matches:
            print("  " + m["id"])
        con.close()
        return 1
    con.close()
    return 0


def cmd_neighbors(args) -> int:
    con = open_db(args)
    if not con.execute("SELECT 1 FROM nodes WHERE id=?", (args.id,)).fetchone():
        die(f"找不到节点 {args.id}")
    rel_filter = f" AND rel='{args.rel}'" if args.rel else ""
    rows = con.execute(
        "SELECT rel,dst AS other,weight,note,'out' AS dir FROM edges WHERE src=? " + rel_filter +
        " UNION ALL SELECT rel,src,weight,note,'in' FROM edges WHERE dst=? " + rel_filter +
        " ORDER BY rel, other LIMIT ?", (args.id, args.id, args.limit)).fetchall()
    print(f"NEIGHBORS {args.id}: {len(rows)}")
    for r in rows:
        mark = "→" if r["dir"] == "out" else "←"
        extra = f"  {r['note']}" if r["note"] else ""
        print(f"  {mark} [{r['rel']}] {r['other']}  (w={r['weight']:.2f}){extra}")
    con.close()
    return 0


def cmd_genre(args) -> int:
    con = open_db(args)
    genres = _genre_rows(con)
    if args.slug in ("all", "*"):
        print(f"GENRES: {len(genres)}")
        for g in genres:
            print(f"  {g['id']:28s} code={g['code_n']:5d} feature={g['feature_n']:3d} "
                  f"recipe={g['recipe_n']}  {g['summary']}")
        con.close()
        return 0
    gid = args.slug if args.slug.startswith("genre:") else f"genre:{args.slug}"
    row = con.execute("SELECT * FROM nodes WHERE id=?", (gid,)).fetchone()
    if not row:
        die(f"没有这个游戏种类：{args.slug}（用 genre all 看列表）")
    print(f"{row['name']}  ({gid})")
    print(f"  {row['summary']}")
    caps = _genre_caps(con, gid, 10)
    print("  能力: " + ("、".join(caps) if caps else "—"))
    feats = con.execute(
        "SELECT n.id,n.name,n.mode FROM edges e JOIN nodes n ON n.id=e.src "
        "WHERE e.dst=? AND e.rel='in_genre' AND n.kind='feature' "
        "ORDER BY n.mode, n.name", (gid,)).fetchall()
    print(f"\n  Feature ({len(feats)}):")
    for f in feats:
        print(f"    [{f['mode'] or '?'}] {f['name']}")
    recipes = con.execute(
        "SELECT n.name FROM edges e JOIN nodes n ON n.id=e.src "
        "WHERE e.dst=? AND e.rel='in_genre' AND n.kind='recipe' ORDER BY n.name",
        (gid,)).fetchall()
    if recipes:
        print(f"\n  配方 ({len(recipes)}): " + "、".join(r["name"] for r in recipes))
    doms = con.execute(
        "SELECT n.domain d, COUNT(*) c FROM edges e JOIN nodes n ON n.id=e.src "
        "WHERE e.dst=? AND e.rel='in_genre' AND n.kind='code' "
        "GROUP BY d ORDER BY c DESC LIMIT 8", (gid,)).fetchall()
    if doms:
        print("\n  代码领域: " + "、".join(f"{r['d']}={r['c']}" for r in doms))
    samples = con.execute(
        "SELECT n.id,n.summary FROM edges e JOIN nodes n ON n.id=e.src "
        "WHERE e.dst=? AND e.rel='in_genre' AND n.kind='code' "
        "ORDER BY e.weight DESC, n.name LIMIT ?", (gid, args.limit)).fetchall()
    print(f"\n  代码样例 (top {len(samples)}):")
    for s in samples:
        print(f"    {s['summary']}")
    con.close()
    return 0


def cmd_tree(args) -> int:
    con = open_db(args)
    prefix = args.prefix.strip("/")
    root = f"cat:{prefix}"
    if not con.execute("SELECT 1 FROM nodes WHERE id=?", (root,)).fetchone():
        die(f"没有这个分类：{prefix}")
    print(prefix)

    def walk(node_id, depth):
        rows = con.execute(
            "SELECT n.id,n.name,n.kind FROM edges e JOIN nodes n ON n.id=e.src "
            "WHERE e.dst=? AND e.rel='parent' ORDER BY n.name", (node_id,)).fetchall()
        for r in rows:
            print("  " * depth + f"- {r['name']}  [{r['kind']}]")
            if depth < args.depth:
                walk(r["id"], depth + 1)

    walk(root, 1)
    con.close()
    return 0


def cmd_path(args) -> int:
    con = open_db(args)
    path = shortest_path(con, args.src, args.dst, args.max_depth)
    if path is None:
        print(f"NO PATH {args.src} -> {args.dst} (max_depth={args.max_depth})")
        con.close()
        return 1
    print(f"PATH {args.src} -> {args.dst}: {len(path)} hop(s)")
    print(f"  {_name(con, args.src)}")
    for _p, rel, nxt in path:
        print(f"    -[{rel}]-> {_name(con, nxt)}")
    con.close()
    return 0


def cmd_compose(args) -> int:
    con = open_db(args)
    if args.feature:
        fid = args.feature if args.feature.startswith("feature:") else f"feature:{args.feature}"
        if not con.execute("SELECT 1 FROM nodes WHERE id=?", (fid,)).fetchone():
            die(f"找不到 Feature：{args.feature}")
        ids = [fid]
    else:
        ids = [r["id"] for r in con.execute(
            "SELECT id FROM nodes WHERE kind='feature' ORDER BY name")]
    printed = 0
    for nid in ids:
        out = [r["type"].split(":", 1)[1] for r in con.execute(
            "SELECT type FROM ports WHERE node_id=? AND direction='out'", (nid,))]
        inn = [r["type"].split(":", 1)[1] for r in con.execute(
            "SELECT type FROM ports WHERE node_id=? AND direction='in'", (nid,))]
        wires = con.execute(
            "SELECT dst,note FROM edges WHERE src=? AND rel='wires_to' ORDER BY dst",
            (nid,)).fetchall()
        inc = con.execute(
            "SELECT src,note FROM edges WHERE dst=? AND rel='wires_to' ORDER BY src",
            (nid,)).fetchall()
        name = con.execute("SELECT name,mode FROM nodes WHERE id=?", (nid,)).fetchone()
        print(f"{name['name']} [{name['mode'] or 'feature'}]")
        print(f"  out: {', '.join(out) or '—'}")
        print(f"  in : {', '.join(inn) or '—'}")
        for w in wires:
            print(f"  → {w['dst']}  ({w['note']})")
        for w in inc:
            print(f"  ← {w['src']}  ({w['note']})")
        printed += 1
    print(f"\nCOMPOSE: {printed} feature(s)")
    con.close()
    return 0


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="Godot 知识点知识库（SQLite / 节点-端口-边）")
    sub = p.add_subparsers(dest="cmd", required=True)

    def common(sp):
        sp.add_argument("--db", default="", help=f"数据库路径（默认 {DEFAULT_DB}）")

    sp = sub.add_parser("build", help="全量重建 SQLite + KNOWLEDGE.md + JSON 索引")
    common(sp)
    sp.set_defaults(func=cmd_build)

    sp = sub.add_parser("stats", help="规模统计")
    common(sp)
    sp.set_defaults(func=cmd_stats)

    sp = sub.add_parser("search", help="全文搜索")
    common(sp)
    sp.add_argument("query")
    sp.add_argument("--kind", default="", help="限定 kind：code/feature/capability/genre/recipe/repo")
    sp.add_argument("--limit", type=int, default=15)
    sp.set_defaults(func=cmd_search)

    sp = sub.add_parser("node", help="查看节点详情、端口与邻边")
    common(sp)
    sp.add_argument("id")
    sp.set_defaults(func=cmd_node)

    sp = sub.add_parser("neighbors", help="查看邻边")
    common(sp)
    sp.add_argument("id")
    sp.add_argument("--rel", default="")
    sp.add_argument("--limit", type=int, default=40)
    sp.set_defaults(func=cmd_neighbors)

    sp = sub.add_parser("genre", help="按游戏种类浏览（all 列出全部）")
    common(sp)
    sp.add_argument("slug")
    sp.add_argument("--limit", type=int, default=8)
    sp.set_defaults(func=cmd_genre)

    sp = sub.add_parser("tree", help="分类树")
    common(sp)
    sp.add_argument("prefix", nargs="?", default="kb")
    sp.add_argument("--depth", type=int, default=3)
    sp.set_defaults(func=cmd_tree)

    sp = sub.add_parser("path", help="网状最短路径")
    common(sp)
    sp.add_argument("src")
    sp.add_argument("dst")
    sp.add_argument("--max-depth", type=int, default=8)
    sp.set_defaults(func=cmd_path)

    sp = sub.add_parser("compose", help="按端口类型看可连线（ComfyUI 语义）")
    common(sp)
    sp.add_argument("feature", nargs="?", default="")
    sp.set_defaults(func=cmd_compose)

    return p


def main() -> int:
    args = build_parser().parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
