# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/tests/unit/Type/test_base_regex_cheched_type.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends "res://addons/gut/test.gd"

const BaseRegexCheckedType = preload("res://addons/quentincaffeino/console/src/Type/BaseRegexCheckedType.gd")


class SomeRegexCheckedType extends BaseRegexCheckedType:

	func _init(_pattern).('SomeRegexCheckedType', _pattern):
		pass


# @var  SomeRegexCheckedType
var type

func before_each():
	type = SomeRegexCheckedType.new('^[+-]?\\d+$')


func test_normalize_with_true_expect_true():
	var value = "1"
	assert_eq(SomeRegexCheckedType.CHECK.OK, type.check(value))
