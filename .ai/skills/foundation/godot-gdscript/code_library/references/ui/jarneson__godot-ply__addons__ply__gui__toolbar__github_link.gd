# Source:  https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/gui/toolbar/github_link.gd
# Repo:    jarneson/godot-ply (star 427) | License: MIT | Collected: 2026-11-29
# Commit:  4457a19e0316
@tool
extends Button


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	OS.shell_open("https://github.com/jarneson/godot-ply")
