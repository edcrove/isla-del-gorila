extends Node
## Un "bot" juega el juego completo con las reglas reales, para comprobar que se
## puede ganar y medir cuánto dura: la isla (animales, gorila, oro y barco) y
## después la montaña (lobos, cabras, águilas, trepar las rocas, el yeti, el
## cofre y el helicóptero). Corre rápido, sin pantalla:
##   godot --headless --fixed-fps 60 res://pruebas/bot.tscn
##   godot --headless --fixed-fps 60 res://pruebas/bot.tscn -- montana   (solo la montaña)
## Termina con código 0 si gana y 1 si pierde o se traba.

const ESCENA_ISLA := preload("res://escenas/isla.tscn")
const ESCENA_MONTANA := preload("res://escenas/montana.tscn")
const ESCENA_SABANA := preload("res://escenas/sabana.tscn")
## Contra el elefante: tira desde 5 m (más cerca se aleja, por el pisotón).
const DISTANCIA_PELEA_ELEFANTE := 8.0
## Por nivel: si en este tiempo no ganó, se trabó.
const TIEMPO_MAXIMO := 900.0
const DISTANCIA_PELEA := 10.0
## Contra el yeti: más lejos, para que la estaca y la roca den tiempo a esquivar.
const DISTANCIA_PELEA_YETI := 11.0
const ACCIONES := [
	"adelante", "atras", "izquierda", "derecha", "correr", "agacharse", "disparar", "cambiar_arma"
]
const TOQUES := ["disparar", "cambiar_arma"]

var _recien_apretadas := {}
var _corazones_antes := 3
var _balas_antes := 0
var _nivel: Node3D
var _en_montana := false
var _en_sabana := false
var _tiempo_montana := 0.0
## Corazones perdidos en cada nivel (para comparar la dificultad).
var _golpes := {"isla": 0, "montana": 0, "sabana": 0}
## Niveles 4 a 8 (NivelAbierto): el que está jugando ("" si es uno de los
## tres primeros) y cuándo empezó cada uno.
var _abierto := ""
var _tiempos := {}
var _jugador: Jugador
var _hud: Hud
var _tiempo := 0.0
var _tiempo_isla := 0.0
var _indice_sendero := 0
var _fase := "sendero"
var _ultimo_avance := 0.0
var _posicion_avance := Vector3.ZERO
## Veces que se lo movió a mano por estar trabado (en una partida limpia, 0).
var _empujones := 0
var _rocas_trepadas := 0
## Hacia dónde se corre de la carga del yeti (cero: no está cargando).
var _esquive_carga := Vector3.ZERO
## Segundos sin balas peleando con un jefe de los niveles 4 a 8.
var _sin_balas := 0.0
## Rodeo para salir de una traba peleando con un jefe de los niveles 4 a 8.
var _rodeo := Vector3.ZERO
var _rodeo_hasta := 0.0


func _ready() -> void:
	process_priority = -10
	process_physics_priority = -10
	Partida.nombre = "Bot"
	Records.ruta = "user://records_bot.json"
	# Con los ajustes de siempre, no con los que tenga guardados el jugador.
	Ajustes.ruta = "user://ajustes_bot.cfg"
	Ajustes.borrar()
	# Al zarpar con el oro la isla pide la montaña: el bot la arma él mismo,
	# sin cambiar de escena (se reemplazaría a sí mismo).
	Partida.cambia_escenas = false
	Partida.ruta_guardado = "user://partida_bot.json"
	Partida.borrar_guardado()
	# `-- desierto` (u otro de los niveles 4 a 8): empieza ahí.
	for nombre: String in Partida.ORDEN.slice(2):
		if nombre in OS.get_cmdline_user_args():
			_en_montana = true
			_en_sabana = true
			if "pobre" in OS.get_cmdline_user_args():
				Partida.equipaje = {"puntos": 0, "corazones": 2, "balas": 3}
			_empezar_abierto(nombre)
			return
	if "sabana" in OS.get_cmdline_user_args():
		_en_montana = true
		# `-- sabana pobre`: llega como suele llegar de la montaña.
		if "pobre" in OS.get_cmdline_user_args():
			Partida.equipaje = {"puntos": 0, "corazones": 2, "balas": 0}
		_empezar_sabana()
	elif "montana" in OS.get_cmdline_user_args():
		_empezar_montana()
	else:
		_empezar(ESCENA_ISLA.instantiate())


func _empezar(nivel: Node3D) -> void:
	_nivel = nivel
	add_child(_nivel)
	_jugador = _nivel.get_node("Jugador")
	_hud = _nivel.get_node("Hud")
	_corazones_antes = _jugador.corazones
	_balas_antes = _jugador.balas
	_jugador.estado_cambiado.connect(_registrar)
	_indice_sendero = 0
	_posicion_avance = _jugador.global_position
	_ultimo_avance = _tiempo


