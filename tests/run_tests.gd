extends SceneTree

const HintPlanner = preload("res://scripts/core/hint_planner.gd")

var failures := 0

func _initialize() -> void:
	_test_rotation_cycle()
	_test_edge_order_after_rotation()
	_test_counter_clockwise_rotation()
	_test_level_is_deterministic()
	_test_known_solution_validates()
	_test_scramble_is_not_solved()
	_test_validator_reports_partial_progress()
	_test_all_levels_have_valid_solutions()
	_test_hint_planner_points_to_solution()
	if failures == 0:
		print("PASS: all Perfectly Aligned core tests")
		quit(0)
	else:
		push_error("%d test(s) failed" % failures)
		quit(1)

func _test_rotation_cycle() -> void:
	var tile := EdgeMatchTile.new([1, 2, 3, 4])
	for _index in range(4):
		tile.rotate_clockwise()
	_check(tile.rotation_quarters == 0 and tile.get_edges() == [1, 2, 3, 4], "four rotations return to start")

func _test_edge_order_after_rotation() -> void:
	var tile := EdgeMatchTile.new([1, 2, 3, 4])
	tile.rotate_clockwise()
	_check(tile.get_edges() == [4, 1, 2, 3], "clockwise rotation maps west to north")

func _test_counter_clockwise_rotation() -> void:
	var tile := EdgeMatchTile.new([1, 2, 3, 4])
	tile.rotate_counter_clockwise()
	_check(tile.get_edges() == [2, 3, 4, 1], "counter-clockwise rotation maps east to north")

func _test_level_is_deterministic() -> void:
	var level := LevelCatalog.get_first_level()
	var first := level.create_scrambled_tiles()
	var second := level.create_scrambled_tiles()
	var same := true
	for i in range(first.size()):
		same = same and first[i].rotation_quarters == second[i].rotation_quarters
	_check(same, "level scramble is deterministic")

func _test_known_solution_validates() -> void:
	var level := LevelCatalog.get_first_level()
	var result: Dictionary = EdgeMatchValidator.new().validate(level.create_solution_tiles(), level.width, level.height)
	_check(bool(result.valid) and int(result.matched) == 4, "known 2x2 solution validates")

func _test_scramble_is_not_solved() -> void:
	var level := LevelCatalog.get_first_level()
	var result: Dictionary = EdgeMatchValidator.new().validate(level.create_scrambled_tiles(), level.width, level.height)
	_check(not bool(result.valid), "seeded starting board is unsolved")

func _test_validator_reports_partial_progress() -> void:
	var level := LevelCatalog.get_first_level()
	var tiles := level.create_solution_tiles()
	tiles[0].rotate_clockwise()
	var result: Dictionary = EdgeMatchValidator.new().validate(tiles, level.width, level.height)
	_check(not bool(result.valid) and int(result.total) == 4 and int(result.matched) < 4, "validator reports partial match count")
	_check(result.edge_matches.size() == 4 and result.edge_matches[0][0] == -1 and result.edge_matches[0][1] == 0 and result.edge_matches[0][2] == 0, "validator marks matching, mismatching and outer sides correctly")

func _test_all_levels_have_valid_solutions() -> void:
	var all_valid := LevelCatalog.get_level_count() == 3
	for index in range(LevelCatalog.get_level_count()):
		var level := LevelCatalog.get_level(index)
		if level == null:
			all_valid = false
			continue
		var result: Dictionary = EdgeMatchValidator.new().validate(level.create_solution_tiles(), level.width, level.height)
		all_valid = all_valid and bool(result.valid)
	_check(all_valid, "all three data-driven levels include a valid solution")

func _test_hint_planner_points_to_solution() -> void:
	var level := LevelCatalog.get_first_level()
	var tiles := level.create_scrambled_tiles()
	var planner := HintPlanner.new()
	var hint: Dictionary = planner.next_hint(tiles)
	var valid_hint := not hint.is_empty()
	if valid_hint:
		var index := int(hint.tile_index)
		var target_rotation := posmod(tiles[index].rotation_quarters + int(hint.clockwise_turns), 4)
		valid_hint = target_rotation == 0
	_check(valid_hint, "hint points to a tile turn sequence that reaches its authored solution")
	_check(planner.next_hint(level.create_solution_tiles()).is_empty(), "solved board has no hint")

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		failures += 1
		push_error("FAIL: " + description)
