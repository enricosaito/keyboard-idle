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

## Money earned per character before any upgrade bonuses are added.
const BASE_MONEY_PER_CHARACTER: float = 1.0

## Rolling window used for the characters-per-minute readout.
const CPM_WINDOW_SECONDS: float = 10.0

## Shortest span the CPM average is allowed to divide by, so a couple of very
## fast keystrokes cannot report an absurd number.
const CPM_MIN_SPAN_SECONDS: float = 2.0

## A typing streak ends after this many seconds without a character.
const STREAK_TIMEOUT_SECONDS: float = 3.0
