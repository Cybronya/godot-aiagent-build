#!/usr/bin/env python3
"""godot_lego.py —— 乐高式 Feature 组合与联合验证

把 Features/ 里「可实例化」的 Feature 当作积木（brick），用 lego/*.yaml 配方
自由组合成场景，并在**一个 headless 进程**里同时加载多个组合世界（不同坐标隔离），
用最小成功判定（加载 + 节点存在 + 方法/属性/信号/组计数）验收。

命令：
    python tools/godot_lego.py index     # 生成 Features/LEGO.md + lego_index.json
                                         # 以及 Features/SNIPPETS.md + snippet_index.json
    python tools/godot_lego.py build     # lego/*.yaml → Scenes/lego/*.tscn + lego_manifest.json
    python tools/godot_lego.py test      # 跑 Tests/lego/lego_world.gd（所有世界同时）
    python tools/godot_lego.py snippets  # 逐个跑知识点自测（PASS/FAIL，不测组合）
    python tools/godot_lego.py all       # index + build + test（不含 snippets，保持快）

三档形态（不硬把代码片段伪装成积木）：
- brick   积木：有入口场景 + template.yaml，可被配方引用，参加联合测试。
- snippet 知识点：只有脚本（静态类 / Resource / 需宿主挂载的 Node），
          不进配方、不生成场景，只保留 usage 一行 + 自测命令，按需复制复用。
          它不测「能不能插进乐高」，但必须测「自己还能不能跑」，否则半年后不可信。
- 其余（编辑器工具、别人的业务耦合）不属于本工具管理，应当删除或归档。

边界：
- 本工具是「组合与验收」层，不重新定义 Feature 契约；Source of Truth 仍是
  Features/<id>/feature.yaml + 入口场景。
- 配方只能引用有入口场景 + template.yaml 的 Feature；知识点会被明确拒绝并提示原因。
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
SNIPPET_INDEX = os.path.join(CONTEXT_DIR, "snippet_index.json")
SNIPPET_DOC = os.path.join(FEATURES_DIR, "SNIPPETS.md")
RUNNER = "res://Tests/lego/lego_world.gd"

MODE_BRICK = "brick"
MODE_SNIPPET = "snippet"

ID_RE = re.compile(r"^[a-z][a-z0-9_]*$")
NODE_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
PROP_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def _now():
    return datetime.now(timezone.utc).isoformat()


def read_yaml(path):
    with open(path, "r", encoding="utf-8") as fh:
        return yaml.safe_load(fh) or {}


def _read_json(path):
    try:
        with open(path, "r", encoding="utf-8") as fh:
            return json.load(fh) or {}
    except (OSError, ValueError):
        return {}


def _root_type_of_scene(path):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            text = fh.read()
    except OSError:
        return ""
    match = re.search(r'\[node name="[^"]+" type="([^"]+)"', text)
    return match.group(1) if match else ""


def scan_bricks():
    """从 feature.yaml + template.yaml 推导每块积木的插槽与形态。"""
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
        composition = meta.get("composition") or {}
        entry = composition.get("entry_scene") or ""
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
        # 形态：显式 mode 优先（可把完整积木降级为知识点），否则按可否组合推断。
        explicit_mode = str(composition.get("mode") or "").strip().lower()
        if explicit_mode == MODE_SNIPPET:
            mode = MODE_SNIPPET
        else:
            mode = MODE_BRICK if composable else MODE_SNIPPET
        if explicit_mode == MODE_BRICK and not composable:
            print("WARN: %s 声明 mode=brick 但缺入口场景/template.yaml，按 snippet 处理" % bid)
        self_test = validation.get("self_test", "") or ""
        bricks[bid] = {
            "id": bid,
            "mode": mode,
            "category": meta.get("category", ""),
            "summary": meta.get("summary", ""),
            "provides": list(meta.get("provides") or []),
            "requires": list(meta.get("requires") or []),
            "entry_scene": entry,
            "scene_path": ("res://Features/%s/%s" % (bid, entry)) if entry_exists else "",
            "root_type": root_type,
            "usage": composition.get("usage", "") or "",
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
            "self_test": self_test,
            "self_test_path": ("res://Features/%s/%s" % (bid, self_test)) if self_test else "",
            "self_test_command": validation.get("command", "") or "",
            "composable": composable,
            "not_composable_reasons": reasons,
        }
    return bricks


def _brick_rows(bricks):
    return sorted(bricks.values(), key=lambda b: b["id"])


def _snippet_payload(bricks):
    snippets = [b for b in _brick_rows(bricks) if b["mode"] == MODE_SNIPPET]
    return {
        "schema": "lego_snippets/v1",
        "generated_at": _now(),
        "note": "知识点不参与组合、不生成场景；只保证 usage 可直接复用、自测可跑通。",
        "counts": {"snippets": len(snippets)},
        "snippets": [{
            "id": b["id"],
            "category": b["category"],
            "summary": b["summary"],
            "provides": b["provides"],
            "requires": b["requires"],
            "usage": b["usage"],
            "self_test": b["self_test"],
            "self_test_command": b["self_test_command"],
            "why_not_brick": b["not_composable_reasons"],
        } for b in snippets],
    }


def _write_snippet_index(payload):
    """写 snippet_index.json；保留上一次 snippets 自测结果，避免 index 抹掉记录。"""
    if not isinstance(payload.get("snippet_check"), dict):
        prev = _read_json(SNIPPET_INDEX)
        if isinstance(prev.get("snippet_check"), dict):
            payload["snippet_check"] = prev["snippet_check"]
    os.makedirs(CONTEXT_DIR, exist_ok=True)
    with open(SNIPPET_INDEX, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    _write_snippet_doc(payload)


def _write_snippet_doc(payload):
    check = payload.get("snippet_check") or {}
    passed = set(check.get("passed") or [])
    failed = set(check.get("failed") or [])
    lines = [
        "# LEGO 知识点目录（自动生成）",
        "",
        "由 `python tools/godot_lego.py index` 生成，Source of Truth 是各 "
        "`Features/<id>/feature.yaml`。",
        "",
        "这些是**知识点（snippet）而不是积木**：没有入口场景 / `template.yaml`，"
        "不能进 `lego/*.yaml` 配方，也不会生成场景。用法是：需要时按 `usage` 一行"
        "把代码搬进当前 Feature，然后按本项目约定改造。",
        "",
        "它们不测「能否插进乐高」，但**测「自己还能不能跑」**："
        "`python tools/godot_lego.py snippets`。",
        "",
        "| id | 类别 | 一句话用途 | 提供能力 | 依赖 | 自测 |",
        "| --- | --- | --- | --- | --- | --- |",
    ]
    for item in payload.get("snippets") or []:
        if item["id"] in failed:
            state = "❌ 失败"
        elif item["id"] in passed:
            state = "✅ 通过"
        else:
            state = "未测"
        usage = (item.get("usage") or item.get("summary") or "-").replace("|", "\\|")
        lines.append("| `%s` | %s | %s | %s | %s | %s |" % (
            item["id"],
            item.get("category") or "-",
            usage,
            ", ".join(item.get("provides") or []) or "-",
            ", ".join(item.get("requires") or []) or "-",
            state,
        ))
    lines += ["", "## 统计", ""]
    lines.append("- 知识点：%d" % (payload.get("counts") or {}).get("snippets", 0))
    if check.get("checked_at"):
        lines.append("- 最近自测：%s（passed %d / failed %d）" % (
            check["checked_at"], len(passed), len(failed)))
    not_brick = [i for i in (payload.get("snippets") or []) if not i["id"] in passed]
    if not_brick:
        lines += ["", "## 待验证（先跑一次 snippets，再决定留或删）", ""]
        for item in not_brick:
            lines.append("- `%s`：%s" % (
                item["id"], "、".join(item.get("why_not_brick") or []) or "-"))
    with open(SNIPPET_DOC, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")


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

    brick_list = [b for b in bricks.values() if b["mode"] == MODE_BRICK]
    snippet_list = [b for b in bricks.values() if b["mode"] == MODE_SNIPPET]
    payload = {
        "schema": "lego_bricks/v1",
        "generated_at": _now(),
        "counts": {
            "bricks": len(bricks),
            "composable": len(brick_list),
            "blocked": len(snippet_list),
            "snippets": len(snippet_list),
            "recipes": len([f for f in os.listdir(RECIPE_DIR)
                            if f.endswith((".yaml", ".yml"))]) if os.path.isdir(RECIPE_DIR) else 0,
        },
        "bricks": _brick_rows(bricks),
        "snippets": [b["id"] for b in _brick_rows(bricks) if b["mode"] == MODE_SNIPPET],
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
        "没有入口场景 / `template.yaml` 的 Feature 是**知识点**，不在这张表里，"
        "见 [SNIPPETS.md](SNIPPETS.md)。",
        "",
        "| id | 类别 | 根类型 | 信号 | 依赖 | 可组合 |",
        "| --- | --- | --- | --- | --- | --- |",
    ]
    for brick in _brick_rows(bricks):
        if brick["mode"] != MODE_BRICK:
            continue
        lines.append("| `%s` | %s | %s | %s | %s | %s |" % (
            brick["id"],
            brick["category"] or "-",
            brick["root_type"] or "-",
            ", ".join(brick["template_signals"] or brick["signals"]) or "-",
            ", ".join(brick["requires"]) or "-",
            "✅",
        ))
    lines += ["", "## 统计", ""]
    lines.append("- 积木：%d（可组合 %d）" % (len(bricks), len(brick_list)))
    lines.append("- 知识点（snippet，不进配方）：%d —— 见 SNIPPETS.md" % len(snippet_list))
    if dangling:
        lines += ["", "## 依赖悬空（需补齐 provides 或删除引用）", ""]
        for bid, missing in sorted(dangling.items()):
            lines.append("- `%s` → %s" % (bid, ", ".join(missing)))
    with open(HUMAN_INDEX, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    _write_snippet_index(_snippet_payload(bricks))

    print("LEGO INDEX: %d features (%d bricks, %d snippets), recipes=%d" % (
        payload["counts"]["bricks"], len(brick_list), len(snippet_list),
        payload["counts"]["recipes"]))
    if snippet_list:
        print("  snippets: " + ", ".join(b["id"] for b in _brick_rows(bricks)
                                        if b["mode"] == MODE_SNIPPET))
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
        if brick["mode"] != MODE_BRICK:
            errors.append("%s: %s 是知识点(snippet)不是积木（%s），不能进配方；"
                          "按 Features/SNIPPETS.md 的 usage 直接复用，"
                          "或补齐入口场景 + template.yaml 升级为积木" % (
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
        "generated_at": _now(),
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


def cmd_snippets(args):
    """逐个跑知识点自测：不验组合，只验「这段代码自己还能跑」。"""
    bricks = scan_bricks()
    only = set(getattr(args, "id", None) or [])
    snippets = [b for b in _brick_rows(bricks)
                if b["mode"] == MODE_SNIPPET and (not only or b["id"] in only)]
    if not snippets:
        print("FAIL: 没有匹配的知识点", file=sys.stderr)
        return 1
    godot = os.environ.get("GODOT_BIN", "godot")
    timeout = int(getattr(args, "timeout", 180) or 180)
    passed, failed, skipped = [], [], []
    for brick in snippets:
        bid = brick["id"]
        if not brick["self_test_path"]:
            print("SKIP snippet %s（feature.yaml 没有 validation.self_test）" % bid)
            skipped.append(bid)
            continue
        command = [godot, "--headless", "--path", ROOT, "-s", brick["self_test_path"]]
        try:
            proc = subprocess.run(command, cwd=ROOT, capture_output=True,
                                  text=True, timeout=timeout)
            output = (proc.stdout or "") + (proc.stderr or "")
            ok = proc.returncode == 0
        except subprocess.TimeoutExpired:
            proc, output, ok = None, "", False
        except OSError as exc:
            print("FAIL snippet %s: 无法执行 %s (%s)" % (bid, godot, exc), file=sys.stderr)
            failed.append(bid)
            continue
        if ok:
            print("PASS snippet %s" % bid)
            passed.append(bid)
        else:
            code = "timeout" if proc is None else "exit=%d" % proc.returncode
            print("FAIL snippet %s (%s)" % (bid, code))
            tail = [ln for ln in output.splitlines() if ln.strip()][-8:]
            for line in tail:
                print("    " + line.rstrip())
            failed.append(bid)

    payload = _snippet_payload(bricks)
    payload["snippet_check"] = {
        "checked_at": _now(),
        "godot": godot,
        "passed": passed,
        "failed": failed,
        "skipped": skipped,
    }
    _write_snippet_index(payload)

    total = len(passed) + len(failed)
    print("SNIPPET SUMMARY: %d/%d passed" % (len(passed), total))
    if failed:
        print("STALE: " + ", ".join(failed), file=sys.stderr)
        return 1
    print("SNIPPET TEST PASS (exit 0)")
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
        ("index", cmd_index, "生成积木目录 + 知识点目录"),
        ("build", cmd_build, "配方 → 场景 + 测试清单"),
        ("test", cmd_test, "单进程联合测试"),
        ("snippets", cmd_snippets, "知识点自测（只验自洽，不验组合）"),
        ("all", cmd_all, "index + build + test（不含 snippets）"),
    ):
        p = sub.add_parser(name, help=help_text)
        p.add_argument("--recipe", action="append", default=[],
                       help="只处理指定配方 id（可重复）")
        p.set_defaults(func=handler)
        if name == "snippets":
            p.add_argument("--id", action="append", default=[],
                           help="只测指定知识点 id（可重复）")
            p.add_argument("--timeout", type=int, default=180,
                           help="单个知识点自测超时秒数（默认 180）")
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
