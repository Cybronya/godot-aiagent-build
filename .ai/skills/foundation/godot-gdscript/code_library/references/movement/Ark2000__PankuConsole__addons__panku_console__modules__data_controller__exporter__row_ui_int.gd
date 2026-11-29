# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/data_controller/exporter/row_ui_int.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
extends "./row_ui.gd"

@export var line_edit:LineEdit
@export var button_inc:PankuButton
@export var button_dec:PankuButton

func get_ui_val(): 
	return line_edit.text.to_int()

func update_ui(val:float):
	line_edit.text = str(val)

func is_active() -> bool:
	return line_edit.has_focus()

func _ready():
	line_edit.text_submitted.connect(
		func(_s): 
			ui_val_changed.emit(get_ui_val())
	)
	line_edit.focus_exited.connect(
		func(): 
			ui_val_changed.emit(get_ui_val())
	)
	button_inc.pressed.connect(
		func():
			update_ui(get_ui_val() + 1)
			ui_val_changed.emit(get_ui_val())
	)
	button_dec.pressed.connect(
		func():
			update_ui(get_ui_val() - 1)
			ui_val_changed.emit(get_ui_val())
	)
