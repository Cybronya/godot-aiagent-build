# Source:  https://github.com/GodotVR/godot-xr-tools/blob/6c6189bdfcdf855052ef1aeb9f3e0ec4c7a7eb60/scenes/pickable_demo/pickable_demo.gd
# Repo:    GodotVR/godot-xr-tools (star 740) | License: MIT | Collected: 2026-10-31
# Commit:  6c6189bdfcdf
@tool
extends DemoSceneBase

@onready var left_hand : XRToolsHand = $XROrigin3D/LeftHand/XRToolsCollisionHand/LeftHand
@onready var left_ghost_hand : XRToolsHand = $XROrigin3D/LeftHand/GhostHand
@onready var right_hand : XRToolsHand = $XROrigin3D/RightHand/XRToolsCollisionHand/RightHand
@onready var right_ghost_hand : XRToolsHand = $XROrigin3D/RightHand/GhostHand

func _process(_delta):
	if Engine.is_editor_hint():
		return

	# Show our ghost hands when when our visible hands aren't where our hands are...
	if left_hand and left_ghost_hand:
		var offset = left_hand.global_position - left_ghost_hand.global_position
		left_ghost_hand.visible = offset.length() > 0.01

	if right_hand and right_ghost_hand:
		var offset = right_hand.global_position - right_ghost_hand.global_position
		right_ghost_hand.visible = offset.length() > 0.01
