# Source:  https://github.com/nathanhoad/godot_dialogue_manager/blob/ebfc3f0cb6e146f8b27c76be288157fcde0f0ffc/addons/dialogue_manager/compiler/compiler_result.gd
# Repo:    nathanhoad/godot_dialogue_manager (star 3946) | License: MIT | Collected: 2026-10-26
# Commit:  ebfc3f0cb6e1
## The result of using the [DMCompiler] to compile some dialogue.
class_name DMCompilerResult extends RefCounted


## Any paths that were imported into the compiled dialogue file.
var imported_paths: PackedStringArray = []

## Any "using" directives.
var using_states: PackedStringArray = []

## All cues in the file and the line they point to.
var cues: Dictionary = {}

## The first cue in the file.
var first_cue: String = ""

## All character names.
var character_names: PackedStringArray = []

## Any compilation errors.
var errors: Array[DMError] = []

## A map of all compiled lines.
var lines: Dictionary = {}
