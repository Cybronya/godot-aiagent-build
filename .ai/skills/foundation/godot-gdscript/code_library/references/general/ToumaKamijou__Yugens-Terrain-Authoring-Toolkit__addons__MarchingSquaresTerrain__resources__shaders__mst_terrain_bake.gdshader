# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/resources/shaders/mst_terrain_bake.gdshader
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
shader_type spatial;
render_mode diffuse_toon, depth_draw_opaque, alpha_to_coverage;
render_mode unshaded;

#define BAKE_MODE 1
#include "mst_terrain.gdshaderinc"
