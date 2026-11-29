# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/src/Type/IntType.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends 'res://addons/quentincaffeino/console/src/Type/BaseRegexCheckedType.gd'


func _init().('Int', '^[+-]?\\d+$'):
	pass


# @param    Variant  value
# @returns  int
func normalize(value):
	return int(self._reextract(value))
