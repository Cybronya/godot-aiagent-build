# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/match/hud/unit-menus/AircraftFactoryMenu.gd
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
extends GridContainer

const HelicopterUnit = preload("res://source/match/units/Helicopter.tscn")
const DroneUnit = preload("res://source/match/units/Drone.tscn")

var unit = null

@onready var _helicopter_button = find_child("ProduceHelicopterButton")
@onready var _drone_button = find_child("ProduceDroneButton")


func _ready():
	var helicopter_properties = Constants.Match.Units.DEFAULT_PROPERTIES[
		HelicopterUnit.resource_path
	]
	_helicopter_button.tooltip_text = ("{0} - {1}\n{2} HP, {3} DPS\n{4}: {5}, {6}: {7}".format(
		[
			tr("HELICOPTER"),
			tr("HELICOPTER_DESCRIPTION"),
			helicopter_properties["hp_max"],
			helicopter_properties["attack_damage"] * helicopter_properties["attack_interval"],
			tr("RESOURCE_A"),
			Constants.Match.Units.PRODUCTION_COSTS[HelicopterUnit.resource_path]["resource_a"],
			tr("RESOURCE_B"),
			Constants.Match.Units.PRODUCTION_COSTS[HelicopterUnit.resource_path]["resource_b"]
		]
	))
	_drone_button.tooltip_text = ("{0} - {1}\n{2} HP\n{3}: {4}, {5}: {6}".format(
		[
			tr("DRONE"),
			tr("DRONE_DESCRIPTION"),
			Constants.Match.Units.DEFAULT_PROPERTIES[DroneUnit.resource_path]["hp_max"],
			tr("RESOURCE_A"),
			Constants.Match.Units.PRODUCTION_COSTS[DroneUnit.resource_path]["resource_a"],
			tr("RESOURCE_B"),
			Constants.Match.Units.PRODUCTION_COSTS[DroneUnit.resource_path]["resource_b"]
		]
	))


func _on_produce_helicopter_button_pressed():
	unit.production_queue.produce(HelicopterUnit)


func _on_produce_drone_button_pressed():
	unit.production_queue.produce(DroneUnit)
