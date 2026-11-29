# Source:  https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/addons/com.gdquest.godot-steering-ai-framework/Proximities/GSAIProximity.gd
# Repo:    GDQuest/godot-steering-ai-framework (star 1588) | License: MIT | Collected: 2026-10-26
# Commit:  9d7cf0deff80
# Base container type that stores data to find the neighbors of an agent.
# @category - Proximities
# @tags - abstract
class_name GSAIProximity
extends RefCounted

# The owning agent whose neighbors are found in the group
var agent: GSAISteeringAgent
# The agents who are part of this group and could be potential neighbors
var agents := []


func _init(_agent: GSAISteeringAgent, _agents: Array) -> void:
	self.agent = _agent
	self.agents = _agents


# Returns a number of neighbors based on a `callback` function.
#
# `_find_neighbors` calls `callback` for each agent in the `agents` array and
# adds one to the count if its `callback` returns true.
# @tags - virtual
func _find_neighbors(_callback: Callable) -> int:
	return 0
