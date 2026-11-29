# Source:  https://github.com/KoBeWi/Metroidvania-System/blob/0065ae8974291d1c4dfe72f55cfca0f37e3d6ef3/SampleProject/Scripts/SavePoint.gd
# Repo:    KoBeWi/Metroidvania-System (star 1596) | License: MIT | Collected: 2026-10-26
# Commit:  0065ae897429
# A save point object. Colliding with it saves the game.
extends Area2D

@onready var start_time := Time.get_ticks_msec()

func _ready() -> void:
	body_entered.connect(on_body_entered)

# Player enter save point. Note that in a legit code this should check whether body is really a player.
func on_body_entered(body: Node2D) -> void:
	if Time.get_ticks_msec() - start_time < 1000:
		return # Small hack to prevent saving at the game start.
	# Make Game save the data.
	Game.get_singleton().save_game()
	# Starting coords for the delta vector feature.
	Game.get_singleton().reset_map_starting_coords()

func _draw() -> void:
	# Draws the circle.
	$CollisionShape2D.shape.draw(get_canvas_item(), Color.BLUE)
