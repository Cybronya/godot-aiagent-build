# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/resources/shaders/mst_terrain_baked.gdshader
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
shader_type spatial;
render_mode diffuse_toon, depth_draw_opaque, cull_disabled;

uniform sampler2D texture_albedo : source_color, filter_nearest, repeat_enable;
uniform sampler2D tex_prefab_colormap : source_color;
uniform bool has_prefab_colormap = false;

group_uniforms CellShading;
uniform vec4 shadow_color : source_color;
uniform int bands : hint_range(1, 10) = 5;
uniform float shadow_intensity : hint_range(-1.0, 0.5, 0.05) = 0.0;
group_uniforms;

void fragment() {
	vec4 albedo_tex = texture(texture_albedo, UV);
	ALBEDO = albedo_tex.rgb;
	if (has_prefab_colormap) {
		vec4 prefab_col = texture(tex_prefab_colormap, UV2);
		ALBEDO *= prefab_col.rgb;
		ALPHA *= prefab_col.a;
		ALPHA_SCISSOR_THRESHOLD = 0.5;
	}
}

void light() {
	float NdotL = dot(NORMAL, LIGHT);
	NdotL = clamp(NdotL, 0.0, 1.0);

	float stepped = ceil(NdotL * float(bands)) / float(bands);
	float toon_light = mix(shadow_intensity, 0.3, stepped);
	toon_light = clamp(toon_light, 0.0, 1.0);

	vec3 light_color = mix(shadow_color.rgb, LIGHT_COLOR.rgb, toon_light);

	DIFFUSE_LIGHT += light_color * ATTENUATION;
}
