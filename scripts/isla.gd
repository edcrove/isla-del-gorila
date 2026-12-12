extends Node3D
## Nivel 1: arma la isla, ubica animales y objetos, y maneja cómo se gana y se pierde.
## Todo se genera por código con una semilla fija: la isla es siempre igual.

const RADIO_ISLA := 90.0
## Desde acá empieza la playa (sin árboles).
const RADIO_SELVA := 84.0
const LIMITE_JUGADOR := 88.5
const INICIO := Vector3(0.0, 0.0, 78.0)
## Donde termina el sendero y empieza el claro del gorila.
const FIN_SENDERO_Z := -46.0
const CENTRO_ZONA_GORILA := Vector3(0.0, 0.0, -62.0)
const RADIO_ZONA_GORILA := 17.0
const POSICION_BARCO := Vector3(0.0, 0.0, -93.0)
const ANCHO_SENDERO := 3.0
## El río cruza donde el sendero va derecho (en una cresta de su curva).
const Z_RIO := -0.5
## Ruinas escondidas al oeste del sendero, con un caminito hasta ellas.
const POSICION_RUINAS := Vector3(-22.0, 0.0, 30.0)
const ANCHO_CAMINO_RUINAS := 2.2

## Animales a lo largo del sendero, de más fácil a más difícil. Cada animal
## queda solo, en su propio lugar (los grupos solo marcan el orden).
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
	["serpiente", "pantera", "serpiente"],
]
## Cocodrilos en la orilla antes del puente y panteras cuidando las ruinas,
## separados entre sí.
const MANADA_RIO := ["cocodrilo", "cocodrilo"]
const MANADA_RUINAS := ["pantera", "pantera"]
const BALAS_PREMIO_RUINAS := 6
const PILAS_DE_BALAS := 19
const BALAS_SUELTAS := 11
const BALAS_ZONA_INICIALES := 8
const BALAS_ZONA_MINIMO := 8
const CORAZONES_ZONA_INICIALES := 2
const ESPERA_REPONER_BALAS := 5.0
const BALAS_POR_REPOSICION := 3
const ESPERA_REPONER_CORAZON := 15.0
## Los corazones del sendero (cuántos: ver Ajustes) se reparten parejo entre
## el inicio y el claro del gorila (sin azar: así no cambia dónde queda lo demás).
## Ningún animal arranca más cerca que esto del punto de partida: ven al
## jugador a 13 m, y con uno a 10 m lo mataban parado antes de tocar una tecla.
const DISTANCIA_INICIO_SEGURO := 20.0
## Más lejos que esto de la cámara los árboles no se dibujan: la niebla ya los
## tapa. (Sin tope se dibujaban los 668 siempre que entraran en cuadro.)
const DISTANCIA_ARBOLES := 70.0
## Lo que aparece al morir el gorila. Se cargan de fondo cuando empieza la
## pelea: cargados en el momento, el juego se trababa justo al vencerlo.
const MODELOS_DEL_FINAL := [Barco.MODELO, Cofre.MODELO]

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

## La isla es más grande que la primera versión: más plantas, misma densidad.
const FACTOR_PLANTAS := 1.65
const PALMERAS_PLAYA := 18
const BOTES_ROTOS := 3
const COCOS_PLAYA := 30

@export var cantidad_arboles := 650
@export var semilla := 7

var _azar := RandomNumberGenerator.new()
## Azar aparte para lo que es solo de adorno (qué árbol, su tamaño, las plantas):
## así cambiar el arte no mueve dónde aparecen balas, corazones y animales.
var _adornos := RandomNumberGenerator.new()
## Azar aparte para las balas y corazones del claro del gorila: la pelea final
## no cambia si se toca algo en el resto de la isla.
var _azar_zona := RandomNumberGenerator.new()
var _sendero: PackedVector3Array = []
var _ocupados: PackedVector3Array = []
## Dónde quedaron balas y corazones, para no taparlos con plantas.
var _objetos: PackedVector3Array = []
var _gorila: Gorila
var _pelea_activa := false
var _espera_balas := 0.0
var _espera_corazon := 0.0
var _luciernagas: CPUParticles3D
var _rio: Rio
var _ruinas: Ruinas
var _camino_ruinas: Array[Vector3] = []
var _material_suelo: ShaderMaterial

@onready var _jugador: Jugador = $Jugador
@onready var _camara: CamaraSeguimiento = $Camara
@onready var _hud: Hud = $Hud


## Si ya se guardó el punto de control de la zona del jefe (ver Partida).
var _punto_de_control := false

