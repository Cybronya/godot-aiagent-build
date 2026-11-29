# Source:  https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/resources/median.gd
# Repo:    jarneson/godot-ply (star 427) | License: MIT | Collected: 2026-11-29
# Commit:  4457a19e0316
static func geometric_median(vertices: Array, iters: int = 5) -> Vector3:
	var start = Vector3.ZERO
	if vertices.size() == 0:
		return start
	for v in vertices:
		start = start + v
	start = start / vertices.size()

	for i in range(iters):
		pass  # TODO: weiszfeld's

	return start
