## 通用节点对象池（蒸馏示例，非拷贝）
##
## 学习来源（code_library 片段，均为 MIT）：
##   foxssake/netfox  examples/multiplayer-fps/scripts/node-pool.gd  @ cf5189d18e98
##   nathanhoad/godot_sound_manager  addons/sound_manager/abstract_audio_player_pool.gd  @ 1c041582db80
##
## 蒸馏掉了什么：
##   - netfox 的 duplicate_flag 魔法数字（15）与 spawn_root 父子关系假设
##   - sound_manager 的 AudioStreamPlayer / bus 猜测逻辑
##   - 两者的“只借不还”或“只还不管上限”策略
## 新增了什么：
##   - release() 归还语义（隐藏 + PROCESS_MODE_DISABLED，不释放内存）
##   - prewarm / max_size / 池耗尽时的可配置策略
##   - 创建与复用信号，便于接 Orchestration 或埋点
##
## 适配本项目：不挂 autoload、不依赖任何 NodePath；模板用 @export 注入。
## 用法：
##   var pool := preload("res://.ai/skills/foundation/godot-gdscript/examples/util/node_pool.gd").new()
##   pool.template = preload("res://Scenes/Projectile.tscn")
##   add_child(pool)
##   var p := pool.acquire()
##   pool.release(p)

extends Node

signal instance_created(node: Node)
signal instance_reused(node: Node)

@export var template: PackedScene
## 进入场景时预先实例化的数量
@export var prewarm_count: int = 8
## 池中实例总数上限（含活跃与空闲）
@export var max_size: int = 64
## 达到上限后：true = 回收最旧的活跃实例，false = acquire() 返回 null
@export var recycle_oldest: bool = true

var _free: Array[Node] = []
var _active: Array[Node] = []


func _ready() -> void:
	prewarm()


func prewarm() -> void:
	if template == null:
		return
	while _free.size() + _active.size() < prewarm_count:
		var node := _instantiate()
		if node == null:
			return
		_free.append(node)


## 借出一个实例；池为空时新建，达上限时按 recycle_oldest 决定回收或返回 null。
func acquire() -> Node:
	var node: Node = null
	if not _free.is_empty():
		node = _free.pop_back()
	elif _free.size() + _active.size() < max_size:
		node = _instantiate()
	elif recycle_oldest and not _active.is_empty():
		node = _active.pop_front()
	else:
		return null

	if node == null:
		return null
	if node.get_parent() != self:
		add_child(node)
	_activate(node)
	_active.append(node)
	instance_reused.emit(node)
	return node


## 归还实例；重复归还或已失效的实例会被忽略。
func release(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	var index := _active.find(node)
	if index == -1:
		return
	_active.remove_at(index)
	_deactivate(node)
	_free.append(node)


func release_all() -> void:
	while not _active.is_empty():
		release(_active[_active.size() - 1])


func instance_count() -> int:
	return _free.size() + _active.size()


func active_count() -> int:
	return _active.size()


func _instantiate() -> Node:
	if template == null:
		push_warning("NodePool: template 未设置，无法创建实例")
		return null
	var node := template.instantiate()
	if node == null:
		return null
	add_child(node)
	_deactivate(node)
	instance_created.emit(node)
	return node


func _activate(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_INHERIT
	if node is CanvasItem:
		(node as CanvasItem).visible = true
	if node.has_method("on_pool_acquire"):
		node.call("on_pool_acquire")


func _deactivate(node: Node) -> void:
	if node.has_method("on_pool_release"):
		node.call("on_pool_release")
	if node is CanvasItem:
		(node as CanvasItem).visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
