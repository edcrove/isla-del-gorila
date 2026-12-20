extends Node
## Prueba automática de punta a punta (sin pantalla):
##   godot --headless res://pruebas/prueba_juego.tscn
## Termina con código 0 si todo pasó y 1 si algo falló.

const ESCENA_ISLA := preload("res://escenas/isla.tscn")
const ESCENA_MONTANA := preload("res://escenas/montana.tscn")

var _fallas := 0


func _ready() -> void:
	# Un archivo por corrida: dos pruebas a la vez (otra terminal, otra sesión)
	# se pisaban los récords y fallaba una al azar.
	var corrida := OS.get_process_id()
	Records.ruta = "user://records_prueba_%d.json" % corrida
	Records.borrar()
	Ajustes.ruta = "user://ajustes_prueba_%d.cfg" % corrida
	Ajustes.borrar()
	# El sonido ya aplicó los ajustes del jugador al arrancar: si había dejado
	# el juego en silencio, la prueba de la M empezaba al revés.
	Sonido.aplicar_ajustes()
	# Los niveles piden cambiar de escena (la isla, al zarpar hacia la montaña):
	# acá queda anotado en Partida.destino, sin reemplazar a la prueba.
	Partida.cambia_escenas = false
	Partida.ruta_guardado = "user://partida_prueba_%d.json" % corrida
	Partida.borrar_guardado()
	await _probar_pantallas()
	await _probar_ropa_por_nivel()
	await _probar_cantidad_animales()
	await _probar_silencio()
	await _probar_partida_ganada()
	await _probar_montana()
	await _probar_escalada()
	await _probar_salto()
	await _probar_lobos()
	await _probar_cabras()
	await _probar_aguilas()
	await _probar_aguila_paredes()
	await _probar_yeti()
	await _probar_helicoptero_aw101()
	await _probar_continuar()
	await _probar_sabana()
	await _probar_niveles_abiertos()
	await _probar_arranque_y_punto_de_control()
	await _probar_jefes_por_dificultad()
	await _probar_cocos()
	await _probar_rio()
	await _probar_de_a_uno()
	await _probar_herido_toma_el_turno()
	await _probar_empuje()
	await _probar_inicio_seguro()
	await _probar_camara_con_teclado()
	await _probar_gorila_en_el_borde()
	await _probar_gorila_se_mueve()
	await _probar_ajustes_de_juego()
	await _probar_calidad_grafica()
	await _probar_sonido_y_controles()
	await _probar_menus()
	await _probar_corazon_con_vida_llena()
	await _probar_morir_agachado()
	await _probar_pausa()
	await _probar_control_ps5()
	await _probar_partida_perdida()
	Records.borrar()
	Ajustes.borrar()
	Partida.borrar_guardado()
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
	print("\n-- Dificultad: animales, corazones y balas")
	var de_siempre := {}
	for dificultad in [Dificultad.Nivel.MEDIA, Dificultad.Nivel.FACIL, Dificultad.Nivel.DIFICIL]:
		Ajustes.guardar_numero("dificultad", dificultad)
		var isla := await _nueva_isla()
		var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
		var especies := animales.map(func(a): return a.especie)
		var balas := isla.find_children("*", "Recolectable", true, false).filter(
			func(r): return r.tipo == Recolectable.Tipo.BALA).size()
		var corazones := _corazones_del_camino(isla)
		var nombre: String = Dificultad.NOMBRES[dificultad]
		if dificultad == Dificultad.Nivel.MEDIA:
			de_siempre = {"animales": animales.size(), "balas": balas, "corazones": corazones}
			_revisar(
				especies.count("serpiente") == 10 and especies.count("pantera") == 8 and especies.count("cocodrilo") == 7,
				"media: los animales de siempre (hay %s)" % [especies.size()]
			)
		else:
			var factor: float = Dificultad.ANIMALES[dificultad]
			var objetos: float = Dificultad.OBJETOS[dificultad]
			_revisar(
				absf(animales.size() - de_siempre["animales"] * factor) <= 2.0,
				"%s: %d animales (media %d)" % [nombre, animales.size(), de_siempre["animales"]]
			)
			_revisar(
				corazones == int(round(de_siempre["corazones"] * objetos)),
				"%s: %d corazones (media %d)" % [nombre, corazones, de_siempre["corazones"]]
			)
			_revisar(
				absf(balas - de_siempre["balas"] * objetos) <= de_siempre["balas"] * 0.15,
				"%s: %d balas (media %d)" % [nombre, balas, de_siempre["balas"]]
			)
		isla.queue_free()
		await _cuadros(2)
	Ajustes.restaurar_juego()
	_revisar(Ajustes.numero("dificultad") == Dificultad.Nivel.MEDIA, "restaurar vuelve a dificultad media")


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

	# Un tiro mata a la serpiente. Los demás animales se sacan: los que se
	# acercan solos podían morir de un machetazo en el medio y sumar puntos.
	var serpiente := _primero(animales, "serpiente")
	var pantera := _primero(animales, "pantera")
	var cocodrilo := _primero(animales, "cocodrilo")
	for otro in animales:
		if not otro in [serpiente, pantera, cocodrilo]:
			otro.queue_free()
	await _cuadros(1)
	_poner_jugador_frente_a(jugador, serpiente, 5.0)
	await _apretar("disparar")
	_revisar(not serpiente.esta_vivo(), "un tiro mata a la serpiente")
	_revisar(jugador.balas == 4, "el tiro gasta una bala")

	# La pantera necesita 4 machetazos.
	_poner_jugador_frente_a(jugador, pantera, 1.2)
	await _apretar("cambiar_arma")
	_revisar(
		jugador.arma == Jugador.Arma.MACHETE and jugador.secundaria == "machete"
		and jugador._modelo.armas["machete"].visible and not jugador._modelo.armas["pico"].visible,
		"Q cambia al machete (en la isla, no al pico)"
	)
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
	jugador.corazones = 2
	_revisar(jugador.recoger_corazon() and jugador.corazones == 3, "un corazón recupera uno")
	_revisar(not jugador.recoger_corazon() and jugador.corazones == 3, "los corazones no pasan de 3")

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
	(isla.get_node("Camara") as CamaraSeguimiento).giro = 0.0
	var pie := barco.global_position + Barco.PASARELA_DESDE + Vector3(0, 0, 1.5)
	_mover_jugador(jugador, pie)
	var subida: Dictionary = await _subir_por_la_plancha(jugador, 1.5)
	_revisar(
		jugador.controlable and jugador.global_position.z - barco.global_position.z > 4.3,
		"sin el oro no se sube al barco: la plancha no deja pasar el borde de la isla"
	)
	_mover_jugador(jugador, cofre.global_position)
	await _segundos(0.3)
	_revisar(jugador.tiene_oro, "agarra el oro del cofre")
	_revisar(hud._radar.objetivo == barco, "con el oro, la brújula apunta al barco")
	_mover_jugador(jugador, pie)
	_revisar(barco.pasarela.freeze, "amarrado, la plancha está quieta sobre la borda")
	subida = await _subir_por_la_plancha(jugador, 6.0)
	_revisar(not jugador.controlable, "con el oro sube caminando por la plancha y se sube al barco")
	_revisar(
		subida["alto"] > 0.3 and subida["bajo"] > -0.2,
		"la plancha se camina hasta la borda sin caerse (alto %.2f m, bajo %.2f m)" % [subida["alto"], subida["bajo"]]
	)
	_revisar(not hud._panel.visible and not hud._radar.visible, "navegando, el panel y la brújula se ocultan")
	_revisar(not barco.pasarela.freeze and barco.pasarela.get_parent() == isla, "al zarpar, la plancha se suelta del barco")
	await _segundos(3.0)
	var plancha := barco.pasarela.global_position
	_revisar(
		plancha.y < -0.1 and plancha.y > -1.0 and plancha.distance_to(barco.global_position) > 3.0,
		"sin el barco, la plancha cae al agua y queda flotando (alto %.2f m)" % plancha.y
	)
	await _segundos(5.0)
	_revisar(Partida.destino == Partida.ESCENA_MONTANA, "al zarpar, el barco lleva a la montaña")
	_revisar(not hud._final.visible, "la isla ya no muestra el cartel final")
	_revisar(
		Partida.equipaje
		== {"puntos": jugador.puntos, "corazones": jugador.corazones, "balas": jugador.balas},
		"los puntos, los corazones y las balas viajan con el jugador (%s)" % Partida.equipaje
	)
	_revisar(Partida.hay_guardado(), "la partida queda guardada al llegar a la montaña")
	_revisar(Records.lista().is_empty(), "el récord todavía no se anota")
	isla.queue_free()
	await _cuadros(2)


## El nivel 2, en su primera versión: se llega con lo de la isla, se sube por el
## sendero entre paredes y la señal de la cima termina la partida.
func _probar_montana() -> void:
	print("\n-- Montaña")
	# Llega con lo que traía de la isla (lo dejó la partida ganada de recién).
	var traia: Dictionary = Partida.equipaje.duplicate()
	var montana := await _nueva_montana(true)
	var jugador: Jugador = montana.get_node("Jugador")
	var hud: Hud = montana.get_node("Hud")
	_revisar(
		jugador.puntos == traia["puntos"] and jugador.corazones == traia["corazones"]
		and jugador.balas == traia["balas"],
		"llega con los puntos, los corazones y las balas de la isla (%d, %d, %d)"
		% [jugador.puntos, jugador.corazones, jugador.balas]
	)
	_revisar(hud._radar.objetivo == montana.get_node("Meta"), "la brújula apunta a la señal de la cima")
	_revisar(Sonido._musica_actual == "montana", "en la montaña suena su propia música")
	_revisar(
		Sonido._efectos.has("lobo") and Sonido._efectos.has("cabra"),
		"el lobo y la cabra tienen sonido al alertarse"
	)
	var lobos :=get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal and e.especie == "lobo")
	var cabras := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal and e.especie == "cabra")
	var aguilas := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Aguila)
	_revisar(
		lobos.size() == montana.MANADAS_DE_LOBOS.size() * montana.LOBOS_POR_MANADA
		and cabras.size() == montana.CABRAS.size()
		and aguilas.size() == montana.AGUILAS.size()
		and lobos.size() + cabras.size() + aguilas.size() + 1 == get_tree().get_nodes_in_group("enemigos").size()
		and get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Yeti).size() == 1,
		"en la montaña hay %d lobos, %d cabras, %d águilas, el yeti y ningún otro animal" % [lobos.size(), cabras.size(), aguilas.size()]
	)
	# Lo que sigue prueba el recorrido: sin animales que se metan.
	_sacar_animales()
	await _segundos(0.5)
	_revisar(
		jugador.is_on_floor() and absf(jugador.global_position.y) < 0.1
		and jugador.global_position.distance_to(montana.INICIO) < 0.5,
		"arranca parado en la nieve, en el inicio"
	)

	await _caminar("adelante", 4.0)
	await _cuadros(2)
	_revisar(
		jugador.global_position.y > 1.0 and jugador.is_on_floor(),
		"caminando hacia adelante sube la pendiente (altura %.1f m)" % jugador.global_position.y
	)
	# Caminando quedan huellas en la nieve; en el puente, no.
	var huellas: Huellas = montana._huellas
	_revisar(
		huellas.visibles() >= 4,
		"caminando quedan huellas en la nieve (%d)" % huellas.visibles()
	)
	_revisar(
		not montana._hay_nieve_para_pisar(montana.SENDERO[montana.PUENTE_DESDE].lerp(montana.SENDERO[montana.PUENTE_DESDE + 1], 0.5))
		and montana._hay_nieve_para_pisar(montana.SENDERO[5]),
		"en el puente no quedan huellas"
	)
	# Balas y corazones a lo largo de la subida, todos a pie: en el paso, sobre
	# el suelo y sin nada encima (ni roca ni puente).
	var balas_montana := get_tree().get_nodes_in_group("balas_montana")
	var corazones_montana := get_tree().get_nodes_in_group("corazones_montana")
	var a_pie := func(objeto: Node3D) -> bool:
		var lugar := objeto.global_position
		var consulta := PhysicsRayQueryParameters3D.create(lugar + Vector3.UP * 4.0, lugar + Vector3.DOWN * 1.0, Reglas.CAPA_MUNDO)
		var golpe := objeto.get_world_3d().direct_space_state.intersect_ray(consulta)
		return (
			montana._fuera_del_recorrido(lugar.x, lugar.z) < -0.5
			and not golpe.is_empty() and absf(golpe["position"].y - lugar.y) < 0.2
		)
	_revisar(
		balas_montana.size() == montana.PILAS_DE_BALAS.size() * montana.BALAS_POR_PILA
		and corazones_montana.size() == Ajustes.numero("corazones_camino"),
		"en la subida hay %d balas y %d corazones" % [balas_montana.size(), corazones_montana.size()]
	)
	var no_a_pie := (balas_montana + corazones_montana).filter(func(o): return not a_pie.call(o))
	_revisar(no_a_pie.is_empty(), "todos se alcanzan a pie (fuera de lugar: %d)" % no_a_pie.size())
	var balas_antes := jugador.balas
	jugador.balas = 0
	var bala: Node3D = balas_montana[0]
	_poner_en_la_montana(jugador, bala.global_position)
	await _cuadros(3)
	_revisar(jugador.balas >= 1, "pasando por encima de las balas se las junta (%d)" % jugador.balas)
	jugador.balas = balas_antes
	# Con el frío se ve el aliento; corriendo (no caminando) se levanta polvo.
	var nubecitas: Nubecitas = montana._nubecitas
	_revisar(
		nubecitas.alientos_echados >= 1 and nubecitas.polvos_levantados == 0,
		"caminando se ve el aliento y no se levanta polvo (%d nubes)" % nubecitas.alientos_echados
	)
	_revisar(
		nubecitas._animales.size() == lobos.size() + cabras.size(),
		"respiran los %d lobos y cabras" % nubecitas._animales.size()
	)
	Input.action_press("correr")
	await _caminar("adelante", 1.0)
	Input.action_release("correr")
	_revisar(
		nubecitas.polvos_levantados >= 3,
		"corriendo se levanta polvo de nieve (%d)" % nubecitas.polvos_levantados
	)
	# Nieva en toda la montaña; la ventisca, solo en lo alto.
	var nevada: Nevada = montana._nevada
	var niebla_calma: float = nevada.ambiente.fog_density
	_revisar(
		nevada.global_position.distance_to(jugador.global_position) < 0.5 and not nevada.hay_ventisca(),
		"en el bosque nieva sobre el jugador, sin ventisca"
	)
	_poner_en_la_montana(jugador, montana.SENDERO[14])
	await _segundos(Nevada.SEGUNDOS_DEL_CAMBIO + 0.3)
	_revisar(
		nevada.hay_ventisca() and nevada.ambiente.fog_density > niebla_calma * 2.0,
		"en la cornisa hay ventisca y la niebla se cierra (%.3f, en calma %.3f)" % [nevada.ambiente.fog_density, niebla_calma]
	)
	_poner_en_la_montana(jugador, montana.INICIO)
	await _segundos(Nevada.SEGUNDOS_DEL_CAMBIO + 0.3)
	_revisar(
		not nevada.hay_ventisca() and is_equal_approx(nevada.ambiente.fog_density, niebla_calma),
		"al bajar al bosque la ventisca se va"
	)
	await _caminar("derecha", 3.0)
	_revisar(
		absf(jugador.global_position.x) < montana.ANCHO_PASO * 0.5,
		"el límite del paso no deja salir por el costado (x = %.1f)" % jugador.global_position.x
	)
	_poner_en_la_montana(jugador, montana.INICIO)
	await _caminar("atras", 3.0)
	_revisar(
		jugador.global_position.z < montana.SENDERO[0].z,
		"ni por atrás del inicio (z = %.1f)" % jugador.global_position.z
	)
	var sin_piso := []
	for i in montana.SENDERO.size():
		var punto: Vector3 = montana.SENDERO[i]
		if i == 0:
			# El primer punto es la pared del fondo: un metro más adentro.
			punto = punto.move_toward(montana.SENDERO[1], 1.0)
		_poner_en_la_montana(jugador, punto)
		await _segundos(0.4)
		if not jugador.is_on_floor() or absf(jugador.global_position.y - punto.y) > 0.5:
			sin_piso.append(jugador.global_position.round())
	_revisar(
		sin_piso.is_empty(),
		"hay piso en los %d puntos del sendero (sin piso en %s)" % [montana.SENDERO.size(), sin_piso]
	)
	# El puente colgante: se pisa en el medio y las barandas no dejan caerse.
	var cabecera: Vector3 = montana.SENDERO[montana.PUENTE_DESDE]
	var otra_cabecera: Vector3 = montana.SENDERO[montana.PUENTE_DESDE + 1]
	var medio := cabecera.lerp(otra_cabecera, 0.5)
	# Cuelga en curva: en el medio las tablas están más abajo que en las cabeceras.
	medio.y = montana.altura_del_puente(0.5)
	_revisar(
		medio.y < cabecera.y - 2.0,
		"el puente cuelga en curva (en el medio baja %.1f m)" % (cabecera.y - medio.y)
	)
	_poner_en_la_montana(jugador, medio)
	await _segundos(0.4)
	_revisar(
		jugador.is_on_floor() and absf(jugador.global_position.y - medio.y) < 0.2,
		"en el medio del puente se pisa sobre las tablas (altura %.1f m)" % jugador.global_position.y
	)
	_revisar(
		montana.altura(medio.x, medio.z) < medio.y - 15.0,
		"debajo del puente está la quebrada (%.0f m más abajo)" % (medio.y - montana.altura(medio.x, medio.z))
	)
	await _caminar("derecha", 2.0)
	await _caminar("atras", 1.0)
	_revisar(
		jugador.is_on_floor() and absf(jugador.global_position.y - medio.y) < 0.4,
		"caminando de costado en el puente no se cae a la quebrada (altura %.1f m)" % jugador.global_position.y
	)
	# Se cruza caminando de punta a punta, bajando y subiendo la curva (sin
	# las águilas, que acá lo empujarían).
	var aguilas_del_puente := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Aguila)
	for aguila: Aguila in aguilas_del_puente:
		aguila.objetivo = null
	var al_otro_lado := otra_cabecera - cabecera
	_poner_en_la_montana(jugador, cabecera + al_otro_lado.normalized() * -1.0)
	var camara: CamaraSeguimiento = montana.get_node("Camara")
	camara.giro = atan2(-al_otro_lado.x, -al_otro_lado.z)
	await _segundos(0.3)
	var mas_bajo := INF
	Input.action_press("adelante")
	var espera := 0.0
	while espera < 16.0 and (jugador.global_position - cabecera).dot(al_otro_lado.normalized()) < al_otro_lado.length() + 1.0:
		await get_tree().physics_frame
		espera += 1.0 / 60.0
		mas_bajo = minf(mas_bajo, jugador.global_position.y)
	Input.action_release("adelante")
	_revisar(
		(jugador.global_position - cabecera).dot(al_otro_lado.normalized()) >= al_otro_lado.length() + 1.0
			and mas_bajo > montana.altura_del_puente(0.5) - 0.3,
		"el puente se cruza caminando de punta a punta (en %.1f s; lo más bajo, %.1f m)" % [espera, mas_bajo]
	)
	for aguila: Aguila in aguilas_del_puente:
		aguila.objetivo = jugador
	# Red de seguridad: si igual se cae al vacío, vuelve al inicio.
	jugador.global_position = montana.SENDERO[0] + Vector3(0, -30, 20)
	await _cuadros(3)
	_revisar(
		jugador.global_position.distance_to(montana.INICIO) < 1.0,
		"si se cae de la montaña, reaparece en el inicio"
	)
	# Y si queda fuera del paso más arriba, vuelve al punto más cercano del sendero.
	var cornisa: Vector3 = montana.SENDERO[14]
	jugador.global_position = cornisa + Vector3(12, 0, 12)
	await _cuadros(3)
	_revisar(
		jugador.global_position.distance_to(cornisa) < 12.0 and montana._fuera_del_recorrido(jugador.global_position.x, jugador.global_position.z) < 0.5,
		"si queda fuera del paso, vuelve al sendero (a %.1f m de la cornisa)" % jugador.global_position.distance_to(cornisa)
	)

	# Morir en la montaña: se reintenta desde su inicio con lo guardado, no desde la isla.
	Records.borrar()
	_poner_en_la_montana(jugador, montana.INICIO)
	jugador.corazones = 1
	jugador.balas = 0
	jugador.recibir_danio(1, Vector3.ZERO)
	await _segundos(2.0)
	_revisar(
		hud._final.visible and hud._titulo_final.text == "Inténtalo de nuevo",
		"al morir aparece el cartel Inténtalo de nuevo"
	)
	_revisar(Records.lista().size() == 1 and not Records.lista()[0]["gano"], "y la partida perdida queda en los récords")
	Partida.destino = ""
	Partida.equipaje = {}
	hud.jugar_de_nuevo.emit()
	_revisar(
		Partida.destino == Partida.ESCENA_MONTANA and Partida.equipaje == traia,
		"Jugar de nuevo vuelve a la montaña con lo guardado al llegar (%s)" % Partida.equipaje
	)
	montana.queue_free()
	await _cuadros(2)

	# En la cima espera el yeti: entrar lo despierta (todavía no se gana);
	# vencido, aparece el cofre, y abrirlo gana.
	Records.borrar()
	montana = await _nueva_montana(true)
	var yeti: Yeti = montana.get_node("Yeti")
	_dejar_solo(yeti)
	jugador = montana.get_node("Jugador")
	hud = montana.get_node("Hud")
	_poner_en_la_montana(jugador, montana.CIMA + Vector3(0, 0, 8))
	await _segundos(0.4)
	_revisar(
		jugador.is_on_floor() and not hud._final.visible and yeti._estado != Yeti.Estado.DORMIDO
		and hud._caja_gorila.visible and hud._titulo_gorila.text == "Yeti",
		"en la cima se pisa, se despierta el yeti y se ve su vida; todavía no se gana"
	)
	_revisar(Sonido._musica_actual == "gorila", "con el yeti despierto suena la música de jefe")
	yeti.recibir_danio(yeti.vida, jugador.global_position)
	await _segundos(0.5)
	_revisar(Sonido._musica_actual == "montana", "vencido el yeti vuelve la música del nivel")
	var cofre := montana.get_node_or_null("Cofre") as Cofre
	_revisar(
		cofre != null and montana.get_node_or_null("Meta") == null and not hud._caja_gorila.visible,
		"vencido el yeti, aparece el cofre en la cima"
	)
	_poner_en_la_montana(jugador, cofre.global_position + Vector3(0, 0, 0.9))
	await _segundos(0.6)
	var helicoptero := montana.get_node_or_null("Helicoptero") as Helicoptero
	_revisar(
		jugador.tiene_oro and helicoptero != null and not hud._final.visible and hud._radar.objetivo == helicoptero,
		"abrir el cofre da el oro y llama al helicóptero (todavía no se gana)"
	)
	await _segundos(montana.SEGUNDOS_ATERRIZAJE + 0.4)
	var patines: float = _lo_mas_bajo(helicoptero) - (montana.CIMA.y + montana.ALTO_PLATAFORMA)
	_revisar(
		helicoptero.aterrizado and absf(patines) <= 0.03,
		"el helicóptero se posa en la plataforma (patines a %+.1f cm del piso)" % (patines * 100.0)
	)
	_revisar(
		helicoptero._girando > 0.0 and helicoptero._motor.playing,
		"con el rotor girando y su ruido"
	)
	_revisar(
		helicoptero._motor.bus == Sonido.BUS_EFECTOS,
		"el ruido del rotor va por el canal de efectos (respeta su volumen)"
	)
	var antes_de_subir := helicoptero.global_position
	# Caminando desde el cofre: la losa tiene el borde en rampa (con un escalón
	# de 35 cm el jugador se frenaba a 6,4 m y nunca llegaba a la puerta).
	# (Desde un costado del cofre: derecho desde atrás, el cofre tapa el paso.)
	_poner_en_la_montana(jugador, montana.CIMA + Vector3(3.0, 0.0, 3.0))
	await _cuadros(2)
	var subio := await _caminar_hasta(montana, jugador, helicoptero.global_position, 8.0, func() -> bool: return jugador.get_parent() == helicoptero.asiento)
	_revisar(subio, "caminando desde el cofre se sube a la plataforma y al helicóptero")
	if not subio:
		_poner_en_la_montana(jugador, helicoptero.global_position)
	await _segundos(1.5)
	_revisar(
		jugador.get_parent() == helicoptero.asiento and helicoptero.global_position.y > antes_de_subir.y + 2.0
		and not hud._final.visible,
		"subiendo al helicóptero despega con el jugador (subió %.1f m)" % (helicoptero.global_position.y - antes_de_subir.y)
	)
	var lejos_del_asiento := 0.0
	espera = 0.0
	while espera < montana.SEGUNDOS_DESPEGUE:
		await _cuadros(1)
		espera += 1.0 / 60.0
		lejos_del_asiento = maxf(lejos_del_asiento, jugador.global_position.distance_to(helicoptero.asiento.global_position))
	_revisar(
		lejos_del_asiento < 0.05,
		"el jugador va en el helicóptero todo el despegue (la red de seguridad no lo baja; se separó %.1f m)" % lejos_del_asiento
	)
	# Nivel 3: el helicóptero vuela a la sabana con lo que el jugador trae; la
	# partida termina allá (ver _probar_sabana).
	_revisar(
		not hud._final.visible and Partida.destino == Partida.ESCENA_SABANA,
		"al irse el helicóptero vuela a la sabana (sin cartel final)"
	)
	_revisar(
		Partida.equipaje == {"puntos": jugador.puntos, "corazones": jugador.corazones, "balas": jugador.balas}
		and Partida.hay_guardado() and Records.lista().is_empty(),
		"llega a la sabana con lo que traía, guardado, y todavía sin récord (%s)" % Partida.equipaje
	)
	Partida.borrar_guardado()
	Partida.destino = ""
	montana.queue_free()
	Records.borrar()
	await _cuadros(2)

	# Sin equipaje (nadie llegó en barco) arranca como una partida nueva.
	montana = await _nueva_montana()
	jugador = montana.get_node("Jugador")
	_revisar(
		jugador.puntos == 0 and jugador.corazones == Reglas.CORAZONES_MAX
		and jugador.balas == Reglas.BALAS_INICIALES,
		"sin equipaje arranca con 0 puntos, 3 corazones y 5 balas"
	)
	montana.queue_free()
	await _cuadros(2)


