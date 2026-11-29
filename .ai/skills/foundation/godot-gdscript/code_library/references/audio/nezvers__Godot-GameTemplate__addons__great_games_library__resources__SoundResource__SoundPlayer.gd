# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/resources/SoundResource/SoundPlayer.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
## Used to play SoundResource
class_name SoundPlayer
extends AudioStreamPlayer

@export var sound_resource:SoundResource

## Play the sound from SoundResource
func play_sound()->void:
	if sound_resource == null:
		print(owner.name, ": ", name, " doesn't have a sound")
		return
	sound_resource.play(self)


## Used as a sound emitter to play the sound through SoundManager
func play_managed_sound()->void:
	if sound_resource == null:
		print(owner.name, ": ", name, " doesn't have a sound")
		return
	sound_resource.play_managed()
