extends SceneTree
## Corrige la textura de ojos de MakeHuman (iris casi rojo, blanco grisáceo) y
## arma una por personaje, con el color de los recuadros ROSTRO de la referencia:
##   godot --headless -s tools/ojos.gd
## Deja en assets/modelos/personajes_realistas/texturas/ ojos_marrones.png
## (castaño oscuro), ojos_grises.png (Nicolás: gris azulado) y ojos_valentina.png
## (avellana verdoso).

const CARPETA := "res://assets/modelos/personajes_realistas/texturas/"
## Iris: tono, factor de saturación y de brillo sobre el original.
const IRIS := {
	"ojos_marrones.png": [0.065, 0.75, 0.62],
	"ojos_grises.png": [0.56, 0.11, 0.75],
	# Valentina, textura 2: avellana verdoso apagado, como en la referencia en color.
	# (Con el gris oscuro de antes, bajo la luz del juego los ojos se veían casi negros.
	# Con saturación 0.6 y brillo 1.7, amarillo verdoso.)
	"ojos_valentina.png": [0.11, 0.42, 1.5],
}


func _init() -> void:
	for nombre: String in IRIS:
		var tono: float = IRIS[nombre][0]
		var saturacion: float = IRIS[nombre][1]
		var brillo: float = IRIS[nombre][2]
		var imagen := Image.load_from_file(CARPETA + "brown_eye.png")
		imagen.convert(Image.FORMAT_RGBA8)
		for y in imagen.get_height():
			for x in imagen.get_width():
				var c := imagen.get_pixel(x, y)
				if c.a < 0.5:
					continue
				if c.s > 0.45 and c.v > 0.03:
					# Iris (conserva el dibujo: solo cambia tono, saturación y brillo).
					c = Color.from_hsv(tono + 0.02 * (c.v - 0.25), c.s * saturacion, minf(c.v * brillo, 1.0), c.a)
				elif c.s < 0.25:
					# Blanco del ojo: más limpio y apenas cálido, pero no blanco
					# puro (dentro de la órbita casi siempre está en sombra).
					c = Color.from_hsv(0.07, maxf(c.s * 0.7, 0.06), minf(c.v * 0.85, 0.58), c.a)
				imagen.set_pixel(x, y, c)
		imagen.save_png(CARPETA + nombre)
	quit()
