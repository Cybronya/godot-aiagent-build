# Source:  https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/addons/vest/measures/sum-measure.gd
# Repo:    foxssake/netfox (star 1121) | License: MIT | Collected: 2026-10-29
# Commit:  cf5189d18e98
extends VestMeasure

## Measures the sum of a metric.

var _sum: Variant
var _has: bool = false

func _init(p_metric: StringName):
  super(p_metric)

func get_measure_name() -> String:
  return "sum"

func get_value() -> Variant:
  return _sum

func ingest(value: Variant) -> void:
  _sum = _sum + value if _has else value
  _has = true

