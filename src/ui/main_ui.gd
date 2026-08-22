extends Control

## Prototype UI. Built in code so the scene file stays trivial to diff.
##
## Reads from Game.state and sends commands to Game. Never mutates state.

const FIELD_SIZE := Vector2(640.0, 200.0)

var _money_label: Label
var _characters_label: Label
var _input_field: TextEdit


func _ready() -> void:
	_build_ui()
	Events.state_changed.connect(_on_state_changed)
	Events.game_loaded.connect(_on_game_loaded)
	_on_state_changed(Game.state)
	_input_field.grab_focus()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	center.add_child(column)

	column.add_child(_make_label("KEYBOARD IDLE", 24))

	_money_label = _make_label("$0", 72)
	column.add_child(_money_label)

	column.add_child(_make_label("Type to earn money", 18))

	_input_field = TextEdit.new()
	_input_field.custom_minimum_size = FIELD_SIZE
	_input_field.placeholder_text = "Start typing..."
	_input_field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_input_field.add_theme_font_size_override("font_size", 20)
	# The gui_input signal gives us the raw key events, so we can tell a typed
	# character apart from backspace, delete or a paste shortcut.
	_input_field.gui_input.connect(_on_input_field_gui_input)
	column.add_child(_input_field)

	_characters_label = _make_label("Characters typed: 0", 14)
	column.add_child(_characters_label)

	var reset_button := Button.new()
	reset_button.text = "Reset"
	reset_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reset_button.pressed.connect(_on_reset_pressed)
	column.add_child(reset_button)


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label


## True when this key event inserts a character the player actually typed.
##
## Rejects backspace and delete (unicode 8 and 127), and anything below space:
## enter, tab, escape. Rejects Ctrl/Alt/Meta combinations, which is what makes
## Ctrl+V worthless. Cursor keys, modifiers and selection carry no unicode at
## all, so they are rejected too. Pasting from the context menu or the middle
## mouse button never produces a key event, so it earns nothing either.
static func is_typed_character(event: InputEventKey) -> bool:
	if not event.pressed:
		return false
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return false
	# Note: held-key repeats (is_echo) do count, because they really do insert
	# characters and the counter must match the text in the field.
	return event.unicode >= 32 and event.unicode != 127


func _on_input_field_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and is_typed_character(event as InputEventKey):
		Game.type_characters(1)


func _on_reset_pressed() -> void:
	Game.reset()
	_input_field.grab_focus()


func _on_game_loaded(_state: GameState, _offline_seconds: float) -> void:
	# A fresh or reloaded game starts with an empty field.
	_input_field.text = ""


func _on_state_changed(state: GameState) -> void:
	if state == null:
		return
	_money_label.text = "$%d" % int(state.money)
	_characters_label.text = "Characters typed: %d" % state.characters_typed
