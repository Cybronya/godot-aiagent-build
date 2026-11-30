# death_spawner

死亡生成器：宿主父节点的 `Health` 死亡时，按路径实例化一个场景到宿主位置。
典型用途：掉落物、残骸、爆炸特效、召唤小怪。

## 用法

```gdscript
var spawner := preload("res://Features/death_spawner/DeathSpawner.tscn").instantiate()
spawner.spawn_scene_path = "res://Features/collect_pickup/CollectPickup.tscn"
spawner.max_spawns = 1
add_child(spawner)   # 同一父节点下需有 Health
```

## 组合约定

- 自动按兄弟节点 `"Health"` 找死亡来源；非标准名字用 `health_path` 指定。
- 只生成、不删除宿主；宿主消失由订阅 `died` 的组合层决定。
- `spawn_scene_path` 是字符串：场景缺失只警告，不会让宿主加载失败。
- 生成物自动加入 `lego_spawned` 组，联合测试据此按世界统计。

## 验证

```bash
godot --headless --path . -s res://Features/death_spawner/test_death_spawner.gd
```