func _empezar_montana() -> void:
	_tiempo_isla = _tiempo
	if _nivel:
		_nivel.queue_free()
	_en_montana = true
	_fase = "sendero"
	Partida.destino = ""
	print("  [%.0f s] empieza la montaña con %s" % [_tiempo, Partida.equipaje])
	_empezar(ESCENA_MONTANA.instantiate())


## El helicóptero de la montaña llevó a la sabana (nivel 3).
func _empezar_sabana() -> void:
	_tiempo_montana = _tiempo
	if _nivel:
		_nivel.queue_free()
	_en_sabana = true
	_fase = "sendero"
	Partida.destino = ""
	print("  [%.0f s] empieza la sabana con %s" % [_tiempo, Partida.equipaje])
	_empezar(ESCENA_SABANA.instantiate())


## Uno de los niveles 4 a 8: lo arma él mismo, como los otros.
func _empezar_abierto(nombre: String) -> void:
	_tiempos[nombre] = _tiempo
	if _nivel:
		_nivel.queue_free()
	_abierto = nombre
	_golpes[nombre] = 0
	_fase = "sendero"
	Partida.destino = ""
	print("  [%.0f s] empieza %s con %s" % [_tiempo, nombre, Partida.equipaje])
	_empezar(load(Partida.ESCENAS_GUARDADAS[nombre]).instantiate())


## Anota cada golpe que recibe, para entender dónde se pierde.
func _registrar() -> void:
	if _jugador.corazones < _corazones_antes:
		var nivel := _abierto if _abierto != "" else ("sabana" if _en_sabana else ("montana" if _en_montana else "isla"))
		_golpes[nivel] += _corazones_antes - _jugador.corazones
		var jefe := _jefe()
		print(
			(
				"  [%.0f s] golpe: quedan %d corazones (fase %s, vida del jefe %d) en %s, %d balas"
				% [
					_tiempo, _jugador.corazones, _fase, jefe.vida if jefe else -1,
					_jugador.global_position.round(), _jugador.balas
				]
			)
		)
		if OS.get_cmdline_user_args().has("detalle") and jefe:
			var cerca := []
			for hijo in _nivel.get_children():
				if hijo is ProyectilYeti and (hijo as Node3D).global_position.distance_to(_jugador.global_position) < 4.0:
					cerca.append(ProyectilYeti.Tipo.keys()[(hijo as ProyectilYeti).tipo])
			print("    a %.1f m del jefe (estado %d), tiros cerca %s, agachado %s" % [_plano(jefe.global_position - _jugador.global_position).length(), jefe._estado, cerca, _jugador.agachado])
	_corazones_antes = _jugador.corazones
	if _jugador.balas > _balas_antes and OS.get_cmdline_user_args().has("detalle"):
		print("  [%.0f s] junta balas: %d (fase %s)" % [_tiempo, _jugador.balas, _fase])
	_balas_antes = _jugador.balas


func _physics_process(delta: float) -> void:
	_tiempo += delta
	# Los botones de un toque se sueltan un cuadro antes de volver a apretarse,
	# como con un teclado de verdad; el resto se suelta y se vuelve a decidir.
	for accion in ACCIONES:
		if accion in TOQUES:
			_recien_apretadas[accion] = Input.is_action_pressed(accion)
		Input.action_release(accion)

	if not _en_montana and Partida.destino == Partida.ESCENA_MONTANA:
		print("  [%.0f s] ganó la isla: zarpa hacia la montaña" % _tiempo)
		_empezar_montana()
		return
	if _en_montana and not _en_sabana and Partida.destino == Partida.ESCENA_SABANA:
		print("  [%.0f s] ganó la montaña: vuela a la sabana" % _tiempo)
		_empezar_sabana()
		return
	# Del 4x4 de la sabana al desierto, y de cada nivel 4 a 8 al que sigue.
	if _en_sabana and Partida.destino != "" and Partida.destino != Partida.ESCENA_SABANA:
		for nombre: String in Partida.ORDEN.slice(2):
			if Partida.destino == Partida.ESCENAS_GUARDADAS[nombre] and nombre != _abierto:
				print("  [%.0f s] ganó %s: sigue en %s" % [_tiempo, _abierto if _abierto != "" else "la sabana", nombre])
				# Mientras se arma el juego, el que sigue puede no estar todavía.
				if not ResourceLoader.exists(Partida.ESCENAS_GUARDADAS[nombre]):
					print("  (%s todavía no existe: termina acá)" % nombre)
					_terminar(true)
					return
				_empezar_abierto(nombre)
				return
	if _hud._final.visible:
		_terminar(_en_sabana and _nivel._gano)
		return
	var empezo: float = _tiempos.get(_abierto, maxf(_tiempo_isla, _tiempo_montana))
	# Los niveles 4 a 8 son más largos (y sus jefes aguantan más).
	if _tiempo - empezo > (TIEMPO_MAXIMO * 1.7 if _abierto != "" else TIEMPO_MAXIMO):
		print("Se trabó en la fase ", _fase, " en ", _jugador.global_position)
		print("  pausa %s, controlable %s, vivo %s, process_mode del bot %d" % [get_tree().paused, _jugador.controlable, _jugador.vivo, process_mode])
		var jefe := _jefe()
		if jefe:
			print("  jefe en %s, estado %d, vida %d" % [jefe.global_position.round(), jefe._estado, jefe.vida])
			if jefe is Elefante:
				print("  elefante: pausa %.1f, temporizador %.1f, furioso %s" % [jefe._pausa, jefe._temporizador, jefe._furioso])
		print("  arma %d, balas %d, apretadas %s" % [_jugador.arma, _jugador.balas, _recien_apretadas])
		for objeto in get_tree().get_nodes_in_group("balas_cima") + get_tree().get_nodes_in_group("balas_zona"):
			var lugar: Vector3 = objeto.global_position
			print("  bala en %s, a %.1f m del jugador" % [lugar.snappedf(0.1), lugar.distance_to(_jugador.global_position)])
		_terminar(false)
		return
	if not _jugador.vivo or not _jugador.controlable:
		return
	_detectar_traba()
	if _abierto != "":
		_jugar_abierto()
	elif _en_sabana:
		_jugar_sabana()
	elif _en_montana:
		_jugar_montana()
	else:
		_jugar_isla()


