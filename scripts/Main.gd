extends Node3D
## Knight's Journey: click a tile and the knight tours the whole board once.

const BOARD_SIZE := 8
const TILE_SIZE := 2.0
const MOVE_DURATION := 0.5
const KNIGHT_Y := 0.5

const KNIGHT_OFFSETS := [
	Vector2i(1, 2), Vector2i(2, 1), Vector2i(2, -1), Vector2i(1, -2),
	Vector2i(-1, -2), Vector2i(-2, -1), Vector2i(-2, 1), Vector2i(-1, 2),
]

@onready var board = $Board
@onready var knight: Node3D = $Knight
@onready var camera: Camera3D = $Camera3D
@onready var sun: DirectionalLight3D = $DirectionalLight3D

var _animating := false
var _hovered_tile: Node = null


func _ready() -> void:
	_setup_camera()
	_setup_environment()


## Keep the camera locked to a true isometric view of the board.
func _process(_delta: float) -> void:
	camera.position = Vector3(13.0, 13.0, 13.0)
	camera.look_at(Vector3.ZERO, Vector3.UP)
	camera.current = true


## Place the camera in a true isometric position and aim it at the board centre.
func _setup_camera() -> void:
	camera.position = Vector3(13.0, 13.0, 13.0)
	camera.look_at(Vector3.ZERO, Vector3.UP)
	camera.current = true


func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()

	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.35, 0.55, 0.85)
	sky_material.sky_horizon_color = Color(0.78, 0.84, 0.92)
	sky_material.ground_bottom_color = Color(0.18, 0.2, 0.24)
	sky_material.ground_horizon_color = Color(0.62, 0.67, 0.74)
	sky.sky_material = sky_material

	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.6, 0.65, 0.75)
	environment.ambient_light_energy = 0.6
	world_environment.environment = environment
	add_child(world_environment)

	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true

	knight.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover()
		return
	if _animating:
		return
	if not (event is InputEventMouseButton):
		return
	var mouse_button := event as InputEventMouseButton
	if mouse_button.button_index != MOUSE_BUTTON_LEFT or not mouse_button.pressed:
		return

	var start_square := _board_position_from_mouse()
	if start_square.x < 0:
		return
	_start_tour(start_square)


## Highlight the tile currently under the mouse pointer.
func _update_hover() -> void:
	if _animating:
		_clear_hover()
		return

	var square := _board_position_from_mouse()
	var tile: Node = null

	if square.x >= 0:
		tile = board.tile_at(square)

	if tile == _hovered_tile:
		return

	_clear_hover()
	_hovered_tile = tile
	if _hovered_tile != null:
		_hovered_tile.set_hovered(true)


func _clear_hover() -> void:
	if _hovered_tile == null:
		return
	_hovered_tile.set_hovered(false)
	_hovered_tile = null


## Cast a ray from the camera through the cursor onto the y = 0 plane.
## Returns board coordinates, or Vector2i(-1, -1) when the click missed the board.
func _board_position_from_mouse() -> Vector2i:
	var mouse_position := get_viewport().get_mouse_position()
	var origin := camera.project_ray_origin(mouse_position)
	var direction := camera.project_ray_normal(mouse_position)

	var intersection = Plane(Vector3.UP, 0.0).intersects_ray(origin, direction)
	if intersection == null:
		return Vector2i(-1, -1)

	var local_point: Vector3 = board.to_local(intersection)
	var half_extent := BOARD_SIZE * TILE_SIZE * 0.5
	var x := int(floor((local_point.x + half_extent) / TILE_SIZE))
	var y := int(floor((local_point.z + half_extent) / TILE_SIZE))

	if x < 0 or x >= BOARD_SIZE or y < 0 or y >= BOARD_SIZE:
		return Vector2i(-1, -1)
	return Vector2i(x, y)


func _start_tour(start_square: Vector2i) -> void:
	var tour := _compute_tour(start_square)
	if tour.is_empty():
		return

	_animating = true
	_clear_hover()
	board.reset()

	knight.position = board.world_position_of(tour[0]) + Vector3.UP * KNIGHT_Y
	knight.visible = true
	board.tile_at(tour[0]).mark()

	for index in range(1, tour.size()):
		var target: Vector3 = board.world_position_of(tour[index]) + Vector3.UP * KNIGHT_Y
		await knight.hop_to(target, MOVE_DURATION)
		board.tile_at(tour[index]).mark()

	_animating = false


## Warnsdorff's rule with backtracking: always yields a full 64-square tour.
func _compute_tour(start_square: Vector2i) -> Array:
	var visited := {}
	var path: Array = []
	_search(start_square, visited, path)
	return path


func _search(square: Vector2i, visited: Dictionary, path: Array) -> bool:
	visited[square] = true
	path.append(square)

	if path.size() == BOARD_SIZE * BOARD_SIZE:
		return true

	for candidate in _candidates(square, visited):
		if _search(candidate, visited, path):
			return true

	path.pop_back()
	visited.erase(square)
	return false


## Unvisited squares reachable from `square`, ordered by onward degree (Warnsdorff).
func _candidates(square: Vector2i, visited: Dictionary) -> Array:
	var options: Array = []
	for offset in KNIGHT_OFFSETS:
		var next: Vector2i = square + offset
		if not _on_board(next) or visited.has(next):
			continue
		options.append({
			"square": next,
			"degree": _onward_degree(next, visited),
			"index": next.y * BOARD_SIZE + next.x,
		})

	options.sort_custom(_compare_options)

	var result: Array = []
	for option in options:
		result.append(option["square"])
	return result


## How many unvisited squares can be reached from `square`.
func _onward_degree(square: Vector2i, visited: Dictionary) -> int:
	var degree := 0
	for offset in KNIGHT_OFFSETS:
		var next: Vector2i = square + offset
		if _on_board(next) and not visited.has(next):
			degree += 1
	return degree


func _compare_options(a: Dictionary, b: Dictionary) -> bool:
	if a["degree"] == b["degree"]:
		return a["index"] < b["index"]
	return a["degree"] < b["degree"]


func _on_board(square: Vector2i) -> bool:
	return square.x >= 0 and square.x < BOARD_SIZE \
		and square.y >= 0 and square.y < BOARD_SIZE
