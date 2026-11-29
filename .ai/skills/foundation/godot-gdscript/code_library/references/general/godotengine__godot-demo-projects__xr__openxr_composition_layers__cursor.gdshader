# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_composition_layers/cursor.gdshader
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
shader_type canvas_item;

uniform vec3 color : source_color = vec3(1.0, 1.0, 1.0);

void fragment() {
	// Called for every pixel the material is visible on.
	float dist = length(UV - vec2(0.5, 0.5));
	COLOR.a = 1.0 - clamp(abs(0.4 - dist) / 0.1, 0.0, 1.0);
}
