# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/no_export/scripts/run_update_scripts.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
# Run with Ctrl+Shift+X.
@tool
extends EditorScript

func _run() -> void:
	for path in ["res://no_export/scripts/update_translations.gd", "res://no_export/scripts/update_desktop_file.gd"]:
		load(path).new()._run()
