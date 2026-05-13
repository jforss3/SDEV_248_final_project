extends CharacterBody2D
signal watered(position: Vector2)
signal water_changed(ratio: float)
@onready var _sprite: Sprite2D = $Sprite2D
@onready var _animation_player: AnimationPlayer = $AnimationPlayer
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
var speed: int = 150
enum states {IDLE, WALK, WATER}
var state = states.IDLE
var inventory: Array[Node] = []
var top_limit: float
var bottom_limit: float
var left_limit: float
var right_limit: float
var max_water: float = 100
var current_water: float = 100: set = set_water
var water_used: float = 10

func _physics_process(delta: float) -> void:
	get_input()
	move_and_slide()
	position.x = clamp(position.x, left_limit, right_limit)
	position.y = clamp(position.y, top_limit, bottom_limit)

func get_input() -> void:
	var up: bool = Input.is_action_pressed("up")
	var down: bool = Input.is_action_pressed("down")
	var left: bool = Input.is_action_pressed("left")
	var right: bool = Input.is_action_pressed("right")
	var water: bool = Input.is_action_just_pressed("water")
	
	# move player
	velocity = Vector2.ZERO
	if state != states.WATER:
		if up:
			velocity.y -= speed
		if down:
			velocity.y += speed
		if left:
			velocity.x -= speed
			_sprite.flip_h = true
		if right:
			velocity.x += speed
			_sprite.flip_h = false
	
	# change state
	if state == states.IDLE and velocity != Vector2.ZERO:
		change_state(states.WALK)
	if state == states.WALK and velocity == Vector2.ZERO:
		change_state(states.IDLE)
	if water and current_water >= water_used:
		change_state(states.WATER)

func set_limits(_top_limit: float, _bottom_limit: float,
_left_limit: float, _right_limit: float):
	var x_offset: float = _collision_shape.shape.size.x * scale.x / 2
	var y_offset: float = _collision_shape.shape.size.y * scale.y / 2
	top_limit = _top_limit + y_offset
	bottom_limit = _bottom_limit - y_offset
	left_limit = _left_limit + x_offset
	right_limit = _right_limit + x_offset

func change_state(new_state) -> void:
	state = new_state
	match state:
		states.IDLE:
			_animation_player.play("idle")
		states.WALK:
			_animation_player.play("walk")
		states.WATER:
			_animation_player.play("use_watering_can")
			current_water -= water_used

func set_water(amount: float) -> void:
	current_water = amount
	water_changed.emit(current_water / max_water)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "use_watering_can":
		watered.emit(position)
		change_state(states.IDLE)