## El guardado y el botón Continuar del menú.
## Los tres escalones y la pared de la montaña se pasan trepando: escalada
## libre por la cara de la roca, sin disparar, y se sube y se baja.
func _probar_escalada() -> void:
	print("\n-- Escalada")
	var montana := await _nueva_montana()
	var jugador: Jugador = montana.get_node("Jugador")
	var camara: CamaraSeguimiento = montana.get_node("Camara")
	var rocas := get_tree().get_nodes_in_group("trepables")
	_revisar(rocas.size() == 4, "hay cuatro rocas trepables: tres escalones y la pared (%d)" % rocas.size())
	var roca: RocaTrepable = montana.get_node("Roca7")
	var base: float = montana.SENDERO[7].y
	var arriba: float = montana.SENDERO[8].y
	var hacia_la_roca := atan2(roca.frente().x, roca.frente().z)

	# Caminando contra la cara se agarra solo.
	_poner_en_la_montana(jugador, roca.punto_de_la_cara(0.0, 0.0, 2.0))
	camara.giro = hacia_la_roca
	await _segundos(0.3)
	await _caminar("adelante", 1.2)
	_revisar(jugador.trepando == roca, "caminando contra la roca se agarra y empieza a trepar")
	var en_la_roca := roca.to_local(jugador.global_position)
	_revisar(
		en_la_roca.y > 0.5 and absf(en_la_roca.z - jugador._separacion(roca)) < 0.15
			and en_la_roca.z > roca.relieve_del_cuerpo(en_la_roca.x, en_la_roca.y) + 0.15,
		"con adelante sube pegado a la roca, sin meterse en ella (a %.1f m del pie)" % en_la_roca.y
	)
	# La animación de nadar, levantada: la cabeza arriba y las manos en la roca.
	var esqueleto := jugador._modelo.esqueleto
	var cabeza := roca.to_local(esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Head")).origin)
	var cadera := roca.to_local(esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Hips")).origin)
	_revisar(
		cabeza.y > cadera.y + 0.45 and cadera.y > en_la_roca.y + 0.5
			and cabeza.z > roca.relieve(cabeza.x, cabeza.y) and cabeza.z < roca.relieve_del_cuerpo(en_la_roca.x, en_la_roca.y) + 0.6,
		"colgado queda derecho contra la roca (cadera a %.2f m de los pies, cabeza %.2f m más arriba y a %.2f m de la roca)"
		% [cadera.y - en_la_roca.y, cabeza.y - cadera.y, cabeza.z - roca.relieve(cabeza.x, cabeza.y)]
	)
	var balas := jugador.balas
	await _apretar("disparar")
	_revisar(jugador.balas == balas, "colgado no dispara")
	await _caminar("derecha", 6.0)
	en_la_roca = roca.to_local(jugador.global_position)
	_revisar(
		jugador.trepando == roca and en_la_roca.x > 3.0 and en_la_roca.x <= roca.medio_ancho_trepable,
		"se mueve de costado por la cara y no se sale de la roca (%.1f m del medio)" % en_la_roca.x
	)

	# Llega arriba (con la salida: mano, la otra, rodilla, se para) y sigue
	# caminando. Mientras sube, manos y pies van a sus presas en la roca, de a
	# pares cruzados; en la salida, las manos arriba y después un pie al borde.
	var ik: EscaladaIK = jugador._modelo.escalada
	var antes_movidas: Dictionary = jugador._escalador.movidas.duplicate()
	var errores := []
	var orden := []
	var manos_arriba := false
	var pie_arriba_despues := false
	# El cuerpo acompaña: cadera de un lado y del otro, torso girado, la
	# cabeza hacia arriba; y sube a tirones (rápido y lento), no parejo.
	var derecha := roca.global_basis.x.normalized()
	var ladeos := Vector2.ZERO
	var giro_torso := 0.0
	var mira_arriba := 0
	var alturas := []
	# La salida: cuelga (baja un poco), tira encorvado, apoya los antebrazos
	# arriba, se para con los brazos al costado.
	var salida_desde := NAN
	var cuelga := false
	var encorvado := 0.0
	var codos := false
	var brazos_abiertos := INF
	Input.action_press("adelante")
	var espera := 0.0
	while espera < 5.0:
		await get_tree().physics_frame
		espera += 1.0 / 60.0
		if jugador.trepando == null:
			continue
		if jugador._paso_por_arriba:
			var o := {}
			var z := {}
			for miembro: String in ik.objetivos:
				o[miembro] = roca.to_local(ik.objetivos[miembro]).y
				z[miembro] = roca.to_local(ik.objetivos[miembro]).z
			var t := 1.0 - jugador._paso_falta / jugador._paso_dura
			var cuerpo_y := roca.to_local(jugador.global_position).y
			if is_nan(salida_desde):
				salida_desde = cuerpo_y
			cuelga = cuelga or (t > 0.1 and t < 0.2 and cuerpo_y < salida_desde - 0.05)
			if t > 0.3 and t < 0.65:
				encorvado = maxf(encorvado, ik.torso.x)
			codos = codos or (t > 0.5 and t < 0.65 and z["mano_d"] < -0.3 and z["mano_i"] < -0.3 and cuerpo_y < roca.alto - 0.3)
			manos_arriba = manos_arriba or (t < 0.4 and o["mano_d"] > roca.alto and o["mano_i"] > roca.alto and o["pie_d"] < roca.alto)
			pie_arriba_despues = pie_arriba_despues or (manos_arriba and t > 0.6 and t < 0.85 and o["pie_d"] > roca.alto)
			if t > 0.97:
				var al_cuerpo := jugador.global_transform.affine_inverse()
				var mano := func(hueso: String) -> Vector3:
					return al_cuerpo * (esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(hueso)).origin)
				brazos_abiertos = maxf(absf(mano.call("LeftHand").x), absf(mano.call("RightHand").x))
			continue
		if jugador._paso_falta == 0.0:
			var lado := ik.cadera.dot(derecha)
			ladeos = Vector2(minf(ladeos.x, lado), maxf(ladeos.y, lado))
			giro_torso = maxf(giro_torso, absf(ik.torso.y))
			if ik.mirar_peso > 0.0 and roca.to_local(ik.mirar).y > roca.to_local(jugador.global_position).y + 1.2:
				mira_arriba += 1
			alturas.append(roca.to_local(jugador.global_position).y)
		for miembro: String in jugador._escalador.miembros:
			var m: Dictionary = jugador._escalador.miembros[miembro]
			if m["avance"] >= 1.0 and ik.errores.has(miembro):
				errores.append(ik.errores[miembro])
			if m["avance"] == 0.0 and m["espera"] == 0.0 and not orden.has(miembro + str(jugador._escalador.movidas[miembro])):
				orden.append(miembro + str(jugador._escalador.movidas[miembro]))
	Input.action_release("adelante")
	errores.sort()
	var mediana: float = errores[errores.size() / 2] if not errores.is_empty() else INF
	var casi_todos: float = errores[int(errores.size() * 0.9)] if not errores.is_empty() else INF
	_revisar(
		mediana < 0.03 and casi_todos < 0.12,
		"subiendo, manos y pies apoyados llegan a su presa en la roca (mitad a menos de %.2f m, 9 de 10 a menos de %.2f m)" % [mediana, casi_todos]
	)
	var movidas: Dictionary = jugador._escalador.movidas
	var hechas := func(m: String) -> int: return movidas[m] - antes_movidas[m]
	_revisar(
		hechas.call("mano_d") >= 1 and hechas.call("mano_i") >= 1
			and absi(hechas.call("mano_d") - hechas.call("pie_i")) <= 1 and absi(hechas.call("mano_i") - hechas.call("pie_d")) <= 1,
		"se mueven de a pares cruzados: mano derecha con pie izquierdo y mano izquierda con pie derecho (%s)" % str(orden.slice(0, 8))
	)
	_revisar(manos_arriba and pie_arriba_despues, "al salir, primero las dos manos arriba y después un pie al borde (la rodilla arriba)")
	_revisar(
		ladeos.x < -0.04 and ladeos.y > 0.04 and giro_torso > 0.08 and mira_arriba > 30,
		"trepando, la cadera va de un lado al otro (%.2f a %.2f m), el torso gira (%.2f rad) y la cabeza mira la presa de arriba" % [ladeos.x, ladeos.y, giro_torso]
	)
	# De a 0,2 s: unas veces casi no sube (busca la presa) y otras tira.
	var tramos := []
	for i in range(12, alturas.size(), 12):
		tramos.append((alturas[i] - alturas[i - 12]) / 0.2)
	tramos.sort()
	var promedio: float = (alturas[-1] - alturas[0]) / (alturas.size() / 60.0) if alturas.size() > 1 else 0.0
	_revisar(
		tramos.size() > 4 and tramos[0] < Jugador.VELOCIDAD_TREPAR * 0.7 and tramos[-1] > Jugador.VELOCIDAD_TREPAR * 1.2 and promedio > 1.0,
		"sube a tirones: de %.1f a %.1f m/s, en promedio %.1f" % [tramos[0] if tramos else 0.0, tramos[-1] if tramos else 0.0, promedio]
	)
	_revisar(
		cuelga and encorvado > 0.2 and codos and brazos_abiertos < 0.4,
		"la salida: cuelga del borde, tira encorvado (%.2f rad), apoya los antebrazos arriba y se para con los brazos al costado (mano a %.2f m del medio)" % [encorvado, brazos_abiertos]
	)
	_revisar(
		jugador.trepando == null and jugador.is_on_floor() and absf(jugador.global_position.y - arriba) < 0.3
		and roca.to_local(jugador.global_position).z < 0.0,
		"con adelante llega arriba y queda parado (altura %.1f m, el escalón termina en %.0f)"
		% [jugador.global_position.y, arriba]
	)
	var cuerpo: Node3D = jugador.get_node("Cuerpo")
	_revisar(
		cuerpo.rotation.x == 0.0 and cuerpo.position.y == 0.0 and jugador._modelo.armas["escopeta"].visible,
		"arriba vuelve a estar derecho y con el arma en la mano"
	)

	# Baja caminando hacia atrás: se agarra del borde, baja y se suelta al pie.
	await _caminar("atras", 5.0)
	await _cuadros(5)
	_revisar(
		jugador.trepando == null and jugador.is_on_floor() and jugador.global_position.y < base + 0.3
		and roca.to_local(jugador.global_position).z > 0.0,
		"con atrás se agarra del borde, baja y se suelta al pie (altura %.1f m)" % jugador.global_position.y
	)

	# Baja caminando de frente hacia el borde: mientras no suelte adelante, sigue
	# bajando y espera colgado al pie (no vuelve a subir).
	_poner_en_la_montana(jugador, roca.punto_de_arriba(0.0) - roca.frente() * 1.5)
	camara.giro = hacia_la_roca + PI
	await _segundos(0.3)
	Input.action_press("adelante")
	await _segundos(1.0)
	_revisar(jugador.trepando == roca, "caminando de frente hacia el borde se agarra para bajar")
	await _segundos(4.5)
	_revisar(
		jugador.trepando == roca and roca.to_local(jugador.global_position).y < 0.1,
		"sin soltar adelante baja hasta el pie y espera colgado (a %.1f m del pie)" % roca.to_local(jugador.global_position).y
	)
	Input.action_release("adelante")
	await _cuadros(3)
	await _caminar("atras", 0.5)
	_revisar(jugador.trepando == null and jugador.is_on_floor(), "y con atrás se suelta")

	# La pared: 18 m. Al pie, de costado, el límite del paso sigue estando.
	var pared: RocaTrepable = montana.get_node("Roca18")
	_poner_en_la_montana(jugador, pared.punto_de_la_cara(0.0, 0.0, 1.5))
	camara.giro = atan2(pared.frente().x, pared.frente().z)
	await _segundos(0.3)
	await _caminar("derecha", 4.0)
	var lugar := jugador.global_position
	_revisar(
		jugador.trepando == null and montana._fuera_del_recorrido(lugar.x, lugar.z) < 0.6
		and absf(lugar.y - montana.SENDERO[18].y) < 0.3,
		"al pie de la pared no se puede salir por el costado (a %.1f m del borde del paso)"
		% montana._fuera_del_recorrido(lugar.x, lugar.z)
	)
	_poner_en_la_montana(jugador, pared.punto_de_la_cara(0.0, 0.0, 1.5))
	camara.giro = atan2(pared.frente().x, pared.frente().z)
	await _segundos(0.3)
	await _caminar("adelante", 16.5)
	_revisar(
		jugador.trepando == null and jugador.is_on_floor()
		and absf(jugador.global_position.y - montana.SENDERO[19].y) < 0.3,
		"trepando la pared se llega arriba (altura %.1f m)" % jugador.global_position.y
	)

	# Morir colgado: se suelta y cae.
	_poner_en_la_montana(jugador, roca.punto_de_la_cara(0.0, 0.0, 1.0))
	camara.giro = hacia_la_roca
	await _segundos(0.3)
	await _caminar("adelante", 1.5)
	var colgado := jugador.trepando == roca
	jugador.corazones = 1
	jugador.recibir_danio(1, jugador.global_position + roca.frente())
	await _segundos(2.0)
	_revisar(
		colgado and jugador.trepando == null and not jugador.vivo and jugador.global_position.y < base + 0.3,
		"si muere colgado, se suelta y cae al pie"
	)
	Records.borrar()
	montana.queue_free()
	await _cuadros(2)


## Saltar (E o la tecla de al lado del Shift derecho; ✕ en el control): se
## agacha un momento, sube cerca de un metro y cae doblando las rodillas. Sube
## a un escalón de 0,9 m, no a una roca de 1,6 m, no cruza el río por arriba y
## colgado de una roca no hace nada.
func _probar_salto() -> void:
	print("\n-- Salto")
	var isla := await _nueva_isla()
	_sacar_animales()
	var jugador: Jugador = isla.get_node("Jugador")
	var camara: CamaraSeguimiento = isla.get_node("Camara")
	var lugar := Vector3(isla.INICIO.x, 0.0, isla.INICIO.z)
	_mover_jugador(jugador, lugar)
	camara.giro = 0.0
	await _segundos(0.4)
	var base := jugador.global_position.y
	for como in ["teclado", "control"]:
		var partes := []
		var movimientos := []
		var mas_alto := base
		if como == "teclado":
			_tecla(KEY_E, true)
		else:
			_boton_ps(JOY_BUTTON_A, true)
		for i in 90:
			await get_tree().physics_frame
			if i == 4:
				if como == "teclado":
					_tecla(KEY_E, false)
				else:
					_boton_ps(JOY_BUTTON_A, false)
			mas_alto = maxf(mas_alto, jugador.global_position.y)
			if partes.is_empty() or partes[-1] != jugador.salto:
				partes.append(jugador.salto)
			var mov: String = jugador._modelo._movimiento
			if movimientos.is_empty() or movimientos[-1] != mov:
				movimientos.append(mov)
		var sube := mas_alto - base
		_revisar(
			sube > 0.85 and sube < 1.25 and partes.slice(0, 5) == ["", "prepara", "aire", "aterriza", ""]
				and "salto_prepara" in movimientos and "salto" in movimientos and "aterriza" in movimientos,
			"con %s salta: se agacha, sube %.2f m y cae doblando las rodillas (%s; %s)" % [
				"E" if como == "teclado" else "✕", sube, ", ".join(partes), ", ".join(movimientos)]
		)
		_revisar(jugador.is_on_floor() and absf(jugador.global_position.y - base) < 0.05, "y queda parado en el piso")

	# Un escalón de 0,9 m se sube saltando; un muro de 1,4 m o de 1,6 m, saltando
	# y agarrándose del borde (cuelga, codos, rodilla, se para); uno de 2,2 m, no.
	for alto: float in [0.9, 1.4, 1.6, 2.2]:
		var escalon := StaticBody3D.new()
		escalon.collision_layer = Reglas.CAPA_MUNDO
		escalon.add_child(Fabrica.colision_caja(Vector3(4.0, alto, 3.0), Vector3.UP * alto * 0.5))
		isla.add_child(escalon)
		escalon.global_position = Vector3(lugar.x, base, lugar.z - 3.0)
		_mover_jugador(jugador, lugar)
		await _segundos(0.3)
		Input.action_press("adelante")
		await _segundos(0.15)
		_tecla(KEY_E, true)
		await _cuadros(4)
		_tecla(KEY_E, false)
		var se_colgo := false
		var codos := false
		var rodilla := false
		var brazos_abiertos := 0.0
		var ik: EscaladaIK = jugador._modelo.escalada
		var esqueleto := jugador._modelo.esqueleto
		for i in 120:
			await get_tree().physics_frame
			if i == 48:
				Input.action_release("adelante")
			if jugador.subida == null:
				continue
			se_colgo = true
			var t := jugador._subida_t
			var arriba_del_borde := base + alto
			if t > 0.5 and t < 0.65:
				codos = codos or (ik.objetivos["mano_d"].y > arriba_del_borde - 0.05 and jugador.global_position.y < arriba_del_borde - 0.3)
			if t > 0.74 and t < 0.86:
				rodilla = rodilla or ik.objetivos["pie_d"].y > arriba_del_borde - 0.05
			if t > 0.97:
				var al_cuerpo := jugador.global_transform.affine_inverse()
				for hueso in ["LeftHand", "RightHand"]:
					var mano := al_cuerpo * (esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone(hueso)).origin)
					brazos_abiertos = maxf(brazos_abiertos, absf(mano.x))
		Input.action_release("adelante")
		await _segundos(0.3)
		var arriba := jugador.global_position.y - base > alto - 0.1
		if alto < 1.0:
			_revisar(arriba and jugador.is_on_floor() and not se_colgo, "saltando sube a un escalón de %.1f m sin colgarse (queda a %.2f m)" % [alto, jugador.global_position.y - base])
		elif alto < Jugador.Subida.ALTO_MAXIMO:
			_revisar(
				arriba and jugador.is_on_floor() and se_colgo and codos and rodilla and brazos_abiertos < 0.4 and jugador.subida == null,
				"a un muro de %.1f m se sube agarrándose del borde: cuelga, codos arriba, la rodilla, y se para con los brazos al costado (queda a %.2f m)" % [alto, jugador.global_position.y - base]
			)
		else:
			_revisar(not arriba and not se_colgo, "a un muro de %.1f m no llega (queda a %.2f m)" % [alto, jugador.global_position.y - base])
		escalon.queue_free()
		await _cuadros(2)

	# El río no se cruza saltando por encima de su pared baja.
	var rio: Rio = _buscar(isla, Rio)
	var x := rio.x_puente + 12.0
	var orilla_sur := rio.z_en(x) + Rio.ANCHO * 0.5
	_mover_jugador(jugador, Vector3(x, 0.0, orilla_sur + 1.5))
	await _segundos(0.3)
	Input.action_press("adelante")
	for i in 4:
		await _segundos(0.2)
		_tecla(KEY_E, true)
		await _cuadros(4)
		_tecla(KEY_E, false)
		await _segundos(1.0)
	Input.action_release("adelante")
	_revisar(jugador.global_position.z > orilla_sur - 0.5, "saltando no se cruza el río (queda a %.1f m de la orilla)" % (jugador.global_position.z - orilla_sur))
	# Ni se tira por la baranda del puente.
	_mover_jugador(jugador, Vector3(rio.x_puente, 0.0, rio.z_puente))
	await _segundos(0.4)
	Input.action_press("derecha")
	for i in 3:
		_tecla(KEY_E, true)
		await _cuadros(4)
		_tecla(KEY_E, false)
		await _segundos(1.0)
	Input.action_release("derecha")
	_revisar(
		absf(jugador.global_position.x - rio.x_puente) < Rio.ANCHO_PUENTE * 0.5 and jugador.global_position.y > 0.05,
		"saltando no pasa por arriba de la baranda del puente (a %.1f m del medio)" % (jugador.global_position.x - rio.x_puente)
	)
	isla.queue_free()
	await _cuadros(2)

	# Colgado de una roca, saltar no hace nada; saltando contra la cara se agarra.
	var montana := await _nueva_montana()
	jugador = montana.get_node("Jugador")
	camara = montana.get_node("Camara")
	var roca: RocaTrepable = montana.get_node("Roca7")
	jugador._empezar_a_trepar(roca, 0.0, 1.0, false)
	await _segundos(0.5)
	_tecla(KEY_E, true)
	await _cuadros(4)
	_tecla(KEY_E, false)
	await _segundos(0.5)
	_revisar(jugador.trepando == roca and jugador.salto == "", "colgado de la roca, saltar no hace nada")
	jugador._soltar_la_roca()
	_poner_en_la_montana(jugador, roca.punto_de_la_cara(0.0, 0.0, 2.2))
	camara.giro = atan2(roca.frente().x, roca.frente().z)
	await _segundos(0.4)
	Input.action_press("adelante")
	await _segundos(0.1)
	_tecla(KEY_E, true)
	await _cuadros(4)
	_tecla(KEY_E, false)
	await _segundos(1.0)
	Input.action_release("adelante")
	_revisar(jugador.trepando == roca, "saltando contra la cara de la roca se agarra")
	montana.queue_free()
	await _cuadros(2)


