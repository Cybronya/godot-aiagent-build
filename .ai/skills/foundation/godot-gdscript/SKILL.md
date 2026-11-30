# Skill Identity

## Skill ID

godot-gdscript

## Skill Name

Godot GDScript

## Version

1.0

## Category

foundation

# Registry Metadata

本章节是本 Skill 的 Canonical Metadata。
Registry 仅索引本 Skill，不重复维护这些字段。

## Load Policy

conditional

## Dependencies

### Required

[]

### Related

[]

## Ownership

负责本 Skill 所定义的 Godot GDScript 能力边界，不负责其他 Skill 的专属实现。

# Description

负责 Godot GDScript 编码规范、脚本结构、类型与可维护性约束。

# Purpose

为 Agent 提供明确、可发现、可验证的 Godot GDScript 能力边界。

# Responsibility

## 负责

- 定义本领域的结构、规则与工作流程。
- 在任务涉及本领域时提供实施与验证依据。

## 不负责

- 不接管其他 Skill 的专属职责。
- 不修改 Framework、Registry 或其他 Skill 的 Canonical Metadata。

# Trigger Conditions

- 用户任务明确涉及 Godot GDScript。
- 其他 Skill 的工作流明确需要本领域能力。
- 需要检查或验证本领域相关修改。

# Input Contract

- 当前任务目标。
- 相关项目 Context。
- 涉及本领域的现有文件、结构或约束。

# Workflow

1. 理解任务目标与当前 Context。
2. 检查相关项目结构与现有实现。
3. 按本 Skill 的责任边界制定或执行修改。
4. 验证修改结果是否符合本 Skill 的约束。
5. 输出结果与验证状态。

# Output Contract

- 清晰说明执行内容。
- 列出关键修改与验证结果。
- 不输出超出本 Skill 责任边界的决策。

# Validation

## Validation Method

检查相关文件、结构、规则和任务结果是否满足本 Skill 的责任边界。

## Success Criteria

- 修改符合本 Skill 的规则。
- 未破坏其他 Skill 的责任边界。
- 验证结果可复现。

## Status Update

报告成功、失败、未完成项及其原因。

# Failure Handling

定义：

- 识别本 Skill 执行中的错误、缺失输入或验证失败。
- 在不越权的前提下采取可逆回退或停止操作。
- 涉及职责边界、核心架构或破坏性变更时请求用户确认。


# Code Library

本 Skill 维护一个外部优质 GDScript 代码库，供 Agent 学习与参考。

## 分类边界

- `examples/` — **Agent 自制**的示例代码（沉淀的可复用写法）。
- `code_library/sources/` — 从 GitHub 下载的原始仓库代码（含 LICENSE、_meta.json）。
- `code_library/references/<domain>/` — 蒸馏后的参考片段，头部注释含出处、
  许可证、commit。**带 `.gdignore`，Godot 不会导入这些脚本。**
- `code_library/catalog.yaml` — 机器可读索引（domain / repo / parse_status 等）。
- `code_library/INDEX.md` — 人读索引与检索规则。**检索时先读 INDEX.md。**

## 收集与更新流程

工具：`tools/github_collector.py`（纯标准库）

```text
search   # GitHub API 按 star 自动发现 (language:gdscript, 许可证白名单过滤)
fetch    # codeload tarball 下载, 抽取 .gd/.gdshader + LICENSE + README
catalog  # 蒸馏到 references/, sha256 去重, 生成 catalog.yaml + INDEX.md
check    # scratch 工程 + godot --headless 批量 parse 检查, 回填 parse_status
distill  # 打分 + 能力域聚类 → code_library/DIGEST.md / distill.json
reindex  # 从 catalog.yaml 重写 INDEX.md
```

- `GITHUB_TOKEN` 环境变量可选，用于提高搜索 API 速率（10 -> 30 次/分）。
- 只收宽松许可证（MIT/BSD/CC0/Apache 等）；GPL/AGPL/未知许可证的仓库默认跳过。
- 重新收集：`catalog` 会重建 references 与索引；`check` 回填 parse 状态。

## 蒸馏与知识固化（2026-11-29 增补）

`catalog` 只是「去重 + 索引」，不等于可复用。真正的蒸馏是三步：

```text
check    # 真 parse 校验（Script.reload()），回填 parse_status
distill  # 打分 + 17 个能力域聚类 → code_library/DIGEST.md + distill.json
promote  # 选中片段 → Features/<name> 脚手架（实现仍需 Agent 重写）
```

