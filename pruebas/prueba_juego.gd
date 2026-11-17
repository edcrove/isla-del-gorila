extends Node
## Prueba automática de punta a punta (sin pantalla):
##   godot --headless res://pruebas/prueba_juego.tscn
## Termina con código 0 si todo pasó y 1 si algo falló.

const ESCENA_ISLA := preload("res://escenas/isla.tscn")

var _fallas := 0


func _ready() -> void:
	Records.ruta = "user://records_prueba.json"
	Records.borrar()
	Ajustes.ruta = "user://ajustes_prueba.cfg"
	Ajustes.borrar()
	await _probar_pantallas()
	await _probar_cantidad_animales()
	await _probar_silencio()
	await _probar_partida_ganada()
	await _probar_cocos()
	await _probar_rio()
	await _probar_de_a_uno()
	await _probar_atraso_por_tiro()
	await _probar_partida_perdida()
	print("\n=== %s ===" % ("TODO OK" if _fallas == 0 else "%d FALLAS" % _fallas))
	get_tree().quit(0 if _fallas == 0 else 1)


func _probar_pantallas() -> void:
	print("\n-- Pantallas")
	for ruta in [Partida.ESCENA_MENU, Partida.ESCENA_SELECCION]:
		var pantalla: Node = load(ruta).instantiate()
		add_child(pantalla)
		await _cuadros(2)
		_revisar(pantalla.get_child_count() > 0, "se arma %s" % ruta)
		pantalla.queue_free()
	await _cuadros(1)


func _probar_cantidad_animales() -> void:
	print("\n-- Cantidad de animales")
	Ajustes.guardar_animales({"serpiente": 3, "pantera": 1, "cocodrilo": 0})
	var isla := await _nueva_isla()
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var especies := animales.map(func(a): return a.especie)
	_revisar(
		especies.count("serpiente") == 3 and especies.count("pantera") == 1 and especies.count("cocodrilo") == 0,
		"respeta las cantidades elegidas (hay %s)" % [especies]
	)
	var en_ruinas := animales.filter(
		func(a): return a.global_position.distance_to(isla.POSICION_RUINAS) < 6.0)
	_revisar(en_ruinas.size() == 1, "la única pantera cuida las ruinas")
	Ajustes.restaurar_animales()
	_revisar(Ajustes.animales() == Ajustes.ANIMALES_POR_DEFECTO, "restaurar vuelve a los valores de siempre")
	isla.queue_free()
	await _cuadros(2)


func _probar_silencio() -> void:
	print("\n-- Silencio")
	await _tocar_tecla(KEY_M)
	_revisar(Sonido.esta_silenciado(), "la M apaga el sonido")
	await _tocar_tecla(KEY_M)
	_revisar(not Sonido.esta_silenciado(), "otra M lo vuelve a prender")


func _tocar_tecla(tecla: Key) -> void:
	for apretada in [true, false]:
		var evento := InputEventKey.new()
		evento.physical_keycode = tecla
		evento.pressed = apretada
		Input.parse_input_event(evento)
		# Los eventos se reparten en el cuadro de dibujo, no en el de física.
		await get_tree().process_frame
		await get_tree().process_frame


