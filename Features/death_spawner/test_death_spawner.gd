extends SceneTree
## DeathSpawner 自测：死亡时生成、位置继承、次数上限、路径缺失/无 Health 不崩溃。
##
## 用法：godot --headless --path . -s res://Features/death_spawner/test_death_spawner.gd

const HEALTH_SCENE := "res://Features/health/Health.tscn"
const PICKUP_SCENE := "res://Features/collect_pickup/CollectPickup.tscn"

var _failures: Array[String] = []
var _spawned: Array = []


func _initialize() -> void:
	var packed_health: PackedScene = load(HEALTH_SCENE)
	if packed_health == null:
		_failures.append("无法加载 Health.tscn")
		_report()
		return

	# 1. 正常路径：宿主父节点带 Health，死亡 → 生成一次、位置继承、入组
	var host := _host_with_health(packed_health, "HostA", Vector2(120, 40), 3)
	var spawner := _make_spawner(PICKUP_SCENE)
	host.add_child(spawner)
	spawner.spawned.connect(func(node: Node) -> void: _spawned.append(node))
	await _wait_frames(2)   # 等 _ready 执行完（Health 初始化 + spawner 接线）
	host.get_node("Health").call("take_damage", 3)
	if spawner.get_spawn_count() != 1:
		_failures.append("死亡后应生成 1 次，实际 %d" % spawner.get_spawn_count())
	if _spawned.size() != 1:
		_failures.append("spawned 信号应广播 1 次，实际 %d" % _spawned.size())
	var spawned_node = _spawned[0] if _spawned.size() > 0 else null
	if spawned_node != null:
		if not spawned_node.is_in_group("lego_spawned"):
			_failures.append("生成物应加入 lego_spawned 组")
		if spawned_node is Node2D and (spawned_node as Node2D).global_position != Vector2(120, 40):
			_failures.append("生成物应继承宿主位置，实际 %s" % str((spawned_node as Node2D).global_position))

	# 2. 幂等：手动重复死亡信号不超额生成
	host.get_node("Health").emit_signal("died")
	if spawner.get_spawn_count() != 1:
		_failures.append("max_spawns=1 时重复信号不应再生成，实际 %d" % spawner.get_spawn_count())

	# 3. 场景路径缺失：不生成、不计数、不崩溃
	var host_b := _host_with_health(packed_health, "HostB", Vector2(400, 0), 3)
	var broken := _make_spawner("res://Features/__missing__/Nope.tscn")
	host_b.add_child(broken)
	await _wait_frames(2)
	host_b.get_node("Health").call("take_damage", 3)
	if broken.get_spawn_count() != 0:
		_failures.append("场景不可用时应保持 spawn_count=0，实际 %d" % broken.get_spawn_count())

	# 4. 无 Health 兄弟节点：只警告，不崩溃
	var orphan := Node.new()
	orphan.name = "Orphan"
	root.add_child(orphan)
	var no_health := _make_spawner(PICKUP_SCENE)
	orphan.add_child(no_health)
	orphan.free()
	_report()


func _host_with_health(packed_health: PackedScene, node_name: String, pos: Vector2, max_hp: int) -> Node2D:
	var host := Node2D.new()
	host.name = node_name
	host.position = pos
	var health := packed_health.instantiate()
	health.name = "Health"
	health.set("max_health", max_hp)
	host.add_child(health)
	root.add_child(host)
	return host


func _make_spawner(path: String) -> Node:
	var spawner := Node.new()
	spawner.set_script(load("res://Features/death_spawner/death_spawner.gd"))
	spawner.set("spawn_scene_path", path)
	return spawner


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _report() -> void:
	if _failures.is_empty():
		print("PASS death_spawner: 死亡生成 + 幂等 + 缺失路径容错")
		quit(0)
	else:
		print("FAIL death_spawner: " + " | ".join(_failures))
		quit(1)
