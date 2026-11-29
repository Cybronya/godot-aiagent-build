# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/screen_notifier/module.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
class_name PankuModuleScreenNotifier extends PankuModule 

var notifier_layer := preload("./resident_logs.tscn").instantiate()

func notify(bbcode:String, id:=-1):
	notifier_layer.add_log(bbcode, id)

func init_module():
	core.new_notification_created.connect(notify)

	# setup ui
	core.add_child(notifier_layer)
