# Source:  https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/field/ui/dialogue_window.gd
# Repo:    gdquest-demos/godot-open-rpg (star 3028) | License: MIT | Collected: 2026-10-26
# Commit:  d59f2f71bc04
extends DialogicNode_StyleLayer


func _ready():
	super._ready()
	
	Dialogic.timeline_started.connect(func(): show())
	Dialogic.timeline_ended.connect(func(): hide())
	hide()
