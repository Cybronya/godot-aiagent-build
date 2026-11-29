# Source:  https://github.com/dreadpon/godot_spatial_gardener/blob/77b822f50ded7211f91c0f0588d7b7c8bedac5f6/addons/dreadpon.spatial_gardener/controls/input_fields/dialog_if/ui_dialog_if.gd
# Repo:    dreadpon/godot_spatial_gardener (star 1319) | License: MIT | Collected: 2026-10-29
# Commit:  77b822f50ded
@tool
extends ConfirmationDialog


#-------------------------------------------------------------------------------
# A dialog that displays InputField controls
# Has confirmation and cancellation buttons
#-------------------------------------------------------------------------------




@onready var panel_container_fields_nd: Control = $VBoxContainer_Main/PanelContainer_Fields
@onready var fields = $VBoxContainer_Main/PanelContainer_Fields/VBoxContainer_Fields




func _init():
	set_meta("class", "UI_Dialog_IF")
	ok_button_text = "Apply"
	cancel_button_text = "Cancel"
	close_requested.connect(hide)
