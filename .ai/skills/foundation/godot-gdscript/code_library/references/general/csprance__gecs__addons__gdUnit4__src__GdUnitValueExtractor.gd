# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/GdUnitValueExtractor.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## This is the base interface for value extraction
class_name GdUnitValueExtractor
extends RefCounted


## Extracts a value by given implementation
func extract_value(value :Variant) -> Variant:
	push_error("Uninplemented func 'extract_value'")
	return value
