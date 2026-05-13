extends "res://trees/tree.gd"
@onready var  _spawn_points = $seed_spawn_points

func _ready() -> void:
	tree_sizes = [170, 220, 295]
	seed_locations.append_array(_spawn_points.get_children())
	_coll_shape.shape.radius = tree_sizes[age]
