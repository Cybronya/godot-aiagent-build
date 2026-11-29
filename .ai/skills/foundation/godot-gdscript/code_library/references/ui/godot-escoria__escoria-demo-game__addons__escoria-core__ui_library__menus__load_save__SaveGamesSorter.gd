# Source:  https://github.com/godot-escoria/escoria-demo-game/blob/92e650697717/addons/escoria-core/ui_library/menus/load_save/SaveGamesSorter.gd
# Repo:    godot-escoria/escoria-demo-game (star 855) | License: MIT | Collected: 2026-10-29
# Commit:  92e650697717
class_name SaveGamesSorter

static func sort_by_date_descending(a, b):
	if Time.get_unix_time_from_datetime_dict(a.date) > Time.get_unix_time_from_datetime_dict(b.date):
		return true
	return false

static func sort_by_date_ascending(a, b):
	if Time.get_unix_time_from_datetime_dict(a.date) < Time.get_unix_time_from_datetime_dict(b.date):
		return true
	return false
