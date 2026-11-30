# 知识点知识库（KNOWLEDGE）

> 按**游戏种类**整理的知识点数据库。落地为 SQLite，结构借鉴 ComfyUI：
> 节点（node）+ 类型化端口（port）+ 连线（edge）。分类节点是树，能力/证据/连线是网。

- 数据库：`.ai/knowledge/godot_knowledge.db`（23.2 MB，schema `godot_knowledge/v1`）
- 构建时间：2026-11-30T12:57:04Z
- 规模：**8847 个节点 / 35320 条边 / 99 个端口**

## 三种形态，各有各的位置

| 形态 | 判定 | 参与配方 | 联合测试 | 本库中的位置 |
| --- | --- | --- | --- | --- |
| 积木 brick | 有入口场景 + template.yaml | ✅ | ✅ | `kind='feature'`，`mode='brick'` |
| 知识点 snippet | 只有脚本 | ❌ | 只跑自身 self_test | `kind='feature'`，`mode='snippet'` |
| 代码片段 code | 外部仓库收录的原始实现 | ❌ | 只做静态 parse | `kind='code'` + `evidence_for` 弱证据 |

## 按游戏种类

每个种类是一个 `genre` 节点，挂在 动作/角色扮演/策略/模拟/解谜/叙事/社交 分组下；
代码片段按仓库名 + 路径关键词多标签挂接（同一条代码可以属于多个种类，这就是网状）；
纯领域代码（如 `combat`）在没有关键词命中时，会以 `genre_domain_hint`、权重 0.4 兜底挂到相关种类。

因此「代码知识点」一列是「关键词命中 + 领域兜底」的总数，精确命中可用 `in_genre` 边的 weight 过滤。

| 游戏种类 | 说明 | 代码知识点 | 积木/知识点 | 配方 | 主要能力 |
| --- | --- | ---: | ---: | ---: | --- |
| 动作平台 | 横向卷轴、跳跃、重力与平台关卡 | 1604 | 19 | 3 | `action_lock`、`attack_trigger`、`boolean_source`、`camera_feedback` |
| 角色扮演 | 属性、任务、对话、背包与成长 | 992 | 16 | 3 | `action_lock`、`attribute_validation`、`boolean_source`、`boolean_target` |
| 俯视角动作 | 塞尔达式自由移动、近战与场景交互 | 767 | 20 | 3 | `action_lock`、`attack_trigger`、`boolean_source`、`boolean_target` |
| 银河恶魔城 | 能力门禁、地图回环与探索解锁 | 509 | 17 | 3 | `action_lock`、`boolean_source`、`boolean_target`、`camera_feedback` |
| Roguelike | 程序化地牢、单局循环与永久死亡 | 410 | 15 | 3 | `action_lock`、`attack_trigger`、`attribute_validation`、`chase_behavior` |
| 射击 | 弹道、武器、弹幕与远程命中 | 260 | 14 | 3 | `action_lock`、`attack_trigger`、`camera_feedback`、`contact_damage_dealing` |
| 即时战略 | 单位指挥、资源与战争迷雾 | 217 | 2 | 1 | `attack_trigger`、`emitter_composition`、`projectile`、`ranged_attack` |
| 潜行 | 视野锥、警戒值与隐蔽行动 | 168 | 3 | 0 | `camera_feedback`、`chase_behavior`、`patrol_movement`、`screen_shake` |
| 派对 / 小游戏 | 短局规则、多人同屏与问答 | 92 | 1 | 0 | `damage_number`、`experience_popup`、`floating_text` |
| 音游 | 节拍、谱面与判定窗口 | 90 | 1 | 0 | `camera_feedback`、`screen_shake` |
| 战棋 | 格子战场、回合制与行动序 | 61 | 11 | 3 | `action_lock`、`attribute_validation`、`contact_damage_dealing`、`cooldown` |
| 桌面 / 棋 | 棋盘、回合与规则裁决 | 57 | 0 | 0 | — |
| 卡牌 | 牌库、手牌与抽弃循环 | 43 | 1 | 0 | `attribute_validation`、`gameplay_attributes`、`stat_management` |
| 文字冒险 | 指令解析与交互小说 | 23 | 0 | 0 | — |
| 模拟经营 | 经济、生产链与城镇管理 | 12 | 3 | 0 | `heal_source`、`health_display`、`health_visualization`、`node_save_protocol` |
| 沙盒 / 建造 | 体素、地形编辑与自由建造 | 12 | 1 | 0 | `node_save_protocol`、`save_slots`、`world_snapshot` |
| 放置 / 点击 | 增量数值、转生与离线收益 | 8 | 0 | 0 | — |
| 策略 / 4X | 回合策略、六边形地图与文明发展 | 5 | 1 | 0 | `attribute_validation`、`gameplay_attributes`、`stat_management` |
| 格斗 | 招式、判定框、连段与帧数据 | 4 | 11 | 3 | `action_lock`、`camera_feedback`、`contact_damage_dealing`、`cooldown` |
| 竞速 | 车辆、漂移、圈速与赛道 | 4 | 2 | 0 | `camera_feedback`、`input_driven_movement`、`player_control`、`screen_shake` |
| 生存 | 饥饿口渴、采集合成与昼夜循环 | 1 | 13 | 3 | `action_lock`、`chase_behavior`、`contact_damage_dealing`、`cooldown` |
| 解谜 / 益智 | 机关、消除与逻辑关卡 | 1 | 5 | 0 | `boolean_source`、`boolean_target`、`damage_number`、`door_state` |
| 恐怖 | 理智值、光源与惊吓节奏 | 1 | 3 | 0 | `boolean_target`、`camera_feedback`、`chase_behavior`、`door_state` |
| 塔防 | 路径、波次与防御塔升级 | 0 | 13 | 3 | `action_lock`、`attack_trigger`、`contact_damage_dealing`、`cooldown` |
| 通用 | 不绑定具体玩法，任何游戏都能用的组件与工具 | 0 | 9 | 0 | `3d_spatial_audio`、`and_logic`、`animation_trigger`、`audio_feedback` |
| 视觉小说 | 分支对话、立绘演出与好感度 | 0 | 2 | 0 | `damage_number`、`experience_popup`、`floating_text`、`node_save_protocol` |
| 体育 | 球类、比分与规则判定 | 0 | 1 | 0 | `camera_feedback`、`screen_shake` |

