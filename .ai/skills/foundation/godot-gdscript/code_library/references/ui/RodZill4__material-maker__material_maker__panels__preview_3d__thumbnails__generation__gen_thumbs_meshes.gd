# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/preview_3d/thumbnails/generation/gen_thumbs_meshes.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends Node3D


@export var thumb_size := 32
@export var show_names := true


func _ready() -> void:
	await get_tree().process_frame

	var objects := $Objects
	var material: Material = preload("res://material_maker/panels/preview_3d/thumbnails/generation/thumbnail_mesh.material")
	var viewport: SubViewport = $ThumbnailGeneration
	var name_label := $ThumbnailGeneration/VBoxContainer/CenterContainer/Name

	viewport.size = Vector2(thumb_size, thumb_size)
	name_label.visible = show_names

	for c in objects.get_children():
		objects.remove_child(c)
		viewport.add_child(c)
		c.show()
		name_label.text = "%s" % c.name
		var use_default_material: bool = (c.material_override == null)
		if use_default_material:
			c.material_override = material

		await get_tree().process_frame # render

		viewport.get_texture().get_data().save_png("res://material_maker/panels/preview_3d/thumbnails/meshes/%s.png" % c.name)
		print("Generated %s.png" % c.name)

		viewport.remove_child(c)
		c.queue_free()

	get_tree().quit()
