extends Node
## Un "bot" juega la partida completa con las reglas reales, para comprobar que se
## puede ganar y medir cuánto dura. Corre rápido, sin pantalla:
##   godot --headless --fixed-fps 60 res://pruebas/bot.tscn
## Termina con código 0 si gana y 1 si pierde o se traba.

const ESCENA_ISLA := preload("res://escenas/isla.tscn")
const TIEMPO_MAXIMO := 900.0
const DISTANCIA_PELEA := 10.0
const ACCIONES := [
	"adelante", "atras", "izquierda", "derecha", "correr", "agacharse", "disparar", "cambiar_arma"
]
const TOQUES := ["disparar", "cambiar_arma"]

var _recien_apretadas := {}
var _corazones_antes := 3
var _isla: Node3D
var _jugador: Jugador
var _hud: Hud
var _tiempo := 0.0
var _indice_sendero := 0
var _fase := "sendero"
var _ultimo_avance := 0.0
var _posicion_avance := Vector3.ZERO


func _ready() -> void:
	process_priority = -10
	process_physics_priority = -10
	Partida.nombre = "Bot"
	Records.ruta = "user://records_bot.json"
	# Con los ajustes de siempre, no con los que tenga guardados el jugador.
	Ajustes.ruta = "user://ajustes_bot.cfg"
	Ajustes.borrar()
	# Al zarpar con el oro la isla pasa a la montaña: acá alcanza con saber
	# que lo pidió, sin cambiar de escena ni pisar la partida guardada.
	Partida.cambia_escenas = false
	Partida.ruta_guardado = "user://partida_bot.json"
	_isla = ESCENA_ISLA.instantiate()
	add_child(_isla)
	_jugador = _isla.get_node("Jugador")
	_hud = _isla.get_node("Hud")
	_jugador.estado_cambiado.connect(_registrar)


## Anota cada golpe que recibe, para entender dónde se pierde.
func _registrar() -> void:
	if _jugador.corazones < _corazones_antes:
		print(
			(
				"  [%.0f s] golpe: quedan %d corazones (fase %s, vida del gorila %d) en %s, %d balas"
				% [
					_tiempo, _jugador.corazones, _fase, _gorila().vida,
					_jugador.global_position.round(), _jugador.balas
				]
			)
		)
	_corazones_antes = _jugador.corazones


func _physics_process(delta: float) -> void:
	_tiempo += delta
	# Los botones de un toque se sueltan un cuadro antes de volver a apretarse,
	# como con un teclado de verdad; el resto se suelta y se vuelve a decidir.
	for accion in ACCIONES:
		if accion in TOQUES:
			_recien_apretadas[accion] = Input.is_action_pressed(accion)
		Input.action_release(accion)

	if Partida.destino == Partida.ESCENA_MONTANA:
		_terminar(true)
		return
	if _hud._final.visible:
		_terminar(false)
		return
	if _tiempo > TIEMPO_MAXIMO:
		print("Se trabó en la fase ", _fase, " en ", _jugador.global_position)
		_terminar(false)
		return
	if not _jugador.vivo or not _jugador.controlable:
		return
	_detectar_traba()

	var gorila := _gorila()
	if gorila and gorila.esta_vivo() and gorila._estado != Gorila.Estado.DORMIDO:
		_fase = "gorila"
		_pelear_con_gorila(gorila)
	elif gorila == null or not gorila.esta_vivo():
		_fase = "barco" if _jugador.tiene_oro else "cofre"
		_ir_al_final()
	else:
		_recorrer_isla()


func _recorrer_isla() -> void:
	var animal := _animal_cercano(11.0)
	if animal:
		_pelear_con_animal(animal)
		return
	var bala := _objeto_cercano("bala", 9.0)
	if bala and _jugador.balas < Reglas.BALAS_MAX:
		_caminar_hacia(bala.global_position)
		return
	var sendero: PackedVector3Array = _isla._sendero
	if _indice_sendero < sendero.size():
		var punto := sendero[_indice_sendero]
		if _plano(punto - _jugador.global_position).length() < 2.0:
			_indice_sendero += 1
		_caminar_hacia(punto)
	else:
		_caminar_hacia(_isla.CENTRO_ZONA_GORILA)


