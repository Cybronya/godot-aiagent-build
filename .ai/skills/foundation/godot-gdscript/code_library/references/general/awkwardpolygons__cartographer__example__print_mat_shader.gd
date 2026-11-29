# Source:  https://github.com/awkwardpolygons/cartographer/blob/8703a0e9eabc699837c125b31687a7cd536aee32/example/print_mat_shader.gd
# Repo:    awkwardpolygons/cartographer (star 390) | License: Apache-2.0 | Collected: 2026-11-29
# Commit:  8703a0e9eabc
tool
extends CSGMesh

func _ready():
	yield(get_tree().create_timer(3), "timeout")
	var shader_rid = VisualServer.material_get_shader(material.get_rid())
	prints("-->", shader_rid.get_id(), VisualServer.shader_get_code(shader_rid))
	prints("-->", VisualServer.material_get_param(material.get_rid(), "normal_scale"))
