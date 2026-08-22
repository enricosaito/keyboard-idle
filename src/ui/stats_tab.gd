class_name StatsTab
extends MarginContainer

## Two panels: totals that survive restarts, and numbers that describe the
## current session only. Every value comes from GameState or SessionStats.

var _rows: Dictionary = {}


func _ready() -> void:
	for side in ["left", "top", "right", "bottom"]:
		add_theme_constant_override("margin_" + side, 4)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", UiTheme.GAP)
	add_child(column)

	column.add_child(UiTheme.label("Statistics", 26, UiTheme.TEXT))

	var panels := HBoxContainer.new()
	panels.add_theme_constant_override("separation", UiTheme.GAP)
	panels.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(panels)

	panels.add_child(
		_build_panel(
			"LIFETIME",
			"Saved with your progress",
			[
				["total_earned", "Total money earned"],
				["total_characters", "Total characters typed"],
				["best_cpm", "Best CPM"],
				["keyboard", "Best keyboard"],
			]
		)
	)
	panels.add_child(
		_build_panel(
			"THIS SESSION",
			"Resets when the game is closed",
			[
				["money", "Current money"],
				["rate", "Money per character"],
				["cpm", "Characters per minute"],
				["streak", "Current streak"],
				["session_characters", "Characters this session"],
				["session_earned", "Earned this session"],
			]
		)
	)


func _build_panel(title: String, subtitle: String, rows: Array) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	panel.add_theme_stylebox_override("panel", UiTheme.card())

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)

	column.add_child(UiTheme.label(title, 15, UiTheme.ACCENT))
	column.add_child(UiTheme.label(subtitle, 12, UiTheme.LOCKED))

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 6.0
	column.add_child(spacer)

	for row: Array in rows:
		column.add_child(_build_row(row[0], row[1]))

	return panel


func _build_row(key: String, caption: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", UiTheme.GAP)

	var label := UiTheme.label(caption, 15, UiTheme.MUTED)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)

	var value := UiTheme.label("-", 17, UiTheme.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	row.add_child(value)

	_rows[key] = value
	return row


# -------------------------------------------------------------------- public


func refresh(state: GameState, session: SessionStats) -> void:
	_set_value("total_earned", UiTheme.format_money(state.total_money_earned))
	_set_value("total_characters", UiTheme.group_digits(state.characters_typed))
	_set_value("best_cpm", UiTheme.group_digits(roundi(state.best_cpm)))
	_set_value("keyboard", Simulation.equipped_keyboard(state).title)

	_set_value("money", UiTheme.format_money(state.money))
	_set_value("rate", UiTheme.format_money(Simulation.money_per_character(state)))
	_set_value("cpm", UiTheme.group_digits(roundi(session.cpm)))
	_set_value("streak", "%s characters" % UiTheme.group_digits(session.streak))
	_set_value("session_characters", UiTheme.group_digits(session.characters))
	_set_value("session_earned", UiTheme.format_money(session.money_earned))


func _set_value(key: String, text: String) -> void:
	var label: Label = _rows[key]
	label.text = text
