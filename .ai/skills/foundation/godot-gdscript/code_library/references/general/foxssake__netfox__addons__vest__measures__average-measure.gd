# Source:  https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/addons/vest/measures/average-measure.gd
# Repo:    foxssake/netfox (star 1121) | License: MIT | Collected: 2026-10-29
# Commit:  cf5189d18e98
extends VestMeasure

## Measures the average of a metric.

var _sum: Variant
var _count: int = 0

func _init(p_metric: StringName):
  super(p_metric)

func get_measure_name() -> String:
  return "average"

func get_value() -> Variant:
  return _sum / _count

func ingest(value: Variant) -> void:
  _sum = _sum + value if _count else value
  _count += 1

