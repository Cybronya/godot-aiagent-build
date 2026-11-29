# Source:  https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/utils/direction.gd
# Repo:    jarneson/godot-ply (star 427) | License: MIT | Collected: 2026-11-29
# Commit:  4457a19e0316
enum { UNKNOWN, LEFT, RIGHT }


static func reverse(dir) -> int:
	match dir:
		LEFT:
			return RIGHT
		RIGHT:
			return LEFT
	return UNKNOWN
