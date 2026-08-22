class_name Balance
extends RefCounted

## All gameplay tuning values live here so balance changes never require
## hunting through simulation or UI code.

## Simulation steps per second. The game advances in fixed slices so that
## results never depend on framerate.
const TICKS_PER_SECOND: float = 10.0
const SECONDS_PER_TICK: float = 1.0 / TICKS_PER_SECOND

## Safety net: if the game was paused/stalled, never simulate more than this
## many seconds in a single frame.
const MAX_CATCHUP_SECONDS: float = 1.0

## Offline progress is capped so a long absence cannot produce absurd numbers.
const MAX_OFFLINE_SECONDS: float = 12.0 * 60.0 * 60.0

## How often the game autosaves, in seconds.
const AUTOSAVE_INTERVAL: float = 30.0

## Money earned per character the player actually types.
const MONEY_PER_CHARACTER: float = 1.0
