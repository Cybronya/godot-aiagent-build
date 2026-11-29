# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/physics_tests/utils/scroll_log.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends ScrollContainer

@export var auto_scroll: bool = false

func _ready() -> void:
	var scrollbar := get_v_scroll_bar()
	scrollbar.scrolling.connect(_on_scrolling)


func _process(_delta: float) -> void:
	if auto_scroll:
		var scrollbar := get_v_scroll_bar()
		scrollbar.value = scrollbar.max_value


func _on_scrolling() -> void:
	auto_scroll = false
	$"../CheckBoxScroll".button_pressed = false


func _on_check_box_scroll_toggled(button_pressed: bool) -> void:
	auto_scroll = button_pressed
