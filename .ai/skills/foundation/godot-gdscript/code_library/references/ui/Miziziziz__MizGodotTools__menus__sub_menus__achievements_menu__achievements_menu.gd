# Source:  https://github.com/Miziziziz/MizGodotTools/blob/cb548f9035a3/menus/sub_menus/achievements_menu/achievements_menu.gd
# Repo:    Miziziziz/MizGodotTools (star 987) | License: MIT | Collected: 2026-10-29
# Commit:  cb548f9035a3
extends SubMenu


@onready var achievements_container = %AchievementsContainer
const SINGLE_ACHIEVEMENT_DISPLAY = preload("res://menus/sub_menus/achievements_menu/single_achievement_display.tscn")

func _ready() -> void:
	for c in achievements_container.get_children():
		c.queue_free()
	for ach_id in AchievementsManager.ACHIEVEMENTS:
		var ach_display = SINGLE_ACHIEVEMENT_DISPLAY.instantiate()
		achievements_container.add_child(ach_display)
		ach_display.load_achievement_id(ach_id)
	
	# for testing
	#AchievementsManager.set_achievement_completed("test_achievement_1")
	#AchievementsManager.set_achievement_completed("test_achievement_2")
	#AchievementsManager.set_achievement_completed("test_achievement_3")
