# damage_aura

周期伤害光环（毒雾、火焰地带、尖刺区域）。按固定 physics 帧间隔，对半径内
`target_group` 组、且带 `Health` 子节点的实体调用 `Health.take_damage`。

## 用法

```gdscript
var aura := preload("res://Features/damage_aura/DamageAura.tscn").instantiate()
aura.damage = 2
aura.radius = 96.0
aura.interval_seconds = 0.5
aura.target_group = "players"
add_child(aura)
aura.ticked.connect(func(tick, victims): print("第 %d 跳，命中 %d" % [tick, victims]))
```

## 组合约定

- 纯距离判定：宿主不需要准备 `CollisionShape2D`，也不受物理层配置影响。
- 伤害入口只有 `Health.take_damage`：无敌门（`i_frames`）与死亡守卫自动生效。
- 间隔在 `_ready` 换算成整数帧（60fps 下 0.5s = 30 帧），headless 断言不需要容差。
- 与 `death_spawner` 组合即「毒雾击杀 → 掉落」；与 `health_bar` 组合无需额外接线。

## 验证

```bash
godot --headless --path . -s res://Features/damage_aura/test_damage_aura.gd
```
