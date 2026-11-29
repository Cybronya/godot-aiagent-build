# Source:  https://github.com/blackears/cyclopsLevelBuilder/blob/ea41feaab5ddf38cfbd9e1e27e0cc22d10bad0f2/subprojects/foldout_tabs/ed_vector.gd
# Repo:    blackears/cyclopsLevelBuilder (star 1639) | License: MIT | Collected: 2026-10-29
# Commit:  ea41feaab5dd
extends Control


func _ready() -> void:
	var ss = EditorSpinSlider.new()
	$VBoxContainer.add_child(ss)
	
	$VBoxContainer.add_child(CheckButton.new())
