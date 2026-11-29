# Source:  https://github.com/blackears/cyclopsLevelBuilder/blob/ea41feaab5ddf38cfbd9e1e27e0cc22d10bad0f2/godot/shaders/normal_shader.gdshader
# Repo:    blackears/cyclopsLevelBuilder (star 1639) | License: MIT | Collected: 2026-10-29
# Commit:  ea41feaab5dd
// NOTE: Shader automatically converted from Godot Engine 4.2.1.stable's StandardMaterial3D.

shader_type spatial;
render_mode unshaded;
//render_mode blend_mix,depth_draw_opaque,cull_back,diffuse_burley,specular_schlick_ggx;


void fragment() {
	ALBEDO = (NORMAL.rgb + 1.0) / 2.0;
}
