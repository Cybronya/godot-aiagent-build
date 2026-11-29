# Source:  https://github.com/Deep-Fold/PixelPlanets/blob/8ec6ee305527946ae415f4e7875587c974add273/addons/gdgifexporter/little_endian.gd
# Repo:    Deep-Fold/PixelPlanets (star 1403) | License: MIT | Collected: 2026-10-28
# Commit:  8ec6ee305527
extends RefCounted


func int_to_2bytes(value: int) -> PackedByteArray:
	return PackedByteArray([value & 255, (value >> 8) & 255])
