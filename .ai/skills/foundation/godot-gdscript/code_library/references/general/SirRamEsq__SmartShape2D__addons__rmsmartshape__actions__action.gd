# Source:  https://github.com/SirRamEsq/SmartShape2D/blob/9617190250d017529519ef3a6af279ea96a42efd/addons/rmsmartshape/actions/action.gd
# Repo:    SirRamEsq/SmartShape2D (star 1761) | License: MIT | Collected: 2026-10-29
# Commit:  9617190250d0
class_name SS2D_Action
extends RefCounted

## Base class for all plugin actions.
##
## UndoRedo system will call [method do] and [method undo].

# @virtual
## Returns string to be used as a name in editor History tab.
func get_name() -> String:
	return "UntitledAction"


# @virtual
## Do action here.
func do() -> void:
	pass


# @virtual
## Undo action here.
func undo() -> void:
	pass
