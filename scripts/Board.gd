extends Node3D

## The 8x8 grid. Each square is an instance of either RedTile or BlackTile —
## inherited scenes of the base Tile, so red and black reuse the exact same
## Tile.tscn / Tile.gd with only the colour differing.

const BOARD_SIZE := 8
const TILE_SIZE := 2.0

@export var red_tile_scene: PackedScene
@export var black_tile_scene: PackedScene

var tiles: Array[Tile] = []

var _by_position := {}


func _ready() -> void:
	# Remove any tiles placed in Board.tscn so code-generated ones are not doubled.
	for child in get_children():
		if child is Area3D:
			child.queue_free()

	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			var tile_scene: PackedScene
			if (x + y) % 2 == 0:
				tile_scene = black_tile_scene
			else:
				tile_scene = red_tile_scene
			var tile := tile_scene.instantiate()
			tile.position = world_position_of(Vector2i(x, y))
			tile.board_position = Vector2i(x, y)
			add_child(tile)
			tiles.append(tile)
			_by_position[Vector2i(x, y)] = tile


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
func tile_at(board_position: Vector2i) -> Tile:
	return _by_position.get(board_position)


## Clear every green trail marker.
func reset() -> void:
	for tile in tiles:
		tile.reset()
