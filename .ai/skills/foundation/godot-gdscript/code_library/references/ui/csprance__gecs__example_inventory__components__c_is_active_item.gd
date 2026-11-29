# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_is_active_item.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Tag on the inventory item currently "in hand". Mirrored by the
## [C_HasActiveItem] relationship on the owner; [method InventoryUtils.set_active_item]
## keeps both in sync and is the only place either should be mutated.
class_name C_IsActiveItem
extends Component
