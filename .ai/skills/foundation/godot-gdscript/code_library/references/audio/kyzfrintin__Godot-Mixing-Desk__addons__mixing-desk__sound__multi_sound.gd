# Source:  https://github.com/kyzfrintin/Godot-Mixing-Desk/blob/762161a4ce840bf4cd52eda70c7f114ecd9f5188/addons/mixing-desk/sound/multi_sound.gd
# Repo:    kyzfrintin/Godot-Mixing-Desk (star 672) | License: MIT | Collected: 2026-11-29
# Commit:  762161a4ce84
extends Node

func play():
	for i in get_children():
		i.play()
