# Source:  https://github.com/GodotVR/godot-xr-tools/blob/6c6189bdfcdf855052ef1aeb9f3e0ec4c7a7eb60/addons/godot-xr-tools/objects/grab_points/grabber.gd
# Repo:    GodotVR/godot-xr-tools (star 740) | License: MIT | Collected: 2026-10-31
# Commit:  6c6189bdfcdf
class_name Grabber

## Grabber Class
##
## This class contains relevant information for a grabber including any
## assocated pickup, controller, and hand nodes.


## Grabber node
var by: Node3D

## Pickup associated with the grabber
var pickup: XRToolsFunctionPickup

## Controller associated with the grabber
var controller: XRController3D

## Hand associated with the grabber
var hand: XRToolsHand

## Collision hand associated with the grabber
var collision_hand: XRToolsCollisionHand


# Initialises the grabber
func _init(p_by: Node3D) -> void:
	by = p_by
	pickup = p_by as XRToolsFunctionPickup
	controller = pickup.get_controller() if pickup else null
	if controller:
		hand = XRToolsHand.find_instance(controller)
		collision_hand = XRToolsCollisionHand.find_instance(controller)