- 检索顺序：`DIGEST.md`（先按能力域看 Top）→ `catalog.yaml` 全文 → `references/`。
- `DIGEST.md` / `distill.json` 由 `tools/godot_distill.py` 生成，**不要手改**。
- 蒸馏后的自研资产放 `examples/<domain>/`：带出处头 + headless 自测
  （`godot --headless --path . -s res://.../test_xxx.gd`）。

### 校验口径（重要）

旧 harness 用 `load(path) != null` 判 parse 成功，但 Godot 对语法错误、
未知标识符的文件**同样返回非空 GDScript**，因此历史 `parse_status: OK` 是假阳性。
正确写法是 `(res as GDScript).reload()` 取 `Error`。

- 全库 7770 个去重片段实测：**OK 1770 / FAIL 5788 / shader 212**（4.7.2.stable）。
- FAIL 主因是片段依赖原工程：autoload、`class_name`、预加载资源、信号连接。
- 只校验部分仓库：`check --repos a/b,c/d`，其余条目状态保持不变。
- 全量一次跑会超出单次 headless 时限，按 1000–1600 片段分块跑（每块约 2 分钟）。

## Agent 使用规则

1. 片段是**学习参考**，不是可直接复制的生产代码。
2. 落地前必须按本项目约定适配：片段保留原始 `class_name`，直接复制会产生全局类
   冲突（应改 preload 或改名）；同时注意 Health 子节点约定、
   `add_to_group("enemies")`、Orchestration 契约等。
3. `parse_status: FAIL` = 片段依赖原工程上下文，参考思路为主。
4. 片段许可证信息在头部注释；对外发布需遵守对应许可证（含署名义务）。

## 推荐工作流：片段 → Feature 化

收集片段的价值在于学习，最终沉淀为项目自己的可复用资产：

0. **统一搜索**：`python .ai/tools/feature_registry/search_assets.py --query "关键词"`
   同时检索 Features 资产库与参考片段库（--json 供机器消费）。
1. **检索学习**：任务需要某能力时，先看已有 Feature 是否满足；没有则从
   code_library 找相关片段（读 `INDEX.md`，按 domain / 关键词查 `catalog.yaml`），
   理解其思路。
2. **抽象简化**：剥掉原工程的场景耦合与具体 NodePath，套用本项目约定
   （Health 子节点、`add_to_group("enemies")`、信号命名、Orchestration 契约），
   只保留可复用的核心逻辑。
3. **落成 Feature**：`python tools/github_collector.py promote --snippet <id>
   --name <feature_name>` 生成 `Features/<name>/` 脚手架并自动刷新资产库；
   然后重写实现、补全 feature.yaml、实现真实自测。
   **不要**把片段直接拷进业务代码。
4. **复用登记**：Feature 进入 feature registry（feature_index.json /
   feature_graph.json）后，后续任务经 search_assets.py 优先复用 Feature；
   片段本身只作参考，永不进入运行时。

对应 `AGENT_ONBOARDING.md` Rule 2：已有 Feature 直接复用；没有时先查
code_library 找参考实现，再抽象成新 Feature。片段是教材，Feature 才是资产。

## 自学习回路（云端）

`tools/godot_selflearn.py` 把「搜索 → 学习 → 升级」串成可重复的一轮：

```bash
export GODOT_BIN=$HOME/work/godot
~/py311/bin/python3 tools/godot_selflearn.py status
nohup ~/py311/bin/python3 tools/godot_selflearn.py cycle --repos 2 --promote 1 > ~/work/selflearn.log 2>&1 &
```

一轮做什么：

1. **找缺口**：读 `code_library/distill.json`，按高分片段数排序，取最弱能力域（默认 `--min-strong 10 --gaps 3`）。
2. **搜索**：按缺口用 GitHub Search 找新的 GDScript 仓库；跳过已收集/已尝试、fork、archived、许可证不在白名单、描述不相关的仓库。
3. **学习**：`github_collector.py fetch → catalog → check`，用 headless Godot 的 `GDScript.reload()` 真 parse（`load()` 会把语法错误误报成 OK）。
4. **蒸馏**：`godot_distill.py` 重算能力域覆盖与分数。
5. **升级**：从本轮新增的 parse-OK 高分片段里挑最强的，机械迁移成
   `Features/<gap>_<name>/`：移除 `class_name`（避免全局类冲突），保留出处/
   许可证头，从源码提取接口写 `feature.yaml`，并生成最小可运行自测；
   自测输出 `PASS` 才保留，否则整目录回滚。
