# Source:  https://github.com/bitbrain/pandora/blob/fa48e30e6609ecd6dbd9edf25e0a26f64deb26a0/addons/pandora/model/types/resource.gd
# Repo:    bitbrain/pandora (star 1129) | License: MIT | Collected: 2026-10-29
# Commit:  fa48e30e6609
extends PandoraPropertyType

const ICON_PATH = "res://addons/pandora/icons/AtlasTexture.svg"

const SETTINGS = {}


func _init() -> void:
	super("resource", SETTINGS, null, ICON_PATH)


func parse_value(variant: Variant, settings: Dictionary = {}) -> Variant:
	if variant is String:
		# Handle empty strings as null to avoid "res://" loading errors
		if variant == "":
			return null
		# Load the resource and handle potential errors
		var resource = load(variant)
		if resource == null:
			push_warning("Failed to load resource: " + variant)
		return resource
	return variant


func write_value(variant: Variant) -> Variant:
	if variant == null:
		return null
	if variant is Resource:
		return variant.resource_path
	return variant


func is_valid(variant: Variant) -> bool:
	# Allow null as valid value for optional resources
	# Allow String (resource paths) as they will be converted to Resources
	# Allow Resource objects directly
	return variant == null or variant is Resource or variant is String

func is_actual_type(variant: Variant) -> bool:
	return variant is Resource