func _tecla(tecla: Key, apretada: bool) -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = tecla
	evento.pressed = apretada
	Input.parse_input_event(evento)


## Los lobos del bosque de la montaña: persiguen de a uno, corriendo, muerden,
## y dos tiros los vencen.
func _probar_lobos() -> void:
	print("\n-- Lobos")
	var montana := await _nueva_montana(true)
	var jugador: Jugador = montana.get_node("Jugador")
	var lobos: Array = get_tree().get_nodes_in_group("enemigos")
	var tramo: int = montana.MANADAS_DE_LOBOS[0][0]
	var centro: Vector3 = montana.SENDERO[tramo].lerp(montana.SENDERO[tramo + 1], montana.MANADAS_DE_LOBOS[0][1])
	var manada := lobos.filter(func(l): return l.global_position.distance_to(centro) < montana.RADIO_MANADA + 1.0)
	_revisar(manada.size() == montana.LOBOS_POR_MANADA, "la primera manada tiene %d lobos juntos" % manada.size())
	await _segundos(0.5)
	var lobo: Animal = manada[0]
	var modelo: ModeloAnimal = lobo._modelo
	var caja: AABB = modelo._caja()
	var cabeza := modelo._pivote.to_local(modelo._hueso("Kopf_Wolf"))
	var cadera := modelo._pivote.to_local(modelo._hueso("Becken_Wolf"))
	_revisar(
		absf(caja.size.z - 1.22) < 0.15 and cabeza.z < cadera.z - 0.5 and cabeza.y > 0.6,
		"el lobo mira hacia adelante y tiene su tamaño (%.2f m de hocico a cola, cabeza a %.2f m)" % [caja.size.z, cabeza.y]
	)
	_revisar(
		manada.all(func(l): return l.is_on_floor() and l._estado == Animal.Estado.QUIETO),
		"lejos del jugador esperan quietos, parados en la nieve"
	)

	# El jugador se acerca: lo persigue uno solo, corriendo.
	var cuesta_abajo: Vector3 = (montana.SENDERO[tramo] - montana.SENDERO[tramo + 1]).normalized()
	_poner_en_la_montana(jugador, centro + cuesta_abajo * 10.0)
	await _segundos(0.6)
	var cazando := lobos.filter(func(l): return l._estado != Animal.Estado.QUIETO)
	_revisar(cazando.size() == 1 and cazando[0] in manada, "cuando el jugador se acerca lo persigue un solo lobo (%d)" % cazando.size())
	var cazador: Animal = cazando[0] if not cazando.is_empty() else lobo
	_revisar(
		cazador._modelo._animaciones.current_animation == "Wolf_Run_",
		"y va corriendo (animación %s)" % cazador._modelo._animaciones.current_animation
	)
	# Llega hasta el jugador, avisa (ojos rojos) y lo muerde.
	var corazones := jugador.corazones
	var espera := 0.0
	var aviso := false
	while jugador.corazones == corazones and espera < 6.0:
		await _segundos(0.1)
		espera += 0.1
		aviso = aviso or cazador._estado == Animal.Estado.PREPARANDO
	_revisar(
		jugador.corazones == corazones - 1 and aviso,
		"llega hasta el jugador, avisa y lo muerde (en %.1f s)" % espera
	)
	_revisar(
		# Solo los lobos: las águilas vuelan en círculo y sobre la cornisa
		# angosta el círculo sale del paso.
		lobos.filter(func(l): return l.get("especie") == "lobo").all(func(l): return montana._fuera_del_recorrido(l.global_position.x, l.global_position.z) < 0.5),
		"ningún lobo sale del paso"
	)

	# En la montaña el arma de golpe es el pico de nieve, y pega como el machete.
	await _apretar("cambiar_arma")
	var armas_jugador: Dictionary = jugador._modelo.armas
	_revisar(
		jugador.arma == Jugador.Arma.MACHETE and jugador.secundaria == "pico"
		and armas_jugador["pico"].visible and not armas_jugador["machete"].visible,
		"en la montaña Q cambia al pico de nieve"
	)
	var vida := cazador.vida
	var hacia_el_lobo := ((cazador.global_position - jugador.global_position) * Vector3(1, 0, 1)).normalized()
	_poner_en_la_montana(jugador, cazador.global_position - hacia_el_lobo * (1.2 + cazador.radio()))
	jugador.direccion_mirada = hacia_el_lobo
	jugador._espera_ataque = 0.0
	await _apretar("disparar")
	_revisar(cazador.vida == vida - Reglas.DANIO_MACHETE, "el pico le pega al lobo (vida %d → %d)" % [vida, cazador.vida])
	cazador.vida = vida
	await _apretar("cambiar_arma")

	# Dos tiros lo vencen y dan sus puntos.
	var puntos := jugador.puntos
	cazador.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	var vivo_con_un_tiro := cazador.esta_vivo()
	cazador.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	_revisar(vivo_con_un_tiro and not cazador.esta_vivo(), "dos tiros de escopeta vencen a un lobo")
	_revisar(jugador.puntos == puntos + Reglas.PUNTOS["lobo"], "y da %d puntos" % Reglas.PUNTOS["lobo"])
	await _segundos(1.0)
	var siguiente := lobos.filter(func(l): return is_instance_valid(l) and l.esta_vivo() and l._estado != Animal.Estado.QUIETO)
	_revisar(siguiente.size() == 1 and siguiente[0] != cazador, "muerto ese, toma el turno otro de la manada")
	# Colgado de la pared con los pies a 1 m o más sobre su suelo, el lobo no
	# lo alcanza; a 0,5 m, sí. Queda un solo lobo.
	var trepador: Animal = siguiente[0] if not siguiente.is_empty() else lobo
	for otro in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e != trepador):
		otro.remove_from_group("enemigos")
		otro.queue_free()
	for altura: float in [2.0, 0.5]:
		var golpes := await _golpes_al_que_trepa(montana, jugador, trepador, altura)
		_revisar(
			(golpes == 0) == (altura >= Jugador.ALTURA_FUERA_DE_ALCANCE),
			"al que trepa con los pies a %.1f m, el lobo %s (%d golpes en 8 s)" % [
				altura, "no lo alcanza" if altura >= Jugador.ALTURA_FUERA_DE_ALCANCE else "sí lo alcanza", golpes
			]
		)
	_sacar_animales()
	montana.queue_free()
	await _cuadros(2)


func _probar_cabras() -> void:
	print("\n-- Cabras monteses")
	var montana := await _nueva_montana(true)
	var jugador: Jugador = montana.get_node("Jugador")
	for lobo in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e.especie == "lobo"):
		lobo.remove_from_group("enemigos")
		lobo.queue_free()
	var cabras: Array = get_tree().get_nodes_in_group("enemigos").filter(func(e): return e.especie == "cabra")
	await _segundos(0.8)
	var cabra: Animal = cabras[0]
	var modelo: ModeloAnimal = cabra._modelo
	var caja: AABB = modelo._caja()
	var cabeza := modelo._pivote.to_local(modelo._hueso("Head_020"))
	var cadera := modelo._pivote.to_local(modelo._hueso("Pelvis_01"))
	_revisar(
		# (Pastando, con la cabeza baja, los huesos ocupan menos que parada: 1,1 m.)
		absf(caja.size.z - 1.0) < 0.15 and cabeza.z < cadera.z - 0.5 and cabeza.y > 0.25,
		"la cabra mira hacia adelante y tiene su tamaño (%.2f m de hocico a cola)" % caja.size.z
	)
	_revisar(
		cabras.all(func(c): return c.is_on_floor() and c._estado == Animal.Estado.QUIETO)
		and cabras.all(func(c): return montana._fuera_del_recorrido(c.global_position.x, c.global_position.z) < 0.5),
		"las %d esperan cada una en su lugar, dentro del paso" % cabras.size()
	)
	_revisar(
		modelo._animaciones.current_animation == "Idle02" and cabeza.y < 0.9,
		"mientras nadie la molesta, pasta (animación %s)" % modelo._animaciones.current_animation
	)

	# El jugador llega a su terraza: se acerca, avisa y embiste.
	var tramo: int = montana.CABRAS[0][0]
	var cuesta_abajo: Vector3 = (montana.SENDERO[tramo] - montana.SENDERO[tramo + 1]).normalized()
	var terraza := cabra.global_position.y
	_poner_en_la_montana(jugador, cabra.global_position + cuesta_abajo * 10.0)
	await _cuadros(3)
	var antes := jugador.global_position
	var corazones := jugador.corazones
	var espera := 0.0
	var aviso := false
	var corrio := false
	var desde_lejos := 0.0
	while jugador.corazones == corazones and espera < 8.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
		if cabra._estado == Animal.Estado.PREPARANDO and not aviso:
			aviso = true
			desde_lejos = cabra._distancia_al_objetivo()
		corrio = corrio or (cabra._estado == Animal.Estado.EMBISTIENDO and modelo._animaciones.current_animation == "run")
	_revisar(aviso and desde_lejos > 5.0, "se acerca y avisa desde lejos (a %.1f m)" % desde_lejos)
	_revisar(
		corrio and jugador.corazones == corazones - 1,
		"embiste corriendo y al que se queda quieto le saca un corazón (en %.1f s)" % espera
	)
	await _segundos(0.9)
	var corrido := (jugador.global_position - antes).dot(cuesta_abajo)
	_revisar(corrido > 2.5, "el topetazo lo manda lejos (%.1f m)" % corrido)

	# Segunda embestida: el jugador se corre al costado y pasa de largo.
	corazones = jugador.corazones
	espera = 0.0
	while cabra._estado != Animal.Estado.EMBISTIENDO and espera < 8.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	var costado := cabra._rumbo_embestida.cross(Vector3.UP).normalized()
	_poner_en_la_montana(jugador, jugador.global_position + costado * 3.0)
	espera = 0.0
	while cabra._estado == Animal.Estado.EMBISTIENDO and espera < 3.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	_revisar(
		jugador.corazones == corazones and cabra._estado == Animal.Estado.ESPERANDO,
		"si el jugador se corre de su camino, pasa de largo y no le pega"
	)
	_revisar(
		absf(cabra.global_position.y - terraza) < 1.0
		and montana._fuera_del_recorrido(cabra.global_position.x, cabra.global_position.z) < 0.5,
		"y no se cae de la terraza ni sale del paso"
	)

	# Un tiro en plena carrera la frena; con el segundo cae.
	espera = 0.0
	while cabra._estado != Animal.Estado.EMBISTIENDO and espera < 8.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	var puntos := jugador.puntos
	cabra.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	cabra.empujar(cabra.global_position - jugador.global_position, Reglas.EMPUJE_TIRO["cabra"])
	_revisar(cabra.esta_vivo() and cabra._estado == Animal.Estado.ESPERANDO, "un tiro en plena carrera la frena")
	cabra.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	_revisar(
		not cabra.esta_vivo() and modelo._animaciones.current_animation == "Death",
		"dos tiros de escopeta la vencen y cae (animación %s)" % modelo._animaciones.current_animation
	)
	_revisar(jugador.puntos == puntos + Reglas.PUNTOS["cabra"], "y da %d puntos" % Reglas.PUNTOS["cabra"])

	# En el borde del escalón: el topetazo tira al jugador para abajo y ella se
	# queda arriba, sin perseguirlo.
	await _segundos(1.4)
	var segunda: Animal = cabras[1]
	var roca: RocaTrepable = montana.get_node("Roca11")
	var borde := roca.punto_de_arriba(0.0)
	_poner_en_la_montana(jugador, borde)
	var hacia_adentro := -roca.frente()
	segunda.global_position = borde + hacia_adentro * 9.5 + Vector3.UP * 0.2
	corazones = jugador.corazones
	espera = 0.0
	while jugador.corazones == corazones and espera < 8.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	await _segundos(2.0)
	_revisar(
		jugador.corazones == corazones - 1 and jugador.global_position.y < borde.y - 3.0,
		"en el borde del escalón, el topetazo tira al jugador para abajo (quedó %.1f m más abajo)" % (borde.y - jugador.global_position.y)
	)
	_revisar(
		absf(segunda.global_position.y - borde.y) < 1.0 and segunda._estado == Animal.Estado.QUIETO,
		"la cabra se queda arriba y deja de perseguirlo"
	)
	# Abajo, otra cabra a su altura lo ataca aunque la de arriba esté más cerca
	# en el mapa: la que no puede bajar no le saca el turno.
	var tercera: Animal = cabras[2]
	var mas_cerca_arriba := segunda._distancia_al_objetivo()
	tercera.global_position = jugador.global_position + roca.frente() * (mas_cerca_arriba + 3.0) + Vector3.UP * 0.2
	await _segundos(0.5)
	_revisar(
		tercera._estado != Animal.Estado.QUIETO and segunda._estado == Animal.Estado.QUIETO,
		"otra cabra que esté a su altura lo ataca, aunque la de arriba quede más cerca (%.1f m)" % mas_cerca_arriba
	)
	# Colgado de la pared con los pies a 1 m o más sobre el suelo del animal,
	# la cabra no lo alcanza; a 0,5 m, sí (el lobo, en _probar_lobos).
	for animal: Animal in [tercera]:
		for altura: float in [2.0, 0.5]:
			var golpes := await _golpes_al_que_trepa(montana, jugador, animal, altura)
			_revisar(
				(golpes == 0) == (altura >= Jugador.ALTURA_FUERA_DE_ALCANCE),
				"al que trepa con los pies a %.1f m, %s %s (%d golpes en 8 s)" % [
					altura, "el lobo" if animal.especie == "lobo" else "la cabra",
					"no lo alcanza" if altura >= Jugador.ALTURA_FUERA_DE_ALCANCE else "sí lo alcanza", golpes
				]
			)
	_sacar_animales()
	montana.queue_free()
	await _cuadros(2)


