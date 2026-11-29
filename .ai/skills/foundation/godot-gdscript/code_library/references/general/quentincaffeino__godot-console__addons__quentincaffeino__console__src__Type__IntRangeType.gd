# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/src/Type/IntRangeType.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends 'res://addons/quentincaffeino/console/src/Type/BaseRangeType.gd'


# @param  int   minValue
# @param  int   maxValue
# @param  int   step
func _init(minValue = 0, maxValue = 100, step = 1).('IntRange', minValue, maxValue, step):
	pass


# Normalize variable.
# @param    Variant  value
# @returns  Variant
func normalize(value):
	value = float(self._reextract(value).replace(',', '.'))
	value = clamp(value, self.get_min_value(), self.get_max_value())

	# Find closest step
	if self._step != 1 and value != self.get_min_value():
		var prevVal = self.get_min_value()
		var curVal = self.get_min_value()

		while curVal < value:
			prevVal = curVal
			curVal += self._step

		if curVal - value < value - prevVal and curVal <= self.get_max_value():
			value = curVal
		else:
			value = prevVal

	return value
