# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/labels_and_texts/curvature.gdshader
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
shader_type spatial;

void vertex() {
	VERTEX.z -= 0.6 - cos(VERTEX.x) * 0.6;
	VERTEX.x *= 0.8 + cos(VERTEX.x) * 0.2;
}

void fragment() {
	ALBEDO = vec3(1.0, 0.6, 0.1);
}
