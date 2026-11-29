# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/ui/GdUnitInspectorTreeConstants.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdUnitInspectorTreeConstants
extends RefCounted


# the inspector panel presantation
enum TREE_VIEW_MODE {
	TREE,
	FLAT
}


# The inspector sort modes
enum SORT_MODE {
	UNSORTED,
	NAME_ASCENDING,
	NAME_DESCENDING,
	EXECUTION_TIME
}


enum STATE {
	INITIAL,
	RUNNING,
	SKIPPED,
	SUCCESS,
	WARNING,
	FLAKY,
	FAILED,
	ERROR,
	ABORDED,
}
