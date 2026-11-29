# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/gui/ui_mirroring/ui_mirroring.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Control

func _ready() -> void:
	$Label.text = TranslationServer.get_locale()


func _on_Button_pressed() -> void:
	if TranslationServer.get_locale() != "ar":
		TranslationServer.set_locale("ar")
	else:
		TranslationServer.set_locale("en")

	$Label.text = TranslationServer.get_locale()
