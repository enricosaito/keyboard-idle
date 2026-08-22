class_name GameState
extends RefCounted

## The entire mutable game state. Plain data: no nodes, no UI, no signals.
## Anything that must survive a restart belongs here and in to_dict/from_dict.

## Bump when the save layout changes in a way that needs migration.
const SAVE_VERSION: int = 1

## Total seconds simulated across all sessions (online + offline).
var elapsed_time: float = 0.0

## Unix timestamp of the last save, used to award offline progress.
var last_saved_unix: int = 0

## The player's currency.
var money: float = 0.0

## How many characters the player has typed, across all sessions.
var characters_typed: int = 0


func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"elapsed_time": elapsed_time,
		"last_saved_unix": last_saved_unix,
		"money": money,
		"characters_typed": characters_typed,
	}


static func from_dict(data: Dictionary) -> GameState:
	var state := GameState.new()
	state.elapsed_time = float(data.get("elapsed_time", 0.0))
	state.last_saved_unix = int(data.get("last_saved_unix", 0))
	state.money = float(data.get("money", 0.0))
	state.characters_typed = int(data.get("characters_typed", 0))
	return state
