# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_passthrough/holepunch.gdshader
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, shadow_to_opacity, unshaded;

void fragment() {
    ALBEDO = vec3(0.0, 0.0, 0.0);
}
