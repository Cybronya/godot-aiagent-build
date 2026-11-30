extends SceneTree
## LEGO 联合测试环境：一个 headless 进程里同时加载多个组合世界。
##
## 每个世界放到独立的世界根节点（x 偏移 800*index），互不干扰；
## 组合场景 + 测试夹具（entity/point/scene）+ 按帧动作 + 最小成功判定
## （方法 / 属性 / 信号次数 / 节点存在 / 组计数）。
##
## 用法：
##   godot --headless --path . -s res://Tests/lego/lego_world.gd \
##       -- --manifest res://Scenes/lego/lego_manifest.json
## 全部世界通过输出 PASS 并退出 0；任一失败输出 FAIL 并退出 1。

const DEFAULT_MANIFEST := "res://Scenes/lego/lego_manifest.json"
const HEALTH_SCENE := "res://Features/health/Health.tscn"

var _worlds: Array = []


func _initialize() -> void:
	var manifest_path := DEFAULT_MANIFEST
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--manifest" and i + 1 < args.size():
			manifest_path = args[i + 1]
	var text := FileAccess.get_file_as_string(manifest_path) if FileAccess.file_exists(manifest_path) else ""
	var data = JSON.parse_string(text) if not text.is_empty() else null
	if typeof(data) != TYPE_DICTIONARY or not data.has("worlds"):
		print("FAIL lego: manifest 不可读或格式非法: %s" % manifest_path)
		quit(1)
		return
	_run(data["worlds"])


func _run(defs: Array) -> void:
	var total_frames := 0
	for index in defs.size():
		var world := _build_world(defs[index], index)
		world["end_frame"] = int(defs[index].get("frames", 40))
		world["done"] = false
		_worlds.append(world)
		total_frames = maxi(total_frames, int(world["end_frame"]))
	# 节点 _ready 在首帧才执行：先等两帧让 Health 初始化、DeathSpawner 接线，
	# 再开始执行配方里的 0 帧动作，否则动作会被 _ready 覆盖。
	await physics_frame
	await physics_frame
	for frame in range(total_frames):
		for world in _worlds:
			if not world["done"]:
				_run_actions(world, frame)
		await physics_frame
		for world in _worlds:
			if not world["done"] and frame + 1 >= int(world["end_frame"]):
				world["done"] = true
				(world["holder"] as Node).process_mode = Node.PROCESS_MODE_DISABLED

	var passed := 0
	for world in _worlds:
		var problems := _check_world(world)
		var checks := (world["checks"] as Array).size()
		if problems.is_empty():
			passed += 1
			print("PASS lego/%s (%d checks)" % [world["id"], checks])
		else:
			print("FAIL lego/%s :: %s" % [world["id"], " | ".join(problems)])
	print("LEGO SUMMARY: %d/%d worlds passed" % [passed, _worlds.size()])
	quit(0 if passed == _worlds.size() else 1)


func _build_world(spec: Dictionary, index: int) -> Dictionary:
	var world := {
		"id": str(spec.get("id", "world_%d" % index)),
		"checks": spec.get("checks", []),
		"actions": spec.get("actions", []),
		"signals": {},
		"last_args": {},
		"runtime_errors": [],
	}
	var holder := Node2D.new()
	holder.name = "World_" + str(world["id"])
	holder.position = Vector2(800.0 * index, 0.0)
	root.add_child(holder)
	world["holder"] = holder

	var packed: PackedScene = load(str(spec.get("scene", "")))
	if packed == null:
		world["load_error"] = "无法加载 " + str(spec.get("scene", ""))
		return world
	var scene_root := packed.instantiate()
	holder.add_child(scene_root)
	world["scene_root"] = scene_root

	for fixture in spec.get("fixtures", []):
		holder.add_child(_make_fixture(fixture))

	for check in world["checks"]:
		if str(check.get("type", "")) == "signal":
			_watch_signal(world, str(check.get("target", "")), str(check.get("signal", "")))
	return world


func _watch_signal(world: Dictionary, target: String, signal_name: String) -> void:
	var node := _resolve(world, target)
	if node == null or not node.has_signal(signal_name):
		(world["runtime_errors"] as Array).append("无法监听信号 %s:%s" % [target, signal_name])
		return
	var counts: Dictionary = world["signals"]
	var last_args: Dictionary = world["last_args"]
	var key := "%s:%s" % [target, signal_name]
	var callback := func(a = null, b = null, c = null) -> void:
		counts[key] = int(counts.get(key, 0)) + 1
		last_args[key] = [a, b, c]
	node.connect(signal_name, callback)