func _pelear_con_animal(animal: Animal) -> void:
	var distancia := _plano(animal.global_position - _jugador.global_position).length()
	if _jugador.balas == 0 and _jugador.arma == Jugador.Arma.ESCOPETA:
		_apretar_una_vez("cambiar_arma")
	elif _jugador.balas > 0 and _jugador.arma == Jugador.Arma.MACHETE:
		_apretar_una_vez("cambiar_arma")
	if _jugador.arma == Jugador.Arma.MACHETE and distancia > 2.0:
		_caminar_hacia(animal.global_position)
		return
	_apuntar_y_atacar(animal.global_position)


func _pelear_con_gorila(gorila: Gorila) -> void:
	if _coco_viniendo():
		Input.action_press("agacharse")
	var distancia := _plano(gorila.global_position - _jugador.global_position).length()
	var corazon := _objeto_cercano("corazon", 30.0)
	if _jugador.corazones < 2 and corazon:
		_caminar_hacia(corazon.global_position, true)
		return
	if _jugador.balas == 0:
		var bala := _objeto_cercano("bala", 40.0)
		if bala:
			_caminar_hacia(bala.global_position, true)
			return
	if distancia < DISTANCIA_PELEA - 3.0:
		var lejos := (
			_jugador.global_position + _plano(_jugador.global_position - gorila.global_position)
		)
		_caminar_hacia(lejos, true)
		return
	_apuntar_y_atacar(gorila.global_position)


func _ir_al_final() -> void:
	var destino: Vector3 = _isla.POSICION_BARCO + Vector3(0, 0, 3)
	if not _jugador.tiene_oro:
		destino = _isla.CENTRO_ZONA_GORILA + Vector3(0, 0, -5)
	_caminar_hacia(destino)


# --- Acciones -----------------------------------------------------------------


func _caminar_hacia(destino: Vector3, correr := false) -> void:
	var direccion := _plano(destino - _jugador.global_position)
	if direccion.length() < 0.2:
		return
	direccion = direccion.normalized()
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


func _gorila() -> Gorila:
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		if nodo is Gorila:
			return nodo
	return null


func _animal_cercano(radio: float) -> Animal:
	var mejor: Animal = null
	var mejor_distancia := radio
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var animal := nodo as Animal
		if animal == null or not animal.esta_vivo():
			continue
		var distancia := _jugador.global_position.distance_to(animal.global_position)
		if distancia < mejor_distancia:
			mejor = animal
			mejor_distancia = distancia
	return mejor


func _objeto_cercano(tipo: String, radio: float) -> Recolectable:
	var buscado := Recolectable.Tipo.BALA if tipo == "bala" else Recolectable.Tipo.CORAZON
	var mejor: Recolectable = null
	var mejor_distancia := radio
	for hijo in _isla.get_children():
		var objeto := hijo as Recolectable
		if objeto == null or objeto.tipo != buscado:
			continue
		var distancia := _jugador.global_position.distance_to(objeto.global_position)
		if distancia < mejor_distancia:
			mejor = objeto
			mejor_distancia = distancia
	return mejor


func _coco_viniendo() -> bool:
	for hijo in _isla.get_children():
		var coco := hijo as Coco
		if coco == null:
			continue
		var hacia := _plano(_jugador.global_position - coco.global_position)
		if hacia.length() < 7.0 and hacia.normalized().dot(coco.direccion) > 0.7:
			return true
	return false


func _detectar_traba() -> void:
	if _jugador.global_position.distance_to(_posicion_avance) > 3.0:
		_posicion_avance = _jugador.global_position
		_ultimo_avance = _tiempo
	elif _tiempo - _ultimo_avance > 25.0 and _fase != "gorila":
		# Esquivar un árbol: un paso al costado.
		_ultimo_avance = _tiempo
		_jugador.global_position += Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))


func _plano(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _terminar(gano: bool) -> void:
	set_physics_process(false)
	var resultado := "GANÓ" if gano else "PERDIÓ"
	print(
		(
			"%s en %.0f s de juego | corazones %d | balas %d"
			% [resultado, _tiempo, _jugador.corazones, _jugador.balas]
		)
	)
	get_tree().quit(0 if gano else 1)