func _probar_partida_ganada() -> void:
	print("\n-- Partida ganada")
	Partida.personaje = Partida.Personaje.VARON
	Partida.nombre = "Prueba"
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var hud: Hud = isla.get_node("Hud")

	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var esperados: int = isla.MANADA_RIO.size() + isla.MANADA_RUINAS.size()
	for manada in isla.MANADAS:
		esperados += manada.size()
	_revisar(
		animales.size() == esperados,
		"hay %d animales (hay %d)" % [esperados, animales.size()]
	)
	_revisar(jugador.balas == 5 and jugador.corazones == 3, "arranca con 5 balas y 3 corazones")
	_revisar(isla.get_node("Arboles").get_child_count() > 300, "hay selva")
	_revisar(hud._radar.objetivo is Gorila, "la brújula apunta al gorila")

	# Un tiro mata a la serpiente.
	var serpiente := _primero(animales, "serpiente")
	_poner_jugador_frente_a(jugador, serpiente, 5.0)
	await _apretar("disparar")
	_revisar(not serpiente.esta_vivo(), "un tiro mata a la serpiente")
	_revisar(jugador.balas == 4, "el tiro gasta una bala")

	# La pantera necesita 4 machetazos.
	var pantera := _primero(animales, "pantera")
	_poner_jugador_frente_a(jugador, pantera, 1.2)
	await _apretar("cambiar_arma")
	_revisar(jugador.arma == Jugador.Arma.MACHETE, "Q cambia al machete")
	for i in 4:
		await _segundos(0.6)
		_poner_jugador_frente_a(jugador, pantera, 1.2)
		if i == 3:
			_revisar(pantera.esta_vivo(), "3 machetazos no alcanzan para la pantera")
		await _apretar("disparar")
	_revisar(not pantera.esta_vivo(), "4 machetazos matan a la pantera")
	_revisar(jugador.balas == 4, "el machete no gasta balas")
	await _apretar("cambiar_arma")

	# Un cocodrilo ataca y después retrocede.
	jugador.corazones = 3
	await _segundos(1.5)
	var cocodrilo := _primero(animales, "cocodrilo")
	_poner_jugador_frente_a(jugador, cocodrilo, 1.5)
	cocodrilo.alertar()
	await _segundos(1.2)
	_revisar(
		jugador.corazones == 2, "el cocodrilo le saca un corazón (tiene %d)" % jugador.corazones
	)
	var separacion := jugador.global_position.distance_to(cocodrilo.global_position)
	_revisar(separacion > 1.5, "el cocodrilo retrocede después de atacar (%.1f m)" % separacion)
	cocodrilo.recibir_danio(10, jugador.global_position)

	# Balas: máximo 15.
	jugador.recoger_balas(50)
	_revisar(jugador.balas == 15, "no carga más de 15 balas")
	await _cuadros(2)
	_revisar(
		jugador.puntos == 2 + 10 + 5,
		"serpiente 2 + pantera 10 + cocodrilo 5 = 17 puntos (tiene %d)" % jugador.puntos
	)
	jugador.recoger_corazon()
	jugador.recoger_corazon()
	_revisar(jugador.corazones == 3, "los corazones no pasan de 3")

	# Pelea con el gorila.
	var enemigos := get_tree().get_nodes_in_group("enemigos")
	var gorila: Gorila = enemigos.filter(func(e): return e is Gorila)[0]
	_mover_jugador(jugador, isla.CENTRO_ZONA_GORILA + Vector3(0, 0, 12))
	await _segundos(0.3)
	_revisar(gorila._estado != Gorila.Estado.DORMIDO, "el gorila se despierta al entrar a su zona")
	_revisar(hud._caja_gorila.visible, "aparece la barra de vida del gorila")
	for i in 19:
		gorila.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	_revisar(gorila.esta_vivo(), "19 tiros no alcanzan para el gorila")
	gorila.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	_revisar(not gorila.esta_vivo(), "20 tiros matan al gorila")
	_revisar(jugador.puntos == 117, "el gorila da 100 puntos (tiene %d)" % jugador.puntos)
	await _cuadros(2)

	var cofre: Cofre = _buscar(isla, Cofre)
	var barco: Barco = _buscar(isla, Barco)
	_revisar(cofre != null and barco != null, "aparecen el cofre y el barco")
	_revisar(hud._radar.objetivo == cofre, "muerto el gorila, la brújula apunta al cofre")
	_mover_jugador(jugador, barco.global_position + Vector3(0, 0, 4.5))
	await _segundos(0.3)
	_revisar(jugador.controlable, "sin el oro no se sube al barco")
	_mover_jugador(jugador, cofre.global_position)
	await _segundos(0.3)
	_revisar(jugador.tiene_oro, "agarra el oro del cofre")
	_revisar(hud._radar.objetivo == barco, "con el oro, la brújula apunta al barco")
	_mover_jugador(jugador, barco.global_position + Vector3(0, 0, 4.5))
	await _segundos(0.5)
	_revisar(not jugador.controlable, "con el oro se sube al barco")
	await _segundos(8.0)
	_revisar(
		hud._final.visible and hud._titulo_final.text == "¡Ganaste!", "aparece el cartel ¡Ganaste!"
	)
	var records := Records.lista()
	_revisar(
		records.size() == 1 and int(records[0]["puntos"]) == jugador.puntos and records[0]["gano"],
		"la partida queda en los récords"
	)
	isla.queue_free()
	await _cuadros(2)


func _probar_cocos() -> void:
	print("\n-- Cocos")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	_mover_jugador(jugador, isla.INICIO)
	Input.action_press("agacharse")
	await _cuadros(2)
	_tirar_coco(isla, jugador)
	await _segundos(1.0)
	_revisar(jugador.corazones == 3, "agachado, el coco pasa por arriba")
	Input.action_release("agacharse")
	await _cuadros(2)
	_tirar_coco(isla, jugador)
	await _segundos(1.0)
	_revisar(jugador.corazones == 2, "parado, el coco le pega")
	isla.queue_free()
	await _cuadros(2)


