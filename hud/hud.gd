extends CanvasLayer
@onready var _water_bar = $water_bar

func update_water(ratio: float) -> void:
	_water_bar.value = ratio
