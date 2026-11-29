# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/src/Type/FloatType.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends 'res://addons/quentincaffeino/console/src/Type/BaseRegexCheckedType.gd'


func _init().('Float', '^[+-]?([0-9]*[\\.\\,]?[0-9]+|[0-9]+[\\.\\,]?[0-9]*)([eE][+-]?[0-9]+)?$'):
	pass


# @param    Variant  value
# @returns  float
func normalize(value):
	return float(self._reextract(value).replace(',', '.'))
