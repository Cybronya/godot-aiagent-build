# Source:  https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/combat/ui/battler_entry/ui_battler_entry.gd
# Repo:    gdquest-demos/godot-open-rpg (star 3028) | License: MIT | Collected: 2026-10-26
# Commit:  d59f2f71bc04
## An entry in the [UIPlayerBattlerList] for one of the player's [Battler]s.
class_name UIBattlerEntry extends TextureRect

## Setup the entry UI values and connect to different changes in [BattlerStats] that the UI will
## measure.
var battler: Battler:
	set(value):
		battler = value
		
		if not is_inside_tree():
			await ready
		
		_energy.setup(battler.stats.max_energy, battler.stats.energy)
		_life.setup(battler.name, battler.stats.max_health, battler.stats.health)
		
		battler.stats.energy_changed.connect(
			func _on_battler_energy_changed(): _energy.value = battler.stats.energy)
		battler.stats.health_changed.connect(
			func _on_battler_health_changed(): _life.target_value = battler.stats.health)

@onready var _energy: = $VBoxContainer/CenterContainer/EnergyBar as UIBattlerEnergyBar
@onready var _life: = $VBoxContainer/LifeBar as UIBattlerLifeBar


func _ready() -> void:
	CombatEvents.player_battler_selected.connect(
		func _on_player_battler_selected(selected: Battler) -> void:
			_life.is_highlighted = battler == selected
	)