# --- La isla --------------------------------------------------------------------


func _jugar_isla() -> void:
	var gorila := _jefe()
	if gorila and gorila.esta_vivo() and gorila._estado != Gorila.Estado.DORMIDO:
		_fase = "gorila"
		_pelear_con_jefe(gorila, DISTANCIA_PELEA)
	elif gorila == null or not gorila.esta_vivo():
		_fase = "barco" if _jugador.tiene_oro else "cofre"
		# Antes de irse, las balas que quedaron en el claro: en la montaña
		# hacen falta para la primera manada de lobos.
		var bala := _objeto_cercano(Recolectable.Tipo.BALA, 25.0)
		if bala and _jugador.balas < Reglas.BALAS_MAX:
			_caminar_hacia(bala.global_position)
			return
		# Al barco se sube por la plancha: primero al pie, alineado con ella,
		# y después derecho hasta la borda.
		var barco: Vector3 = _nivel.POSICION_BARCO
		var destino: Vector3 = barco + Vector3(0, 0, -0.5)
		var pie: Vector3 = barco + Barco.PASARELA_DESDE + Vector3(0, 0, 1.0)
		var desde_barco := _jugador.global_position - barco
		if (
			desde_barco.z > Barco.PASARELA_DESDE.z + 0.3
			and absf(desde_barco.x) > 0.1
			and _plano(pie - _jugador.global_position).length() > 0.25
		):
			destino = pie
		if not _jugador.tiene_oro:
			destino = _nivel.CENTRO_ZONA_GORILA + Vector3(0, 0, -5)
		_caminar_hacia(destino)
	else:
		_recorrer(_nivel._sendero, _nivel.CENTRO_ZONA_GORILA)


# --- La montaña -------------------------------------------------------------------


func _jugar_montana() -> void:
	if _jugador.trepando != null:
		# Colgado: sube derecho (adelante sube, ver Jugador._trepar).
		if _fase != "trepando":
			_rocas_trepadas += 1
			print("  [%.0f s] trepa %s" % [_tiempo, _jugador.trepando.name])
		_fase = "trepando"
		Input.action_press("adelante")
		return
	var yeti := _jefe()
	var helicoptero := _nivel.get_node_or_null("Helicoptero") as Helicoptero
	var cofre := _nivel.get_node_or_null("Cofre") as Cofre
	if yeti and yeti.esta_vivo() and yeti._estado != Yeti.Estado.DORMIDO:
		if _fase != "yeti" and OS.get_cmdline_user_args().has("detalle"):
			print("  [%.0f s] empieza la pelea con el yeti: %d corazones, %d balas" % [_tiempo, _jugador.corazones, _jugador.balas])
		_fase = "yeti"
		_pelear_con_jefe(yeti, DISTANCIA_PELEA_YETI)
	elif helicoptero:
		_fase = "helicoptero"
		if helicoptero.aterrizado:
			_caminar_hacia(_rodeando(cofre, helicoptero.global_position))
	elif cofre:
		_fase = "cofre"
		_caminar_hacia(cofre.global_position)
	else:
		_fase = "sendero"
		var sendero := PackedVector3Array(_nivel.SENDERO)
		_recorrer(sendero, _nivel.CIMA)


# --- La sabana --------------------------------------------------------------------


