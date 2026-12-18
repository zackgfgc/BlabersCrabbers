extends RefCounted

# All public methods return {"ok": bool, "error": String, "entries": Array}.
# Entries have the form {"name": String, "seconds": float}; lower is better.
# Call load_scores(), add_score(name, seconds), or reset() on this script.
const SAVE_PATH := "user://leaderboard.json"
const TEMP_PATH := "user://leaderboard.json.tmp"
const MAX_ENTRIES := 10
const MAX_FILE_BYTES := 1048576


static func load_scores() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return _result(true, "", [])
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		var open_error := FileAccess.get_open_error()
		return _result(false, "Cannot open leaderboard: %s" % error_string(open_error), [])
	if file.get_length() > MAX_FILE_BYTES:
		file.close()
		return _result(false, "Leaderboard file is too large.", [])
	var text := file.get_as_text()
	var read_error := file.get_error()
	file.close()
	if read_error != OK and read_error != ERR_FILE_EOF:
		return _result(false, "Cannot read leaderboard: %s" % error_string(read_error), [])

	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Array):
		return _result(false, "Leaderboard file is corrupt.", [])
	var entries: Array = []
	for entry in json.data:
		if not (entry is Dictionary) or not entry.has("name") or not entry.has("seconds"):
			return _result(false, "Leaderboard contains an invalid entry.", [])
		if not _valid_score(entry["name"], entry["seconds"]):
			return _result(false, "Leaderboard contains an invalid entry.", [])
		_insert_score(entries, {"name": entry["name"], "seconds": float(entry["seconds"])})
	return _result(true, "", entries)


static func add_score(player_name: Variant, seconds: Variant) -> Dictionary:
	if not _valid_score(player_name, seconds):
		return _result(false, "Name must contain 1-24 non-control characters and time must be finite and non-negative.", [])
	var loaded := load_scores()
	if not loaded["ok"]:
		return loaded
	var entries: Array = loaded["entries"]
	_insert_score(entries, {"name": player_name, "seconds": float(seconds)})
	return _save(entries)


static func reset() -> Dictionary:
	return _save([])


static func _valid_score(player_name: Variant, seconds: Variant) -> bool:
	if not (player_name is String) or player_name.length() > 24 or player_name.strip_edges().is_empty():
		return false
	for index in range(player_name.length()):
		var code: int = player_name.unicode_at(index)
		if code < 32 or (code >= 127 and code <= 159):
			return false
	if not (seconds is int or seconds is float):
		return false
	return is_finite(float(seconds)) and float(seconds) >= 0.0


static func _insert_score(entries: Array, entry: Dictionary) -> void:
	var index := 0
	while index < entries.size() and entries[index]["seconds"] <= entry["seconds"]:
		index += 1
	entries.insert(index, entry)
	if entries.size() > MAX_ENTRIES:
		entries.pop_back()


static func _save(entries: Array) -> Dictionary:
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		return _result(false, "Cannot write leaderboard: %s" % error_string(FileAccess.get_open_error()), [])
	file.store_string(JSON.stringify(entries))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
		return _result(false, "Cannot write leaderboard: %s" % error_string(write_error), [])
	var rename_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(TEMP_PATH), ProjectSettings.globalize_path(SAVE_PATH))
	if rename_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
		return _result(false, "Cannot replace leaderboard: %s" % error_string(rename_error), [])
	return _result(true, "", entries)


static func _result(ok: bool, error: String, entries: Array) -> Dictionary:
	return {"ok": ok, "error": error, "entries": entries}