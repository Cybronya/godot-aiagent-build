# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/leaves/leaf_print.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTLeafPrint.svg")
class_name LeafPrint extends BTLeaf
## Leaf that prints a custom text in console.


@export var custom_text: String
@export var success: bool = true


func tick(delta: float, actor: Node, blackboard: Blackboard):
	if custom_text != "":
		print(custom_text)
	else:
		print("Hello World!")
	
	if success:
		return BTStatus.SUCCESS
	
	return BTStatus.FAILURE
