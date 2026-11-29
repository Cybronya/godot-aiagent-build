# Source:  https://github.com/MrEliptik/godot_experiments/blob/4baec7290110ec2e0241daa3739154d5b14c8b59/2D/polygon_tools/scenes/corridor/corridor.gd
# Repo:    MrEliptik/godot_experiments (star 1034) | License: MIT | Collected: 2026-10-29
# Commit:  4baec7290110
extends StaticBody2D

@onready var path_2d = $Path2D
@onready var polygon_2d = $Polygon2D
@onready var collision_polygon_2d = $CollisionPolygon2D
@onready var border_line = $BorderLine

func _ready():
	
	var points = path_2d.curve.get_baked_points()
	
	collision_polygon_2d.polygon = points
	border_line.points = points
	polygon_2d.polygon = points
