# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/Shaders/UITransparency.gdshader
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
shader_type canvas_item;

uniform float alpha = 0.0;

uniform vec2 screen_resolution = vec2(1280, 720);
uniform vec2 position = vec2(100.0, 100.0);
uniform vec2 size = vec2(100.0, 100.0);


void fragment(){

	if (
	SCREEN_UV.x >= (position.x)/(screen_resolution.x)
	&& (SCREEN_UV.y) >= (position.y)/(screen_resolution.y)

	&& SCREEN_UV.x <= (position.x + size.x)/(screen_resolution.x)
	&& (SCREEN_UV.y) <= (position.y + size.y)/(screen_resolution.y)
	){
		COLOR.a = alpha;
	}
}
