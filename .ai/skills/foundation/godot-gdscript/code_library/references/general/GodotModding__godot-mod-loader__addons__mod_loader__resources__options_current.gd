# Source:  https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/mod_loader/resources/options_current.gd
# Repo:    GodotModding/godot-mod-loader (star 704) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  2fbf7b0671ae
class_name ModLoaderCurrentOptions
extends Resource

# The default options set for the mod loader
@export var current_options: Resource = preload(
	"res://addons/mod_loader/options/profiles/default.tres"
)

# Overrides for all available feature tags through OS.has_feature()
# Format: Dictionary[String: ModLoaderOptionsProfile] where the string is a tag
# Warning: Some tags can occur at the same time (Windows + editor for example) -
# In a case where multiple apply, the last one in the dict will override all others
@export var feature_override_options: Dictionary = {
	"editor": preload("res://addons/mod_loader/options/profiles/editor.tres")
}
