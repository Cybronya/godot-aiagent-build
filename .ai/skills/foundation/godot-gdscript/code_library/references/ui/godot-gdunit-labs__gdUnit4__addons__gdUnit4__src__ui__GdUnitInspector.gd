# Source:  https://github.com/godot-gdunit-labs/gdUnit4/blob/e031bd41368135246d1e9bedb4e9556d39cc026f/addons/gdUnit4/src/ui/GdUnitInspector.gd
# Repo:    godot-gdunit-labs/gdUnit4 (star 1283) | License: MIT | Collected: 2026-10-29
# Commit:  e031bd413681
@tool
class_name GdUnitInspecor
extends Control


func _ready() -> void:
	@warning_ignore("return_value_discarded")
	GdUnitSignals.instance().gdunit_event.connect(
		func(event: GdUnitEvent) -> void:
			if event.type() != GdUnitEvent.SESSION_START:
				return

			var control: Control = get_parent_control()
			# if the tab is floating we dont need to set as current
			if control is TabContainer:
				var tab_container: TabContainer = control
				for tab_index in tab_container.get_tab_count():
					if tab_container.get_tab_title(tab_index) == "GdUnit":
						tab_container.set_current_tab(tab_index)
	)

	# Register for editor theme updates
	add_child(GdUnitEditorColorTheme.new(), true, Node.INTERNAL_MODE_BACK)
	# Add command handler
	add_child(GdUnitCommandHandler.instance(), true, Node.INTERNAL_MODE_BACK)
