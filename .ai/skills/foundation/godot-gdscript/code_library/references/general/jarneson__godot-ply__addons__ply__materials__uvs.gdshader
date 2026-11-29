# Source:  https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/materials/uvs.gdshader
# Repo:    jarneson/godot-ply (star 427) | License: MIT | Collected: 2026-11-29
# Commit:  4457a19e0316
shader_type spatial;

void fragment() {
	ALBEDO = fract(vec3(UV.x, UV.y, 0.0));
}
