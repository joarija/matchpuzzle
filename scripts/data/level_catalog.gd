extends RefCounted
class_name LevelCatalog

static func get_level_count() -> int:
	return _level_files().size()

static func get_level(index: int) -> LevelDefinition:
	var files := _level_files()
	if index < 0 or index >= files.size():
		return null
	var file := FileAccess.open("res://data/levels/" + files[index], FileAccess.READ)
	if file == null:
		push_error("Could not read " + files[index])
		return null
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or parsed.get("puzzle_type") != "EDGE_MATCH":
		push_error(files[index] + " has invalid data or unsupported puzzle type.")
		return null
	return LevelDefinition.new(parsed)

static func get_first_level() -> LevelDefinition:
	return get_level(0)

static func get_index_for_id(level_id: String) -> int:
	for index in range(get_level_count()):
		var level := get_level(index)
		if level != null and level.level_id == level_id:
			return index
	return -1

static func _level_files() -> PackedStringArray:
	var files := PackedStringArray()
	for file_name in DirAccess.get_files_at("res://data/levels"):
		if file_name.ends_with(".json"):
			files.append(file_name)
	files.sort()
	return files
