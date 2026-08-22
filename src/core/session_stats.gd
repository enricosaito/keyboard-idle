class_name SessionStats
extends RefCounted

## Statistics for the current play session only.
##
## Never saved: closing the game ends the session. Lifetime totals that must
## survive a restart belong in GameState instead.

## Characters typed since the game was opened.
var characters: int = 0

## Money earned since the game was opened.
var money_earned: float = 0.0

## Characters typed without pausing longer than Balance.STREAK_TIMEOUT_SECONDS.
var streak: int = 0

## Characters per minute over the recent rolling window.
var cpm: float = 0.0

## Simulation time of the last character, or -1 when nothing was typed yet.
var last_keystroke_at: float = -1.0

## Simulation times of the keystrokes still inside the rolling CPM window.
var keystroke_times: Array[float] = []
