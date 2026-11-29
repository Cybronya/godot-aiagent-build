# Source:  https://github.com/ywmaa/Advanced-Movement-System-Godot/blob/bc16f8f621d8c5465bda81bef48235fc08bde35e/addons/AMSG/Global.gd
# Repo:    ywmaa/Advanced-Movement-System-Godot (star 629) | License: MIT | Collected: 2026-11-29
# Commit:  bc16f8f621d8
extends Node

#------------------ Player Enums ------------------#
enum gait {walking , running , sprinting}
enum movement_state {none , grounded , in_air , mantling, ragdoll}
enum movement_action {none ,low_mantle , high_mantle , rolling , getting_up}
enum overlay_state {default , rifle , pistol}
enum rotation_mode {velocity_direction , looking_direction , aiming}
enum stance {standing , crouching}
enum view_mode {third_person , first_person}
enum view_angle {right_shoulder , left_shoulder , head}
enum mantle_type {high_mantle , low_mantle, falling_catch}
enum movement_direction {forward , right, left, backward}


func map_range_clamped(value,InputMin,InputMax,OutputMin,OutputMax):
	value = clamp(value,InputMin,InputMax)
	return ((value - InputMin) / (InputMax - InputMin) * (OutputMax - OutputMin) + OutputMin)
