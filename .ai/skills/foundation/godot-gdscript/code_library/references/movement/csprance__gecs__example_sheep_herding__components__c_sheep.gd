# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_sheep_herding/components/c_sheep.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Tag component marking an entity as a sheep.
## All behavior tuning lives on companion components:
## C_SheepMovement, C_SheepThreat, C_Flocking, C_Wander.
class_name C_Sheep
extends Component
