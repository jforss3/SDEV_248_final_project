extends CharacterBody2D
signal eaten(position: Vector2)
@onready var _sprite: Sprite2D = $Sprite2D
@onready var _animation_player: AnimationPlayer = $AnimationPlayer
@export var speed: int = 60
@export var health: int = 1
enum states {WALK, GRAZE, DEAD}
var state = states.WALK
enum directions {UP, DOWN, LEFT, RIGHT}
var direction = directions.RIGHT

func _ready() -> void:
	show()
	_animation_player.play("walk")

func _physics_process(delta: float) -> void:
	match direction:
		directions.UP:
			velocity = Vector2(0, -speed)
		directions.DOWN:
			velocity = Vector2(0, speed)
		directions.LEFT:
			velocity = Vector2(-speed, 0)
		directions.RIGHT:
			velocity = Vector2(speed, 0)
	
	var collision: KinematicCollision2D = move_and_collide(velocity * delta)
	if collision:
		var collider: Object = collision.get_collider()
		if collider.name == "hero":
			collider.take_damage()
		change_dir()

func change_dir() -> void:
	var valid_states: Array = directions.values()
	valid_states.erase(direction)
	direction = valid_states.pick_random()
	if direction == directions.LEFT:
		_sprite.flip_h = false
	if direction == directions.RIGHT:
		_sprite.flip_h = true

func change_state(new_state) -> void:
	state = new_state
	match state:
		states.WALK:
			_animation_player.play("walk")
		states.GRAZE:
			_animation_player.play("graze")
		states.DEAD:
			_animation_player.play("die")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"graze":
			eaten.emit(position)
			change_state(states.WALK)
		"die":
			queue_free()
