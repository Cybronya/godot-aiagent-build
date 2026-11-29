# Source:  https://github.com/hi-godot/godot-ai/blob/a799acfa49cd9510738b7976355aae85cf7577b9/test_project/tests/mcp_resource_fixture.gd
# Repo:    hi-godot/godot-ai (star 3268) | License: MIT | Collected: 2026-10-29
# Commit:  a799acfa49cd
@tool
class_name MyTestResource
extends Resource

## Throwaway fixture for the custom class_name Resource tests.
## Lives under test_project/tests/ but does NOT start with `test_`, so the
## suite runner ignores it as a suite; Godot still registers the global
## class_name so the tests can reference MyTestResource by type.

@export var label: String = ""

## Sub-resource slot used by the nested-`__class__` shortcut tests: a generic
## Resource slot so a custom class_name Resource can be nested under it.
@export var sub: Resource = null

## Side-effect probe: get_resource_info must resolve a custom Resource's metadata
## WITHOUT constructing it, so _init() must never run on the get_info path.
static var init_count: int = 0


func _init() -> void:
	init_count += 1
