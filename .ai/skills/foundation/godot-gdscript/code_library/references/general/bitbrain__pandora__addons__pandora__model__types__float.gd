# Source:  https://github.com/bitbrain/pandora/blob/fa48e30e6609ecd6dbd9edf25e0a26f64deb26a0/addons/pandora/model/types/float.gd
# Repo:    bitbrain/pandora (star 1129) | License: MIT | Collected: 2026-10-29
# Commit:  fa48e30e6609
extends PandoraPropertyType

const ICON_PATH = "res://addons/pandora/icons/float.svg"

const SETTING_MIN_VALUE = "Min Value"
const SETTING_MAX_VALUE = "Max Value"
const SETTING_STEPS = "Steps"

const SETTINGS = {
	SETTING_STEPS: {"type": "float", "value": 0.01},
	SETTING_MIN_VALUE: {"type": "int", "value": -9999999999},
	SETTING_MAX_VALUE: {"type": "int", "value": 9999999999}
}


func _init() -> void:
	super("float", SETTINGS, 0.0, ICON_PATH)


func is_valid(variant: Variant) -> bool:
	return variant is float

func is_actual_type(variant: Variant) -> bool:
	return variant is float