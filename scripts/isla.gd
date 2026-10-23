extends Node3D
## Nivel 1: arma la isla, ubica animales y objetos, y maneja cómo se gana y se pierde.
## Todo se genera por código con una semilla fija: la isla es siempre igual.

const RADIO_ISLA := 70.0
## Desde acá empieza la playa (sin árboles).
const RADIO_SELVA := 64.0
const LIMITE_JUGADOR := 68.5
const INICIO := Vector3(0.0, 0.0, 58.0)
## Donde termina el sendero y empieza el claro del gorila.
const FIN_SENDERO_Z := -30.0
const CENTRO_ZONA_GORILA := Vector3(0.0, 0.0, -46.0)
const RADIO_ZONA_GORILA := 17.0
const POSICION_BARCO := Vector3(0.0, 0.0, -73.0)
const ANCHO_SENDERO := 3.0

## Grupos de animales a lo largo del sendero, de más fácil a más difícil.
const MANADAS := [
	["serpiente"],
	["serpiente", "serpiente"],
	["pantera"],
	["serpiente", "cocodrilo"],
	["pantera", "serpiente"],
	["cocodrilo", "cocodrilo"],
	["pantera", "pantera"],
	["cocodrilo", "serpiente", "serpiente"],
	["pantera", "cocodrilo", "serpiente"],
]
const PILAS_DE_BALAS := 14
const BALAS_SUELTAS := 8
const BALAS_ZONA_INICIALES := 8
const BALAS_ZONA_MINIMO := 8
const CORAZONES_ZONA_INICIALES := 2
const ESPERA_REPONER_BALAS := 5.0
const BALAS_POR_REPOSICION := 3
const ESPERA_REPONER_CORAZON := 15.0

## Plantas decorativas: cuántas, a qué distancia mínima del sendero y de qué tamaño.
const PLANTAS := [
	{"planta": "helecho", "cantidad": 1400, "lejos_sendero": 1.8, "escala": Vector2(2.0, 3.5), "sombras": false},
	{"planta": "calathea", "cantidad": 500, "lejos_sendero": 2.0, "escala": Vector2(2.5, 4.0), "sombras": false},
	{"planta": "anturio", "cantidad": 400, "lejos_sendero": 2.5, "escala": Vector2(2.0, 3.0), "sombras": false},
	{"planta": "pachira", "cantidad": 140, "lejos_sendero": 3.5, "escala": Vector2(2.0, 3.0), "sombras": true},
	{"planta": "rocas", "cantidad": 40, "lejos_sendero": 3.0, "escala": Vector2(0.4, 0.9), "sombras": true},
	{"planta": "oreja_elefante", "cantidad": 260, "lejos_sendero": 2.5, "escala": Vector2(0.8, 1.3), "sombras": true},
	{"planta": "filodendro", "cantidad": 300, "lejos_sendero": 2.0, "escala": Vector2(0.8, 1.2), "sombras": false},
	{"planta": "helecho_tropical", "cantidad": 400, "lejos_sendero": 1.8, "escala": Vector2(0.9, 1.4), "sombras": false},
	{"planta": "nido_de_ave", "cantidad": 150, "lejos_sendero": 2.5, "escala": Vector2(0.7, 1.0), "sombras": false},
]

@export var cantidad_arboles := 380
@export var semilla := 7

var _azar := RandomNumberGenerator.new()
## Azar aparte para lo que es solo de adorno (qué árbol, su tamaño, las plantas):
## así cambiar el arte no mueve dónde aparecen balas, corazones y animales.
var _adornos := RandomNumberGenerator.new()
var _sendero: PackedVector3Array = []
var _ocupados: PackedVector3Array = []
## Dónde quedaron balas y corazones, para no taparlos con plantas.
var _objetos: PackedVector3Array = []
var _gorila: Gorila
var _pelea_activa := false
var _espera_balas := 0.0
var _espera_corazon := 0.0
var _luciernagas: CPUParticles3D

