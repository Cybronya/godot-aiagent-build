# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/%40quentincaffeino/godot-callback/src/FuncRefCallbackBuilder.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends './AbstractCallbackBuilder.gd'

const FuncRefCallback = preload("./FuncRefCallback.gd")


# @param  FuncRef  target
func _init(target).(target):
	pass

# @returns  FuncRefCallback
func build():
	return FuncRefCallback.new(self._target)
