# Source:  https://github.com/imjp94/gd-YAFSM/blob/a4241b10b47512b0c542fc22c94855e3f9f69017/addons/imjp94.yafsm/scenes/condition_editors/BoolConditionEditor.gd
# Repo:    imjp94/gd-YAFSM (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  a4241b10b475
@tool
extends "ValueConditionEditor.gd"

@onready var boolean_value = $MarginContainer/BooleanValue

func _ready():
	super._ready()
	
	boolean_value.pressed.connect(_on_boolean_value_pressed)


func _on_value_changed(new_value):
	if boolean_value.button_pressed != new_value:
		boolean_value.button_pressed = new_value

func _on_boolean_value_pressed():
	change_value_action(condition.value, boolean_value.button_pressed)

func _on_condition_changed(new_condition):
	super._on_condition_changed(new_condition)
	if new_condition:
		boolean_value.button_pressed = new_condition.value
