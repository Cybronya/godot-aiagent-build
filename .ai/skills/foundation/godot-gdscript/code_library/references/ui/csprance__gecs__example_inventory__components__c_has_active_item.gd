# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_has_active_item.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Relationship key: [i]owner HasActiveItem item[/i]. The inverse view of
## [C_IsActiveItem]: the owner side of "what am I holding?". [ItemsSystem]'s
## input subsystem filters heroes on this relationship, so pressing use with
## empty hands matches zero entities and runs zero code.
class_name C_HasActiveItem
extends Component
