## 死区平滑跟随相机（2D 蒸馏示例，非拷贝）
##
## 学习来源（code_library 片段，均为 MIT）：
##   godotengine/godot-demo-projects  3d/truck_town/vehicles/follow_camera.gd  @ b761b4cd5718
##   ToumaKamijou/Yugens-Terrain-Authoring-Toolkit  scripts/camera_controller.gd  @ bc16f8f621d8
##
## 蒸馏掉了什么：
##   - Camera3D / FOV 随速度变化 / 车辆节点路径 / 多机位枚举切换
##   - 原文直接改写 transform 的写法（在 2D 里会破坏 rotation 与缩放）
## 新增了什么：
##   - 死区（deadzone）：目标在框内时相机完全不动，避免微抖
##   - 帧率无关的指数平滑：lerp(goal, 1 - exp(-speed * delta))
##   - 可选的世界边界钳制 + 瞬移对齐 reset_physics_interpolation()
##
## 适配本项目：不依赖 NodePath，target 用 @export 注入；父节点是 Node2D 时自动接管。
## 用法：挂在 Camera2D 上，把 target 指向玩家；调 deadzone / follow_speed 即可。

extends Camera2D

@export var target: Node2D
## 目标可自由移动、相机不跟随的矩形半宽/半高
@export var deadzone: Vector2 = Vector2(48, 32)
## 越大跟得越紧；8 约等于 1/8 秒量级的收敛速度
@export var follow_speed: float = 8.0
## 是否把相机中心限制在世界边界内
@export var limit_to_bounds: bool = false
@export var bounds: Rect2 = Rect2(-10000, -10000, 20000, 20000)


func _ready() -> void:
	if target == null:
		var parent := get_parent()
		if parent is Node2D:
			target = parent as Node2D
	snap_to_target()


func snap_to_target() -> void:
	if target == null:
		return
	global_position = _clamped(target.global_position)
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var goal := global_position
	var offset := target.global_position - global_position
	if absf(offset.x) > deadzone.x:
		goal.x += offset.x - signf(offset.x) * deadzone.x
	if absf(offset.y) > deadzone.y:
		goal.y += offset.y - signf(offset.y) * deadzone.y
	goal = _clamped(goal)
	var weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(goal, weight)


func _clamped(pos: Vector2) -> Vector2:
	if not limit_to_bounds:
		return pos
	return pos.clamp(bounds.position, bounds.end)
