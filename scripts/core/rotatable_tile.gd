extends RefCounted
class_name RotatableTile

## Shared contract for puzzle tiles. Concrete tile models define their own
## directional data and validator semantics while retaining this rotation API.
var rotation_quarters: int = 0

func rotate_clockwise() -> void:
	rotation_quarters = posmod(rotation_quarters + 1, 4)

func rotate_counter_clockwise() -> void:
	rotation_quarters = posmod(rotation_quarters - 1, 4)

func set_rotation(quarters: int) -> void:
	rotation_quarters = posmod(quarters, 4)

func rotated_edges(base_edges: Array) -> Array:
	var result := base_edges.duplicate()
	for _step in range(rotation_quarters):
		var old_north = result[0]
		result[0] = result[3]
		result[3] = result[2]
		result[2] = result[1]
		result[1] = old_north
	return result
