extends RotatableTile
class_name EdgeMatchTile

## Edge order is N, E, S, W. Integer IDs are palette indices; zero is a
## valid edge colour too, so every tile always has four coloured edges.
var edges: Array[int] = [0, 0, 0, 0]

func _init(edge_ids: Array = [], initial_rotation: int = 0) -> void:
	if edge_ids.size() == 4:
		edges.assign(edge_ids)
	set_rotation(initial_rotation)

func get_edges() -> Array:
	return rotated_edges(edges)
