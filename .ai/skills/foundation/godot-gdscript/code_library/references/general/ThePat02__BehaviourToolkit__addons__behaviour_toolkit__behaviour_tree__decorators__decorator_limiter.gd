# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/decorators/decorator_limiter.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTDecoratorLimiter.svg")
class_name BTLimiter extends BTDecorator
## Limits the number of times a leaf can be run. (The leaf will fully run,
## before triggering the limit.)


@export var limit: int = 1
@export var on_limit: BTStatus = BTStatus.FAILURE


@onready var cache_key = 'limiter_%s' % self.get_instance_id()


func tick(delta: float, actor: Node, blackboard: Blackboard):
	var current_count = blackboard.get_value(cache_key)
	if current_count == null:
		current_count = 0
	
	if current_count < limit:
		var response = leaf.tick(delta, actor, blackboard)
		if response == BTStatus.RUNNING:
			return response

		blackboard.set_value(cache_key, current_count + 1)
		return response
	else:
		return on_limit


func reset(actor: Node, blackboard: Blackboard):
	blackboard.set_value(cache_key, 0)
