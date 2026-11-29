# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/data_classes/ShortcutRegistration.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
class_name ShortcutsRegistration extends RefCounted

const BEHAVIOR_PRIORITY: Array[Behavior] = [
	Behavior.NO_PASSTHROUGH,
	Behavior.PASS_THROUGH_POPUPS,
	Behavior.PASS_THROUGH_AND_PRESERVE_POPUPS,
	Behavior.PASS_THROUGH_ALL,
]

@warning_ignore("unused_signal")
signal activated(activated_action: String)

enum Behavior {PASS_THROUGH_ALL, PASS_THROUGH_POPUPS, PASS_THROUGH_AND_PRESERVE_POPUPS, NO_PASSTHROUGH}

# The elements with the same indices from these arrays corresponds to a shortcut registration.
var actions := PackedStringArray()
var behaviors: Array[Behavior] = []
var callbacks: Array[Callable] = []

func add_shortcut(new_action: String, new_callback: Callable, new_behavior := Behavior.NO_PASSTHROUGH) -> void:
	actions.append(new_action)
	behaviors.append(new_behavior)
	callbacks.append(new_callback)

func add_echo_shortcut(new_action: String, new_callback: Callable, new_behavior := Behavior.NO_PASSTHROUGH) -> void:
	actions.append(new_action)
	behaviors.append(new_behavior)
	callbacks.append(new_callback)
