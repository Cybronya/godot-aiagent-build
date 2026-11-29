# Source:  https://github.com/QodotPlugin/qodot-plugin/blob/4731a36dec69/addons/qodot/example_scenes/2-miscallaneous/1-runtime-map-building/orbit_arm.gd
# Repo:    QodotPlugin/qodot-plugin (star 982) | License: MIT | Collected: 2026-10-29
# Commit:  4731a36dec69
class_name OrbitArm
extends Spatial

export(bool) var translate := true
export(bool) var rotate := true
export(bool) var zoom := true

var yaw = 0.0
var pitch = 0.0

func _ready() -> void:
	yaw = transform.basis.get_euler().y
	pitch = transform.basis.get_euler().x

func _process(delta):
	rotation = Vector3.ZERO
	rotate(Vector3.RIGHT, pitch)
	rotate(Vector3.UP, yaw)

func _input(event) -> void:
	if event is InputEventMouseButton:
		if not zoom: return
		if event.button_index == BUTTON_WHEEL_UP:
			$Camera.translation.z -= 2.0
		elif event.button_index == BUTTON_WHEEL_DOWN:
			$Camera.translation.z += 2.0
	elif event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(BUTTON_MASK_LEFT):
			if not translate: return
			translation += $Camera.global_transform.basis.x * event.relative.x * -0.05
			translation += $Camera.global_transform.basis.y * event.relative.y * 0.05
		elif Input.is_mouse_button_pressed(BUTTON_MASK_RIGHT):
			if not rotate: return
			yaw += event.relative.x * -0.002
			pitch += event.relative.y * -0.002
