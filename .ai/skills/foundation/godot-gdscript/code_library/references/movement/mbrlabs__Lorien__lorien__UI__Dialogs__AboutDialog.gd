# Source:  https://github.com/mbrlabs/Lorien/blob/17e32227dfce5477292d9f0a55d6cb07d37a2bb1/lorien/UI/Dialogs/AboutDialog.gd
# Repo:    mbrlabs/Lorien (star 6865) | License: MIT | Collected: 2026-10-27
# Commit:  17e32227dfce
class_name AboutDialog
extends PanelContainer

# -------------------------------------------------------------------------------------------------
func _ready() -> void:
	get_parent().close_requested.connect(get_parent().hide)
	%VersionLabel.text = "Lorien v%s" % Config.VERSION_STRING
	%GithubLinkButton.pressed.connect(func() -> void: OS.shell_open("https://github.com/mbrlabs/Lorien"))
	%LicenseButton.pressed.connect(func() -> void: OS.shell_open("https://github.com/mbrlabs/Lorien/blob/main/LICENSE"))
	%GodotButton.pressed.connect(func() -> void: OS.shell_open("https://godotengine.org/"))
	%KennyButton.pressed.connect(func() -> void: OS.shell_open("https://www.kenney.nl/assets/platformer-art-deluxe"))
	%RemixIconsButton.pressed.connect(func() -> void: OS.shell_open("https://remixicon.com/"))
