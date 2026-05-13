extends Node2D
@onready var _tile_layer: TileMapLayer = $TileMapLayer
@onready var _player: CharacterBody2D = $player
@onready var _camera: Camera2D = $player/Camera2D
var source_id: int = 0

func _ready() -> void:
	# get map boundary
	var map_size: Rect2i = _tile_layer.get_used_rect()
	var tile_size: Vector2i = _tile_layer.tile_set.tile_size
	var top_limit = map_size.position.y * tile_size.y
	var bottom_limit = map_size.end.y * tile_size.y
	var left_limit = map_size.position.x * tile_size.x
	var right_limit = map_size.end.x * tile_size.x
	
	# limit player movement
	_player.set_limits(top_limit, bottom_limit, left_limit, right_limit)
	_camera.limit_top = top_limit
	_camera.limit_bottom = bottom_limit
	_camera.limit_left = left_limit
	_camera.limit_right = right_limit

func get_tile_coords(_position: Vector2) -> Vector2i:
	var local_position: Vector2 = _tile_layer.to_local(_position)
	return _tile_layer.local_to_map(local_position)

func get_tile_name(tile_coords: Vector2i) -> String:
	var atlas_coords: Vector2i = _tile_layer.get_cell_atlas_coords(tile_coords)
	var tile_name: String
	match atlas_coords:
		Vector2i(0, 0):
			tile_name = "dirt"
		Vector2i(1, 0):
			tile_name = "mud"
		Vector2i(0, 1):
			tile_name = "grass_1"
		Vector2i(1, 1):
			tile_name = "grass_2"
		Vector2i(0, 2):
			tile_name = "grass_3"
		Vector2i(1, 2):
			tile_name = "grass_4"
	return tile_name

func create_mud(_position: Vector2) -> void:
	var coords = get_tile_coords(_position)
	if get_tile_name(coords) == "dirt":
		_tile_layer.set_cell(coords, 0, Vector2i(1, 0))

func grow_grass(tile_coords: Vector2i) -> void:
	var tile_name = get_tile_name(tile_coords)
	match tile_name:
		"mud":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(0, 1))
		"grass_1":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(1, 1))
		"grass_2":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(0, 2))
		"grass_3":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(1, 2))

func grass_eaten(_position: Vector2) -> void:
	var tile_coords = get_tile_coords(_position)
	var tile_name = get_tile_name(tile_coords)
	match tile_name:
		"grass_1":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(1, 0))
		"grass_2":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(0, 1))
		"grass_3":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(1, 1))
		"grass_4":
			_tile_layer.set_cell(tile_coords, 0, Vector2i(0, 2))

func _on_timer_timeout() -> void:
	for tile_coords in _tile_layer.get_used_cells():
		if (get_tile_name(tile_coords) not in ["dirt", "grass_4"]):
			grow_grass(tile_coords)
