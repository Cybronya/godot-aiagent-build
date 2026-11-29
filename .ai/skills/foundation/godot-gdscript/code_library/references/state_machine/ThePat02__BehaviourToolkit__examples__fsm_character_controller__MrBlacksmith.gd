# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/fsm_character_controller/MrBlacksmith.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends CharacterBody2D


const SPEED := 100.0
const SPRINT_MULTIPLIER := 1.7


var movement_direction := Vector2.ZERO
var in_action := false

@onready var state_machine := $FSMController
@onready var sprite := $Sprite2D
@onready var animation_player := $AnimationPlayer
@onready var particles_walking := $ParticlesWalking


func _physics_process(_delta):
	movement_direction = Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)

func _ready():
	state_machine.start()