func _probar_rio() -> void:
	print("\n-- Río y puente")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		animal.queue_free()
	var rio: Rio = _buscar(isla, Rio)
	var orilla_sur := func(x: float) -> float: return rio.z_en(x) + Rio.ANCHO * 0.5

	# Lejos del puente, caminando hacia el norte no se mete al agua.
	var x := rio.x_puente + 12.0
	_mover_jugador(jugador, Vector3(x, 0.0, orilla_sur.call(x) + 1.5))
	await _caminar("adelante", 1.5)
	_revisar(jugador.global_position.z > orilla_sur.call(x) - 0.5, "el río no se cruza nadando")

	# Por el puente, sí.
	_mover_jugador(jugador, Vector3(rio.x_puente, 0.0, rio.z_puente + Rio.LARGO_PUENTE * 0.5 + 1.0))
	await _caminar("adelante", 3.5)
	_revisar(jugador.global_position.z < rio.z_puente - Rio.ANCHO * 0.5, "por el puente se cruza el río")

	# Una serpiente que lo persigue cruza por arriba de las tablas (no por debajo).
	var serpiente := Animal.new()
	serpiente.especie = "serpiente"
	serpiente.objetivo = jugador
	isla.add_child(serpiente)
	serpiente.global_position = Vector3(rio.x_puente, 0.0, rio.z_puente + Rio.LARGO_PUENTE * 0.5 + 1.5)
	serpiente.look_at(serpiente.global_position + Vector3.FORWARD)
	_mover_jugador(jugador, Vector3(rio.x_puente, 0.0, rio.z_puente - 4.0))
	var altura_en_el_medio := -1.0
	for i in 300:
		await get_tree().physics_frame
		if absf(serpiente.global_position.z - rio.z_puente) < 1.0:
			altura_en_el_medio = serpiente.global_position.y
	_revisar(altura_en_el_medio > 0.1, "la serpiente va sobre las tablas (altura %.2f)" % altura_en_el_medio)
	serpiente.queue_free()

	# Con el jugador enfrente, del otro lado del agua, da la vuelta por el puente.
	var otra := Animal.new()
	otra.especie = "serpiente"
	otra.objetivo = jugador
	otra.rio = rio
	isla.add_child(otra)
	x = rio.x_puente + 10.0
	otra.global_position = Vector3(x, 0.0, orilla_sur.call(x) + 1.5)
	_mover_jugador(jugador, Vector3(x, 0.0, rio.z_en(x) - Rio.ANCHO * 0.5 - 1.5))
	var mas_cerca := INF
	for i in 60 * 12:
		await get_tree().physics_frame
		mas_cerca = minf(mas_cerca, otra.global_position.distance_to(jugador.global_position))
	_revisar(mas_cerca < 2.5, "la serpiente llega al otro lado por el puente (quedó a %.1f m)" % mas_cerca)
	isla.queue_free()
	await _cuadros(2)


func _probar_de_a_uno() -> void:
	print("\n-- Animales de a uno")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var primero: Animal = animales[0]
	var segundo: Animal = animales[1]
	var tercero: Animal = animales[2]
	var lugar := Vector3(30.0, 0.1, 40.0)
	jugador.global_position = lugar
	primero.global_position = lugar + Vector3(4.0, 0.0, 0.0)
	segundo.global_position = lugar + Vector3(-8.0, 0.0, 0.0)
	await _segundos(0.3)
	var cazando := animales.filter(func(a): return a._estado != Animal.Estado.QUIETO)
	_revisar(cazando.size() == 1, "con dos cerca, ataca uno solo (atacan %d)" % cazando.size())
	_revisar(cazando.has(primero), "ataca el que está más cerca")

	# Se le escapa al primero: deja de perseguirlo y sigue el más cercano.
	primero.global_position = lugar + Vector3(Animal.RANGO_OLVIDO + 3.0, 0.0, 0.0)
	segundo.global_position = lugar + Vector3(-8.0, 0.0, 0.0)
	tercero.global_position = lugar + Vector3(0.0, 0.0, 5.0)
	await _segundos(0.3)
	_revisar(primero._estado == Animal.Estado.QUIETO, "si se aleja, el que lo perseguía lo deja")
	_revisar(
		tercero._estado != Animal.Estado.QUIETO and segundo._estado == Animal.Estado.QUIETO,
		"después lo persigue el más cercano"
	)

	tercero.recibir_danio(100, jugador.global_position)
	await _segundos(0.3)
	_revisar(segundo._estado != Animal.Estado.QUIETO, "cuando ese muere, ataca el otro")
	isla.queue_free()
	await _cuadros(2)


