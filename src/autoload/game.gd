extends Node

## Owns the game state and drives the simulation clock.
##
## This is the only place that mutates GameState during play. UI code reads
## `Game.state` / `Game.session` and reacts to signals on `Events`; it must
## never write to them.

## Persistent state. Saved and restored.
var state: GameState

## Statistics for this session only. Deliberately not saved.
var session: SessionStats = SessionStats.new()

var _tick_carry: float = 0.0
var _autosave_timer: float = 0.0


func _ready() -> void:
	var offline_seconds := _load_or_create()
	# Autoloads become ready before the main scene exists, so the UI is not
	# connected yet. Defer the announcement until the scene tree is built.
	_announce_loaded.call_deferred(offline_seconds)


func _announce_loaded(offline_seconds: float) -> void:
	Events.game_loaded.emit(state, offline_seconds)
	Events.state_changed.emit(state)


func _process(delta: float) -> void:
	_autosave_timer += delta
	if _autosave_timer >= Balance.AUTOSAVE_INTERVAL:
		_autosave_timer = 0.0
		SaveSystem.save_state(state)

	# Never simulate a huge jump in one frame (window dragged, breakpoint, ...).
	var step: float = minf(delta, Balance.MAX_CATCHUP_SECONDS)
	_tick_carry = Simulation.advance(state, _tick_carry + step)
	Simulation.refresh_session(state, session, state.elapsed_time)
	Events.state_changed.emit(state)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if state != null:
			SaveSystem.save_state(state)


## Command: the player pressed a key. The UI reports WHAT was pressed and
## Simulation decides what it is worth, so rules never leak into the UI.
func key_pressed(kind: TypingInput.Kind) -> void:
	if state == null:
		return
	Simulation.apply_key_press(state, session, kind)
	Events.state_changed.emit(state)


## Command: the player tried to buy an upgrade. Silently does nothing when it
## is unaffordable or already owned; Simulation is the judge.
func buy_upgrade(upgrade_id: StringName) -> void:
	if state == null:
		return
	if Simulation.buy_upgrade(state, upgrade_id):
		Events.state_changed.emit(state)


## Wipes the save and starts over, including the session statistics.
func reset() -> void:
	SaveSystem.delete_save()
	state = GameState.new()
	session = SessionStats.new()
	_tick_carry = 0.0
	Events.game_loaded.emit(state, 0.0)
	Events.state_changed.emit(state)


## Returns how many seconds of offline progress were awarded.
func _load_or_create() -> float:
	var loaded := SaveSystem.load_state()
	if loaded == null:
		state = GameState.new()
		return 0.0

	state = loaded
	var now := int(Time.get_unix_time_from_system())
	var away: float = float(now - state.last_saved_unix)
	var offline: float = clampf(away, 0.0, Balance.MAX_OFFLINE_SECONDS)
	if offline > 0.0:
		_tick_carry = Simulation.advance(state, offline)
	return offline
