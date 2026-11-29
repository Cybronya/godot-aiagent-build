# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/webrtc_minimal/main.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Node

const Chat = preload("res://chat.gd")

func _ready() -> void:
	var p1 := Chat.new()
	var p2 := Chat.new()
	add_child(p1)
	add_child(p2)

	# Wait one second and send message from P1.
	await get_tree().create_timer(1.0).timeout
	p1.send_message("Hi from %s" % String(p1.get_path()))

	# Wait one second and send message from P2.
	await get_tree().create_timer(1.0).timeout
	p2.send_message("Hi from %s" % String(p2.get_path()))
