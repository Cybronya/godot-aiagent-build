# Source:  https://github.com/hi-godot/godot-ai/blob/a799acfa49cd9510738b7976355aae85cf7577b9/plugin/addons/godot_ai/clients/codebuddy.gd
# Repo:    hi-godot/godot-ai (star 3268) | License: MIT | Collected: 2026-10-29
# Commit:  a799acfa49cd
@tool
extends McpClient

## CodeBuddy IDE: https://www.codebuddy.ai/docs/zh/ide/User-guide/MCP
## Official docs specify mcpServers + type:stdio + command/args/env.
## Global ~/.codebuddy/mcp.json was verified by the reporter in #941.
## This descriptor uses the global user scope,
## matching the registry's absolute user-path contract; project configuration
## remains available manually in CodeBuddy's MCP settings.


func _init() -> void:
	id = "codebuddy"
	display_name = "CodeBuddy"
	config_type = "json"
	path_template = {
		"unix": "~/.codebuddy/mcp.json",
		"windows": "$USERPROFILE/.codebuddy/mcp.json",
	}
	server_key_path = PackedStringArray(["mcpServers"])
	command_shape = McpClient.CommandShape.FLAT
	command_transport_key = "type"
	command_transport_value = "stdio"
	command_legacy_keys = PackedStringArray(["url", "headers"])
	command_user_fields = PackedStringArray(["env", "description"])
