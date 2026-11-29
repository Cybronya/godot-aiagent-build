# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/array-utils/src/QueueCollection.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends './Collection.gd'


# @var  int
var _max_length = -1


# @returns  int
func get_max_length():
	return self._max_length

# @param    int  max_length
# @returns  QueueCollection
func set_max_length(max_length):
	self._max_length = max_length
	return self


# @param    Variant  value
# @returns  QueueCollection
func push(value):
	if self.length >= 0 and self.last() == value:
		return

	if self.length == self.get_max_length():
		self.pop()

	self.add(value)
	self.last()
	return self


# @returns  Variant
func pop():
	var value = self.get_by_index(0)
	self.remove_by_index(0)
	return value
