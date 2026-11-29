> 修复记录：本轮 `catalog` 重建曾把既有 `parse_status` 清零，已按内容 sha 从 HEAD 恢复（1785 条 OK）并修复 collector 的继承逻辑；下表中的覆盖率是本轮修复前的瞬时值，下一轮起为修复后口径。

# Godot 自学习回路 — 2026-11-29T17:18:02Z

由 `tools/godot_selflearn.py cycle` 自动生成。

## 本轮

| 项目 | 值 |
|---|---|
| catalog 条目 | 8492 → 8570 (+78) |
| 去重片段 | 7806 → 7884 (+78) |
| parse OK | 13 → 15 (+2) |
| 来源仓库 | 94 → 96 (+2) |
| 本轮目标缺口 | modding, editor_tooling, ai_pathfinding |
| 新抓仓库 | jarneson/godot-ply, awkwardpolygons/cartographer |
| 新增片段 | 78 |
| 升级 Feature | 1 |

## 能力域变化（高分片段数）

| 能力域 | 前 | 后 | 变化 |
|---|---|---|---|
| procedural | 37 | 40 | +3 |
| editor_tooling | 7 | 8 | +1 |
| ui | 189 | 190 | +1 |
| data_resource | 51 | 49 | -2 |
| modding | 6 | 2 | -4 |

## 本轮新学到的 Top 片段

| 分数 | 片段 | 能力域 | parse | 来源 |
|---|---|---|---|---|
| 50.3 | `jarneson__godot-ply__addons__ply__nodes__ply_vertices.gd` | editor_tooling | OK | jarneson/godot-ply |
| 50.3 | `jarneson__godot-ply__addons__ply__nodes__ply_wireframe.gd` | editor_tooling | OK | jarneson/godot-ply |

## 升级为可复用资产

- ✅ `Features/editor_tooling_ply_vertices/` ← `jarneson__godot-ply__addons__ply__nodes__ply_vertices.gd` （editor_tooling, 分 50.3, 自测 PASS）

## 下一轮建议

- `modding`（高分 2 条）→ 搜索词 `mod loader`
- `editor_tooling`（高分 8 条）→ 搜索词 `editor plugin`
- `ai_pathfinding`（高分 24 条）→ 搜索词 `pathfinding`
- `combat_health`（高分 28 条）→ 搜索词 `health damage`

## 历史

| 时间 | 新仓库 | 新增片段 | 升级 |
|---|---|---|---|
| 2026-11-29T17:18:02Z | 2 | 78 | 1 |
| 2026-11-29T16:59:21Z | 2 | 36 | 1 |
