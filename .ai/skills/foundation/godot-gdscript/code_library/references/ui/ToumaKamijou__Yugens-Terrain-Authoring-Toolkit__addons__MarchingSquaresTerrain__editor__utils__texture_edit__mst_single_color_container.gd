# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/editor/utils/texture_edit/mst_single_color_container.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
extends HBoxContainer
class_name MSTSingleColorContainer


@export var color_label : Label
@export var color_picker : ColorPickerButton

# Weight nodes
@export var color_weight_h_box : HBoxContainer
@export var weight_percentage_label : Label
@export var weight_slider : HSlider
@export var remove_color_button : Button
