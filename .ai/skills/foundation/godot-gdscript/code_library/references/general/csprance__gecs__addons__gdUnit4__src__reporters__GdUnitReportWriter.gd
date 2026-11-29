# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/reporters/GdUnitReportWriter.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdUnitReportWriter
extends RefCounted


func write(_report_path: String, _report: GdUnitReportSummary) -> String:
	assert(false, "'write' is not implemented!")
	return ""


func output_format() -> String:
	assert(false, "'output_format' is not implemented!")
	return ""