## 领域分布（代码节点）

| 领域 | 片段数 |
| --- | ---: |
| `ui` | 3687 |
| `general` | 2051 |
| `movement` | 785 |
| `combat` | 601 |
| `save` | 425 |
| `animation` | 320 |
| `input` | 210 |
| `ai` | 184 |
| `state_machine` | 114 |
| `audio` | 99 |
| `network` | 94 |

## 端口：能力类型就是连线类型

Feature 的 `provides` 是输出端口，`requires` 是输入端口，类型都是 `capability` 节点。
两端类型相同即可连线，和 ComfyUI 的 IMAGE/LATENT 端口一个道理。

| 能力类型（端口） | 端口数 |
| --- | ---: |
| `health_state` | 9 |
| `death_event` | 2 |
| `cooldown` | 2 |
| `consumable_pickup` | 2 |
| `character_movement` | 2 |
| `world_snapshot` | 1 |
| `waypoint_locomotion` | 1 |
| `volume_fade` | 1 |
| `versionprovider` | 1 |
| `velocity_volume_attenuation` | 1 |
| `trigger_event` | 1 |
| `toggle_source` | 1 |
| `target_following` | 1 |
| `stun_state` | 1 |

### 自动推出的可连线

`wires_to` 边：A 的输出能力正好是 B 的输入需求。

| 输出方 | → | 输入方 | 匹配 |
| --- | --- | --- | --- |
| cooldown [feature] | → | i_frames [feature] | 端口匹配：cooldown |
| health [feature] | → | contact_damage [feature] | 端口匹配：health_state |
| health [feature] | → | damage_aura [feature] | 端口匹配：health_state |
| health [feature] | → | death_spawner [feature] | 端口匹配：death_event |
| health [feature] | → | heal_pickup [feature] | 端口匹配：health_state |
| health [feature] | → | health_bar [feature] | 端口匹配：health_state |
| health [feature] | → | hit_flash [feature] | 端口匹配：health_state |
| health [feature] | → | i_frames [feature] | 端口匹配：health_state |

## 使用场景（代码节点的落地判断）

| 场景 | 片段数 |
| --- | ---: |
| 引擎插件 / Addon | 4079 |
| 未归类代码 | 2036 |
| 示例 / 官方 Demo | 1916 |
| 编辑器工具 | 286 |
| 游戏模板 | 170 |
| 框架 / 库 | 83 |

## 配方

| 配方 | 说明 |
| --- | --- |
| `hazard_pod` | 毒雾容器：光环周期伤害范围内玩家，死亡掉落拾取物 |
| `iframe_guard` | 无敌帧守门：同一窗口内第二次伤害被拒绝，窗口结束后恢复受击 |
| `projectile_lane` | 抛射物走廊：弹体命中靶子并自释放 |

## 网状导航示例

- `code:bitbrain__beehave__addons__beehave__blackboard.gd` 到 `feature:health`：2 跳
  - blackboard.gd [code] → 俯视角动作 [genre] → health [feature]
- `feature:projectile` 到 `recipe:hazard_pod`：2 跳
  - projectile [feature] → health_state [capability] → hazard_pod [recipe]
- `genre:shooter` 到 `feature:health`：1 跳
  - 射击 [genre] → health [feature]
- `genre:roguelike` 到 `cap:death_event`：1 跳
  - Roguelike [genre] → death_event [capability]

## 命令

```bash
export GODOT_BIN=$HOME/work/godot
~/py311/bin/python3 tools/godot_kb.py build      # 重建数据库 + 本文件 + JSON 索引
~/py311/bin/python3 tools/godot_kb.py stats
~/py311/bin/python3 tools/godot_kb.py search "dash"
~/py311/bin/python3 tools/godot_kb.py genre shooter
~/py311/bin/python3 tools/godot_kb.py genre all
~/py311/bin/python3 tools/godot_kb.py node feature:health
~/py311/bin/python3 tools/godot_kb.py neighbors feature:health --rel provides
~/py311/bin/python3 tools/godot_kb.py tree kb/genre/action
~/py311/bin/python3 tools/godot_kb.py path feature:health genre:roguelike
~/py311/bin/python3 tools/godot_kb.py compose health
```

## 数据来源与维护

| 来源 | 用途 |
| --- | --- |
| `.ai/skills/foundation/godot-gdscript/code_library/catalog.yaml` | 8570 条外部代码片段 |
| `.ai/context/feature_index.json` | Feature 能力端口与依赖 |
| `.ai/context/lego_index.json` / `snippet_index.json` | 形态、用法、自测 |
| `.ai/context/feature_graph.json` | Feature 关系 |
| `.ai/learning/external_code/feature_links/` | 代码 → Feature 弱证据 |
| `lego/*.yaml` | 配方 |

数据库是**生成物**：由 `tools/godot_kb.py build` 全量重建，不手工改。
`Features/LEGO.md` 只讲积木，`Features/SNIPPETS.md` 只讲知识点，
本文件负责「按游戏种类找东西」和「看它们怎么连」。
