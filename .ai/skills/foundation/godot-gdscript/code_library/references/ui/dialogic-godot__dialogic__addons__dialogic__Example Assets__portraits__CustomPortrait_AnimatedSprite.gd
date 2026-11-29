# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Example%20Assets/portraits/CustomPortrait_AnimatedSprite.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
extends DialogicPortrait

# If the custom portrait accepts a change, then accept it here
func _update_portrait(passed_character:DialogicCharacter, passed_portrait:String) -> void:
	if passed_portrait == "":
		passed_portrait = passed_character['default_portrait']

	if $Sprite.sprite_frames.has_animation(passed_portrait):
		$Sprite.play(passed_portrait)

func _on_animated_sprite_2d_animation_finished() -> void:
	$Sprite.frame = randi()%$Sprite.sprite_frames.get_frame_count($Sprite.animation)
	$Sprite.play()


func _get_covered_rect() -> Rect2:
	return Rect2($Sprite.position, $Sprite.sprite_frames.get_frame_texture($Sprite.animation, 0).get_size()*$Sprite.scale)
