extends SceneTree

## NodePool 蒸馏示例的 headless 验证。
## 用法：godot --headless --path . -s res://.ai/skills/foundation/godot-gdscript/examples/util/test_node_pool.gd
## 全部通过输出 PASS 并退出 0；任一失败输出 FAIL 并退出 1。

const PoolScript := preload("res://.ai/skills/foundation/godot-gdscript/examples/util/node_pool.gd")

var _failures: PackedStringArray = []


func _initialize() -> void:
	var tpl := PackedScene.new()
	var probe := Node2D.new()
	probe.name = "Probe"
	var err := tpl.pack(probe)
	if err != OK:
		_failures.append("模板打包失败: %d" % err)

	# ---- 1. 预热 ----
	var pool: Node = PoolScript.new()
	pool.template = tpl
	pool.prewarm_count = 3
	pool.max_size = 3
	root.add_child(pool)
	await process_frame
	_check(pool.instance_count() == 3, "预热后应有 3 个实例，实际 %d" % pool.instance_count())
	_check(pool.active_count() == 0, "预热后活跃数应为 0")

	# ---- 2. acquire 激活 ----
	var a: Node = pool.acquire()
	_check(a != null, "acquire 不应返回 null")
	_check(a.is_inside_tree(), "借出的实例应在场景树中")
	_check(a.process_mode == Node.PROCESS_MODE_INHERIT, "借出实例应恢复 INHERIT")
	_check((a as CanvasItem).visible, "借出实例应可见")
	_check(pool.active_count() == 1, "活跃数应为 1")
	_check(pool.instance_count() == 3, "借出不应新建实例")

	# ---- 3. release 回收 ----
	pool.release(a)
	_check(pool.active_count() == 0, "归还应把活跃数降回 0")
	_check(not (a as CanvasItem).visible, "归还实例应隐藏")
	_check(a.process_mode == Node.PROCESS_MODE_DISABLED, "归还实例应禁用处理")
	_check(pool.instance_count() == 3, "归还不应销毁实例")

	# ---- 4. 复用同一实例 ----
	var b: Node = pool.acquire()
	_check(b == a, "应先复用刚归还的实例（LIFO）")
	_check((b as CanvasItem).visible, "复用实例应重新可见")

	# ---- 5. 重复归还被忽略 ----
	var before: int = pool.instance_count()
	pool.release(b)
	pool.release(b)
	_check(pool.instance_count() == before, "重复归还不应改变实例数")

	# ---- 6. 达上限回收最旧实例 ----
	var first: Node = pool.acquire()
	pool.acquire()
	pool.acquire()
	_check(pool.active_count() == 3, "应填满 3 个活跃实例")
	var recycled: Node = pool.acquire()
	_check(recycled == first, "回收模式应把最旧实例重新借出")
	_check(pool.active_count() == 3, "回收模式下活跃数应保持 3")
	_check(pool.instance_count() == 3, "回收模式下实例总数不应增长")

	# ---- 7. 不允许回收时返回 null ----
	var strict: Node = PoolScript.new()
	strict.template = tpl
	strict.prewarm_count = 1
	strict.max_size = 1
	strict.recycle_oldest = false
	root.add_child(strict)
	await process_frame
	strict.acquire()
	_check(strict.acquire() == null, "max_size 用尽且不允许回收时应返回 null")

	_finish()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	if _failures.is_empty():
		print("PASS test_node_pool")
		quit(0)
	else:
		for f in _failures:
			printerr("FAIL: " + f)
		print("FAIL test_node_pool (%d 项)" % _failures.size())
		quit(1)
