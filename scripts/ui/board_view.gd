extends GridContainer
class_name BoardView

signal tile_rotated(index: int)
var tile_views: Array[TileView] = []

func setup(tiles: Array[EdgeMatchTile], width: int) -> void:
	for child in get_children():
		child.queue_free()
	tile_views.clear()
	columns = width
	for index in range(tiles.size()):
		var view := TileView.new()
		view.setup(tiles[index])
		view.tile_pressed.connect(_on_tile_pressed.bind(index))
		add_child(view)
		tile_views.append(view)
	for view in tile_views:
		view.input_enabled = true

func refresh() -> void:
	for view in tile_views:
		view.queue_redraw()

func rotate_tile(index: int) -> void:
	if index < 0 or index >= tile_views.size():
		return
	tile_views[index].animate_clockwise_turn()

func apply_validation(edge_matches: Array, complete: bool) -> void:
	for index in range(tile_views.size()):
		tile_views[index].matched_edges = edge_matches[index] if index < edge_matches.size() else [-1, -1, -1, -1]
		tile_views[index].is_complete = complete
		tile_views[index].input_enabled = not complete
		tile_views[index].queue_redraw()

func set_complete(value: bool) -> void:
	for view in tile_views:
		view.is_complete = value
		view.queue_redraw()

func set_hint_highlighted(index: int) -> void:
	for tile_index in range(tile_views.size()):
		tile_views[tile_index].hint_highlighted = tile_index == index
		tile_views[tile_index].queue_redraw()

func _on_tile_pressed(index: int) -> void:
	tile_rotated.emit(index)
