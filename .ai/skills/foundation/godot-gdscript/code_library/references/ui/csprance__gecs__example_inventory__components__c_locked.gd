# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_locked.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Tag on doors that block passage. [UseKeyAction] removes it; [O_Door] reacts to
## the removal ([code]on_removed[/code]) by opening the door visually and
## disabling its collision. The action never touches nodes and the observer never
## touches game rules: the component removal is the entire contract between them.
class_name C_Locked
extends Component
