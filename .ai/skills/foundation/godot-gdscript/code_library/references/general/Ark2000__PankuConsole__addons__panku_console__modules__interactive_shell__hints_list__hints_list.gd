# Source:  https://github.com/Ark2000/PankuConsole/blob/863324dfb752cc19a0520d759ee2007259b8417f/addons/panku_console/modules/interactive_shell/hints_list/hints_list.gd
# Repo:    Ark2000/PankuConsole (star 1436) | License: MIT | Collected: 2026-10-28
# Commit:  863324dfb752
extends ScrollContainer

const hint_pck = preload("./hint.tscn")

const MAX_HEIGHT = 400

@export var auto_resize := false

@export var container:VBoxContainer

var hints_count = 0

var selected:int = 0:
	set(v):
		if !container: return
		if v < container.get_child_count():
			if selected < container.get_child_count():
				container.get_child(selected).set_highlight(false)
			container.get_child(v).set_highlight(true)
			selected = v

		#follow selected
		var bar = get_v_scroll_bar()
		if bar.visible:
			var a = bar.max_value
			var b = bar.value
			var c = bar.page
			var d = bar.max_value / hints_count
			var l = d * selected
			var r = d * (selected + 1)
			if b > l: b = l
			if b + c < r: b = r - c
			bar.value = b

func set_hints(texts:Array):
	hints_count = texts.size()
	for i in range(texts.size()):
		var h
		if i < container.get_child_count():
			h = container.get_child(i)
			h.show()
		else:
			h = hint_pck.instantiate()
			container.add_child(h)
			h.set_meta("idx", i)
		h.label.text = texts[i]
		h.set_highlight(false)
	if texts.size() < container.get_child_count():
		for i in range(texts.size(), container.get_child_count()):
			container.get_child(i).hide()
	
	if auto_resize:
		await get_tree().process_frame
		custom_minimum_size.y = min(MAX_HEIGHT, container.size.y)
