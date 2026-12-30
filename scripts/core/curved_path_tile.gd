extends RotatableTile
class_name CurvedPathTile

## Architectural placeholder only. Curved-path gameplay is intentionally not
## implemented in this milestone. See docs/curved_path_design.md.
var paths: Array[Dictionary] = []

func get_rotated_paths() -> Array:
	return []
