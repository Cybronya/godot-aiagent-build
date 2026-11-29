# Source:  https://github.com/SirRamEsq/SmartShape2D/blob/9617190250d017529519ef3a6af279ea96a42efd/addons/rmsmartshape/actions/action_split_curve.gd
# Repo:    SirRamEsq/SmartShape2D (star 1761) | License: MIT | Collected: 2026-10-29
# Commit:  9617190250d0
extends SS2D_ActionAddPoint
class_name SS2D_ActionSplitCurve

func _init(shape: SS2D_Shape, idx: int, gpoint: Vector2, xform: Transform2D, commit_update: bool = true) -> void:
	super._init(shape, xform.affine_inverse() * gpoint, idx, commit_update)


func get_name() -> String:
	return "Split Curve at (%d, %d)" % [_position.x, _position.y]
