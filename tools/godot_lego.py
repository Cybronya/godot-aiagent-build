#!/usr/bin/env python3
"""godot_lego.py —— 乐高式 Feature 组合与联合验证

把 Features/ 里「可实例化」的 Feature 当作积木（brick），用 lego/*.yaml 配方
自由组合成场景，并在**一个 headless 进程**里同时加载多个组合世界（不同坐标隔离），
用最小成功判定（加载 + 节点存在 + 方法/属性/信号/组计数）验收。

命令：
    python tools/godot_lego.py index    # 生成 Features/LEGO.md + .ai/context/lego_index.json
    python tools/godot_lego.py build    # lego/*.yaml → Scenes/lego/*.tscn + lego_manifest.json
    python tools/godot_lego.py test     # 跑 Tests/lego/lego_world.gd（所有世界同时）
    python tools/godot_lego.py all      # index + build + test

边界：
- 本工具是「组合与验收」层，不重新定义 Feature 契约；Source of Truth 仍是
  Features/<id>/feature.yaml + 入口场景。
- 配方只能引用有入口场景 + template.yaml 的 Feature；没有的砖块会明确报错，
  提示先抽象成 Feature（自学习产物必须人工抽象后才能进入组合）。
"""

import argparse
import json
import os
import re
import subprocess
import sys
from datetime import datetime, timezone

try:
    import yaml
except ImportError:
    print("FAIL: 需要 PyYAML（pip install pyyaml）", file=sys.stderr)
    raise SystemExit(2)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FEATURES_DIR = os.path.join(ROOT, "Features")
CONTEXT_DIR = os.path.join(ROOT, ".ai", "context")
RECIPE_DIR = os.path.join(ROOT, "lego")
SCENE_DIR = os.path.join(ROOT, "Scenes", "lego")
MANIFEST_PATH = os.path.join(SCENE_DIR, "lego_manifest.json")
TOOL_INDEX = os.path.join(CONTEXT_DIR, "lego_index.json")
HUMAN_INDEX = os.path.join(FEATURES_DIR, "LEGO.md")
RUNNER = "res://Tests/lego/lego_world.gd"

ID_RE = re.compile(r"^[a-z][a-z0-9_]*$")
NODE_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
PROP_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def read_yaml(path):
    with open(path, "r", encoding="utf-8") as fh:
        return yaml.safe_load(fh) or {}


def _root_type_of_scene(path):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            text = fh.read()
    except OSError:
        return ""
    match = re.search(r'\[node name="[^"]+" type="([^"]+)"', text)
    return match.group(1) if match else ""