func _jugar_sabana() -> void:
	if _jugador.trepando != null:
		# Colgado del kopje: sube si arriba quedan balas; si ya las juntó (se
		# colgó al bajar por la cara), baja.
		if _fase != "trepando":
			_rocas_trepadas += 1
		_fase = "trepando"
		var arriba := false
		for bala in get_tree().get_nodes_in_group("balas_sabana"):
			var hasta := (bala as Node3D).global_position - _jugador.global_position
			arriba = arriba or (hasta.y > 0.3 and _plano(hasta).length() < 6.0)
		Input.action_press("adelante" if arriba else "atras")
		return
	var elefante := _jefe() as Elefante
	var land_rover := _nivel.get_node_or_null("LandRover") as LandRover
	var cofre := _nivel.get_node_or_null("Cofre") as Cofre
	if elefante and elefante.esta_vivo() and elefante.estado() != Elefante.Estado.DORMIDO:
		if _fase != "elefante":
			print("  [%.0f s] empieza la pelea con el elefante: %d corazones, %d balas" % [_tiempo, _jugador.corazones, _jugador.balas])
		_fase = "elefante"
		if OS.get_cmdline_user_args().has("detalle") and int(_tiempo * 60.0) % 300 == 0:
			print("    [%.0f s] elefante estado %d pausa %.1f en %s; jugador en %s, %d balas, velocidad %.1f" % [_tiempo, elefante._estado, elefante._pausa, elefante.global_position.round(), _jugador.global_position.round(), _jugador.balas, _jugador.velocity.length()])
		_pelear_con_jefe(elefante, DISTANCIA_PELEA_ELEFANTE)
	elif land_rover and land_rover.prendido:
		_fase = "4x4"
		_caminar_hacia(_rodeando(cofre, land_rover.global_position))
	elif cofre:
		_fase = "cofre"
		_caminar_hacia(cofre.global_position)
	else:
		var sendero := PackedVector3Array(_nivel.SENDERO)
		_recorrer(sendero, _nivel.ARENA)


# --- Los niveles 4 a 8 ------------------------------------------------------------


func _jugar_abierto() -> void:
	if _jugador.trepando != null:
		if _fase != "trepando":
			_rocas_trepadas += 1
		_fase = "trepando"
		var arriba := false
		for bala in get_tree().get_nodes_in_group("balas_nivel"):
			var hasta := (bala as Node3D).global_position - _jugador.global_position
			arriba = arriba or (hasta.y > 0.3 and _plano(hasta).length() < 6.0)
		Input.action_press("adelante" if arriba else "atras")
		return
	var jefe := _jefe() as Jefe
	var vehiculo := _nivel.get_node_or_null("Vehiculo") as VehiculoSalida
	var cofre := _nivel.get_node_or_null("Cofre") as Cofre
	if jefe and jefe.esta_vivo() and jefe.estado() != Jefe.Estado.DORMIDO:
		if _fase != "jefe":
			print("  [%.0f s] empieza la pelea con el jefe de %s: %d corazones, %d balas" % [_tiempo, _abierto, _jugador.corazones, _jugador.balas])
		_fase = "jefe"
		if OS.get_cmdline_user_args().has("detalle") and int(_tiempo * 60.0) % 600 == 0:
			var balas_piso := get_tree().get_nodes_in_group("balas_arena").size()
			var cerca := _objeto_cercano(Recolectable.Tipo.BALA, 40.0, jefe.global_position)
			print("    [%.0f s] jefe estado %d vida %d en %s; jugador en %s balas %d arma %d; balas en el piso %d, alcanzable %s" % [_tiempo, jefe._estado, jefe.vida, jefe.global_position.round(), _jugador.global_position.round(), _jugador.balas, _jugador.arma, balas_piso, cerca.global_position.round() if cerca else "no"])
		_pelear_con_jefe(jefe, float(jefe.datos.get("distancia_bot", DISTANCIA_PELEA_ELEFANTE)))
	elif vehiculo and vehiculo.prendido:
		_fase = "vehiculo"
		_caminar_hacia(_rodeando(cofre, vehiculo.global_position))
	elif cofre:
		_fase = "cofre"
		_caminar_hacia(cofre.global_position)
	else:
		_recorrer(PackedVector3Array(_nivel.sendero), _nivel.arena)


# --- Lo que es igual en los dos niveles ---------------------------------------------


## Sigue el sendero punto por punto, peleando con lo que aparece y juntando
## balas; al final va hacia "meta".
func _recorrer(sendero: PackedVector3Array, meta: Vector3) -> void:
	var animal := _animal_cercano(11.0)
	if animal:
		_fase = "animal"
		_pelear_con_animal(animal)
		return
	var bala := _objeto_cercano(Recolectable.Tipo.BALA, 9.0)
	if bala and _jugador.balas < Reglas.BALAS_MAX:
		_caminar_hacia(bala.global_position)
		return
	var corazon := _objeto_cercano(Recolectable.Tipo.CORAZON, 9.0)
	if corazon and _jugador.corazones < Reglas.CORAZONES_MAX:
		_caminar_hacia(corazon.global_position)
		return
	_fase = "sendero"
	if _indice_sendero < sendero.size():
		var punto := sendero[_indice_sendero]
		if _plano(punto - _jugador.global_position).length() < 2.0:
			_indice_sendero += 1
		_caminar_hacia(punto)
	else:
		_caminar_hacia(meta)


