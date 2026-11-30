class_name DamageAura
extends Node2D
## 周期伤害光环（毒雾/火焰地带）：按固定 physics 帧间隔，对半径内
## 指定组的实体做一次真实伤害（目标需带 "Health" 子节点）。
##
## 设计取舍（本项目自己的抽象，不移植任何外部工程结构）：
## - 用「整数帧间隔」而不是秒计时：headless 下完全确定，测试不需要容差。
##   interval_seconds 只在 _ready 时换算一次，运行时不再读 delta。
## - 不做物理查询（Area2D/CollisionShape），按组 + 距离判定：
##   组合时不需要宿主提供碰撞形状，也不受物理层配置影响。
## - 只调用 Health.take_damage（本项目伤害唯一入口），不写目标任何属性，
##   死亡守卫 / 无敌门自然生效。
## - 命中目标计数由 ticked 信号上报，供组合层或测试观测。

signal ticked(tick: int, victims: int)

@export var damage := 1
@export var radius := 64.0
@export var interval_seconds := 0.5
@export var target_group := "players"
@export var max_targets := 0          ## 0 = 范围内全部目标

var tick_count := 0

var _interval_frames := 1
var _frame := 0


func _ready() -> void:
	var ticks := maxf(Engine.physics_ticks_per_second, 1.0)
	_interval_frames = maxi(1, int(round(interval_seconds * ticks)))


func _physics_process(_delta: float) -> void:
	_frame += 1
	if _frame % _interval_frames == 0:
		tick()


## 立即结算一次（不重置帧计数）；组合层可手动触发。
func tick() -> int:
	var victims := 0
	for node in get_tree().get_nodes_in_group(target_group):
		if node == self or not (node is Node2D):
			continue
		if global_position.distance_to((node as Node2D).global_position) > radius:
			continue
		var health := node.get_node_or_null("Health")
		if health == null or not health.has_method("take_damage"):
			continue
		health.take_damage(damage)
		victims += 1
		if max_targets > 0 and victims >= max_targets:
			break
	tick_count += 1
	ticked.emit(tick_count, victims)
	return victims


func get_tick_count() -> int:
	return tick_count
