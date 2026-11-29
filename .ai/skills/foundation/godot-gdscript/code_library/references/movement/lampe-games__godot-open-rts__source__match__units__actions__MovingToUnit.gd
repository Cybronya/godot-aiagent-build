# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/match/units/actions/MovingToUnit.gd
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
extends "res://source/match/units/actions/Moving.gd"

var _target_unit = null


func _init(target_unit):
	_target_unit = target_unit


func _process(_delta):
	if Utils.Match.Unit.Movement.units_adhere(_unit, _target_unit):
		queue_free()


func _ready():
	_target_unit.tree_exited.connect(queue_free)
	_target_position = (
		_target_unit.global_position_yless
		+ (
			(_unit.global_position_yless - _target_unit.global_position_yless).normalized()
			* _target_unit.radius
		)
	)
	super()


func _on_movement_finished():
	if Utils.Match.Unit.Movement.units_adhere(_unit, _target_unit):
		queue_free()
	else:
		_target_position = _target_unit.global_position
		_movement_trait.move(_target_position)
