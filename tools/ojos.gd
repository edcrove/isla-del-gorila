extends SceneTree
## Corrige la textura de ojos de MakeHuman (iris casi rojo, blanco grisáceo) y
## arma una por personaje, con el color de los recuadros ROSTRO de la referencia:
##   godot --headless -s tools/ojos.gd
## Deja en assets/modelos/personajes_realistas/texturas/ ojos_marrones.png
## (castaño oscuro), ojos_grises.png (Nicolás: gris azulado) y ojos_valentina.png
## (avellana verdoso).

const CARPETA := "res://assets/modelos/personajes_realistas/texturas/"
## Iris: tono, factor de saturación y de brillo sobre el original y, opcional,
## cuánto se agranda el iris (con la pupila) desde su centro.
const IRIS := {
	"ojos_marrones.png": [0.065, 0.75, 0.62],
	"ojos_grises.png": [0.56, 0.11, 0.75],
	# Valentina, textura 2: avellana verdoso apagado, como en la referencia en color.
	# (Con el gris oscuro de antes, bajo la luz del juego los ojos se veían casi negros.
	# Con saturación 0.6 y brillo 1.7, amarillo verdoso.)
	# Cabeza envuelta, textura 2: marrón miel como en la referencia en color e iris 22 % más
	# grande (con la abertura nueva del ojo se veía blanco alrededor). (Textura 2 anterior:
	# avellana verdoso 0.11, 0.42, 1.5, que en el juego se veía verde amarillento.)
	"ojos_valentina.png": [0.075, 0.62, 1.2, 1.22],
}


func _init() -> void:
	for nombre: String in IRIS:
		var tono: float = IRIS[nombre][0]
		var saturacion: float = IRIS[nombre][1]
		var brillo: float = IRIS[nombre][2]
		var imagen := Image.load_from_file(CARPETA + "brown_eye.png")
		imagen.convert(Image.FORMAT_RGBA8)
		var escala: float = IRIS[nombre][3] if IRIS[nombre].size() > 3 else 1.0
		if escala != 1.0:
			imagen = _agrandar_iris(imagen, escala)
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


## Agranda cada iris (la textura trae dos ojos, uno arriba a la derecha y otro
## abajo a la izquierda) desde su centro: adentro del radio nuevo, cada píxel
## toma el del original a la distancia dividida por "escala".
func _agrandar_iris(origen: Image, escala: float) -> Image:
	var ancho := origen.get_width()
	var alto := origen.get_height()
	var sumas := [Vector3.ZERO, Vector3.ZERO]
	for y in alto:
		for x in ancho:
			var c := origen.get_pixel(x, y)
			if c.a >= 0.5 and c.s > 0.45 and c.v > 0.03:
				var i := 0 if x > y else 1
				sumas[i] += Vector3(x, y, 1)
	var salida := origen.duplicate()
	for i in 2:
		var suma: Vector3 = sumas[i]
		var centro: Vector2 = Vector2(suma.x, suma.y) / suma.z
		var radio := 0.0
		for y in alto:
			for x in ancho:
				var c := origen.get_pixel(x, y)
				if c.a >= 0.5 and c.s > 0.45 and c.v > 0.03 and (0 if x > y else 1) == i:
					radio = maxf(radio, Vector2(x, y).distance_to(centro))
		var nuevo := radio * escala
		for y in range(maxi(int(centro.y - nuevo) - 1, 0), mini(int(centro.y + nuevo) + 2, alto)):
			for x in range(maxi(int(centro.x - nuevo) - 1, 0), mini(int(centro.x + nuevo) + 2, ancho)):
				var d: Vector2 = Vector2(x, y) - centro
				if d.length() <= nuevo:
					var fuente: Vector2 = centro + d / escala
					salida.set_pixel(x, y, origen.get_pixel(int(fuente.x), int(fuente.y)))
	return salida