func _probar_aguilas() -> void:
	print("\n-- Águilas reales")
	var montana := await _nueva_montana(true)
	var jugador: Jugador = montana.get_node("Jugador")
	for otro in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e.especie != "aguila"):
		otro.remove_from_group("enemigos")
		otro.queue_free()
	var aguilas: Array = get_tree().get_nodes_in_group("enemigos")
	var aguila: Aguila = aguilas[0]
	var en_su_circulo := func(a: Aguila) -> bool:
		var desde_casa := a.global_position - a.casa
		return (
			absf(desde_casa.y - a.altura_de_vuelo) < 0.3
			and absf(Vector2(desde_casa.x, desde_casa.z).length() - Aguila.RADIO_DE_VUELO) < 0.3
		)
	await _segundos(0.5)
	var antes := aguila.global_position
	await _segundos(0.5)
	_revisar(
		aguilas.size() == montana.AGUILAS.size()
		and aguilas.all(en_su_circulo)
		and aguilas.all(func(a): return a._estado == Aguila.Estado.PLANEANDO),
		"las %d vuelan en círculos sobre su lugar mientras el jugador está lejos" % aguilas.size()
	)
	var avance := aguila.global_position - antes
	var esqueleto: Skeleton3D = aguila._modelo.find_children("*", "Skeleton3D", true, false)[0]
	var de_cola_a_cabeza := aguila._hueso(esqueleto, Aguila.HUESO_CABEZA) - aguila._hueso(esqueleto, Aguila.HUESO_COLA)
	_revisar(
		avance.length() > 2.0
		and (-aguila.global_basis.z).dot(avance.normalized()) > 0.8
		and de_cola_a_cabeza.normalized().dot(-aguila.global_basis.z) > 0.9
		and absf(de_cola_a_cabeza.length() - Aguila.LARGO) < 0.05,
		"avanza de frente y tiene su tamaño (%.1f m en medio segundo, %.2f m de cabeza a cola)" % [avance.length(), de_cola_a_cabeza.length()]
	)
	_revisar(
		aguila.casa.distance_to(montana.SENDERO[18]) < 3.0 and aguila.global_position.y > montana.SENDERO[19].y + 2.0,
		"la primera cuida la pared y vuela por encima de su borde"
	)

	# El jugador llega al pie de la pared: se le puede apuntar, y ella ataca.
	_poner_en_la_montana(jugador, aguila.casa)
	await _cuadros(2)
	jugador.direccion_mirada = ((aguila.global_position - jugador.global_position) * Vector3(1, 0, 1)).normalized()
	_revisar(jugador._enemigo_en_la_mira() == aguila, "desde abajo se le puede apuntar en vuelo")
	var corazones := jugador.corazones
	var espera := 0.0
	var aviso := false
	var pico := false
	# Mientras lo acecha vuela a la altura de la vista y entra en la imagen.
	var camara: CamaraSeguimiento = montana.get_node("Camara")
	var acecho_alto := -INF
	var acecho_bajo := INF
	var en_pantalla := false
	while jugador.corazones == corazones and espera < 10.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
		if aguila._estado == Aguila.Estado.ACECHANDO:
			var sobre_el := aguila.global_position.y - jugador.global_position.y
			acecho_alto = maxf(acecho_alto, sobre_el)
			acecho_bajo = minf(acecho_bajo, sobre_el)
			en_pantalla = en_pantalla or camara.is_position_in_frustum(aguila.global_position)
		aviso = aviso or aguila._estado == Aguila.Estado.AVISANDO
		pico = pico or aguila._estado == Aguila.Estado.PICANDO
	_revisar(
		acecho_bajo > 1.0 and acecho_alto < 4.5 and en_pantalla,
		"baja a acecharlo a la altura de la vista y se la ve (de %.1f a %.1f m sobre sus pies)" % [acecho_bajo, acecho_alto]
	)
	_revisar(
		aviso and pico and jugador.corazones == corazones - 1,
		"avisa, se tira en rasante y al que se queda quieto le saca un corazón (en %.1f s)" % espera
	)
	espera = 0.0
	while aguila._estado != Aguila.Estado.ACECHANDO and espera < 6.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	var al_jugador := aguila.global_position - jugador.global_position
	_revisar(
		al_jugador.y < 4.5 and Vector2(al_jugador.x, al_jugador.z).length() < Aguila.RADIO_ACECHO + 0.5,
		"después vuelve a acecharlo de cerca (en %.1f s)" % espera
	)

	# Segunda picada: el jugador se corre y pasa de largo.
	corazones = jugador.corazones
	espera = 0.0
	while aguila._estado != Aguila.Estado.PICANDO and espera < 8.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	var hacia_la_cornisa: Vector3 = (montana.SENDERO[17] - montana.SENDERO[18]).normalized()
	_poner_en_la_montana(jugador, jugador.global_position + hacia_la_cornisa * 4.0)
	espera = 0.0
	while aguila._estado == Aguila.Estado.PICANDO and espera < 4.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	_revisar(
		jugador.corazones == corazones and aguila._estado == Aguila.Estado.ACERCANDOSE,
		"si el jugador se corre, la picada pasa de largo y vuelve a acecharlo"
	)

	# Colgado de la pared no puede disparar ni correrse: con los pies a 1 m o
	# más del pie de la roca no lo ataca; más abajo, sí, y sigue agarrado.
	var pared: RocaTrepable = montana.get_node("Roca18")
	jugador._empezar_a_trepar(pared, 0.0, 3.0, false)
	espera = 0.0
	var pico_al_colgado := false
	while espera < 10.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
		pico_al_colgado = pico_al_colgado or aguila._estado == Aguila.Estado.PICANDO
	_revisar(
		jugador.corazones == corazones and not pico_al_colgado and jugador.trepando == pared
			and en_su_circulo.call(aguila),
		"al que trepa con los pies a 3 m no lo ataca: sube a su círculo (10 s)"
	)
	jugador._soltar_la_roca()
	jugador._empezar_a_trepar(pared, 0.0, 0.5, false)
	espera = 0.0
	while jugador.corazones == corazones and espera < 14.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	await _cuadros(2)
	_revisar(
		jugador.corazones == corazones - 1 and jugador.trepando == pared and jugador._empuje == Vector3.ZERO,
		"al que trepa con los pies a 0,5 m sí lo ataca, y sigue agarrado (en %.1f s)" % espera
	)
	jugador._soltar_la_roca()
	_poner_en_la_montana(jugador, aguila.casa)

	# Mirando al cielo con la palanca: la cámara baja sin meterse en el suelo,
	# levanta la vista y el jugador sigue en la imagen.
	camara.girar_sin_mouse_atrapado = true
	var angulo_antes := camara.angulo_grados
	Input.action_press("camara_arriba")
	await _segundos(1.5)
	Input.action_release("camara_arriba")
	await _segundos(1.0)
	var mira_hacia := -camara.global_basis.z
	var suelo := _rayo_abajo(montana, camara.global_position + Vector3.UP * 2.0)
	_revisar(
		is_equal_approx(camara.angulo_grados, camara.angulo_minimo)
			and rad_to_deg(asin(mira_hacia.y)) > 15.0
			and camara.global_position.y > suelo + 0.2
			and camara.is_position_in_frustum(jugador.global_position + Vector3.UP * 0.3)
			and camara.is_position_in_frustum(jugador.global_position + Vector3.UP * 1.7),
		"la palanca hacia arriba mira al cielo (%.0f grados sobre el horizonte) sin meterse en el suelo (%.1f m) ni perder al jugador"
			% [rad_to_deg(asin(mira_hacia.y)), camara.global_position.y - suelo]
	)
	camara.angulo_grados = angulo_antes
	camara.girar_sin_mouse_atrapado = false

	# Un tiro de verdad (la acción disparar, con la ayuda para apuntar) la baja
	# mientras lo acecha.
	espera = 0.0
	while aguila._estado != Aguila.Estado.ACECHANDO and espera < 10.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	await _segundos(0.3)
	jugador.arma = Jugador.Arma.ESCOPETA
	jugador.balas = maxi(jugador.balas, 1)
	var balas := jugador.balas
	var puntos := jugador.puntos
	var altura := aguila.global_position.y
	jugador.direccion_mirada = ((aguila.global_position - jugador.global_position) * Vector3(1, 0, 1)).normalized()
	jugador._espera_ataque = 0.0
	Input.action_press("disparar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("disparar")
	_revisar(
		not aguila.esta_vivo() and jugador.balas == balas - 1 and jugador.puntos == puntos + Reglas.PUNTOS["aguila"],
		"un tiro la baja mientras lo acecha y da %d puntos" % Reglas.PUNTOS["aguila"]
	)
	await _segundos(3.0)
	_revisar(
		aguila.is_on_floor() or aguila.global_position.y < altura - 5.0,
		"y cae al suelo (bajó %.1f m)" % (altura - aguila.global_position.y)
	)
	_sacar_animales()
	montana.queue_free()
	await _cuadros(2)


## Las águilas no atraviesan la roca: una pared puesta entre ella y su círculo
## la hace subir por la cara y pasar por arriba. Lejos de su lugar vuelve, y
## muy abajo (metida en la montaña) aparece en su círculo.
func _probar_aguila_paredes() -> void:
	print("\n-- Águilas y paredes")
	var montana := await _nueva_montana(true)
	var jugador: Jugador = montana.get_node("Jugador")
	for otro in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e.especie != "aguila"):
		otro.remove_from_group("enemigos")
		otro.queue_free()
	var aguila: Aguila = get_tree().get_nodes_in_group("enemigos")[0]
	_dejar_solo(aguila)
	# El jugador lejos: que no baje a atacarlo.
	_poner_en_la_montana(jugador, montana.SENDERO[0])
	await _cuadros(2)
	var espacio := aguila.get_world_3d().direct_space_state
	# Un rumbo con aire libre entre el círculo y 14 m más afuera.
	var alto := aguila.casa + Vector3.UP * aguila.altura_de_vuelo
	var rumbo := Vector3.ZERO
	for i in 16:
		var probar := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var desde := alto + probar * Aguila.RADIO_DE_VUELO
		var libre := true
		for subir in [0.0, 4.0, 8.0]:
			var rayo := PhysicsRayQueryParameters3D.create(desde + Vector3.UP * subir, desde + probar * 14.0 + Vector3.UP * subir, Reglas.CAPA_MUNDO)
			libre = libre and espacio.intersect_ray(rayo).is_empty()
		if libre:
			rumbo = probar
			break
	_revisar(rumbo != Vector3.ZERO, "hay aire libre al costado del círculo de la primera águila")
	# La pared: 10 m de ancho y 6 de alto, a mitad de camino, de cara a ella.
	var circulo := alto + rumbo * Aguila.RADIO_DE_VUELO
	var salida := circulo + rumbo * 14.0
	var pared := StaticBody3D.new()
	pared.collision_layer = Reglas.CAPA_MUNDO
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(10.0, 6.0, 0.6)
	forma.shape = caja
	pared.add_child(forma)
	montana.add_child(pared)
	pared.global_transform = Transform3D(Basis.looking_at(rumbo, Vector3.UP), (circulo + salida) * 0.5)
	await _cuadros(2)
	# Vuelve a su círculo desde afuera: la pared queda en el medio.
	aguila.global_position = salida
	aguila._volver_a_su_circulo()
	var lado_antes := signf(pared.to_local(aguila.global_position).z)
	var atraveso := false
	var choco := false
	var mas_alta := -INF
	var espera := 0.0
	while aguila._estado != Aguila.Estado.PLANEANDO and espera < 10.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
		var local := pared.to_local(aguila.global_position)
		choco = choco or aguila.choco
		mas_alta = maxf(mas_alta, local.y)
		if signf(local.z) != lado_antes:
			lado_antes = signf(local.z)
			# Del otro lado: tiene que haber pasado por fuera de la pared.
			if absf(local.x) < caja.size.x * 0.5 + Aguila.RADIO_CHOQUE - 0.05 and absf(local.y) < caja.size.y * 0.5 + Aguila.RADIO_CHOQUE - 0.05:
				atraveso = true
	_revisar(choco and not atraveso, "volando hacia una pared no la atraviesa (la toca y sube %.1f m sobre su centro)" % mas_alta)
	_revisar(
		aguila._estado == Aguila.Estado.PLANEANDO,
		"pasa por encima y llega a su círculo (en %.1f s)" % espera
	)
	pared.queue_free()

	# Lejos de su lugar (atacando, la arrastraron o se perdió): vuelve.
	await _cuadros(2)
	aguila.global_position = aguila.casa + rumbo * (Aguila.LEJOS_DE_CASA + 6.0) + Vector3.UP * aguila.altura_de_vuelo
	aguila._estado = Aguila.Estado.ACECHANDO
	await _cuadros(2)
	var volviendo := aguila._estado == Aguila.Estado.SUBIENDO
	espera = 0.0
	while aguila._estado != Aguila.Estado.PLANEANDO and espera < 10.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	var en_casa := Vector2(aguila.global_position.x - aguila.casa.x, aguila.global_position.z - aguila.casa.z).length()
	_revisar(
		volviendo and aguila._estado == Aguila.Estado.PLANEANDO and en_casa < Aguila.RADIO_DE_VUELO + 1.0,
		"lejos de su lugar deja de atacar y vuelve a su círculo (en %.1f s)" % espera
	)
	# Muy abajo, metida en la montaña: aparece en su círculo.
	aguila.global_position = aguila.casa + Vector3.DOWN * (Aguila.ABAJO_DE_CASA * 2.0 + 5.0)
	await _cuadros(2)
	_revisar(
		aguila._estado == Aguila.Estado.PLANEANDO and aguila.global_position.y > aguila.casa.y + 2.0,
		"fuera del nivel (%.0f m abajo de su lugar) aparece en su círculo" % (Aguila.ABAJO_DE_CASA * 2.0 + 5.0)
	)
	_sacar_animales()
	montana.queue_free()
	await _cuadros(2)


func _probar_continuar() -> void:
	print("\n-- Continuar")
	Partida.borrar_guardado()
	var menu: Node = load(Partida.ESCENA_MENU).instantiate()
	add_child(menu)
	await _cuadros(2)
	_revisar(menu._continuar == null, "sin partida guardada, el menú no ofrece Continuar")
	menu.queue_free()
	await _cuadros(2)

	Partida.personaje = Partida.Personaje.NENA
	Partida.nombre = "Guardada"
	Partida.llegar_a_la_montana(42, 2, 9)
	# Como en otra sesión de juego: otro personaje elegido y nada en la mano.
	Partida.personaje = Partida.Personaje.VARON
	Partida.nombre = "Otro"
	Partida.equipaje = {}
	Partida.destino = ""
	menu = load(Partida.ESCENA_MENU).instantiate()
	add_child(menu)
	await _cuadros(2)
	_revisar(menu._continuar != null, "con partida guardada, el menú ofrece Continuar")
	if menu._continuar != null:
		menu._continuar.pressed.emit()
	_revisar(
		Partida.destino == Partida.ESCENA_MONTANA
		and Partida.personaje == Partida.Personaje.NENA and Partida.nombre == "Guardada"
		and Partida.equipaje == {"puntos": 42, "corazones": 2, "balas": 9},
		"Continuar vuelve a la montaña con el personaje, el nombre y lo guardado (%s)" % Partida.equipaje
	)
	menu.queue_free()
	await _cuadros(2)

	# Con una partida guardada, "Jugar" pregunta antes de borrarla.
	Partida.destino = ""
	menu = load(Partida.ESCENA_MENU).instantiate()
	add_child(menu)
	await _cuadros(2)
	menu._jugar.pressed.emit()
	_revisar(
		Partida.destino == "" and menu._confirmar.visible and "la montaña" in menu._confirmar.get_child(0).text,
		"con partida guardada, Jugar pregunta antes de empezar otra"
	)
	menu._confirmar.get_child(2).pressed.emit()
	_revisar(Partida.hay_guardado() and menu._jugar.is_visible_in_tree(), "Volver deja la partida guardada")
	menu._jugar.pressed.emit()
	menu._confirmar.get_child(3).pressed.emit()
	_revisar(Partida.destino == Partida.ESCENA_SELECCION and Partida.hay_guardado(), "Empezar una nueva va a elegir personaje sin borrar todavía la guardada")
	var seleccion: Node = load(Partida.ESCENA_SELECCION).instantiate()
	add_child(seleccion)
	await _cuadros(2)
	seleccion._empezar()
	_revisar(Partida.destino == Partida.ESCENA_ISLA and not Partida.hay_guardado(), "al empezar la partida nueva se borra la guardada")
	seleccion.queue_free()
	await _cuadros(2)
	menu.queue_free()
	await _cuadros(2)
	Partida.llegar_a_la_montana(42, 2, 9)

	for contenido in ["[1, 2]", '{"nivel": "otro"}']:
		var archivo := FileAccess.open(Partida.ruta_guardado, FileAccess.WRITE)
		archivo.store_string(contenido)
		archivo.close()
		_revisar(not Partida.hay_guardado(), "un guardado que no es de la montaña se ignora: %s" % contenido)
	Partida.borrar_guardado()
	Partida.personaje = Partida.Personaje.VARON
	Partida.nombre = "Prueba"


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


func _probar_herido_toma_el_turno() -> void:
	print("\n-- Un animal herido toma el turno")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var primero := _primero(animales, "cocodrilo")
	var segundo := _primero(animales, "pantera")
	var lugar := Vector3(30.0, 0.1, 40.0)
	jugador.global_position = lugar
	primero.global_position = lugar + Vector3(4.0, 0.0, 0.0)
	segundo.global_position = lugar + Vector3(-8.0, 0.0, 0.0)
	await _segundos(0.3)
	_revisar(
		primero._estado != Animal.Estado.QUIETO and segundo._estado == Animal.Estado.QUIETO,
		"persigue el primero y el segundo espera"
	)
	segundo.recibir_danio(1, jugador.global_position)
	await _cuadros(3)
	_revisar(segundo._estado != Animal.Estado.QUIETO, "el herido pasa a perseguir aunque no era su turno")
	_revisar(primero._estado == Animal.Estado.QUIETO, "el que perseguía le deja el lugar")
	isla.queue_free()
	await _cuadros(2)

	# Con el ajuste en 2, persiguen dos a la vez.
	Ajustes.guardar_numero("atacan_a_la_vez", 2)
	isla = await _nueva_isla()
	jugador = isla.get_node("Jugador")
	animales = get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	jugador.global_position = lugar
	for i in 3:
		animales[i].global_position = lugar + Vector3(-9.0 + 9.0 * i, 0.0, 6.0)
	await _segundos(0.3)
	var cazando := animales.filter(func(a): return a._estado != Animal.Estado.QUIETO)
	_revisar(cazando.size() == 2, "con el ajuste en 2, atacan dos a la vez (atacan %d)" % cazando.size())
	Ajustes.restaurar_juego()
	isla.queue_free()
	await _cuadros(2)


func _probar_empuje() -> void:
	print("\n-- El golpe empuja al animal")
	var empujes: Dictionary = Reglas.EMPUJE_TIRO
	_revisar(
		empujes["serpiente"] > empujes["pantera"] and empujes["pantera"] > empujes["cocodrilo"]
		and empujes["cocodrilo"] > empujes["gorila"],
		"cuanto más chico el animal, más lejos lo empuja el tiro"
	)
	for especie: String in ["serpiente", "pantera", "cocodrilo"]:
		var vuelve: float = empujes[especie] / Animal.ESPECIES[especie]["velocidad"]
		_revisar(vuelve <= 0.5, "%s: volver a acercarse le lleva %.2f s (a lo sumo medio segundo)" % [especie, vuelve])

	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var cocodrilo := _primero(animales, "cocodrilo")
	await _esperar_que_se_prepare(jugador, cocodrilo)

	# Un tiro que no le pega (apuntando para otro lado) no lo mueve.
	var antes := cocodrilo.global_position
	jugador.direccion_mirada = Vector3.BACK
	await _apretar("disparar")
	_revisar(
		cocodrilo.vida == Reglas.VIDA_COCODRILO and cocodrilo.global_position.distance_to(antes) < 0.05,
		"un tiro que no le pega no lo empuja"
	)
	await _segundos(1.6)
	jugador.corazones = 3
	jugador.balas = 5

	# El tiro que le pega lo corre en la dirección del tiro y la mordida llega más tarde.
	await _esperar_que_se_prepare(jugador, cocodrilo)
	antes = cocodrilo.global_position
	var separacion := jugador.global_position.distance_to(antes)
	await _apretar("disparar")
	_revisar(cocodrilo.esta_vivo(), "un tiro no mata al cocodrilo")
	await _cuadros(6)
	var corrido := jugador.global_position.distance_to(cocodrilo.global_position) - separacion
	_revisar(
		corrido > 0.5 and corrido < 1.0,
		"el tiro corre al cocodrilo %.1f m para atrás (se corrió %.2f m)" % [empujes["cocodrilo"], corrido]
	)
	var cuadros := 9
	while jugador.corazones == 3 and cuadros < 60 * 3:
		await _cuadros(1)
		cuadros += 1
	var tardo := cuadros / 60.0
	_revisar(
		jugador.corazones == 2 and tardo > 0.3 and tardo < 1.3,
		"vuelve a acercarse y muerde, a los %.2f s del tiro" % tardo
	)
	cocodrilo.recibir_danio(10, jugador.global_position)

	# El machete empuja la mitad.
	await _segundos(1.5)
	jugador.corazones = 3
	var otro := _primero(animales, "cocodrilo")
	await _apretar("cambiar_arma")
	await _esperar_que_se_prepare(jugador, otro)
	separacion = jugador.global_position.distance_to(otro.global_position)
	await _apretar("disparar")
	await _cuadros(4)
	corrido = jugador.global_position.distance_to(otro.global_position) - separacion
	_revisar(
		otro.vida == Reglas.VIDA_COCODRILO - Reglas.DANIO_MACHETE and corrido > 0.25 and corrido < 0.55,
		"el machetazo lo corre la mitad (se corrió %.2f m)" % corrido
	)
	await _apretar("cambiar_arma")

	# El gorila también retrocede.
	var gorila: Gorila = get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Gorila)[0]
	jugador._empujar(gorila, 1.0)
	_revisar(is_equal_approx(gorila._empuje.length(), empujes["gorila"]), "el tiro hace retroceder al gorila")
	isla.queue_free()
	await _cuadros(2)


