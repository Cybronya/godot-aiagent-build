# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/entities/e_match.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Match entity — invisible singleton controller. Holds C_Match (with the
## shared step_timer) plus C_Phase (the current phase enum). No visual —
## the script extends Entity directly. Authored as `e_match.tscn` with
## both component_resources pre-wired in the inspector.
@tool
class_name MatchEntity
extends Entity
