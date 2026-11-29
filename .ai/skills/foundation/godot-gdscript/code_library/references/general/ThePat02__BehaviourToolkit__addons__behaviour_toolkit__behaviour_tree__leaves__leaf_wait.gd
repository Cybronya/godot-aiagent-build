# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/leaves/leaf_wait.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTLeafWait.svg")
class_name LeafWait extends BTLeaf
## Leaf that waits set ammount of calls of [code]tick()[/code] before returning
## SUCCESS.


@export var wait_for_ticks: int = 100


var ticks: int = 0


func tick(_delta: float, _actor: Node, _blackboard: Blackboard):
	if ticks < wait_for_ticks:
		ticks += 1
		return BTStatus.RUNNING
	else:
		ticks = 0
		return BTStatus.SUCCESS