func _ready() -> void:
	_azar.seed = semilla
	_adornos.seed = semilla + 1000
	_azar_zona.seed = semilla + 2000
	_crear_ambiente()
	ModeloHumano.luces_de_juego(_camara)
	_crear_suelo()
	_crear_sendero()
	_crear_rio()
	_crear_ruinas()
	_crear_zona_gorila()
	Animal.a_la_vez = Ajustes.numero("atacan_a_la_vez")
	_crear_animales(Ajustes.animales())
	_crear_balas()
	_crear_corazones()
	_crear_selva()
	_crear_playa()
	_crear_luciernagas()
	_crear_bancos_de_niebla()

	_jugador.get_node("Linterna").add_to_group("linterna")
	_crear_piedras_del_sendero()
	Calidad.aplicar(get_tree())
	_jugador.global_position = INICIO + Vector3.UP * 0.5
	# Hacia donde arranca el sendero (que sale torcido): con FORWARD el corazón
	# quedaba entre las plantas, afuera del camino.
	Recolectable.dejar_al_empezar(self, INICIO, Vector3(_x_sendero(INICIO.z - 3.0) - _x_sendero(INICIO.z), 0.0, -3.0))
	# Punto de control: murió con el gorila; arranca en la entrada de su zona
	# con lo que traía al entrar. Si no, una isla nueva (y se olvida un punto
	# de control viejo de la isla).
	if Partida.arranca_en_el_jefe("isla"):
		# En el final del sendero, afuera del claro (antes quedaba 8 m al
		# costado y ya adentro: el gorila se despertaba enseguida).
		var z_entrada := CENTRO_ZONA_GORILA.z + RADIO_ZONA_GORILA + 1.5
		var entrada := Vector3(_x_sendero(z_entrada), 0.0, z_entrada)
		_jugador.global_position = entrada + Vector3.UP * 0.5
		_jugador.rotation.y = Fabrica.angulo_hacia(CENTRO_ZONA_GORILA - entrada)
		_jugador.puntos = Partida.equipaje.get("puntos", 0)
		_jugador.corazones = Partida.equipaje.get("corazones", Reglas.CORAZONES_MAX)
		_jugador.balas = Partida.equipaje.get("balas", Reglas.BALAS_INICIALES)
		_jugador.estado_cambiado.emit()
	else:
		Partida.olvidar_guardado_de("isla")
	_jugador.limite_radio = LIMITE_JUGADOR
	_jugador.murio.connect(_al_morir_jugador)
	_jugador.agua = _agua_en
	_hud.conectar(_jugador)
	_hud.apuntar_a(_gorila)
	_hud.jugar_de_nuevo.connect(Partida.reintentar.bind("isla"))
	_hud.ir_al_menu.connect(Partida.ir_a.bind(Partida.ESCENA_MENU))
	_camara.colocar()
	Sonido.musica("selva")
	Sonido.ambiente("selva")


func _physics_process(delta: float) -> void:
	_luciernagas.global_position = _jugador.global_position
	if _gorila == null or not _gorila.esta_vivo():
		return
	var distancia := (_jugador.global_position - CENTRO_ZONA_GORILA) * Vector3(1, 0, 1)
	if _jugador.vivo and not _pelea_activa and distancia.length() < RADIO_ZONA_GORILA:
		_gorila.despertar()
	if _pelea_activa:
		_reponer_objetos_de_la_zona(delta)


# --- Pelea final y final del juego ------------------------------------------


func _al_despertar_gorila() -> void:
	_pelea_activa = true
	if not _punto_de_control:
		_punto_de_control = true
		Partida.punto_de_control("isla", _jugador.puntos, _jugador.corazones, _jugador.balas)
	for ruta: String in MODELOS_DEL_FINAL:
		ResourceLoader.load_threaded_request(ruta)
	Sonido.musica("gorila")
	_hud.mostrar_gorila(true)
	_hud.actualizar_gorila(_gorila.vida, _gorila.vida_max)
	_hud.mostrar_aviso("¡El gorila gigante! Agachate (%s) para esquivar los cocos" % Controles.nombre("agacharse"), 5.0)


## El jugador se fue lejos: se corta la pelea hasta que vuelva.
func _al_dormirse_gorila() -> void:
	_pelea_activa = false
	Sonido.musica("selva")
	_hud.mostrar_gorila(false)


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
	_jugador.sumar_puntos(Reglas.PUNTOS["gorila"])
	_hud.mostrar_puntos_ganados(Reglas.PUNTOS["gorila"])
	Sonido.musica("selva")
	_hud.mostrar_gorila(false)
	_hud.mostrar_aviso("¡Venciste al gorila! Agarrá el tesoro", 5.0)
	var cofre := Cofre.new()
	cofre.abierto.connect(_hud.mostrar_aviso.bind("¡Tenés el oro! Corré al barco, al norte", 5.0))
	add_child(cofre)
	cofre.global_position = _lugar_del_cofre()
	var barco := Barco.new()
	# Diferido: subir al barco cambia la física y no se puede durante una colisión.
	barco.abordado.connect(_victoria.bind(barco), CONNECT_DEFERRED)
	barco.falta_oro.connect(_hud.mostrar_aviso.bind("Primero agarrá el oro del cofre", 3.0))
	add_child(barco)
	barco.global_position = POSICION_BARCO
	_hud.apuntar_a(cofre)
	cofre.abierto.connect(_hud.apuntar_a.bind(barco))


