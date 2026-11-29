# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/addons/aimg_io/editor_plugin.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
@tool
extends EditorPlugin

var apng_importer


func _enter_tree():
	apng_importer = AImgIOAPNGImportPlugin.new()
	add_import_plugin(apng_importer)


func _exit_tree():
	remove_import_plugin(apng_importer)
	apng_importer = null
