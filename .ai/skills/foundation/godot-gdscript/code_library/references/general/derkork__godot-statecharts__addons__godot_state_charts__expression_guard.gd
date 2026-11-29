# Source:  https://github.com/derkork/godot-statecharts/blob/76d226a3efac66a72aea825382b320c94808f409/addons/godot_state_charts/expression_guard.gd
# Repo:    derkork/godot-statecharts (star 1623) | License: MIT | Collected: 2026-10-26
# Commit:  76d226a3efac
@tool
@icon("expression_guard.svg")
class_name ExpressionGuard
extends Guard

const ExpressionUtil = preload("expression_util.gd")
const DebugUtil = preload("debug_util.gd")

var expression:String = ""


func is_satisfied(context_transition:Transition, context_state:StateChartState) -> bool:
	var root:StateChart = context_state._chart

	if not is_instance_valid(root):
		push_error("Could not find root state chart node, cannot evaluate expression")
		return false

	var result:Variant = ExpressionUtil.evaluate_expression("guard in " + DebugUtil.path_of(context_transition), root, expression, false)

	if typeof(result) != TYPE_BOOL:
		push_error("Expression: ", expression ," result: ", result,  " is not a boolean. Returning false.")
		return false

	return result

func get_supported_trigger_types() -> int:
	return StateChart.TriggerType.PROPERTY_CHANGE

func _get_property_list() -> Array[Dictionary]:
	var properties:Array[Dictionary] = []
	properties.append({
		"name": "expression",
		"type": TYPE_STRING,
		"usage": PROPERTY_USAGE_DEFAULT,
		"hint": PROPERTY_HINT_EXPRESSION
	})

	return properties
