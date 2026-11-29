# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/UI/Nodes/NotificationLabel.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
class_name NotificationLabel
extends Label


func _ready() -> void:
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position", Vector2(position.x, position.y - 100), 1)
	tw.tween_property(self, "modulate", Color(modulate.r, modulate.g, modulate.b, 0), 1)
	tw.finished.connect(_on_tween_finished)


func _on_tween_finished() -> void:
	queue_free()
