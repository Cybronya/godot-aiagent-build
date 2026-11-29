# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/scripts/fixup.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
@tool
extends EditorScript

func _run():
	var dir = DirAccess.open("res://addons/material_maker/nodes")
	dir.list_dir_begin() # TODOGODOT4 fill missing arguments https://github.com/godotengine/godot/pull/40547
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.ends_with('.mmg'):
			print("converting "+file_name)
			var file_path : String = "res://addons/material_maker/nodes".path_join(file_name)
			var g : MMGenBase = await mm_loader.load_gen(file_path)
			mm_loader.save_gen(file_path, g)
		file_name = dir.get_next()
