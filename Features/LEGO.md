# LEGO 积木目录（自动生成）

由 `python tools/godot_lego.py index` 生成；Source of Truth 是各 `Features/<id>/feature.yaml` 与 `template.yaml`。

组合方式：在 `lego/<recipe>.yaml` 里按 `id` 选择积木并覆写导出属性，然后 `python tools/godot_lego.py build && python tools/godot_lego.py test`。

没有入口场景 / `template.yaml` 的 Feature 是**知识点**，不在这张表里，见 [SNIPPETS.md](SNIPPETS.md)。

| id | 类别 | 根类型 | 信号 | 依赖 | 可组合 |
| --- | --- | --- | --- | --- | --- |
| `attack_emitter` | component | Node2D | attacked, attack_performed, attack_hit | - | ✅ |
| `chase_movement` | behavior | CharacterBody2D | - | - | ✅ |
| `collect_pickup` | interactive | Area2D | collected | - | ✅ |
| `condition_gate` | logic | Node | fulfilled | - | ✅ |
| `contact_damage` | interactive | Area2D | - | health_state | ✅ |
| `cooldown` | component | Node | cooldown_started, cooldown_finished | - | ✅ |
| `damage_aura` | interactive | Node2D | ticked | health_state | ✅ |
| `death_spawner` | component | Node | spawned | death_event | ✅ |
| `heal_pickup` | interactive | Area2D | - | health_state | ✅ |
| `health` | component | Node | health_changed, died | - | ✅ |
| `health_bar` | component | Node2D | - | health_state | ✅ |
| `hit_flash` | component | Node2D | flashing | health_state | ✅ |
| `i_frames` | component | Node | protected | health_state, cooldown | ✅ |
| `knockback` | component | CharacterBody2D | knockback_changed | - | ✅ |
| `moving_platform` | world | AnimatableBody2D | - | - | ✅ |
| `openable_door` | logic | StaticBody2D | state_changed | - | ✅ |
| `patrol_movement` | movement | CharacterBody2D | waypoint_reached | - | ✅ |
| `player_movement` | behavior | CharacterBody2D | - | - | ✅ |
| `projectile` | component | Area2D | hit, finished | health_state | ✅ |
| `save_game` | logic | Node | game_saved, game_loaded | - | ✅ |
| `screen_shake` | component | Camera2D | shaking | - | ✅ |
| `sfx_pool` | component | Node | played | - | ✅ |
| `state_machine` | logic | Node | state_changed | - | ✅ |
| `stun` | component | CharacterBody2D | stunned | health_state | ✅ |
| `trigger_switch` | interactive | Area2D | activated | - | ✅ |

## 统计

- 积木：35（可组合 25）
- 知识点（snippet，不进配方）：10 —— 见 SNIPPETS.md
