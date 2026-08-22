extends Control

## Placeholder UI. Built in code so the scene file stays trivial to diff.
##
## Reads from Game.state, never writes to it.

var _status_label: Label


func _ready() -> void:
	_build_ui()
	Events.state_changed.connect(_on_state_changed)
	Events.game_loaded.connect(_on_game_loaded)
	_on_state_changed(Game.state)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var title := Label.new()
	title.text = ProjectSettings.get_setting("application/config/name", "Idle Game")
	title.add_theme_font_size_override("font_size", 28)
	column.add_child(title)

	_status_label = Label.new()
	column.add_child(_status_label)


func _on_game_loaded(_state: GameState, offline_seconds: float) -> void:
	if offline_seconds > 0.0:
		print("Welcome back. Simulated %.0f seconds of offline progress." % offline_seconds)


func _on_state_changed(state: GameState) -> void:
	if state == null:
		return
	_status_label.text = "Elapsed simulated time: %.1f s" % state.elapsed_time
