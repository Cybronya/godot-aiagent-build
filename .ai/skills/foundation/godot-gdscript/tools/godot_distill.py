#!/usr/bin/env python3
"""godot_distill.py - 把 code_library 片段蒸馏成可复用的工程知识。

输入：code_library/catalog.yaml + references/<domain>/<id>
输出：code_library/DIGEST.md（人/Agent 读）+ code_library/distill.json（机器读）

只读 catalog 与片段，不改动 references/catalog；纯标准库，无网络。
用法：
    python3 godot_distill.py [--lib DIR] [--top N] [--min-score N]
                             [--repos slug1,slug2] [--no-write]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import sys
from collections import Counter, defaultdict
from datetime import date
from pathlib import Path

# ── 打分权重（改这里就等于改蒸馏口径，DIGEST.md 会同步打印） ──────────────
W_PARSE_OK = 25          # 能独立 parse，说明不依赖原工程上下文
W_PARSE_UNCHECKED = 8    # 未校验，给一半保守分
W_SIZE_IDEAL = 15        # 40..400 行：足够完整又便于整体理解
W_API = 10               # 函数/信号等可复用接口密度
W_DOCS = 5               # 有 ## 文档注释
W_SIGNAL_EXPORT = 8      # 有 signal / @export，可直接挂到场景
W_STARS = 8              # log10(stars) 的弱信号
P_CLASS_NAME = -5        # 自带 class_name，复制会全局类冲突
P_COUPLING_CAP = 20      # 原工程耦合惩罚上限

CAPABILITIES = [
    ("state_machine", r"\b(fsm|state_machine|statechart|transition|states?)\b"),
    ("save_load", r"\b(save|load|serializ|deserializ|persist|config_file)\b"),
    ("input", r"\b(input|input_map|gamepad|controller|joystick)\b"),
    ("movement", r"\b(movement|velocity|move_and_slide|jump|platformer|locomotion)\b"),
    ("camera", r"\b(camera|shake|viewport_follow|deadzone)\b"),
    ("combat_health", r"\b(health|damage|hitbox|hurtbox|attack|weapon|projectile)\b"),
    ("ai_pathfinding", r"\b(pathfind|navigation|astar|behaviou?r_tree|steering|patrol)\b"),
    ("audio", r"\b(audio|sound|music|bus|mixer|sfx)\b"),
    ("ui", r"\b(ui|button|dialog|menu|hud|tooltip|popup)\b"),
    ("animation", r"\b(animation|anim_|tween|sprite|skeleton)\b"),
    ("inventory_items", r"\b(inventory|item|pickup|loot|equipment|craft)\b"),
    ("network", r"\b(network|multiplayer|rpc|sync|firebase|websocket)\b"),
    ("data_resource", r"\b(resource|registry|database|schema|factory)\b"),
    ("editor_tooling", r"\b(@tool|editor_plugin|inspector|editor_interface)\b"),
    ("modding", r"\b(mod|modloader|package|addon_manifest)\b"),
    ("debug", r"\b(debug|console|log|profil|diagnostic)\b"),
    ("procedural", r"\b(noise|procedural|generate|terrain|scatter|mesh)\b"),
]

COUPLING_PATTERNS = [
    (re.compile(r'res://[^"\']+'), 2.0, "硬编码 res:// 路径"),
    (re.compile(r'get_node\(\s*["\'][^"\']+["\']'), 1.5, "get_node 字面路径"),
    (re.compile(r'\$[A-Za-z_][\w/]*'), 1.0, "$NodePath 引用"),
]


def load_catalog(path: Path) -> list[dict]:
    """解析 collector 写出的扁平 YAML（只支持它自己的格式）。"""
    entries: list[dict] = []
    cur: dict | None = None
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("  - id: "):
            if cur:
                entries.append(cur)
            cur = {"id": json.loads(line.split(": ", 1)[1])}
        elif line.startswith("    ") and cur is not None:
            k, v = line.strip().split(": ", 1)
            try:
                val = json.loads(v)
            except json.JSONDecodeError:
                val = v
            if k in ("stars", "lines") and isinstance(val, str) and val.isdigit():
                val = int(val)
            if k == "duplicate_of" and val in (None, "None", "null", ""):
                val = None
            cur[k] = val
    if cur:
        entries.append(cur)
    return entries


def score_entry(entry: dict, text: str) -> dict:
    lines = text.count("\n") + 1
    body = text if lines <= 4000 else text[:200000]
    n_funcs = len(re.findall(r"^func\s+\w+", body, re.M))
    n_signals = len(re.findall(r"^signal\s+\w+", body, re.M))
    n_exports = len(re.findall(r"^@export", body, re.M))
    n_docs = len(re.findall(r"^##", body, re.M))
    has_class_name = bool(re.search(r"^class_name\s+\w+", body, re.M))

    reasons: list[str] = []
    score = 0.0
    status = str(entry.get("parse_status") or "unchecked")
    if status == "OK":
        score += W_PARSE_OK
        reasons.append("parse OK")
    elif status in ("FAIL",):
        reasons.append("parse FAIL(依赖原工程)")
    else:
        score += W_PARSE_UNCHECKED
        reasons.append("未校验")

    if 40 <= lines <= 400:
        score += W_SIZE_IDEAL
        reasons.append("体量适中")
    elif 20 <= lines < 40 or 400 < lines <= 800:
        score += W_SIZE_IDEAL / 2

    api = min(W_API, n_funcs * 2.5 + n_signals * 1.5 + (2 if n_exports else 0))
    score += api
    if n_funcs >= 3:
        reasons.append(f"{n_funcs} 个函数")

    if n_docs >= 3:
        score += W_DOCS
        reasons.append("有文档注释")
    if n_signals or n_exports:
        score += W_SIGNAL_EXPORT
        reasons.append(("signal " if n_signals else "") + ("@export" if n_exports else ""))

    coupling: list[tuple[str, int]] = []
    penalty = 0.0
    for pat, weight, label in COUPLING_PATTERNS:
        hits = pat.findall(body)
        if hits:
            uniq = len(set(hits))
            coupling.append((label, uniq))
            penalty += min(6.0, uniq * weight * 0.35)
    penalty = min(P_COUPLING_CAP, penalty)
    score -= penalty
    if coupling:
        reasons.append("耦合 " + "/".join(f"{l}x{n}" for l, n in coupling))

    if has_class_name:
        score += P_CLASS_NAME
        reasons.append("含 class_name(需改名)")

    stars = entry.get("stars") or 0
    try:
        stars = int(stars)
    except (TypeError, ValueError):
        stars = 0
    score += min(W_STARS, math.log10(stars + 1) * 2.0)

    return {
        "score": round(max(0.0, min(100.0, score)), 1),
        "lines": lines,
        "funcs": n_funcs,
        "signals": n_signals,
        "exports": n_exports,
        "docs": n_docs,
        "has_class_name": has_class_name,
        "coupling": coupling,
        "reasons": reasons,
    }


def tag_capabilities(entry: dict, text: str) -> list[str]:
    """能力域打标。

    路径/文件名命中权重 x3（目录名最能表达用途），正文命中权重 x1；
    纯正文命中需 >=3 次才算数，避免 `subsystem_xxx` 这类泛词把
    音频模块误标成 state_machine。
    """
    ident = f"{entry.get('id','')} {entry.get('repo_path','')}".lower()
    body = text[:4000].lower()
    hits = []
    for name, pattern in CAPABILITIES:
        path_hits = len(re.findall(pattern, ident))
        body_hits = len(re.findall(pattern, body))
        if not path_hits and body_hits < 3:
            continue
        hits.append((path_hits * 3 + body_hits, name))
    hits.sort(reverse=True)
    return [name for _, name in hits[:2]]


def main() -> None:
    ap = argparse.ArgumentParser()
    default_lib = Path(__file__).resolve().parents[1] / "code_library"
    ap.add_argument("--lib", default=str(default_lib))
    ap.add_argument("--top", type=int, default=8)
    ap.add_argument("--min-score", type=float, default=45.0)
    ap.add_argument("--repos", default="", help="只统计这些 repo_slug，逗号分隔")
    ap.add_argument("--no-write", action="store_true")
    args = ap.parse_args()

    lib = Path(args.lib)
    entries = load_catalog(lib / "catalog.yaml")
    only = {s.strip() for s in args.repos.split(",") if s.strip()}

    scored = []
    caps: dict[str, list[dict]] = defaultdict(list)
    skipped = Counter()
    seen_body: set[str] = set()
    # 高 star 优先：同一份文件被多个仓库 vendored 时保留 star 最高的那份
    entries.sort(key=lambda x: -(x.get("stars") if isinstance(x.get("stars"), int) else 0))
    for e in entries:
        if e.get("duplicate_of"):
            skipped["duplicate"] += 1
            continue
        if only and e.get("repo_slug") not in only and e.get("repo") not in only:
            continue
        p = lib / "references" / str(e.get("domain")) / str(e["id"])
        if not p.is_file():
            skipped["missing_file"] += 1
            continue
        text = p.read_text(encoding="utf-8", errors="replace")
        body_key = hashlib.sha1(
            re.sub(r"\s+", "", "\n".join(text.splitlines()[3:])).encode()
        ).hexdigest()
        if body_key in seen_body:
            skipped["vendored_copy"] += 1
            continue
        seen_body.add(body_key)
        s = score_entry(e, text)
        item = {
            "id": e["id"], "repo": e.get("repo"), "repo_slug": e.get("repo_slug"),
            "repo_path": e.get("repo_path"), "domain": e.get("domain"),
            "license": e.get("license"), "stars": e.get("stars"),
            "parse_status": e.get("parse_status"), "source_url": e.get("source_url"),
            **s,
        }
        scored.append(item)
        for c in tag_capabilities(e, text):
            caps[c].append(item)

    scored.sort(key=lambda x: -x["score"])
    coverage = {c: len(v) for c, v in caps.items()}
    strong = {c: sum(1 for i in v if i["score"] >= args.min_score)
              for c, v in caps.items()}

    digest = {
        "generated_at": date.today().isoformat(),
        "library": str(lib),
        "scanned": len(scored),
        "skipped": dict(skipped),
        "weights": {
            "parse_ok": W_PARSE_OK, "parse_unchecked": W_PARSE_UNCHECKED,
            "size_ideal": W_SIZE_IDEAL, "api": W_API, "docs": W_DOCS,
            "signal_export": W_SIGNAL_EXPORT, "stars": W_STARS,
            "class_name_penalty": P_CLASS_NAME, "coupling_cap": P_COUPLING_CAP,
        },
        "coverage": coverage,
        "coverage_strong": strong,
        "top": scored[:args.top * 3],
        "capabilities": {
            c: sorted(v, key=lambda x: -x["score"])[:args.top]
            for c, v in sorted(caps.items())
        },
    }

    out_md = [f"# Code Library Distillation Digest — {digest['generated_at']}",
              "",
              f"由 `tools/godot_distill.py` 生成，供 Agent 做检索前置过滤。"
              f"本次扫描 **{len(scored)}** 个去重片段"
              + (f"（仅 {', '.join(sorted(only))}）" if only else "") + "。",
              "",
              "## 怎么用",
              "",
              "1. 任务需要某能力时，先看下表定位能力域，再读对应 Top 片段，最后才去翻 `catalog.yaml` 全文。",
              "2. 分数只代表「独立可读性 + 接口密度」，**不代表质量或适配性**；落地仍需按项目约定重写。",
              "3. `parse_status=FAIL` 的片段只作思路参考；`含 class_name` 的必须改名或改 preload。",
              "4. 片段永远是教材：正式产物进 `Features/`，不要直接拷进业务代码。",
              "",
              "## 打分口径",
              "",
              f"- parse OK +{W_PARSE_OK} / 未校验 +{W_PARSE_UNCHECKED}；40–400 行 +{W_SIZE_IDEAL}",
              f"- 接口密度（函数/signal/@export）最多 +{W_API}；文档注释 +{W_DOCS}；signal/@export +{W_SIGNAL_EXPORT}",
              f"- 原工程耦合（res:// 路径、get_node 字面路径、$NodePath）最多 −{P_COUPLING_CAP}",
              f"- 自带 `class_name` −{abs(P_CLASS_NAME)}；stars 最多 +{W_STARS}",
              "",
              "## 能力域覆盖",
              "",
              "| 能力域 | 片段数 | 其中高分(≥%.0f) |" % args.min_score,
              "|---|---|---|"]
    for c, n in sorted(coverage.items(), key=lambda kv: -kv[1]):
        out_md.append(f"| {c} | {n} | {strong.get(c, 0)} |")

    for c in sorted(caps):
        rows = digest["capabilities"][c]
        if not rows:
            continue
        out_md += ["", f"## {c} — Top {len(rows)}", "",
                   "| 分数 | 片段 | 行 | parse | 说明 | 来源 |",
                   "|---|---|---|---|---|---|"]
        for r in rows:
            note = "; ".join(r["reasons"])
            out_md.append(
                f"| {r['score']:.1f} | `{r['id']}` | {r['lines']} | {r['parse_status']} | "
                f"{note} | [{r['repo']}]({r['source_url']}) |")
        weak = [r for r in rows if r["score"] < args.min_score]
        if weak:
            out_md.append("")
            out_md.append(f"> 本域有 {len(weak)} 条低于阈值的条目，仅作补充参考。")

    out_md += ["", "## 全局最高分", "",
               "| 分数 | 片段 | 能力域 | 行 | 来源 |", "|---|---|---|---|---|"]
    cap_of = {}
    for c, rows in digest["capabilities"].items():
        for r in rows:
            cap_of.setdefault(r["id"], []).append(c)
    for r in scored[:20]:
        out_md.append(f"| {r['score']:.1f} | `{r['id']}` | "
                      f"{'/'.join(cap_of.get(r['id'], [r['domain']]))} | {r['lines']} | "
                      f"{r['repo']} |")

    if not args.no_write:
        (lib / "distill.json").write_text(
            json.dumps(digest, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        (lib / "DIGEST.md").write_text("\n".join(out_md) + "\n", encoding="utf-8")
        print(f"[distill] {len(scored)} 片段 -> {lib/'DIGEST.md'} / distill.json")
    print(f"[distill] 能力域 {len(coverage)} 个；最高分 "
          f"{scored[0]['score'] if scored else 0} ({scored[0]['id'] if scored else '-'})")
    if skipped:
        print(f"[distill] 跳过 {dict(skipped)}")


if __name__ == "__main__":
    sys.exit(main())
