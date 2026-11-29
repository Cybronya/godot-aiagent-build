# Source:  https://github.com/kyzfrintin/Godot-Mixing-Desk/blob/762161a4ce840bf4cd52eda70c7f114ecd9f5188/addons/mixing-desk/sound/3d/spawn_sound.gd
# Repo:    kyzfrintin/Godot-Mixing-Desk (star 672) | License: MIT | Collected: 2026-11-29
# Commit:  762161a4ce84
extends AudioStreamPlayer3D

func setup():
	connect("finished", self, "finished")
	
func finished():
	queue_free() 