# Source:  https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/tools/export.gd
# Repo:    jarneson/godot-ply (star 427) | License: MIT | Collected: 2026-11-29
# Commit:  4457a19e0316
static func export_to_obj(ply_mesh, file) -> void:
	file.store_line("# Exported from godot-ply")
	file.store_line("o PlyMesh")
	for vtx in ply_mesh.vertexes:
		file.store_line("v %s %s %s" % [vtx.x, vtx.y, vtx.z])
	file.store_line("s off")
	for f in range(ply_mesh.face_edges.size()):
		var vtxs = ply_mesh.face_vertex_indexes(f)
		var s = "f"
		for vtx in vtxs:
			s = s + " " + str(vtx + 1)
		file.store_line(s)
