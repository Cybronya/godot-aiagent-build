# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/runtime/scene_nodes/chunk_loaders/actor.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@abstract
class_name GaeaChunkLoaderActor
extends Resource


@abstract
func get_actor_chunk_position(chunk_loader: GaeaChunkLoader, chunk_size: Vector3i) -> Vector3i


@abstract
func is_actor_valid(chunk_loader: GaeaChunkLoader) -> bool


func _get_chunk_position(actor_position: Vector3, chunk_size: Vector3i) -> Vector3i:
	return Vector3i(
		floori(float(actor_position.x) / chunk_size.x),
		floori(float(actor_position.y) / chunk_size.y),
		floori(float(actor_position.z) / chunk_size.z),
	)
