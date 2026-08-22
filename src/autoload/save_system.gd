extends Node

## Reads and writes the save file. Knows nothing about gameplay rules.

const SAVE_PATH: String = "user://savegame.json"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_state(state: GameState) -> bool:
	state.last_saved_unix = int(Time.get_unix_time_from_system())
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(state.to_dict(), "\t"))
	file.close()
	Events.game_saved.emit()
	return true


## Returns a loaded GameState, or null when there is no usable save.
func load_state() -> GameState:
	if not has_save():
		return null
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open save file for reading: %s" % FileAccess.get_open_error())
		return null
	var text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Save file is corrupt, starting a new game.")
		return null
	return GameState.from_dict(parsed as Dictionary)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