## 5 m al norte del centro del claro, salvo que el jugador esté parado ahí: el
## cofre es sólido y lo dejaba encajado adentro. Entonces, del otro lado.
func _lugar_del_cofre() -> Vector3:
	var lugar := CENTRO_ZONA_GORILA + Vector3(0.0, 0.0, -5.0)
	if ((_jugador.global_position - lugar) * Vector3(1, 0, 1)).length() < 2.0:
		lugar = CENTRO_ZONA_GORILA + Vector3(0.0, 0.0, 5.0)
	return lugar


func _victoria(jugador: Jugador, barco: Barco) -> void:
	# La llamada es diferida: entre medio pudo morir o ya haber subido.
	if not jugador.vivo or not jugador.controlable:
		return
	jugador.subir_al_barco(barco.asiento)
	_hud.ocultar_para_el_final()
	_camara.seguir_posicion = false
	_camara.objetivo = barco
	Sonido.parar_musica()
	Sonido.efecto("victoria")
	barco.zarpar(7.0).tween_callback(_pasar_a_la_montana)


## Con el oro a bordo, el barco lleva a la montaña (nivel 2). Los puntos, los
## corazones y las balas viajan con el jugador; el récord se anota al terminar
## la montaña (o al morir).
func _pasar_a_la_montana() -> void:
	Partida.llegar_a_la_montana(_jugador.puntos, _jugador.corazones, _jugador.balas)


func _al_morir_jugador() -> void:
	await get_tree().create_timer(1.5).timeout
	Sonido.parar_musica()
	Sonido.efecto("derrota")
	_terminar_partida(false)


func _al_vencer_animal(enemigo: Enemigo) -> void:
	var puntos: int = Reglas.PUNTOS[(enemigo as Animal).especie]
	_jugador.sumar_puntos(puntos)
	_hud.mostrar_puntos_ganados(puntos)


## Guarda el puntaje en los récords y muestra el cartel final.
func _terminar_partida(gano: bool) -> void:
	var puesto := Records.agregar(Partida.nombre, _jugador.puntos, gano)
	_hud.mostrar_final(gano, _jugador.puntos, puesto)


# --- Armado de la isla ------------------------------------------------------


func _crear_ambiente() -> void:
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.01, 0.02, 0.04)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# Luz de fondo baja y azulada, y la luna más fuerte: más contraste entre
	# lo que la luna alumbra y las sombras. (Con el fondo en 0,45 y la luna en
	# 0,35 todo quedaba parejo, como con un velo gris verdoso.)
	ambiente.ambient_light_color = Color(0.2, 0.3, 0.4)
	# (Con 0,24 los negros se empastaban y se perdían el camino y los animales.)
	ambiente.ambient_light_energy = 0.33
	ambiente.tonemap_exposure = 1.15
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.adjustment_enabled = true
	ambiente.adjustment_contrast = 1.06
	ambiente.adjustment_saturation = 0.92
	ambiente.glow_enabled = true
	ambiente.fog_enabled = true
	# Azul oscuro: más clara o más gris lavaba el fondo con un velo lechoso.
	ambiente.fog_light_color = Color(0.025, 0.045, 0.085)
	ambiente.fog_density = 0.024
	# Niebla volumétrica: las antorchas y la luna "se ven" en el aire. Fina en
	# general; los bancos de niebla del sendero y del río la espesan por zonas.
	ambiente.volumetric_fog_enabled = true
	ambiente.volumetric_fog_density = 0.009
	ambiente.volumetric_fog_albedo = Color(0.25, 0.35, 0.6)
	ambiente.volumetric_fog_anisotropy = 0.55
	ambiente.volumetric_fog_length = 40.0
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	mundo.add_to_group("ambiente")
	add_child(mundo)

	var luna := DirectionalLight3D.new()
	luna.light_color = Color(0.55, 0.68, 1.0)
	luna.light_energy = 0.7
	luna.light_volumetric_fog_energy = 0.5
	luna.shadow_enabled = true
	# La cámara sigue de cerca al jugador: con menos distancia, las sombras de
	# alrededor salen más nítidas (por defecto se reparten en 100 m).
	luna.directional_shadow_max_distance = 45.0
	# Más de costado que antes (-55): sombras más largas, que separan la
	# vegetación del camino.
	luna.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
	luna.add_to_group("luna")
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
	# Encima, una sola tapa con hojarasca, barro y arena mezclados por el
	# shader (ver shaders/suelo.gdshader).
	var tapa := _disco(RADIO_ISLA - 0.05, 0.02, Color.WHITE, 0.0)
	_material_suelo = _armar_material_suelo()
	tapa.material_override = _material_suelo
	add_child(tapa)
	var agua := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * RADIO_ISLA * 8.0
	agua.mesh = plano
	agua.position.y = -0.3
	agua.material_override = _material_agua(false)
	add_child(agua)


