# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/core/hooks/GdUnitHtmlReporterTestSessionHook.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdUnitHtmlReporterTestSessionHook
extends GdUnitBaseReporterTestSessionHook

const GdUnitTools := preload("res://addons/gdUnit4/src/core/GdUnitTools.gd")


func _init() -> void:
	super(GdUnitHtmlReportWriter.new(), "GdUnitHtmlTestReporter", "The Html test reporting hook.", GdUnitTools.richtext_normalize)
	set_meta("SYSTEM_HOOK", true)