func _pelear_con_animal(animal: Enemigo) -> void:
	var distancia := _plano(animal.global_position - _jugador.global_position).length()
	if _jugador.balas == 0 and _jugador.arma == Jugador.Arma.ESCOPETA:
		_apretar_una_vez("cambiar_arma")
	elif _jugador.balas > 0 and _jugador.arma == Jugador.Arma.MACHETE:
		_apretar_una_vez("cambiar_arma")
	if _jugador.arma == Jugador.Arma.MACHETE and distancia > 2.0:
		_caminar_hacia(animal.global_position)
		return
	_apuntar_y_atacar(animal.global_position)


## El gorila y el yeti: a distancia, agachándose ante lo que viene derecho y
## corriéndose de donde va a caer una roca o una bola.
func _pelear_con_jefe(jefe: Enemigo, distancia_pelea: float) -> void:
	# Niveles 4 a 8: quieto hace rato (contra el borde de la arena, una roca o
	# el vehículo, con el jefe enfrente): ir hacia el centro por el costado.
	if jefe is Jefe and _tiempo < _rodeo_hasta:
		_caminar_hacia(_rodeo, true)
		return
	if jefe is Jefe and _tiempo - _ultimo_avance > 6.0:
		_ultimo_avance = _tiempo
		_empujones += 1
		var hacia := _plano(jefe.global_position - _jugador.global_position).normalized()
		var costado := hacia.cross(Vector3.UP)
		var centro := _plano(_centro_de_la_pelea() - _jugador.global_position)
		if costado.dot(centro) < 0.0:
			costado = -costado
		_rodeo = _jugador.global_position + (costado * 2.0 + centro.normalized()).normalized() * 9.0
		_rodeo_hasta = _tiempo + 2.5
		print("  [%.0f s] quieto peleando con el jefe en %s: rodea hacia el centro" % [_tiempo, _jugador.global_position.round()])
		return
	if _jugador.arma == Jugador.Arma.MACHETE and _jugador.balas > 0:
		_apretar_una_vez("cambiar_arma")
	if _tiro_derecho_viniendo():
		Input.action_press("agacharse")
	var hacia_jefe := _plano(jefe.global_position - _jugador.global_position)
	var esquivar := _donde_cae_algo()
	if esquivar != Vector3.ZERO:
		var costado := hacia_jefe.normalized().cross(Vector3.UP)
		if costado.dot(_plano(_jugador.global_position - esquivar)) < 0.0:
			costado = -costado
		_caminar_hacia(_jugador.global_position + costado * 3.0, true)
		return
	# El yeti se agazapa y carga: correrse de costado, hacia el centro de la
	# cima.
	# Elige el lado al verlo agazaparse y no lo cambia (cambiando de lado
	# quedaba en la línea de la carga).
	var carga_elefante := jefe is Elefante and (jefe as Elefante).estado() in [Elefante.Estado.AGAZAPADO, Elefante.Estado.CARGANDO]
	carga_elefante = carga_elefante or (jefe is Jefe and (jefe as Jefe).estado() in [Jefe.Estado.AGAZAPADO, Jefe.Estado.CARGANDO])
	if (jefe is Yeti and (jefe as Yeti).cargando()) or carga_elefante:
		if _esquive_carga == Vector3.ZERO:
			_esquive_carga = hacia_jefe.normalized().cross(Vector3.UP)
			if _en_montana and _esquive_carga.dot(_plano(_centro_de_la_pelea() - _jugador.global_position)) < 0.0:
				_esquive_carga = -_esquive_carga
		_caminar_hacia(_jugador.global_position + _esquive_carga * 3.0, true)
		return
	_esquive_carga = Vector3.ZERO
	# Arma un golpe cerca: alejarse antes de que llegue la onda.
	if jefe is Yeti and (jefe as Yeti)._estado == Yeti.Estado.PREPARANDO_GOLPE and hacia_jefe.length() < Yeti.ALCANCE_ONDA + 1.0:
		_alejarse_de(hacia_jefe)
		return
	# El elefante se para en dos patas: alejarse antes del pisotón.
	# Y lo mismo antes de la estocada con los colmillos.
	if jefe is Elefante and (jefe as Elefante).estado() == Elefante.Estado.ESTOCADA and hacia_jefe.length() < Elefante.ALCANCE_ESTOCADA + Elefante.PASO_ESTOCADA * 0.3 + 1.5:
		_alejarse_de(hacia_jefe)
		return
	if jefe is Elefante and (jefe as Elefante).estado() == Elefante.Estado.PREPARANDO_PISOTON and hacia_jefe.length() < Elefante.ALCANCE_PISOTON + 2.0:
		_alejarse_de(hacia_jefe)
		return
	if jefe is Jefe:
		var otro := jefe as Jefe
		if otro.estado() == Jefe.Estado.ESTOCADA and hacia_jefe.length() < float(otro.datos["alcance_estocada"]) + 3.0:
			_alejarse_de(hacia_jefe)
			return
		if otro.estado() == Jefe.Estado.PREPARANDO_PISOTON and hacia_jefe.length() < float(otro.datos["alcance_pisoton"]) + 2.0:
			_alejarse_de(hacia_jefe)
			return
		# El dragón en el aire: salir del aro donde va a caer.
		var cae := otro.aterriza_en()
		if cae != Vector3.INF:
			var al_aro := (cae - _jugador.global_position) * Vector3(1, 0, 1)
			if al_aro.length() < float(otro.datos["radio_aterrizaje"]) + 2.5:
				_alejarse_de(al_aro)
				return
		# El fuego del dragón: correrse de costado, lejos de la línea del chorro.
		if otro.estado() in [Jefe.Estado.PREPARANDO_CHORRO, Jefe.Estado.CHORRO] and hacia_jefe.length() < float(otro.datos["alcance_fuego"]) + 6.0:
			var adelante := -otro.global_basis.z
			var costado := adelante.cross(Vector3.UP)
			if costado.dot(-hacia_jefe) < 0.0:
				costado = -costado
			_caminar_hacia(_jugador.global_position + (costado * 2.0 - hacia_jefe.normalized()).normalized() * 4.0, true)
			return
	# Muy cerca del jefe, primero alejarse (golpea a 2,4 m; el dragón es más
	# grande: su radio).
	if hacia_jefe.length() < maxf(5.0, jefe.radio() + 1.5):
		_alejarse_de(hacia_jefe)
		return
	var corazon := _objeto_cercano(Recolectable.Tipo.CORAZON, 30.0)
	if _jugador.corazones < 2 and corazon:
		_caminar_hacia(corazon.global_position, true)
		return
	# Niveles 4 a 8: sin balas hace rato (no llega a las que aparecen), lo
	# termina con el arma de mano; entra cuando está aturdido o cuando le queda
	# poca vida.
	if jefe is Jefe and _jugador.balas == 0:
		_sin_balas += get_physics_process_delta_time()
	else:
		_sin_balas = 0.0
	var hay_bala := _objeto_cercano(Recolectable.Tipo.BALA, 40.0, jefe.global_position) != null
	if jefe is Jefe and _jugador.balas == 0 and ((jefe as Jefe).aturdido or (jefe.vida <= 8 and (not hay_bala or _sin_balas > 15.0))):
		if _jugador.arma == Jugador.Arma.ESCOPETA:
			_apretar_una_vez("cambiar_arma")
		if hacia_jefe.length() > jefe.radio() + 1.2:
			_caminar_hacia(jefe.global_position, true)
		else:
			_apuntar_y_atacar(jefe.global_position)
		return
	if _jugador.balas == 0:
		var bala := _objeto_cercano(Recolectable.Tipo.BALA, 40.0, jefe.global_position)
		# Acorralado (contra el 4x4 o el borde, con el jefe entre él y las
		# balas): va igual a la más cercana, pasando cerca del jefe. Lo mismo
		# si hace rato que no hay ninguna lejos del jefe (en los niveles 4 a 8
		# el jefe se queda cerca y tapaba todas).
		if bala == null and (_plano(_jugador.velocity).length() < 1.0 or _sin_balas > 4.0):
			bala = _objeto_cercano(Recolectable.Tipo.BALA, 40.0)
		if bala:
			_caminar_hacia(bala.global_position, true)
			return
		# Las balas que hay quedan detrás del jefe: rodearlo.
		_caminar_hacia(_jugador.global_position + hacia_jefe.normalized().cross(Vector3.UP) * 3.0, true)
		return
	if hacia_jefe.length() < distancia_pelea - 3.0:
		_alejarse_de(hacia_jefe)
		return
	_apuntar_y_atacar(jefe.global_position)


