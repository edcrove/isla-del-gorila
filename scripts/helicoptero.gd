class_name Helicoptero
extends Node3D
## El helicóptero del final de la montaña (como el barco de la isla, ver
## Barco): con el tesoro, baja a la plataforma de roca junto a la cima con el
## rotor girando y levantando nieve. Subir termina la partida: despega y se va.
## Se sube solo si el jugador ya tiene el oro.
## Dos modelos para comparar (Modelo): el AS350 B2, que se usa tal cual (el
## archivo no trae animación: los rotores se giran acá), y el AW101, que trae
## la suya ("Take 001", solo los rotores). El nodo queda en el piso de la
## plataforma, con la nariz hacia -Z.

signal abordado(jugador: Jugador)
signal falta_oro

enum Modelo { AS350, AW101 }

## Por modelo: el archivo, la escala (los dos vienen en otra unidad), el giro
## para que la nariz mire a -Z, cuánto subirlo para que los patines apoyen en
## el piso (medido), dónde va sentado el jugador, el tamaño de la zona para
## subir y los rotores (nodo, eje en el que gira y vueltas por segundo).
const DATOS := {
	Modelo.AS350: {
		"archivo": "res://assets/modelos/vehiculos/helicoptero/as350.glb",
		# 0,11 del archivo son 11 m: el AS350 mide 10,9 m de punta a punta.
		"escala": 100.0,
		"giro": 0.0,
		# Los patines quedaban 4,3 cm sobre el piso (medido en la plataforma).
		"subir": -0.043,
		"asiento": Vector3(0.0, 0.9, -1.6),
		"zona": Vector3(7.0, 3.0, 9.0),
		"rotores": [["rotor_pales", Vector3.UP, 6.0], ["rotor_anticouple", Vector3.RIGHT, 18.0]],
		"animacion": "",
	},
	Modelo.AW101: {
		"archivo": "res://assets/modelos/vehiculos/helicoptero_aw101/aw101.glb",
		# 1,99 del archivo con los rotores: a 11,5 queda de 22,9 m (el AW101
		# mide 22,8).
		"escala": 11.5,
		"giro": PI,
		# Medido: así queda a 1 mm del piso.
		"subir": 4.7,
		"asiento": Vector3(0.0, 1.4, -4.0),
		"zona": Vector3(9.0, 4.0, 18.0),
		"rotores": [],
		"animacion": "Take 001",
	},
}
## Altura desde la que baja, y cuánto sube y se aleja al irse.
const ALTURA_LLEGADA := 35.0
const SUBIDA_FINAL := 45.0
const ALEJA_FINAL := 70.0
## Cada cuánto levanta nieve, y hasta qué altura sobre el piso.
const CADA_POLVO := 0.12
const ALTURA_POLVO := 12.0

## Cuál de los dos modelos (la montaña lo elige).
var modelo := Modelo.AS350
## Quién levanta la nieve debajo (la montaña pone el de sus nubecitas):
## func(lugar: Vector3, hacia: Vector3, cuanto: float).
var levantar_polvo: Callable
var asiento: Node3D
var aterrizado := false
## La altura del piso donde se posa (la plataforma): para la nieve levantada.
var piso_debajo := 0.0
## Los patines del modelo (para medir que apoyen).
var patines: Node3D

var _cuerpo: Node3D
var _rotores: Array = []
var _girando := 0.0
var _falta_polvo := 0.0
var _avisado := false
var _motor: AudioStreamPlayer3D
var _subida: Area3D


