# Source:  https://github.com/bitbrain/pandora/blob/fa48e30e6609ecd6dbd9edf25e0a26f64deb26a0/addons/pandora/util/sequential_id_generator.gd
# Repo:    bitbrain/pandora (star 1129) | License: MIT | Collected: 2026-10-29
# Commit:  fa48e30e6609
class_name PandoraSequentialIDGenerator
extends RefCounted

const DEFAULT_CONTEXT: String = "default"

var _ids_by_context: Dictionary = {}


func generate(context: String = DEFAULT_CONTEXT) -> String:
	if not _ids_by_context.has(context):
		_ids_by_context[context] = 0
	_ids_by_context[context] += 1
	return str(_ids_by_context[context])


func clear() -> void:
	_ids_by_context.clear()


func save_data() -> Dictionary:
	return {"_ids_by_context": _ids_by_context}


func load_data(data: Dictionary) -> void:
	_ids_by_context = data["_ids_by_context"]
