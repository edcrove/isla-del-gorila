extends Node
## Saca capturas de pantalla de cada momento del juego (necesita pantalla, no --headless):
##   godot res://pruebas/capturas.tscn
## Las guarda en arte-concepto/capturas/.

const SALIDA := "res://arte-concepto/capturas/"
const ESCENA_ISLA := preload("res://escenas/isla.tscn")


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SALIDA))
	# La ventana pierde el foco mientras saca las fotos: que no se pause sola.
	Hud.pausar_sin_foco = false
	Ajustes.ruta = "user://ajustes_capturas.cfg"
	Ajustes.borrar()
	Records.ruta = "user://records_capturas.json"
	Records.borrar()
	Records.agregar("Nicolás", 58, true)
	Records.agregar("Valentina", 64, true)
	Records.agregar("Papá", 31, false)
	await _pantalla(Partida.ESCENA_MENU, "1-inicio")
	await _pantalla(Partida.ESCENA_SELECCION, "2-seleccion")

	Partida.personaje = Partida.Personaje.NENA
	Partida.nombre = "Valentina"
	var isla: Node3D = ESCENA_ISLA.instantiate()
	add_child(isla)
	_soltar_mouse(isla)
	var jugador: Jugador = isla.get_node("Jugador")
	await _segundos(1.0)
	await _guardar("3-selva")

	# Un cocodrilo despierto, traído al claro del sendero (entre la vegetación
	# de su zona no se veía al animal, y la pantera negra se pierde de noche),
	# a la vista a 6 m del jugador. Sin disparar: con el tiro caía antes de la foto.
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var cocodrilo: Animal = animales.filter(func(a): return a.especie == "cocodrilo")[0]
	cocodrilo.global_position = jugador.global_position + Vector3(0, 0.1, -6)
	jugador.direccion_mirada = Vector3.FORWARD
	await _segundos(0.6)
	cocodrilo.alertar()
	# Ya en carrera hacia el jugador (quieto, de noche, parecía un manchón de musgo).
	await _segundos(1.2)
	await _guardar("4-animales")

	# Pelea con el gorila.
	jugador.corazones = 3
	jugador.balas = 12
	jugador.global_position = isla.CENTRO_ZONA_GORILA + Vector3(0, 0.1, 11)
	await _segundos(3.3)
	await _guardar("5-gorila")

	var enemigos := get_tree().get_nodes_in_group("enemigos")
	var gorila: Gorila = enemigos.filter(func(e): return e is Gorila)[0]
	jugador.corazones = 3
	gorila.recibir_danio(100, jugador.global_position)
	await _segundos(1.5)
	jugador.global_position = isla.CENTRO_ZONA_GORILA + Vector3(0, 0.1, -3.8)
	await _segundos(1.0)
	await _guardar("6-tesoro")
	# Primero cerca de la playa, para que la cámara llegue antes de subir.
	jugador.global_position = isla.POSICION_BARCO + Vector3(0, 0.1, 9.0)
	await _segundos(1.5)
	await _guardar("7-barco")
	jugador.global_position = isla.POSICION_BARCO + Vector3(0, 0.1, 4.5)
	await _segundos(8.5)
	await _guardar("8-ganaste")
	isla.queue_free()
	await _cuadros(2)

	# Nicolás, de cerca (las otras capturas de recorrido son de Valentina) y después su derrota.
	Partida.personaje = Partida.Personaje.VARON
	Partida.nombre = "Nicolás"
	isla = ESCENA_ISLA.instantiate()
	add_child(isla)
	_soltar_mouse(isla)
	jugador = isla.get_node("Jugador")
	var camara: CamaraSeguimiento = isla.get_node("Camara")
	var encuadre := [camara.distancia, camara.angulo_grados, camara.altura_mira]
	camara.distancia = 2.6
	camara.angulo_grados = 12.0
	camara.altura_mira = 1.1
	# De tres cuartos hacia la cámara, para ver la ropa y los accesorios.
	jugador.direccion_mirada = Vector3(0.5, 0.0, 1.0).normalized()
	await _segundos(1.5)
	await _guardar("10-nicolas-cerca")
	camara.distancia = encuadre[0]
	camara.angulo_grados = encuadre[1]
	camara.altura_mira = encuadre[2]
	await _segundos(1.0)
	for i in 3:
		jugador.recibir_danio(1, jugador.global_position + Vector3.FORWARD)
		await _segundos(1.4)
	await _segundos(1.0)
	await _guardar("9-derrota")
	get_tree().quit()


func _pantalla(ruta: String, nombre: String) -> void:
	var pantalla: Node = load(ruta).instantiate()
	add_child(pantalla)
	await _segundos(0.5)
	await _guardar(nombre)
	pantalla.queue_free()
	await _cuadros(2)


## Con el mouse atrapado, cualquier movimiento giraría la cámara en las fotos.
func _soltar_mouse(isla: Node3D) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	(isla.get_node("Camara") as CamaraSeguimiento).giro = 0.0


func _guardar(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var imagen := get_viewport().get_texture().get_image()
	# Se guardan a 1920 de ancho (en una pantalla Retina salen el doble).
	if imagen.get_width() > 1920:
		imagen.resize(1920, int(1920.0 * imagen.get_height() / imagen.get_width()), Image.INTERPOLATE_LANCZOS)
	imagen.save_png(SALIDA + nombre + ".png")
	print("captura ", nombre)


func _cuadros(cantidad: int) -> void:
	for i in cantidad:
		await get_tree().physics_frame


func _segundos(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout
