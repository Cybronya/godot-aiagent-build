# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Resources/CharacterResourceSaver.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
class_name DialogicCharacterFormatSaver
extends ResourceFormatSaver


func _get_recognized_extensions(_resource: Resource) -> PackedStringArray:
	return PackedStringArray(["dch"])


## Return true if this resource should be loaded as a DialogicCharacter
func _recognize(resource: Resource) -> bool:
	# Cast instead of using "is" keyword in case is a subclass
	resource = resource as DialogicCharacter

	if resource:
		return true

	return false


## Save the resource
func _save(resource: Resource, path: String = '', _flags: int = 0) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)

	if not file:
		# For now, just let editor know that for some reason you can't
		# read the file.
		print("[Dialogic] Error opening file:", FileAccess.get_open_error())
		return FileAccess.get_open_error()

	var result := var_to_str(inst_to_dict(resource))
	file.store_string(result)
#	print('[Dialogic] Saved character "' , path, '"')
	return OK