func _armar_material_suelo() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/suelo.gdshader")
	for nombre: String in ["hojarasca", "barro", "arena"]:
		var ruta: String = Fabrica.TEXTURAS[nombre]
		mat.set_shader_parameter(nombre + "_color", load(ruta % Fabrica.NOMBRE_COLOR.get(nombre, "diff")))
		mat.set_shader_parameter(nombre + "_relieve", load(ruta % "nor_gl"))
		mat.set_shader_parameter(nombre + "_rugosidad", load(ruta % "rough"))
	# Más oscuro que las texturas: es de noche y el barro está mojado.
	mat.set_shader_parameter("tinte_hojarasca", Color(0.66, 0.7, 0.55))
	mat.set_shader_parameter("tinte_barro", Color(0.42, 0.38, 0.36))
	mat.set_shader_parameter("sendero_z_inicio", INICIO.z)
	mat.set_shader_parameter("sendero_z_fin", FIN_SENDERO_Z)
	mat.set_shader_parameter("sendero_ancho", ANCHO_SENDERO)
	mat.set_shader_parameter("ruinas_ancho", ANCHO_CAMINO_RUINAS)
	mat.set_shader_parameter("claro_centro", Vector2(CENTRO_ZONA_GORILA.x, CENTRO_ZONA_GORILA.z))
	mat.set_shader_parameter("claro_radio", RADIO_ZONA_GORILA + 1.0)
	mat.set_shader_parameter("radio_selva", RADIO_SELVA)
	return mat


func _material_agua(es_rio: bool) -> ShaderMaterial:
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
	mat.set_shader_parameter("es_rio", es_rio)
	if es_rio:
		# Más azul y más claro que el mar de fondo, para que se lea como agua.
		mat.set_shader_parameter("color_hondo", Color(0.03, 0.08, 0.13))
		mat.set_shader_parameter("color_destello", Color(0.12, 0.18, 0.26))
	return mat


func _crear_sendero() -> void:
	var z := INICIO.z
	while z >= FIN_SENDERO_Z:
		_sendero.append(Vector3(_x_sendero(z), 0.0, z))
		z -= 2.0


func _x_sendero(z: float) -> float:
	return 9.0 * sin((INICIO.z - z) * 0.06)


func _crear_rio() -> void:
	_rio = Rio.new()
	_rio.x_puente = _x_sendero(Z_RIO)
	_rio.z_puente = Z_RIO
	_rio.radio = RADIO_ISLA
	add_child(_rio)
	_rio.armar(
		_material_agua(true),
		Fabrica.material_textura("barro", 0.35, Color(0.8, 0.75, 0.7)),
		Fabrica.material_textura("tablas", 0.6)
	)


func _crear_ruinas() -> void:
	var junto_al_sendero := Vector3(_x_sendero(POSICION_RUINAS.z), 0.0, POSICION_RUINAS.z)
	var hacia_sendero := (junto_al_sendero - POSICION_RUINAS).normalized()
	_ruinas = Ruinas.new()
	_ruinas.position = POSICION_RUINAS
	_ruinas.angulo_entrada = atan2(hacia_sendero.z, hacia_sendero.x)
	add_child(_ruinas)
	# Piedra más oscura y con los bloques más chicos (a 0,5 por metro eran
	# ladrillos de un metro), con una capa de musgo encima.
	var piedra := Fabrica.material_textura("piedra", 0.85, Color(0.6, 0.62, 0.58))
	var musgo := ShaderMaterial.new()
	musgo.shader = preload("res://shaders/musgo.gdshader")
	piedra.next_pass = musgo
	_ruinas.armar(_adornos, piedra)
	# Caminito desde el sendero hasta la entrada, con dos antorchas.
	var entrada := POSICION_RUINAS + hacia_sendero * Ruinas.RADIO
	_camino_ruinas = [junto_al_sendero, entrada]
	_material_suelo.set_shader_parameter("ruinas_desde", Vector2(junto_al_sendero.x, junto_al_sendero.z))
	_material_suelo.set_shader_parameter("ruinas_hasta", Vector2(entrada.x, entrada.z))
	var costado := Vector3(-hacia_sendero.z, 0.0, hacia_sendero.x) * 2.0
	for lado in [-1.0, 1.0]:
		add_child(_antorcha(entrada + costado * lado))
	for lugar in _ruinas.lugares_premio(BALAS_PREMIO_RUINAS):
		_recolectable(Recolectable.Tipo.BALA, lugar)
	_ocupados.append(POSICION_RUINAS)
	_cascotes_de_las_ruinas()


