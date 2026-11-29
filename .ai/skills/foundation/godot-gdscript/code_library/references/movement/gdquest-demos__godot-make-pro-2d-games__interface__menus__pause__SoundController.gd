# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/interface/menus/pause/SoundController.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
tool
extends Panel

onready var audio_bus_label = $Row/Label
onready var amount_label = $Row/Amount
onready var slider = $Row/HSlider

export(String, "Music", "World", "Interface") var BUS_NAME = "Music"
var audio_bus_index

func _ready():
	audio_bus_index = AudioServer.get_bus_index(BUS_NAME)
	audio_bus_label.text = BUS_NAME
	var volume_db = AudioServer.get_bus_volume_db(audio_bus_index)
	slider.value = round(min(db2linear(volume_db) * 100.0, 100.0))

func change_volume(value):
	var volume = max(linear2db(value / slider.max_value), -80.0)
	AudioServer.set_bus_volume_db(audio_bus_index, volume)
