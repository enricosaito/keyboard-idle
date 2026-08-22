class_name GameState
extends RefCounted

## The entire mutable game state. Plain data: no nodes, no UI, no signals.
## Anything that must survive a restart belongs here and in to_dict/from_dict.
##
## Session-only statistics live in SessionStats instead.

## Bump when the save layout changes in a way that needs migration.
##
## v2 added `owned_upgrades`, v3 added lifetime statistics. Every field is read
## with a default, so older saves still load and simply start from sensible
## values rather than being rejected.
const SAVE_VERSION: int = 3

## Total seconds simulated across all sessions (online + offline).
var elapsed_time: float = 0.0

## Unix timestamp of the last save, used to award offline progress.
var last_saved_unix: int = 0

## The player's spendable currency.
var money: float = 0.0

## Lifetime money earned, which never goes down when the player spends.
var total_money_earned: float = 0.0

## How many characters the player has typed, across all sessions.
var characters_typed: int = 0

## Best rolling characters-per-minute ever reached.
var best_cpm: float = 0.0

## Ids of the upgrades the player bought. See Upgrades.ALL.
var owned_upgrades: Array[StringName] = []


## The starter keyboard counts as owned without ever being bought, so saves
## written before it existed keep working.
func owns(upgrade_id: StringName) -> bool:
	return upgrade_id == Upgrades.STARTER_ID or owned_upgrades.has(upgrade_id)


func to_dict() -> Dictionary:
	# StringNames are stored as plain strings so the JSON stays readable.
	var upgrade_ids: Array[String] = []
	for id in owned_upgrades:
		upgrade_ids.append(String(id))
	return {
		"version": SAVE_VERSION,
		"elapsed_time": elapsed_time,
		"last_saved_unix": last_saved_unix,
		"money": money,
		"total_money_earned": total_money_earned,
		"characters_typed": characters_typed,
		"best_cpm": best_cpm,
		"owned_upgrades": upgrade_ids,
	}


static func from_dict(data: Dictionary) -> GameState:
	var state := GameState.new()
	state.elapsed_time = float(data.get("elapsed_time", 0.0))
	state.last_saved_unix = int(data.get("last_saved_unix", 0))
	state.money = float(data.get("money", 0.0))
	state.characters_typed = int(data.get("characters_typed", 0))
	state.best_cpm = float(data.get("best_cpm", 0.0))
	# Saves from before lifetime tracking existed: everything the player still
	# holds was, at minimum, earned at some point.
	state.total_money_earned = float(data.get("total_money_earned", state.money))
	for id: Variant in data.get("owned_upgrades", []):
		# Ignore ids that no longer exist in the catalogue.
		if Upgrades.find(StringName(id)) != null:
			state.owned_upgrades.append(StringName(id))
	return state
