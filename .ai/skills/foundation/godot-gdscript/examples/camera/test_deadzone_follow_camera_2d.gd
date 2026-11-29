extends SceneTree

## 死区跟随相机蒸馏示例的 headless 验证（不渲染，只跑逻辑）。
## 用法：godot --headless --path . -s res://.ai/skills/foundation/godot-gdscript/examples/camera/test_deadzone_follow_camera_2d.gd
## 全部通过输出 PASS 并退出 0；任一失败输出 FAIL 并退出 1。

const CameraScript := preload(
	"res://.ai/skills/foundation/godot-gdscript/examples/camera/deadzone_follow_camera_2d.gd"
)

var _failures: PackedStringArray = []


func _initialize() -> void:
	var target := Node2D.new()
	target.name = "Target"
	target.global_position = Vector2(1000, 1000)
	root.add_child(target)

	var cam: Camera2D = CameraScript.new()
	cam.target = target
	cam.deadzone = Vector2(48, 32)
	cam.follow_speed = 10.0
	cam.limit_to_bounds = true
	cam.bounds = Rect2(0, 0, 400, 400)
	root.add_child(cam)
	await process_frame

	# ---- 1. 就位时对齐并钳制 ----
	_check(cam.global_position.is_equal_approx(Vector2(400, 400)),
		"初始应贴到边界 (400,400)，实际 %s" % cam.global_position)

	# ---- 2. 死区内不移动 ----
	target.global_position = Vector2(410, 400)
	await _wait_physics(12)
	_check(cam.global_position.is_equal_approx(Vector2(400, 400)),
		"死区内相机不应移动，实际 %s" % cam.global_position)

	# ---- 3. 超出死区后平滑靠近 ----
	target.global_position = Vector2(100, 100)
	await _wait_physics(120)
	var offset: Vector2 = target.global_position - cam.global_position
	_check(absf(offset.x) <= 48.5 and absf(offset.x) > 40.0,
		"X 方向应收敛到死区边缘（±48），实际偏移 %.1f" % offset.x)
	_check(absf(offset.y) <= 32.5 and absf(offset.y) > 24.0,
		"Y 方向应收敛到死区边缘（±32），实际偏移 %.1f" % offset.y)
	_check(cam.global_position.x >= 0.0 and cam.global_position.x <= 400.0, "X 不得越界")
	_check(cam.global_position.y >= 0.0 and cam.global_position.y <= 400.0, "Y 不得越界")

	# ---- 4. snap_to_target 立即重对齐 ----
	cam.snap_to_target()
	_check(cam.global_position.is_equal_approx(target.global_position),
		"snap 后应与目标重合，实际 %s" % cam.global_position)

	_finish()


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	if _failures.is_empty():
		print("PASS test_deadzone_follow_camera_2d")
		quit(0)
	else:
		for f in _failures:
			printerr("FAIL: " + f)
		print("FAIL test_deadzone_follow_camera_2d (%d 项)" % _failures.size())
		quit(1)
