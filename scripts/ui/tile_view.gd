extends Control
class_name TileView

signal tile_pressed

const TILE_FACE := Color("#FFF9EF")
const TILE_SHADOW := Color("#DECFBC")
const CENTER_MARK := Color("#EADCC9")
const EDGE_COLORS := {
	1: Color("#C76B4A"),
	2: Color("#548B83"),
	3: Color("#D9AD55"),
	4: Color("#9BAA83")
}

var tile: EdgeMatchTile
var is_complete := false
var hint_highlighted := false
var input_enabled := true
var matched_edges: Array = [-1, -1, -1, -1]
var _display_edges: Array = []
var _visual_rotation := 0.0
var _turns_queued := 0
var _is_animating := false

func setup(tile_model: EdgeMatchTile) -> void:
	tile = tile_model
	_display_edges = tile.get_edges()
	custom_minimum_size = Vector2(208, 208)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func animate_clockwise_turn() -> void:
	if tile == null:
		return
	tile.rotate_clockwise()
	_turns_queued += 1
	if not _is_animating:
		_start_next_turn()

func _start_next_turn() -> void:
	if _turns_queued <= 0:
		return
	_turns_queued -= 1
	_is_animating = true
	_visual_rotation = 0.0
	var turn := create_tween()
	turn.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	turn.tween_method(_set_visual_rotation, 0.0, PI * 0.5, 0.18)
	var press := create_tween()
	press.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	press.tween_property(self, "scale", Vector2(0.965, 0.965), 0.07)
	press.tween_property(self, "scale", Vector2.ONE, 0.11)
	turn.tween_callback(_finish_visual_turn)

func _set_visual_rotation(value: float) -> void:
	_visual_rotation = value
	queue_redraw()

func _finish_visual_turn() -> void:
	_display_edges = [_display_edges[3], _display_edges[0], _display_edges[1], _display_edges[2]]
	_visual_rotation = 0.0
	_is_animating = false
	queue_redraw()
	if _turns_queued > 0:
		_start_next_turn()

func _gui_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tile_pressed.emit()
		accept_event()
	if event is InputEventScreenTouch and event.pressed:
		tile_pressed.emit()
		accept_event()

func _draw() -> void:
	if tile == null:
		return
	var rect := Rect2(Vector2(5, 5), size - Vector2(10, 10))
	var center := size * 0.5
	draw_set_transform(center, _visual_rotation, Vector2.ONE)
	var card := StyleBoxFlat.new()
	card.bg_color = TILE_FACE
	card.border_color = Color("#EFE3D2")
	card.set_border_width_all(1)
	card.set_corner_radius_all(18)
	card.shadow_color = Color("#40352E", 0.16)
	card.shadow_size = 4
	card.shadow_offset = Vector2(0, 4)
	draw_style_box(card, rect)

	var side := minf(rect.size.x, rect.size.y)
	var half := side * 0.5
	var edge_width := side * 0.42
	var band_depth := side * 0.21
	var top_shape := PackedVector2Array([
		Vector2(-edge_width, -half),
		Vector2(edge_width, -half),
		Vector2(side * 0.21, -half + band_depth),
		Vector2(-side * 0.21, -half + band_depth)
	])
	for edge_index in range(4):
		var color_id: int = int(_display_edges[edge_index])
		var edge_color: Color = EDGE_COLORS.get(color_id, Color("#D5C8B8"))
		draw_set_transform(center, _visual_rotation + float(edge_index) * PI * 0.5, Vector2.ONE)
		draw_colored_polygon(top_shape, edge_color)
	draw_set_transform(center, 0.0, Vector2.ONE)
	# The center mark belongs to the tile face. The asymmetric colour wedges
	# make the square's quarter-turn readable while the board cell stays fixed.
	draw_circle(Vector2.ZERO, side * 0.06, CENTER_MARK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if hint_highlighted:
		var hint_border := StyleBoxFlat.new()
		hint_border.bg_color = Color.TRANSPARENT
		hint_border.border_color = Color("#D9AD55")
		hint_border.set_border_width_all(5)
		hint_border.set_corner_radius_all(19)
		draw_style_box(hint_border, rect.grow(-1))
	# Status marks stay anchored to board seams while the coloured tile turns.
	for edge_index in range(4):
		var state: int = matched_edges[edge_index] if edge_index < matched_edges.size() else -1
		if state < 0:
			continue
		var position: Vector2 = center + [Vector2(0, -size.y * 0.5 + 10), Vector2(size.x * 0.5 - 10, 0), Vector2(0, size.y * 0.5 - 10), Vector2(-size.x * 0.5 + 10, 0)][edge_index]
		var marker_color := Color("#548B83") if state == 1 else Color("#C76B4A")
		draw_circle(position, 8, Color("#FFF9EF"))
		if state == 1:
			draw_circle(position, 5, marker_color)
		else:
			draw_line(position + Vector2(-3, -3), position + Vector2(3, 3), marker_color, 2.5, true)
			draw_line(position + Vector2(3, -3), position + Vector2(-3, 3), marker_color, 2.5, true)
