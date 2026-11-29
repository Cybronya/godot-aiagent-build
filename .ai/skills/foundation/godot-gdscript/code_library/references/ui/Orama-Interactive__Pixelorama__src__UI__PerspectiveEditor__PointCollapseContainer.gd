# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/UI/PerspectiveEditor/PointCollapseContainer.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
extends Button

@export var point_text := "":
	set(value):
		$Label.text = value
		custom_minimum_size = $Label.size
@export var visible_content := false:
	set(value):
		visible_content = value
		button_pressed = value
@onready var content := $"%Content"


func _ready() -> void:
	_set_visible(button_pressed)
	content.visibility_changed.connect(_child_visibility_changed)


func _on_Button_toggled(press: bool) -> void:
	_set_visible(press)


func _set_visible(press: bool) -> void:
	if press:
		$TextureRect.rotation = 0
	else:
		$TextureRect.rotation = -PI / 2
	content.visible = press


## Checks if a child becomes visible from another source and ensures
## it remains invisible if the button is not pressed
func _child_visibility_changed() -> void:
	if not button_pressed:
		content.visible = false
