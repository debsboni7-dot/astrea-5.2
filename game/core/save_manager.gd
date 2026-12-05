extends Node
# Sauvegardes JSON versionnées dans user:// ; migration explicite par version.
const VERSION := 1
const PATH := "user://save_slot_1.json"
func save_game(path: String = PATH) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return false
	file.store_string(JSON.stringify({"version": VERSION, "game": GameState.to_dict()}))
	return true
func load_game(path: String = PATH) -> bool:
	if not FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("version", 0)) != VERSION: return false
	GameState.from_dict(parsed.get("game", {}))
	return true
