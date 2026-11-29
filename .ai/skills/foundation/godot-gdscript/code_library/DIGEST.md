# Code Library Distillation Digest — 2026-11-30

由 `tools/godot_distill.py` 生成，供 Agent 做检索前置过滤。本次扫描 **7849** 个去重片段。

## 怎么用

1. 任务需要某能力时，先看下表定位能力域，再读对应 Top 片段，最后才去翻 `catalog.yaml` 全文。
2. 分数只代表「独立可读性 + 接口密度」，**不代表质量或适配性**；落地仍需按项目约定重写。
3. `parse_status=FAIL` 的片段只作思路参考；`含 class_name` 的必须改名或改 preload。
4. 片段永远是教材：正式产物进 `Features/`，不要直接拷进业务代码。

## 打分口径

- parse OK +25 / 未校验 +8；40–400 行 +15
- 接口密度（函数/signal/@export）最多 +10；文档注释 +5；signal/@export +8
- 原工程耦合（res:// 路径、get_node 字面路径、$NodePath）最多 −20
- 自带 `class_name` −5；stars 最多 +8

## 能力域覆盖

| 能力域 | 片段数 | 其中高分(≥45) |
|---|---|---|
| ui | 946 | 148 |
| state_machine | 380 | 52 |
| procedural | 357 | 35 |
| movement | 341 | 67 |
| input | 299 | 80 |
| inventory_items | 297 | 34 |
| save_load | 247 | 33 |
| debug | 245 | 30 |
| data_resource | 242 | 49 |
| network | 236 | 29 |
| animation | 221 | 59 |
| camera | 142 | 55 |
| audio | 134 | 24 |
| ai_pathfinding | 126 | 25 |
| combat_health | 124 | 12 |
| editor_tooling | 91 | 6 |
| modding | 76 | 4 |

## ai_pathfinding — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 64.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__nodes__Navigation__TileCollisionGenerator.gd` | 121 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; @export; 含 class_name(需改名) | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/nodes/Navigation/TileCollisionGenerator.gd) |
| 64.4 | `GDQuest__godot-steering-ai-framework__godot__Demos__AvoidCollisions__Spawner.gd` | 70 | OK | parse OK; 体量适中; 6 个函数; @export | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/AvoidCollisions/Spawner.gd) |
| 64.4 | `GDQuest__godot-steering-ai-framework__godot__Demos__GroupBehaviors__Spawner.gd` | 96 | OK | parse OK; 体量适中; 9 个函数; @export | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/GroupBehaviors/Spawner.gd) |
| 64.4 | `GDQuest__godot-steering-ai-framework__godot__Demos__PopulateItemList.gd` | 72 | OK | parse OK; 体量适中; 5 个函数; signal  | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/PopulateItemList.gd) |
| 64.1 | `GDQuest__godot-steering-ai-framework__godot__Demos__AvoidCollisions__AvoidCollisionsDemo.gd` | 48 | OK | parse OK; 体量适中; 5 个函数; @export; 耦合 $NodePath 引用x1 | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/AvoidCollisions/AvoidCollisionsDemo.gd) |
| 64.1 | `GDQuest__godot-steering-ai-framework__godot__Demos__GroupBehaviors__GroupBehaviorsDemo.gd` | 86 | OK | parse OK; 体量适中; 8 个函数; @export; 耦合 $NodePath 引用x1 | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/GroupBehaviors/GroupBehaviorsDemo.gd) |
| 63.7 | `GDQuest__godot-steering-ai-framework__godot__Demos__Arrive__ArriveDemo.gd` | 58 | OK | parse OK; 体量适中; 6 个函数; @export; 耦合 $NodePath 引用x2 | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/Arrive/ArriveDemo.gd) |
| 63.7 | `GDQuest__godot-steering-ai-framework__godot__Demos__Face__FaceDemo.gd` | 68 | OK | parse OK; 体量适中; 6 个函数; @export; 耦合 $NodePath 引用x2 | [GDQuest/godot-steering-ai-framework](https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/Face/FaceDemo.gd) |