@onready var _jugador: Jugador = $Jugador
@onready var _camara: CamaraSeguimiento = $Camara
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_azar.seed = semilla
	_adornos.seed = semilla + 1000
	_crear_ambiente()
	_crear_suelo()
	_crear_sendero()
	_crear_zona_gorila()
	_crear_animales()
	_crear_balas()
	_crear_selva()
	_crear_luciernagas()

	_jugador.global_position = INICIO + Vector3.UP * 0.5
	_jugador.limite_radio = LIMITE_JUGADOR
	_jugador.murio.connect(_al_morir_jugador)
	_hud.conectar(_jugador)
	_hud.jugar_de_nuevo.connect(Partida.ir_a.bind(Partida.ESCENA_ISLA))
	_hud.ir_al_menu.connect(Partida.ir_a.bind(Partida.ESCENA_MENU))
	Sonido.musica("selva")
	Sonido.ambiente("selva")


func _physics_process(delta: float) -> void:
	_luciernagas.global_position = _jugador.global_position
	if _gorila == null or not _gorila.esta_vivo():
		return
	var distancia := (_jugador.global_position - CENTRO_ZONA_GORILA) * Vector3(1, 0, 1)
	if not _pelea_activa and distancia.length() < RADIO_ZONA_GORILA:
		_gorila.despertar()
	if _pelea_activa:
		_reponer_objetos_de_la_zona(delta)


# --- Pelea final y final del juego ------------------------------------------


func _al_despertar_gorila() -> void:
	_pelea_activa = true
	Sonido.musica("gorila")
	_hud.mostrar_gorila(true)
	_hud.actualizar_gorila(_gorila.vida, _gorila.vida_max)
	_hud.mostrar_aviso("¡El gorila gigante! Agachate (C o Enter) para esquivar los cocos", 5.0)


## Para que nunca falten balas: con 15 como máximo no alcanza para los 20 tiros.
func _reponer_objetos_de_la_zona(delta: float) -> void:
	_espera_balas -= delta
	_espera_corazon -= delta
	if _espera_balas <= 0.0:
		_espera_balas = ESPERA_REPONER_BALAS
		if get_tree().get_nodes_in_group("balas_zona").size() < BALAS_ZONA_MINIMO:
			for i in BALAS_POR_REPOSICION:
				_objeto_en_zona(Recolectable.Tipo.BALA)
	if _espera_corazon <= 0.0:
		_espera_corazon = ESPERA_REPONER_CORAZON
		if get_tree().get_nodes_in_group("corazones_zona").is_empty():
			_objeto_en_zona(Recolectable.Tipo.CORAZON)


func _al_morir_gorila(_enemigo: Enemigo) -> void:
	_pelea_activa = false
	Sonido.musica("selva")
	_hud.mostrar_gorila(false)
	_hud.mostrar_aviso("¡Venciste al gorila! Agarrá el tesoro", 5.0)
	var cofre := Cofre.new()
	cofre.abierto.connect(_hud.mostrar_aviso.bind("¡Tenés el oro! Corré al barco, al norte", 5.0))
	add_child(cofre)
	cofre.global_position = CENTRO_ZONA_GORILA + Vector3(0.0, 0.0, -5.0)
	var barco := Barco.new()
	# Diferido: subir al barco cambia la física y no se puede durante una colisión.
	barco.abordado.connect(_victoria.bind(barco), CONNECT_DEFERRED)
	barco.falta_oro.connect(_hud.mostrar_aviso.bind("Primero agarrá el oro del cofre", 3.0))
	add_child(barco)
	barco.global_position = POSICION_BARCO


func _victoria(jugador: Jugador, barco: Barco) -> void:
	jugador.subir_al_barco(barco.asiento)
	_camara.seguir_posicion = false
	_camara.objetivo = barco
	Sonido.parar_musica()
	Sonido.efecto("victoria")
	var tween := create_tween()
	var destino := barco.global_position + Vector3(0.0, 0.0, -45.0)
	tween.tween_property(barco, "global_position", destino, 7.0).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_hud.mostrar_victoria)


