# Source:  https://github.com/awkwardpolygons/cartographer/blob/8703a0e9eabc699837c125b31687a7cd536aee32/addons/cartographer/terrain/carto_terrain_layers_inspector.gd
# Repo:    awkwardpolygons/cartographer (star 390) | License: Apache-2.0 | Collected: 2026-11-29
# Commit:  8703a0e9eabc
tool
extends EditorInspectorPlugin
class_name CartoTerrainLayersInspector

const Editor = preload("res://addons/cartographer/ui/carto_terrain_layers/editor.gd")

func can_handle(object):
#	prints("--->", object)
	return object is CartoTerrainLayers

func parse_property(object, type, path, hint, hint_text, usage):
#	prints("--->", path, object, object.get(path), type, hint, hint_text, usage)
	if object == null:
		return false
	if path == "layers":
#		prints(object is CartoTerrainLayers)
		var ed = Editor.new()
		add_custom_control(ed)
		return true
	return false
