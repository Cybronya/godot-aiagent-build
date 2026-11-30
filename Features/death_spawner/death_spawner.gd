class_name DeathSpawner
extends Node
## 死亡掉落/残骸生成器：宿主（父节点）的 "Health" 死亡时，把配置的场景
## 实例化到宿主位置。只做「死亡事件 → 生成一次场景」，不结算数值、不删除宿主。
##
## 设计取舍（本项目自己的抽象）：
## - 由 death_spawner 自己解析宿主 Health（health_path 或兄弟节点 "Health"），
##   组合场景不需要额外胶水脚本或跨节点 [connection]。
## - spawn_scene_path 是普通 String 导出而不是 PackedScene：配方/测试环境可以
##   只写路径，缺失时给出 warning 而不是让场景加载失败。
## - max_spawns 保证幂等：重复信号（含手动 emit）不会超额生成。
## - 生成物加入 "lego_spawned" 组，组合测试可按世界统计，不影响业务逻辑。

signal spawned(node: Node)

@export var spawn_scene_path := ""
@export var max_spawns := 1
@export var health_path: NodePath      ## 为空：使用父节点下的 "Health"
@export var spawn_parent_path: NodePath ## 为空：生成到父节点下
@export var inherit_position := true
@export var inherit_rotation := true

var spawn_count := 0

var _health: Node


func _ready() -> void:
	if not health_path.is_empty():
		_health = get_node_or_null(health_path)
	elif get_parent() != null:
		_health = get_parent().get_node_or_null("Health")
	if _health == null or not _health.has_signal("died"):
		push_warning("DeathSpawner: 找不到带 died 信号的 Health（health_path 或父节点 \"Health\"），本实例不会生成")
		return
	_health.connect("died", _on_host_died)


func _on_host_died() -> void:
	if spawn_count >= max_spawns:
		return
	if spawn_scene_path.is_empty() or not ResourceLoader.exists(spawn_scene_path):
		push_warning("DeathSpawner: spawn_scene_path 不可用: " + spawn_scene_path)
		return
	var packed := load(spawn_scene_path) as PackedScene
	if packed == null:
		push_warning("DeathSpawner: 不是 PackedScene: " + spawn_scene_path)
		return
	spawn_count += 1
	var node := packed.instantiate()
	node.add_to_group("lego_spawned")
	var host := get_parent()
	var target_parent: Node = host
	if not spawn_parent_path.is_empty():
		target_parent = get_node_or_null(spawn_parent_path)
		if target_parent == null:
			target_parent = host
	target_parent.add_child(node)
	if node is Node2D and host is Node2D:
		if inherit_position:
			(node as Node2D).global_position = (host as Node2D).global_position
		if inherit_rotation:
			(node as Node2D).global_rotation = (host as Node2D).global_rotation
	spawned.emit(node)


func get_spawn_count() -> int:
	return spawn_count
