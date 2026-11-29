# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/layers/layer_tooltip_thumbnail_m.gdshader
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
shader_type canvas_item;

uniform sampler2D tex;

void fragment() {
	vec4 color = texture(tex, UV);
	vec2 uv = floor(16.0 * UV);
	float checkerboard = 0.5+0.5*mod(uv.x + uv.y, 2.);
	COLOR = vec4(mix(vec3(checkerboard), color.rrr, color.b), 1.0);
}