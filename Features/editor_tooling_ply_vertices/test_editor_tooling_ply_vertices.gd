extends SceneTree

# 自动生成的最小自测：脚本可加载、可 parse、可实例化。

const TARGET := "res://Features/editor_tooling_ply_vertices/editor_tooling_ply_vertices.gd"


func _init() -> void:
	var script := load(TARGET)
	if script == null or not (script is GDScript):
		print("FAIL editor_tooling_ply_vertices: cannot load editor_tooling_ply_vertices.gd")
		quit(1)
		return
	var err: int = (script as GDScript).reload()
	if err != OK:
		print("FAIL editor_tooling_ply_vertices: parse error %d" % err)
		quit(1)
		return
	var inst: Variant = (script as GDScript).new()
	if inst == null:
		print("FAIL editor_tooling_ply_vertices: new() returned null")
		quit(1)
		return
	if inst is Node:
		(inst as Node).free()
	print("PASS editor_tooling_ply_vertices: load + reload + new() OK")
	quit(0)
