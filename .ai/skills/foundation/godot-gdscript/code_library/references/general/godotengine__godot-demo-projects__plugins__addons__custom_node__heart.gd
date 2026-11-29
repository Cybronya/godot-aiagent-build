# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/plugins/addons/custom_node/heart.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
@tool
extends Node2D

const HEART_TEXTURE := preload("res://addons/custom_node/heart.png")


func _draw() -> void:
	draw_texture(HEART_TEXTURE, -HEART_TEXTURE.get_size() / 2)


func _get_item_rect() -> Rect2:
	return Rect2(-HEART_TEXTURE.get_size() / 2, HEART_TEXTURE.get_size())
