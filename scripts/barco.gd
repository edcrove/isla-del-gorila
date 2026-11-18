class_name Barco
extends Node3D
## Barco de escape: aparece en la orilla al vencer al gorila.
## Se sube solo si el jugador ya tiene el oro.
## Es un bote de madera de un mástil con vela cuadrada ("Gislinge Viking Boat"
## de OpusPoly, CC-BY), anclado de costado a la playa, con una pasarela de
## tablas desde la arena hasta la borda. La proa mira hacia +X.
## (Antes era un velero moderno con salvavidas, que no pegaba con el cofre
## pirata ni con la imagen de victoria.)

signal abordado(jugador: Jugador)
signal falta_oro

const MODELO := "res://assets/modelos/barco/bote.glb"
## El archivo está en centímetros y mide 7,7 m de largo: a 0,013 queda de 10 m,
## con el mástil de 6 m.
const ESCALA := 0.013
## Centro del casco y línea de flotación en el archivo original (la proa del
## archivo mira hacia +Z).
const CENTRO_ORIGINAL := Vector3(0.0, 45.0, -27.0)
## Dónde queda el barco respecto de este nodo (que está en la orilla): mar
## adentro, con el costado a unos 2 m de la arena.
const POSICION_MODELO := Vector3(0.0, -0.3, -3.0)
## Piso del bote (30 cm en el original) y borda (111 cm), sobre la flotación.
const ALTO_CUBIERTA := (30.0 - 45.0) * ESCALA - 0.3
const ALTO_BORDA := (111.0 - 45.0) * ESCALA - 0.3
## Pasarela: de la arena (+Z) hasta la borda.
const PASARELA_DESDE := Vector3(0.0, 0.05, 3.6)
const PASARELA_HASTA := Vector3(0.0, ALTO_BORDA + 0.05, -1.8)

## Dónde van los faroles (respecto del casco): popa, mástil y proa.
const FAROLES := [Vector3(-4.7, 1.3, 0.0), Vector3(0.4, 2.3, 0.0), Vector3(4.7, 1.3, 0.0)]

var asiento: Node3D
var _casco: Node3D
var _tabla: Node3D
var _avisado := false
var _tiempo := 0.0


func _ready() -> void:
	_casco = Node3D.new()
	_casco.position = POSICION_MODELO
	add_child(_casco)
	# Si la isla ya lo cargó de fondo (al empezar la pelea), esto no espera.
	var recurso: PackedScene = (
		ResourceLoader.load_threaded_get(MODELO)
		if ResourceLoader.load_threaded_get_status(MODELO) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		else load(MODELO)
	)
	var modelo: Node3D = recurso.instantiate()
	modelo.scale = Vector3.ONE * ESCALA
	modelo.position = -CENTRO_ORIGINAL * ESCALA
	# Un cuarto de vuelta: la proa del archivo (+Z) pasa a mirar hacia +X.
	var giro := Node3D.new()
	giro.rotation.y = PI / 2.0
	giro.add_child(modelo)
	_casco.add_child(giro)
	_pasarela()

	# Faroles en la popa, en el medio y en la proa: de noche se ve desde lejos.
	for lugar in FAROLES:
		_farol(lugar)

	asiento = Node3D.new()
	asiento.position = Vector3(-1.8, ALTO_CUBIERTA, 0.0)
	_casco.add_child(asiento)

	var subida := Area3D.new()
	subida.collision_layer = Reglas.CAPA_RECOLECTABLES
	subida.collision_mask = Reglas.CAPA_JUGADOR
	# Llega hasta la playa: el jugador no puede meterse en el agua.
	subida.add_child(Fabrica.colision_caja(Vector3(6.0, 3.0, 7.0), Vector3(0.0, 1.0, 2.0)))
	subida.body_entered.connect(_al_entrar)
	subida.body_exited.connect(func(_c: Node3D) -> void: _avisado = false)
	add_child(subida)


## Se mece un poco sobre las olas (con el jugador arriba, si ya subió).
func _process(delta: float) -> void:
	_tiempo += delta
	_casco.rotation.x = sin(_tiempo * 0.9) * deg_to_rad(1.8)
	_casco.rotation.z = sin(_tiempo * 0.6 + 1.0) * deg_to_rad(0.8)
	_casco.position.y = POSICION_MODELO.y + sin(_tiempo * 1.1) * 0.06


## Zarpa: se aleja girando hacia mar abierto.
func zarpar(segundos: float) -> Tween:
	# La pasarela queda en la playa (se suelta al zarpar).
	_tabla.reparent(get_parent())
	var tween := create_tween()
	tween.tween_property(self, "global_position", global_position + Vector3(40.0, 0.0, -30.0), segundos)
	tween.parallel().tween_property(self, "rotation:y", deg_to_rad(35.0), segundos * 0.6)
	return tween


func _farol(lugar: Vector3) -> void:
	var vidrio := Fabrica.esfera(0.12, Color(1.0, 0.7, 0.3), lugar, 4.0)
	_casco.add_child(vidrio)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.72, 0.4)
	luz.light_energy = 2.5
	luz.omni_range = 9.0
	luz.position = lugar + Vector3.UP * 0.3
	_casco.add_child(luz)


func _pasarela() -> void:
	var largo := PASARELA_DESDE.distance_to(PASARELA_HASTA)
	var tabla := Fabrica.caja(Vector3(1.2, 0.08, largo), Color.WHITE)
	var tablas := Fabrica.material_textura("tablas", 0.6)
	# El barco se mueve al zarpar: la textura va pegada a la tabla, no al mundo.
	tablas.uv1_world_triplanar = false
	tabla.material_override = tablas
	add_child(tabla)
	_tabla = tabla
	tabla.position = (PASARELA_DESDE + PASARELA_HASTA) * 0.5
	tabla.rotation.x = atan2(PASARELA_HASTA.y - PASARELA_DESDE.y, PASARELA_DESDE.z - PASARELA_HASTA.z)
	# Listones atravesados para no resbalar.
	for i in int(largo / 0.45):
		var liston := Fabrica.caja(Vector3(1.2, 0.05, 0.08), Color(0.3, 0.2, 0.12), Vector3(0, 0.06, -largo * 0.5 + 0.3 + i * 0.45))
		tabla.add_child(liston)


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable:
		return
	if jugador.tiene_oro:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()
