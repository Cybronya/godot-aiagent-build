extends SceneTree

# 自动生成的最小自测：脚本可加载、可 parse、可实例化。

const TARGET := "res://Features/save_load_versionprovider/save_load_versionprovider.gd"


func _init() -> void:
	var script := load(TARGET)
	if script == null or not (script is GDScript):
		print("FAIL save_load_versionprovider: cannot load save_load_versionprovider.gd")
		quit(1)
		return
	var err: int = (script as GDScript).reload()
	if err != OK:
		print("FAIL save_load_versionprovider: parse error %d" % err)
		quit(1)
		return
	var inst: Variant = (script as GDScript).new()
	if inst == null:
		print("FAIL save_load_versionprovider: new() returned null")
		quit(1)
		return
	if inst is Node:
		(inst as Node).free()
	print("PASS save_load_versionprovider: load + reload + new() OK")
	quit(0)
