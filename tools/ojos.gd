extends SceneTree
## Corrige la textura de ojos de MakeHuman (iris casi rojo, blanco grisáceo):
##   godot --headless -s tools/ojos.gd
## Deja assets/modelos/personajes_realistas/texturas/ojos_marrones.png.

const CARPETA := "res://assets/modelos/personajes_realistas/texturas/"


func _init() -> void:
	var imagen := Image.load_from_file(CARPETA + "brown_eye.png")
	imagen.convert(Image.FORMAT_RGBA8)
	for y in imagen.get_height():
		for x in imagen.get_width():
			var c := imagen.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if c.s > 0.45 and c.v > 0.03:
				# Iris: de rojo a marrón avellana, un poco más claro.
				c = Color.from_hsv(0.075 + 0.02 * (c.v - 0.25), c.s * 0.65, minf(c.v * 1.15, 1.0), c.a)
			elif c.s < 0.25:
				# Blanco del ojo: más limpio y apenas cálido.
				c = Color.from_hsv(0.08, c.s * 0.6, minf(c.v * 1.22, 0.9), c.a)
			imagen.set_pixel(x, y, c)
	imagen.save_png(CARPETA + "ojos_marrones.png")
	quit()