func _probar_atraso_por_tiro() -> void:
	print("\n-- Un tiro atrasa la mordida")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var cocodrilo := _primero(animales, "cocodrilo")
	_poner_jugador_frente_a(jugador, cocodrilo, 1.5)
	cocodrilo.alertar()
	for i in 120:
		if cocodrilo._estado == Animal.Estado.PREPARANDO:
			break
		await _cuadros(1)
	var preparacion: float = Animal.ESPECIES["cocodrilo"]["tiempo_preparacion"]
	var antes := Time.get_ticks_msec()
	await _apretar("disparar")
	_revisar(cocodrilo.esta_vivo(), "un tiro no mata al cocodrilo")
	while jugador.corazones == 3 and Time.get_ticks_msec() - antes < 3000:
		await _cuadros(1)
	var tardo := (Time.get_ticks_msec() - antes) / 1000.0
	_revisar(
		jugador.corazones == 2 and tardo >= preparacion + Reglas.ATRASO_POR_TIRO - 0.1,
		"muerde medio segundo más tarde (a los %.2f s; sin el tiro, antes de %.1f s)" % [tardo, preparacion]
	)
	isla.queue_free()
	await _cuadros(2)


func _probar_partida_perdida() -> void:
	print("\n-- Partida perdida")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var hud: Hud = isla.get_node("Hud")
	jugador.recibir_danio(1, Vector3.ZERO)
	jugador.recibir_danio(1, Vector3.ZERO)
	_revisar(jugador.corazones == 2, "es invulnerable un rato después de un golpe")
	for i in 2:
		await _segundos(1.4)
		jugador.recibir_danio(1, Vector3.ZERO)
	_revisar(not jugador.vivo, "sin corazones, se termina la partida")
	await _segundos(2.0)
	_revisar(
		hud._final.visible and hud._titulo_final.text == "Inténtalo de nuevo",
		"aparece el cartel Inténtalo de nuevo"
	)
	isla.queue_free()
	await _cuadros(2)


# --- Ayudas -----------------------------------------------------------------


func _nueva_isla() -> Node3D:
	var isla: Node3D = ESCENA_ISLA.instantiate()
	add_child(isla)
	await _cuadros(3)
	return isla


func _tirar_coco(isla: Node3D, jugador: Jugador) -> void:
	var coco := Coco.new()
	coco.direccion = Vector3.FORWARD
	isla.add_child(coco)
	coco.global_position = jugador.global_position + Vector3(0, Coco.ALTURA, 6)


func _primero(animales: Array, especie: String) -> Animal:
	for animal in animales:
		if is_instance_valid(animal) and animal.especie == especie and animal.esta_vivo():
			return animal
	return null


func _poner_jugador_frente_a(jugador: Jugador, animal: Animal, distancia: float) -> void:
	var lugar := animal.global_position + Vector3(0, 0, distancia + animal.radio())
	_mover_jugador(jugador, lugar)
	jugador.direccion_mirada = (animal.global_position - lugar).normalized()
	jugador.direccion_mirada.y = 0.0


func _mover_jugador(jugador: Jugador, lugar: Vector3) -> void:
	jugador.global_position = Vector3(lugar.x, 0.1, lugar.z)
	jugador.velocity = Vector3.ZERO


func _buscar(isla: Node, clase: Variant) -> Node:
	for hijo in isla.get_children():
		if is_instance_of(hijo, clase):
			return hijo
	return null


func _apretar(accion: String) -> void:
	Input.action_press(accion)
	await _cuadros(2)
	Input.action_release(accion)
	await _cuadros(1)


func _caminar(accion: String, segundos: float) -> void:
	Input.action_press(accion)
	await _segundos(segundos)
	Input.action_release(accion)


func _cuadros(cantidad: int) -> void:
	for i in cantidad:
		await get_tree().physics_frame


func _segundos(segundos: float) -> void:
	await get_tree().create_timer(segundos, true, true).timeout


func _revisar(condicion: bool, descripcion: String) -> void:
	print(("  OK    " if condicion else "  FALLA ") + descripcion)
	if not condicion:
		_fallas += 1
