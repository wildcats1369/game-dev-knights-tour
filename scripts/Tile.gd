extends Area3D
class_name Tile

## A single square of the chess board.
## Give this tile its base colour with `tile_color` (red or black) before it
## enters the tree. Hover highlighting and the green trail are drawn on top.
## RedTile and BlackTile inherit this scene and supply their own colour/material.

const TRAIL_COLOR := Color(0.3, 0.8, 0.3)
const HOVER_COLOR := Color(1.0, 0.85, 0.2)

## Base colour of this square — red or black.
@export var tile_color: Color = Color(0.85, 0.85, 0.82, 1)

## Board coordinates of this square, in the range 0..7 on both axes.
var board_position := Vector2i.ZERO

@onready var _mesh: MeshInstance3D = $MeshInstance3D

var _material: StandardMaterial3D
var _marked := false
var _hovered := false


func _ready() -> void:
	# Every tile owns its material so marking one square never recolours another.
	# material_override may be shared (e.g. a .tres) or missing; duplicate it
	# before touching it so the source resource stays pristine.
	var source := _mesh.material_override
	if source == null:
		source = StandardMaterial3D.new()
	_material = source.duplicate()
	_mesh.material_override = _material
	_material.albedo_color = tile_color


## Highlight the tile under the mouse pointer.
func set_hovered(value: bool) -> void:
	if _hovered == value:
		return
	_hovered = value
	_refresh_color()


## Paint the tile green to record that the knight has visited it.
func mark() -> void:
	if _marked:
		return
	_marked = true
	_refresh_color()


## Return the tile to its original red or black colour.
func reset() -> void:
	_marked = false
	_refresh_color()


func _refresh_color() -> void:
	if _hovered:
		_material.albedo_color = HOVER_COLOR
	elif _marked:
		_material.albedo_color = TRAIL_COLOR
	else:
		_material.albedo_color = tile_color
