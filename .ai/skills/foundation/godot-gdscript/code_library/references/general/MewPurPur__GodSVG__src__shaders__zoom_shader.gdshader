# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/shaders/zoom_shader.gdshader
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
shader_type canvas_item;

uniform float uv_scale = 1.0;

void fragment() {
	COLOR = texture(TEXTURE, UV * uv_scale);
}
