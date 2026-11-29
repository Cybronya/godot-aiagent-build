# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/%40quentincaffeino/godot-callback/tests/unit/test_funcref_callback_builder.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends "res://addons/gut/test.gd"

const FuncRefCallbackBuilder = preload("res://addons/@quentincaffeino/godot-callback/src/FuncRefCallbackBuilder.gd")
const FuncRefCallback = preload("res://addons/@quentincaffeino/godot-callback/src/FuncRefCallback.gd")


class TestClass:

	func method():
		pass


func test_shoild_build_funcref_callback():
	var obj = TestClass.new()
	var fr = funcref(obj, "method")
	var cb = FuncRefCallbackBuilder.new(fr)

	var result = cb.build()

	assert_is(result, FuncRefCallback)
	assert_eq(result._target, fr)
