# Source:  https://github.com/KoBeWi/Godot-Universal-Mod-Manager/blob/80a2590d11f56d9b5d91f7a9f827b360fdeb640c/Examples/Lumencraft/CrimsonScout/mod.gd
# Repo:    KoBeWi/Godot-Universal-Mod-Manager (star 190) | License: MIT | Collected: 2026-11-29
# Commit:  80a2590d11f5
extends "GUMM_mod.gd"

func _initialize(scene_tree):
    var dir = Directory.new()
    dir.open(get_full_path("mod://Textures")) # Textures folder relative to the mod.
    dir.list_dir_begin(true, true)

    var file = dir.get_next()
    while file:
        # Iterate mod files and replace the game ones.
        var texture = load_texture("mod://Textures/".plus_file(file))
        replace_resource_at("res://Nodes/Player/Animations".plus_file(file), texture)
        file = dir.get_next()
    
    replace_resource_at("res://SFX/Player/Male taking damage_01.wav", load_ogg("mod://Sounds/TakingDamage1.ogg"))
    replace_resource_at("res://SFX/Player/Male taking damage_02.wav", load_mp3("mod://Sounds/TakingDamage2.mp3"))
    replace_resource_at("res://SFX/Player/Male taking damage_03.wav", load_ogg("mod://Sounds/TakingDamage3.ogg"))