## animation — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.1 | `dialogic-godot__dialogic__addons__dialogic__Example Assets__bbcode_transitions__bbcode_transition_effect.gd` | 111 | OK | parse OK; 体量适中; 3 个函数; 有文档注释; @export; 含 class_name(需改名) | [dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Example%20Assets/bbcode_transitions/bbcode_transition_effect.gd) |
| 64.6 | `gdquest-demos__godot-open-rpg__src__common__screen_transitions__screen_transition.gd` | 91 | OK | parse OK; 体量适中; 4 个函数; 有文档注释; signal ; 耦合 $NodePath 引用x1; 含 class_name(需改名) | [gdquest-demos/godot-open-rpg](https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/common/screen_transitions/screen_transition.gd) |
| 64.5 | `Maaack__Godot-Game-Template__addons__maaacks_music_controller__base__scripts__music_controller.gd` | 189 | OK | parse OK; 体量适中; 22 个函数; 有文档注释; @export; 含 class_name(需改名) | [Maaack/Godot-Game-Template](https://github.com/Maaack/Godot-Game-Template/blob/5cc611f7dfcd1850f0f5877c8315dd59a0388938/addons/maaacks_music_controller/base/scripts/music_controller.gd) |
| 64.3 | `Ark2000__PankuConsole__addons__panku_console__modules__screen_notifier__log_item.gd` | 58 | OK | parse OK; 体量适中; 5 个函数; @export | [Ark2000/PankuConsole](https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/screen_notifier/log_item.gd) |
| 63.9 | `godot-escoria__escoria-demo-game__addons__escoria-core__game__core-scripts__esc_animation_player.gd` | 292 | OK | parse OK; 体量适中; 15 个函数; 有文档注释; signal ; 含 class_name(需改名) | [godot-escoria/escoria-demo-game](https://github.com/godot-escoria/escoria-demo-game/blob/92e650697717/addons/escoria-core/game/core-scripts/esc_animation_player.gd) |
| 63.9 | `godot-escoria__escoria-demo-game__addons__escoria-core__patterns__state_machine__state.gd` | 85 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; signal ; 含 class_name(需改名) | [godot-escoria/escoria-demo-game](https://github.com/godot-escoria/escoria-demo-game/blob/92e650697717/addons/escoria-core/patterns/state_machine/state.gd) |
| 63.8 | `nathanhoad__godot_sound_manager__addons__sound_manager__abstract_audio_player_pool.gd` | 163 | OK | parse OK; 体量适中; 13 个函数; @export | [nathanhoad/godot_sound_manager](https://github.com/nathanhoad/godot_sound_manager/blob/1c041582db80/addons/sound_manager/abstract_audio_player_pool.gd) |
| 63.8 | `MrEliptik__godot_ui_components__scenes__balatro__scripts__drawn_cards.gd` | 99 | OK | parse OK; 体量适中; 6 个函数; @export | [MrEliptik/godot_ui_components](https://github.com/MrEliptik/godot_ui_components/blob/22d235569061/scenes/balatro/scripts/drawn_cards.gd) |

## audio — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.6 | `dialogic-godot__dialogic__addons__dialogic__Modules__Choice__node_choice_button.gd` | 124 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Choice/node_choice_button.gd) |
| 64.5 | `Maaack__Godot-Game-Template__addons__maaacks_music_controller__base__scripts__music_controller.gd` | 189 | OK | parse OK; 体量适中; 22 个函数; 有文档注释; @export; 含 class_name(需改名) | [Maaack/Godot-Game-Template](https://github.com/Maaack/Godot-Game-Template/blob/5cc611f7dfcd1850f0f5877c8315dd59a0388938/addons/maaacks_music_controller/base/scripts/music_controller.gd) |
| 64.5 | `Maaack__Godot-Game-Template__addons__maaacks_ui_sound_controller__base__scripts__ui_sound_controller.gd` | 213 | OK | parse OK; 体量适中; 20 个函数; 有文档注释; @export; 含 class_name(需改名) | [Maaack/Godot-Game-Template](https://github.com/Maaack/Godot-Game-Template/blob/5cc611f7dfcd1850f0f5877c8315dd59a0388938/addons/maaacks_ui_sound_controller/base/scripts/ui_sound_controller.gd) |
| 64.0 | `crystal-bit__godot-game-template__addons__ggt-core__autoload__game_settings_config.gd` | 152 | OK | parse OK; 体量适中; 16 个函数; signal  | [crystal-bit/godot-game-template](https://github.com/crystal-bit/godot-game-template/blob/e9dc8926d156/addons/ggt-core/autoload/game_settings_config.gd) |
| 63.8 | `bitbrain__godot-gamejam__godot__settings__user_settings.gd` | 89 | OK | parse OK; 体量适中; 9 个函数; signal  | [bitbrain/godot-gamejam](https://github.com/bitbrain/godot-gamejam/blob/159f2c47196a/godot/settings/user_settings.gd) |
| 57.6 | `godotengine__godot-demo-projects__audio__generator__generator_demo.gd` | 47 | OK | parse OK; 体量适中; 5 个函数; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/audio/generator/generator_demo.gd) |
| 57.5 | `GodotVR__godot-xr-tools__addons__godot-xr-tools__audio__surface_audio_type.gd` | 44 | OK | parse OK; 体量适中; 有文档注释; @export; 耦合 硬编码 res:// 路径x1; 含 class_name(需改名) | [GodotVR/godot-xr-tools](https://github.com/GodotVR/godot-xr-tools/blob/6c6189bdfcdf855052ef1aeb9f3e0ec4c7a7eb60/addons/godot-xr-tools/audio/surface_audio_type.gd) |
| 56.6 | `godotengine__godot-demo-projects__audio__device_changer__Changer.gd` | 47 | OK | parse OK; 体量适中; 4 个函数; 耦合 $NodePath 引用x4 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/audio/device_changer/Changer.gd) |

## camera — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 67.3 | `godotengine__godot-demo-projects__3d__waypoints__waypoint.gd` | 115 | OK | parse OK; 体量适中; 有文档注释; @export; 耦合 $NodePath 引用x2 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/waypoints/waypoint.gd) |
| 67.3 | `GodotVR__godot-xr-tools__addons__godot-xr-tools__staging__loading_screen.gd` | 154 | OK | parse OK; 体量适中; 12 个函数; 有文档注释; signal @export; 耦合 $NodePath 引用x4 | [GodotVR/godot-xr-tools](https://github.com/GodotVR/godot-xr-tools/blob/6c6189bdfcdf855052ef1aeb9f3e0ec4c7a7eb60/addons/godot-xr-tools/staging/loading_screen.gd) |
| 66.8 | `godotengine__godot-demo-projects__3d__physical_light_camera_units__options.gd` | 121 | OK | parse OK; 体量适中; 14 个函数; 有文档注释; @export; 耦合 $NodePath 引用x12 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/physical_light_camera_units/options.gd) |
| 66.0 | `godotengine__godot-demo-projects__3d__truck_town__vehicles__follow_camera.gd` | 99 | OK | parse OK; 体量适中; 4 个函数; @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/truck_town/vehicles/follow_camera.gd) |
| 66.0 | `godotengine__godot-demo-projects__misc__large_world_coordinates__controls.gd` | 65 | OK | parse OK; 体量适中; 5 个函数; @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/misc/large_world_coordinates/controls.gd) |
| 65.5 | `godotengine__godot-demo-projects__xr__openxr_spectator_view__cameras__stabilized_camera.gd` | 54 | OK | parse OK; 体量适中; 有文档注释; @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_spectator_view/cameras/stabilized_camera.gd) |
| 64.9 | `godotengine__godot-demo-projects__compute__texture__water_plane__water_plane.gd` | 261 | OK | parse OK; 体量适中; 9 个函数; @export; 耦合 硬编码 res:// 路径x1/$NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/compute/texture/water_plane/water_plane.gd) |
| 64.4 | `ramokz__phantom-camera__addons__phantom_camera__scripts__resources__phantom_camera_noise_3d.gd` | 305 | OK | parse OK; 体量适中; 30 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x1; 含 class_name(需改名) | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/scripts/resources/phantom_camera_noise_3d.gd) |

## combat_health — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.6 | `godotengine__godot-demo-projects__2d__finite_state_machine__player__weapon__sword.gd` | 127 | OK | parse OK; 体量适中; 10 个函数; signal ; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/finite_state_machine/player/weapon/sword.gd) |
| 64.2 | `gdquest-demos__godot-make-pro-2d-games__actors__health__Status.gd` | 45 | OK | parse OK; 体量适中; 3 个函数; signal  | [gdquest-demos/godot-make-pro-2d-games](https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/actors/health/Status.gd) |
| 64.0 | `ramaureirac__godot-tactical-rpg__data__models__view__control__tactics__t_ctrl_res.gd` | 71 | OK | parse OK; 体量适中; 7 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [ramaureirac/godot-tactical-rpg](https://github.com/ramaureirac/godot-tactical-rpg/blob/cfe785e5b6f8/data/models/view/control/tactics/t_ctrl_res.gd) |
| 64.0 | `ramaureirac__godot-tactical-rpg__data__models__world__combat__participant__pawn__pawn_res.gd` | 76 | OK | parse OK; 体量适中; 4 个函数; 有文档注释; signal ; 含 class_name(需改名) | [ramaureirac/godot-tactical-rpg](https://github.com/ramaureirac/godot-tactical-rpg/blob/cfe785e5b6f8/data/models/world/combat/participant/pawn/pawn_res.gd) |
| 61.9 | `ramaureirac__godot-tactical-rpg__data__modules__tactics__level__pawn__pawn.gd` | 113 | OK | parse OK; 体量适中; 13 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x1/$NodePath 引用x4; 含 class_name(需改名) | [ramaureirac/godot-tactical-rpg](https://github.com/ramaureirac/godot-tactical-rpg/blob/cfe785e5b6f8/data/modules/tactics/level/pawn/pawn.gd) |
| 60.3 | `godotengine__godot-demo-projects__2d__role_playing_game__combat__combatants__combatant.gd` | 44 | OK | parse OK; 体量适中; 5 个函数; signal @export; 耦合 $NodePath 引用x2; 含 class_name(需改名) | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/role_playing_game/combat/combatants/combatant.gd) |
| 58.5 | `godotengine__godot-demo-projects__2d__role_playing_game__combat__combatants__health.gd` | 35 | OK | parse OK; 4 个函数; signal @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/role_playing_game/combat/combatants/health.gd) |
| 57.8 | `ramaureirac__godot-tactical-rpg__data__models__world__stats__stats_res.gd` | 46 | OK | parse OK; 体量适中; 有文档注释; @export; 耦合 硬编码 res:// 路径x1; 含 class_name(需改名) | [ramaureirac/godot-tactical-rpg](https://github.com/ramaureirac/godot-tactical-rpg/blob/cfe785e5b6f8/data/models/world/stats/stats_res.gd) |

## data_resource — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.6 | `dialogic-godot__dialogic__addons__dialogic__Editor__dialogic_editor.gd` | 71 | OK | parse OK; 体量适中; 8 个函数; 有文档注释; signal ; 含 class_name(需改名) | [dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Editor/dialogic_editor.gd) |
| 64.8 | `GodotNuts__GodotFirebase__addons__godot-firebase__firebase__firebase.gd` | 168 | OK | parse OK; 体量适中; 8 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x2/$NodePath 引用x7 | [GodotNuts/GodotFirebase](https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/godot-firebase/firebase/firebase.gd) |
| 64.4 | `ramokz__phantom-camera__addons__phantom_camera__scripts__resources__phantom_camera_noise_2d.gd` | 232 | OK | parse OK; 体量适中; 24 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x1; 含 class_name(需改名) | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/scripts/resources/phantom_camera_noise_2d.gd) |
| 64.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__resources__ReferenceNodeResource__ReferenceNodeResource.gd` | 53 | OK | parse OK; 体量适中; 4 个函数; 有文档注释; signal ; 含 class_name(需改名) | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/resources/ReferenceNodeResource/ReferenceNodeResource.gd) |
| 64.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__resources__SaveableResource__SaveableResource.gd` | 134 | OK | parse OK; 体量适中; 12 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/resources/SaveableResource/SaveableResource.gd) |
| 64.4 | `nezvers__Godot-GameTemplate__addons__resource_manager__scripts__ResourcePropertyEditor.gd` | 45 | OK | parse OK; 体量适中; 5 个函数; @export | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/resource_manager/scripts/ResourcePropertyEditor.gd) |
| 64.2 | `dreadpon__godot_spatial_gardener__addons__dreadpon.spatial_gardener__arborist__placement_transform.gd` | 53 | OK | parse OK; 体量适中; 4 个函数; @export | [dreadpon/godot_spatial_gardener](https://github.com/dreadpon/godot_spatial_gardener/blob/77b822f50ded7211f91c0f0588d7b7c8bedac5f6/addons/dreadpon.spatial_gardener/arborist/placement_transform.gd) |
| 64.0 | `don-tnowe__godot-resources-as-sheets-plugin__addons__resources_spreadsheet_view__editor_resource_array_picker.gd` | 73 | OK | parse OK; 体量适中; 6 个函数; signal  | [don-tnowe/godot-resources-as-sheets-plugin](https://github.com/don-tnowe/godot-resources-as-sheets-plugin/blob/3363e0d2136c/addons/resources_spreadsheet_view/editor_resource_array_picker.gd) |

## debug — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 64.3 | `Ark2000__PankuConsole__addons__panku_console__modules__native_logger__godot_log_monitor.gd` | 63 | OK | parse OK; 体量适中; 4 个函数; signal  | [Ark2000/PankuConsole](https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/native_logger/godot_log_monitor.gd) |
| 63.6 | `csprance__gecs__addons__gecs__debug__gecs_editor_graph_panel.gd` | 394 | OK | parse OK; 体量适中; 16 个函数; 有文档注释; signal ; 含 class_name(需改名) | [csprance/gecs](https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/debug/gecs_editor_graph_panel.gd) |
| 60.8 | `heroiclabs__nakama-godot__test_suite__base_test.gd` | 137 | OK | parse OK; 体量适中; 17 个函数; 有文档注释 | [heroiclabs/nakama-godot](https://github.com/heroiclabs/nakama-godot/blob/6dc7b3951d98/test_suite/base_test.gd) |
| 59.7 | `crystal-bit__godot-game-template__addons__debug_menu__debug_menu.gd` | 626 | OK | parse OK; 14 个函数; 有文档注释; @export; 耦合 $NodePath 引用x5 | [crystal-bit/godot-game-template](https://github.com/crystal-bit/godot-game-template/blob/e9dc8926d156/addons/debug_menu/debug_menu.gd) |
| 59.4 | `godot-extended-libraries__godot-debug-menu__addons__debug_menu__debug_menu.gd` | 484 | OK | parse OK; 12 个函数; 有文档注释; @export; 耦合 $NodePath 引用x5 | [godot-extended-libraries/godot-debug-menu](https://github.com/godot-extended-libraries/godot-debug-menu/blob/ff124615a7da981722b3927343b9965a6a156718/addons/debug_menu/debug_menu.gd) |
| 57.0 | `bitbrain__beehave__addons__beehave__debug__global_debugger.gd` | 74 | OK | parse OK; 体量适中; 5 个函数 | [bitbrain/beehave](https://github.com/bitbrain/beehave/blob/fe589153fa780a3f88989578ceb5f539afffb7c2/addons/beehave/debug/global_debugger.gd) |
| 57.0 | `bitbrain__beehave__addons__beehave__debug__new_node_blackboard.gd` | 85 | OK | parse OK; 体量适中; 4 个函数 | [bitbrain/beehave](https://github.com/bitbrain/beehave/blob/fe589153fa780a3f88989578ceb5f539afffb7c2/addons/beehave/debug/new_node_blackboard.gd) |
| 57.0 | `hi-godot__godot-ai__plugin__addons__godot_ai__utils__log_buffer.gd` | 71 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; 含 class_name(需改名) | [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai/blob/a799acfa49cd9510738b7976355aae85cf7577b9/plugin/addons/godot_ai/utils/log_buffer.gd) |

## editor_tooling — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.0 | `HungryProton__scatter__addons__proton_scatter__src__stack__inspector_plugin__ui__modifier__components__base_parameter.gd` | 63 | OK | parse OK; 体量适中; 8 个函数; signal  | [HungryProton/scatter](https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/stack/inspector_plugin/ui/modifier/components/base_parameter.gd) |
| 63.3 | `jarneson__godot-ply__addons__ply__gui__inspector__spin_slider.gd` | 176 | OK | parse OK; 体量适中; 10 个函数; signal  | [jarneson/godot-ply](https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/gui/inspector/spin_slider.gd) |
| 56.0 | `don-tnowe__godot-resources-as-sheets-plugin__addons__resources_spreadsheet_view__plugin.gd` | 47 | OK | parse OK; 体量适中; 6 个函数 | [don-tnowe/godot-resources-as-sheets-plugin](https://github.com/don-tnowe/godot-resources-as-sheets-plugin/blob/3363e0d2136c/addons/resources_spreadsheet_view/plugin.gd) |
| 55.8 | `don-tnowe__godot-resources-as-sheets-plugin__addons__resources_spreadsheet_view__editor_view.gd` | 541 | OK | parse OK; 34 个函数; signal ; 耦合 硬编码 res:// 路径x1 | [don-tnowe/godot-resources-as-sheets-plugin](https://github.com/don-tnowe/godot-resources-as-sheets-plugin/blob/3363e0d2136c/addons/resources_spreadsheet_view/editor_view.gd) |
| 53.9 | `ramokz__phantom-camera__addons__phantom_camera__inspector__phantom_camera_inspector_plugin.gd` | 50 | OK | parse OK; 体量适中; 3 个函数; 耦合 硬编码 res:// 路径x1 | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/inspector/phantom_camera_inspector_plugin.gd) |
| 52.7 | `mhgolkar__Arrow__nodes__entry__inspector.gd` | 88 | OK | parse OK; 体量适中; 3 个函数; 耦合 $NodePath 引用x3 | [mhgolkar/Arrow](https://github.com/mhgolkar/Arrow/blob/5c0291c72e0fe1c1ac3024cb68826caa213532ee/nodes/entry/inspector.gd) |
| 42.1 | `ramokz__phantom-camera__addons__phantom_camera__scripts__panel__editor.gd` | 27 | OK | parse OK | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/scripts/panel/editor.gd) |
| 39.3 | `mhgolkar__Arrow__scripts__editor__panels__inspector.gd` | 138 | FAIL | parse FAIL(依赖原工程); 体量适中; 11 个函数; signal  | [mhgolkar/Arrow](https://github.com/mhgolkar/Arrow/blob/5c0291c72e0fe1c1ac3024cb68826caa213532ee/scripts/editor/panels/inspector.gd) |

> 本域有 2 条低于阈值的条目，仅作补充参考。

## input — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 70.6 | `godotengine__godot-demo-projects__3d__squash_the_creeps__Player.gd` | 78 | OK | parse OK; 体量适中; 3 个函数; 有文档注释; signal @export; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/squash_the_creeps/Player.gd) |
| 69.5 | `Maaack__Godot-Game-Template__addons__maaacks_game_template__base__nodes__utilities__capture_focus.gd` | 76 | OK | parse OK; 体量适中; 7 个函数; 有文档注释; @export | [Maaack/Godot-Game-Template](https://github.com/Maaack/Godot-Game-Template/blob/5cc611f7dfcd1850f0f5877c8315dd59a0388938/addons/maaacks_game_template/base/nodes/utilities/capture_focus.gd) |
| 69.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__nodes__DebugPausing__DebugPausing.gd` | 82 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; @export | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/nodes/DebugPausing/DebugPausing.gd) |
| 65.6 | `RodZill4__material-maker__material_maker__html5.gd` | 86 | OK | parse OK; 体量适中; 3 个函数; signal  | [RodZill4/material-maker](https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/html5.gd) |
| 65.5 | `godotengine__godot-demo-projects__xr__openxr_composition_layers__handle_pointers.gd` | 84 | OK | parse OK; 体量适中; 3 个函数; @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_composition_layers/handle_pointers.gd) |
| 65.5 | `godotengine__godot-demo-projects__xr__openxr_hand_tracking_demo__hand_mesh.gd` | 45 | OK | parse OK; 体量适中; 有文档注释; @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_hand_tracking_demo/hand_mesh.gd) |
| 65.3 | `godotengine__godot-demo-projects__3d__platformer__touch_screen_ui__virtual_joystick__virtual_joystick.gd` | 179 | OK | parse OK; 体量适中; 9 个函数; 有文档注释; @export; 耦合 $NodePath 引用x2; 含 class_name(需改名) | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/platformer/touch_screen_ui/virtual_joystick/virtual_joystick.gd) |
| 64.9 | `godotengine__godot-demo-projects__2d__dodge_the_creeps__player.gd` | 58 | OK | parse OK; 体量适中; 4 个函数; signal @export; 耦合 $NodePath 引用x3 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/dodge_the_creeps/player.gd) |

## inventory_items — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.2 | `nathanhoad__godot_dialogue_manager__addons__dialogue_manager__nodes__responses_menu__dialogue_responses_menu.gd` | 201 | OK | parse OK; 体量适中; 9 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [nathanhoad/godot_dialogue_manager](https://github.com/nathanhoad/godot_dialogue_manager/blob/ebfc3f0cb6e146f8b27c76be288157fcde0f0ffc/addons/dialogue_manager/nodes/responses_menu/dialogue_responses_menu.gd) |
| 65.1 | `RodZill4__material-maker__material_maker__panels__library__library_tree.gd` | 64 | OK | parse OK; 体量适中; 3 个函数; @export | [RodZill4/material-maker](https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/library/library_tree.gd) |
| 64.6 | `dialogic-godot__dialogic__addons__dialogic__Modules__StyleEditor__Components__style_layer_tree.gd` | 57 | OK | parse OK; 体量适中; 3 个函数; signal  | [dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/StyleEditor/Components/style_layer_tree.gd) |
| 64.3 | `mhgolkar__Arrow__scripts__editor__quick_preferences.gd` | 59 | OK | parse OK; 体量适中; 4 个函数; signal  | [mhgolkar/Arrow](https://github.com/mhgolkar/Arrow/blob/5c0291c72e0fe1c1ac3024cb68826caa213532ee/scripts/editor/quick_preferences.gd) |
| 64.2 | `dreadpon__godot_spatial_gardener__addons__dreadpon.spatial_gardener__scene_converter__convert_dialog.gd` | 69 | OK | parse OK; 体量适中; 10 个函数; signal  | [dreadpon/godot_spatial_gardener](https://github.com/dreadpon/godot_spatial_gardener/blob/77b822f50ded7211f91c0f0588d7b7c8bedac5f6/addons/dreadpon.spatial_gardener/scene_converter/convert_dialog.gd) |
| 63.9 | `viniciusgerevini__godot-aseprite-wizard__addons__AsepriteWizard__interface__shared__tree__resource_tree.gd` | 59 | OK | parse OK; 体量适中; 8 个函数; signal ; 耦合 $NodePath 引用x1 | [viniciusgerevini/godot-aseprite-wizard](https://github.com/viniciusgerevini/godot-aseprite-wizard/blob/18ebea9868ea567782ae9e53b27ad260dbc8e062/addons/AsepriteWizard/interface/shared/tree/resource_tree.gd) |
| 63.3 | `mhgolkar__Arrow__scripts__editor__panels__preferences_ald_menu.gd` | 46 | OK | parse OK; 体量适中; 3 个函数; signal  | [mhgolkar/Arrow](https://github.com/mhgolkar/Arrow/blob/5c0291c72e0fe1c1ac3024cb68826caa213532ee/scripts/editor/panels/preferences_ald_menu.gd) |
| 63.1 | `RodZill4__material-maker__addons__gut__gui__ResultsTree.gd` | 372 | OK | parse OK; 体量适中; 21 个函数; signal @export; 耦合 硬编码 res:// 路径x3/$NodePath 引用x1 | [RodZill4/material-maker](https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/addons/gut/gui/ResultsTree.gd) |

## modding — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 67.2 | `hi-godot__godot-ai__migration_bridge__migration_coordinator.gd` | 217 | OK | parse OK; 体量适中; 6 个函数; 有文档注释; signal ; 耦合 硬编码 res:// 路径x4 | [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai/blob/a799acfa49cd9510738b7976355aae85cf7577b9/migration_bridge/migration_coordinator.gd) |
| 58.5 | `hi-godot__godot-ai__plugin__addons__godot_ai__utils__update_activation_runner.gd` | 395 | OK | parse OK; 体量适中; 18 个函数; 有文档注释; 耦合 硬编码 res:// 路径x5 | [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai/blob/a799acfa49cd9510738b7976355aae85cf7577b9/plugin/addons/godot_ai/utils/update_activation_runner.gd) |
| 56.2 | `GodotModding__godot-mod-loader__addons__mod_loader__restart_notification.gd` | 38 | OK | parse OK; 4 个函数; @export | [GodotModding/godot-mod-loader](https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/mod_loader/restart_notification.gd) |
| 45.7 | `barcoderdev__unitypackage_godot__unitypackage_godot__lib__unitypackage__lib__quaterion_builder.gd` | 49 | OK | parse OK; 体量适中; 含 class_name(需改名) | [barcoderdev/unitypackage_godot](https://github.com/barcoderdev/unitypackage_godot/blob/63ca781aff8ff3ab94c32f7f114fea6249e07f2b/unitypackage_godot/lib/unitypackage/lib/quaterion_builder.gd) |
| 44.5 | `KoBeWi__Godot-Universal-Mod-Manager__Nodes__PathEdit.gd` | 47 | unchecked | 未校验; 体量适中; 5 个函数; signal @export; 耦合 $NodePath 引用x3 | [KoBeWi/Godot-Universal-Mod-Manager](https://github.com/KoBeWi/Godot-Universal-Mod-Manager/blob/80a2590d11f56d9b5d91f7a9f827b360fdeb640c/Nodes/PathEdit.gd) |
| 42.8 | `GodotModding__godot-mod-loader__addons__JSON_Schema_Validator__json_schema_validator.gd` | 520 | OK | parse OK; 11 个函数; 耦合 $NodePath 引用x1; 含 class_name(需改名) | [GodotModding/godot-mod-loader](https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/JSON_Schema_Validator/json_schema_validator.gd) |
| 42.3 | `GodotModding__godot-mod-loader__addons__mod_loader__mod_loader.gd` | 260 | FAIL | parse FAIL(依赖原工程); 体量适中; 4 个函数; 有文档注释; signal ; 耦合 硬编码 res:// 路径x2 | [GodotModding/godot-mod-loader](https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/mod_loader/mod_loader.gd) |
| 41.9 | `KoBeWi__Godot-Universal-Mod-Manager__addons__AutoExportVersion__VersionProvider.gd` | 144 | unchecked | 未校验; 体量适中; 9 个函数; 有文档注释; 耦合 硬编码 res:// 路径x1 | [KoBeWi/Godot-Universal-Mod-Manager](https://github.com/KoBeWi/Godot-Universal-Mod-Manager/blob/80a2590d11f56d9b5d91f7a9f827b360fdeb640c/addons/AutoExportVersion/VersionProvider.gd) |

> 本域有 4 条低于阈值的条目，仅作补充参考。

## movement — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 70.6 | `godotengine__godot-demo-projects__3d__squash_the_creeps__Player.gd` | 78 | OK | parse OK; 体量适中; 3 个函数; 有文档注释; signal @export; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/squash_the_creeps/Player.gd) |
| 65.6 | `godotengine__godot-demo-projects__3d__squash_the_creeps__Mob.gd` | 45 | OK | parse OK; 体量适中; 4 个函数; signal @export; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/squash_the_creeps/Mob.gd) |
| 65.3 | `godotengine__godot-demo-projects__3d__platformer__touch_screen_ui__virtual_joystick__virtual_joystick.gd` | 179 | OK | parse OK; 体量适中; 9 个函数; 有文档注释; @export; 耦合 $NodePath 引用x2; 含 class_name(需改名) | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/platformer/touch_screen_ui/virtual_joystick/virtual_joystick.gd) |
| 64.9 | `godotengine__godot-demo-projects__2d__dodge_the_creeps__player.gd` | 58 | OK | parse OK; 体量适中; 4 个函数; signal @export; 耦合 $NodePath 引用x3 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/dodge_the_creeps/player.gd) |
| 64.0 | `ramaureirac__godot-tactical-rpg__data__models__view__camera__tactics__t_cam_res.gd` | 136 | OK | parse OK; 体量适中; 3 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [ramaureirac/godot-tactical-rpg](https://github.com/ramaureirac/godot-tactical-rpg/blob/cfe785e5b6f8/data/models/view/camera/tactics/t_cam_res.gd) |
| 63.9 | `godotengine__godot-demo-projects__xr__openxr_character_centric_movement__player.gd` | 155 | OK | parse OK; 体量适中; 5 个函数; @export; 耦合 $NodePath 引用x6 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_character_centric_movement/player.gd) |
| 63.7 | `OctoD__godot-gameplay-systems__addons__godot_gameplay_systems__extended_character_nodes__nodes__2d__point_and_click_2d.gd` | 93 | OK | parse OK; 体量适中; 8 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [OctoD/godot-gameplay-systems](https://github.com/OctoD/godot-gameplay-systems/blob/9349931cc7a5/addons/godot_gameplay_systems/extended_character_nodes/nodes/2d/point_and_click_2d.gd) |
| 63.7 | `OctoD__godot-gameplay-systems__addons__godot_gameplay_systems__extended_character_nodes__nodes__3d__point_and_click_3d.gd` | 115 | OK | parse OK; 体量适中; 7 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [OctoD/godot-gameplay-systems](https://github.com/OctoD/godot-gameplay-systems/blob/9349931cc7a5/addons/godot_gameplay_systems/extended_character_nodes/nodes/3d/point_and_click_3d.gd) |

## network — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 69.7 | `godotengine__godot-demo-projects__networking__multiplayer_bomber__gamestate.gd` | 156 | OK | parse OK; 体量适中; 15 个函数; 有文档注释; signal ; 耦合 硬编码 res:// 路径x1/get_node 字面路径x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/multiplayer_bomber/gamestate.gd) |
| 65.6 | `godotengine__godot-demo-projects__networking__multiplayer_pong__logic__paddle.gd` | 54 | OK | parse OK; 体量适中; 4 个函数; @export; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/multiplayer_pong/logic/paddle.gd) |
| 64.8 | `GodotNuts__GodotFirebase__addons__godot-firebase__firebase__firebase.gd` | 168 | OK | parse OK; 体量适中; 8 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x2/$NodePath 引用x7 | [GodotNuts/GodotFirebase](https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/godot-firebase/firebase/firebase.gd) |
| 64.1 | `foxssake__netfox__examples__multiplayer-fps__scripts__node-pool.gd` | 42 | OK | parse OK; 体量适中; 4 个函数; 有文档注释; @export; 含 class_name(需改名) | [foxssake/netfox](https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/examples/multiplayer-fps/scripts/node-pool.gd) |
| 63.9 | `yurineko73__Godot-MCP-Native__addons__godot_mcp__native_mcp__mcp_transport_base.gd` | 75 | OK | parse OK; 体量适中; 7 个函数; 有文档注释; signal ; 含 class_name(需改名) | [yurineko73/Godot-MCP-Native](https://github.com/yurineko73/Godot-MCP-Native/blob/eef4807190e7/addons/godot_mcp/native_mcp/mcp_transport_base.gd) |
| 63.3 | `Ark2000__PankuConsole__addons__panku_console__modules__check_latest_release__network.gd` | 63 | OK | parse OK; 体量适中; 3 个函数; signal  | [Ark2000/PankuConsole](https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/check_latest_release/network.gd) |
| 62.5 | `godotengine__godot-demo-projects__networking__multiplayer_pong__logic__pong.gd` | 57 | OK | parse OK; 体量适中; 3 个函数; signal ; 耦合 $NodePath 引用x7 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/multiplayer_pong/logic/pong.gd) |
| 61.0 | `godotengine__godot-demo-projects__networking__websocket_chat__websocket__WebSocketClient.gd` | 77 | OK | parse OK; 体量适中; 8 个函数; signal @export; 含 class_name(需改名) | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/websocket_chat/websocket/WebSocketClient.gd) |

## procedural — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.0 | `HungryProton__scatter__addons__proton_scatter__src__common__physics_helper.gd` | 107 | OK | parse OK; 体量适中; 6 个函数; signal  | [HungryProton/scatter](https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/common/physics_helper.gd) |
| 64.4 | `ramokz__phantom-camera__addons__phantom_camera__scripts__resources__phantom_camera_noise_2d.gd` | 232 | OK | parse OK; 体量适中; 24 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x1; 含 class_name(需改名) | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/scripts/resources/phantom_camera_noise_2d.gd) |
| 64.4 | `ramokz__phantom-camera__addons__phantom_camera__scripts__resources__phantom_camera_noise_3d.gd` | 305 | OK | parse OK; 体量适中; 30 个函数; 有文档注释; @export; 耦合 硬编码 res:// 路径x1; 含 class_name(需改名) | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/scripts/resources/phantom_camera_noise_3d.gd) |
| 63.8 | `RodZill4__material-maker__material_maker__windows__sdf_builder__gizmo_arrow.gd` | 75 | OK | parse OK; 体量适中; 4 个函数; signal @export; 耦合 $NodePath 引用x5 | [RodZill4/material-maker](https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/windows/sdf_builder/gizmo_arrow.gd) |
| 63.5 | `godotengine__godot-demo-projects__compute__heightmap__main.gd` | 264 | OK | parse OK; 体量适中; 14 个函数; @export; 耦合 $NodePath 引用x7 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/compute/heightmap/main.gd) |
| 63.3 | `ToumaKamijou__Yugens-Terrain-Authoring-Toolkit__scripts__camera_controller.gd` | 80 | OK | parse OK; 体量适中; 4 个函数; @export; 耦合 $NodePath 引用x1 | [ToumaKamijou/Yugens-Terrain-Authoring-Toolkit](https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/scripts/camera_controller.gd) |
| 63.1 | `ToumaKamijou__Yugens-Terrain-Authoring-Toolkit__addons__MarchingSquaresTerrain__resources__mst_chunk_data.gd` | 68 | OK | parse OK; 体量适中; 3 个函数; 有文档注释; @export; 含 class_name(需改名) | [ToumaKamijou/Yugens-Terrain-Authoring-Toolkit](https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/resources/mst_chunk_data.gd) |
| 63.0 | `godotengine__godot-demo-projects__networking__webrtc_signaling__server__ws_webrtc_server.gd` | 253 | OK | parse OK; 体量适中; 6 个函数; 有文档注释 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/webrtc_signaling/server/ws_webrtc_server.gd) |

## save_load — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 65.7 | `mbrlabs__Lorien__lorien__Misc__Settings.gd` | 93 | OK | parse OK; 体量适中; 8 个函数; signal  | [mbrlabs/Lorien](https://github.com/mbrlabs/Lorien/blob/17e32227dfce5477292d9f0a55d6cb07d37a2bb1/lorien/Misc/Settings.gd) |
| 64.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__resources__SaveableResource__SaveableResource.gd` | 134 | OK | parse OK; 体量适中; 12 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/resources/SaveableResource/SaveableResource.gd) |
| 64.0 | `crystal-bit__godot-game-template__addons__ggt-core__autoload__game_settings_config.gd` | 152 | OK | parse OK; 体量适中; 16 个函数; signal  | [crystal-bit/godot-game-template](https://github.com/crystal-bit/godot-game-template/blob/e9dc8926d156/addons/ggt-core/autoload/game_settings_config.gd) |
| 63.9 | `yurineko73__Godot-MCP-Native__addons__godot_mcp__native_mcp__mcp_resource_manager.gd` | 135 | OK | parse OK; 体量适中; 7 个函数; 有文档注释; signal ; 含 class_name(需改名) | [yurineko73/Godot-MCP-Native](https://github.com/yurineko73/Godot-MCP-Native/blob/eef4807190e7/addons/godot_mcp/native_mcp/mcp_resource_manager.gd) |
| 63.1 | `RodZill4__material-maker__addons__gut__gui__ResultsTree.gd` | 372 | OK | parse OK; 体量适中; 21 个函数; signal @export; 耦合 硬编码 res:// 路径x3/$NodePath 引用x1 | [RodZill4/material-maker](https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/addons/gut/gui/ResultsTree.gd) |
| 62.3 | `ramokz__phantom-camera__addons__phantom_camera__scripts__panel__updater__download_update_panel.gd` | 166 | OK | parse OK; 体量适中; 8 个函数; signal ; 耦合 硬编码 res:// 路径x4 | [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera/blob/9874dfe6882724362ee10b15788f7811beb6371a/addons/phantom_camera/scripts/panel/updater/download_update_panel.gd) |
| 61.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__nodes__LoadManager__LoadManager.gd` | 66 | OK | parse OK; 体量适中; 7 个函数; 有文档注释 | [nezvers/Godot-GameTemplate](https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/nodes/LoadManager/LoadManager.gd) |
| 61.0 | `Orama-Interactive__Pixelorama__addons__keychain__ShortcutProfile.gd` | 51 | OK | parse OK; 体量适中; 5 个函数; @export; 含 class_name(需改名) | [Orama-Interactive/Pixelorama](https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/addons/keychain/ShortcutProfile.gd) |

## state_machine — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 71.0 | `godotengine__godot-demo-projects__xr__openxr_character_centric_movement__start_vr.gd` | 127 | OK | parse OK; 体量适中; 7 个函数; 有文档注释; signal @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_character_centric_movement/start_vr.gd) |
| 66.2 | `dialogic-godot__dialogic__addons__dialogic__Editor__Common__update_manager.gd` | 194 | OK | parse OK; 体量适中; 10 个函数; 有文档注释; signal ; 耦合 硬编码 res:// 路径x4/get_node 字面路径x1/$NodePath 引用x3 | [dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Editor/Common/update_manager.gd) |
| 66.0 | `godotengine__godot-demo-projects__2d__finite_state_machine__state_machine__state_machine.gd` | 88 | OK | parse OK; 体量适中; 7 个函数; signal @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/finite_state_machine/state_machine/state_machine.gd) |
| 66.0 | `godotengine__godot-demo-projects__networking__webrtc_signaling__client__ws_webrtc_client.gd` | 132 | OK | parse OK; 体量适中; 10 个函数; signal @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/webrtc_signaling/client/ws_webrtc_client.gd) |
| 66.0 | `godotengine__godot-demo-projects__xr__openxr_binding_modifier_demo__start_vr.gd` | 116 | OK | parse OK; 体量适中; 6 个函数; signal @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_binding_modifier_demo/start_vr.gd) |
| 66.0 | `godotengine__godot-demo-projects__xr__openxr_spectator_view__start_vr.gd` | 126 | OK | parse OK; 体量适中; 7 个函数; signal @export | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_spectator_view/start_vr.gd) |
| 65.6 | `godotengine__godot-demo-projects__2d__finite_state_machine__player__weapon__sword.gd` | 127 | OK | parse OK; 体量适中; 10 个函数; signal ; 耦合 $NodePath 引用x1 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/finite_state_machine/player/weapon/sword.gd) |
| 64.6 | `gdquest-demos__godot-open-rpg__src__common__screen_transitions__screen_transition.gd` | 91 | OK | parse OK; 体量适中; 4 个函数; 有文档注释; signal ; 耦合 $NodePath 引用x1; 含 class_name(需改名) | [gdquest-demos/godot-open-rpg](https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/common/screen_transitions/screen_transition.gd) |

## ui — Top 8

| 分数 | 片段 | 行 | parse | 说明 | 来源 |
|---|---|---|---|---|---|
| 69.4 | `derkork__godot-statecharts__godot_state_charts_examples__cooldown__skill_button__skill_button.gd` | 55 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; signal @export | [derkork/godot-statecharts](https://github.com/derkork/godot-statecharts/blob/76d226a3efac66a72aea825382b320c94808f409/godot_state_charts_examples/cooldown/skill_button/skill_button.gd) |
| 65.6 | `dialogic-godot__dialogic__addons__dialogic__Modules__Choice__node_choice_button.gd` | 124 | OK | parse OK; 体量适中; 5 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [dialogic-godot/dialogic](https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Choice/node_choice_button.gd) |
| 65.6 | `RodZill4__material-maker__addons__gut__gut_menu.gd` | 107 | OK | parse OK; 体量适中; 8 个函数; signal  | [RodZill4/material-maker](https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/addons/gut/gut_menu.gd) |
| 65.3 | `godotengine__godot-demo-projects__xr__openxr_spectator_view__main.gd` | 44 | OK | parse OK; 体量适中; 4 个函数; @export; 耦合 $NodePath 引用x2 | [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_spectator_view/main.gd) |
| 65.2 | `nathanhoad__godot_dialogue_manager__addons__dialogue_manager__nodes__responses_menu__dialogue_responses_menu.gd` | 201 | OK | parse OK; 体量适中; 9 个函数; 有文档注释; signal @export; 含 class_name(需改名) | [nathanhoad/godot_dialogue_manager](https://github.com/nathanhoad/godot_dialogue_manager/blob/ebfc3f0cb6e146f8b27c76be288157fcde0f0ffc/addons/dialogue_manager/nodes/responses_menu/dialogue_responses_menu.gd) |
| 65.0 | `HungryProton__scatter__addons__proton_scatter__src__stack__inspector_plugin__ui__modifier__components__base_parameter.gd` | 63 | OK | parse OK; 体量适中; 8 个函数; signal  | [HungryProton/scatter](https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/stack/inspector_plugin/ui/modifier/components/base_parameter.gd) |
| 65.0 | `HungryProton__scatter__addons__proton_scatter__src__stack__inspector_plugin__ui__modifier__components__curve_panel.gd` | 351 | OK | parse OK; 体量适中; 16 个函数; signal @export | [HungryProton/scatter](https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/stack/inspector_plugin/ui/modifier/components/curve_panel.gd) |
| 65.0 | `HungryProton__scatter__addons__proton_scatter__src__stack__inspector_plugin__ui__modifier__drag_container.gd` | 100 | OK | parse OK; 体量适中; 6 个函数; signal  | [HungryProton/scatter](https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/stack/inspector_plugin/ui/modifier/drag_container.gd) |

## 全局最高分

| 分数 | 片段 | 能力域 | 行 | 来源 |
|---|---|---|---|---|
| 71.0 | `godotengine__godot-demo-projects__xr__openxr_character_centric_movement__start_vr.gd` | state_machine | 127 | godotengine/godot-demo-projects |
| 70.6 | `godotengine__godot-demo-projects__3d__squash_the_creeps__Player.gd` | input/movement | 78 | godotengine/godot-demo-projects |
| 69.9 | `godotengine__godot-demo-projects__viewport__dynamic_split_screen__camera_controller.gd` | movement | 112 | godotengine/godot-demo-projects |
| 69.7 | `godotengine__godot-demo-projects__networking__multiplayer_bomber__gamestate.gd` | network | 156 | godotengine/godot-demo-projects |
| 69.5 | `Maaack__Godot-Game-Template__addons__maaacks_game_template__base__nodes__utilities__capture_focus.gd` | input | 76 | Maaack/Godot-Game-Template |
| 69.4 | `nezvers__Godot-GameTemplate__addons__great_games_library__nodes__DebugPausing__DebugPausing.gd` | input | 82 | nezvers/Godot-GameTemplate |
| 69.4 | `nezvers__Godot-GameTemplate__addons__kanban_tasks__edit_label__edit_label.gd` | ai | 196 | nezvers/Godot-GameTemplate |
| 69.4 | `derkork__godot-statecharts__godot_state_charts_examples__cooldown__skill_button__skill_button.gd` | ui | 55 | derkork/godot-statecharts |
| 68.8 | `Maaack__Godot-Game-Template__addons__maaacks_game_template__base__nodes__labels__credits_label.gd` | general | 118 | Maaack/Godot-Game-Template |
| 68.8 | `Maaack__Godot-Game-Template__addons__plugin_updater__utilities__api_client.gd` | ui | 153 | Maaack/Godot-Game-Template |
| 68.3 | `Miziziziz__MizGodotTools__characters_utility__two_joint_ik__TwoJointIK.gd` | ui | 103 | Miziziziz/MizGodotTools |
| 68.1 | `Maaack__Godot-Game-Template__addons__plugin_updater__utilities__download_and_extract.gd` | save | 284 | Maaack/Godot-Game-Template |
| 67.9 | `hi-godot__godot-ai__migration_bridge__migration_bridge.gd` | ui | 216 | hi-godot/godot-ai |
| 67.6 | `Miziziziz__MizGodotTools__globals__achievements_manager__achievements_manager.gd` | save | 121 | Miziziziz/MizGodotTools |
| 67.3 | `godotengine__godot-demo-projects__3d__waypoints__waypoint.gd` | camera | 115 | godotengine/godot-demo-projects |
| 67.3 | `GodotVR__godot-xr-tools__addons__godot-xr-tools__staging__loading_screen.gd` | camera | 154 | GodotVR/godot-xr-tools |
| 67.2 | `hi-godot__godot-ai__migration_bridge__migration_coordinator.gd` | modding | 217 | hi-godot/godot-ai |
| 66.8 | `godotengine__godot-demo-projects__3d__physical_light_camera_units__options.gd` | camera | 121 | godotengine/godot-demo-projects |
| 66.2 | `dialogic-godot__dialogic__addons__dialogic__Editor__Common__update_manager.gd` | state_machine | 194 | dialogic-godot/dialogic |
| 66.0 | `Orama-Interactive__Pixelorama__addons__applinks__applinks.gd` | general | 71 | Orama-Interactive/Pixelorama |
