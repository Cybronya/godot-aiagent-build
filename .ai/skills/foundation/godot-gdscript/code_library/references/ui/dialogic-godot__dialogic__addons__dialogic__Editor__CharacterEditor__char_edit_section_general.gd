# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Editor/CharacterEditor/char_edit_section_general.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
extends DialogicCharacterEditorMainSection

var min_width := 200

## The general character settings tab
func _get_title() -> String:
	return "General"


func _start_opened() -> bool:
	return true


func _ready() -> void:
	# Connecting all necessary signals
	%ColorPickerButton.custom_minimum_size.x = DialogicUtil.get_editor_scale() * 30
	%ColorPickerButton.color_changed.connect(character_editor.something_changed)
	%DisplayNameLineEdit.text_changed.connect(character_editor.something_changed)
	%NicknameLineEdit.text_changed.connect(character_editor.something_changed)
	%DescriptionTextEdit.text_changed.connect(character_editor.something_changed)
	min_width = get_minimum_size().x
	resized.connect(_on_resized)

func _load_character(resource:DialogicCharacter) -> void:
	%DisplayNameLineEdit.text = resource.display_name
	%ColorPickerButton.color = resource.color

	%NicknameLineEdit.text = ""
	for nickname in resource.nicknames:
		%NicknameLineEdit.text += nickname +", "
	%NicknameLineEdit.text = %NicknameLineEdit.text.trim_suffix(', ')

	%DescriptionTextEdit.text = resource.description


func _save_changes(resource:DialogicCharacter) -> DialogicCharacter:
	resource.display_name = %DisplayNameLineEdit.text
	resource.color = %ColorPickerButton.color
	var nicknames := []
	for n_name in %NicknameLineEdit.text.split(','):
		nicknames.append(n_name.strip_edges())
	resource.nicknames = nicknames
	resource.description = %DescriptionTextEdit.text

	return resource


func _on_resized() -> void:
	if size.x > min_width+20:
		self.columns = 2
	else:
		self.columns = 1
