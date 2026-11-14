extends SceneTree
func _init() -> void:
	var im := Image.load_from_file("res://assets/modelos/personajes_realistas/texturas/brown_eye.png")
	print(im.get_format(), " ", im.get_size())
	for p in [Vector2i(955,955),Vector2i(720,300),Vector2i(720,120),Vector2i(660,240),Vector2i(100,100),Vector2i(640,300)]:
		print(p, im.get_pixelv(p))
	quit()