func _al_morir_jugador() -> void:
	await get_tree().create_timer(1.5).timeout
	Sonido.parar_musica()
	Sonido.efecto("derrota")
	_hud.mostrar_derrota()


# --- Armado de la isla ------------------------------------------------------


func _crear_ambiente() -> void:
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.02, 0.03, 0.04)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.25, 0.35, 0.3)
	ambiente.ambient_light_energy = 0.45
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.glow_enabled = true
	ambiente.fog_enabled = true
	ambiente.fog_light_color = Color(0.08, 0.12, 0.1)
	ambiente.fog_density = 0.022
	# Niebla volumétrica: las antorchas y la luna "se ven" en el aire.
	ambiente.volumetric_fog_enabled = true
	ambiente.volumetric_fog_density = 0.012
	ambiente.volumetric_fog_albedo = Color(0.5, 0.6, 0.55)
	ambiente.volumetric_fog_length = 40.0
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	add_child(mundo)

	var luna := DirectionalLight3D.new()
	luna.light_color = Color(0.6, 0.7, 0.9)
	luna.light_energy = 0.35
	luna.shadow_enabled = true
	luna.rotation_degrees = Vector3(-55.0, 30.0, 0.0)
	add_child(luna)


func _crear_suelo() -> void:
	var forma := CylinderShape3D.new()
	forma.radius = RADIO_ISLA
	forma.height = 1.0
	var suelo := StaticBody3D.new()
	suelo.name = "Suelo"
	suelo.position.y = -0.5
	var colision := CollisionShape3D.new()
	colision.shape = forma
	suelo.add_child(colision)
	var arena := _disco(RADIO_ISLA, 1.0, Color.WHITE)
	arena.material_override = Fabrica.material_textura("arena", 0.5, Color(1.0, 0.9, 0.72))
	suelo.add_child(arena)
	add_child(suelo)
	# Selva (hojarasca) sobre la arena.
	var selva := _disco(RADIO_SELVA, 0.02, Color.WHITE, 0.0)
	selva.material_override = Fabrica.material_textura("hojarasca", 0.3, Color(0.75, 0.8, 0.7))
	add_child(selva)
	var agua := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * RADIO_ISLA * 8.0
	agua.mesh = plano
	agua.position.y = -0.3
	agua.material_override = _material_agua()
	add_child(agua)


func _material_agua() -> ShaderMaterial:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.02
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	var relieve := NoiseTexture2D.new()
	relieve.noise = ruido
	relieve.seamless = true
	relieve.as_normal_map = true
	relieve.bump_strength = 6.0
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/agua.gdshader")
	mat.set_shader_parameter("radio_isla", RADIO_ISLA)
	mat.set_shader_parameter("ruido", textura)
	mat.set_shader_parameter("ruido_relieve", relieve)
	return mat


func _crear_sendero() -> void:
	var z := INICIO.z
	while z >= FIN_SENDERO_Z:
		_sendero.append(Vector3(9.0 * sin((INICIO.z - z) * 0.06), 0.0, z))
		z -= 2.0
	var barro := Fabrica.material_textura("barro", 0.35)
	for i in _sendero.size() - 1:
		var a := _sendero[i]
		var b := _sendero[i + 1]
		var tramo := Fabrica.caja(Vector3(ANCHO_SENDERO, 0.02, a.distance_to(b) + 0.6), Color.WHITE)
		tramo.material_override = barro
		add_child(tramo)
		tramo.global_position = (a + b) / 2.0 + Vector3.UP * 0.03
		tramo.rotation.y = Fabrica.angulo_hacia(b - a)


