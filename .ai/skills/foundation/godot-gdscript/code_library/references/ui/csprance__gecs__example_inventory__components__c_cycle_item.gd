# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_cycle_item.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## One-shot request tag: "cycle to the next item". Added by [HeroInputSystem] to
## the current active item (or to the hero itself when nothing is active, so
## cycling can bootstrap from empty hands); consumed by [ItemsSystem]'s cycle
## subsystem.
class_name C_CycleItem
extends Component
