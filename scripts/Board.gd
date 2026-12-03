extends Node3D
## The 8x8 grid. The 64 tiles are placed in Board.tscn so they are visible in the editor.

const BOARD_SIZE := 8
const TILE_SIZE := 2.0

var tiles: Array = []

var _by_position := {}


func _ready() -> void:
	for child in get_children():
		if child is Area3D:
			child.board_position = world_to_board(child.position)
			tiles.append(child)
			_by_position[child.board_position] = child


## Convert board coordinates to the centre of that tile in world space.
func world_position_of(board_position: Vector2i) -> Vector3:
	var offset := (BOARD_SIZE - 1) / 2.0
	return Vector3(
		(board_position.x - offset) * TILE_SIZE,
		0.0,
		(board_position.y - offset) * TILE_SIZE
	)


## Convert a tile's world position back to board coordinates.
func world_to_board(world_position: Vector3) -> Vector2i:
	var offset := (BOARD_SIZE - 1) / 2.0
	return Vector2i(
		int(round(world_position.x / TILE_SIZE + offset)),
		int(round(world_position.z / TILE_SIZE + offset))
	)


## Return the tile at `board_position`, or null when out of bounds.
func tile_at(board_position: Vector2i) -> Node:
	return _by_position.get(board_position)


## Clear every green trail marker.
func reset() -> void:
	for tile in tiles:
		tile.reset()