## Se aleja del jefe corriendo. En la cima de la montaña (un círculo cerrado),
## cerca del borde se va de costado, rodeándolo: derecho hacia atrás quedaba
## contra el límite y el yeti lo alcanzaba.
func _alejarse_de(hacia_jefe: Vector3) -> void:
	var huir := -hacia_jefe.normalized()
	if _en_montana:
		var desde_centro := _plano(_jugador.global_position - _centro_de_la_pelea())
		var radio: float = _nivel.radio_arena if _abierto != "" else (_nivel.RADIO_ARENA if _en_sabana else _nivel.RADIO_CIMA)
		if desde_centro.length() > radio - 6.0:
			var costado := huir.cross(Vector3.UP)
			if costado.dot(desde_centro) > 0.0:
				costado = -costado
			huir = (costado * 2.0 + huir).normalized()
	_caminar_hacia(_jugador.global_position + huir * 3.0, true)


# --- Acciones -----------------------------------------------------------------


## Las flechas mueven según la cámara (Jugador._physics_process): se pasa la
## dirección del mundo a la de la cámara, que en la montaña gira al trepar.
func _caminar_hacia(destino: Vector3, correr := false) -> void:
	# En la sabana el 4x4 está dentro de la arena: rodearlo (derecho hacia
	# una bala de atrás quedaba pegado al costado y el elefante lo mojaba).
	var land_rover := _nivel.get_node_or_null("LandRover") as Node3D if _en_sabana else null
	# En los niveles 4 a 8, el vehículo de salida está en el borde de la zona
	# del jefe: rodearlo igual (pegado a él quedaba trabado contra el borde).
	if _abierto != "":
		land_rover = _nivel.get_node_or_null("Vehiculo") as Node3D
	if land_rover and _fase != "4x4" and _fase != "vehiculo":
		destino = _rodeando_punto(land_rover.global_position, 3.0, 4.0, destino)
	var direccion := _plano(destino - _jugador.global_position)
	if direccion.length() < 0.2:
		return
	direccion = direccion.normalized()
	var camara := _nivel.get_node_or_null("Camara") as CamaraSeguimiento
	if camara:
		direccion = direccion.rotated(Vector3.UP, -camara.giro)
	_presionar_eje("derecha", "izquierda", direccion.x)
	_presionar_eje("atras", "adelante", direccion.z)
	if correr:
		Input.action_press("correr")


