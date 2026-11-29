# Source:  https://github.com/awkwardpolygons/cartographer/blob/8703a0e9eabc699837c125b31687a7cd536aee32/addons/cartographer/terrain/carto_multi_texture_saver.gd
# Repo:    awkwardpolygons/cartographer (star 390) | License: Apache-2.0 | Collected: 2026-11-29
# Commit:  8703a0e9eabc
tool
extends ResourceFormatSaver
class_name CartoMultiTextureSaver

func get_recognized_extensions(res: Resource) -> PoolStringArray:
	return PoolStringArray(["texarr"]) if recognize(res) else PoolStringArray()

func recognize(res: Resource) -> bool:
	return res is CartoMultiTexture

func save(path: String, res: Resource, flags: int) -> int:
	var imp = CartoTextureArrayBuilder.new()
	var texarr = res as CartoMultiTexture
	texarr.take_over_path(path)
	return imp._save_tex(res.data.layers, path, imp.Compress.LOSSLESS, -1, texarr.flags)
