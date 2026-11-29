# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/match/hud/unit-menus/VehicleFactoryMenu.gd
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
extends GridContainer

const TankUnit = preload("res://source/match/units/Tank.tscn")

var unit = null

@onready var _tank_button = find_child("ProduceTankButton")


func _ready():
	var tank_properties = Constants.Match.Units.DEFAULT_PROPERTIES[TankUnit.resource_path]
	_tank_button.tooltip_text = ("{0} - {1}\n{2} HP, {3} DPS\n{4}: {5}, {6}: {7}".format(
		[
			tr("TANK"),
			tr("TANK_DESCRIPTION"),
			tank_properties["hp_max"],
			tank_properties["attack_damage"] * tank_properties["attack_interval"],
			tr("RESOURCE_A"),
			Constants.Match.Units.PRODUCTION_COSTS[TankUnit.resource_path]["resource_a"],
			tr("RESOURCE_B"),
			Constants.Match.Units.PRODUCTION_COSTS[TankUnit.resource_path]["resource_b"]
		]
	))


func _on_produce_tank_button_pressed():
	unit.production_queue.produce(TankUnit)
