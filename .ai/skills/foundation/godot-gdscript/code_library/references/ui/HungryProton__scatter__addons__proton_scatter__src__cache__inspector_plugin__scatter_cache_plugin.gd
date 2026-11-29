# Source:  https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/cache/inspector_plugin/scatter_cache_plugin.gd
# Repo:    HungryProton/scatter (star 3017) | License: MIT | Collected: 2026-10-28
# Commit:  7198cc00078e
@tool
extends EditorInspectorPlugin


const CachePanel: GDScript = preload("./cache_panel.gd")
const CachePanelScene: PackedScene = preload("./cache_panel.tscn")


func _can_handle(object: Object) -> bool:
	return is_instance_of(object, ProtonScatterCache)


func _parse_category(object: Object, category: String) -> void:
	var cache: ProtonScatterCache = object
	if not cache:
		return
	if category == "ScatterCache" or category == "scatter_cache.gd":
		var ui: CachePanel = CachePanelScene.instantiate()
		ui.set_object(cache)
		add_custom_control(ui)
