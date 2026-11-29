# Source:  https://github.com/awkwardpolygons/cartographer/blob/8703a0e9eabc699837c125b31687a7cd536aee32/addons/cartographer/terrain/carto_terrain_layers.gd
# Repo:    awkwardpolygons/cartographer (star 390) | License: Apache-2.0 | Collected: 2026-11-29
# Commit:  8703a0e9eabc
tool
extends Resource
class_name CartoTerrainLayers

export(PoolIntArray) var layers: PoolIntArray
enum LayerTypes {SHRUB = 4, PAINT = 8, SCULPT = 16}
enum PaintLayerModes {BLEND, WEIGHT}

func add_layer(type):
	pass
