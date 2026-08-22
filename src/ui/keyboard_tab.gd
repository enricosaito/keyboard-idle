class_name KeyboardTab
extends MarginContainer

## The main gameplay screen: the keyboard, the money, and the field you type
## into. Reads state, sends commands, never mutates anything.

signal typed(kind: TypingInput.Kind)
signal reset_requested()

const KEYBOARD_HEIGHT := 150.0

## Shared width for the keyboard panel and the input field, so the column
## reads as one stack rather than a pile of different widths.
const CONTENT_WIDTH := 520.0

var _money_label: Label
var _rate_label: Label
var _keyboard_view: TextureRect
var _keyboard_name: Label
var _input_field: TextEdit
var _characters_stat: Label
var _cpm_stat: Label
var _streak_stat: Label


func _ready() -> void:
	for side in ["left", "top", "right", "bottom"]:
		add_theme_constant_override("margin_" + side, 4)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(center)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	center.add_child(column)

	_money_label = UiTheme.label("$0", 54, UiTheme.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_money_label)

	_rate_label = UiTheme.label(
		"+$1.00 / key", 20, UiTheme.ACCENT, HORIZONTAL_ALIGNMENT_CENTER
	)
	column.add_child(_rate_label)

	column.add_child(_build_keyboard_panel())
	column.add_child(_build_input_panel())
	column.add_child(_build_stat_strip())

	var reset_button := Button.new()
	reset_button.text = "Reset progress"
	reset_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reset_button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_ghost(reset_button)
	reset_button.pressed.connect(func() -> void: reset_requested.emit())
	column.add_child(reset_button)


func _build_keyboard_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.card(UiTheme.SURFACE_SUNKEN))

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	_keyboard_view = KeyboardSprites.make_view(Upgrades.ALL[0], KEYBOARD_HEIGHT)
	column.add_child(_keyboard_view)

	_keyboard_name = UiTheme.label(
		Upgrades.ALL[0].title, 16, UiTheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER
	)
	column.add_child(_keyboard_name)

	return panel


func _build_input_panel() -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)

	column.add_child(
		UiTheme.label("Type to earn money", 16, UiTheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	)

	_input_field = TextEdit.new()
	_input_field.custom_minimum_size = Vector2(CONTENT_WIDTH, 78)
	_input_field.placeholder_text = "Start typing..."
	_input_field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_input_field.add_theme_font_size_override("font_size", 18)
	_input_field.add_theme_color_override("font_color", UiTheme.TEXT)
	_input_field.add_theme_color_override("font_placeholder_color", UiTheme.LOCKED)
	_input_field.add_theme_color_override("caret_color", UiTheme.ACCENT)
	_input_field.add_theme_stylebox_override("normal", UiTheme.card(UiTheme.SURFACE))
	_input_field.add_theme_stylebox_override(
		"focus", UiTheme.card(UiTheme.SURFACE, UiTheme.BORDER_STRONG, 2)
	)
	# The raw key events let us tell a deliberate keystroke apart from a
	# key-repeat, a backspace or a paste shortcut.
	_input_field.gui_input.connect(_on_input_field_gui_input)
	column.add_child(_input_field)

	return column


func _build_stat_strip() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)

	_characters_stat = _add_chip(row, "0 characters")
	_cpm_stat = _add_chip(row, "0 CPM")
	_streak_stat = _add_chip(row, "streak 0")
	return row


func _add_chip(row: HBoxContainer, text: String) -> Label:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel", UiTheme.card(UiTheme.SURFACE, UiTheme.BORDER, 1, 999, 8)
	)
	var label := UiTheme.label(text, 14, UiTheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	label.custom_minimum_size.x = 130.0
	panel.add_child(label)
	row.add_child(panel)
	return label


# -------------------------------------------------------------------- public


func focus_input() -> void:
	if _input_field != null:
		_input_field.grab_focus()


func clear_input() -> void:
	if _input_field != null:
		_input_field.text = ""


func refresh(state: GameState, session: SessionStats) -> void:
	_money_label.text = UiTheme.format_money(state.money)
	_rate_label.text = UiTheme.format_rate(Simulation.money_per_character(state))

	var equipped := Simulation.equipped_keyboard(state)
	KeyboardSprites.apply(_keyboard_view, equipped)
	_keyboard_name.text = equipped.title

	_characters_stat.text = "%s characters" % UiTheme.group_digits(state.characters_typed)
	_cpm_stat.text = "%s CPM" % UiTheme.group_digits(roundi(session.cpm))
	_streak_stat.text = "streak %s" % UiTheme.group_digits(session.streak)


# ------------------------------------------------------------------- signals


func _on_input_field_gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		typed.emit(TypingInput.classify(event as InputEventKey))