## Pone al jugador frente al animal y espera a que esté por morder (quieto).
func _esperar_que_se_prepare(jugador: Jugador, animal: Animal) -> void:
	_poner_jugador_frente_a(jugador, animal, 1.5)
	animal.alertar()
	for i in 240:
		if animal._estado == Animal.Estado.PREPARANDO:
			return
		await _cuadros(1)


func _probar_inicio_seguro() -> void:
	print("\n-- Inicio seguro")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var mas_cerca := INF
	for animal: Animal in animales:
		mas_cerca = minf(mas_cerca, animal.global_position.distance_to(isla.INICIO))
	_revisar(
		mas_cerca >= isla.DISTANCIA_INICIO_SEGURO,
		"ningún animal arranca a menos de %d m del inicio (el más cercano, a %.1f m)"
		% [isla.DISTANCIA_INICIO_SEGURO, mas_cerca]
	)
	await _segundos(3.0)
	var despiertos := animales.filter(func(a): return a._estado != Animal.Estado.QUIETO)
	_revisar(
		despiertos.is_empty() and jugador.corazones == 3,
		"quieto en el inicio, nadie lo ataca (lo persiguen %d)" % despiertos.size()
	)
	isla.queue_free()
	await _cuadros(2)

	# Con muchos animales, tampoco.
	Ajustes.guardar_animales({"serpiente": 30, "pantera": 30, "cocodrilo": 30})
	isla = await _nueva_isla()
	mas_cerca = INF
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		mas_cerca = minf(mas_cerca, animal.global_position.distance_to(isla.INICIO))
	_revisar(
		mas_cerca >= isla.DISTANCIA_INICIO_SEGURO,
		"con 30 de cada especie, el más cercano queda a %.1f m" % mas_cerca
	)
	Ajustes.restaurar_juego()
	isla.queue_free()
	await _cuadros(2)


func _probar_camara_con_teclado() -> void:
	print("\n-- Cámara con el teclado")
	var isla := await _nueva_isla()
	var camara: CamaraSeguimiento = isla.get_node("Camara")
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		animal.queue_free()
	Input.action_press("camara_derecha")
	await _cuadros(30)
	Input.action_release("camara_derecha")
	_revisar(camara.giro == 0.0, "sin jugar (mouse suelto), las teclas no mueven la cámara")
	camara.girar_sin_mouse_atrapado = true
	Input.action_press("camara_derecha")
	await _cuadros(30)
	Input.action_release("camara_derecha")
	_revisar(
		is_equal_approx(camara.giro, -CamaraSeguimiento.GIRO_TECLAS * 0.5),
		"X o punto la giran a la derecha (giró %.2f rad en medio segundo)" % -camara.giro
	)
	Input.action_press("camara_izquierda")
	await _cuadros(60)
	Input.action_release("camara_izquierda")
	_revisar(camara.giro > 0.0, "Z o coma la giran a la izquierda")
	# Caminando de costado con el mouse quieto, la cámara acompaña.
	var giro := camara.giro
	await _caminar("derecha", 1.0)
	_revisar(camara.giro < giro - 0.5, "caminar a la derecha la va girando hacia ahí")
	# Si el mouse se movió hace poco, no acompaña.
	camara._mouse_quieto = 0.0
	giro = camara.giro
	await _caminar("derecha", 1.0)
	_revisar(is_equal_approx(camara.giro, giro), "con el mouse en uso, no gira sola")
	isla.queue_free()
	await _cuadros(2)


func _probar_gorila_en_el_borde() -> void:
	print("\n-- Gorila en el borde de su zona")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var hud: Hud = isla.get_node("Hud")
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		animal.queue_free()
	var gorila: Gorila = get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Gorila)[0]
	gorila.recibir_danio(4, jugador.global_position)
	# El jugador justo afuera de las antorchas; el gorila, en el borde, a 3,4 m:
	# muy lejos para golpear y muy cerca para tirar cocos.
	gorila.global_position = isla.CENTRO_ZONA_GORILA + Vector3(0, 0.1, isla.RADIO_ZONA_GORILA - 0.1)
	_mover_jugador(jugador, isla.CENTRO_ZONA_GORILA + Vector3(0, 0, isla.RADIO_ZONA_GORILA + 4.5))
	var tiro_coco := false
	for i in 60 * 5:
		await _cuadros(1)
		if _buscar(isla, Coco) != null:
			tiro_coco = true
			break
	_revisar(tiro_coco, "desde el borde, le tira cocos al que se queda justo afuera")

	# Si el jugador se va lejos, se duerme y conserva la vida.
	_mover_jugador(jugador, isla.INICIO)
	await _cuadros(4)
	_revisar(
		gorila._estado == Gorila.Estado.DORMIDO and gorila.vida == Reglas.VIDA_GORILA - 4,
		"si el jugador se va lejos, se vuelve a dormir con la vida que tenía"
	)
	_revisar(not hud._caja_gorila.visible, "se va la barra de vida del gorila")
	_mover_jugador(jugador, isla.CENTRO_ZONA_GORILA + Vector3(0, 0, 12))
	await _segundos(0.3)
	_revisar(
		gorila._estado != Gorila.Estado.DORMIDO and hud._caja_gorila.visible, "al volver, se despierta de nuevo"
	)
	isla.queue_free()
	await _cuadros(2)


## El gorila movido por código (CuerpoGorila): se golpea el pecho al
## despertar, anda sin patinar, el manotazo pega en su momento (no al
## empezar) y los tiros lo sacuden.
func _probar_gorila_se_mueve() -> void:
	print("\n-- El gorila se mueve como gorila")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		animal.queue_free()
	var gorila: Gorila = get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Gorila)[0]
	var cuerpo: CuerpoGorila = gorila._modelo.cuerpo
	_mover_jugador(jugador, isla.CENTRO_ZONA_GORILA + Vector3(0, 0, 12))
	await _segundos(0.3)
	_revisar(cuerpo.accion() == "pecho", "al despertar se para y se golpea el pecho (hace %s)" % cuerpo.accion())
	# Mientras se acerca, las manos y los pies llegan a donde apoyan.
	await _segundos(2.0)
	_mover_jugador(jugador, gorila.global_position + Vector3(0, 0, 11))
	var peor := 0.0
	var anduvo := false
	for i in 60:
		await _cuadros(1)
		if gorila._estado == Gorila.Estado.ACERCANDOSE and gorila.velocity.length() > 1.0:
			anduvo = true
			for miembro: String in cuerpo.errores:
				peor = maxf(peor, cuerpo.errores[miembro])
	_revisar(anduvo and peor < 0.2, "anda en cuatro patas sin patinar (las manos y los pies quedan a %.2f m de donde apoyan)" % peor)
	# El manotazo: pega en el momento del golpe, no al empezar.
	jugador.corazones = 3
	jugador._invulnerable = 0.0
	gorila._ataque = ""
	gorila._estado = Gorila.Estado.ACERCANDOSE
	gorila._espera_embestida = 99.0
	var frente := -gorila.global_transform.basis.z
	_mover_jugador(jugador, gorila.global_position + frente * (gorila.radio() + 1.5))
	var empezo := -1.0
	var pego := -1.0
	var t := 0.0
	for i in 60 * 3:
		await _cuadros(1)
		t += 1.0 / 60.0
		if empezo < 0.0 and gorila._estado == Gorila.Estado.ATACANDO and gorila._ataque in ["manotazo", "golpe_piso"]:
			empezo = t
		if pego < 0.0 and jugador.corazones < 3:
			pego = t
			break
	_revisar(
		empezo >= 0.0 and pego - empezo > 0.4,
		"el golpe de cerca se prepara y pega después (a los %.2f s de empezar)" % (pego - empezo)
	)
	# Un tiro lo sacude.
	await _segundos(1.5)
	gorila.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
	await _cuadros(4)
	_revisar(cuerpo._sacudida.length() > 3.0, "un tiro lo sacude (%.1f°)" % cuerpo._sacudida.length())
	isla.queue_free()
	await _cuadros(2)


func _probar_ajustes_de_juego() -> void:
	print("\n-- Ajustes de juego")
	var isla := await _nueva_isla()
	_revisar(_corazones_del_camino(isla) == 4, "por defecto hay 4 corazones en el camino")
	isla.queue_free()
	await _cuadros(2)

	var pantalla := PantallaAjustes.new()
	add_child(pantalla)
	await _cuadros(2)
	pantalla._numeros["corazones_camino"].value = 0
	pantalla._dificultad.select(Dificultad.Nivel.DIFICIL)
	pantalla._dificultad.item_selected.emit(Dificultad.Nivel.DIFICIL)
	_revisar(
		Ajustes.numero("corazones_camino") == 0 and Ajustes.numero("dificultad") == Dificultad.Nivel.DIFICIL,
		"la pantalla Ajustes guarda cada cambio"
	)
	isla = await _nueva_isla()
	_revisar(_corazones_del_camino(isla) == 0, "con el ajuste en 0, no hay corazones en el camino")
	isla.queue_free()
	await _cuadros(2)
	pantalla._restaurar_juego()
	_revisar(
		Ajustes.numero("corazones_camino") == 4 and Ajustes.numero("dificultad") == Dificultad.Nivel.MEDIA
		and Ajustes.numero("atacan_a_la_vez") == 1,
		"restaurar vuelve todo a los valores de siempre"
	)
	pantalla.queue_free()
	await _cuadros(2)


func _probar_calidad_grafica() -> void:
	print("\n-- Calidad gráfica")
	var medir := func(isla: Node3D) -> Dictionary:
		var plantas := 0
		for nodo in get_tree().get_nodes_in_group("plantas"):
			plantas += (nodo as MultiMeshInstance3D).multimesh.instance_count
		var objetos := isla.get_children().filter(func(h): return h is Recolectable or h is Animal)
		return {
			"plantas": plantas,
			"objetos": objetos.map(func(o): return (o as Node3D).global_position.round()),
			"escala": get_tree().root.scaling_3d_scale,
			"linterna": (isla.get_node("Jugador/Linterna") as Light3D).shadow_enabled,
		}
	var isla := await _nueva_isla()
	var alta: Dictionary = medir.call(isla)
	_revisar(
		is_equal_approx(alta["escala"], 0.67) and alta["linterna"],
		"por defecto, calidad alta: escala 3D 0,67 y linterna con sombras"
	)
	isla.queue_free()
	await _cuadros(2)

	Ajustes.guardar_numero("calidad", 0)
	isla = await _nueva_isla()
	var baja: Dictionary = medir.call(isla)
	_revisar(
		is_equal_approx(baja["escala"], 0.5) and not baja["linterna"],
		"en baja: escala 3D 0,5 y linterna sin sombras"
	)
	var fraccion: float = float(baja["plantas"]) / alta["plantas"]
	_revisar(
		fraccion > 0.45 and fraccion < 0.55,
		"en baja se siembra la mitad de las plantas (%d de %d)" % [baja["plantas"], alta["plantas"]]
	)
	_revisar(baja["objetos"] == alta["objetos"], "los animales, las balas y los corazones quedan en el mismo lugar")

	# Desde la pantalla de ajustes se aplica en el momento.
	var pantalla := PantallaAjustes.new()
	add_child(pantalla)
	await _cuadros(2)
	pantalla._guardar_calidad(Calidad.ALTA)
	_revisar(
		is_equal_approx(get_tree().root.scaling_3d_scale, 0.67)
		and (isla.get_node("Jugador/Linterna") as Light3D).shadow_enabled,
		"al elegir Alta en Ajustes, cambia en el momento"
	)
	_revisar(Ajustes.numero("calidad") == Calidad.ALTA, "y queda guardada")
	pantalla.queue_free()
	isla.queue_free()
	await _cuadros(2)


func _probar_sonido_y_controles() -> void:
	print("\n-- Ajustes de sonido y controles")
	var musica := AudioServer.get_bus_index(Sonido.BUS_MUSICA)
	var efectos := AudioServer.get_bus_index(Sonido.BUS_EFECTOS)
	_revisar(musica > 0 and efectos > 0 and musica != efectos, "la música y los efectos tienen cada uno su canal")
	var isla := await _nueva_isla()
	var camara: CamaraSeguimiento = isla.get_node("Camara")
	var pantalla := PantallaAjustes.new()
	add_child(pantalla)
	await _cuadros(2)
	pantalla._numeros["volumen_musica"].value = 5
	_revisar(
		Ajustes.numero("volumen_musica") == 5
		and is_equal_approx(AudioServer.get_bus_volume_db(musica), linear_to_db(0.5))
		and not AudioServer.is_bus_mute(musica),
		"la música a 5 queda a la mitad de volumen"
	)
	pantalla._numeros["volumen_musica"].value = 0
	_revisar(
		AudioServer.is_bus_mute(musica) and not AudioServer.is_bus_mute(efectos),
		"la música en 0 se apaga y los efectos siguen"
	)
	pantalla._numeros["volumen_musica"].value = 8
	await _tocar_tecla(KEY_M)
	_revisar(Ajustes.numero("silencio") == 1, "el silencio de la M queda guardado")
	await _tocar_tecla(KEY_M)
	_revisar(Ajustes.numero("silencio") == 0 and not Sonido.esta_silenciado(), "y también cuando se vuelve a prender")

	_revisar(is_equal_approx(camara.sensibilidad, CamaraSeguimiento.SENSIBILIDAD_BASE), "sensibilidad 5: la de siempre")
	pantalla._numeros["sensibilidad"].value = 10
	_revisar(
		is_equal_approx(camara.sensibilidad, CamaraSeguimiento.SENSIBILIDAD_BASE * 2.0),
		"sensibilidad 10: el doble, aplicada en el momento"
	)
	pantalla._invertir.button_pressed = true
	_revisar(
		camara._sentido_vertical == -1.0 and Ajustes.numero("invertir_vertical") == 1,
		"invertir el eje vertical se aplica y se guarda"
	)
	pantalla._invertir.button_pressed = false
	pantalla._numeros["sensibilidad"].value = 5
	pantalla.queue_free()
	isla.queue_free()
	await _cuadros(2)


func _probar_menus() -> void:
	print("\n-- Menús")
	var creditos := PantallaCreditos.leer()
	var autores := creditos.map(func(c): return c["autor"])
	_revisar(
		creditos.size() > 15 and autores.any(func(a): return "Kevin MacLeod" in a)
		and autores.any(func(a): return "planeta-elefante" in a),
		"los créditos salen de CREDITOS.md (%d renglones)" % creditos.size()
	)
	_revisar(
		creditos.filter(func(c): return c["licencia"].begins_with("CC-BY")).all(func(c): return c["enlace"].begins_with("http")),
		"cada crédito CC-BY muestra su enlace"
	)
	var menu: Node = load(Partida.ESCENA_MENU).instantiate()
	add_child(menu)
	await _cuadros(2)
	menu._mostrar_creditos()
	_revisar(menu._creditos.visible and not menu._contenido.visible, "el menú abre los créditos")
	menu._creditos.cerrar()
	_revisar(menu._contenido.visible, "y Volver regresa al menú")
	var boton_creditos: Button = menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "Créditos")[0]
	boton_creditos.grab_focus()
	menu._mostrar_creditos()
	menu._creditos.cerrar()
	_revisar(boton_creditos.has_focus(), "al volver de los créditos el foco queda en su botón")
	menu.queue_free()
	await _cuadros(2)

	# Selección: el foco arranca en una tarjeta y el nombre se recuerda.
	Ajustes.guardar_nombre("Vale")
	var seleccion: Node = load(Partida.ESCENA_SELECCION).instantiate()
	add_child(seleccion)
	await _cuadros(2)
	_revisar(seleccion._nombre.text == "Vale", "la selección recuerda el último nombre")
	var con_foco := get_viewport().gui_get_focus_owner()
	_revisar(con_foco == seleccion._nena or con_foco == seleccion._varon, "el foco arranca en un personaje")
	seleccion._varon.grab_focus()
	await _cuadros(1)
	_revisar(seleccion._varon.button_pressed, "al llegar con el teclado a una tarjeta, queda elegida")
	_revisar(
		seleccion._varon.get_node(seleccion._varon.focus_neighbor_right) == seleccion._nena,
		"con la flecha derecha se pasa a la otra"
	)
	seleccion.queue_free()
	Ajustes.guardar_nombre("")
	await _cuadros(2)

	# Pausa: reiniciar, volver al menú y salir piden un segundo toque.
	var isla := await _nueva_isla()
	var hud: Hud = isla.get_node("Hud")
	var reinicios := [0]
	# La isla conecta esta señal a cambiar de escena: acá reemplazaría a la prueba.
	for conexion in hud.jugar_de_nuevo.get_connections():
		hud.jugar_de_nuevo.disconnect(conexion["callable"])
	hud.jugar_de_nuevo.connect(func() -> void: reinicios[0] += 1)
	hud._alternar_pausa()
	var reiniciar: Button = null
	for boton: Button in hud._caja_pausa.find_children("*", "Button", true, false):
		if boton.text == "Reiniciar":
			reiniciar = boton
	_revisar(reiniciar != null, "la pausa tiene Reiniciar")
	reiniciar.pressed.emit()
	_revisar(reinicios[0] == 0 and reiniciar.text != "Reiniciar", "el primer toque solo pregunta")
	reiniciar.pressed.emit()
	_revisar(reinicios[0] == 1, "el segundo toque reinicia")
	get_tree().paused = false
	isla.queue_free()
	await _cuadros(2)


func _corazones_del_camino(isla: Node3D) -> int:
	var cuantos := 0
	for hijo in isla.get_children():
		var objeto := hijo as Recolectable
		if objeto and objeto.tipo == Recolectable.Tipo.CORAZON and not objeto.is_in_group("corazones_zona") and not objeto.is_in_group("corazones_inicio"):
			cuantos += 1
	return cuantos


func _probar_corazon_con_vida_llena() -> void:
	print("\n-- Corazón con la vida llena")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		animal.queue_free()
	# Con la vida llena, el corazón queda en el piso; con un corazón menos, lo agarra.
	var corazon := Recolectable.new()
	corazon.tipo = Recolectable.Tipo.CORAZON
	isla.add_child(corazon)
	corazon.global_position = jugador.global_position
	await _cuadros(6)
	_revisar(
		is_instance_valid(corazon) and jugador.corazones == 3,
		"con 3 corazones no gasta el del piso (tiene %d)" % jugador.corazones
	)
	jugador.corazones = 2
	await _cuadros(6)
	_revisar(
		not is_instance_valid(corazon) and jugador.corazones == 3, "con 2 corazones lo agarra y vuelve a 3"
	)
	isla.queue_free()
	await _cuadros(2)


