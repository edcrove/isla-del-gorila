extends SceneTree
func _initialize() -> void:
	var c := Curve.new()
	c.max_value = 3.0
	c.add_point(Vector2(0.0, 0.35))
	c.add_point(Vector2(0.4, 1.4))
	c.add_point(Vector2(1.0, 2.6))
	print("puntos ", c.point_count, " max ", c.max_value, " muestras ", c.sample(0.0), " ", c.sample(0.5), " ", c.sample(1.0))
	quit()
