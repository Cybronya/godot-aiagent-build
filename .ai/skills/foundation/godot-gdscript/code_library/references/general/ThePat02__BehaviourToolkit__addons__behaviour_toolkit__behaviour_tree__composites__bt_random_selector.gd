# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/composites/bt_random_selector.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTCompositeRandomSelector.svg")
class_name BTRandomSelector extends BTComposite
## The selector composite but with a random order of the leaves.


var is_shuffled: bool = false
var current_leaf: int = 0


func tick(delta: float, actor: Node, blackboard: Blackboard):
	if not is_shuffled:
		leaves.shuffle()

	if current_leaf > leaves.size() -1:
		current_leaf = 0
		is_shuffled = false
		return BTStatus.FAILURE
	
	var response = leaves[current_leaf].tick(delta, actor, blackboard)

	if response == BTStatus.SUCCESS:
		current_leaf = 0
		is_shuffled = false
		return response
	
	if response == BTStatus.RUNNING:
		return response
	
	current_leaf += 1
	return BTStatus.RUNNING
