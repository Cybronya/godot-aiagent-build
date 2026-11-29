# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/editor/utils/marching_squares_file_utils.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@tool
class_name MarchingSquaresFileUtils


## Recursively calculate the size of a directory in bytes
static func get_directory_size_recursive(dir_path: String) -> int:
	var total_size : int = 0
	var dir := DirAccess.open(dir_path)
	if not dir:
		return 0
	
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name !=  "":
		var next_path = dir_path.path_join(file_name)
		if dir.current_is_dir():
			if file_name !=  "." and file_name != "..":
				total_size += get_directory_size_recursive(next_path)
		else:
			total_size += FileAccess.get_file_as_bytes(next_path).size()
		file_name = dir.get_next()
	dir.list_dir_end()
	
	return total_size
