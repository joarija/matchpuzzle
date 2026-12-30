extends Node

const SAVE_PATH := "user://progress.cfg"
var rotations: Array[int] = []
var completed_levels: Array[String] = []
var last_level_id := ""
var hint_credits := 0
var hint_rewards: Array[String] = []
var welcome_hints_granted := false

func _ready() -> void:
	_load()

func save_level(level_id: String, current_rotations: Array) -> void:
	rotations.clear()
	for value in current_rotations:
		rotations.append(int(value))
	var config := ConfigFile.new()
	config.set_value("progress", "rotations", rotations)
	config.set_value("progress", "completed_levels", completed_levels)
	config.set_value("progress", "last_level", level_id)
	config.set_value("progress", "hint_credits", hint_credits)
	config.set_value("progress", "hint_rewards", hint_rewards)
	config.set_value("progress", "welcome_hints_granted", welcome_hints_granted)
	last_level_id = level_id
	config.save(SAVE_PATH)

func mark_completed(level_id: String) -> void:
	if not completed_levels.has(level_id):
		completed_levels.append(level_id)
	if not hint_rewards.has(level_id):
		hint_rewards.append(level_id)
		hint_credits += 1
	_save_metadata()

func ensure_welcome_hints() -> void:
	if welcome_hints_granted:
		return
	welcome_hints_granted = true
	hint_credits += 2
	_save_metadata()

func spend_hint() -> bool:
	if hint_credits <= 0:
		return false
	hint_credits -= 1
	_save_metadata()
	return true

func _save_metadata() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "rotations", rotations)
	config.set_value("progress", "completed_levels", completed_levels)
	config.set_value("progress", "last_level", last_level_id)
	config.set_value("progress", "hint_credits", hint_credits)
	config.set_value("progress", "hint_rewards", hint_rewards)
	config.set_value("progress", "welcome_hints_granted", welcome_hints_granted)
	config.save(SAVE_PATH)

func get_saved_rotations(level_id: String, count: int) -> Array[int]:
	if last_level_id != level_id or rotations.size() != count:
		return []
	return rotations.duplicate()

func _load() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	rotations.assign(config.get_value("progress", "rotations", []))
	completed_levels.assign(config.get_value("progress", "completed_levels", []))
	last_level_id = str(config.get_value("progress", "last_level", ""))
	hint_credits = maxi(0, int(config.get_value("progress", "hint_credits", 0)))
	hint_rewards.assign(config.get_value("progress", "hint_rewards", []))
	welcome_hints_granted = bool(config.get_value("progress", "welcome_hints_granted", false))
