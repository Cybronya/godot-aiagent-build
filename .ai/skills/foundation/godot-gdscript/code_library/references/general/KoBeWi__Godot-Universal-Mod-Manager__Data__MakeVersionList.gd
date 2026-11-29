# Source:  https://github.com/KoBeWi/Godot-Universal-Mod-Manager/blob/80a2590d11f56d9b5d91f7a9f827b360fdeb640c/Data/MakeVersionList.gd
# Repo:    KoBeWi/Godot-Universal-Mod-Manager (star 190) | License: MIT | Collected: 2026-11-29
# Commit:  80a2590d11f5
@tool
extends EditorScript

func _run() -> void:
	var versions: Array = DirAccess.get_directories_at("res://System")
	versions.sort_custom(func(a: String, b: String) -> bool:
		var num_a: String
		for c in a:
			if c.is_valid_int():
				num_a += c
			elif c == "x":
				num_a += "0"
		
		var num_b: String
		for c in b:
			if c.is_valid_int():
				num_b += c
			elif c == "x":
				num_b += "0"
		
		return num_a.to_int() > num_b.to_int()
	)
	
	var version_file := FileAccess.open("res://System/Versions.dat", FileAccess.WRITE)
	version_file.store_line(var_to_str(versions))
