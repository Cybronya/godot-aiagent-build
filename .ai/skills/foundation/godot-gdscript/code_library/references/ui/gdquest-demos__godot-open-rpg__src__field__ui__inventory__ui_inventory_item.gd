# Source:  https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/field/ui/inventory/ui_inventory_item.gd
# Repo:    gdquest-demos/godot-open-rpg (star 3028) | License: MIT | Collected: 2026-10-26
# Commit:  d59f2f71bc04
## An inventory item, tracking both it's UI representation and underlying data.
## Will be replaced in future iterations of the OpenRPG project.
## Please see UIInventory for additional information.
class_name UIInventoryItem extends TextureRect

var ID: = Inventory.ItemTypes.KEY

var count: = 0:
	set = set_count

@onready var _count_label: = $Count as Label


func set_count(value: int) -> void:
	count = max(value, 0)
	if count == 0:
		queue_free()
	
	elif count > 1:
		_count_label.show()
		_count_label.text = str(count)
	
	else:
		_count_label.hide()
