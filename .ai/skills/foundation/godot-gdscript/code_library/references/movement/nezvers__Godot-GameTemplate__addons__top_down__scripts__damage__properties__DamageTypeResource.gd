# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/damage/properties/DamageTypeResource.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name DamageTypeResource
extends Resource

@export var value:float

enum DamageType {
	PHYSICAL, 
	FIRE, 
	ICE, 
	LIGHTNING, 
	POISON, 
	ACID, 
	MAGNETIC, 
	BLOOD, 
	DARK, 
	ARCANE,
	## Last one for fetching total count
	COUNT,
	}

@export var type:DamageType