func _crear_zona_gorila() -> void:
	var claro := _disco(RADIO_ZONA_GORILA + 1.0, 0.02, Color.WHITE, 0.04, CENTRO_ZONA_GORILA)
	claro.material_override = Fabrica.material_textura("barro", 0.3, Color(0.8, 0.75, 0.7))
	add_child(claro)
	# Antorchas alrededor del claro: se ven de lejos y marcan a dónde ir.
	for i in 10:
		var angulo := TAU * i / 10.0
		var punto := CENTRO_ZONA_GORILA + Vector3(cos(angulo), 0.0, sin(angulo)) * RADIO_ZONA_GORILA
		add_child(_antorcha(punto))
		_ocupados.append(punto)
	_gorila = Gorila.new()
	_gorila.objetivo = _jugador
	_gorila.centro_zona = CENTRO_ZONA_GORILA
	_gorila.radio_zona = RADIO_ZONA_GORILA
	add_child(_gorila)
	_gorila.global_position = CENTRO_ZONA_GORILA + Vector3.UP * 0.1
	_gorila.desperto.connect(_al_despertar_gorila)
	_gorila.vida_cambiada.connect(_hud.actualizar_gorila)
	_gorila.murio.connect(_al_morir_gorila)
	for i in BALAS_ZONA_INICIALES:
		_objeto_en_zona(Recolectable.Tipo.BALA)
	for i in CORAZONES_ZONA_INICIALES:
		_objeto_en_zona(Recolectable.Tipo.CORAZON)


func _objeto_en_zona(tipo: Recolectable.Tipo) -> void:
	var angulo := _azar.randf() * TAU
	var distancia := _azar.randf_range(5.0, RADIO_ZONA_GORILA - 2.0)
	var punto := CENTRO_ZONA_GORILA + Vector3(cos(angulo), 0.0, sin(angulo)) * distancia
	var objeto := _recolectable(tipo, punto)
	objeto.add_to_group("balas_zona" if tipo == Recolectable.Tipo.BALA else "corazones_zona")


func _crear_animales() -> void:
	for i in MANADAS.size():
		var especies: Array = MANADAS[i]
		var avance := 0.12 + 0.8 * i / float(MANADAS.size() - 1)
		var indice := int(avance * (_sendero.size() - 1))
		var lado := 1.0 if i % 2 == 0 else -1.0
		var punto := _sendero[indice] + _perpendicular(indice) * lado * _azar.randf_range(6.0, 9.0)
		var manada: Array[Animal] = []
		for especie in especies:
			var animal := Animal.new()
			animal.especie = especie
			animal.objetivo = _jugador
			animal.limite_radio = LIMITE_JUGADOR
			add_child(animal)
			var lugar := (
				punto + Vector3(_azar.randf_range(-2.0, 2.0), 0.1, _azar.randf_range(-2.0, 2.0))
			)
			animal.global_position = lugar
			animal.rotation.y = _azar.randf() * TAU
			_ocupados.append(lugar)
			manada.append(animal)
		for animal in manada:
			animal.manada = manada


func _crear_balas() -> void:
	for i in PILAS_DE_BALAS:
		var indice := int((i + 0.5) / PILAS_DE_BALAS * (_sendero.size() - 1))
		var lado := 1.0 if _azar.randf() < 0.5 else -1.0
		var base := _sendero[indice] + _perpendicular(indice) * lado * _azar.randf_range(0.5, 3.0)
		for j in _azar.randi_range(2, 3):
			var punto := (
				base + Vector3(_azar.randf_range(-0.8, 0.8), 0.0, _azar.randf_range(-0.8, 0.8))
			)
			_recolectable(Recolectable.Tipo.BALA, punto)
	var colocadas := 0
	while colocadas < BALAS_SUELTAS:
		var punto := _punto_al_azar(RADIO_SELVA - 4.0)
		if _distancia_al_sendero(punto) < 6.0 or _en_zona_gorila(punto, 4.0):
			continue
		_recolectable(Recolectable.Tipo.BALA, punto)
		colocadas += 1


func _crear_selva() -> void:
	var arboles := Node3D.new()
	arboles.name = "Arboles"
	add_child(arboles)
	var colocados := 0
	var intentos := 0
	while colocados < cantidad_arboles and intentos < cantidad_arboles * 20:
		intentos += 1
		var punto := _punto_al_azar(RADIO_SELVA - 1.0)
		if not _lugar_libre_para_arbol(punto):
			continue
		arboles.add_child(_arbol(punto))
		_ocupados.append(punto)
		colocados += 1
	_crear_plantas()


