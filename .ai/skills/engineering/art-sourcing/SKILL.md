# Skill Identity

## Skill ID

art-sourcing

## Skill Name

Art Sourcing

## Version

1.0

## Category

engineering

# Registry Metadata

## Load Policy

conditional

## Dependencies

### Required

- None

### Related

- godot-art-assets

## Ownership

负责外网美术素材的采集、下载台账、素材盘点、整理入库与许可证署名，产出 art-source 暂存区与 art-library 成品库。

# Description

本 Skill 用于指导 Agent 从 OpenGameArt.org 等外网来源采集 2D 美术素材，并按可复现、可追溯、可署名的方式落成素材库。

# Purpose

解决"游戏缺美术素材、需要从外网获取"的问题：把散落的下载动作变成有台账、有盘点、有整理方案、有许可证约束的标准链路。

# Responsibility

## 负责

- 素材检索、下载、缓存完整性校验与解压
- 下载台账（MANIFEST.json / catalog.json）维护
- 素材盘点（inventory.json / INVENTORY.md）
- 整理方案生成与执行（plan.json / PLAN.md → art-library）
- 图集切分与预览
- 许可证与署名信息的保留和传递

## 不负责

- 项目内已有资源的命名规范、manifest 与绑定（由 godot-art-assets 负责）
- 视觉语义判断与最终美术风格取舍
- 把素材库整体搬进 Godot 项目目录（会拖垮导入流程）
- 未经用户确认的大批量删除或覆盖

# Trigger Conditions

当用户要求采集、下载、补充、盘点或整理外网美术素材时加载。

典型任务包括：

- 从 OpenGameArt 抓取指定素材包
- 重建下载台账或盘点已下载素材
- 把暂存素材整理进素材库
- 切分图集或生成预览图
- 核对素材许可证与署名

# Input Contract

输入应包含：

- 素材来源（站点或具体 submission slug 列表）
- 暂存区与成品库路径（缺省用 `ART_SOURCE_ROOT` / `ART_LIBRARY_ROOT`）
- 是否允许落盘（默认只出方案）
- 目标 Godot 项目根（用于 res:// 路径换算）

# Workflow

1. 读取本 Skill 与 `.ai/tools/art_collector/README.md`。
2. 确认暂存区与成品库路径，导出 `ART_SOURCE_ROOT` / `ART_LIBRARY_ROOT`。
3. 用 `list_search.py` 确认来源站点可检索、结构符合预期。
4. 用 `fetch_oga.py` 下载并解压；已缓存文件按 Content-Length 校验，缺失自动补下。
5. 用 `build_catalog.py` 维护下载台账，用 `analyze_assets.py` 盘点暂存区。
6. 用 `organize_library.py` 生成整理方案，先看 PLAN.md 再决定是否执行。
7. 执行整理时显式使用 `apply_plan.py --execute`；默认保持干跑。
8. 需要切帧时先用 `preview_sheet.py` 确认行，再用 `slice_sheet.py` 切分。
9. 保留每个素材包的 ATTRIBUTION.md，向用户报告许可证与署名要求。
10. 清理临时文件并输出完成报告。

# Output Contract

完成任务后输出：

- 采集与整理范围（来源、素材包、文件数）
- 暂存区与成品库路径
- 下载台账与盘点产物路径
- 实际执行的动作（下载 / 整理 / 切分）
- 许可证与署名提示
- 验证结果与剩余问题

# Validation

## Validation Method

按链路逐段验证：`fetch_oga.py` 退出码与下载统计、`analyze_assets.py` 的 packs 计数、`organize_library.py` 的 planned/leftover 统计、`apply_plan.py` 干跑输出，确认目标已存在时是 skipped 而非覆盖。

## Success Criteria

- 素材可从外网重复获取，缓存可校验
- 台账与盘点产物已生成且数量可解释
- 整理方案可复算，重复执行不会覆盖已有文件
- 许可证与署名信息随素材保留
- 素材库位于 Godot 项目目录之外

## Status Update

- PASS：链路各段均跑通且产物一致
- WARNING：链路可用但存在需要人工确认的素材或权限项
- FAIL：关键环节失败或台账与实际素材不一致

# References

- `.ai/tools/art_collector/README.md`：工具清单、环境变量、安全约束与实测记录
- `art-source/README.md`：暂存区 / 成品库 / Godot 项目三层目录分工
- `art-source/<pack>/ATTRIBUTION.md`：各素材包作者与许可证

# Collaboration

## Dependencies

Canonical dependency data is defined in Registry Metadata → Dependencies。本章节不重复维护 dependency 数据。

## Related Skills

素材入库后若需要在 Godot 项目内建立稳定资源 ID、命名规范与绑定，交由 godot-art-assets 处理。

## Communication Rules

- 本 Skill 只负责素材从外网到素材库的采集链。
- 涉及项目内资源目录、命名与绑定时移交 godot-art-assets。
- 不以"整理素材"为理由把素材库搬进 Godot 项目目录。

# Tool Usage

```bash
export ART_SOURCE_ROOT=~/work/art-source
export ART_LIBRARY_ROOT=~/work/art-library
export GODOT_PROJECT_ROOT=~/work/game

python3 .ai/tools/art_collector/list_search.py 1 24
python3 .ai/tools/art_collector/fetch_oga.py --workers 8
python3 .ai/tools/art_collector/build_catalog.py --pages 1 --per-page 24
python3 .ai/tools/art_collector/analyze_assets.py
python3 .ai/tools/art_collector/organize_library.py
python3 .ai/tools/art_collector/apply_plan.py            # 干跑
python3 .ai/tools/art_collector/apply_plan.py --execute  # 落盘
python3 .ai/tools/art_collector/preview_sheet.py <sheet> --cell 16 --out preview.png
python3 .ai/tools/art_collector/slice_sheet.py DETECT <sheet>
```

# Memory Interaction

## Read

允许读取：素材来源清单、许可证与署名信息、长期有效的目录约定。

## Write

只保存长期有效的采集约定与素材清单，不保存临时下载状态。

# Failure Handling

- 源站不可达或限速：降低并发并重试，已下载文件按缓存命中处理。
- 解压缺依赖：安装 Pillow / py7zr 后重跑，py7zr 缺失时 `.7z` 包会失败。
- 暂存区被移动操作掏空导致方案为空：先用 `fetch_oga.py` 补齐暂存区，再重跑整理。
- 目标文件已存在：保持跳过，不覆盖；如需替换必须先取得用户确认。
- 许可证不明的素材：不入库，先报告作者与许可证来源。

# Permission Model

允许：

- 在暂存区与成品库内创建、下载、解压、盘点
- 生成方案、台账与盘点产物
- 执行 `apply_plan.py --execute` 整理素材（目标已存在时自动跳过）

需要确认：

- 删除素材或覆盖已有素材
- 把素材库整体复制进 Godot 项目目录
- 引入许可证不明确的素材
- 变更采集清单（MANIFEST / TARGETS）

# Skill Completion Report

完成后输出：

```text
Skill:

任务:

修改内容:

验证结果:

状态:

后续建议:
```

# Notes

- 采集工具源码只进仓库，素材二进制只留在 `~/work`，两者分离。
- 仓库内副本通过 `ART_SOURCE_ROOT` / `ART_LIBRARY_ROOT` 指向真实数据目录，默认值仅在脚本与数据同目录时成立。
