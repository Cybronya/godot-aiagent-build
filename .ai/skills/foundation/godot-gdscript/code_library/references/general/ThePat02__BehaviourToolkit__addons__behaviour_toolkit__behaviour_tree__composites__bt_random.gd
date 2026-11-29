# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/composites/bt_random.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@icon("res://addons/behaviour_toolkit/icons/BTCompositeRandom.svg")
class_name BTRandom extends BTComposite
## Randomly selects a child to run.


@export var use_seed: bool = false
@export var seed: String = ""


var rng = RandomNumberGenerator.new()
var active_leave: BTBehaviour


func _ready():
	if use_seed:
		rng.seed = hash(seed)


func tick(delta: float, actor: Node, blackboard: Blackboard):
	if active_leave == null:
		active_leave = leaves[rng.randi() % leaves.size()]
	
	var response = active_leave.tick(delta, actor, blackboard)
	
	if response == BTStatus.RUNNING:
		return response
	
	active_leave = null
	return response
