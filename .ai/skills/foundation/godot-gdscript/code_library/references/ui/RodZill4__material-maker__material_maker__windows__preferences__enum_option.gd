# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/windows/preferences/enum_option.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends OptionButton

class_name EnumOption

@export var config_variable : String

func init_from_config(config : ConfigFile) -> void:
	if config.has_section_key("config", config_variable):
		selected = config.get_value("config", config_variable)
	if selected == -1:
		selected = 0

func update_config(config : ConfigFile) -> void:
	config.set_value("config", config_variable, selected)
