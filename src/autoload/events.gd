extends Node

## Global signal bus. The simulation emits, the UI listens.
##
## This keeps the dependency one-directional: UI knows about the game, the
## game never knows about the UI. Keep the signal list short and meaningful.

## Emitted after every batch of simulation ticks, at most once per frame.
signal state_changed(state: GameState)

## Emitted once at startup after a save is loaded (or a new game is created).
signal game_loaded(state: GameState, offline_seconds: float)

## Emitted after the state has been written to disk.
signal game_saved()