func _probar_morir_agachado() -> void:
	print("\n-- Morir agachado")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	Input.action_press("agacharse")
	await _cuadros(3)
	_revisar(
		is_equal_approx((jugador._colision.shape as CapsuleShape3D).height, Jugador.ALTURA_AGACHADO),
		"agachado, la cápsula mide 1 m"
	)
	jugador.corazones = 1
	jugador.recibir_danio(1, Vector3.ZERO)
	_revisar(not jugador.vivo, "muere agachado")
	Input.action_release("agacharse")
	isla.queue_free()
	await _cuadros(2)
	isla = await _nueva_isla()
	jugador = isla.get_node("Jugador")
	_revisar(
		is_equal_approx((jugador._colision.shape as CapsuleShape3D).height, Jugador.ALTURA_PARADO)
		and not jugador.agachado,
		"la partida siguiente arranca parado, con la cápsula entera"
	)
	isla.queue_free()
	await _cuadros(2)


func _probar_pausa() -> void:
	print("\n-- Pausa")
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var hud: Hud = isla.get_node("Hud")
	for animal in get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal):
		animal.queue_free()
	await _tocar_tecla(KEY_P)
	_revisar(get_tree().paused and hud._pausa.visible, "P pausa")
	hud._mostrar_ajustes()
	_revisar(hud._ajustes.visible and not hud._caja_pausa.visible, "desde la pausa se abren los Ajustes")
	hud._ajustes.cerrar()
	_revisar(hud._caja_pausa.visible, "Volver regresa a la pausa")
	await _tocar_tecla(KEY_P)
	_revisar(not get_tree().paused, "otra P sigue la partida")
	hud.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_revisar(get_tree().paused, "al perder el foco la ventana, se pausa sola")
	hud._alternar_pausa()
	jugador.corazones = 1
	jugador.recibir_danio(1, Vector3.ZERO)
	await _tocar_tecla(KEY_P)
	_revisar(not get_tree().paused, "muerto, no se puede pausar")
	hud.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_revisar(not get_tree().paused, "muerto, tampoco se pausa al perder el foco")
	get_tree().paused = false
	isla.queue_free()
	await _cuadros(2)


## El DualSense de PS5, con eventos simulados (no hay uno conectado en las
## pruebas). En Godot: A es ✕, B es ○, Y es △, START es Options.
func _probar_control_ps5() -> void:
	print("\n-- Control de PS5")
	for id in Input.get_connected_joypads():
		print("  (conectado: %d, %s)" % [id, Input.get_joy_name(id)])
	var tema := get_tree().root.theme
	_revisar(
		tema != null and tema.has_stylebox("focus", "Button") and tema.has_stylebox("tab_focus", "TabBar"),
		"los menús tienen un borde de foco visible"
	)
	# Botones y acciones.
	var esperadas := [
		[JOY_BUTTON_A, "ui_accept"], [JOY_BUTTON_B, "ui_cancel"], [JOY_BUTTON_B, "agacharse"],
		[JOY_BUTTON_Y, "cambiar_arma"], [JOY_BUTTON_START, "pausa"], [JOY_BUTTON_LEFT_SHOULDER, "correr"], [JOY_BUTTON_LEFT_STICK, "correr"],
		[JOY_BUTTON_RIGHT_SHOULDER, "disparar"], [JOY_BUTTON_DPAD_DOWN, "ui_down"],
	]
	for par: Array in esperadas:
		_boton_ps(par[0], true)
		# Los eventos se reparten en el cuadro de dibujo: con uno solo, a veces
		# todavía no llegó.
		await get_tree().process_frame
		await get_tree().process_frame
		var apretada := Input.is_action_pressed(par[1])
		_boton_ps(par[0], false)
		await get_tree().process_frame
		await get_tree().process_frame
		_revisar(apretada, "el botón %d hace %s" % [par[0], par[1]])
	_revisar(Controles.usando_joystick and Controles.nombre("agacharse") == "○", "tocado el control, los textos nombran sus botones")
	_revisar("Options" in Hud._texto_controles(), "la ayuda de la pausa muestra los botones de PS")
	await _tocar_tecla(KEY_SHIFT)
	_revisar(
		not Controles.usando_joystick and Controles.nombre("agacharse") == "C o Enter",
		"una tecla vuelve a los nombres del teclado"
	)
	# Zona muerta: un temblor de la palanca no camina; inclinarla, sí.
	await _palanca(JOY_AXIS_LEFT_Y, -0.15)
	_revisar(Input.get_vector("izquierda", "derecha", "adelante", "atras") == Vector2.ZERO, "la palanca casi quieta no mueve")
	await _palanca(JOY_AXIS_LEFT_Y, -0.35)
	var leve := Input.get_vector("izquierda", "derecha", "adelante", "atras")
	_revisar(leve.y < -0.05 and leve.y > -0.5, "inclinada un tercio camina despacio (%.2f)" % leve.y)
	await _palanca(JOY_AXIS_LEFT_Y, 0.0)

	# Jugando en la isla.
	var isla := await _nueva_isla()
	var jugador: Jugador = isla.get_node("Jugador")
	var camara: CamaraSeguimiento = isla.get_node("Camara")
	var hud: Hud = isla.get_node("Hud")
	_sacar_animales()
	var desde := jugador.global_position
	await _palanca(JOY_AXIS_LEFT_Y, -1.0)
	await _cuadros(40)
	await _palanca(JOY_AXIS_LEFT_Y, 0.0)
	_revisar(jugador.global_position.distance_to(desde) > 1.5, "la palanca izquierda lo hace caminar")
	await _palanca(JOY_AXIS_TRIGGER_LEFT, 0.2)
	_revisar(not Input.is_action_pressed("correr"), "L2 apenas rozado no corre")
	await _palanca(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _palanca(JOY_AXIS_LEFT_Y, -1.0)
	await _cuadros(20)
	var corre := Vector2(jugador.velocity.x, jugador.velocity.z).length()
	await _palanca(JOY_AXIS_LEFT_Y, 0.0)
	await _palanca(JOY_AXIS_TRIGGER_LEFT, 0.0)
	_revisar(
		absf(corre - jugador.velocidad_correr) < 0.5,
		"L2 apretado corre (%.1f m/s, corriendo %.1f)" % [corre, jugador.velocidad_correr]
	)
	var giro := camara.giro
	await _palanca(JOY_AXIS_RIGHT_X, 1.0)
	await _cuadros(30)
	await _palanca(JOY_AXIS_RIGHT_X, 0.0)
	_revisar(
		camara.giro < giro - 0.8,
		"la palanca derecha gira la cámara aun con el mouse suelto (%.2f rad en medio segundo)" % (giro - camara.giro)
	)
	var angulo := camara.angulo_grados
	await _palanca(JOY_AXIS_RIGHT_Y, -1.0)
	await _cuadros(20)
	await _palanca(JOY_AXIS_RIGHT_Y, 0.0)
	_revisar(camara.angulo_grados < angulo - 5.0, "palanca derecha arriba: mira al cielo")
	await _cuadros(10)
	_revisar(
		jugador.direccion_mirada.dot(camara.adelante()) > 0.9, "con el control apunta hacia donde mira la cámara"
	)
	Input.stop_joy_vibration(0)
	var balas := jugador.balas
	await _palanca(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _cuadros(3)
	await _palanca(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_revisar(jugador.balas == balas - 1, "R2 dispara")
	var vibracion := Input.get_joy_vibration_strength(0)
	_revisar(vibracion.x > 0.0 and vibracion.y > 0.0 and vibracion.y <= 0.5, "el tiro vibra suave (%s)" % vibracion)
	Input.stop_joy_vibration(0)
	jugador.recibir_danio(1, jugador.global_position + Vector3.FORWARD)
	vibracion = Input.get_joy_vibration_strength(0)
	_revisar(vibracion.y > 0.3 and vibracion.y < 1.0, "el golpe vibra más, sin llegar al máximo (%s)" % vibracion)
	Input.stop_joy_vibration(0)
	var arma := jugador.arma
	await _tocar_boton_ps(JOY_BUTTON_Y)
	await _cuadros(2)
	_revisar(jugador.arma != arma, "△ cambia de arma")
	await _tocar_boton_ps(JOY_BUTTON_START)
	_revisar(get_tree().paused and hud._pausa.visible, "Options pausa")
	_revisar(get_viewport().gui_get_focus_owner() != null, "en la pausa hay un botón con el foco")
	_revisar("Options" in hud._ayuda.text, "y la ayuda nombra los botones del control")
	await _tocar_boton_ps(JOY_BUTTON_B)
	_revisar(not get_tree().paused, "○ sigue la partida")
	await _tocar_boton_ps(JOY_BUTTON_START)
	await _tocar_boton_ps(JOY_BUTTON_START)
	_revisar(not get_tree().paused, "otro Options también")
	isla.queue_free()
	await _cuadros(2)

	# Menú de inicio: cruceta, ✕, L1/R1 y ○.
	var menu: Node = load(Partida.ESCENA_MENU).instantiate()
	add_child(menu)
	await _cuadros(2)
	var primero: Button = menu._continuar if menu._continuar else menu._jugar
	_revisar(get_viewport().gui_get_focus_owner() == primero, "el foco arranca en %s" % primero.text)
	_revisar(menu._pantalla_completa.text == "Pantalla completa", "con el control, los botones no nombran la tecla F")
	var foco: Button = null
	for i in 4:
		await _tocar_boton_ps(JOY_BUTTON_DPAD_DOWN)
		foco = get_viewport().gui_get_focus_owner() as Button
		if foco and foco.text == "Ajustes":
			break
	_revisar(foco != null and foco.text == "Ajustes", "la cruceta baja hasta Ajustes")
	await _tocar_boton_ps(JOY_BUTTON_A)
	_revisar(menu._ajustes.visible, "✕ abre los Ajustes")
	await _tocar_boton_ps(JOY_BUTTON_RIGHT_SHOULDER)
	_revisar(menu._ajustes._pestanas.current_tab == 1, "R1 pasa a la pestaña siguiente")
	await _tocar_boton_ps(JOY_BUTTON_LEFT_SHOULDER)
	_revisar(menu._ajustes._pestanas.current_tab == 0, "L1 vuelve")
	var serpientes: SpinBox = menu._ajustes._numeros.values()[0]
	var cuantas := serpientes.value
	serpientes.get_line_edit().grab_focus()
	await _tocar_boton_ps(JOY_BUTTON_DPAD_RIGHT)
	_revisar(serpientes.value == cuantas + 1, "la cruceta a la derecha sube un número")
	await _tocar_boton_ps(JOY_BUTTON_DPAD_LEFT)
	_revisar(serpientes.value == cuantas, "y a la izquierda lo baja")
	await _tocar_boton_ps(JOY_BUTTON_B)
	_revisar(not menu._ajustes.visible and menu._contenido.visible, "○ cierra los Ajustes")
	menu._mostrar_creditos()
	await _tocar_boton_ps(JOY_BUTTON_B)
	_revisar(not menu._creditos.visible and menu._contenido.visible, "○ cierra los Créditos")
	menu.queue_free()
	await _cuadros(2)

	# Selección: tarjeta, nombre y "¡A la isla!" solo con la cruceta y ✕.
	var seleccion: Node = load(Partida.ESCENA_SELECCION).instantiate()
	add_child(seleccion)
	await _cuadros(2)
	await _tocar_boton_ps(JOY_BUTTON_DPAD_RIGHT)
	_revisar(seleccion._nena.button_pressed, "la cruceta elige la otra tarjeta")
	await _tocar_boton_ps(JOY_BUTTON_DPAD_DOWN)
	await _tocar_boton_ps(JOY_BUTTON_DPAD_DOWN)
	foco = get_viewport().gui_get_focus_owner() as Button
	_revisar(foco != null and foco.text == "¡A la isla!", "baja por el nombre hasta ¡A la isla!")
	Partida.destino = ""
	await _tocar_boton_ps(JOY_BUTTON_A)
	_revisar(Partida.destino == Partida.ESCENA_ISLA, "✕ empieza la partida")
	Partida.destino = ""
	await _tocar_boton_ps(JOY_BUTTON_B)
	_revisar(Partida.destino == Partida.ESCENA_MENU, "○ vuelve al menú")
	Partida.destino = ""
	seleccion.queue_free()
	await _tocar_tecla(KEY_SHIFT)
	await _cuadros(2)


func _boton_ps(boton: JoyButton, apretado: bool) -> void:
	var evento := InputEventJoypadButton.new()
	evento.button_index = boton
	evento.device = 0
	evento.pressed = apretado
	evento.pressure = 1.0 if apretado else 0.0
	Input.parse_input_event(evento)


func _tocar_boton_ps(boton: JoyButton) -> void:
	for apretado in [true, false]:
		_boton_ps(boton, apretado)
		await get_tree().process_frame
		await get_tree().process_frame


func _palanca(eje: JoyAxis, valor: float) -> void:
	var evento := InputEventJoypadMotion.new()
	evento.device = 0
	evento.axis = eje
	evento.axis_value = valor
	Input.parse_input_event(evento)
	await get_tree().process_frame
	await get_tree().process_frame


func _probar_partida_perdida() -> void:
	print("\n-- Partida perdida")
	Records.borrar()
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
	_revisar(not "Nuevo récord" in hud._puntos_final.text, "con 0 puntos no dice Nuevo récord (dice: %s)" % hud._puntos_final.text)
	_revisar(hud._boton_final.disabled, "los botones del cartel arrancan apagados (no se saltea con Espacio)")
	await _segundos(Hud.ESPERA_BOTONES_FINAL + 0.2)
	_revisar(not hud._boton_final.disabled and not hud._boton_menu_final.disabled, "un segundo después se pueden apretar")
	isla.queue_free()
	await _cuadros(2)


# --- Ayudas -----------------------------------------------------------------


## En la isla van los protagonistas con ropa de selva y en la montaña, los
## mismos con abrigo (otro modelo).
func _probar_ropa_por_nivel() -> void:
	print("\n-- Ropa por nivel")
	var modelos := {
		Partida.Personaje.NENA: ["la mujer", "protagonista_tripo.glb", "protagonista_tripo_abrigo.glb"],
		Partida.Personaje.VARON: ["el varón", "protagonista_varon_tripo.glb", "protagonista_varon_tripo_abrigo.glb"],
	}
	var antes := Partida.personaje
	for personaje: Partida.Personaje in modelos:
		Partida.personaje = personaje
		var isla := await _nueva_isla()
		var en_la_isla := _archivo_del_modelo(isla.get_node("Jugador"))
		_revisar(en_la_isla == modelos[personaje][1], "en la isla %s va con ropa de selva (%s)" % [modelos[personaje][0], en_la_isla])
		isla.queue_free()
		await _cuadros(2)
		var montana := await _nueva_montana()
		var jugador: Jugador = montana.get_node("Jugador")
		var en_la_montana := _archivo_del_modelo(jugador)
		_revisar(en_la_montana == modelos[personaje][2], "en la montaña %s va con abrigo (%s)" % [modelos[personaje][0], en_la_montana])
		_revisar(
			jugador._modelo is ModeloTripo and jugador._modelo.armas.has("pico") and jugador._modelo.esqueleto.find_bone("RightHand") >= 0,
			"con abrigo, %s tiene esqueleto humanoide y lleva el pico" % modelos[personaje][0]
		)
		montana.queue_free()
		await _cuadros(2)
	Partida.personaje = antes
	var sin_esa_ropa := ModeloHumano.crear("varon", "traje de baño")
	_revisar(
		_archivo_del_modelo_de(sin_esa_ropa) == "protagonista_varon_tripo.glb",
		"si no hay modelo con la ropa pedida, queda el de siempre"
	)
	sin_esa_ropa.free()


func _archivo_del_modelo(jugador: Jugador) -> String:
	return _archivo_del_modelo_de(jugador._modelo)


## El archivo del que salió el cuerpo de un modelo (el dueño de su esqueleto).
func _archivo_del_modelo_de(modelo: ModeloHumano) -> String:
	return (modelo.esqueleto.owner as Node).scene_file_path.get_file()


func _nueva_isla() -> Node3D:
	# Sin cambiar de escena, un "Jugar de nuevo" anterior deja anotado el punto
	# de control: las pruebas arrancan del principio.
	Partida.en_el_jefe = ""
	var isla: Node3D = ESCENA_ISLA.instantiate()
	add_child(isla)
	await _cuadros(3)
	return isla


## Las pruebas del recorrido van sin animales (se meterían en el medio); las
## que los prueban piden "con_animales".
func _nueva_montana(con_animales := false) -> Node3D:
	Partida.en_el_jefe = ""
	var montana: Node3D = ESCENA_MONTANA.instantiate()
	add_child(montana)
	await _cuadros(3)
	if not con_animales:
		_sacar_animales()
	return montana


## Cuántas veces le pega el animal en 8 s al que está colgado de la pared con
## los pies a "altura" del pie (si se suelta por el golpe, se lo vuelve a colgar).
func _golpes_al_que_trepa(montana: Node3D, jugador: Jugador, animal: Animal, altura: float) -> int:
	var pared: RocaTrepable = montana.get_node("Roca18")
	jugador.corazones = 99
	jugador._invulnerable = 0.0
	jugador._empezar_a_trepar(pared, 0.0, altura, false)
	animal.global_position = pared.punto_de_la_cara(0.0, 0.0, 4.0) + Vector3.UP * 0.3
	var golpes := 0
	var antes := jugador.corazones
	for i in 480:
		await _cuadros(1)
		if jugador.trepando == null:
			jugador._empezar_a_trepar(pared, 0.0, altura, false)
		golpes += antes - jugador.corazones
		antes = jugador.corazones
	jugador._soltar_la_roca()
	return golpes


## Lo más bajo de las mallas de un nodo (en el mundo).
func _lo_mas_bajo(nodo: Node3D) -> float:
	var bajo := INF
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		bajo = minf(bajo, (malla.global_transform * malla.get_aabb()).position.y)
	return bajo


## El otro helicóptero (AW101, para comparar): se elige en la montaña, trae su
## animación de rotores y también se posa en la plataforma.
func _probar_helicoptero_aw101() -> void:
	print("\n-- Helicóptero AW101")
	var montana: Node3D = ESCENA_MONTANA.instantiate()
	montana.modelo_helicoptero = Helicoptero.Modelo.AW101
	add_child(montana)
	await _cuadros(3)
	_sacar_animales()
	var jugador: Jugador = montana.get_node("Jugador")
	jugador.recoger_oro()
	montana._llamar_helicoptero()
	var helicoptero: Helicoptero = montana.get_node("Helicoptero")
	await _segundos(montana.SEGUNDOS_ATERRIZAJE + 0.4)
	var animaciones := helicoptero.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var patines: float = _lo_mas_bajo(helicoptero) - (montana.CIMA.y + montana.ALTO_PLATAFORMA)
	_revisar(
		helicoptero.aterrizado and absf(patines) <= 0.03 and animaciones.is_playing(),
		"con el AW101 elegido, llega, se posa (a %+.1f cm) y gira los rotores con su animación" % (patines * 100.0)
	)
	# Otra llegada, con el jugador esperando en la puerta sobre la plataforma:
	# entra a la zona de subida antes de que el helicóptero termine de posarse.
	helicoptero.aterrizado = false
	helicoptero.aterrizar(montana.SEGUNDOS_ATERRIZAJE)
	_poner_en_la_montana(jugador, montana.CIMA + montana.LUGAR_PLATAFORMA + Vector3.UP * montana.ALTO_PLATAFORMA)
	await _segundos(montana.SEGUNDOS_ATERRIZAJE + 0.4)
	_revisar(
		jugador.get_parent() == helicoptero.asiento,
		"si el jugador ya esperaba en la puerta, sube apenas el helicóptero se posa"
	)
	montana.queue_free()
	await _cuadros(2)


## Saca todos los enemigos menos ese.
func _dejar_solo(enemigo: Enemigo) -> void:
	for otro in get_tree().get_nodes_in_group("enemigos"):
		if otro != enemigo:
			otro.remove_from_group("enemigos")
			otro.queue_free()


## Un tiro del yeti, de "desde" hacia "destino", sobre el piso de la cima.
func _tiro_yeti(montana: Node3D, tipo: ProyectilYeti.Tipo, desde: Vector3, destino: Vector3) -> ProyectilYeti:
	var tiro := ProyectilYeti.new()
	tiro.tipo = tipo
	tiro.direccion = ((destino - desde) * Vector3(1, 0, 1)).normalized()
	tiro.piso = montana.CIMA.y
	tiro.destino = destino
	montana.add_child(tiro)
	tiro.global_position = desde
	tiro._desde = desde
	return tiro


## El jefe de la montaña: duerme en la cima, tira por turno estacas de hielo
## (se esquivan agachándose), rocas (corriéndose) y bolas de nieve (dejan una
## mancha que frena), golpea de cerca y, vencido, cae.
func _probar_yeti() -> void:
	print("\n-- Yeti")
	var montana := await _nueva_montana(true)
	var yeti: Yeti = montana.get_node("Yeti")
	_dejar_solo(yeti)
	var jugador: Jugador = montana.get_node("Jugador")
	var cima: Vector3 = montana.CIMA
	await _segundos(0.3)
	var animaciones: AnimationPlayer = yeti._modelo._animaciones
	_revisar(
		yeti._estado == Yeti.Estado.DORMIDO and yeti.global_position.distance_to(cima) < 8.0
		and ["quieto", "andar", "golpe_piso", "zarpazo", "lanzar", "rugir"].all(func(a): return animaciones.has_animation(a)),
		"el yeti duerme en la cima, con sus animaciones de gorila (andar con los nudillos, golpe al piso, zarpazo, tirar, rugir)"
	)
	var esqueleto := yeti._modelo.esqueleto
	var cabeza := esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("Head")).origin
	_revisar(cabeza.y - yeti.global_position.y > 1.6, "es grande (cabeza a %.2f m del piso)" % (cabeza.y - yeti.global_position.y))
	# Mira hacia donde camina y ataca (-Z, como todo en el juego): la puntera
	# del pie va adelante del tobillo. Estuvo girado 180°: andaba de espaldas.
	var tobillo := yeti.to_local(esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("LeftFoot")).origin)
	var puntera := yeti.to_local(esqueleto.global_transform * esqueleto.get_bone_global_pose(esqueleto.find_bone("LeftToes")).origin)
	_revisar(puntera.z < tobillo.z - 0.05, "el yeti mira hacia adelante (puntera %.2f m delante del tobillo)" % (tobillo.z - puntera.z))
	yeti.set_physics_process(false)
	jugador.corazones = 99
	var lugar := cima + Vector3(-6.0, 0.0, 6.0)
	_poner_en_la_montana(jugador, lugar)
	await _segundos(0.3)
	var de_lejos := lugar + Vector3(0.0, ProyectilYeti.ALTURA_ESTACA, -8.0)

	# Estaca de hielo: agachado le pasa por arriba; parado le pega.
	Input.action_press("agacharse")
	await _cuadros(2)
	var corazones := jugador.corazones
	_tiro_yeti(montana, ProyectilYeti.Tipo.ESTACA, de_lejos, jugador.global_position)
	await _segundos(1.0)
	_revisar(jugador.corazones == corazones, "agachado, la estaca de hielo pasa por arriba")
	Input.action_release("agacharse")
	await _cuadros(3)
	_tiro_yeti(montana, ProyectilYeti.Tipo.ESTACA, de_lejos, jugador.global_position)
	await _segundos(1.0)
	_revisar(jugador.corazones == corazones - 1, "parado, la estaca le pega")

	# Roca: cae donde estaba; quieto le pega y lo empuja; corrido, no.
	jugador._invulnerable = 0.0
	_poner_en_la_montana(jugador, lugar)
	await _cuadros(2)
	corazones = jugador.corazones
	var antes := jugador.global_position
	_tiro_yeti(montana, ProyectilYeti.Tipo.ROCA, de_lejos + Vector3.UP, jugador.global_position)
	await _segundos(ProyectilYeti.VUELO_ROCA + 0.5)
	_revisar(
		jugador.corazones == corazones - 1 and jugador.global_position.distance_to(antes) > 0.5,
		"la roca le cae encima: le saca un corazón y lo empuja (%.1f m)" % jugador.global_position.distance_to(antes)
	)
	jugador._invulnerable = 0.0
	_poner_en_la_montana(jugador, lugar)
	await _cuadros(2)
	corazones = jugador.corazones
	_tiro_yeti(montana, ProyectilYeti.Tipo.ROCA, de_lejos + Vector3.UP, jugador.global_position)
	await _segundos(0.3)
	_poner_en_la_montana(jugador, lugar + Vector3(3.5, 0.0, 0.0))
	await _segundos(ProyectilYeti.VUELO_ROCA + 1.0)
	_revisar(jugador.corazones == corazones, "si se corre de costado, la roca no le pega")

	# Bola de nieve: no saca corazones, deja una mancha que frena.
	jugador._invulnerable = 0.0
	_poner_en_la_montana(jugador, lugar)
	await _cuadros(2)
	corazones = jugador.corazones
	_tiro_yeti(montana, ProyectilYeti.Tipo.BOLA, de_lejos + Vector3.UP, jugador.global_position)
	await _segundos(ProyectilYeti.VUELO_BOLA + 0.3)
	_revisar(
		jugador.corazones == corazones and get_tree().get_nodes_in_group("manchas_de_nieve").size() == 1 and jugador.esta_frenado(),
		"la bola de nieve no saca corazones, deja una mancha y frena al que la pisa"
	)
	_poner_en_la_montana(jugador, lugar + Vector3(6.0, 0.0, 0.0))
	await _segundos(ProyectilYeti.SIGUE_FRENADO + 0.3)
	_revisar(not jugador.esta_frenado(), "saliendo de la mancha deja de estar frenado")

	# Tira por turno: estaca, roca, bola.
	var tipos := []
	for i in 3:
		tipos.append(yeti.proximo_tiro())
		yeti._tirar(Vector3.BACK)
	_revisar(
		tipos == [ProyectilYeti.Tipo.ESTACA, ProyectilYeti.Tipo.ROCA, ProyectilYeti.Tipo.BOLA],
		"tira por turno: estaca de hielo, roca y bola de nieve"
	)
	await _segundos(2.0)

	# De cerca golpea (al piso o de zarpazo).
	yeti.set_physics_process(true)
	yeti.despertar()
	jugador._invulnerable = 0.0
	corazones = jugador.corazones
	var al_yeti := ((yeti.global_position - jugador.global_position) * Vector3(1, 0, 1)).normalized()
	_poner_en_la_montana(jugador, yeti.global_position - al_yeti * 2.4)
	var espera := 0.0
	while jugador.corazones == corazones and espera < 5.0:
		await _cuadros(1)
		espera += 1.0 / 60.0
	_revisar(jugador.corazones == corazones - 1, "de cerca golpea al jugador (en %.1f s)" % espera)

	# Con menos de la mitad de la vida se enfurece; si el jugador se va, se duerme.
	yeti.recibir_danio(yeti.vida - yeti.vida_max / 2, jugador.global_position)
	_revisar(yeti._furioso, "con la mitad de la vida se enfurece (vida %d de %d)" % [yeti.vida, yeti.vida_max])
	_poner_en_la_montana(jugador, montana.SENDERO[19])
	await _segundos(0.3)
	_revisar(yeti._estado == Yeti.Estado.DORMIDO, "si el jugador se va lejos, se vuelve a dormir")

	# Sobre la plataforma (35 cm más alta), agachado, la estaca del yeti
	# también pasa por arriba: vuela a la altura del piso del jugador.
	yeti.set_physics_process(false)
	var en_la_losa: Vector3 = cima + montana.LUGAR_PLATAFORMA + Vector3.UP * (montana.ALTO_PLATAFORMA + 0.1)
	_poner_en_la_montana(jugador, en_la_losa)
	Input.action_press("agacharse")
	await _segundos(0.3)
	jugador._invulnerable = 0.0
	corazones = jugador.corazones
	yeti.global_position = en_la_losa + Vector3(0.0, 0.0, 9.0)
	yeti.global_position.y = cima.y
	yeti._proximo_tiro = 0
	yeti._tirar(((en_la_losa - yeti.global_position) * Vector3(1, 0, 1)).normalized())
	await _segundos(1.2)
	Input.action_release("agacharse")
	_revisar(jugador.corazones == corazones, "agachado sobre la plataforma del helicóptero, la estaca pasa por arriba")

	# Durante la pelea aparecen balas y corazones en la cima, como en la zona
	# del gorila (con 15 balas como máximo no alcanza para los 20 tiros).
	yeti.set_physics_process(true)
	_poner_en_la_montana(jugador, cima + Vector3(0, 0, 8))
	await _segundos(0.3)
	var balas_cima := get_tree().get_nodes_in_group("balas_cima")
	var corazones_cima := get_tree().get_nodes_in_group("corazones_cima")
	_revisar(
		yeti._estado != Yeti.Estado.DORMIDO and balas_cima.size() >= montana.BALAS_POR_REPOSICION and corazones_cima.size() <= 1
		and (balas_cima + corazones_cima).all(func(o): return ((o.global_position - cima) * Vector3(1, 0, 1)).length() < montana.RADIO_CIMA),
		"en la pelea con el yeti aparecen balas en la cima (%d) y a lo sumo un corazón (%d)" % [balas_cima.size(), corazones_cima.size()]
	)

	# Al caer, lo que venía volando desaparece (no le saca un corazón después de ganar).
	yeti._tirar(Vector3.BACK)
	yeti._tirar(Vector3.BACK)
	await _cuadros(2)
	var en_el_aire := get_tree().get_nodes_in_group("proyectiles_yeti").size()
	yeti.recibir_danio(yeti.vida, jugador.global_position)
	await _cuadros(2)
	_revisar(
		en_el_aire == 2 and get_tree().get_nodes_in_group("proyectiles_yeti").is_empty(),
		"al caer el yeti, sus tiros en el aire desaparecen"
	)
	montana.queue_free()
	await _cuadros(2)


func _sacar_animales() -> void:
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		enemigo.remove_from_group("enemigos")
		enemigo.queue_free()


## En la montaña el piso no está a una sola altura: se lo deja apenas arriba
## del punto pedido.
func _poner_en_la_montana(jugador: Jugador, lugar: Vector3) -> void:
	jugador.global_position = lugar + Vector3.UP * 0.1
	jugador.velocity = Vector3.ZERO


## La altura del suelo (o la roca) justo debajo de "desde".
func _rayo_abajo(nivel: Node3D, desde: Vector3) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 50.0, Reglas.CAPA_MUNDO)
	var choque := nivel.get_world_3d().direct_space_state.intersect_ray(consulta)
	return (choque.position as Vector3).y if choque else -INF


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