6. **记账**：`code_library/SELFLEARN.md`（人读摘要）+ `SELFLEARN.json`（历史与下轮依据）。

只升级指定仓库的片段（排查/补录用）：

```bash
~/py311/bin/python3 tools/godot_selflearn.py upgrade --slugs owner__repo --promote 2 --min-score 50
```

约束与坑：

- `catalog` 重建会重算全部条目；已修成按 `sha256` 继承旧 `parse_status`，否则每跑一次就把既有 headless 校验成果清零。
- 单仓库最多收 800 个 `.gd`；GitHub 未认证 Search 限 10 次/分钟、核心 API 60 次/小时。
- catalog ≈5 分钟、distill ≈3.5 分钟；SSH 单命令别超过约 290 秒，长任务放后台轮询日志。
- 升级产物是**机械迁移**，只保证可加载/可实例化；进入运行时前仍需人工按项目约定抽象。


# LEGO 组合与联合测试（扩充阶段）

初衷不变：外部代码只提供**思路**，资产是我们自己抽象出来的可组合积木；
片段与机械迁移产物都不直接进入运行时。

## 三层结构

| 层 | 位置 | 作用 |
| --- | --- | --- |
| 积木 | `Features/<id>/`（`feature.yaml` + `template.yaml` + 入口场景 + 自测） | 单块能力，自己拥有状态与接口 |
| 配方 | `lego/<recipe>.yaml` | 选积木、覆写导出属性、声明测试夹具/动作/最小断言 |
| 世界 | `Scenes/lego/*.tscn` + `lego_manifest.json` | 由配方生成，只组合不复制代码 |

## 命令

```bash
export GODOT_BIN=$HOME/work/godot
~/py311/bin/python3 tools/godot_lego.py index   # 积木目录（可组合 / 待抽象 / 依赖悬空）
~/py311/bin/python3 tools/godot_lego.py build   # 配方 → 场景 + 测试清单
~/py311/bin/python3 tools/godot_lego.py test    # 单进程联合测试
~/py311/bin/python3 tools/godot_lego.py snippets # 知识点自测（只验自洽，不验组合）
~/py311/bin/python3 tools/godot_lego.py all     # index + build + test（不含 snippets）
```

- `index` 输出 `Features/LEGO.md`（积木，人读）、`.ai/context/lego_index.json`（机器读），
  以及 `Features/SNIPPETS.md` + `.ai/context/snippet_index.json`（知识点）。
  没有入口场景 / `template.yaml` 的 Feature 是 **snippet（知识点）**，不能进配方。
- `build` 只为可组合积木生成 `[node ... instance=ExtResource]`，不改写任何 Feature 源码。
- `test` 在一个 headless 进程里同时加载全部世界（x 偏移 800×index 隔离），
  每世界按自己的 `frames` 冻结，再做最小成功判定：
  `method` / `prop` / `signal` / `exists` / `group`。
- 夹具（`fixtures`）是测试环境的一部分：`entity`（带碰撞的实体）、`point`、`scene`，
  可挂 `health`。动作只有 `damage` / `heal` / `call`，按 `frame` 执行。

## 配方示例

```yaml
id: hazard_pod
root: Node2D
frames: 20
bricks:
  - {id: health, node: Health, params: {max_health: 6}}
  - {id: damage_aura, node: Aura, params: {damage: 2, radius: 64.0, interval_seconds: 0.1}}
  - {id: death_spawner, node: DeathSpawner,
     params: {spawn_scene_path: "res://Features/collect_pickup/CollectPickup.tscn"}}
fixtures:
  - {node: Player, type: entity, position: [40, 0], group: players, health: {max_health: 10}}
actions:
  - {frame: 0, type: damage, target: Health, amount: 6}
checks:
  - {type: method, target: Health, method: is_dead, equals: true}
  - {type: prop, target: Aura, prop: tick_count, equals: 3}
  - {type: method, target: Player/Health, method: get_current_health, equals: 4}
  - {type: group, group: lego_spawned, count: 1}
```

## 积木与知识点（两种形态，别硬造场景）

不是所有学来的代码都该做成积木；强行给静态类/Resource 建场景只会污染积木目录的可信度。