func _crear_zona_gorila() -> void:
	# Antorchas alrededor del claro: se ven de lejos y marcan a dónde ir.
	for i in 10:
		var angulo := TAU * i / 10.0
		var punto := CENTRO_ZONA_GORILA + Vector3(cos(angulo), 0.0, sin(angulo)) * RADIO_ZONA_GORILA
		add_child(_antorcha(punto))
		_ocupados.append(punto)
	# La luna entra de lleno en el claro: sin esto, con las antorchas solo en
	# el borde, el centro quedaba negro y no se veían ni el gorila ni los cocos.
	var claridad := OmniLight3D.new()
	claridad.light_color = Color(0.5, 0.65, 1.0)
	claridad.light_energy = 3.2
	claridad.omni_range = RADIO_ZONA_GORILA + 8.0
	claridad.omni_attenuation = 0.6
	claridad.position = CENTRO_ZONA_GORILA + Vector3.UP * 14.0
	add_child(claridad)
	# Y un contraluz azul desde el fondo del claro, que recorta al gorila.
	var contraluz := SpotLight3D.new()
	contraluz.light_color = Color(0.45, 0.62, 1.0)
	contraluz.light_energy = 6.0
	contraluz.spot_range = RADIO_ZONA_GORILA * 2.6
	contraluz.spot_angle = 38.0
	contraluz.light_volumetric_fog_energy = 2.0
	add_child(contraluz)
	contraluz.global_position = CENTRO_ZONA_GORILA + Vector3(0.0, 13.0, -RADIO_ZONA_GORILA - 6.0)
	contraluz.look_at(CENTRO_ZONA_GORILA + Vector3(0.0, 1.0, 4.0))
	_gorila = Gorila.new()
	_gorila.objetivo = _jugador
	_gorila.centro_zona = CENTRO_ZONA_GORILA
	_gorila.radio_zona = RADIO_ZONA_GORILA
	add_child(_gorila)
	_gorila.global_position = CENTRO_ZONA_GORILA + Vector3.UP * 0.1
	_gorila.desperto.connect(_al_despertar_gorila)
	_gorila.se_durmio.connect(_al_dormirse_gorila)
	_gorila.vida_cambiada.connect(_hud.actualizar_gorila)
	_gorila.murio.connect(_al_morir_gorila)
	for i in BALAS_ZONA_INICIALES:
		_objeto_en_zona(Recolectable.Tipo.BALA)
	for i in CORAZONES_ZONA_INICIALES:
		_objeto_en_zona(Recolectable.Tipo.CORAZON)


func _objeto_en_zona(tipo: Recolectable.Tipo) -> void:
	var angulo := _azar_zona.randf() * TAU
	var distancia := _azar_zona.randf_range(5.0, RADIO_ZONA_GORILA - 2.0)
	var punto := CENTRO_ZONA_GORILA + Vector3(cos(angulo), 0.0, sin(angulo)) * distancia
	var objeto := _recolectable(tipo, punto)
	objeto.add_to_group("balas_zona" if tipo == Recolectable.Tipo.BALA else "corazones_zona")


## "cantidades": cuántos animales de cada especie (ver Ajustes).
func _crear_animales(cantidades: Dictionary) -> void:
	# Los lugares de siempre se calculan igual aunque no se usen: así el azar
	# queda donde estaba y el resto de la isla (balas, corazones, plantas) no
	# cambia. Con otras cantidades, los animales usan un azar aparte.
	var lugares := _lugares_animales(Ajustes.ANIMALES_POR_DEFECTO, _azar)
	if cantidades != Ajustes.ANIMALES_POR_DEFECTO:
		var azar_aparte := RandomNumberGenerator.new()
		azar_aparte.seed = semilla + 3000
		lugares = _lugares_animales(cantidades, azar_aparte)
	for lugar: Array in lugares:
		_poner_animal(lugar[0], lugar[1], lugar[2])