## Camina hacia adelante (al norte, hacia el barco) hasta abordar o hasta que
## pase el tiempo; devuelve el punto más alto y más bajo por el que pasó.
func _subir_por_la_plancha(jugador: Jugador, segundos: float) -> Dictionary:
	var alto := -INF
	var bajo := INF
	var cuadros := int(segundos * Engine.physics_ticks_per_second)
	for i in cuadros:
		if not jugador.controlable:
			break
		Input.action_press("adelante")
		await get_tree().physics_frame
		if jugador.controlable:
			alto = maxf(alto, jugador.global_position.y)
			bajo = minf(bajo, jugador.global_position.y)
	Input.action_release("adelante")
	return {"alto": alto, "bajo": bajo}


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


## Camina hacia "destino" con las flechas (según hacia dónde mira la cámara),
## hasta que "listo" dé verdadero o pasen "segundos". Devuelve si llegó.
func _caminar_hasta(nivel: Node3D, jugador: Jugador, destino: Vector3, segundos: float, listo: Callable) -> bool:
	var camara: CamaraSeguimiento = nivel.get_node("Camara")
	var flechas := ["adelante", "atras", "izquierda", "derecha"]
	var espera := 0.0
	var llego := false
	while espera < segundos:
		if listo.call():
			llego = true
			break
		for accion: String in flechas:
			Input.action_release(accion)
		var hacia := ((destino - jugador.global_position) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, -camara.giro)
		if hacia.x > 0.05:
			Input.action_press("derecha", hacia.x)
		elif hacia.x < -0.05:
			Input.action_press("izquierda", -hacia.x)
		if hacia.z > 0.05:
			Input.action_press("atras", hacia.z)
		elif hacia.z < -0.05:
			Input.action_press("adelante", -hacia.z)
		await _cuadros(1)
		espera += 1.0 / 60.0
	for accion: String in flechas:
		Input.action_release(accion)
	return llego


func _caminar(accion: String, segundos: float) -> void:
	Input.action_press(accion)
	await _segundos(segundos)
	Input.action_release(accion)


## Nivel 3, la sabana (ver PLAN_NIVEL_3.md): guardado y Continuar, los
## animales y su vida, el hipopótamo que ve recién de cerca y no se aleja del
## agua, la leona que se queda quieta si la miran, el elefante (despierta,
## chorro sin corazones, tronco con corazón, fase 2) y el final en el 4x4.
func _probar_sabana() -> void:
	print("\n-- Sabana")
	Partida.borrar_guardado()
	Partida.personaje = Partida.Personaje.NENA
	Partida.llegar_a_la_sabana(120, 2, 7)
	_revisar(Partida.destino == Partida.ESCENA_SABANA and Partida.hay_guardado(), "al llegar a la sabana queda guardado")
	Partida.equipaje = {}
	Partida.destino = ""
	Partida.continuar()
	_revisar(
		Partida.destino == Partida.ESCENA_SABANA and Partida.equipaje == {"puntos": 120, "corazones": 2, "balas": 7},
		"Continuar vuelve a la sabana con lo guardado (%s)" % Partida.equipaje
	)
	var sabana: Node3D = load(Partida.ESCENA_SABANA).instantiate()
	add_child(sabana)
	await _cuadros(3)
	var jugador: Jugador = sabana.get_node("Jugador")
	var hud: Hud = sabana.get_node("Hud")
	_revisar(jugador.puntos == 120 and jugador.corazones == 2 and jugador.balas == 7, "la sabana trae puntos, corazones y balas")
	jugador.arma = Jugador.Arma.MACHETE
	jugador._mostrar_arma()
	_revisar(
		jugador.secundaria == "panga" and jugador._modelo.armas["panga"].visible
		and not jugador._modelo.armas["machete"].visible,
		"en la sabana el arma de golpe es la panga"
	)
	var con_safari := {Partida.Personaje.NENA: "protagonista_tripo_safari.glb", Partida.Personaje.VARON: "protagonista_varon_tripo_safari.glb"}
	_revisar(
		_archivo_del_modelo(jugador) == con_safari[Partida.personaje] and jugador._modelo.esqueleto.find_bone("RightHand") >= 0,
		"en la sabana va con ropa de safari (%s)" % _archivo_del_modelo(jugador)
	)
	var en_la_mano: Node3D = jugador._modelo.armas["panga"]
	_revisar(
		en_la_mano.global_position.distance_to(jugador._modelo.armas["pico"].global_position) < 0.001,
		"la panga se toma como el pico (en la mano del modelo de Tripo)"
	)
	jugador.arma = Jugador.Arma.ESCOPETA
	jugador._mostrar_arma()
	var especies := {}
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if enemigo is Animal:
			especies[enemigo.especie] = especies.get(enemigo.especie, 0) + 1
	_revisar(
		especies == {"hiena": 7, "hipopotamo": 3, "leona": 3, "leon": 1},
		"hay 7 hienas, 3 hipopótamos, 3 leonas y 1 león (%s)" % especies
	)
	_revisar(
		Animal.a_la_vez == Ajustes.numero("atacan_a_la_vez") + sabana.ATACAN_DE_MAS,
		"en la sabana atacan de a %d" % Animal.a_la_vez
	)
	for especie: String in ["hiena", "leona", "leon", "hipopotamo"]:
		var nombre: String = Animal.ESPECIES[especie].get("sonido", especie)
		_revisar(
			nombre == especie and Sonido._efectos.get(nombre, []).size() == 2,
			"%s: tiene sus dos sonidos propios al alertarse" % especie
		)
	for especie: String in ["hiena", "leona", "leon", "hipopotamo"]:
		var animal := _animal_de(especie)
		animal.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
		var con_uno := animal.esta_vivo()
		animal.recibir_danio(Reglas.DANIO_TIRO, jugador.global_position)
		_revisar(con_uno and not animal.esta_vivo(), "%s: cae con 2 tiros" % especie)
	var hiena := _animal_de("hiena")
	for i in 3:
		hiena.recibir_danio(Reglas.DANIO_MACHETE, jugador.global_position)
	var con_tres := hiena.esta_vivo()
	hiena.recibir_danio(Reglas.DANIO_MACHETE, jugador.global_position)
	_revisar(con_tres and not hiena.esta_vivo(), "hiena: cae con 4 machetazos")
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if enemigo is Animal:
			enemigo.remove_from_group("enemigos")
			enemigo.queue_free()
	await _cuadros(2)

	# El hipopótamo hundido no ve al jugador a 11 m; a 6 m, sí.
	var orilla: Vector3 = sabana.SENDERO[4].lerp(sabana.SENDERO[5], 0.2)
	var en_el_agua := Vector3(orilla.x, 0.0, sabana.z_del_rio(orilla.x))
	var hipo: Animal = sabana._animal("hipopotamo", en_el_agua, 0.0)
	hipo.casa = hipo.global_position
	hipo.correa = sabana.CORREA_HIPOPOTAMO
	hipo.en_el_agua = true
	jugador.corazones = 3
	_poner_en_la_montana(jugador, en_el_agua + Vector3(0.0, 0.0, 11.5 + hipo.radio()))
	jugador.global_position.y = sabana.altura(jugador.global_position.x, jugador.global_position.z) + 0.1
	await _cuadros(40)
	_revisar(hipo._estado == Animal.Estado.QUIETO and hipo._modelo.position.y < -0.2, "el hipopótamo hundido no ve al jugador a 11 m")
	_poner_en_la_montana(jugador, en_el_agua + Vector3(0.0, 0.0, 6.0 + hipo.radio()))
	jugador.global_position.y = sabana.altura(jugador.global_position.x, jugador.global_position.z) + 0.1
	await _cuadros(10)
	_revisar(hipo._estado != Animal.Estado.QUIETO, "a 6 m el hipopótamo sale y lo encara")
	# Lejos de su agua deja de perseguir y vuelve.
	_poner_en_la_montana(jugador, hipo.casa + Vector3(0.0, 0.0, 30.0))
	# (Si ya estaba por embestir, primero termina la embestida.)
	await _cuadros(540)
	_revisar(
		hipo._estado == Animal.Estado.QUIETO and hipo._plano_hasta(hipo.casa) < 2.0,
		"el hipopótamo no persigue lejos de la aguada (estado %d, a %.1f m del agua, jugador a %.1f m)"
		% [hipo._estado, hipo._plano_hasta(hipo.casa), hipo._plano_hasta(jugador.global_position)]
	)
	hipo.remove_from_group("enemigos")
	hipo.queue_free()

	# La leona al acecho: mientras el jugador la mira, no avanza.
	var claro: Vector3 = sabana.SENDERO[2].lerp(sabana.SENDERO[3], 0.5)
	# Ya mirándolo (dar la vuelta la corre: gira alrededor de las patas de atrás).
	var leona: Animal = sabana._animal("leona", claro, PI)
	_poner_en_la_montana(jugador, claro + Vector3(0.0, 0.0, 12.0 + leona.radio()))
	jugador.global_position.y = sabana.altura(jugador.global_position.x, jugador.global_position.z) + 0.1
	jugador.direccion_mirada = Vector3.FORWARD
	await _cuadros(5)
	var antes := leona.global_position
	await _cuadros(60)
	_revisar(
		leona._estado == Animal.Estado.PERSIGUIENDO and leona.global_position.distance_to(antes) < 0.3,
		"la leona mirada se queda quieta (se movió %.2f m)" % leona.global_position.distance_to(antes)
	)
	jugador.direccion_mirada = Vector3.BACK
	antes = leona.global_position
	await _cuadros(45)
	_revisar(leona.global_position.distance_to(antes) > 1.0, "sin mirarla, la leona se acerca (%.1f m)" % leona.global_position.distance_to(antes))
	leona.remove_from_group("enemigos")
	leona.queue_free()
	await _cuadros(2)

	# El kopje se trepa como las rocas de la montaña y arriba hay balas.
	var kopje: RocaTrepable = sabana.get_node("Kopje")
	var al_pie := kopje.global_position + kopje.frente() * 1.2
	_poner_en_la_montana(jugador, al_pie)
	jugador.global_position.y = sabana.altura(al_pie.x, al_pie.z) + 0.1
	var cima_kopje: float = kopje.global_position.y + sabana.ALTO_KOPJE
	# (Las lambdas copian las variables locales: un arreglo sí se comparte.)
	var trepo := [false]
	var subio := await _caminar_hasta(
		sabana, jugador, kopje.global_position - kopje.frente() * 3.0, 15.0,
		func() -> bool:
			trepo[0] = trepo[0] or jugador.trepando != null
			return jugador.trepando == null and jugador.global_position.y > cima_kopje - 0.3
	)
	_revisar(trepo[0] and subio, "el kopje se trepa hasta arriba (%.1f m de %.1f)" % [jugador.global_position.y - kopje.global_position.y, sabana.ALTO_KOPJE])
	var balas_arriba := get_tree().get_nodes_in_group("balas_sabana").filter(
		func(b: Node3D) -> bool: return b.global_position.y > cima_kopje - 0.5
	)
	_revisar(balas_arriba.size() == 3, "arriba del kopje hay 3 balas (%d)" % balas_arriba.size())

	# El 4x4 no deja subir sin el tesoro.
	var avisos := []
	var land_rover: LandRover = sabana.get_node("LandRover")
	land_rover.falta_oro.connect(func() -> void: avisos.append(1))
	_poner_en_la_montana(jugador, land_rover.global_position + land_rover.global_basis.x * 1.8)
	await _cuadros(5)
	_revisar(avisos.size() == 1 and jugador.controlable, "sin el tesoro, el 4x4 avisa y no se sube")

	# El elefante: entrar a la arena lo despierta.
	var elefante: Elefante = sabana.get_node("Elefante")
	_poner_en_la_montana(jugador, sabana.ARENA + Vector3(6.0, 0.0, 6.0))
	await _cuadros(3)
	_revisar(elefante.estado() != Elefante.Estado.DORMIDO and hud._caja_gorila.visible, "entrar a la arena despierta al elefante")
	elefante.set_physics_process(false)
	# Chorro: el agua vuela en arco y lo deja aturdido 1 s, sin sacar corazones.
	jugador.corazones = 3
	jugador._invulnerable = 0.0
	var al_jugador := ((jugador.global_position - elefante.global_position) * Vector3(1, 0, 1)).normalized()
	elefante._lanzar_chorro(al_jugador)
	var aturdido := 0
	var hubo_gotas_altas := false
	for i in 240:
		await _cuadros(1)
		if jugador.esta_aturdido():
			aturdido += 1
		for hijo in sabana.get_children():
			if hijo is ProyectilElefante and (hijo as ProyectilElefante)._gotas.any(func(g): return g["pos"].y > elefante.global_position.y + 2.5):
				hubo_gotas_altas = true
	_revisar(
		jugador.corazones == 3 and absi(aturdido - 60) <= 2 and hubo_gotas_altas,
		"el chorro vuela en arco y deja aturdido %.2f s sin sacar corazones" % (aturdido / 60.0)
	)
	# Agachado, el arco le pasa por arriba.
	_poner_en_la_montana(jugador, elefante.global_position + al_jugador * 8.0)
	Input.action_press("agacharse")
	await _cuadros(2)
	elefante._lanzar_chorro(al_jugador)
	aturdido = 0
	for i in 200:
		await _cuadros(1)
		if jugador.esta_aturdido():
			aturdido += 1
	_revisar(aturdido == 0, "agachado, el chorro le pasa por arriba")
	Input.action_release("agacharse")
	await _cuadros(60)
	# El tronco saca un corazón al que está donde cae.
	jugador.corazones = 3
	jugador._invulnerable = 0.0
	elefante._tirar_tronco()
	await _cuadros(int(ProyectilElefante.VUELO_TRONCO * 60.0) + 10)
	_revisar(jugador.corazones == 2, "el tronco que cae encima saca un corazón")
	# La estocada con los colmillos pega al que está adelante y cerca.
	await _cuadros(70)
	jugador.corazones = 3
	jugador._invulnerable = 0.0
	_poner_en_la_montana(jugador, elefante.global_position - elefante.global_basis.z * 4.0)
	await _cuadros(2)
	elefante.set_physics_process(true)
	elefante._estocar()
	await _cuadros(int(Elefante.AVISO_ESTOCADA * 60.0) + 5)
	elefante.set_physics_process(false)
	_revisar(jugador.corazones == 2, "la estocada con los colmillos saca un corazón")
	# Fase 2 con menos de la mitad de la vida.
	elefante.recibir_danio(elefante.vida - elefante.vida_max / 2, jugador.global_position)
	_revisar(elefante.furioso() and elefante.esta_vivo(), "con la mitad de la vida el elefante pasa a la fase 2")
	elefante.recibir_danio(elefante.vida, jugador.global_position)
	await _cuadros(3)
	var cofre := sabana.get_node_or_null("Cofre") as Cofre
	_revisar(not elefante.esta_vivo() and cofre != null, "vencido el elefante aparece el cofre")
	if cofre == null:
		sabana.queue_free()
		return
	cofre._al_entrar(jugador)
	await _cuadros(3)
	_revisar(jugador.tiene_oro and land_rover.prendido, "con el tesoro el 4x4 prende las luces")
	_revisar(land_rover._ruedas.size() == 4, "el 4x4 tiene las 4 ruedas sueltas para girar (%d)" % land_rover._ruedas.size())
	jugador.corazones = 3
	_poner_en_la_montana(jugador, land_rover.global_position + land_rover.global_basis.x * 6.0)
	await _cuadros(3)
	_poner_en_la_montana(jugador, land_rover.global_position + land_rover.global_basis.x * 1.8)
	await _cuadros(5)
	_revisar(jugador.get_parent() == land_rover.asiento, "con el tesoro se sube al 4x4")
	await _segundos(sabana.SEGUNDOS_SALIDA + 0.5)
	# Nivel 4: el 4x4 lleva al desierto con lo que el jugador trae.
	_revisar(
		not hud._final.visible and Partida.destino == Partida.ESCENA_DESIERTO,
		"al irse el 4x4 va al desierto (sin cartel final)"
	)
	_revisar(
		Partida.equipaje == {"puntos": jugador.puntos, "corazones": jugador.corazones, "balas": jugador.balas}
		and Partida.hay_guardado() and Records.lista().is_empty(),
		"llega al desierto con lo que traía, guardado, y todavía sin récord (%s)" % Partida.equipaje
	)
	Partida.borrar_guardado()
	sabana.queue_free()
	Records.borrar()
	Partida.destino = ""
	await _cuadros(2)