| 形态 | 条件 | 进配方 | 验证到哪一步 |
| --- | --- | --- | --- |
| `brick` 积木 | 有入口场景 + `template.yaml` | ✅ | 自测 + `lego` 联合最小判定 |
| `snippet` 知识点 | 只有脚本（静态类 / Resource / 需宿主挂载的 Node） | ❌ | 只跑 `validation.self_test` |

- 知识点的用途是**按需复制**：`Features/SNIPPETS.md` 每条给出 `usage` 一行，
  需要时把思路搬进当前 Feature，再按本项目约定改造。
- 它不测「能不能插进乐高」，但必须测「自己还能不能跑」，否则半年后不可信：
  `godot_lego.py snippets` 逐个执行，失败者标 `STALE`。
- 编辑器工具（如 `editor_tooling_ply_vertices`）、带他人业务耦合的片段，
  不属于这两类，应当归档或删除，不要为了凑数造积木。
- 形态可显式声明：`feature.yaml` 的 `composition.mode: brick | snippet`；
  省略时按「有无入口场景」自动推断。

## 扩充流程（每块新积木）

1. `index` 看缺口与 blocked 清单，优先补最常用的能力。
2. 从 `code_library` 只取**思路**，剥掉原工程的场景耦合与命名，按本项目约定重写。
3. 交付真实入口场景 + `template.yaml` + `feature.yaml` + 可执行自测（PASS/FAIL 退出码）。
4. 写一条 `lego/*.yaml` 配方，让新积木与既有积木协作（真实交互，不是并存）。
5. `godot_lego.py all` 全绿后，才刷新 `feature_index.json` 并提交。

## 已知边界

- 联合测试是**最小成功判定**：加载、节点、数值、信号、组计数；不替代各 Feature 的完整自测。
- 配方只能组合有入口场景的积木；机械升级产物（空接口、无场景）先当知识点收下
  （`Features/SNIPPETS.md`），用够三次再抽象成积木。
- 世界隔离靠坐标与 `process_mode` 冻结；需要真实物理互动的世界要留足帧预算。


# 知识点知识库（按游戏种类查，SQLite）

积木与知识点回答「这一块能不能用」；知识库回答「这个玩法的东西都在哪、它们怎么连」。

- 落地：`.ai/knowledge/godot_knowledge.db`（SQLite，8847 节点 / 3.5 万边；
  人读 `Features/KNOWLEDGE.md`，机器读 `.ai/context/knowledge_index.json`）。
- 结构照 ComfyUI：节点 + 类型化端口 + 连线。
  - `nodes.kind`：`code`（外部代码 8570）、`feature`（35）、`capability`（端口类型 87）、
    `genre`（27 种，含「通用」）、`context`（插件 / 编辑器工具 / 框架 / 示例 / 模板）、`recipe`、`repo`、`category`。
  - `ports`：Feature 的 `provides` 是 out 端口，`requires` 是 in 端口；两端 `type` 相同即可连线。
  - `edges.rel`：`in_genre`、`uses_capability`、`wires_to`、`shares_capability`、
    `provides`、`requires`、`evidence_for`、`uses`、`covers`、`part_of`、`in_category`、`duplicate_of`。
- 种类多标签挂接：`in_genre.weight >= 1` 是仓库名/路径关键词命中；`0.4` 是
  `genre_domain_hint`（领域兜底，如 `combat` → 俯视角动作/动作平台），不要把兜底当精确证据。

```bash
~/py311/bin/python3 tools/godot_kb.py build      # 全量重建 db + KNOWLEDGE.md + JSON
~/py311/bin/python3 tools/godot_kb.py stats
~/py311/bin/python3 tools/godot_kb.py genre shooter
~/py311/bin/python3 tools/godot_kb.py search "dash"
~/py311/bin/python3 tools/godot_kb.py node feature:health
~/py311/bin/python3 tools/godot_kb.py path feature:projectile recipe:hazard_pod
~/py311/bin/python3 tools/godot_kb.py compose health
```

- 数据库是生成物，不手工改；重建后与 `Features/KNOWLEDGE.md` 一起提交。
- `compose` / `wires_to` 只是端口匹配建议，不等于通过联合测试；能不能用仍看 `godot_lego.py all`。



# References

- .ai/config/SKILL_TEMPLATE.md
- .ai/config/skill-schema.yaml
- code_library/INDEX.md
- tools/github_collector.py


# Examples

当任务涉及 Godot GDScript 时，先读取本 Skill，再根据 Workflow 执行与验证。
