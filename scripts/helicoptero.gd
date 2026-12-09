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

enum Modelo { AS350, AW101, ROJO }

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
		"aspas": [],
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
		"aspas": [],
		"animacion": "Take 001",
	},
	# Hecho con Tripo desde 4 vistas de codex (utilitario rojo con canasta en
	# el patín derecho y rotor de cola carenado). Viene ya en metros, con la
	# nariz hacia -Z y los patines en y=0 (pasado por Blender). Trae solo el
	# cubo del rotor: las aspas se arman acá (ver _aspas_de_codigo).
	Modelo.ROJO: {
		"archivo": "res://assets/modelos/vehiculos/helicoptero_rojo/helicoptero_rojo.glb",
		"escala": 1.0,
		"giro": 0.0,
		"subir": 0.0,
		"asiento": Vector3(0.0, 0.9, -1.6),
		"zona": Vector3(7.0, 3.0, 9.0),
		"rotores": [],
		# [centro, eje, radio, aspas, cuerda, grosor, vueltas por segundo]
		"aspas": [
			[Vector3(0.0, 3.62, -2.1), Vector3.UP, 5.35, 3, 0.35, 0.06, 6.0],
			[Vector3(0.0, 2.24, 4.58), Vector3.RIGHT, 0.36, 10, 0.08, 0.02, 25.0],
		],
		"animacion": "",
	},
}
## Altura desde la que baja, y cuánto sube y se aleja al irse.
const ALTURA_LLEGADA := 35.0
const SUBIDA_FINAL := 45.0
const ALEJA_FINAL := 70.0
## Cuánto tardan los rotores en llegar a su velocidad (o en parar).
const SEGUNDOS_ARRANQUE := 4.0
## Entre qué fracciones de la velocidad las aspas se funden con el disco
## borroso: a toda velocidad, en pantalla (60 cuadros o menos) un aspa
## avanza tanto por cuadro que parece ir lenta, quieta o para atrás, así que
## se muestra el disco, como en los juegos. Al arrancar y al frenar se ven.
const BORROSO_DESDE := 0.25
const BORROSO_HASTA := 0.6
## Vueltas por segundo que se ven en el disco borroso (lentas a propósito,
## para que avancen poco por cuadro y no salten).
const VUELTAS_DISCO := 1.3
const SHADER_DISCO := preload("res://shaders/disco_rotor.gdshader")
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
## Por rotor: {pivote, eje, vueltas, mallas, transparentes, disco}.
var _rotores: Array[Dictionary] = []
## Fracción de la velocidad de los rotores (0 quietos, 1 a toda velocidad),
## y hacia cuál va.
var _girando := 0.0
var _girando_hacia := 0.0
var _giro_disco := 0.0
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
		_rotores.append(_armar_rotor(archivo.find_child(rotor[0], true, false), rotor[1], rotor[2]))
	for aspas: Array in datos["aspas"]:
		_rotores.append(_armar_rotor(_aspas_de_codigo(archivo, aspas), aspas[1], aspas[6]))
	if datos["animacion"] != "":
		var animaciones := archivo.find_child("AnimationPlayer", true, false) as AnimationPlayer
		animaciones.get_animation(datos["animacion"]).loop_mode = Animation.LOOP_LINEAR
		animaciones.play(datos["animacion"])
	asiento = Node3D.new()
	asiento.position = datos["asiento"]
	add_child(asiento)
	# El ruido del rotor, que se repite mientras está.
	_motor = AudioStreamPlayer3D.new()
	# Una copia: el recurso cargado es el mismo que usa Sonido.efecto, y con
	# "loop" puesto ahí ese efecto quedaría sonando para siempre.
	var sonido: AudioStreamMP3 = load("res://assets/sonidos/helicoptero.mp3").duplicate()
	sonido.loop = true
	_motor.stream = sonido
	# Por el canal de efectos: así respeta su volumen (antes iba por Master).
	_motor.bus = Sonido.BUS_EFECTOS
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
	# Llega volando: con los rotores ya a toda velocidad.
	_girando = 1.0
	_girando_hacia = 1.0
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


## Los rotores arrancan (o paran) de a poco, en SEGUNDOS_ARRANQUE.
func arrancar(prender := true) -> void:
	_girando_hacia = 1.0 if prender else 0.0


func _process(delta: float) -> void:
	_girando = move_toward(_girando, _girando_hacia, delta / SEGUNDOS_ARRANQUE)
	if _girando <= 0.0:
		return
	_mover_rotores(delta)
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


## Gira las aspas y el disco borroso, y funde unas con otro según la
## velocidad.
func _mover_rotores(delta: float) -> void:
	var borroso := smoothstep(BORROSO_DESDE, BORROSO_HASTA, _girando)
	_giro_disco = fposmod(_giro_disco + VUELTAS_DISCO * TAU * delta * _girando, TAU)
	for rotor in _rotores:
		var pivote: Node3D = rotor["pivote"]
		# El eje va en los ejes del helicóptero (los nodos del archivo pueden
		# venir girados por dentro).
		pivote.global_rotate((_cuerpo.global_basis * (rotor["eje"] as Vector3)).normalized(), rotor["vueltas"] * TAU * delta * _girando)
		for i in (rotor["mallas"] as Array).size():
			var malla: MeshInstance3D = rotor["mallas"][i]
			malla.visible = borroso < 1.0
			# Opacas mientras se ven bien (con sombra); transparentes al fundirse.
			malla.material_override = null if borroso <= 0.0 else rotor["transparentes"][i]
			(rotor["transparentes"][i] as StandardMaterial3D).albedo_color.a = 1.0 - borroso
		var disco: MeshInstance3D = rotor["disco"]
		disco.visible = borroso > 0.0
		var material := disco.material_override as ShaderMaterial
		material.set_shader_parameter("opacidad", borroso)
		material.set_shader_parameter("giro", _giro_disco)


