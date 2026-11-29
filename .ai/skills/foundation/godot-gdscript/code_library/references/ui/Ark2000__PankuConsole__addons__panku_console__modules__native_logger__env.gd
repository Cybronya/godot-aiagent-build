# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/native_logger/env.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
var _module:PankuModule

const _HELP_open = "Open logger window"
func open() -> void:
	_module.open_window()

const _HELP_toggle_overlay = "Toggle visibility of logger overlay"
func toggle_overlay() -> void:
	_module.toggle_overlay()

const _HELP_clear = "Clear logs"
func clear() -> void:
	_module.logger_ui.clear_all()
