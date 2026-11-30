extends SceneTree
## DamageAura 自测：帧间隔结算、半径内伤害、半径外/组外豁免、死亡守卫、
## 命中计数与信号上报。
##
## 用法：godot --headless --path . -s res://Features/damage_aura/test_damage_aura.gd

const HEALTH_SCENE := "res://Features/health/Health.tscn"

var _failures: Array[String] = []
var _last_victims := -1


func _initialize() -> void:
	var packed_health: PackedScene = load(HEALTH_SCENE)
	if packed_health == null:
		_failures.append("无法加载 Health.tscn")
		_report()
		return
	var aura = load("res://Features/damage_aura/DamageAura.tscn").instantiate()
	aura.damage = 2
	aura.radius = 64.0
	aura.interval_seconds = 0.1          # 60fps → 6 physics 帧
	aura.target_group = "players"
	root.add_child(aura)
	aura.ticked.connect(func(_tick: int, victims: int) -> void: _last_victims = victims)

	var near := _player(packed_health, "Near", Vector2(30, 0), true)
	var far := _player(packed_health, "Far", Vector2(200, 0), true)
	var outsider := _player(packed_health, "Outsider", Vector2(0, 0), false)

	await _wait_frames(20)               # 6/12/18 帧共结算 3 次
	if aura.get_tick_count() != 3:
		_failures.append("20 帧内应结算 3 次，实际 %d" % aura.get_tick_count())
	if _last_victims != 1:
		_failures.append("单次命中数应为 1（半径外/组外不计），实际 %d" % _last_victims)
	_expect_health(near, 4, "半径内目标")
	_expect_health(far, 10, "半径外目标")
	_expect_health(outsider, 10, "组外目标")

	# 死亡守卫：已死亡目标继续被扫到也不改变生命值，且不崩溃
	var near_health: Node = near.get_node("Health")
	near_health.call("take_damage", 100)
	await _wait_frames(6)
	if int(near_health.call("get_current_health")) != 0:
		_failures.append("死亡目标生命值应保持 0，实际 %d" % int(near_health.call("get_current_health")))
	if aura.get_tick_count() != 4:
		_failures.append("6 帧后应再结算 1 次，实际 %d" % aura.get_tick_count())

	# 手动 tick：不重置帧计数，立即生效
	var far_health: Node = far.get_node("Health")
	var before := int(far_health.call("get_current_health"))
	aura.tick()
	if int(far_health.call("get_current_health")) != before:
		_failures.append("手动 tick 不应命中半径外目标")
	_report()


func _player(packed_health: PackedScene, node_name: String, pos: Vector2, in_group: bool) -> Node2D:
	var player := Node2D.new()
	player.name = node_name
	player.position = pos
	if in_group:
		player.add_to_group("players")
	var health := packed_health.instantiate()
	health.name = "Health"
	health.set("max_health", 10)
	player.add_child(health)
	root.add_child(player)
	return player


func _expect_health(player: Node2D, expected: int, label: String) -> void:
	var health: Node = player.get_node("Health")
	var got := int(health.call("get_current_health"))
	if got != expected:
		_failures.append("%s 生命值应为 %d，实际 %d" % [label, expected, got])


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _report() -> void:
	if _failures.is_empty():
		print("PASS damage_aura: 帧结算 + 半径/组过滤 + 死亡守卫")
		quit(0)
	else:
		print("FAIL damage_aura: " + " | ".join(_failures))
		quit(1)
