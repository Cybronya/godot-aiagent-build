# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/decorators/decorator_repeat.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTDecoratorRepeat.svg")
class_name BTRepeat extends BTDecorator
## Repeats the leaf a number of times.


@export var repetition: int = 1
@export var on_limit: BTStatus = BTStatus.FAILURE


@onready var cache_key = 'repeat_%s' % self.get_instance_id()


func tick(delta: float, actor: Node, blackboard: Blackboard):
	var current_count = blackboard.get_value(cache_key)
	if current_count == null:
		current_count = 0
	
	if current_count < repetition:
		var response = leaf.tick(delta, actor, blackboard)

		if response == BTStatus.RUNNING:
			return response

		if response == BTStatus.SUCCESS:
			current_count += 1
			blackboard.set_value(cache_key, current_count)
			return BTStatus.RUNNING
		else:
			return response
	else:
		blackboard.set_value(cache_key, 0)
		return on_limit
