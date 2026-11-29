# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/widgets/pixels_edit/pixels_dialog.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends Window


var previous_value


signal pixels_changed(pixels)
signal return_pixels(pixels)


func _ready():
	min_size = $VBoxContainer.get_combined_minimum_size()

func _on_CurveDialog_popup_hide():
	emit_signal("return_pixels", previous_value)

func _on_OK_pressed():
	emit_signal("return_pixels", $VBoxContainer/EditorContainer/PixelsEditor.pixels)

func _on_Cancel_pressed():
	emit_signal("return_pixels", previous_value)

func edit_pixels(pixels : MMPixels) -> Dictionary:
	previous_value = pixels.duplicate()
	$VBoxContainer/EditorContainer/PixelsEditor.set_pixels(pixels)
	hide()
	popup_centered()
	var result = await self.return_pixels
	queue_free()
	return { value=result, previous_value=previous_value }

func _on_PixelsEditor_value_changed(value):
	emit_signal("pixels_changed", value)
