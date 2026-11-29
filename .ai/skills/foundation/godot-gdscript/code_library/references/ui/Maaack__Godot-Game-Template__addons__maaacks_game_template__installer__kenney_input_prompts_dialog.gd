# Source:  https://github.com/Maaack/Godot-Game-Template/blob/5cc611f7dfcd1850f0f5877c8315dd59a0388938/addons/maaacks_game_template/installer/kenney_input_prompts_dialog.gd
# Repo:    Maaack/Godot-Game-Template (star 1709) | License: MIT | Collected: 2026-10-26
# Commit:  5cc611f7dfcd
@tool
extends ConfirmationDialog

const SHORT_DESCRIPTION : String = "Choose a style for icons in the input remapping menu. This style can be changed later."

signal configuration_selected(index : int)

func _on_item_list_item_selected(index) -> void:
	configuration_selected.emit(index)

func set_short_description() -> void:
	%Label.text = SHORT_DESCRIPTION