def scan_bricks():
    """从 feature.yaml + template.yaml 推导每块积木的插槽。"""
    bricks = {}
    for feature_id in sorted(os.listdir(FEATURES_DIR)):
        feature_dir = os.path.join(FEATURES_DIR, feature_id)
        meta_path = os.path.join(feature_dir, "feature.yaml")
        if not os.path.isdir(feature_dir) or not os.path.exists(meta_path):
            continue
        try:
            meta = read_yaml(meta_path)
        except Exception as exc:  # noqa: BLE001 - 报告坏元数据而不是整体崩溃
            print("WARN: 无法解析 %s: %s" % (meta_path, exc))
            continue
        bid = meta.get("id") or feature_id
        template_path = os.path.join(feature_dir, "template.yaml")
        template = {}
        if os.path.exists(template_path):
            try:
                template = read_yaml(template_path)
            except Exception as exc:  # noqa: BLE001
                print("WARN: 无法解析 %s: %s" % (template_path, exc))
        entry = (meta.get("composition") or {}).get("entry_scene") or ""
        entry_abs = os.path.join(feature_dir, entry) if entry else ""
        entry_exists = bool(entry) and os.path.exists(entry_abs)
        root_type = (
            ((template.get("scene") or {}).get("root_type"))
            or (_root_type_of_scene(entry_abs) if entry_exists else "")
            or ""
        )
        interfaces = meta.get("interfaces") or {}
        relations = meta.get("relations") or {}
        validation = meta.get("validation") or {}
        composable = bool(entry_exists and template)
        reasons = []
        if not entry_exists:
            reasons.append("无入口场景")
        if not template:
            reasons.append("无 template.yaml")
        bricks[bid] = {
            "id": bid,
            "category": meta.get("category", ""),
            "summary": meta.get("summary", ""),
            "provides": list(meta.get("provides") or []),
            "requires": list(meta.get("requires") or []),
            "entry_scene": entry,
            "scene_path": ("res://Features/%s/%s" % (bid, entry)) if entry_exists else "",
            "root_type": root_type,
            "signals": [s.get("name") if isinstance(s, dict) else s
                        for s in (interfaces.get("signals") or [])],
            "methods": [m.get("name") if isinstance(m, dict) else m
                        for m in (interfaces.get("methods") or [])],
            "exports": [e.get("name") if isinstance(e, dict) else e
                        for e in (interfaces.get("exports") or [])],
            "roles": list(relations.get("entity_roles") or []),
            "conflicts": list(relations.get("conflicts") or []),
            "required_nodes": list(((template.get("validation") or {}).get("required_nodes")) or []),
            "template_signals": list(((template.get("interfaces") or {}).get("signals")) or []),
            "self_test": validation.get("self_test", ""),
            "composable": composable,
            "not_composable_reasons": reasons,
        }
    return bricks


