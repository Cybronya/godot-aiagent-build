# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/common/module_options.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
class_name ModuleOptions extends Resource

var _module:PankuModule

var _loaded := false

#FIXME: Tricky part of saving data, needs to be reworked
func update_setting(key: String, value: Variant):
	self.set(key, value)
	if _loaded and _module:
		_module.save_module_data(key, value)
