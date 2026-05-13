extends Area2D
signal grown
@onready var _sprite: Sprite2D = $Sprite2D
@onready var _timer: Timer = $Timer
enum {HELD, PLACED}
var state = PLACED
var species: set = set_species

func _ready() -> void:
	pickup_cooldown(2)

func pickup_cooldown(time: float) -> void:
	set_deferred("monitoring", false)
	await get_tree().create_timer(time).timeout
	set_deferred("monitoring", true)

func change_state(new_state):
	state = new_state
	match state:
		HELD:
			_timer.paused = true
		PLACED:
			_timer.paused = false

func set_species(_species: String) -> void:
	species = _species
	match species:
		"birch":
			_sprite.frame = 2
		"oak":
			_sprite.frame = 0
		"spruce":
			_sprite.frame = 1

func _on_timer_timeout() -> void:
	grown.emit(species)

func _on_area_entered(area: Area2D) -> void:
	change_state(HELD)
