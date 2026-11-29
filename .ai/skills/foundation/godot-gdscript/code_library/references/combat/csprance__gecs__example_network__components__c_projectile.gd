# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_network/components/c_projectile.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_Projectile
extends Component
## Projectile component - spawn-only sync (no continuous updates).
## Color and damage are synced at spawn time, then clients simulate locally.

## Projectile color (matches player color for visual identification)
@export var projectile_color: Color = Color.WHITE

## Damage value (for demonstration, not used in this example)
@export var damage: int = 10
