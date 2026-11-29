# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_picked_up.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Tag set by [Pickup]'s Area2D overlap callback the moment a [Hero] touches it.
## Together with the [C_OwnedBy] relationship added at the same time, it makes the
## pickup match [PickupSystem]'s query on the next frame. This scene-signal to
## tag-component bridge is how Godot physics events enter the ECS.
class_name C_PickedUp
extends Component
