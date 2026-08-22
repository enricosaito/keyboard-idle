extends Control

## Root screen: background, title, tab bar, and the three pages.
##
## This is the only script wired to Events. It forwards player intent to Game
## commands and pushes fresh state down into whichever page is visible.

const PAGES := [
	{"title": "Keyboard", "script": "keyboard"},
	{"title": "Upgrades", "script": "upgrades"},
	{"title": "Stats", "script": "stats"},
]

var _keyboard_tab: KeyboardTab
var _upgrades_tab: UpgradesTab
var _stats_tab: StatsTab

var _pages: Array[Control] = []
var _tab_buttons: Array[Button] = []
var _active_page: int = 0


func _ready() -> void:
	_build_ui()
	Events.state_changed.connect(_on_state_changed)
	Events.game_loaded.connect(_on_game_loaded)
	_select_page(0)
	_on_state_changed(Game.state)


# --------------------------------------------------------------- construction


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.color = UiTheme.BACKGROUND
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", UiTheme.GAP)
	margin.add_child(column)

	var title := UiTheme.label(
		"KEYBOARD IDLE", 22, UiTheme.TEXT, HORIZONTAL_ALIGNMENT_CENTER
	)
	title.add_theme_constant_override("line_spacing", 0)
	column.add_child(title)

	column.add_child(_build_tab_bar())

	var holder := VBoxContainer.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(holder)

	_keyboard_tab = KeyboardTab.new()
	_upgrades_tab = UpgradesTab.new()
	_stats_tab = StatsTab.new()

	for page: Control in [_keyboard_tab, _upgrades_tab, _stats_tab]:
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		holder.add_child(page)
		_pages.append(page)

	_keyboard_tab.typed.connect(_on_typed)
	_keyboard_tab.reset_requested.connect(_on_reset_requested)
	_upgrades_tab.buy_requested.connect(_on_buy_requested)


func _build_tab_bar() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)

	for i in PAGES.size():
		var button := Button.new()
		button.text = PAGES[i]["title"]
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size.x = 150.0
		button.pressed.connect(_select_page.bind(i))
		UiTheme.style_tab(button, i == 0)
		row.add_child(button)
		_tab_buttons.append(button)

	return row


# ------------------------------------------------------------------- signals


func _select_page(index: int) -> void:
	_active_page = index
	for i in _pages.size():
		_pages[i].visible = i == index
		UiTheme.style_tab(_tab_buttons[i], i == index)

	# The page was not being refreshed while hidden, so bring it up to date.
	if Game.state != null:
		_pages[index].refresh(Game.state, Game.session)

	if index == 0:
		_keyboard_tab.focus_input()


func _on_typed(kind: TypingInput.Kind) -> void:
	Game.key_pressed(kind)


func _on_buy_requested(upgrade_id: StringName) -> void:
	Game.buy_upgrade(upgrade_id)


func _on_reset_requested() -> void:
	Game.reset()
	_keyboard_tab.focus_input()


func _on_game_loaded(_state: GameState, _offline_seconds: float) -> void:
	# A fresh or reloaded game starts with an empty field.
	_keyboard_tab.clear_input()


func _on_state_changed(state: GameState) -> void:
	if state == null:
		return
	# Only the visible page is refreshed; the others catch up when selected.
	_pages[_active_page].refresh(state, Game.session)
