# Source:  https://github.com/Bonkahe/SunshineClouds2/blob/a73a80b08fb37b255f8f10d49debd71e5541bd70/addons/SunshineClouds2/SunshineCloudEffector.gd
# Repo:    Bonkahe/SunshineClouds2 (star 643) | License: MIT | Collected: 2026-11-29
# Commit:  a73a80b08fb3
@tool
extends Node3D
class_name SunshineCloudsEffector

@export_range(0.01, 100000.0) var Radius : float = 1000.0
@export_range(-100.0, 100.0) var Power : float = 5.0
