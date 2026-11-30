# LEGO 知识点目录（自动生成）

由 `python tools/godot_lego.py index` 生成，Source of Truth 是各 `Features/<id>/feature.yaml`。

这些是**知识点（snippet）而不是积木**：没有入口场景 / `template.yaml`，不能进 `lego/*.yaml` 配方，也不会生成场景。用法是：需要时按 `usage` 一行把代码搬进当前 Feature，然后按本项目约定改造。

它们不测「能否插进乐高」，但**测「自己还能不能跑」**：`python tools/godot_lego.py snippets`。

| id | 类别 | 一句话用途 | 提供能力 | 依赖 | 自测 |
| --- | --- | --- | --- | --- | --- |
| `anima_behaviour` | animation | var mt = MotionTrigger.new(); mt.play_in_on_ready = true; add_child(mt); mt.add_child(AnimationPlayer.new()) | animation_trigger, motion_entry_exit, auto_animation_playback | - | ✅ 通过 |
| `attribute_editor` | combat | var table = AttributeTable.new(); table.add_attribute("health", 100, 0, 200, "int"); table.update_attribute("health", 50) | gameplay_attributes, stat_management, attribute_validation | - | ✅ 通过 |
| `audio_player_pool` | audio | var pool = $AudioPlayerPool; pool.play(sound) 播放音效，pool.prepare(stream) 获取播放器后手动控制 | audio_pool, sfx_playback, volume_fade | - | ✅ 通过 |
| `blackboard` | ai | var bb = Blackboard.new(); bb.set_value("target", node); var target = bb.get_value("target") | behavior_tree_blackboard, shared_data_store | - | ✅ 通过 |
| `clean_copy` | general | PathRegistry.add_path("levels", "res://levels/forest"); var paths = PathRegistry.get_paths("levels") | project_settings_registry, path_list_management, string_replacement_map | - | ✅ 通过 |
| `editor_tooling_ply_vertices` | component | const S = preload("res://Features/editor_tooling_ply_vertices/editor_tooling_ply_vertices.gd"); var x = S.new() | learned_editor_tooling, ply_vertices | - | ✅ 通过 |
| `flying_letter` | animation | var f = FlyingLetter.new(); f.setup("100", Vector2(100,100)); add_child(f) | floating_text, damage_number, experience_popup | - | ✅ 通过 |
| `pedestal_interaction` | ui | var p = PedestalInteraction.new(); p.expected_item_id = 1; p.join_puzzle_group("puzzle1"); p.place_item(1) | puzzle_interaction, item_placement, puzzle_group_coordinator | - | ✅ 通过 |
| `pickable_audio` | audio | var audio = InteractionAudio3D.new(); audio.grab_sound = grab_wav; audio.on_picked_up() | 3d_spatial_audio, interaction_sound, velocity_volume_attenuation | - | ✅ 通过 |
| `save_load_versionprovider` | component | const S = preload("res://Features/save_load_versionprovider/save_load_versionprovider.gd"); var x = S.new() | learned_save_load, versionprovider | - | ✅ 通过 |

## 统计

- 知识点：10
- 最近自测：2026-11-30T12:07:21.856213+00:00（passed 10 / failed 0）
