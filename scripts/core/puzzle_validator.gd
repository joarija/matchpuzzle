extends RefCounted
class_name PuzzleValidator

## Validator contract shared by future puzzle types.
func validate(_tiles: Array, _width: int, _height: int) -> Dictionary:
	return {"valid": false, "message": "Validator not implemented."}
