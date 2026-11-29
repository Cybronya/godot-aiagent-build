#!/usr/bin/env python3
"""godot_selflearn.py — 云端自学习回路（搜索 → 学习 → 升级可复用资产）。

一轮 cycle：
  1. 读 distill.json，按「高分片段数」找最弱能力域（gap）；
  2. 用 gap 关键词在 GitHub 搜索新的 GDScript 仓库（跳过已收集/已尝试）；
  3. github_collector.py fetch → catalog → check（headless 真 parse）；
  4. godot_distill.py 重新蒸馏，得到新增片段与覆盖变化；
  5. 从新增的 parse-OK 高分片段里挑最强的，机械升级为 Features/<name>/：
     移除 class_name（避免全局类冲突）、保留出处/许可证、生成可运行自测；
     自测不通过就回滚，绝不把坏代码留在资产库；
  6. 把本轮结论写进 code_library/SELFLEARN.md + SELFLEARN.json（供下一轮决策）。

用法：
    python3 godot_selflearn.py status
    python3 godot_selflearn.py cycle [--repos 2] [--promote 1]
                                     [--min-stars 100] [--min-score 55]
                                     [--gaps 3] [--min-strong 10]
                                     [--dry-run] [--token TOKEN]
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
SKILL_DIR = SCRIPT_DIR.parent
LIB_DIR = SKILL_DIR / "code_library"
REFERENCES_DIR = LIB_DIR / "references"
SOURCES_DIR = LIB_DIR / "sources"
DISTILL_JSON = LIB_DIR / "distill.json"
STATE_JSON = LIB_DIR / "SELFLEARN.json"
REPORT_MD = LIB_DIR / "SELFLEARN.md"

COLLECTOR = SCRIPT_DIR / "github_collector.py"
DISTILLER = SCRIPT_DIR / "godot_distill.py"

sys.path.insert(0, str(SCRIPT_DIR))
import github_collector as gc  # noqa: E402
import godot_distill as gd  # noqa: E402

# gap → GitHub 搜索词（能力域名本身太泛，用更容易命中仓库的描述词）
GAP_QUERY = {
    "modding": ("mod loader", "mod manager", "modding"),
    "editor_tooling": ("editor plugin", "godot plugin editor"),
    "combat_health": ("health damage", "combat system"),
    "audio": ("audio manager", "sound effects"),
    "ai_pathfinding": ("pathfinding", "navigation agent"),
    "network": ("multiplayer", "network sync"),
    "save_load": ("save system", "save game"),
    "inventory_items": ("inventory system", "item pickup"),
    "procedural": ("procedural generation", "terrain generator"),
    "data_resource": ("custom resource", "data resource"),
    "state_machine": ("state machine", "fsm"),
    "camera": ("camera",), "animation": ("animation",),
    "movement": ("movement",), "input": ("input",),
    "ui": ("ui",), "debug": ("debug",),
}

# 搜索结果相关性门禁：仓库名/描述必须命中，避免 "plugin" 把广告 SDK 当成编辑器工具
GAP_RELEVANCE = {
    "modding": re.compile(r"mod[ _-]?(loader|manager|ding|support)|\bmods?\b"),
    "editor_tooling": re.compile(r"editor|plugin|tool"),
    "combat_health": re.compile(r"health|damage|hurtbox|hitbox|combat"),
    "audio": re.compile(r"audio|sound|music|sfx"),
    "ai_pathfinding": re.compile(r"pathfind|navigation|astar|steer"),
    "network": re.compile(r"multiplayer|network|netcode"),
    "save_load": re.compile(r"save|serializ|persist"),
    "inventory_items": re.compile(r"inventory|item|pickup|loot"),
    "procedural": re.compile(r"procedural|terrain|generat"),
    "data_resource": re.compile(r"resource|data|registry"),
}

# gap → 片段正文里应有的证据词，用来把升级产物归到正确的能力域
GAP_EVIDENCE = {
    "modding": ("mod", "modloader", "mod_loader"),
    "editor_tooling": ("editor", "@tool", "EditorPlugin"),
    "combat_health": ("health", "damage", "hitbox", "hurtbox"),
    "audio": ("audio", "sound", "sfx", "bus"),
    "ai_pathfinding": ("pathfind", "navigation", "astar", "steer"),
    "network": ("multiplayer", "rpc", "peer"),
    "save_load": ("save", "load", "serialize", "persist"),
    "inventory_items": ("inventory", "item", "pickup"),
}


def now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def today() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%d")


def log(msg: str) -> None:
    print(msg, flush=True)


def godot_bin() -> str:
    env = os.environ.get("GODOT_BIN")
    if env:
        return env
    home = Path.home() / "work" / "godot"
    if home.is_file():
        return str(home)
    return gc.GODOT_BIN


def python_bin() -> str:
    return sys.executable or "python3"


def read_json(path: Path) -> dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {}


def load_distill() -> dict:
    return read_json(DISTILL_JSON)


def load_state() -> dict:
    data = read_json(STATE_JSON)
    data.setdefault("version", 1)
    data.setdefault("cycles", [])
    data.setdefault("tried_repos", [])
    return data


def catalog_entries() -> list[dict]:
    return gc._read_catalog_entries()


def gap_table(distill: dict, min_strong: int) -> list[dict]:
    cov = distill.get("coverage") or {}
    strong = distill.get("coverage_strong") or {}
    rows = [
        {"capability": c, "total": cov.get(c, 0), "strong": strong.get(c, 0)}
        for c in cov
    ]
    rows.sort(key=lambda r: (r["strong"], r["total"]))
    return [r for r in rows if r["strong"] < min_strong]


def snapshot(entries: list[dict]) -> dict:
    """轻量快照：不必重跑蒸馏，catalog 里的 parse_status 已足够。"""
    unique = [e for e in entries if not e.get("duplicate_of")]
    return {
        "catalog": len(entries),
        "unique": len(unique),
        "parse_ok": sum(1 for e in unique if e.get("parse_status") == "OK"),
        "repos": len({e.get("repo_slug") or e.get("repo") for e in unique}),
        "ids": {e["id"] for e in unique},
    }


# ─────────────────────────── GitHub 搜索 ────────────────────────────


def gh_search(query: str, min_stars: int, limit: int, token: str | None) -> list[dict]:
    params = {
        "q": f"language:gdscript stars:>={min_stars} {query}",
        "sort": "stars", "order": "desc", "per_page": max(1, min(50, limit)),
    }
    url = "https://api.github.com/search/repositories?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={
        "User-Agent": "godot-selflearn/1.0",
        "Accept": "application/vnd.github+json",
        **({"Authorization": f"Bearer {token}"} if token else {}),
    })
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        log(f"[selflearn] 搜索失败 {query!r}: HTTP {exc.code} {exc.reason}")
        return []
    out = []
    for it in data.get("items", []):
        lic = (it.get("license") or {}).get("spdx_id") or "unknown"
        out.append({
            "full_name": it["full_name"],
            "stars": it.get("stargazers_count", 0),
            "license": lic,
            "license_ok": lic in gc.ALLOWED_LICENSES,
            "fork": bool(it.get("fork")),
            "archived": bool(it.get("archived")),
            "description": (it.get("description") or "").strip(),
            "url": it.get("html_url", ""),
        })
    return out


def pick_candidates(gaps: list[dict], entries: list[dict], state: dict,
                    min_stars: int, token: str | None,
                    limit: int = 2) -> list[dict]:
    known = {(e.get("repo_slug") or "") for e in entries}
    known |= {(e.get("repo") or "").replace("/", "__") for e in entries}
    if SOURCES_DIR.is_dir():
        known |= {p.name for p in SOURCES_DIR.iterdir() if p.is_dir()}
    tried = set(state.get("tried_repos") or [])
    seen: set[str] = set()
    pool: dict[str, list[dict]] = {}
    for gap in gaps:
        cap = gap["capability"]
        rel = GAP_RELEVANCE.get(cap)
        bucket = pool.setdefault(cap, [])
        for query in GAP_QUERY.get(cap, (cap.replace("_", " "),)):
            for cand in gh_search(query, min_stars, 20, token):
                slug = cand["full_name"].replace("/", "__")
                if (cand["fork"] or cand["archived"] or not cand["license_ok"]
                        or slug in known or slug in tried
                        or cand["full_name"] in seen):
                    continue
                hay = f"{cand['full_name']} {cand['description']}".lower()
                if rel is not None and not rel.search(hay):
                    continue
                seen.add(cand["full_name"])
                bucket.append(dict(cand, gap=cap, slug=slug, query=query))
    for cap, items in pool.items():
        items.sort(key=lambda c: -c["stars"])

    # 先保证每个缺口至少一个，再按 star 补足
    chosen: list[dict] = []
    for cap in pool:
        if len(chosen) >= limit:
            break
        if pool[cap]:
            chosen.append(pool[cap].pop(0))
    rest = [c for items in pool.values() for c in items]
    rest.sort(key=lambda c: -c["stars"])
    chosen.extend(rest[:max(0, limit - len(chosen))])
    return chosen[:limit]


# ─────────────────────────── 收集流水线 ────────────────────────────


def run(cmd: list[str], timeout: int, label: str) -> tuple[bool, str]:
    t0 = time.time()
    log(f"[selflearn] ▶ {label}")
    try:
        proc = subprocess.run(cmd, cwd=str(SKILL_DIR), capture_output=True,
                              text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        log(f"[selflearn] ✗ {label} 超时 {timeout}s")
        return False, "timeout"
    out = (proc.stdout or "") + (proc.stderr or "")
    tail = "\n".join(out.strip().splitlines()[-12:])
    log(f"[selflearn] {'✓' if proc.returncode == 0 else '✗'} {label} "
        f"({time.time() - t0:.0f}s, exit={proc.returncode})")
    if tail:
        log("  " + tail.replace("\n", "\n  "))
    return proc.returncode == 0, out


def fetch_repo(full_name: str, timeout: int = 900) -> bool:
    ok, _ = run([python_bin(), str(COLLECTOR), "fetch", "--repo", full_name,
                 "--top", "1"], timeout, f"fetch {full_name}")
    return ok


def run_catalog(timeout: int = 1800) -> bool:
    ok, _ = run([python_bin(), str(COLLECTOR), "catalog"], timeout, "catalog")
    return ok


def run_check(slugs: list[str], timeout: int = 900) -> bool:
    ok, _ = run([python_bin(), str(COLLECTOR), "check", "--repos", ",".join(slugs),
                 "--timeout", str(timeout)], timeout + 120, "check (headless parse)")
    return ok


def run_distill(top: int = 8) -> bool:
    ok, _ = run([python_bin(), str(DISTILLER), "--lib", str(LIB_DIR),
                 "--top", str(top)], 900, "distill")
    return ok


# ─────────────────────────── 升级为 Feature ──────────────────────────


def sanitize_name(text: str) -> str:
    name = re.sub(r"[^a-z0-9_]+", "_", text.lower()).strip("_")
    name = re.sub(r"_{2,}", "_", name)
    return name[:48] or "learned"


def parse_api(text: str) -> dict:
    methods = []
    for m in re.finditer(r"^func\s+([a-zA-Z]\w*)\s*\(", text, re.M):
        if m.group(1) not in methods:
            methods.append(m.group(1))
    signals = []
    for m in re.finditer(r"^signal\s+(\w+)", text, re.M):
        if m.group(1) not in signals:
            signals.append(m.group(1))
    exports = []
    for m in re.finditer(r"^@export\w*(?:\([^)]*\))?\s+var\s+(\w+)", text, re.M):
        if m.group(1) not in exports:
            exports.append(m.group(1))
    return {"methods": methods[:12], "signals": signals[:8], "exports": exports[:12]}


def yq(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def evidence_hits(text: str, gap: str) -> int:
    low = text.lower()
    return sum(len(re.findall(r"\b" + re.escape(w.lower()) + r"\b", low))
               for w in GAP_EVIDENCE.get(gap, ()))


def upgrade_candidates(entries: list[dict], before_ids: set[str],
                       gaps: list[str], min_score: float,
                       only_slugs: set[str] | None = None) -> list[dict]:
    out = []
    for e in entries:
        if e["id"] in before_ids or e.get("duplicate_of"):
            continue
        if only_slugs and (e.get("repo_slug") or "") not in only_slugs:
            continue
        if e.get("parse_status") != "OK":
            continue
        path = REFERENCES_DIR / str(e.get("domain")) / e["id"]
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        score = gd.score_entry(e, text)
        gap = max(gaps, key=lambda g: evidence_hits(text, g)) if gaps else ""
        out.append({"entry": e, "text": text, "score": score, "gap": gap,
                    "evidence": evidence_hits(text, gap)})
    out.sort(key=lambda c: -c["score"]["score"])
    return [c for c in out if c["score"]["score"] >= min_score and c["evidence"] > 0]


def make_feature(cand: dict, repo_root: Path, run_test: bool = True) -> dict:
    e, text, gap = cand["entry"], cand["text"], cand["gap"]
    stem = sanitize_name(Path(str(e.get("repo_path") or e["id"])).stem)
    name = sanitize_name(f"{gap}_{stem}")
    dest = repo_root / "Features" / name
    suffix = 2
    while dest.exists():
        name = sanitize_name(f"{gap}_{stem}_{suffix}")
        dest = repo_root / "Features" / name
        suffix += 1

    # 机械迁移：去掉 class_name（会与项目全局类冲突），保留出处头。
    body = "\n".join(
        line for line in text.splitlines()
        if not re.match(r"^\s*class_name\s+\w+", line)
    ).rstrip()
    header = (
        "# ── 自动蒸馏产物（godot_selflearn.py） ──\n"
        f"# Snippet: {e['id']}\n"
        f"# Source:  {e.get('source_url')}\n"
        f"# Repo:    {e.get('repo')} (star {e.get('stars')}) | "
        f"License: {e.get('license')}\n"
        f"# Capability: {gap} | Distill score: {cand['score']['score']}\n"
        "# 变更：移除 class_name（避免全局类冲突）；其余逻辑未人工抽象，\n"
        "# 使用前请按项目约定 review。\n"
    )
    code = header + body + "\n"
    api = parse_api(body)
    usage_text = ('const S = preload("res://Features/%s/%s.gd"); '
                  'var x = S.new()') % (name, name)

    def ysection(key: str, items: list[str], indent: str = "  ") -> str:
        if not items:
            return f"{indent}{key}: []\n"
        return (f"{indent}{key}:\n"
                + "".join(f"{indent}  - {yq(i)}\n" for i in items))

    feature_yaml = (
        f"id: {name}\n"
        "version: 1\n"
        "category: component\n"
        f"summary: {yq('自动蒸馏片段 ' + stem + '（能力域 ' + gap + '），待人工抽象')}\n"
        "provides:\n"
        + "".join(f"  - {yq(t)}\n" for t in [f"learned_{gap}", stem])
        + "requires: []\n"
        "capabilities:\n  required: []\n"
        "interfaces:\n"
        + ysection("methods", api["methods"])
        + ysection("signals", api["signals"])
        + ysection("exports", api["exports"]) +
        "ownership:\n  state: []\n  rules:\n"
        "    - \"机械迁移：移除 class_name，保留原始逻辑\"\n"
        f"    - {yq('来源片段: ' + e['id'])}\n"
        "    - \"自动蒸馏，未人工抽象；接入前必须按项目约定 review\"\n"
        "composition:\n"
        "  entry_scene: \"\"\n"
        f"  usage: {yq(usage_text)}\n"
        "  related_features: []\n"
        "validation:\n"
        f"  self_test: test_{name}.gd\n"
        f"  command: godot --headless --path . -s res://Features/{name}/test_{name}.gd\n"
        "  expectations:\n"
        "    - 输出 PASS 且退出 0；失败输出 FAIL 且退出 1\n"
        "relations:\n  works_with: []\n  commonly_used_with: []\n"
        "  conflicts: []\n  entity_roles: []\n"
        f"# 来源: {e.get('repo')} (star {e.get('stars')}) | License: {e.get('license')}\n"
    )

    readme = (
        f"# {name}\n\n"
        "> 状态：**自动蒸馏**（由 `godot_selflearn.py` 生成并通过自测，尚未人工抽象）。\n\n"
        f"- 能力域: `{gap}`\n"
        f"- 片段: `{e['id']}`\n"
        f"- 出处: {e.get('source_url')}\n"
        f"- 仓库: {e.get('repo')}（star {e.get('stars')}）| License: {e.get('license')}\n"
        f"- 蒸馏分: {cand['score']['score']}\n\n"
        "## 使用前\n\n"
        "1. 跑自测：`godot --headless --path . -s res://Features/<name>/test_<name>.gd`\n"
        "2. 按项目约定重写：剥除具体 NodePath / autoload 依赖，补全 feature.yaml。\n"
        "3. 许可证如有署名要求，对外发布时保留出处。\n"
    )

    test = f'''extends SceneTree

# 自动生成的最小自测：脚本可加载、可 parse、可实例化。

const TARGET := "res://Features/{name}/{name}.gd"


func _init() -> void:
\tvar script := load(TARGET)
\tif script == null or not (script is GDScript):
\t\tprint("FAIL {name}: cannot load {name}.gd")
\t\tquit(1)
\t\treturn
\tvar err: int = (script as GDScript).reload()
\tif err != OK:
\t\tprint("FAIL {name}: parse error %d" % err)
\t\tquit(1)
\t\treturn
\tvar inst: Variant = (script as GDScript).new()
\tif inst == null:
\t\tprint("FAIL {name}: new() returned null")
\t\tquit(1)
\t\treturn
\tif inst is Node:
\t\t(inst as Node).free()
\tprint("PASS {name}: load + reload + new() OK")
\tquit(0)
'''

    if not run_test:
        return {"name": name, "dest": str(dest), "dry_run": True}

    dest.mkdir(parents=True)
    (dest / f"{name}.gd").write_text(code, encoding="utf-8")
    (dest / "feature.yaml").write_text(feature_yaml, encoding="utf-8")
    (dest / "README.md").write_text(readme, encoding="utf-8")
    (dest / f"test_{name}.gd").write_text(test, encoding="utf-8")

    log(f"[selflearn] 自测 {name} ...")
    try:
        proc = subprocess.run(
            [godot_bin(), "--headless", "--path", str(repo_root),
             "-s", f"res://Features/{name}/test_{name}.gd"],
            capture_output=True, text=True, timeout=240)
        out = (proc.stdout or "") + (proc.stderr or "")
        passed = proc.returncode == 0 and f"PASS {name}" in out
    except subprocess.TimeoutExpired:
        out, passed = "timeout", False
    if not passed:
        shutil.rmtree(dest, ignore_errors=True)
        return {"name": name, "passed": False, "reason": "\n".join(
            out.strip().splitlines()[-6:])}
    return {"name": name, "passed": True, "score": cand["score"]["score"],
            "gap": gap, "snippet": e["id"], "repo": e.get("repo"),
            "license": e.get("license"), "source_url": e.get("source_url")}


def refresh_feature_index() -> str:
    builder = gc.FEATURE_INDEX_BUILDER
    if not Path(builder).is_file():
        return "missing builder"
    proc = subprocess.run([python_bin(), str(builder)],
                          cwd=str(gc.SKILL_DIR.parents[3]),
                          capture_output=True, text=True, timeout=300)
    lines = (proc.stdout or proc.stderr or "").strip().splitlines()
    return lines[-1] if lines else f"exit={proc.returncode}"


# ─────────────────────────── 报告 ────────────────────────────────


def write_reports(state: dict, cycle: dict) -> None:
    state["cycles"].append(cycle)
    state["cycles"] = state["cycles"][-30:]
    state["updated_at"] = cycle["at"]
    STATE_JSON.write_text(json.dumps(state, ensure_ascii=False, indent=1) + "\n",
                          encoding="utf-8")

    lines = [f"# Godot 自学习回路 — {cycle['at']}", "",
             "由 `tools/godot_selflearn.py cycle` 自动生成。", "",
             "## 本轮", "",
             "| 项目 | 值 |", "|---|---|"]
    b, a = cycle["before"], cycle["after"]
    for k, label in (("catalog", "catalog 条目"), ("unique", "去重片段"),
                     ("parse_ok", "parse OK"), ("repos", "来源仓库")):
        delta = a[k] - b[k]
        lines.append(f"| {label} | {b[k]} → {a[k]} ({delta:+d}) |")
    lines.append(f"| 本轮目标缺口 | {', '.join(cycle['gaps']) or '-'} |")
    lines.append(f"| 新抓仓库 | {', '.join(r['full_name'] for r in cycle['repos']) or '-'} |")
    lines.append(f"| 新增片段 | {cycle['new_snippets']} |")
    lines.append(f"| 升级 Feature | {len(cycle['upgrades'])} |")
    lines.append("")

    if cycle["capability_delta"]:
        lines += ["## 能力域变化（高分片段数）", "",
                  "| 能力域 | 前 | 后 | 变化 |", "|---|---|---|---|"]
        for row in cycle["capability_delta"]:
            lines.append(f"| {row['capability']} | {row['before']} | "
                         f"{row['after']} | {row['after'] - row['before']:+d} |")
        lines.append("")

    if cycle["top_new"]:
        lines += ["## 本轮新学到的 Top 片段", "",
                  "| 分数 | 片段 | 能力域 | parse | 来源 |", "|---|---|---|---|---|"]
        for r in cycle["top_new"]:
            lines.append(f"| {r['score']} | `{r['id']}` | {r['gap']} | "
                         f"{r['parse_status']} | {r['repo']} |")
        lines.append("")

    lines += ["## 升级为可复用资产", ""]
    if cycle["upgrades"]:
        for u in cycle["upgrades"]:
            lines.append(f"- ✅ `Features/{u['name']}/` ← `{u['snippet']}` "
                         f"（{u['gap']}, 分 {u['score']}, 自测 PASS）")
    else:
        lines.append("- 本轮没有片段通过升级门禁（需要在下一轮扩大搜索/降低门槛）。")
    for r in cycle["rejected"]:
        lines.append(f"- ❌ `{r['name']}`：{r['reason']}")
    lines.append("")

    lines += ["## 下一轮建议", ""]
    if cycle["next_gaps"]:
        for g in cycle["next_gaps"]:
            q = GAP_QUERY.get(g["capability"], (g["capability"],))[0]
            lines.append(f"- `{g['capability']}`（高分 {g['strong']} 条）"
                         f"→ 搜索词 `{q}`")
    else:
        lines.append("- 所有能力域都达到阈值，可提高 `--min-strong` 继续挖深。")
    lines += ["", "## 历史", "", "| 时间 | 新仓库 | 新增片段 | 升级 |",
              "|---|---|---|---|"]
    for c in reversed(state["cycles"][-10:]):
        lines.append(f"| {c['at']} | {len(c['repos'])} | {c['new_snippets']} | "
                     f"{len(c['upgrades'])} |")
    REPORT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")


def cmd_status(args: argparse.Namespace) -> int:
    entries = catalog_entries()
    snap = snapshot(entries)
    d = load_distill()
    state = load_state()
    log(f"[selflearn] catalog={snap['catalog']} 去重={snap['unique']} "
        f"parseOK={snap['parse_ok']} 仓库={snap['repos']}")
    if d:
        log(f"[selflearn] distill 扫描={d.get('scanned')} 生成于 {d.get('generated_at')}")
        strong = d.get("coverage_strong") or {}
        weak = sorted(strong, key=lambda c: strong[c])[:6]
        log("[selflearn] 最弱能力域: " + ", ".join(
            f"{c}={strong[c]}" for c in weak))
    if state["cycles"]:
        last = state["cycles"][-1]
        log(f"[selflearn] 上轮 {last['at']}: 新仓库 {len(last['repos'])} / "
            f"新增片段 {last['new_snippets']} / 升级 {len(last['upgrades'])}")
    return 0


def cmd_upgrade(args: argparse.Namespace) -> int:
    """对指定仓库（缺省：全部）里 parse-OK 的高分片段执行升级。"""
    entries = catalog_entries()
    slugs = {s.strip() for s in (args.slugs or "").split(",") if s.strip()}
    gaps = [args.gap] if args.gap else list(GAP_QUERY)
    cands = upgrade_candidates(entries, set(), gaps, args.min_score,
                               only_slugs=slugs or None)
    log(f"[selflearn] 升级候选 {len(cands)} 个（min_score={args.min_score}）")
    for c in cands[:6]:
        log(f"  {c['score']['score']:5.1f}  gap={c['gap']:15} {c['entry']['id'][:70]}")
    done = []
    for cand in cands[:args.promote]:
        res = make_feature(cand, gc.SKILL_DIR.parents[3])
        if res.get("passed"):
            done.append(res)
            log(f"[selflearn] ✓ Features/{res['name']}/ 自测 PASS")
        else:
            log(f"[selflearn] ✗ {res['name']} 自测失败，已回滚：{res['reason']}")
    if done:
        log("[selflearn] 资产库刷新: " + refresh_feature_index())
    return 0


def cmd_cycle(args: argparse.Namespace) -> int:
    started = now_iso()
    entries = catalog_entries()
    before = snapshot(entries)
    before_distill = load_distill()
    max_strong = args.min_strong
    gaps = gap_table(before_distill, max_strong) if before_distill else []
    gaps = gaps[:args.gaps]
    gap_names = [g["capability"] for g in gaps]
    log(f"[selflearn] 目标缺口: {', '.join(gap_names) or '(无，按默认)'}")

    state = load_state()
    existing_slugs = {(e.get("repo_slug") or "") for e in entries}
    pending = []
    if args.resume:
        for d in sorted(SOURCES_DIR.iterdir()):
            if not d.is_dir() or d.name in existing_slugs:
                continue
            meta = read_json(d / "_meta.json")
            pending.append({
                "full_name": meta.get("full_name") or d.name.replace("__", "/"),
                "slug": d.name, "stars": meta.get("stars", 0),
                "license": meta.get("license", "unknown"), "gap": "",
            })
        log(f"[selflearn] resume: {len(pending)} 个已下载但未编目的仓库")
    candidates = pending or pick_candidates(
        gaps, entries, state, args.min_stars, args.token, limit=args.repos)
    if not candidates:
        log("[selflearn] 没有新的候选仓库；可降低 --min-stars 或换 gap。")
    else:
        for c in candidates:
            log(f"[selflearn] 候选 {c['stars']:>6}* {c['full_name']} "
                f"[{c['license']}] gap={c['gap'] or '-'}")
    candidates = candidates[:args.repos]

    if args.dry_run:
        return 0

    fetched, slugs = [], []
    for c in candidates:
        if args.resume:
            fetched.append(c)
            slugs.append(c["slug"])
            continue

        if fetch_repo(c["full_name"]):
            fetched.append(c)
            slugs.append(c["slug"])
            state["tried_repos"] = list(dict.fromkeys(
                (state.get("tried_repos") or []) + [c["slug"]]))
        else:
            state["tried_repos"] = list(dict.fromkeys(
                (state.get("tried_repos") or []) + [c["slug"]]))

    catalog_ok = False
    if fetched:
        catalog_ok = run_catalog()
    if catalog_ok and slugs:
        run_check(slugs, timeout=args.check_timeout)
    if catalog_ok:
        run_distill()

    entries_after = catalog_entries()
    after = snapshot(entries_after)
    new_ids = after["ids"] - before["ids"]
    new_entries = [e for e in entries_after if e["id"] in new_ids]

    after_distill = load_distill()
    strong_before = (before_distill.get("coverage_strong") or {})
    strong_after = (after_distill.get("coverage_strong") or {})
    cap_delta = []
    for cap in sorted(set(strong_before) | set(strong_after)):
        if strong_before.get(cap, 0) != strong_after.get(cap, 0):
            cap_delta.append({"capability": cap,
                              "before": strong_before.get(cap, 0),
                              "after": strong_after.get(cap, 0)})
    cap_delta.sort(key=lambda r: -(r["after"] - r["before"]))

    ups = upgrade_candidates(new_entries, before["ids"],
                             gap_names or list(GAP_QUERY), args.min_score)
    upgrades, rejected = [], []
    for cand in ups[:args.promote]:
        res = make_feature(cand, gc.SKILL_DIR.parents[3])
        if res.get("passed"):
            upgrades.append(res)
        else:
            rejected.append(res)

    if upgrades:
        refresh_feature_index()

    top_new = []
    for cand in ups[:12]:
        e = cand["entry"]
        top_new.append({"id": e["id"], "score": cand["score"]["score"],
                        "gap": cand["gap"], "parse_status": e.get("parse_status"),
                        "repo": e.get("repo")})
    # 也把未能升级但分数高的新片段列出来
    if not top_new:
        for e in sorted(new_entries, key=lambda x: -(x.get("lines") or 0))[:8]:
            top_new.append({"id": e["id"], "score": "-", "gap": "-",
                            "parse_status": e.get("parse_status"),
                            "repo": e.get("repo")})

    next_gaps = gap_table(after_distill, max_strong)[:5]
    cycle = {
        "at": started, "finished_at": now_iso(), "gaps": gap_names,
        "repos": [{"full_name": c["full_name"], "slug": c["slug"],
                   "stars": c["stars"], "license": c["license"]} for c in fetched],
        "before": {k: before[k] for k in ("catalog", "unique", "parse_ok", "repos")},
        "after": {k: after[k] for k in ("catalog", "unique", "parse_ok", "repos")},
        "new_snippets": len(new_ids),
        "new_parse_ok": sum(1 for e in new_entries if e.get("parse_status") == "OK"),
        "capability_delta": cap_delta, "top_new": top_new,
        "upgrades": upgrades, "rejected": rejected,
        "next_gaps": next_gaps,
    }
    write_reports(state, cycle)

    log(f"[selflearn] 完成: 新增片段 {len(new_ids)} / parseOK "
        f"{cycle['new_parse_ok']} / 升级 {len(upgrades)} / 拒绝 {len(rejected)}")
    log(f"[selflearn] 报告: {REPORT_MD}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)

    st = sub.add_parser("status", help="查看当前库与上轮学习结果")
    st.set_defaults(fn=cmd_status)

    cy = sub.add_parser("cycle", help="跑一轮 搜索→学习→升级")
    cy.add_argument("--repos", type=int, default=2, help="本轮最多抓取仓库数")
    cy.add_argument("--promote", type=int, default=1, help="本轮最多升级 Feature 数")
    cy.add_argument("--min-stars", type=int, default=100)
    cy.add_argument("--min-score", type=float, default=55.0)
    cy.add_argument("--gaps", type=int, default=3, help="每轮针对几个最弱能力域")
    cy.add_argument("--min-strong", type=int, default=10,
                    help="高分片段数低于该值视为缺口")
    cy.add_argument("--check-timeout", type=int, default=900)
    cy.add_argument("--token", default=None)
    cy.add_argument("--resume", action="store_true",
                    help="续跑：把已下载但未编目的 sources 走完流水线，不再搜索")
    cy.add_argument("--dry-run", action="store_true", help="只搜索，不写入")
    cy.set_defaults(fn=cmd_cycle)

    up = sub.add_parser("upgrade", help="把指定仓库的新片段升级为 Feature")
    up.add_argument("--slugs", default="", help="repo_slug，逗号分隔；缺省全部")
    up.add_argument("--gap", default=None, help="强制指定能力域")
    up.add_argument("--promote", type=int, default=1)
    up.add_argument("--min-score", type=float, default=55.0)
    up.set_defaults(fn=cmd_upgrade)

    args = ap.parse_args()
    if getattr(args, "token", None):
        os.environ["GITHUB_TOKEN"] = args.token
    return args.fn(args)


if __name__ == "__main__":
    sys.exit(main())
