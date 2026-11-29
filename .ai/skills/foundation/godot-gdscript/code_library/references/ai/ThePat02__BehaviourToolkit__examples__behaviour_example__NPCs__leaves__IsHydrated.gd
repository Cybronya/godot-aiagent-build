# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/behaviour_example/NPCs/leaves/IsHydrated.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends BTLeaf


func tick(_delta: float, actor: Node, _blackboard: Blackboard) -> BTStatus:
	if actor.thirst == 0:
		return BTStatus.FAILURE
	
	return BTStatus.SUCCESS