## Dónde va cada animal: [especie, posición, giro]. Primero se cubren los del
## río y las ruinas; el resto va al sendero.
func _lugares_animales(cantidades: Dictionary, azar: RandomNumberGenerator) -> Array:
	var quedan := cantidades.duplicate()
	var rio := MANADA_RIO.filter(func(especie): return _tomar(quedan, especie))
	var ruinas := MANADA_RUINAS.filter(func(especie): return _tomar(quedan, especie))
	var especies := _orden_sendero(quedan)
	var lugares: Array = []

	# Se reparten parejo, de a uno, entre los tramos lejos del río.
	var tramos: Array[int] = []
	for i in _sendero.size():
		if absf(_sendero[i].z - Z_RIO) >= 10.0:
			tramos.append(i)
	for i in especies.size():
		var avance := 0.08 + 0.86 * i / float(maxi(especies.size() - 1, 1))
		var en_tramos := int(avance * (tramos.size() - 1))
		var lado := 1.0 if i % 2 == 0 else -1.0
		var al_costado := lado * azar.randf_range(6.0, 9.0)
		var indice := tramos[en_tramos]
		var punto := _sendero[indice] + _perpendicular(indice) * al_costado
		# Los primeros se corren hacia adelante por el sendero hasta quedar
		# lejos del punto de partida (sin gastar azar: lo demás no se mueve).
		while punto.distance_to(INICIO) < DISTANCIA_INICIO_SEGURO + 1.5 and en_tramos < tramos.size() - 1:
			en_tramos += 1
			indice = tramos[en_tramos]
			punto = _sendero[indice] + _perpendicular(indice) * al_costado
		lugares.append(_lugar_animal(especies[i], punto, azar))
	for i in rio.size():
		var lado := 1.0 if i % 2 == 0 else -1.0
		var punto := Vector3(_rio.x_puente + lado * 7.0, 0.0, Z_RIO + Rio.ANCHO * 0.5 + 3.0)
		lugares.append(_lugar_animal(rio[i], punto, azar))
	for i in ruinas.size():
		var angulo := PI * 0.5 + PI * i
		var punto := POSICION_RUINAS + Vector3(cos(angulo), 0.0, sin(angulo)) * 4.0
		lugares.append(_lugar_animal(ruinas[i], punto, azar))
	return lugares


## Descuenta un animal de esa especie si queda alguno.
func _tomar(quedan: Dictionary, especie: String) -> bool:
	if quedan[especie] <= 0:
		return false
	quedan[especie] -= 1
	return true


## Qué especie va en cada lugar del sendero. Con las cantidades de siempre,
## el orden de MANADAS; si no, cada especie repartida parejo a lo largo del
## camino (a igual lugar, primero la más fácil).
func _orden_sendero(cantidades: Dictionary) -> Array:
	var de_siempre := {"serpiente": 0, "pantera": 0, "cocodrilo": 0}
	var especies: Array = []
	for manada in MANADAS:
		especies.append_array(manada)
		for especie: String in manada:
			de_siempre[especie] += 1
	if de_siempre == cantidades:
		return especies
	var dificultad := ["serpiente", "cocodrilo", "pantera"]
	var lugares: Array = []
	for especie: String in cantidades:
		var cuantos: int = cantidades[especie]
		for k in cuantos:
			lugares.append([(k + 0.5) / cuantos, dificultad.find(especie), especie])
	lugares.sort()
	return lugares.map(func(lugar): return lugar[2])


## Corre un poco el punto al azar y lo saca del agua si cayó en el río.
func _lugar_animal(especie: String, punto: Vector3, azar: RandomNumberGenerator) -> Array:
	var lugar := punto + Vector3(azar.randf_range(-1.0, 1.0), 0.1, azar.randf_range(-1.0, 1.0))
	if _rio.distancia(lugar) < 1.5:
		lugar.z += signf(lugar.z - _rio.z_en(lugar.x)) * (1.5 - _rio.distancia(lugar))
	return [especie, lugar, azar.randf() * TAU]


func _poner_animal(especie: String, lugar: Vector3, giro: float) -> void:
	var animal := Animal.new()
	animal.especie = especie
	animal.objetivo = _jugador
	animal.murio.connect(_al_vencer_animal)
	animal.agua = _agua_en
	animal.limite_radio = LIMITE_JUGADOR
	animal.rio = _rio
	add_child(animal)
	animal.global_position = lugar
	animal.rotation.y = giro
	_ocupados.append(lugar)


func _crear_balas() -> void:
	var pilas := Dificultad.objetos(PILAS_DE_BALAS)
	for i in pilas:
		# Desde unos 10 m del inicio: la primera caía al lado de lo que se deja
		# al empezar (y en Difícil, encima del corazón).
		var indice := 5 + int((i + 0.5) / pilas * (_sendero.size() - 6))
		var lado := 1.0 if _azar.randf() < 0.5 else -1.0
		var base := _sendero[indice] + _perpendicular(indice) * lado * _azar.randf_range(0.5, 3.0)
		if _rio.distancia(base) < 1.5:
			continue
		for j in _azar.randi_range(2, 3):
			var punto := (
				base + Vector3(_azar.randf_range(-0.8, 0.8), 0.0, _azar.randf_range(-0.8, 0.8))
			)
			_recolectable(Recolectable.Tipo.BALA, punto)
	var colocadas := 0
	while colocadas < Dificultad.objetos(BALAS_SUELTAS):
		var punto := _punto_al_azar(RADIO_SELVA - 4.0)
		if _distancia_al_sendero(punto) < 6.0 or _en_zona_gorila(punto, 4.0):
			continue
		if _rio.distancia(punto) < 2.0 or punto.distance_to(POSICION_RUINAS) < Ruinas.RADIO + 1.0:
			continue
		_recolectable(Recolectable.Tipo.BALA, punto)
		colocadas += 1


