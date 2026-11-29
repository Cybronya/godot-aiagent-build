# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/%40quentincaffeino/godot-callback/src/AbstractCallbackBuilder.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends Reference

const errors = preload("./messages.gd").errors


# @var  Reference
var _target


# @param  Reference  target
func _init(target):
	self._target = target


# @returns  Reference
func get_target():
	return self._target
