# Source:  https://github.com/awkwardpolygons/cartographer/blob/8703a0e9eabc699837c125b31687a7cd536aee32/addons/cartographer/ui/splash_popup.gd
# Repo:    awkwardpolygons/cartographer (star 390) | License: Apache-2.0 | Collected: 2026-11-29
# Commit:  8703a0e9eabc
tool
extends PopupDialog

func _ready():
	popup_centered()

func _on_patreon_pressed():
	var err = OS.shell_open("https://godotengine.org")
#	prints("_on_patreon_pressed", err)
