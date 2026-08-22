class_name Simulation
extends RefCounted

## Pure simulation logic. Static functions only, no scene tree access.
##
## Keeping this Node-free means the exact same code advances the game while
## playing, while awarding offline progress, and inside tests.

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


## Reward the player for characters they actually typed. Typing is currently
## the only source of income.
static func type_characters(state: GameState, count: int) -> void:
	if count <= 0:
		return
	state.characters_typed += count
	state.money += Balance.MONEY_PER_CHARACTER * float(count)
