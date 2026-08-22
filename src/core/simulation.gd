class_name Simulation
extends RefCounted

## Pure simulation logic. Static functions only, no scene tree access.
##
## Keeping this Node-free means the exact same code advances the game while
## playing, while awarding offline progress, and inside tests.

## Money is kept to whole cents so repeated fractional rewards cannot drift a
## balance of 25.0 into 24.999 and make an upgrade unaffordable.
const MONEY_PRECISION: float = 0.01


## Advance the state by one fixed tick. This is where gameplay rules go.
static func tick(state: GameState, delta: float) -> void:
	state.elapsed_time += delta


## Advance the state by an arbitrary amount of time, in fixed-size steps.
## Returns the leftover time that did not fill a whole tick, which the caller
## should carry over into the next call.
static func advance(state: GameState, seconds: float) -> float:
	var remaining := seconds
	while remaining >= Balance.SECONDS_PER_TICK:
		tick(state, Balance.SECONDS_PER_TICK)
		remaining -= Balance.SECONDS_PER_TICK
	return remaining


# ------------------------------------------------------------------- typing


## The rule table for keystrokes.
##
## Only a deliberate character insertion pays today. Every other kind is
## already named by TypingInput, so special-key mechanics (bonus backspaces,
## modifier combos, holds) get added here rather than in the UI.
static func apply_key_press(
	state: GameState, session: SessionStats, kind: TypingInput.Kind
) -> void:
	match kind:
		TypingInput.Kind.CHARACTER:
			type_characters(state, session, 1)
		_:
			pass


## Reward the player for characters they actually typed. Typing is currently
## the only source of income.
static func type_characters(state: GameState, session: SessionStats, count: int) -> void:
	if count <= 0:
		return
	var reward := snappedf(money_per_character(state) * float(count), MONEY_PRECISION)

	state.characters_typed += count
	state.money = snappedf(state.money + reward, MONEY_PRECISION)
	state.total_money_earned = snappedf(state.total_money_earned + reward, MONEY_PRECISION)

	session.characters += count
	session.money_earned = snappedf(session.money_earned + reward, MONEY_PRECISION)
	session.streak += count
	session.last_keystroke_at = state.elapsed_time
	for i in count:
		session.keystroke_times.append(state.elapsed_time)


## Recomputes the rolling statistics. Call once per frame with the current
## simulation time; it is cheap and safe to call when nothing was typed.
static func refresh_session(state: GameState, session: SessionStats, now: float) -> void:
	while (
		not session.keystroke_times.is_empty()
		and now - session.keystroke_times[0] > Balance.CPM_WINDOW_SECONDS
	):
		session.keystroke_times.remove_at(0)

	if session.keystroke_times.is_empty():
		session.cpm = 0.0
	else:
		# Divide by the time actually observed, not the whole window, so the
		# reading is not artificially low in the first seconds of typing. The
		# floor stops two fast keystrokes from reporting a fantasy number.
		var span: float = maxf(now - session.keystroke_times[0], Balance.CPM_MIN_SPAN_SECONDS)
		session.cpm = float(session.keystroke_times.size()) / span * 60.0
		state.best_cpm = maxf(state.best_cpm, session.cpm)

	if (
		session.last_keystroke_at >= 0.0
		and now - session.last_keystroke_at > Balance.STREAK_TIMEOUT_SECONDS
	):
		session.streak = 0


# ------------------------------------------------------------------ economy


## Base value plus the bonus from every owned upgrade.
static func money_per_character(state: GameState) -> float:
	var total := Balance.BASE_MONEY_PER_CHARACTER
	for definition in Upgrades.ALL:
		if state.owns(definition.id):
			total += definition.bonus_per_character
	return total


## The best keyboard the player owns. Upgrades.ALL is ordered by tier, so the
## last owned entry wins. Never null: the starter is always owned.
static func equipped_keyboard(state: GameState) -> Upgrades.Definition:
	var best: Upgrades.Definition = Upgrades.ALL[0]
	for definition in Upgrades.ALL:
		if state.owns(definition.id):
			best = definition
	return best


## Owning an upgrade is permanent, so each one can only be bought once.
static func can_buy(state: GameState, definition: Upgrades.Definition) -> bool:
	if definition == null or state.owns(definition.id):
		return false
	return state.money >= definition.cost


## Buys the upgrade and returns whether the purchase actually happened.
static func buy_upgrade(state: GameState, upgrade_id: StringName) -> bool:
	var definition := Upgrades.find(upgrade_id)
	if not can_buy(state, definition):
		return false
	state.money = snappedf(state.money - definition.cost, MONEY_PRECISION)
	state.owned_upgrades.append(definition.id)
	return true
