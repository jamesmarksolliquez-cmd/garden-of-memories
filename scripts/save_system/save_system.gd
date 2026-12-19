extends Node

## Two-slot local JSON saves. A write replaces the older slot so an interrupted
## save always leaves the last valid copy untouched.
const SAVE_VERSION := 2
const SUPPORTED_VERSIONS := [1, 2]
const DEFAULT_SLOTS := ["user://garden_save_a.json", "user://garden_save_b.json"]

var slot_paths: Array[String] = ["user://garden_save_a.json", "user://garden_save_b.json"]

func set_save_directory_override(dir_path: String) -> void:
	if dir_path.is_empty():
		slot_paths = [DEFAULT_SLOTS[0], DEFAULT_SLOTS[1]]
		return
	var clean := dir_path.rstrip("/")
	DirAccess.make_dir_recursive_absolute(clean)
	slot_paths = [clean + "/garden_save_a.json", clean + "/garden_save_b.json"]

func has_save() -> bool:
	return not read_save().is_empty()

func read_save() -> Dictionary:
	var candidates: Array[Dictionary] = []
	for path in slot_paths:
		var candidate := _read_slot(path)
		if not candidate.is_empty():
			candidates.append(candidate)
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("_save_sequence", 0)) > int(b.get("_save_sequence", 0)))
	return candidates[0]

func write_save(payload: Dictionary) -> bool:
	var first := _read_slot(slot_paths[0])
	var second := _read_slot(slot_paths[1])
	var first_sequence := int(first.get("_save_sequence", -1))
	var second_sequence := int(second.get("_save_sequence", -1))
	var target := slot_paths[0] if first_sequence <= second_sequence else slot_paths[1]
	var next_sequence := maxi(first_sequence, second_sequence) + 1
	var data := payload.duplicate(true)
	data["_save_version"] = SAVE_VERSION
	data["_save_sequence"] = next_sequence
	var temporary_path := target + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not open temporary save file: " + temporary_path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	file.close()
	var check := _read_slot(temporary_path)
	if check.is_empty():
		push_error("Temporary save failed JSON validation; existing save slots were preserved.")
		return false
	var absolute_target := ProjectSettings.globalize_path(target)
	var absolute_temporary := ProjectSettings.globalize_path(temporary_path)
	if FileAccess.file_exists(target):
		var remove_error := DirAccess.remove_absolute(absolute_target)
		if remove_error != OK:
			push_error("Could not replace the older save slot: " + error_string(remove_error))
			return false
	var rename_error := DirAccess.rename_absolute(absolute_temporary, absolute_target)
	if rename_error != OK:
		push_error("Could not commit save file: " + error_string(rename_error))
		return false
	return true

func _read_slot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or not parser.data is Dictionary:
		return {}
	var parsed: Dictionary = parser.data
	if int(parsed.get("_save_version", 0)) not in SUPPORTED_VERSIONS:
		return {}
	if typeof(parsed.get("inventory")) != TYPE_DICTIONARY:
		return {}
	if typeof(parsed.get("plots")) != TYPE_ARRAY:
		return {}
	if typeof(parsed.get("settings", {})) != TYPE_DICTIONARY:
		return {}
	for field in [
		"completed_chapters", "unlocked_memories", "unlocked_crops", "unlocked_tools", "decorations",
		"cleared_weeds", "active_weeds", "found_memories", "quest_progress", "player_position",
		"claimed_missions", "visited_buildings", "explored_landmarks", "talked_villagers"
	]:
		if parsed.has(field) and typeof(parsed[field]) != TYPE_ARRAY:
			return {}
	for plot in parsed.plots:
		if typeof(plot) != TYPE_DICTIONARY:
			return {}
	if int(parsed.get("_save_sequence", -1)) < 0:
		return {}
	return parsed
