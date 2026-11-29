# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/entities/e_spot.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Spot entity — invisible logical pile. Position lives on C_Spot, not on the
## node, so we can stay pure-Entity (no Marker2D). Cards bind to spots via
## the C_AtSpot relationship; world coordinates are read off the component.
##
## Authored as `e_spot.tscn`. Each instance in `main.tscn` configures its own
## C_Spot sub-resource (kind / owner_id / world_position) in the inspector.
@tool
class_name Spot
extends Entity
