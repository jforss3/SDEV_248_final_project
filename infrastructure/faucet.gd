extends StaticBody2D

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.name == "player":
		print("filled")
		area.set_water(area.max_water)
