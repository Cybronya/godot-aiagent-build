# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/actors/weapons/bullet/bullet.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends KinematicBody2D


var direction = Vector2()
export(float) var SPEED = 1000.0

func _ready():
	set_as_toplevel(true)

func _physics_process(delta):
	if is_outside_view_bounds():
		queue_free()

	var motion = direction * SPEED * delta
	var collision_info = move_and_collide(motion)
	if collision_info:
		queue_free()

func is_outside_view_bounds():
	return position.x > OS.get_screen_size().x or position.x < 0.0 \
		or position.y > OS.get_screen_size().y or position.y < 0.0

func _draw():
	draw_circle(Vector2(), $CollisionShape2D.shape.radius, Color('#ffffff'))
