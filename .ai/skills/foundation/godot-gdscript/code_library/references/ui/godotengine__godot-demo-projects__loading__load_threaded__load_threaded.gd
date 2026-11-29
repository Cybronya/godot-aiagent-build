# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/loading/load_threaded/load_threaded.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends VBoxContainer

func _on_start_loading_pressed() -> void:
	ResourceLoader.load_threaded_request("res://paintings/painting_babel.jpg")
	ResourceLoader.load_threaded_request("res://paintings/painting_las_meninas.png")
	ResourceLoader.load_threaded_request("res://paintings/painting_mona_lisa.jpg")
	ResourceLoader.load_threaded_request("res://paintings/painting_old_guitarist.jpg")
	ResourceLoader.load_threaded_request("res://paintings/painting_parasol.jpg")
	ResourceLoader.load_threaded_request("res://paintings/painting_the_swing.jpg")
	for current_button: Button in $GetLoaded.get_children():
		current_button.disabled = false


func _on_babel_pressed() -> void:
	$Paintings/Babel.texture = ResourceLoader.load_threaded_get("res://paintings/painting_babel.jpg")
	$GetLoaded/Babel.disabled = true


func _on_las_meninas_pressed() -> void:
	$Paintings/LasMeninas.texture = ResourceLoader.load_threaded_get("res://paintings/painting_las_meninas.png")
	$GetLoaded/LasMeninas.disabled = true


func _on_mona_lisa_pressed() -> void:
	$Paintings/MonaLisa.texture = ResourceLoader.load_threaded_get("res://paintings/painting_mona_lisa.jpg")
	$GetLoaded/MonaLisa.disabled = true


func _on_old_guitarist_pressed() -> void:
	$Paintings/OldGuitarist.texture = ResourceLoader.load_threaded_get("res://paintings/painting_old_guitarist.jpg")
	$GetLoaded/OldGuitarist.disabled = true


func _on_parasol_pressed() -> void:
	$Paintings/Parasol.texture = ResourceLoader.load_threaded_get("res://paintings/painting_parasol.jpg")
	$GetLoaded/Parasol.disabled = true


func _on_swing_pressed() -> void:
	$Paintings/Swing.texture = ResourceLoader.load_threaded_get("res://paintings/painting_the_swing.jpg")
	$GetLoaded/Swing.disabled = true
