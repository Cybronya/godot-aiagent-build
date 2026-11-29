# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/bt_composite.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTComposite.svg")
class_name BTComposite extends BTBehaviour
## Base class to build composite behaviour nodes.
##
## Composites can hold multiple behaviour nodes and evalute/execute them
## based on custom logic based on their return values.


## The leaves under the composite node.
@onready var leaves: Array = get_children()


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: Array = []
	
	var parent = get_parent()
	var children = get_children()

	if not parent is BTComposite and not parent is BTRoot and not parent is BTDecorator:
		warnings.append("BTComposite node must be a child of BTComposite or BTRoot node.")
	
	if children.size() == 0:
		warnings.append("BTComposite node must have at least one child.")
	
	if children.size() == 1:
		warnings.append("BTComposite node should have more than one child.")

	return warnings
