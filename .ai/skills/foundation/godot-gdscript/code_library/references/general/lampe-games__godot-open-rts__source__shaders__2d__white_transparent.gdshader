# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/shaders/2d/white_transparent.gdshader
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
shader_type canvas_item;

uniform sampler2D reference_texture : hint_default_white, repeat_disable;

void fragment()
{
  COLOR.a = 1.0 - textureLod(reference_texture, UV, 0.0).r;
}
