extends Node
## Saca capturas de pantalla de cada momento del juego (necesita pantalla, no --headless):
##   godot res://pruebas/capturas.tscn
## Las guarda en arte-concepto/capturas/.

const SALIDA := "res://arte-concepto/capturas/"
const ESCENA_ISLA := preload("res://escenas/isla.tscn")


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SALIDA))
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

	# Cerca de una pantera, despierta.
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var pantera: Animal = animales.filter(func(a): return a.especie == "pantera")[0]
	jugador.global_position = pantera.global_position + Vector3(0, 0.1, 7)
	jugador.direccion_mirada = Vector3.FORWARD
	await _segundos(0.6)
	pantera.alertar()
	await _segundos(0.5)
	Input.action_press("disparar")
	await _cuadros(2)
	Input.action_release("disparar")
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

	isla = ESCENA_ISLA.instantiate()
	add_child(isla)
	_soltar_mouse(isla)
	jugador = isla.get_node("Jugador")
	await _segundos(0.5)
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
