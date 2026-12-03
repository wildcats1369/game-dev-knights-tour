extends Area3D
## A single square of the chess board.
## The mesh and starting colour live in Board.tscn so the checkerboard is visible
## in the editor; the script handles hover highlighting and the green trail.

const TRAIL_COLOR := Color(0.3, 0.8, 0.3)
const HOVER_COLOR := Color(1.0, 0.85, 0.2)

## Board coordinates of this square, in the range 0..7 on both axes.
var board_position := Vector2i.ZERO

@onready var _mesh: MeshInstance3D = $MeshInstance3D

var _material: StandardMaterial3D
var _base_color := Color.WHITE
var _marked := false
var _hovered := false


func _ready() -> void:
	# Give every tile its own material so marking one never affects the others.
	_material = _mesh.material_override.duplicate()
	_mesh.material_override = _material
	_base_color = _material.albedo_color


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
		_material.albedo_color = _base_color