def cmd_index(_args):
    bricks = scan_bricks()
    providers = set()
    for brick in bricks.values():
        providers.update(brick["provides"])
        providers.add(brick["id"])
    dangling = {}
    for brick in bricks.values():
        missing = [r for r in brick["requires"] if r not in providers]
        if missing:
            dangling[brick["id"]] = missing

    composable = [b for b in bricks.values() if b["composable"]]
    blocked = [b for b in bricks.values() if not b["composable"]]
    payload = {
        "schema": "lego_bricks/v1",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "counts": {
            "bricks": len(bricks),
            "composable": len(composable),
            "blocked": len(blocked),
            "recipes": len([f for f in os.listdir(RECIPE_DIR)
                            if f.endswith((".yaml", ".yml"))]) if os.path.isdir(RECIPE_DIR) else 0,
        },
        "bricks": sorted(bricks.values(), key=lambda b: b["id"]),
        "dangling_requires": dangling,
    }
    os.makedirs(CONTEXT_DIR, exist_ok=True)
    with open(TOOL_INDEX, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=2)
        fh.write("\n")

    lines = [
        "# LEGO 积木目录（自动生成）",
        "",
        "由 `python tools/godot_lego.py index` 生成；Source of Truth 是各 "
        "`Features/<id>/feature.yaml` 与 `template.yaml`。",
        "",
        "组合方式：在 `lego/<recipe>.yaml` 里按 `id` 选择积木并覆写导出属性，"
        "然后 `python tools/godot_lego.py build && python tools/godot_lego.py test`。",
        "",
        "| id | 类别 | 根类型 | 信号 | 依赖 | 可组合 |",
        "| --- | --- | --- | --- | --- | --- |",
    ]
    for brick in sorted(bricks.values(), key=lambda b: (not b["composable"], b["id"])):
        lines.append("| `%s` | %s | %s | %s | %s | %s |" % (
            brick["id"],
            brick["category"] or "-",
            brick["root_type"] or "-",
            ", ".join(brick["template_signals"] or brick["signals"]) or "-",
            ", ".join(brick["requires"]) or "-",
            "✅" if brick["composable"] else "❌ " + "、".join(brick["not_composable_reasons"]),
        ))
    lines += ["", "## 统计", ""]
    lines.append("- 积木：%d（可组合 %d / 待抽象 %d）" % (
        payload["counts"]["bricks"], payload["counts"]["composable"], payload["counts"]["blocked"]))
    if blocked:
        lines += ["", "## 待抽象（不可进入组合配方）", ""]
        for brick in blocked:
            lines.append("- `%s`：%s" % (brick["id"], "、".join(brick["not_composable_reasons"])))
    if dangling:
        lines += ["", "## 依赖悬空（需补齐 provides 或删除引用）", ""]
        for bid, missing in sorted(dangling.items()):
            lines.append("- `%s` → %s" % (bid, ", ".join(missing)))
    with open(HUMAN_INDEX, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    print("LEGO INDEX: %d bricks (%d composable, %d blocked), recipes=%d" % (
        payload["counts"]["bricks"], payload["counts"]["composable"],
        payload["counts"]["blocked"], payload["counts"]["recipes"]))
    if blocked:
        print("  blocked: " + ", ".join(b["id"] for b in blocked))
    if dangling:
        print("  dangling requires: " + ", ".join(sorted(dangling)))
    return 0


def _fmt_value(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return repr(value)
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, (list, tuple)) and len(value) == 2 and all(
            isinstance(v, (int, float)) and not isinstance(v, bool) for v in value):
        return "Vector2(%r, %r)" % (float(value[0]), float(value[1]))
    raise ValueError("不支持的参数值: %r" % (value,))


def _load_recipes(only=None):
    if not os.path.isdir(RECIPE_DIR):
        return []
    recipes = []
    for name in sorted(os.listdir(RECIPE_DIR)):
        if not name.endswith((".yaml", ".yml")):
            continue
        data = read_yaml(os.path.join(RECIPE_DIR, name))
        if only and data.get("id") not in only:
            continue
        data["_file"] = name
        recipes.append(data)
    return recipes


def _validate_recipe(recipe, bricks):
    errors = []
    rid = recipe.get("id", "")
    if not ID_RE.match(rid):
        errors.append("配方缺少合法 id（snake_case）")
    selected = recipe.get("bricks") or []
    if not selected:
        errors.append("配方没有 bricks")
        return errors
    seen_nodes = set()
    selected_ids = []
    for item in selected:
        bid = item.get("id", "")
        if bid not in bricks:
            errors.append("%s: 未知积木 %s" % (rid, bid))
            continue
        brick = bricks[bid]
        if not brick["composable"]:
            errors.append("%s: 积木 %s 不可组合（%s），先抽象成 Feature" % (
                rid, bid, "、".join(brick["not_composable_reasons"])))
        node = item.get("node") or bid
        if not NODE_RE.match(node):
            errors.append("%s: 非法节点名 %s" % (rid, node))
        if node in seen_nodes:
            errors.append("%s: 节点名重复 %s" % (rid, node))
        seen_nodes.add(node)
        selected_ids.append(bid)
        for key in (item.get("params") or {}):
            if not PROP_RE.match(key):
                errors.append("%s: 非法属性名 %s" % (rid, key))
    selected_set = set(selected_ids)
    for bid in selected_ids:
        for other in bricks[bid]["conflicts"]:
            if other in selected_set:
                errors.append("%s: %s 与 %s 冲突，不能同层组合" % (rid, bid, other))
    return errors


def _render_scene(recipe, bricks):
    items = recipe["bricks"]
    root_type = recipe.get("root") or "Node2D"
    lines = ["[gd_scene load_steps=%d format=3]" % (len(items) + 1), ""]
    for index, item in enumerate(items, start=1):
        brick = bricks[item["id"]]
        node = item.get("node") or item["id"]
        lines.append('[ext_resource type="PackedScene" path="%s" id="%d_%s"]' % (
            brick["scene_path"], index, node))
    lines.append("")
    lines.append('[node name="%s" type="%s"]' % (recipe.get("root_name") or _pascal(recipe["id"]), root_type))
    for index, item in enumerate(items, start=1):
        node = item.get("node") or item["id"]
        lines.append("")
        lines.append('[node name="%s" parent="." instance=ExtResource("%d_%s")]' % (node, index, node))
        for key, value in (item.get("params") or {}).items():
            lines.append("%s = %s" % (key, _fmt_value(value)))
    return "\n".join(lines) + "\n"


def _pascal(value):
    return "".join(part.capitalize() for part in value.split("_"))


def build(only=None, quiet=False):
    bricks = scan_bricks()
    recipes = _load_recipes(only)
    if not recipes:
        print("FAIL: lego/ 下没有可用配方", file=sys.stderr)
        return 1
    os.makedirs(SCENE_DIR, exist_ok=True)
    errors = []
    worlds = []
    for index, recipe in enumerate(recipes):
        recipe_errors = _validate_recipe(recipe, bricks)
        if recipe_errors:
            errors.extend(recipe_errors)
            continue
        rid = recipe["id"]
        scene_rel = "res://Scenes/lego/%s.tscn" % rid
        scene_abs = os.path.join(SCENE_DIR, "%s.tscn" % rid)
        with open(scene_abs, "w", encoding="utf-8") as fh:
            fh.write(_render_scene(recipe, bricks))
        worlds.append({
            "id": rid,
            "summary": recipe.get("summary", ""),
            "scene": scene_rel,
            "frames": int(recipe.get("frames", 40)),
            "bricks": [{"id": i["id"], "node": i.get("node") or i["id"],
                        "params": i.get("params") or {}} for i in recipe["bricks"]],
            "fixtures": recipe.get("fixtures") or [],
            "actions": recipe.get("actions") or [],
            "checks": recipe.get("checks") or [],
        })
        if not quiet:
            print("BUILD lego/%s ← %s (%d bricks, %d frames)" % (
                rid, ", ".join(i["id"] for i in recipe["bricks"]),
                len(recipe["bricks"]), int(recipe.get("frames", 40))))
    if errors:
        for error in errors:
            print("FAIL " + error, file=sys.stderr)
        return 1
    manifest = {
        "schema": "lego_worlds/v1",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "worlds": worlds,
    }
    with open(MANIFEST_PATH, "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    if not quiet:
        print("MANIFEST %s (%d worlds)" % (os.path.relpath(MANIFEST_PATH, ROOT), len(worlds)))
    return 0


def cmd_build(args):
    return build(only=set(args.recipe) if args.recipe else None)


def cmd_test(args):
    godot = os.environ.get("GODOT_BIN", "godot")
    command = [godot, "--headless", "--path", ROOT, "-s", RUNNER,
               "--", "--manifest", "res://Scenes/lego/lego_manifest.json"]
    print("RUN " + " ".join(command))
    proc = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=600)
    output = (proc.stdout or "") + (proc.stderr or "")
    for line in output.splitlines():
        if "lego/" in line or line.startswith(("PASS", "FAIL", "LEGO SUMMARY")):
            print(line.rstrip())
    if proc.returncode != 0:
        print("FAIL lego test exit=%d" % proc.returncode, file=sys.stderr)
        tail = "\n".join(output.splitlines()[-25:])
        if tail:
            print(tail, file=sys.stderr)
        return 1
    print("LEGO TEST PASS (exit 0)")
    return 0


def cmd_all(args):
    code = cmd_index(args)
    if code:
        return code
    code = cmd_build(args)
    if code:
        return code
    return cmd_test(args)


def main(argv=None):
    parser = argparse.ArgumentParser(description="Godot Feature 乐高组合与联合验证")
    sub = parser.add_subparsers(dest="command", required=True)
    for name, handler, help_text in (
        ("index", cmd_index, "生成积木目录"),
        ("build", cmd_build, "配方 → 场景 + 测试清单"),
        ("test", cmd_test, "单进程联合测试"),
        ("all", cmd_all, "index + build + test"),
    ):
        p = sub.add_parser(name, help=help_text)
        p.add_argument("--recipe", action="append", default=[],
                       help="只处理指定配方 id（可重复）")
        p.set_defaults(func=handler)
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
