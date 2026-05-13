extends StaticBody2D
signal grown
@onready var _sprite: Sprite2D = $Sprite2D
@onready var _coll_shape: CollisionShape2D = $CollisionShape2D
var age: int = 0
var tree_sizes: Array[int] = []
var seed_locations: Array[Marker2D] = []

func _ready() -> void:
	_sprite.frame = 0

func grow() -> void:
	if age < 2:
		age += 1
		_sprite.frame += 1
		_coll_shape.shape.radius = tree_sizes[age]
		grown.emit()

func reproduce() -> void:
	var spawn_point: Marker2D = seed_locations.pick_random()
