# Source:  https://github.com/bitbrain/pandora/blob/fa48e30e6609ecd6dbd9edf25e0a26f64deb26a0/addons/pandora/model/types/bool.gd
# Repo:    bitbrain/pandora (star 1129) | License: MIT | Collected: 2026-10-29
# Commit:  fa48e30e6609
extends PandoraPropertyType

const ICON_PATH = "res://addons/pandora/icons/bool.svg"

const SETTINGS = {}


func _init() -> void:
	super("bool", SETTINGS, false, ICON_PATH)


func is_valid(variant: Variant) -> bool:
	return variant is bool

func is_actual_type(variant: Variant) -> bool:
	return variant is bool
