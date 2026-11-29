# Source:  https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/godot-firebase/firestore/field_transforms/server_timestamp_transform.gd
# Repo:    GodotNuts/GodotFirebase (star 689) | License: MIT | Collected: 2026-11-29
# Commit:  68be88690f8a
class_name ServerTimestampTransform
extends FieldTransform

func _init(doc_name : String, doc_must_exist : bool, path_to_field : String) -> void:
	document_name = doc_name
	document_exists = doc_must_exist
	field_path = path_to_field
	
	transform_type = FieldTransform.TransformType.SetToServerValue
	value = "REQUEST_TIME"