func _ready() -> void:
	var datos: Dictionary = DATOS[modelo]
	_cuerpo = Node3D.new()
	_cuerpo.rotation.y = datos["giro"]
	add_child(_cuerpo)
	var ruta: String = datos["archivo"]
	var escena: PackedScene = (
		ResourceLoader.load_threaded_get(ruta)
		if ResourceLoader.load_threaded_get_status(ruta) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		else load(ruta)
	)
	var archivo: Node3D = escena.instantiate()
	archivo.scale = Vector3.ONE * datos["escala"]
	archivo.position.y = datos["subir"]
	_cuerpo.add_child(archivo)
	patines = archivo.find_child("patins", true, false)
	for rotor: Array in datos["rotores"]:
		_rotores.append([_pivote(archivo.find_child(rotor[0], true, false)), rotor[1], rotor[2]])
	if datos["animacion"] != "":
		var animaciones := archivo.find_child("AnimationPlayer", true, false) as AnimationPlayer
		animaciones.get_animation(datos["animacion"]).loop_mode = Animation.LOOP_LINEAR
		animaciones.play(datos["animacion"])
		_rotores.append([animaciones, Vector3.ZERO, 0.0])
	asiento = Node3D.new()
	asiento.position = datos["asiento"]
	add_child(asiento)
	# El ruido del rotor, que se repite mientras está.
	_motor = AudioStreamPlayer3D.new()
	var sonido: AudioStreamMP3 = load("res://assets/sonidos/helicoptero.mp3")
	sonido.loop = true
	_motor.stream = sonido
	_motor.unit_size = 25.0
	add_child(_motor)
	var subida := Area3D.new()
	_subida = subida
	subida.collision_layer = Reglas.CAPA_RECOLECTABLES
	subida.collision_mask = Reglas.CAPA_JUGADOR
	var zona: Vector3 = datos["zona"]
	subida.add_child(Fabrica.colision_caja(zona, Vector3.UP * zona.y * 0.5))
	subida.body_entered.connect(_al_entrar)
	subida.body_exited.connect(func(_c: Node3D) -> void: _avisado = false)
	add_child(subida)


## Llega desde arriba y se posa, con el rotor andando.
func aterrizar(segundos: float) -> Tween:
	var piso := global_position
	global_position = piso + Vector3.UP * ALTURA_LLEGADA + global_basis.z * 20.0
	_girando = 1.0
	_motor.play()
	var tween := create_tween()
	tween.tween_property(self, "global_position", piso, segundos).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_al_aterrizar)
	return tween


## El que ya esperaba en la puerta entró a la zona antes de que se posara (y
## entonces no se lo subía): al posarse se mira quién está adentro.
func _al_aterrizar() -> void:
	aterrizado = true
	for cuerpo in _subida.get_overlapping_bodies():
		_al_entrar(cuerpo)


## Despega con el jugador arriba: sube y se va.
func despegar(segundos: float) -> Tween:
	aterrizado = false
	Sonido.efecto("helicoptero_despegue", -4.0)
	var tween := create_tween()
	tween.tween_property(self, "global_position", global_position + Vector3.UP * 8.0, segundos * 0.3).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "global_position", global_position + Vector3.UP * SUBIDA_FINAL - global_basis.z * ALEJA_FINAL, segundos * 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_cuerpo, "rotation:x", -0.18, segundos * 0.3)
	return tween


func _process(delta: float) -> void:
	if _girando <= 0.0:
		return
	for rotor: Array in _rotores:
		if rotor[0] is Node3D:
			# El eje va en los ejes del helicóptero (los nodos del archivo pueden
			# venir girados por dentro).
			(rotor[0] as Node3D).global_rotate((_cuerpo.global_basis * (rotor[1] as Vector3)).normalized(), rotor[2] * TAU * delta)
	# Nieve levantada alrededor, mientras está cerca del piso.
	_falta_polvo -= delta
	var altura := global_position.y - _piso_debajo()
	if _falta_polvo <= 0.0 and altura < ALTURA_POLVO and levantar_polvo.is_valid():
		_falta_polvo = CADA_POLVO
		var cuanto := lerpf(2.5, 0.8, altura / ALTURA_POLVO)
		for i in 4:
			var hacia := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
			var lugar := Vector3(global_position.x, _piso_debajo() + 0.1, global_position.z) + hacia * randf_range(2.0, 5.5)
			levantar_polvo.call(lugar, hacia, cuanto)


func _piso_debajo() -> float:
	return piso_debajo


## Envuelve al nodo en un pivote en el centro de su malla (el AS350 trae los
## rotores con el origen en el del modelo, no en el eje: girados así, daban
## vueltas descentrados).
func _pivote(nodo: Node3D) -> Node3D:
	var caja := AABB()
	var primera := true
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		var propia := malla.transform * malla.get_aabb()
		caja = propia if primera else caja.merge(propia)
		primera = false
	var pivote := Node3D.new()
	pivote.name = String(nodo.name) + "_pivote"
	pivote.position = nodo.transform * caja.get_center()
	var padre := nodo.get_parent()
	padre.add_child(pivote)
	padre.remove_child(nodo)
	nodo.position -= pivote.position
	pivote.add_child(nodo)
	return pivote


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable or not aterrizado:
		return
	if jugador.tiene_oro:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()