## Plantas de verdad (solo decorativas, no chocan). Las bajas pueden estar
## cerca del sendero; las altas y las rocas, más lejos para no tapar.
func _crear_plantas() -> void:
	var plantas := Node3D.new()
	plantas.name = "Plantas"
	add_child(plantas)
	for datos in PLANTAS:
		var lugares: Array[Transform3D] = []
		var intentos := 0
		while lugares.size() < datos["cantidad"] and intentos < datos["cantidad"] * 10:
			intentos += 1
			var punto := _punto_al_azar(RADIO_SELVA - 0.5, _adornos)
			if not _lugar_libre_para_planta(punto, datos["lejos_sendero"]):
				continue
			var escala := _adornos.randf_range(datos["escala"].x, datos["escala"].y)
			var base := Basis(Vector3.UP, _adornos.randf() * TAU).scaled(Vector3.ONE * escala)
			lugares.append(Transform3D(base, punto))
		Vegetacion.sembrar(plantas, datos["planta"], lugares, _adornos, datos["sombras"])


func _lugar_libre_para_planta(punto: Vector3, lejos_sendero: float) -> bool:
	if _distancia_al_sendero(punto) < lejos_sendero or _en_zona_gorila(punto, 1.0):
		return false
	if punto.distance_to(INICIO) < 3.0:
		return false
	for lugar in _objetos:
		if punto.distance_to(lugar) < 1.2:
			return false
	return true


func _lugar_libre_para_arbol(punto: Vector3) -> bool:
	if _distancia_al_sendero(punto) < ANCHO_SENDERO:
		return false
	if _en_zona_gorila(punto, 2.0) or punto.distance_to(INICIO) < 6.0:
		return false
	for ocupado in _ocupados:
		if punto.distance_to(ocupado) < 2.2:
			return false
	return true


## Árbol: tronco (choca), modelo 3D y copa (no choca, pero la cámara la
## detecta para aclarar el árbol si tapa al jugador).
func _arbol(punto: Vector3) -> StaticBody3D:
	var nombre := _especie_de_arbol(punto)
	var malla := Vegetacion.arbol(nombre)
	var rango: Vector2 = Vegetacion.ARBOLES[nombre]["alto"]
	var alto := _adornos.randf_range(rango.x, rango.y)
	var escala := alto / malla.get_aabb().size.y
	var tronco := StaticBody3D.new()
	tronco.collision_layer = Reglas.CAPA_MUNDO
	tronco.position = punto
	var forma := CylinderShape3D.new()
	forma.radius = 0.35
	forma.height = 3.0
	var colision := CollisionShape3D.new()
	colision.shape = forma
	colision.position.y = 1.5
	tronco.add_child(colision)

	var modelo := MeshInstance3D.new()
	modelo.mesh = malla
	modelo.scale = Vector3.ONE * escala
	modelo.rotation.y = _adornos.randf() * TAU
	tronco.add_child(modelo)

	var ancho := maxf(malla.get_aabb().size.x, malla.get_aabb().size.z) * escala
	var copa := StaticBody3D.new()
	copa.collision_layer = Reglas.CAPA_FOLLAJE
	copa.collision_mask = 0
	copa.position.y = alto * 0.7
	copa.add_child(Fabrica.colision_esfera(clampf(ancho * 0.35, 1.2, 3.0)))
	tronco.add_child(copa)

	tronco.set_meta("visuales", [modelo])
	tronco.set_meta("arbol", tronco)
	copa.set_meta("arbol", tronco)
	return tronco


## Cerca de la playa, palmeras; adentro, árboles de selva, palmeras, bananos y bambú.
func _especie_de_arbol(punto: Vector3) -> String:
	if punto.length() > RADIO_SELVA - 7.0:
		return ["palmera_playa", "palmera_1", "palmera_2", "palmera_3"][_adornos.randi() % 4]
	var tirada := _adornos.randf()
	if tirada < 0.45:
		return ["ceiba", "cecropia", "copal"][_adornos.randi() % 3]
	if tirada < 0.72:
		return ["palmera_1", "palmera_2", "palmera_3", "palmera_reina"][_adornos.randi() % 4]
	if tirada < 0.9:
		return ["banano_1", "banano_2"][_adornos.randi() % 2]
	return "bambu"


