# Source:  https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/mod_loader/resources/mod_user_profile.gd
# Repo:    GodotModding/godot-mod-loader (star 704) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  2fbf7b0671ae
class_name ModUserProfile
extends Resource
## This Class is used to represent a User Profile for the ModLoader.


## The name of the profile
var name := ""
## A list of all installed mods
## [codeblock]
## "mod_list": {
##     "Namespace-ModName": {
##         "current_config": "default",
##         "is_active": false,
##         "zip_path": "",
##     },
## [/codeblock]
var mod_list := {}


func _init(_name := "", _mod_list := {}) -> void:
	name = _name
	mod_list = _mod_list
