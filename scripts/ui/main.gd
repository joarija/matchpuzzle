extends Control

const BG := Color("#F5EBDD")
const INK := Color("#40352E")
const MUTED := Color("#766B60")
const ACCENT := Color("#548B83")
const BoardViewScript = preload("res://scripts/ui/board_view.gd")
const EdgeValidator = preload("res://scripts/core/edge_match_validator.gd")
const HintPlanner = preload("res://scripts/core/hint_planner.gd")

class MidnightBackdrop extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), BG, true)

var level: LevelDefinition
var tiles: Array[EdgeMatchTile] = []
var validator := EdgeMatchValidator.new()
var status_label: Label
var board: BoardView
var start_button: Button
var reset_button: Button
var hint_button: Button
var started := false
var level_index := 0
var hinted_tile_index := -1
var hint_planner = HintPlanner.new()
var completion_recorded := false

func _ready() -> void:
	_build_ui()
	show_title()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_progress()

func _build_ui() -> void:
	var background := MidnightBackdrop.new()
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(layout)
	var title := _label("Perfectly Aligned", 46, INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var display_font := SystemFont.new()
	display_font.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Book Antiqua"])
	title.add_theme_font_override("font", display_font)
	layout.add_child(title)
	var subtitle := _label("A   /   EDGE TILES", 20, INK)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	status_label = _label("MATCH COLOURS ACROSS EACH GAP.", 17, MUTED)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size.y = 44
	layout.add_child(status_label)
	var board_center := CenterContainer.new()
	board_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(board_center)
	board = BoardViewScript.new()
	board.add_theme_constant_override("h_separation", 8)
	board.add_theme_constant_override("v_separation", 8)
	board.tile_rotated.connect(_rotate_tile)
	board_center.add_child(board)
	start_button = _button("START PUZZLE", true)
	start_button.pressed.connect(start_puzzle)
	layout.add_child(start_button)
	reset_button = _button("RESET PUZZLE", false)
	reset_button.pressed.connect(reset_puzzle)
	hint_button = _button("HINT · 2", false)
	hint_button.pressed.connect(_use_hint)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 12)
	action_row.add_child(reset_button)
	action_row.add_child(hint_button)
	reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(action_row)
	var hint := _label("TAP A TILE TO ROTATE IT", 18, MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(hint)

func show_title() -> void:
	status_label.text = "MATCH COLOURS ACROSS EACH GAP."
	start_button.visible = true
	reset_button.visible = false
	hint_button.visible = false
	var preview_level: LevelDefinition = LevelCatalog.get_first_level()
	if preview_level != null:
		board.setup(preview_level.create_solution_tiles(), preview_level.width)
		board.visible = true
	else:
		board.visible = false

func start_puzzle() -> void:
	SaveStore.ensure_welcome_hints()
	level_index = _first_unfinished_level_index()
	level = LevelCatalog.get_level(level_index)
	if level == null:
		status_label.text = "LEVEL DATA COULD NOT LOAD"
		return
	tiles = level.create_scrambled_tiles()
	var saved_rotations: Array[int] = []
	if not SaveStore.completed_levels.has(level.level_id):
		saved_rotations = SaveStore.get_saved_rotations(level.level_id, tiles.size())
	if not saved_rotations.is_empty():
		for index in range(tiles.size()):
			tiles[index].set_rotation(saved_rotations[index])
	started = true
	completion_recorded = false
	hinted_tile_index = -1
	board.setup(tiles, level.width)
	board.visible = true
	start_button.visible = false
	reset_button.visible = true
	hint_button.visible = true
	_update_hint_button()
	_validate_board()

func reset_puzzle() -> void:
	if not started:
		show_title()
		return
	tiles = level.create_scrambled_tiles()
	hinted_tile_index = -1
	board.set_hint_highlighted(-1)
	board.setup(tiles, level.width)
	completion_recorded = false
	_validate_board()

func _rotate_tile(index: int) -> void:
	if not started or index < 0 or index >= tiles.size():
		return
	hinted_tile_index = -1
	board.set_hint_highlighted(-1)
	board.rotate_tile(index)
	_validate_board()

func _validate_board() -> void:
	var result: Dictionary = validator.validate(tiles, level.width, level.height)
	status_label.text = str(result.message).to_upper()
	board.apply_validation(result.edge_matches, bool(result.valid))
	if bool(result.valid):
		if not completion_recorded:
			SaveStore.mark_completed(level.level_id)
			completion_recorded = true
			status_label.text = "ALL CONNECTIONS ALIGNED. +1 HINT EARNED."
			start_button.text = "NEXT PUZZLE" if level_index + 1 < LevelCatalog.get_level_count() else "PLAY AGAIN"
			start_button.visible = true
			reset_button.visible = false
			hint_button.visible = false
	_save_progress()
	_update_hint_button()

func _use_hint() -> void:
	if not started or completion_recorded:
		return
	var hint: Dictionary = hint_planner.next_hint(tiles)
	if hint.is_empty():
		status_label.text = "NO TILE TURN HINT AVAILABLE. CHECK THE MATCH MARKS."
		return
	if not SaveStore.spend_hint():
		status_label.text = "NO HINTS LEFT. COMPLETE A PUZZLE TO EARN ONE."
		_update_hint_button()
		return
	hinted_tile_index = int(hint.tile_index)
	board.set_hint_highlighted(hinted_tile_index)
	var positions := ["TOP LEFT", "TOP RIGHT", "BOTTOM LEFT", "BOTTOM RIGHT"]
	var turns := int(hint.clockwise_turns)
	status_label.text = "HINT: TURN %s CLOCKWISE %d %s." % [positions[hinted_tile_index], turns, "TIME" if turns == 1 else "TIMES"]
	_update_hint_button()

func _first_unfinished_level_index() -> int:
	if SaveStore.last_level_id != "" and not SaveStore.completed_levels.has(SaveStore.last_level_id):
		var saved_index := LevelCatalog.get_index_for_id(SaveStore.last_level_id)
		if saved_index >= 0:
			return saved_index
	for index in range(LevelCatalog.get_level_count()):
		var candidate := LevelCatalog.get_level(index)
		if candidate != null and not SaveStore.completed_levels.has(candidate.level_id):
			return index
	return 0

func _update_hint_button() -> void:
	if hint_button != null:
		hint_button.text = "HINT · %d" % SaveStore.hint_credits

func _save_progress() -> void:
	if not started or level == null:
		return
	var values: Array[int] = []
	for tile in tiles:
		values.append(tile.rotation_quarters)
	SaveStore.save_level(level.level_id, values)

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 0)
	return label

func _button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 58)
	button.add_theme_font_size_override("font_size", 25)
	button.add_theme_color_override("font_color", Color("#FFF9EF") if primary else INK)
	button.add_theme_color_override("font_hover_color", Color("#FFF9EF") if primary else ACCENT)
	var normal_fill := ACCENT if primary else Color("#F5EBDD")
	var hover_fill := Color("#619990") if primary else Color("#EFE3D2")
	button.add_theme_stylebox_override("normal", _button_style(normal_fill, ACCENT if primary else Color("#D9CBB8")))
	button.add_theme_stylebox_override("hover", _button_style(hover_fill, Color("#487B74") if primary else ACCENT))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#487B74") if primary else Color("#EADCC9"), Color("#487B74") if primary else ACCENT))
	return button

func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 18
	style.content_margin_right = 18
	return style
