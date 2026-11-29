# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/entities/enemies/knawblin/knawblin.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Enemy

var movetimer_length = 150
var movetimer = 0

func _ready():
	movedir = rand_direction()

func _physics_process(delta):
	if !network.is_map_host() || is_dead():
		sprite.flip_h = (spritedir == "Left")
		return
	
	loop_movement()
	loop_spritedir()
	loop_damage()
	loop_holes()
	
	anim_switch("walk")
	
	if movedir == Vector2.ZERO:
		anim_switch("idle")
	
	if movetimer > 0:
		movetimer -= 1
		
	if movetimer == 0 || is_on_wall() && hitstun == 0:
		movedir = rand_direction()
		movetimer = movetimer_length
	
	if movetimer == 50:
		movedir = Vector2.ZERO
		use_weapon("Bow")
		network.peer_call(self, "use_weapon", ["Bow"])