## Luciérnagas que acompañan al jugador (las partículas quedan en el mundo).
func _crear_luciernagas() -> void:
	_luciernagas = CPUParticles3D.new()
	_luciernagas.amount = 90
	_luciernagas.lifetime = 6.0
	_luciernagas.local_coords = false
	_luciernagas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_luciernagas.emission_box_extents = Vector3(16.0, 1.5, 16.0)
	_luciernagas.position = Vector3.UP * 1.5
	_luciernagas.gravity = Vector3.ZERO
	_luciernagas.direction = Vector3.UP
	_luciernagas.spread = 180.0
	_luciernagas.initial_velocity_min = 0.1
	_luciernagas.initial_velocity_max = 0.4
	var malla := SphereMesh.new()
	malla.radius = 0.03
	malla.height = 0.06
	malla.material = Fabrica.material(Color(0.8, 1.0, 0.4), 6.0)
	_luciernagas.mesh = malla
	var parpadeo := Curve.new()
	parpadeo.add_point(Vector2(0.0, 0.0))
	parpadeo.add_point(Vector2(0.2, 1.0))
	parpadeo.add_point(Vector2(0.5, 0.3))
	parpadeo.add_point(Vector2(0.8, 1.0))
	parpadeo.add_point(Vector2(1.0, 0.0))
	_luciernagas.scale_amount_curve = parpadeo
	add_child(_luciernagas)


func _antorcha(punto: Vector3) -> Node3D:
	var antorcha := Node3D.new()
	antorcha.position = punto
	antorcha.add_child(Fabrica.cilindro(0.08, 1.6, Color(0.2, 0.12, 0.05), Vector3.UP * 0.8))
	antorcha.add_child(Fabrica.esfera(0.18, Color(1.0, 0.55, 0.15), Vector3.UP * 1.7, 6.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.55, 0.2)
	luz.light_energy = 2.0
	luz.omni_range = 7.0
	luz.position = Vector3.UP * 1.9
	antorcha.add_child(luz)
	return antorcha


func _recolectable(tipo: Recolectable.Tipo, punto: Vector3) -> Recolectable:
	var objeto := Recolectable.new()
	objeto.tipo = tipo
	add_child(objeto)
	objeto.global_position = punto
	_ocupados.append(punto)
	_objetos.append(punto)
	return objeto


func _disco(
	radio: float, alto: float, color: Color, y := 0.0, centro := Vector3.ZERO
) -> MeshInstance3D:
	var disco := Fabrica.cilindro(radio, alto, color, centro + Vector3.UP * y)
	return disco


# --- Geometría --------------------------------------------------------------


func _punto_al_azar(radio: float, azar := _azar) -> Vector3:
	var angulo := azar.randf() * TAU
	var distancia := sqrt(azar.randf()) * radio
	return Vector3(cos(angulo), 0.0, sin(angulo)) * distancia


func _perpendicular(indice: int) -> Vector3:
	var siguiente := mini(indice + 1, _sendero.size() - 1)
	var anterior := maxi(siguiente - 1, 0)
	var direccion := (_sendero[siguiente] - _sendero[anterior]).normalized()
	return Vector3(-direccion.z, 0.0, direccion.x)


func _distancia_al_sendero(punto: Vector3) -> float:
	var minima := INF
	for i in _sendero.size() - 1:
		var cercano := Geometry3D.get_closest_point_to_segment(punto, _sendero[i], _sendero[i + 1])
		minima = minf(minima, punto.distance_to(cercano))
	return minima


func _en_zona_gorila(punto: Vector3, margen: float) -> bool:
	return punto.distance_to(CENTRO_ZONA_GORILA) < RADIO_ZONA_GORILA + margen
