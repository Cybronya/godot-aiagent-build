# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_is_pickup.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Tag on floor-pickup entities ([Pickup] scenes). Pickups are world objects
## holding an item template + quantity; they are NOT inventory items. When
## collected, [PickupSystem] destroys the pickup and spawns a proper item entity
## in the collector's inventory.
class_name C_IsPickup
extends Component
