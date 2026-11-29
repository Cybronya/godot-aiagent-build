# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/data_controller/exporter/joystick_button.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
extends PankuButton

signal value_changed(delta:Vector2)

var prev_mouse_mode
var prev_mouse_pos

func _ready():
	super._ready()
	button.gui_input.connect(
		func(e:InputEvent):
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
				prev_mouse_mode = DisplayServer.mouse_get_mode()
				prev_mouse_pos = get_viewport().get_mouse_position()
				DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_CAPTURED)
			if e is InputEventMouseMotion and e.button_mask != MOUSE_BUTTON_NONE:
				value_changed.emit(e.relative)
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and !e.pressed:
				DisplayServer.mouse_set_mode(prev_mouse_mode)
				DisplayServer.warp_mouse(prev_mouse_pos)
	)
