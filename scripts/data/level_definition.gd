extends RefCounted
class_name LevelDefinition

var level_id: String
var title: String
var width: int
var height: int
var seed: int
var solved_edges: Array

func _init(data: Dictionary) -> void:
	level_id = str(data.get("id", ""))
	title = str(data.get("title", ""))
	width = int(data.get("width", 0))
	height = int(data.get("height", 0))
	seed = int(data.get("seed", 0))
	solved_edges = data.get("solved_edges", []).duplicate(true)

func create_scrambled_tiles() -> Array[EdgeMatchTile]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var result: Array[EdgeMatchTile] = []
	for edge_ids in solved_edges:
		result.append(EdgeMatchTile.new(edge_ids, rng.randi_range(0, 3)))
	if result.all(func(tile: EdgeMatchTile) -> bool: return tile.rotation_quarters == 0):
		result[0].set_rotation(1)
	return result

func create_solution_tiles() -> Array[EdgeMatchTile]:
	var result: Array[EdgeMatchTile] = []
	for edge_ids in solved_edges:
		result.append(EdgeMatchTile.new(edge_ids, 0))
	return result
