# Source:  https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/addons/netfox.extras/base-net-input.gd
# Repo:    foxssake/netfox (star 1121) | License: MIT | Collected: 2026-10-29
# Commit:  cf5189d18e98
extends Node
class_name BaseNetInput

## Base class for Input nodes used with rollback.

func _ready():
	NetworkTime.before_tick_loop.connect(func():
		if is_multiplayer_authority():
			_gather()
	)

# @public method
## Method for gathering input.
## [br][br]
## This method is supposed to be overridden with your input logic. The input
## data itself may be gathered outside of this method ( e.g. gathering it over
## multiple _process calls ), but this is the point where the input variables
## must be set.
## [br][br]
## [i]Note:[/i] This is only called for the local player's input nodes.
func _gather():
	pass
