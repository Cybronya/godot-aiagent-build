# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/tests/unit/Type/test_float_type.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends "res://addons/gut/test.gd"

const FloatType = preload("res://addons/quentincaffeino/console/src/Type/FloatType.gd")


# @var  FloatType
var type

func before_each():
	type = FloatType.new()


func test_normalize_with_string_with_float_expect_float():
	var value = "5.5"
	assert_eq(float(value), type.normalize(value))


func test_normalize_with_string_with_float_with_comma_expect_float():
	var value = "5,6"
	var expectedValue = float(value.replace(',', '.'))
	assert_eq(expectedValue, type.normalize(value))
