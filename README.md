# Keyboard Idle

An idle/incremental game built with **Godot 4** and GDScript, targeting Steam.

## Requirements

- [Godot 4.7+](https://godotengine.org/download) (standard build, no C# needed)
- On this machine Godot lives at `C:\Godot\godot.exe`

Optional: add Godot to your `PATH` so the commands below can be typed as `godot`.

```powershell
$env:Path += ";C:\Godot"
```

## Running from the terminal

```powershell
# Import assets and build the .godot/ cache (run once, and after adding assets)
godot --headless --import

# Run the game
godot .

# Open the editor
godot -e .
```

## Checking for script errors without launching

A headless import compiles every script and prints any parse errors:

```powershell
godot --headless --import
```

No `SCRIPT ERROR` lines means the project is clean. Note that
`--check-only --script <file>` does NOT register autoloads, so it falsely
reports `Identifier not found: Events` for any script that uses a singleton.
Use `--import` instead.

## Project layout

```
project.godot        Project config: main scene, autoloads, window, renderer
scenes/main.tscn     The only scene. Root Control, everything else built in code.
src/core/            Pure simulation. No nodes, no UI, no engine singletons.
    balance.gd       All tuning constants
    upgrades.gd      The upgrade catalogue: pure data, one entry per upgrade
    typing_input.gd  Classifies a key event (character, repeat, backspace, ...)
    game_state.gd    The save-able state, plus to_dict/from_dict
    session_stats.gd Statistics for this session only, never saved
    simulation.gd    All rules: what a keystroke pays, what an upgrade costs
src/autoload/        Singletons, registered in project.godot
    events.gd        Events   - global signal bus (game -> UI, one direction)
    save_system.gd   SaveSystem - JSON read/write at user://savegame.json
    game.gd          Game     - owns GameState, drives the fixed-timestep tick
src/ui/              Presentation only. Reads state, sends commands.
    ui_theme.gd      Palette, stylebox helpers, number formatting
    keyboard_sprites.gd  Slices assets/Kb_base.png into keyboards
    main_ui.gd       Root screen: background, tab bar, page switching
    keyboard_tab.gd  Typing screen
    upgrades_tab.gd  Upgrade cards
    stats_tab.gd     Lifetime and session statistics
assets/              Art, audio, fonts
```

## Architecture in one paragraph

`Game` owns a single `GameState` and advances it in fixed 0.1s slices via
`Simulation.advance()`, so results never depend on framerate. `Simulation` is
static and node-free, which means the same function awards offline progress on
load and can be exercised in tests. The UI reads `Game.state` and reacts to
signals on `Events`; it never mutates state. To add a mechanic, put its numbers
in `balance.gd`, its fields in `game_state.gd` (including `to_dict`/`from_dict`),
and its rules in `Simulation.tick()`. To add an upgrade, append one entry to
`Upgrades.ALL` - nothing else in the game branches on a specific upgrade id.
To make a special key meaningful (bonus backspaces, modifier combos), add a
case to `Simulation.apply_key_press()`; `TypingInput` already names every
keystroke kind, and the UI needs no change.

## Save files

Saves are written to `user://savegame.json`, which on Windows resolves to:

```
%APPDATA%\Godot\app_userdata\Keyboard Idle\savegame.json
```

The game autosaves every 30 seconds and on window close. Offline progress is
capped at 12 hours.