func _make_fixture(spec: Dictionary) -> Node:
	var kind := str(spec.get("type", "point"))
	var node: Node
	match kind:
		"entity":
			var body := CharacterBody2D.new()
			body.collision_layer = 1
			body.collision_mask = 0
			var shape := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = Vector2(24, 24)
			shape.shape = rect
			body.add_child(shape)
			node = body
		"scene":
			var packed: PackedScene = load(str(spec.get("scene", "")))
			node = packed.instantiate() if packed != null else Node2D.new()
		_:
			node = Node2D.new()
	node.name = str(spec.get("node", "Fixture"))
	if node is Node2D:
		var pos: Array = spec.get("position", [0, 0])
		(node as Node2D).position = Vector2(float(pos[0]), float(pos[1]))
	var group := str(spec.get("group", ""))
	if not group.is_empty():
		node.add_to_group(group)
	if spec.has("health"):
		var health_spec: Dictionary = spec["health"]
		var health_scene: PackedScene = load(HEALTH_SCENE)
		if health_scene == null:
			return node
		var health := health_scene.instantiate()
		health.name = "Health"
		health.set("max_health", int(health_spec.get("max_health", 5)))
		node.add_child(health)
	return node


func _run_actions(world: Dictionary, frame: int) -> void:
	for action in world["actions"]:
		if int(action.get("frame", -1)) != frame:
			continue
		var node := _resolve(world, str(action.get("target", "")))
		match str(action.get("type", "")):
			"damage":
				if node != null and node.has_method("take_damage"):
					node.take_damage(int(action.get("amount", 1)))
				else:
					(world["runtime_errors"] as Array).append("damage 目标不可用: %s" % action.get("target", ""))
			"heal":
				if node != null and node.has_method("heal"):
					node.heal(int(action.get("amount", 1)))
				else:
					(world["runtime_errors"] as Array).append("heal 目标不可用: %s" % action.get("target", ""))
			"call":
				if node != null and node.has_method(str(action.get("method", ""))):
					node.call(str(action.get("method", "")))
				else:
					(world["runtime_errors"] as Array).append("call 目标不可用: %s" % action.get("target", ""))


func _check_world(world: Dictionary) -> Array:
	var problems: Array = []
	if world.has("load_error"):
		problems.append(str(world["load_error"]))
	for error in world["runtime_errors"]:
		problems.append(str(error))
	var holder: Node = world["holder"]
	for check in world["checks"]:
		var kind := str(check.get("type", ""))
		var target := str(check.get("target", ""))
		var node := _resolve(world, target)
		match kind:
			"exists":
				var exists := node != null
				if exists != bool(check.get("equals", true)):
					problems.append("%s 存在性应为 %s" % [target, check.get("equals", true)])
			"method":
				if node == null or not node.has_method(str(check.get("method", ""))):
					problems.append("%s.%s 不可用" % [target, check.get("method", "")])
					continue
				var got = node.call(str(check.get("method", "")))
				if not _same(got, check.get("equals"), float(check.get("tolerance", 0.000001))):
					problems.append("%s.%s=%s，期望 %s" % [target, check.get("method", ""), str(got), str(check.get("equals"))])
			"prop":
				if node == null:
					problems.append("%s 不存在（prop %s）" % [target, check.get("prop", "")])
					continue
				var value = node.get(str(check.get("prop", "")))
				if not _same(value, check.get("equals"), float(check.get("tolerance", 0.000001))):
					problems.append("%s.%s=%s，期望 %s" % [target, check.get("prop", ""), str(value), str(check.get("equals"))])
			"signal":
				var key := "%s:%s" % [target, str(check.get("signal", ""))]
				var count := int((world["signals"] as Dictionary).get(key, 0))
				if count != int(check.get("count", 1)):
					problems.append("信号 %s 次数 %d，期望 %d" % [key, count, int(check.get("count", 1))])
			"group":
				var group_name := str(check.get("group", ""))
				var expected := int(check.get("count", 1))
				var actual := 0
				for grouped in get_nodes_in_group(group_name):
					if grouped == holder or holder.is_ancestor_of(grouped):
						actual += 1
				if actual != expected:
					problems.append("组 %s 计数 %d，期望 %d" % [group_name, actual, expected])
			_:
				problems.append("未知检查类型: " + kind)
	return problems


## 组合场景的根是 holder 的子节点；检查/动作/信号先找夹具，再找场景内部节点。
func _resolve(world: Dictionary, path: String) -> Node:
	var holder: Node = world["holder"]
	var node := holder.get_node_or_null(path)
	if node == null and world.has("scene_root"):
		node = (world["scene_root"] as Node).get_node_or_null(path)
	return node


func _same(got, expected, tolerance: float) -> bool:
	if typeof(expected) == TYPE_NIL:
		return false
	if (typeof(got) == TYPE_FLOAT or typeof(expected) == TYPE_FLOAT) \
			and typeof(got) in [TYPE_INT, TYPE_FLOAT] \
			and typeof(expected) in [TYPE_INT, TYPE_FLOAT]:
		return absf(float(got) - float(expected)) <= maxf(tolerance, 0.000001)
	return got == expected
