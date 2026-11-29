# Source:  https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/common/cache_resource.gd
# Repo:    HungryProton/scatter (star 3017) | License: MIT | Collected: 2026-10-28
# Commit:  7198cc00078e
@tool
class_name ProtonScatterCacheResource
extends Resource


@export var data = {}


func clear() -> void:
	data.clear()


func store(node_path: String, transforms: Array[Transform3D]) -> void:
	data[node_path] = transforms


func erase(node_path: String) -> void:
	data.erase(node_path)


func get_transforms(node_path: String) -> Array[Transform3D]:
	var res: Array[Transform3D]

	if node_path in data:
		res.assign(data[node_path])

	return res