## Las aspas de un rotor, armadas con cajas (el modelo de Tripo trae solo el
## cubo): parten un poco afuera del centro y quedan repartidas parejo, así el
## promedio de los vértices cae en el eje (lo que usa _armar_rotor).
func _aspas_de_codigo(archivo: Node3D, datos: Array) -> Node3D:
	var centro: Vector3 = datos[0]
	var eje: Vector3 = datos[1]
	var radio: float = datos[2]
	var cantidad: int = datos[3]
	var raiz := radio * 0.08
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.13, 0.13, 0.14)
	material.roughness = 0.55
	material.metallic = 0.3
	var caja := BoxMesh.new()
	caja.size = Vector3(radio - raiz, datos[5], datos[4])
	caja.material = material
	var rotor := Node3D.new()
	rotor.name = "aspas"
	archivo.add_child(rotor)
	var base := Basis(Quaternion(Vector3.UP, eje))
	for i in cantidad:
		var aspa := MeshInstance3D.new()
		aspa.mesh = caja
		var giro := base * Basis(Vector3.UP, TAU * i / cantidad)
		aspa.transform = Transform3D(giro, centro + giro * Vector3((radio + raiz) * 0.5, 0.0, 0.0))
		rotor.add_child(aspa)
	return rotor


## Envuelve al rotor en un pivote en su eje real, y le arma el disco
## borroso. El AS350 trae los rotores con el origen en el del modelo, no en
## el eje. El centro de la caja tampoco sirve: el rotor principal tiene 3
## aspas y la caja de 3 aspas no está centrada en el cubo (quedaba 1,23 m
## corrida y el rotor entero daba vueltas alrededor del cuerpo). El promedio
## de los vértices sí cae en el eje, porque las aspas son iguales y están
## repartidas parejo (medido: a menos de 3 mm del cubo).
func _armar_rotor(nodo: Node3D, eje: Vector3, vueltas: float) -> Dictionary:
	var mallas: Array[MeshInstance3D] = []
	mallas.assign(nodo.find_children("*", "MeshInstance3D", true, false))
	var puntos := PackedVector3Array()
	for malla in mallas:
		var a_nodo := nodo.transform * malla.transform
		for surface in malla.mesh.get_surface_count():
			for punto: Vector3 in malla.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				puntos.append(a_nodo * punto)
	var centro := Vector3.ZERO
	for punto in puntos:
		centro += punto
	centro /= puntos.size()
	var padre := nodo.get_parent() as Node3D
	# El eje en los ejes del padre del rotor (el archivo viene girado por
	# dentro), y el radio de las aspas medido sobre ese eje.
	var eje_local := (padre.global_basis.inverse() * _cuerpo.global_basis * eje).normalized()
	var radio := 0.0
	for punto in puntos:
		var lejos := punto - centro
		radio = maxf(radio, (lejos - eje_local * lejos.dot(eje_local)).length())
	var pivote := Node3D.new()
	pivote.name = String(nodo.name) + "_pivote"
	pivote.position = centro
	padre.add_child(pivote)
	padre.remove_child(nodo)
	nodo.position -= centro
	pivote.add_child(nodo)
	var transparentes: Array[StandardMaterial3D] = []
	for malla in mallas:
		var material := (malla.get_active_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		transparentes.append(material)
	# El disco no gira con las aspas: el dibujo de las estelas avanza en el
	# shader, más lento (VUELTAS_DISCO).
	var disco := MeshInstance3D.new()
	disco.name = String(nodo.name) + "_disco"
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * radio * 2.0
	disco.mesh = plano
	disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material_disco := ShaderMaterial.new()
	material_disco.shader = SHADER_DISCO
	material_disco.set_shader_parameter("aspas", _contar_aspas(puntos, centro, eje_local, radio))
	disco.material_override = material_disco
	disco.position = centro
	disco.basis = Basis(Quaternion(Vector3.UP, eje_local))
	disco.visible = false
	padre.add_child(disco)
	return {"pivote": pivote, "eje": eje, "vueltas": vueltas, "mallas": mallas, "transparentes": transparentes, "disco": disco}


## Cuántas aspas tiene el rotor: los grupos de puntas (vértices lejos del eje)
## separados por ángulo.
func _contar_aspas(puntos: PackedVector3Array, centro: Vector3, eje: Vector3, radio: float) -> int:
	var lado := eje.cross(Vector3.FORWARD if absf(eje.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var otro := eje.cross(lado)
	var angulos: Array[float] = []
	for punto in puntos:
		var lejos := punto - centro
		lejos -= eje * lejos.dot(eje)
		if lejos.length() > radio * 0.9:
			angulos.append(atan2(lejos.dot(otro), lejos.dot(lado)))
	angulos.sort()
	var aspas := 1
	for i in range(1, angulos.size()):
		if angulos[i] - angulos[i - 1] > 0.5:
			aspas += 1
	if angulos.size() > 1 and angulos[0] + TAU - angulos[-1] <= 0.5:
		aspas -= 1
	return maxi(aspas, 2)


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable or not aterrizado:
		return
	if jugador.tiene_oro:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()