func _apuntar_y_atacar(objetivo: Vector3) -> void:
	_jugador.direccion_mirada = _plano(objetivo - _jugador.global_position).normalized()
	if _jugador._espera_ataque == 0.0:
		_apretar_una_vez("disparar")


func _apretar_una_vez(accion: String) -> void:
	if not _recien_apretadas.get(accion, false):
		Input.action_press(accion)


func _presionar_eje(positiva: String, negativa: String, valor: float) -> void:
	if valor > 0.05:
		Input.action_press(positiva, valor)
	elif valor < -0.05:
		Input.action_press(negativa, -valor)


# --- Lectura del mundo ----------------------------------------------------------


## El gorila, el yeti o el elefante.
func _jefe() -> Enemigo:
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		if nodo is Gorila or nodo is Yeti or nodo is Elefante or nodo is Jefe:
			return nodo
	return null


## El medio de la cima (montaña) o de la arena (sabana).
func _centro_de_la_pelea() -> Vector3:
	if _abierto != "":
		return _nivel.arena
	return _nivel.ARENA if _en_sabana else _nivel.CIMA


## Animales (y águilas) vivos a menos de "radio" metros; el jefe no cuenta.
func _animal_cercano(radio: float) -> Enemigo:
	var mejor: Enemigo = null
	var mejor_distancia := radio
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var animal := nodo as Enemigo
		if animal == null or animal is Gorila or animal is Yeti or animal is Elefante or not animal.esta_vivo():
			continue
		var distancia := _jugador.global_position.distance_to(animal.global_position)
		if distancia < mejor_distancia:
			mejor = animal
			mejor_distancia = distancia
	return mejor


## "lejos_de": si se pasa, no cuentan los que obligan a pasar a menos de 6 m
## de ahí (el jefe).
func _objeto_cercano(buscado: Recolectable.Tipo, radio: float, lejos_de := Vector3.INF) -> Recolectable:
	var mejor: Recolectable = null
	var mejor_distancia := radio
	for hijo in _nivel.get_children():
		var objeto := hijo as Recolectable
		if objeto == null or objeto.tipo != buscado:
			continue
		if lejos_de != Vector3.INF and _cerca_del_camino(objeto.global_position, lejos_de, 6.0):
			continue
		var distancia := _jugador.global_position.distance_to(objeto.global_position)
		if distancia < mejor_distancia:
			mejor = objeto
			mejor_distancia = distancia
	return mejor


## Si "punto" está a menos de "radio" del camino derecho hasta "destino".
func _cerca_del_camino(destino: Vector3, punto: Vector3, radio: float) -> bool:
	var desde := _plano(_jugador.global_position)
	var tramo := _plano(destino) - desde
	var parte := clampf((_plano(punto) - desde).dot(tramo) / maxf(tramo.length_squared(), 0.01), 0.0, 1.0)
	return (desde + tramo * parte).distance_to(_plano(punto)) < radio


## Un coco o una estaca de hielo que viene derecho hacia el jugador.
func _tiro_derecho_viniendo() -> bool:
	for hijo in _nivel.get_children():
		var direccion := Vector3.ZERO
		if hijo is Coco:
			direccion = (hijo as Coco).direccion
		elif hijo is ProyectilYeti and (hijo as ProyectilYeti).tipo == ProyectilYeti.Tipo.ESTACA:
			direccion = (hijo as ProyectilYeti).direccion
		elif hijo is ProyectilElefante and (hijo as ProyectilElefante).tipo == ProyectilElefante.Tipo.AGUA:
			# El chorro barre: agacharse mientras dura, si está a su alcance.
			var chorro := hijo as ProyectilElefante
			if _plano(_jugador.global_position - chorro.origen).length() < ProyectilElefante.LARGO_CHORRO + 1.0:
				return true
			continue
		else:
			continue
		var hacia := _plano(_jugador.global_position - (hijo as Node3D).global_position)
		if OS.get_cmdline_user_args().has("estacas") and hacia.length() < 6.0:
			print("      estaca a %.1f m, dot %.2f, agachado %s, alto %.2f vs jugador %.2f" % [hacia.length(), hacia.normalized().dot(direccion), _jugador.agachado, (hijo as Node3D).global_position.y, _jugador.global_position.y])
		if hacia.length() < 12.0 and hacia.normalized().dot(direccion) > 0.5:
			return true
		# Recién pasó por arriba: pararse ya la haría chocar con la cabeza.
		if hacia.length() < 1.5:
			return true
	return false


