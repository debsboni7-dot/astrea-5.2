extends Node
# Chargement JSON paresseux depuis data/.
var cache: Dictionary = {}
func load_json(path: String) -> Dictionary:
	if cache.has(path): return cache[path]
	if not FileAccess.file_exists(path): return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary: cache[path] = parsed; return parsed
	return {}
