# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/editor/tools/scripts/editor_accent_color_effect.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@tool
extends RichTextEffect
class_name RichTextEditorAccent


var bbcode := "EDITOR_ACCENT"


func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	char_fx.color = EditorInterface.get_base_control().get_theme_color("accent_color", "Editor").lightened(0.6)
	return true
