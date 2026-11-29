# Source:  https://github.com/SirRamEsq/SmartShape2D/blob/9617190250d017529519ef3a6af279ea96a42efd/addons/diagnosticlist/Diagnostic.gd
# Repo:    SirRamEsq/SmartShape2D (star 1761) | License: MIT | Collected: 2026-10-29
# Commit:  9617190250d0
extends RefCounted
class_name DiagnosticList_Diagnostic


class Pack extends RefCounted:
    var res_uri: StringName
    var diagnostics: Array[DiagnosticList_Diagnostic]


enum Severity {
    Error,
    Warning,
    Info,
    Hint,
}


## Represents the file path as res:// path
@export var res_uri: StringName
@export var line_start: int  # zero-based
@export var column_start: int  # zero-based
@export var severity: Severity
@export var message: String

var _filename: StringName


## Returns the filename, i.e. the last component of the path including the extension.
func get_filename() -> StringName:
    if _filename.is_empty():
        _filename = StringName(res_uri.get_file())
    return _filename
