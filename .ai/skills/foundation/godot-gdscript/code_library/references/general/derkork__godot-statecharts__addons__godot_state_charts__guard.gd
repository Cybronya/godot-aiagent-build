# Source:  https://github.com/derkork/godot-statecharts/blob/76d226a3efac66a72aea825382b320c94808f409/addons/godot_state_charts/guard.gd
# Repo:    derkork/godot-statecharts (star 1623) | License: MIT | Collected: 2026-10-26
# Commit:  76d226a3efac
@icon("guard.svg")
class_name Guard
extends Resource

## Returns true if the guard is satisfied, false otherwise.
func is_satisfied(_context_transition:Transition, _context_state:StateChartState) -> bool:
	push_error("Guard.is_satisfied() is not implemented. Did you forget to override it?")
	return false

## Returns the triggers which should trigger the guard's evaluation. This is a bit mask of [StateChart.TriggerType].
func get_supported_trigger_types() -> int:
	push_error("Guard._get_supported_trigger_types() is not implemented. Did you forget to override it?")
	return StateChart.TriggerType.NONE
