# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/tests/unit/Type/test_int_type.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends "res://addons/gut/test.gd"

const IntType = preload("res://addons/quentincaffeino/console/src/Type/IntType.gd")


# @var  IntType
var type

func before_each():
	type = IntType.new()


func test_normalize_with_int_expect_same_int():
	var any_value = "5"
	assert_eq(5, type.normalize(any_value))
