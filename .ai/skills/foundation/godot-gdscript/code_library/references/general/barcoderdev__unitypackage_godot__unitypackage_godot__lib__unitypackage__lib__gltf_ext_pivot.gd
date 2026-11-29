# Source:  https://github.com/barcoderdev/unitypackage_godot/blob/63ca781aff8ff3ab94c32f7f114fea6249e07f2b/unitypackage_godot/lib/unitypackage/lib/gltf_ext_pivot.gd
# Repo:    barcoderdev/unitypackage_godot (star 698) | License: MIT | Collected: 2026-11-29
# Commit:  63ca781aff8f
#----------------------------------------

class_name PivotFixer
extends GLTFDocumentExtension

#----------------------------------------

# Godot strips these characters but they are sometimes needed to calculate the xx-hash
const CharMap = {
	"." = "#DOT#",
	":" = "#CLN#",
	"@" = "#AT#",
	"%" = "#PCT#"
}

func _import_node(_state: GLTFState, _gltf_node: GLTFNode, json: Dictionary, node: Node) -> Error:
	if json.has("pivot"):
		# Used to set transform.origin in CompDoc::_comp_doc_mesh_filter__mesh_from_ref
		var pivot = Vector3(json.pivot[0], json.pivot[1], json.pivot[2])
		node.position = pivot * -1.0

		var scale = 0.01 / json.originalUnits
		if int(scale) != 1:
			node.scale = Vector3(1.0/scale, 1.0/scale, 1.0/scale)
			node.position *= 1.0 / scale

		# Used to calculate xxhash values
		var updated_name = (json.name as String)
		for k in CharMap.keys():
			updated_name = updated_name.replace(k, CharMap[k])
		node.name = updated_name
	return OK

#----------------------------------------
