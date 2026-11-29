# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/editor/tools/scripts/editor_keyword_color_effect.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@tool
extends RichTextEffect
class_name RichTextEditorKeyword


var bbcode := "EDITOR_KEYWORD"


func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	char_fx.color = EditorInterface.get_editor_settings().get_setting("text_editor/theme/highlighting/keyword_color").lightened(0.3)
	return true