## Dónde va a caer una roca o una bola del yeti cerca del jugador (o nada).
func _donde_cae_algo() -> Vector3:
	for hijo in _nivel.get_children():
		var tronco := hijo as ProyectilElefante
		if tronco and tronco.tipo == ProyectilElefante.Tipo.TRONCO and not tronco._cayo:
			if _plano(tronco.destino - _jugador.global_position).length() < ProyectilElefante.ALCANCE_CAIDA + 1.0:
				return tronco.destino
		var tiro := hijo as ProyectilYeti
		if tiro == null or tiro.tipo == ProyectilYeti.Tipo.ESTACA:
			continue
		var radio := ProyectilYeti.RADIO_MANCHA if tiro.tipo == ProyectilYeti.Tipo.BOLA else ProyectilYeti.ALCANCE_CAIDA
		if _plano(tiro.destino - _jugador.global_position).length() < radio + 0.8:
			return tiro.destino
	return Vector3.ZERO


## Adónde ir para llegar a "destino" sin chocar contra el cofre (es sólido:
## yendo derecho del cofre al helicóptero, a veces quedaba trabado contra él).
## Si el camino hasta "destino" pasa a menos de "radio" de "centro", un punto
## al costado (a "aparte" del centro) para rodearlo.
func _rodeando_punto(centro: Vector3, radio: float, aparte: float, destino: Vector3) -> Vector3:
	var desde := _plano(_jugador.global_position)
	var hasta := _plano(destino)
	var medio := _plano(centro)
	var cerca := Geometry3D.get_closest_point_to_segment(medio, desde, hasta)
	if cerca.distance_to(medio) > radio or cerca.distance_to(desde) < 0.1:
		return destino
	var costado := (hasta - desde).normalized().cross(Vector3.UP)
	if costado.dot(desde - medio) < 0.0:
		costado = -costado
	return medio + costado * aparte + Vector3.UP * destino.y


func _rodeando(cofre: Cofre, destino: Vector3) -> Vector3:
	if cofre == null:
		return destino
	var desde := _plano(_jugador.global_position)
	var hasta := _plano(destino)
	var centro := _plano(cofre.global_position)
	var cerca := Geometry3D.get_closest_point_to_segment(centro, desde, hasta)
	if cerca.distance_to(centro) > 1.8 or cerca.distance_to(desde) < 0.1:
		return destino
	var costado := (hasta - desde).normalized().cross(Vector3.UP)
	if costado.dot(desde - centro) < 0.0:
		costado = -costado
	return centro + costado * 2.4 + Vector3.UP * destino.y


func _detectar_traba() -> void:
	if _jugador.global_position.distance_to(_posicion_avance) > 3.0:
		_posicion_avance = _jugador.global_position
		_ultimo_avance = _tiempo
	elif _tiempo - _ultimo_avance > 25.0 and _fase not in ["gorila", "yeti", "elefante", "jefe"]:
		# Esquivar un árbol: un paso al costado. Queda contado: en una partida
		# limpia no hace falta.
		_ultimo_avance = _tiempo
		_empujones += 1
		print("  [%.0f s] trabado en la fase %s en %s: un paso al costado" % [_tiempo, _fase, _jugador.global_position.round()])
		_jugador.global_position += Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))


func _plano(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _terminar(gano: bool) -> void:
	set_physics_process(false)
	var resultado := "GANÓ" if gano else "PERDIÓ"
	var nivel := _abierto if _abierto != "" else ("la sabana" if _en_sabana else ("la montaña" if _en_montana else "la isla"))
	var fin_montana := _tiempo_montana if _en_sabana else _tiempo
	print(
		(
			"%s en %s a los %.0f s de juego (isla %.0f s, montaña %.0f s, sabana %.0f s) | corazones %d | balas %d | rocas trepadas %d | empujones %d"
			% [
				resultado, nivel, _tiempo, _tiempo_isla, fin_montana - _tiempo_isla,
				_tiempo - _tiempo_montana if _en_sabana else 0.0,
				_jugador.corazones, _jugador.balas, _rocas_trepadas, _empujones
			]
		)
	)
	print("  corazones perdidos por nivel: %s" % _golpes)
	if not _tiempos.is_empty():
		print("  empezó cada nivel abierto a los: %s" % _tiempos)
	Partida.borrar_guardado()
	get_tree().quit(0 if gano else 1)
