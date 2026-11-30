# LEGO 积木目录（自动生成）

由 `python tools/godot_lego.py index` 生成；Source of Truth 是各 `Features/<id>/feature.yaml` 与 `template.yaml`。

组合方式：在 `lego/<recipe>.yaml` 里按 `id` 选择积木并覆写导出属性，然后 `python tools/godot_lego.py build && python tools/godot_lego.py test`。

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
| `anima_behaviour` | animation | - | - | - | ❌ 无入口场景、无 template.yaml |
| `attribute_editor` | combat | - | - | - | ❌ 无入口场景、无 template.yaml |
| `audio_player_pool` | audio | - | player_prepared(player: AudioStreamPlayer) | - | ❌ 无入口场景、无 template.yaml |
| `blackboard` | ai | - | - | - | ❌ 无入口场景、无 template.yaml |
| `clean_copy` | general | - | - | - | ❌ 无入口场景、无 template.yaml |
| `editor_tooling_ply_vertices` | component | - | - | - | ❌ 无入口场景、无 template.yaml |
| `flying_letter` | animation | - | letter_finished | - | ❌ 无入口场景、无 template.yaml |
| `pedestal_interaction` | ui | - | item_placed(item_id: int), item_removed(), state_changed(is_correct: bool), puzzle_solved() | - | ❌ 无入口场景、无 template.yaml |
| `pickable_audio` | audio | - | - | - | ❌ 无入口场景、无 template.yaml |
| `save_load_versionprovider` | component | - | - | - | ❌ 无入口场景、无 template.yaml |

## 统计

- 积木：35（可组合 25 / 待抽象 10）

## 待抽象（不可进入组合配方）

- `anima_behaviour`：无入口场景、无 template.yaml
- `attribute_editor`：无入口场景、无 template.yaml
- `audio_player_pool`：无入口场景、无 template.yaml
- `blackboard`：无入口场景、无 template.yaml
- `clean_copy`：无入口场景、无 template.yaml
- `editor_tooling_ply_vertices`：无入口场景、无 template.yaml
- `flying_letter`：无入口场景、无 template.yaml
- `pedestal_interaction`：无入口场景、无 template.yaml
- `pickable_audio`：无入口场景、无 template.yaml
- `save_load_versionprovider`：无入口场景、无 template.yaml