## Niveles 4 a 8 (NivelAbierto, ver PLAN_NIVEL_4.md a PLAN_NIVEL_8.md), los que
## ya están: llegar con lo que se trae (guardado y Continuar), el arma y la
## ropa del nivel, cuántos animales hay (meta de la tabla de dificultad), el
## jefe (despierta al entrar, su estocada saca un corazón, la carga contra una
## roca lo aturde, fase 2), el cofre, el vehículo y a dónde lleva.
const NIVELES_ABIERTOS := [
	["desierto", "cimitarra", "globo", 15, 18],
	["bosque", "hacha", "hidroavion_uruguay", 18, 20],
	["artico", "arpon", "trineo", 18, 20],
	["volcan", "parang", "lancha", 20, 22],
	["amazonas", "lanza", "barco_rio", 20, 24],
]


## Al arrancar cada nivel hay 5 balas y un corazón en el piso, además de lo
## que se trae; al entrar a la zona del jefe queda un punto de control y
## "Jugar de nuevo" arranca ahí con lo que traía al entrar.
func _probar_arranque_y_punto_de_control() -> void:
	print("\n-- Arranque y punto de control")
	if not ResourceLoader.exists(Partida.ESCENA_DESIERTO):
		return
	Partida.borrar_guardado()
	Partida.llegar_a("desierto", 100, 1, 0)
	var nivel: NivelAbierto = load(Partida.ESCENA_DESIERTO).instantiate()
	add_child(nivel)
	await _cuadros(3)
	var jugador: Jugador = nivel.get_node("Jugador")
	var balas := get_tree().get_nodes_in_group("balas_inicio")
	var corazones := get_tree().get_nodes_in_group("corazones_inicio")
	_revisar(jugador.corazones == 1 and jugador.balas == 0, "llega con lo del nivel anterior (1 corazón, 0 balas)")
	_revisar(
		balas.size() == Recolectable.BALAS_AL_EMPEZAR and corazones.size() == 1
		and (balas[0] as Node3D).global_position.distance_to(jugador.global_position) < 8.0,
		"al arrancar hay %d balas y %d corazón en el piso, cerca" % [balas.size(), corazones.size()]
	)
	jugador.corazones = 2
	jugador.balas = 3
	var entrada := nivel.sendero[-1].lerp(nivel.arena, 0.5)
	entrada.y = nivel.altura(entrada.x, entrada.z)
	_poner_en_la_montana(jugador, entrada)
	await _cuadros(3)
	nivel.queue_free()
	await _cuadros(2)
	Partida.equipaje = {}
	Partida.destino = ""
	Partida.reintentar("desierto")
	_revisar(
		Partida.destino == Partida.ESCENA_DESIERTO and Partida.en_el_jefe == "desierto"
		and Partida.equipaje == {"puntos": 100, "corazones": 2, "balas": 3},
		"morir con el jefe: Jugar de nuevo vuelve con lo que traía al entrar a su zona (%s)" % Partida.equipaje
	)
	nivel = load(Partida.ESCENA_DESIERTO).instantiate()
	add_child(nivel)
	await _cuadros(3)
	jugador = nivel.get_node("Jugador")
	var a_la_entrada := (jugador.global_position - nivel.sendero[-1]) * Vector3(1, 0, 1)
	_revisar(a_la_entrada.length() < 2.0 and jugador.corazones == 2 and jugador.balas == 3, "y arranca en la entrada de la zona del jefe (a %.1f m)" % a_la_entrada.length())
	nivel.queue_free()
	await _cuadros(2)
	# Llegar al nivel que sigue borra el punto de control.
	Partida.llegar_a("bosque", 100, 2, 3)
	Partida.reintentar("bosque")
	_revisar(Partida.en_el_jefe == "", "en el nivel nuevo se arranca del principio")
	Partida.en_el_jefe = ""
	Partida.borrar_guardado()
	Partida.destino = ""


## Fácil: los jefes con la mitad de la vida. Difícil: la misma vida, avisos
## más cortos, más rápidos y esperas más cortas.
func _probar_jefes_por_dificultad() -> void:
	print("\n-- Los jefes según la dificultad")
	var antes := Ajustes.numero("dificultad")
	Ajustes.guardar_numero("dificultad", Dificultad.Nivel.FACIL)
	_revisar(Dificultad.vida_jefe(Reglas.VIDA_RINOCERONTE) == int(round(Reglas.VIDA_RINOCERONTE * 0.5)), "en Fácil el jefe tiene la mitad de la vida")
	_revisar(Dificultad.datos_jefe(Jefe.JEFES["oso"]) == Jefe.JEFES["oso"], "en Fácil ataca igual")
	Ajustes.guardar_numero("dificultad", Dificultad.Nivel.DIFICIL)
	var duro := Dificultad.datos_jefe(Jefe.JEFES["oso"])
	_revisar(Dificultad.vida_jefe(Reglas.VIDA_OSO) == Reglas.VIDA_OSO, "en Difícil la misma vida")
	_revisar(
		duro["aviso_carga"] < Jefe.JEFES["oso"]["aviso_carga"] and duro["velocidad_carga"] > Jefe.JEFES["oso"]["velocidad_carga"]
		and Dificultad.ritmo_jefe() > 1.0,
		"en Difícil avisa menos, carga más rápido y espera menos entre ataques"
	)
	Ajustes.guardar_numero("dificultad", antes)


func _probar_niveles_abiertos() -> void:
	for datos: Array in NIVELES_ABIERTOS:
		var nombre: String = datos[0]
		var escena: String = Partida.ESCENAS_GUARDADAS[nombre]
		if not ResourceLoader.exists(escena):
			continue
		print("\n-- Nivel %s" % nombre)
		Partida.borrar_guardado()
		Partida.personaje = Partida.Personaje.VARON if nombre in ["bosque", "volcan"] else Partida.Personaje.NENA
		Partida.llegar_a(nombre, 300, 2, 6)
		_revisar(Partida.destino == escena and Partida.hay_guardado(), "%s: al llegar queda guardado" % nombre)
		Partida.equipaje = {}
		Partida.destino = ""
		Partida.continuar()
		_revisar(
			Partida.destino == escena and Partida.equipaje == {"puntos": 300, "corazones": 2, "balas": 6},
			"%s: Continuar vuelve con lo guardado (%s)" % [nombre, Partida.equipaje]
		)
		var nivel: NivelAbierto = load(escena).instantiate()
		add_child(nivel)
		await _cuadros(3)
		var jugador: Jugador = nivel.get_node("Jugador")
		var hud: Hud = nivel.get_node("Hud")
		_revisar(jugador.puntos == 300 and jugador.corazones == 2 and jugador.balas == 6, "%s: trae puntos, corazones y balas" % nombre)
		jugador.arma = Jugador.Arma.MACHETE
		jugador._mostrar_arma()
		_revisar(
			jugador.secundaria == datos[1] and jugador._modelo.armas[datos[1]].visible and not jugador._modelo.armas["machete"].visible,
			"%s: el arma de golpe es %s" % [nombre, datos[1]]
		)
		jugador.arma = Jugador.Arma.ESCOPETA
		jugador._mostrar_arma()
		var ropa := "_%s.glb" % nombre
		_revisar(_archivo_del_modelo(jugador).ends_with(ropa), "%s: va con la ropa del nivel (%s)" % [nombre, _archivo_del_modelo(jugador)])
		var cuantos := 0
		var especies := {}
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			if enemigo is Jefe:
				continue
			cuantos += 1
			var especie: String = str(enemigo.get("especie"))
			especies[especie] = especies.get(especie, 0) + 1
		_revisar(cuantos >= datos[3] and cuantos <= datos[4], "%s: hay %d animales (meta %d a %d): %s" % [nombre, cuantos, datos[3], datos[4], especies])
		var jefe: Jefe = nivel.get_node("Jefe")
		var vehiculo: VehiculoSalida = nivel.get_node("Vehiculo")
		_revisar(jefe.vida == jefe.vida_max and jefe.estado() == Jefe.Estado.DORMIDO and vehiculo.nombre == datos[2], "%s: el jefe duerme y espera el %s" % [nombre, datos[2]])
		# Sin el tesoro el vehículo no arranca. (Espera afuera del borde de la
		# zona del jefe: el jugador se para adentro, donde llega la zona de subida.)
		var junto := nivel.arena + (vehiculo.global_position - nivel.arena) * Vector3(1, 0, 1) * ((nivel.radio_arena - 1.5) / maxf(((vehiculo.global_position - nivel.arena) * Vector3(1, 0, 1)).length(), 0.1))
		junto.y = nivel.altura(junto.x, junto.z) + 0.2
		_poner_en_la_montana(jugador, junto)
		await _cuadros(4)
		_revisar(not jugador.tiene_oro and jugador.get_parent() != vehiculo.asiento, "%s: sin el tesoro no se sube" % nombre)
		# Entrar a la zona lo despierta.
		var entrada := nivel.sendero[-1].lerp(nivel.arena, 0.5)
		entrada.y = nivel.altura(entrada.x, entrada.z)
		_poner_en_la_montana(jugador, entrada)
		await _cuadros(3)
		_revisar(jefe.estado() != Jefe.Estado.DORMIDO and hud._barra_gorila.visible, "%s: entrar a la zona despierta al jefe y aparece su barra" % nombre)
		# La estocada saca un corazón al que está adelante y cerca.
		jefe.set_physics_process(false)
		jugador.corazones = 3
		jugador._invulnerable = 0.0
		var frente := jefe.global_position - jefe.global_basis.z * (jefe._tamano.z * 0.5 + 1.2)
		frente.y = nivel.altura(frente.x, frente.z)
		_poner_en_la_montana(jugador, frente)
		await _cuadros(2)
		jefe.set_physics_process(true)
		jefe._estocar()
		await _cuadros(int(float(jefe.datos["aviso_estocada"]) * 60.0) + 5)
		jefe.set_physics_process(false)
		_revisar(jugador.corazones == 2, "%s: la estocada saca un corazón" % nombre)
		if nombre == "bosque":
			await _probar_zarpazo_al_suelo(nivel, jefe, jugador)
		# Fase 2 y vencerlo.
		jefe.recibir_danio(jefe.vida - jefe.vida_max / 2, jugador.global_position)
		_revisar(jefe.furioso() and jefe.esta_vivo(), "%s: con la mitad de la vida pasa a la fase 2" % nombre)
		jefe.recibir_danio(jefe.vida, jugador.global_position)
		await _cuadros(3)
		var cofre := nivel.get_node_or_null("Cofre") as Cofre
		_revisar(not jefe.esta_vivo() and cofre != null, "%s: vencido el jefe aparece el cofre" % nombre)
		if cofre == null:
			nivel.queue_free()
			continue
		cofre._al_entrar(jugador)
		await _cuadros(3)
		_revisar(jugador.tiene_oro and vehiculo.prendido, "%s: con el tesoro arranca el %s" % [nombre, datos[2]])
		jugador.corazones = 3
		_poner_en_la_montana(jugador, junto)
		await _cuadros(5)
		_revisar(jugador.get_parent() == vehiculo.asiento, "%s: con el tesoro se sube al %s" % [nombre, datos[2]])
		await _segundos(nivel.segundos_salida + 0.5)
		if nivel.nivel_siguiente != "":
			var siguiente: String = Partida.ESCENAS_GUARDADAS[nivel.nivel_siguiente]
			_revisar(
				not hud._final.visible and Partida.destino == siguiente and Partida.hay_guardado(),
				"%s: al irse lleva a %s con lo que trae" % [nombre, nivel.nivel_siguiente]
			)
		else:
			var records := Records.lista()
			_revisar(
				hud._final.visible and records.size() == 1 and records[0]["gano"] and not Partida.hay_guardado(),
				"%s: al irse sale el cartel final y queda el récord" % nombre
			)
		Partida.borrar_guardado()
		Partida.destino = ""
		nivel.queue_free()
		Records.borrar()
		await _cuadros(2)


## El oso raspa el suelo (aviso) y tira tierra y piedras chicas hacia el
## jugador: quedarse quieto cuesta un corazón; correrse 4 m de costado
## mientras vuelan, ninguno. Los otros jefes no lo hacen.
func _probar_zarpazo_al_suelo(nivel: NivelAbierto, jefe: Jefe, jugador: Jugador) -> void:
	_revisar(jefe.datos.get("raspa", false) and "abanico" in jefe.datos["ataques"], "bosque: el oso tiene el zarpazo al suelo")
	var otros := []
	for especie: String in Jefe.JEFES:
		if especie != "oso" and Jefe.JEFES[especie].has("raspa"):
			otros.append(especie)
	_revisar(otros.is_empty(), "solo el oso raspa el suelo (%s)" % [otros])
	for correrse: bool in [false, true]:
		var adelante := jefe.global_position - jefe.global_basis.z * 7.0
		adelante.y = nivel.altura(adelante.x, adelante.z)
		_poner_en_la_montana(jugador, adelante)
		jugador.corazones = 3
		jugador._invulnerable = 0.0
		await _cuadros(2)
		jefe.set_physics_process(true)
		jefe._agarrar(true)
		await _cuadros(2)
		var raspa: bool = jefe.estado() == Jefe.Estado.PREPARANDO_TRONCO and jefe._modelo.pose == ModeloJefe.Pose.RASPAR
		await _cuadros(int((float(jefe.datos["aviso_tiro"]) + 0.1) * 60.0))
		jefe.set_physics_process(false)
		var piedras := 0
		for hijo in nivel.get_children():
			if hijo is ProyectilElefante and not hijo._cayo:
				piedras += 1
		# Con las piedras en el aire (los aros ya marcan dónde caen).
		if correrse:
			var costado := adelante + jefe.global_basis.x * 4.0
			costado.y = nivel.altura(costado.x, costado.z)
			_poner_en_la_montana(jugador, costado)
		await _cuadros(int(float(jefe.datos["vuelo_piedra"]) * 60.0) + 10)
		if correrse:
			_revisar(raspa and jugador.corazones == 3, "bosque: corriéndose de costado esquiva la tierra (corazones %d)" % jugador.corazones)
		else:
			_revisar(raspa and piedras >= 3, "bosque: el oso raspa el suelo y tira %d piedras hacia el jugador" % piedras)
			_revisar(jugador.corazones == 2, "bosque: quedarse quieto cuesta un corazón (corazones %d)" % jugador.corazones)


func _animal_de(especie: String) -> Animal:
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if enemigo is Animal and enemigo.especie == especie and enemigo.esta_vivo():
			return enemigo
	return null


func _cuadros(cantidad: int) -> void:
	for i in cantidad:
		await get_tree().physics_frame


func _segundos(segundos: float) -> void:
	await get_tree().create_timer(segundos, true, true).timeout


func _revisar(condicion: bool, descripcion: String) -> void:
	print(("  OK    " if condicion else "  FALLA ") + descripcion)
	if not condicion:
		_fallas += 1
