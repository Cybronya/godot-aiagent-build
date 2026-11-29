# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/decorators/decorator_inverter.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTDecoratorNot.svg")
class_name BTInverter extends BTDecorator
## The result of the leaf is inverted.


func tick(delta: float, actor: Node, blackboard: Blackboard):
	var response = leaf.tick(delta, actor, blackboard)

	if response == BTStatus.SUCCESS:
		return BTStatus.FAILURE
	
	if response == BTStatus.FAILURE:
		return BTStatus.SUCCESS

	return BTStatus.RUNNING
