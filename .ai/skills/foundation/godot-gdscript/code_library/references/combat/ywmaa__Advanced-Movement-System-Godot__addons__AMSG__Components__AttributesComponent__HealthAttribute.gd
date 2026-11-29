# Source:  https://github.com/ywmaa/Advanced-Movement-System-Godot/blob/bc16f8f621d8c5465bda81bef48235fc08bde35e/addons/AMSG/Components/AttributesComponent/HealthAttribute.gd
# Repo:    ywmaa/Advanced-Movement-System-Godot (star 629) | License: MIT | Collected: 2026-11-29
# Commit:  bc16f8f621d8
extends GameAttribute




@export_category("Visual Bar")
@export var health_bar : ProgressBar


func set_attribute(prev_v, current_v):
	if !attributes_manager:
		return
	if current_v <= 0.0: # and not dead
		pass #death
	


func _process(delta):
	if health_bar:
		health_bar.max_value = maximum_value
		health_bar.value = current_value
