# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/screen_crt_effect/opt.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
extends ModuleOptions

@export_group("screen_crt_effect")

@export var export_button_toggle_crt_effect:String = "Toggle Effect"

func toggle_crt_effect():
	_module.toggle_crt_effect()

func set_unified_window_visibility(enabled:bool):
	_module.unified_window_visibility = enabled
	_module.update_gui_state()

func set_pause_if_popup(enabled:bool):
	_module.pause_if_input = enabled
	_module.update_gui_state()
