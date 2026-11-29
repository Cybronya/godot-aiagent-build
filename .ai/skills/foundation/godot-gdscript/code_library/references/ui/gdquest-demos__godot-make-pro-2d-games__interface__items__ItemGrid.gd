# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/interface/items/ItemGrid.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends GridContainer

func initialize():
	update_focus_neighbours()
	get_child(0).grab_focus()

func update_focus_neighbours(ignore=null):
	var buttons_to_update = get_children()
	# There's a bug with the Node.tree_exited signal so the button is still in the tree
	if ignore:
		buttons_to_update.remove(ignore.get_index())
	var count = buttons_to_update.size()
	var index = 0
	for button in buttons_to_update:
		var index_previous = index - 1
		var index_next = (index + 1) % count
		var button_previous = button.get_path_to(buttons_to_update[index_previous])
		var button_next = button.get_path_to(buttons_to_update[index_next])
		button.focus_neighbour_left = button_previous
		button.focus_neighbour_right = button_next
		button.focus_neighbour_top = button_previous
		button.focus_neighbour_bottom = button_next
		button.focus_previous = button_previous
		button.focus_next = button_next
		index += 1
