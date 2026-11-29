# Source:  https://github.com/hi-godot/godot-ai/blob/a799acfa49cd9510738b7976355aae85cf7577b9/test_project/tests/stub_debugger_session_plugin.gd
# Repo:    hi-godot/godot-ai (star 3268) | License: MIT | Collected: 2026-10-29
# Commit:  a799acfa49cd
@tool
extends McpDebuggerPlugin

## State-machine tests supply synthetic session IDs, not engine-owned debugger
## sessions. Keep the real _setup_session/adoption/capture logic, replacing only
## native signal wiring. Never connect test instances to the editor's debugger UI.
var stopped_connections: Array[int] = []
var break_connections: Array[int] = []


func _connect_session_stopped(session_id: int) -> void:
	stopped_connections.append(session_id)


func _connect_session_break_signals(session_id: int) -> void:
	break_connections.append(session_id)
