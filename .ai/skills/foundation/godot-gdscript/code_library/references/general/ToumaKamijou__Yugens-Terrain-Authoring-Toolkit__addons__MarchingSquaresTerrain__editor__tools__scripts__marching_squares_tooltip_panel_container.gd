# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/editor/tools/scripts/marching_squares_tooltip_panel_container.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@tool
extends PanelContainer
class_name MarchingSquaresTooltipPanelContainer


@export var _tooltip_tool_label : RichTextLabel

@export var tooltip_name_label : RichTextLabel
@export var tooltip_text_label : RichTextLabel
@export var tooltip_index_label : RichTextLabel


func _ready() -> void:
	var accent_color := EditorInterface.get_base_control().get_theme_color("accent_color", "Editor")
	_tooltip_tool_label.add_theme_color_override("default_color", accent_color)