func _crear_corazones() -> void:
	var cuantos := Dificultad.objetos(Ajustes.numero("corazones_camino"))
	for i in cuantos:
		var indice := int((i + 1.0) / (cuantos + 1) * (_sendero.size() - 1))
		var lado := 1.0 if i % 2 == 0 else -1.0
		# Si cae en el río, se corre un poco más adelante por el sendero.
		while _rio.distancia(_sendero[indice]) < 2.0:
			indice += 2
		_recolectable(Recolectable.Tipo.CORAZON, _sendero[indice] + _perpendicular(indice) * lado * 0.8)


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
		var cantidad := int(datos["cantidad"] * FACTOR_PLANTAS)
		while lugares.size() < cantidad and intentos < cantidad * 10:
			intentos += 1
			var punto := _punto_al_azar(RADIO_SELVA - 0.5, _adornos)
			if not _lugar_libre_para_planta(punto, datos["lejos_sendero"]):
				continue
			var escala := _adornos.randf_range(datos["escala"].x, datos["escala"].y)
			var base := Basis(Vector3.UP, _adornos.randf() * TAU).scaled(Vector3.ONE * escala)
			lugares.append(Transform3D(base, punto))
		var calidad := Calidad.actual()
		Vegetacion.sembrar(
			plantas, datos["planta"], lugares, _adornos, datos["sombras"], calidad["plantas"],
			calidad["distancia_plantas"]
		)


func _lugar_libre_para_planta(punto: Vector3, lejos_sendero: float) -> bool:
	if _distancia_al_sendero(punto) < lejos_sendero or _en_zona_gorila(punto, 1.0):
		return false
	if punto.distance_to(INICIO) < 3.0 or _rio.distancia(punto) < 0.3:
		return false
	if punto.distance_to(POSICION_RUINAS) < Ruinas.RADIO or _distancia_camino_ruinas(punto) < 1.5:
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
	if _rio.distancia(punto) < 2.0 or punto.distance_to(POSICION_RUINAS) < Ruinas.RADIO + 2.0:
		return false
	if _distancia_camino_ruinas(punto) < 2.5:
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
	modelo.visibility_range_end = DISTANCIA_ARBOLES
	modelo.add_to_group("arboles")
	modelo.visibility_range_end_margin = 6.0
	modelo.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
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


## Playa: palmeras sobre la arena, botes rotos, cocos tirados y rocas. Solo adorno
## (los botes sí chocan). Nada cerca de donde aparece el barco.
func _crear_playa() -> void:
	var playa := Node3D.new()
	playa.name = "Playa"
	add_child(playa)
	var arboles := get_node("Arboles")
	for i in PALMERAS_PLAYA:
		var punto := _punto_en_playa(85.0, 88.0)
		arboles.add_child(_arbol(punto))
	for i in BOTES_ROTOS:
		# Del lado sur, cerca de donde arranca la partida.
		var angulo := PI / 2.0 + _adornos.randf_range(-0.7, 0.7)
		var punto := Vector3(cos(angulo), 0.0, sin(angulo)) * _adornos.randf_range(87.0, 89.5)
		var bote := _prop("res://assets/modelos/playa/bote.glb", 4.0)
		bote.rotation = Vector3(0.0, _adornos.randf() * TAU, _adornos.randf_range(0.25, 0.5))
		bote.position = punto + Vector3.DOWN * 0.15
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		cuerpo.position = punto
		cuerpo.rotation.y = bote.rotation.y
		cuerpo.add_child(Fabrica.colision_caja(Vector3(1.6, 1.0, 4.0), Vector3.UP * 0.5))
		playa.add_child(cuerpo)
		playa.add_child(bote)
	for i in COCOS_PLAYA:
		var coco := _prop("res://assets/modelos/playa/coco.glb", _adornos.randf_range(0.22, 0.3))
		coco.position = _punto_en_playa(83.0, 88.0)
		coco.rotation = Vector3(_adornos.randf() * TAU, _adornos.randf() * TAU, 0.0)
		playa.add_child(coco)
	var rocas: Array[Transform3D] = []
	for i in 30:
		var escala := _adornos.randf_range(0.3, 0.8)
		var base := Basis(Vector3.UP, _adornos.randf() * TAU).scaled(Vector3.ONE * escala)
		rocas.append(Transform3D(base, _punto_en_playa(85.0, 90.0)))
	Vegetacion.sembrar(playa, "rocas", rocas, _adornos, true)


func _punto_en_playa(desde: float, hasta: float) -> Vector3:
	while true:
		var angulo := _adornos.randf() * TAU
		var punto := Vector3(cos(angulo), 0.0, sin(angulo)) * _adornos.randf_range(desde, hasta)
		if punto.distance_to(POSICION_BARCO) > 12.0 and _rio.distancia(punto) > 1.0:
			return punto
	return Vector3.ZERO


