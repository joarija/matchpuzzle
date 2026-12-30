extends PuzzleValidator
class_name EdgeMatchValidator

func validate(tiles: Array, width: int, height: int) -> Dictionary:
	if width <= 0 or height <= 0 or tiles.size() != width * height:
		return {"valid": false, "matched": 0, "total": 0, "message": "Board data is incomplete.", "edge_matches": []}
	var matched := 0
	var total := width * (height - 1) + height * (width - 1)
	var edge_matches: Array[Array] = []
	for _index in range(tiles.size()):
		edge_matches.append([-1, -1, -1, -1])
	for y in range(height):
		for x in range(width):
			var tile: EdgeMatchTile = tiles[y * width + x]
			var edges: Array = tile.get_edges()
			if x < width - 1:
				edge_matches[y * width + x][1] = 0
				edge_matches[y * width + x + 1][3] = 0
				var east_tile: EdgeMatchTile = tiles[y * width + x + 1]
				if edges[1] == east_tile.get_edges()[3]:
					matched += 1
					edge_matches[y * width + x][1] = 1
					edge_matches[y * width + x + 1][3] = 1
			if y < height - 1:
				edge_matches[y * width + x][2] = 0
				edge_matches[(y + 1) * width + x][0] = 0
				var south_tile: EdgeMatchTile = tiles[(y + 1) * width + x]
				if edges[2] == south_tile.get_edges()[0]:
					matched += 1
					edge_matches[y * width + x][2] = 1
					edge_matches[(y + 1) * width + x][0] = 1
	var is_valid := matched == total
	var message := "All %d connections match!" % total if is_valid else "%d of %d connections match." % [matched, total]
	return {"valid": is_valid, "matched": matched, "total": total, "message": message, "edge_matches": edge_matches}
