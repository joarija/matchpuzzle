extends RefCounted
class_name HintPlanner

## Plans a direct move toward the authored solution without changing the board.
func next_hint(tiles: Array[EdgeMatchTile]) -> Dictionary:
	var best_index := -1
	var best_turns := 5
	for index in range(tiles.size()):
		var turns := posmod(-tiles[index].rotation_quarters, 4)
		if turns > 0 and turns < best_turns:
			best_index = index
			best_turns = turns
	if best_index < 0:
		return {}
	return {"tile_index": best_index, "clockwise_turns": best_turns}