## Un modelo de adorno, escalado para que mida "largo" de punta a punta y
## apoyado en el piso.
func _prop(ruta: String, largo: float) -> Node3D:
	var pivote := Node3D.new()
	var modelo: Node3D = load(ruta).instantiate()
	pivote.add_child(modelo)
	var caja := AABB()
	var primero := true
	for malla: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var transformacion := Transform3D.IDENTITY
		var nodo: Node = malla
		while nodo != pivote:
			transformacion = (nodo as Node3D).transform * transformacion
			nodo = nodo.get_parent()
		var parte := transformacion * malla.get_aabb()
		caja = parte if primero else caja.merge(parte)
		primero = false
	var escala := largo / maxf(maxf(caja.size.x, caja.size.z), 0.001)
	modelo.scale *= escala
	modelo.position = -Vector3(caja.get_center().x, caja.position.y, caja.get_center().z) * escala
	return pivote


## Luciérnagas que acompañan al jugador (las partículas quedan en el mundo).
## Cascotes alrededor de las ruinas, por fuera de las columnas y lejos de la
## entrada (se siembran después, cuando ya existe el nodo de las plantas).
var _cascotes: Array[Transform3D] = []


func _cascotes_de_las_ruinas() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 5000
	for i in 26:
		var angulo := azar.randf() * TAU
		if absf(wrapf(angulo - _ruinas.angulo_entrada, -PI, PI)) < 0.6:
			continue
		var distancia := azar.randf_range(Ruinas.RADIO_COLUMNAS + 0.8, Ruinas.RADIO + 2.5)
		var punto := POSICION_RUINAS + Vector3(cos(angulo), 0.0, sin(angulo)) * distancia
		var base := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * azar.randf_range(0.3, 0.75))
		_cascotes.append(Transform3D(base, punto))


## Piedras con musgo en los bordes del sendero: rompen la línea del camino y
## le dan relieve al suelo. Con su propio azar, para no mover lo demás.
func _crear_piedras_del_sendero() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 4000
	var lugares: Array[Transform3D] = []
	for i in range(2, _sendero.size() - 1):
		for lado: float in [-1.0, 1.0]:
			if azar.randf() > 0.4:
				continue
			var punto := _sendero[i] + _perpendicular(i) * lado * azar.randf_range(1.5, 2.9)
			punto += Vector3(azar.randf_range(-0.8, 0.8), 0.0, azar.randf_range(-0.8, 0.8))
			if _rio.distancia(punto) < 0.8 or punto.distance_to(INICIO) < 2.0:
				continue
			var escala := azar.randf_range(0.18, 0.42)
			var base := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * escala)
			lugares.append(Transform3D(base, punto))
	lugares.append_array(_cascotes)
	var calidad := Calidad.actual()
	Vegetacion.sembrar(get_node("Plantas"), "rocas", lugares, azar, false, 1.0, calidad["distancia_plantas"])


## Niebla baja en manchas, a los costados del sendero y sobre el río: se ve
## en capas en vez de un velo parejo. Solo con la niebla volumétrica prendida.
func _crear_bancos_de_niebla() -> void:
	var material := FogMaterial.new()
	# (Con densidad 0,09 y más claro era una nube blanca en el medio del sendero.)
	material.density = 0.03
	material.albedo = Color(0.2, 0.3, 0.5)
	material.edge_fade = 0.5
	material.height_falloff = 2.0
	var lugares: Array[Vector3] = []
	for i in range(4, _sendero.size(), 8):
		var lado := 1.0 if (i / 8) % 2 == 0 else -1.0
		lugares.append(_sendero[i] + _perpendicular(i) * lado * 7.0)
	for x in [-50.0, -30.0, -12.0, 12.0, 30.0, 50.0]:
		lugares.append(Vector3(x, 0.0, _rio.z_en(x)))
	for lugar in lugares:
		var banco := FogVolume.new()
		banco.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		banco.size = Vector3(18.0, 3.0, 18.0)
		banco.material = material
		banco.position = lugar + Vector3.UP * 0.9
		add_child(banco)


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
	return Fabrica.antorcha(punto)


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


func _distancia_camino_ruinas(punto: Vector3) -> float:
	var cercano := Geometry3D.get_closest_point_to_segment(punto, _camino_ruinas[0], _camino_ruinas[1])
	return punto.distance_to(cercano)


func _en_zona_gorila(punto: Vector3, margen: float) -> bool:
	return punto.distance_to(CENTRO_ZONA_GORILA) < RADIO_ZONA_GORILA + margen


## El mar alrededor de la isla (ver Jugador.agua).
func _agua_en(_x: float, _z: float) -> float:
	return -0.3
