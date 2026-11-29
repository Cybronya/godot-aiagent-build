# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/match/debug/DiagnosticHud.gd
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
extends CanvasLayer

@onready var _fps_label = find_child("FPSLabel")


func _ready():
	hide()


func _unhandled_input(event):
	if event.is_action_pressed("toggle_diagnostic_mode"):
		visible = not visible


func _physics_process(_delta):
	_fps_label.text = (
		"{0} FPS \n".format(["%0.1f" % (Performance.get_monitor(Performance.TIME_FPS))])
		+ str(OS.get_processor_name())
		+ " \n"
		+ str(OS.get_processor_count())
		+ " Threads Used \n"
		+ str(OS.get_static_memory_usage() / int(1000000))
		+ " MBs of Memory Used \n"
		+ str(RenderingServer.get_video_adapter_name())
		+ " "
		+ str(RenderingServer.get_video_adapter_vendor())
		+ " \n"
		+ "Using "
		+ str(OS.get_name())
		+ " Operating System"
	)
