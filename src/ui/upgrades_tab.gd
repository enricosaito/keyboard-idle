class_name UpgradesTab
extends MarginContainer

## Upgrade shop. One card per entry in Upgrades.ALL, built once and refreshed
## in place. Buying is a command; this screen never touches GameState.

signal buy_requested(upgrade_id: StringName)

const COLUMNS := 3
const CARD_IMAGE_HEIGHT := 88.0

## Upgrade id -> the widgets that change with state.
var _cards: Dictionary = {}
var _money_label: Label


func _ready() -> void:
	for side in ["left", "top", "right", "bottom"]:
		add_theme_constant_override("margin_" + side, 4)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", UiTheme.GAP)
	add_child(column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", UiTheme.GAP)
	column.add_child(header)

	header.add_child(UiTheme.label("Upgrades", 26, UiTheme.TEXT))

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	_money_label = UiTheme.label("$0", 26, UiTheme.ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
	header.add_child(_money_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", UiTheme.GAP)
	grid.add_theme_constant_override("v_separation", UiTheme.GAP)
	scroll.add_child(grid)

	for definition in Upgrades.ALL:
		grid.add_child(_build_card(definition))


func _build_card(definition: Upgrades.Definition) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UiTheme.card())

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)

	var image := KeyboardSprites.make_view(definition, CARD_IMAGE_HEIGHT)
	column.add_child(image)

	var title := UiTheme.label(definition.title, 17, UiTheme.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(title)

	var effect_text := (
		"Starting equipment"
		if definition.is_starter()
		else UiTheme.format_rate(definition.bonus_per_character)
	)
	var effect := UiTheme.label(effect_text, 15, UiTheme.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(effect)

	var description := UiTheme.label(
		definition.description, 12, UiTheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER
	)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size.y = 32.0
	column.add_child(description)

	var status := UiTheme.label("", 14, UiTheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(status)

	var button := Button.new()
	button.text = "BUY"
	button.focus_mode = Control.FOCUS_NONE
	UiTheme.style_primary(button)
	button.pressed.connect(func() -> void: buy_requested.emit(definition.id))
	column.add_child(button)

	_cards[definition.id] = {
		"panel": panel,
		"image": image,
		"title": title,
		"status": status,
		"button": button,
	}
	return panel


# -------------------------------------------------------------------- public


func refresh(state: GameState, _session: SessionStats) -> void:
	_money_label.text = UiTheme.format_money(state.money)
	var equipped := Simulation.equipped_keyboard(state)

	for definition in Upgrades.ALL:
		var card: Dictionary = _cards[definition.id]
		var panel: PanelContainer = card["panel"]
		var image: TextureRect = card["image"]
		var status: Label = card["status"]
		var button: Button = card["button"]

		var owned := state.owns(definition.id)
		var affordable := Simulation.can_buy(state, definition)
		var is_equipped := definition.id == equipped.id

		if is_equipped:
			panel.add_theme_stylebox_override(
				"panel", UiTheme.card(UiTheme.SURFACE, UiTheme.OWNED, 2)
			)
		elif owned:
			panel.add_theme_stylebox_override(
				"panel", UiTheme.card(UiTheme.SURFACE_SUNKEN, UiTheme.BORDER)
			)
		else:
			panel.add_theme_stylebox_override(
				"panel",
				UiTheme.card(UiTheme.SURFACE, UiTheme.BORDER_STRONG if affordable else UiTheme.BORDER)
			)

		# Keyboards the player cannot have yet are dimmed rather than hidden.
		image.modulate = definition.tint if owned or affordable else definition.tint * Color(1, 1, 1, 0.45)

		if is_equipped:
			status.text = "EQUIPPED"
			UiTheme.recolor(status, UiTheme.OWNED)
		elif owned:
			status.text = "Owned"
			UiTheme.recolor(status, UiTheme.OWNED)
		else:
			status.text = "Cost: %s" % UiTheme.format_money(definition.cost)
			UiTheme.recolor(status, UiTheme.MUTED)

		button.disabled = not affordable
		if owned:
			button.text = "OWNED"
		elif affordable:
			button.text = "BUY"
		else:
			button.text = "LOCKED"
