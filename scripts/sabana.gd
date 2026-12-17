extends Node3D
## Nivel 3: la sabana. Se llega en el helicóptero de la montaña, con lo que el
## jugador traía. El recorrido sigue PLAN_NIVEL_3.md: pista de aterrizaje,
## pastizal de acacias, aguada, cubil de hienas, kopje de los leones y la arena
## del elefante. Corre de sur a norte (hacia -Z), casi plano: la dificultad
## viene de los animales y de la hierba alta.
## En el pastizal y el cubil hay hienas, en la aguada hipopótamos y en el kopje
## leonas al acecho y un león. En la arena, al pie del baobab, espera el
## elefante: vencido, deja el cofre, y con el tesoro el 4x4 de safari que está
## en el camino de salida prende las luces y lleva al desierto (nivel 4).

## Qué hay en cada tramo del sendero (del punto i al i + 1).
enum Zona { PISTA, PASTIZAL, AGUADA, CUBIL, KOPJE, LLEGADA }

## Por dónde pasa el medio del sendero, de la pista a la entrada de la arena:
## unos 320 m de recorrido, más los 40 de la arena.
const SENDERO: Array[Vector3] = [
	Vector3(0.0, 0.0, 250.0),  # 0: la pista, donde aterrizó el helicóptero
	Vector3(0.0, 0.0, 222.0),  # 1: termina la pista, empieza el pastizal
	Vector3(14.0, 0.0, 190.0),
	Vector3(-8.0, 0.0, 155.0),
	Vector3(-4.0, 0.0, 140.0),  # 4: orilla sur de la aguada
	Vector3(4.0, 0.0, 106.0),  # 5: orilla norte; empieza el cubil
	Vector3(-12.0, 0.0, 80.0),
	Vector3(-4.0, 0.0, 55.0),
	Vector3(-4.0, 0.0, 40.0),  # 8: el paso angosto entre los termiteros
	Vector3(10.0, 0.0, 15.0),  # 9: empieza el kopje
	Vector3(16.0, 0.0, -20.0),
	Vector3(6.0, 0.0, -48.0),  # 11: entrada a la arena
]
const ZONAS: Array[Zona] = [
	Zona.PISTA, Zona.PASTIZAL, Zona.PASTIZAL, Zona.PASTIZAL, Zona.AGUADA,
	Zona.CUBIL, Zona.CUBIL, Zona.CUBIL, Zona.KOPJE, Zona.KOPJE, Zona.LLEGADA,
]
## Ancho del paso en cada punto (los límites no se ven: a los costados sigue
## la sabana). El cubil se angosta entre los termiteros.
const ANCHOS: Array[float] = [26.0, 22.0, 22.0, 22.0, 26.0, 24.0, 16.0, 12.0, 8.0, 20.0, 22.0, 12.0]
const ANCHO_SENDERO := 3.2
const INICIO := Vector3(0.0, 0.0, 244.0)
## Pantalla de ¡Ganaste!: el 4x4 yéndose con el tesoro (codex, 9/12).
const IMAGEN_GANASTE := "res://assets/graficos/final_ganaste_sabana.jpg"
## Metros al costado del sendero donde queda el helicóptero de la llegada.
const LADO_HELICOPTERO := 12.0
## La arena del elefante: un claro redondo con el baobab, la charca y pilas de
## troncos. Del otro lado de la entrada, el camino de salida con el 4x4.
const ARENA := Vector3(0.0, 0.0, -74.0)
const RADIO_ARENA := 22.0
const LUGAR_BAOBAB := Vector3(-9.0, 0.0, -84.0)
const RADIO_BAOBAB := 2.3
const LUGAR_CHARCA := Vector3(10.0, 0.0, -82.0)
const RADIO_CHARCA := 4.5
const NIVEL_AGUA_CHARCA := -0.3
const PILAS_DE_TRONCOS := [Vector3(-14.0, 0.0, -66.0), Vector3(13.0, 0.0, -64.0), Vector3(2.0, 0.0, -91.0)]
const LUGAR_ELEFANTE := Vector3(0.0, 0.0, -80.0)
## El 4x4 espera en el borde norte de la arena, mirando al camino de salida.
const LUGAR_4X4 := Vector3(0.0, 0.0, -93.0)
## La aguada: un río lento que cruza la sabana de oeste a este. "Z_RIO" es su
## medio donde lo cruza el sendero; serpentea un poco.
const Z_RIO := 123.0
const ANCHO_RIO := 16.0
const PROFUNDIDAD_RIO := 0.9
const NIVEL_DEL_AGUA := -0.35
## Más allá de esto fuera del paso, vuelve al sendero.
const FUERA_MAXIMO := 5.0
const ALTURA_CAIDA := -15.0
const CELDA := 2.0
## Al norte llega hasta donde termina la salida del 4x4 (70 m pasado el lugar
## donde espera; antes los últimos metros iban sobre el vacío).
const TERRENO_DESDE := Vector2(-90.0, -180.0)
## Donde hay árboles y pasto (el terreno de antes: lo de más al norte es campo
## abierto, por donde se va el 4x4).
const PLANTAS_DESDE := Vector2(-90.0, -130.0)
const TERRENO_HASTA := Vector2(90.0, 280.0)
const ALTO_PARED := 4.0
const PROFUNDIDAD_PARED := 1.0
const SEMILLA := 11
const ACACIAS := 140
const MATAS_DE_PASTO := 2600
## El pasto alto del kopje (hasta el pecho), donde acechan las leonas.
const MATAS_ALTAS := 700
const TERMITEROS := 14
## La roca del kopje que se trepa (como las de la montaña, ver RocaTrepable):
## tramo, parte y a cuántos metros del medio del sendero queda su cara; alto,
## ancho y fondo. Arriba hay una pila de balas: subir es optativo.
const KOPJE_TREPABLE := [9, 0.85, 3.0]
const ALTO_KOPJE := 4.5
const ANCHO_KOPJE := 7.0
const FONDO_KOPJE := 5.0
const ROCAS_KOPJE := 18
const TEXTURA_TIERRA := "res://assets/texturas/coast_sand_01/coast_sand_01_%s_4k.jpg"
const TEXTURA_BARRO := "res://assets/texturas/brown_mud_leaves_01/brown_mud_leaves_01_%s_4k.jpg"
const TEXTURA_ROCA := "res://assets/texturas/aerial_rocks_02/aerial_rocks_02_%s_2k.jpg"
## Tierra roja con piedritas (Poly Haven, CC0): sendero, arena y termiteros.
const TEXTURA_LATERITA := "res://assets/texturas/red_laterite_soil_stones/red_laterite_soil_stones_%s_2k.jpg"
## Modelos bajados (Sketchfab CC-BY y Poly Haven CC0, ver CREDITOS.md),
## preparados con .medir/sabana/preparar_modelo.py: una sola malla con el
## origen al pie y en metros. Si falta uno, queda lo armado por código.
const MODELOS := {
	"acacia": "res://assets/modelos/sabana/acacia/acacia.glb",
	"roca_1": "res://assets/modelos/sabana/roca_1/roca_1.glb",
	"roca_2": "res://assets/modelos/sabana/roca_2/roca_2.glb",
	"roca_3": "res://assets/modelos/sabana/roca_3/roca_3.glb",
	"roca_4": "res://assets/modelos/sabana/roca_4/roca_4.glb",
	"roca_5": "res://assets/modelos/sabana/roca_5/roca_5.glb",
	"arbusto_searsia": "res://assets/modelos/sabana/arbusto_searsia/arbusto_searsia.glb",
	"arbolito_searsia": "res://assets/modelos/sabana/arbolito_searsia/arbolito_searsia.glb",
	"baobab": "res://assets/modelos/sabana/baobab/baobab.glb",
}
const ROCAS := ["roca_1", "roca_2", "roca_3", "roca_4", "roca_5"]
## Arbustos sueltos fuera del paso: cuál, cuántos y entre qué escalas.
const ARBUSTOS := [["arbusto_searsia", 70, 0.3, 0.6], ["arbolito_searsia", 130, 0.5, 1.0]]
## Hasta dónde se ven las acacias (la sabana es abierta: se recortan contra el
## cielo de lejos).
const DISTANCIA_ACACIAS := 200.0
## Pilas de cartuchos de escopeta (de a 3), antes de cada encuentro: tramo y
## parte. Menos que en la montaña: el nivel 3 es más difícil. Dos en la pista,
## donde se llega del helicóptero (la montaña deja casi sin balas): la del
## arranque (Recolectable.dejar_al_empezar) y esta.
const PILAS_DE_BALAS := [[0, 0.6], [2, 0.2], [3, 0.8], [4, 0.95], [5, 0.15], [7, 0.6], [8, 0.3], [8, 0.6], [9, 0.1]]
const BALAS_POR_PILA := 3
## Dónde puede ir un corazón, en orden. Se usa uno menos de los que diga el
## ajuste "corazones_camino" (4 de entrada: 3 acá, uno en la pista, uno
## después de la aguada y uno en el kopje). El de la pista es el del arranque;
## este primero va más adelante (estaban los dos juntos).
const LUGARES_DE_CORAZONES := [[1, 0.5], [0, 0.5], [3, 0.5], [5, 0.5], [7, 0.3], [8, 0.8]]
const COSTADO_OBJETOS := 0.8
## En la arena, como en la cima: se reponen balas y corazones, más despacio.
const BALAS_ARENA_MINIMO := 6
const ESPERA_REPONER_BALAS := 6.0
const BALAS_POR_REPOSICION := 3
## (En la cima de la montaña, cada 25 s.)
const ESPERA_REPONER_CORAZON := 30.0
const SEGUNDOS_SALIDA := 6.0
## Las jaurías de hienas: tramo, parte y cuántas. Tres en el pastizal (la
## presentan) y cuatro en el cubil (la montaña tiene tres manadas de tres
## lobos que atacan de a uno; las hienas atacan de a dos). Con cinco en el
## cubil el bot no pasaba.
const JAURIAS := [[2, 0.5, 3], [6, 0.45, 4]]
const RADIO_JAURIA := 3.0
## Hipopótamos: tramo, parte, metros al costado del sendero y si está en el
## agua (el de la orilla pasta).
const HIPOPOTAMOS := [[4, 0.42, -6.0, true], [4, 0.55, 7.0, true], [4, 0.85, -10.0, false]]
## Hasta cuántos metros de su lugar persiguen los hipopótamos.
const CORREA_HIPOPOTAMO := 14.0
## Las leonas en el pasto alto y el león junto a las rocas del kopje.
const LEONAS := [[8, 0.75, 5.0], [9, 0.2, 6.0], [9, 0.45, -5.0]]
const LEON := [9, 0.7, -8.0]
## Atacan de a uno más que lo que diga el ajuste (en la montaña, de a uno).
const ATACAN_DE_MAS := 0

var _ruido := FastNoiseLite.new()
var _azar := RandomNumberGenerator.new()
var _azar_arena := RandomNumberGenerator.new()
var _suelo: ShaderMaterial
var _desde: Array[Vector2] = []
var _tramo: Array[Vector2] = []
var _largo: Array[float] = []
var _recorrido: Array[float] = []
var _largo_total := 0.0
var _meta: Node3D
var _gano := false
var _pelea := false
var _espera_balas := 0.0
var _espera_corazon := 0.0
## Rocas y troncos que frenan: los animales y el pasto no van encima.
var _obstaculos: Array[Vector4] = []
var _elefante: Elefante
var _land_rover: LandRover
var _mallas_cargadas := {}

@onready var _jugador: Jugador = $Jugador
@onready var _camara: CamaraSeguimiento = $Camara
@onready var _hud: Hud = $Hud


## Si ya se guardó el punto de control de la zona del jefe (ver Partida).
var _punto_de_control := false

func _ready() -> void:
	_ruido.seed = SEMILLA
	_ruido.frequency = 0.05
	_azar.seed = SEMILLA
	_azar_arena.seed = SEMILLA + 2000
	_medir_sendero()
	_crear_ambiente()
	ModeloHumano.luces_de_juego(_camara)
	_crear_terreno()
	_crear_limites()
	_crear_agua()
	_crear_pista()
	_crear_kopje()
	_crear_kopje_trepable()
	_crear_termiteros()
	_crear_arena()
	_crear_acacias()
	_crear_pasto()
	_crear_arbustos()
	_crear_meta()
	_crear_land_rover()
	# Al final: usan el azar del nivel.
	var antes := get_child_count()
	_crear_animales()
	Dificultad.ajustar_animales(self, antes, altura)
	_crear_objetos()

	# En la sabana, en lugar del machete, la panga (mismo golpe y alcance).
	_jugador.secundaria = "panga"
	_jugador.get_node("Linterna").add_to_group("linterna")
	Calidad.aplicar(get_tree())
	_jugador.global_position = INICIO + Vector3.UP * 0.5
	_jugador.rotation.y = Fabrica.angulo_hacia(SENDERO[1] - SENDERO[0])
	Recolectable.dejar_al_empezar(self, INICIO, SENDERO[1] - SENDERO[0], altura)
	# Punto de control (murió con el elefante), o para probar la pelea sin
	# cruzar: `-- arena` al final.
	var en_el_jefe := Partida.arranca_en_el_jefe("sabana") or OS.get_cmdline_user_args().has("arena")
	if en_el_jefe:
		_jugador.global_position = SENDERO[SENDERO.size() - 1] + Vector3.UP * 0.5
		_jugador.rotation.y = Fabrica.angulo_hacia(ARENA - SENDERO[SENDERO.size() - 1])
	_traer_equipaje()
	_jugador.murio.connect(_al_morir_jugador)
	_jugador.agua = _agua_en
	_hud.conectar(_jugador)
	_crear_elefante()
	_crear_helicoptero_llegada()
	_hud.apuntar_a(_meta)
	_hud.jugar_de_nuevo.connect(_jugar_de_nuevo)
	_hud.ir_al_menu.connect(Partida.ir_a.bind(Partida.ESCENA_MENU))
	_hud.mostrar_aviso("Volviste a la entrada de la zona del elefante, con lo que traías al entrar" if en_el_jefe else "Llegaste a la sabana. Cruzá hasta el baobab", 5.0)
	_camara.colocar()
	Sonido.musica("selva")
	Sonido.ambiente("")


func _physics_process(delta: float) -> void:
	if _gano:
		return
	var lugar := _jugador.global_position
	if _pelea:
		_reponer_objetos_de_la_arena(delta)
	# Entrar a la arena despierta al elefante.
	if _jugador.vivo and is_instance_valid(_elefante) and _elefante.esta_vivo() and Vector2(lugar.x - ARENA.x, lugar.z - ARENA.z).length() < RADIO_ARENA - 1.0:
		_elefante.despertar()
	if lugar.y > ALTURA_CAIDA and _fuera_del_recorrido(lugar.x, lugar.z) < FUERA_MAXIMO:
		return
	var sendero := _sobre_el_sendero(lugar.x, lugar.z)
	var vuelve: Vector3 = INICIO if sendero["atras"] else sendero["punto"]
	vuelve.y = altura(vuelve.x, vuelve.z)
	_jugador.global_position = vuelve + Vector3.UP * 0.5
	_jugador.velocity = Vector3.ZERO


# --- Reglas del nivel -------------------------------------------------------


func _traer_equipaje() -> void:
	if Partida.equipaje.is_empty():
		return
	_jugador.puntos = Partida.equipaje["puntos"]
	_jugador.corazones = Partida.equipaje["corazones"]
	_jugador.balas = Partida.equipaje["balas"]
	_jugador.estado_cambiado.emit()


func _al_vencer_animal(enemigo: Enemigo) -> void:
	var puntos: int = Reglas.PUNTOS.get(enemigo.get("especie"), 5)
	_jugador.sumar_puntos(puntos)
	_hud.mostrar_puntos_ganados(puntos)


## Subir al 4x4 con el tesoro termina la partida: se va por el camino de
## salida con el jugador en la caja, y al irse sale el cartel de ¡Ganaste!
func _victoria(jugador: Jugador) -> void:
	if _gano or not jugador.vivo or not jugador.controlable:
		return
	_gano = true
	jugador.subir_al_barco(_land_rover.asiento)
	# Va adentro del 4x4, que tiene techo: parado se le salía la cabeza.
	jugador.visible = false
	_hud.ocultar_para_el_final()
	# La cámara la sigue de atrás mientras se va.
	_camara.objetivo = _land_rover
	_camara.giro = _land_rover.rotation.y
	_camara.distancia = 9.0
	_camara.angulo_grados = 16.0
	_camara.suavizado = 25.0
	Sonido.parar_musica()
	_land_rover.salir(SEGUNDOS_SALIDA, func(lugar: Vector3, empuje: Vector3, tamano: float) -> void: Efectos.polvareda(self, lugar, empuje, tamano), altura).tween_callback(_ganar)


## El 4x4 lleva al desierto (nivel 4) con lo que el jugador trae.
func _ganar() -> void:
	Partida.llegar_a("desierto", _jugador.puntos, _jugador.corazones, _jugador.balas)


func _al_morir_jugador() -> void:
	await get_tree().create_timer(1.5).timeout
	Sonido.parar_musica()
	Sonido.efecto("derrota")
	_terminar_partida(false)


func _terminar_partida(gano: bool) -> void:
	var puesto := Records.agregar(Partida.nombre, _jugador.puntos, gano)
	_hud.mostrar_final(gano, _jugador.puntos, puesto, load(IMAGEN_GANASTE) if ResourceLoader.exists(IMAGEN_GANASTE) else null)


## Después de ganar se vuelve a empezar desde la isla; si no, otra vez la
## sabana con lo guardado al llegar.
func _jugar_de_nuevo() -> void:
	if _gano:
		Partida.ir_a(Partida.ESCENA_ISLA)
	else:
		Partida.reintentar_sabana()


# --- El recorrido -----------------------------------------------------------


func _medir_sendero() -> void:
	for i in SENDERO.size() - 1:
		_desde.append(Vector2(SENDERO[i].x, SENDERO[i].z))
		_tramo.append(Vector2(SENDERO[i + 1].x, SENDERO[i + 1].z) - _desde[i])
		_largo.append(_tramo[i].length())
		_recorrido.append(_largo_total)
		_largo_total += _largo[i]


## Dónde cae un punto respecto del sendero (como en la montaña): el tramo más
## cercano, en qué parte de él, el punto más cercano, la distancia, de qué
## lado y si quedó atrás del inicio.
func _sobre_el_sendero(x: float, z: float) -> Dictionary:
	var punto := Vector2(x, z)
	var tramo := 0
	var parte := 0.0
	var distancia := INF
	var atras := false
	for i in _desde.size():
		var sin_recortar := (punto - _desde[i]).dot(_tramo[i]) / (_largo[i] * _largo[i])
		var en_tramo := clampf(sin_recortar, 0.0, 1.0)
		var hasta_ahi := punto.distance_squared_to(_desde[i] + _tramo[i] * en_tramo)
		if hasta_ahi < distancia:
			distancia = hasta_ahi
			tramo = i
			parte = en_tramo
			atras = i == 0 and sin_recortar < 0.0
	var cerca := _desde[tramo] + _tramo[tramo] * parte
	var derecha := Vector2(-_tramo[tramo].y, _tramo[tramo].x)
	return {
		"tramo": tramo,
		"parte": parte,
		"distancia": sqrt(distancia),
		"lado": signf((punto - cerca).dot(derecha)),
		"atras": atras,
		"punto": Vector3(cerca.x, 0.0, cerca.y),
	}


func _ancho(sendero: Dictionary) -> float:
	var tramo: int = sendero["tramo"]
	return lerpf(ANCHOS[tramo], ANCHOS[tramo + 1], sendero["parte"])


## A cuántos metros queda un punto del paso o de la arena (negativo: adentro).
func _fuera_del_recorrido(x: float, z: float) -> float:
	return _fuera(_sobre_el_sendero(x, z), x, z)


func _fuera(sendero: Dictionary, x: float, z: float) -> float:
	var del_paso: float = sendero["distancia"] - _ancho(sendero) * 0.5
	return minf(del_paso, Vector2(x - ARENA.x, z - ARENA.z).length() - RADIO_ARENA)


## El medio del río en esa x: serpentea un poco.
func z_del_rio(x: float) -> float:
	return Z_RIO + sin(x * 0.045) * 5.0 + sin(x * 0.11 + 1.3) * 1.5


func en_el_rio(x: float, z: float) -> bool:
	return absf(z - z_del_rio(x)) < ANCHO_RIO * 0.5


## Altura del terreno. El paso y la arena son casi planos; fuera de ellos el
## suelo ondula. El río es una zanja con orillas de barro; la charca, un pozo
## bajo.
func altura(x: float, z: float) -> float:
	return _altura(_sobre_el_sendero(x, z), x, z)


func _altura(sendero: Dictionary, x: float, z: float) -> float:
	var afuera := maxf(_fuera(sendero, x, z), 0.0)
	var h := _ruido.get_noise_2d(x, z) * 0.25
	h += (_ruido.get_noise_2d(x * 0.4 + 300.0, z * 0.4) * 1.6 + 0.5) * smoothstep(0.0, 14.0, afuera)
	var al_rio := absf(z - z_del_rio(x))
	var hondo := -PROFUNDIDAD_RIO * smoothstep(ANCHO_RIO * 0.5 + 3.0, ANCHO_RIO * 0.5 - 2.0, al_rio)
	h = minf(h, hondo) if al_rio < ANCHO_RIO * 0.5 + 3.0 else h
	var a_la_charca := Vector2(x - LUGAR_CHARCA.x, z - LUGAR_CHARCA.z).length()
	if a_la_charca < RADIO_CHARCA + 1.5:
		h = minf(h, -0.7 * smoothstep(RADIO_CHARCA + 1.5, RADIO_CHARCA - 1.0, a_la_charca))
	return h


## Rojo: tierra (el sendero, la pista y la arena); azul: barro en la aguada.
func _marcas(sendero: Dictionary, x: float, z: float) -> Color:
	var distancia: float = sendero["distancia"]
	var tierra := 1.0 - smoothstep(ANCHO_SENDERO * 0.5 - 0.3, ANCHO_SENDERO * 0.5 + 1.2, distancia)
	tierra *= 0.6 + 0.4 * _ruido.get_noise_2d(x * 3.0, z * 3.0)
	if ZONAS[sendero["tramo"]] == Zona.PISTA:
		tierra = maxf(tierra, 1.0 - smoothstep(7.0, 9.0, distancia))
	var a_la_arena := Vector2(x - ARENA.x, z - ARENA.z).length()
	tierra = maxf(tierra, 1.0 - smoothstep(RADIO_ARENA - 6.0, RADIO_ARENA + 1.0, a_la_arena))
	var barro := 1.0 - smoothstep(ANCHO_RIO * 0.5 - 1.0, ANCHO_RIO * 0.5 + 4.0, absf(z - z_del_rio(x)))
	var a_la_charca := Vector2(x - LUGAR_CHARCA.x, z - LUGAR_CHARCA.z).length()
	barro = maxf(barro, 1.0 - smoothstep(RADIO_CHARCA, RADIO_CHARCA + 3.0, a_la_charca))
	return Color(clampf(tierra, 0.0, 1.0), 0.0, barro)


# --- El paisaje -------------------------------------------------------------


## Atardecer: sol bajo y naranja, cielo que pasa de azul a durazno.
func _crear_ambiente() -> void:
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.27, 0.42, 0.66)
	cielo.sky_horizon_color = Color(0.98, 0.64, 0.38)
	cielo.sky_curve = 0.12
	cielo.ground_horizon_color = Color(0.75, 0.5, 0.32)
	cielo.ground_bottom_color = Color(0.3, 0.22, 0.15)
	cielo.sun_angle_max = 18.0
	cielo.sun_curve = 0.08
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = Sky.new()
	ambiente.sky.sky_material = cielo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	ambiente.ambient_light_energy = 0.55
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.tonemap_exposure = 1.0
	ambiente.glow_enabled = true
	ambiente.fog_enabled = true
	ambiente.fog_light_color = Color(0.85, 0.6, 0.42)
	ambiente.fog_density = 0.0018
	ambiente.fog_sky_affect = 0.0
	# Calidad prende la niebla volumétrica: con la densidad de fábrica (0,05)
	# la sabana quedaba lechosa. Apenas un velo de polvo al atardecer.
	ambiente.volumetric_fog_density = 0.0025
	ambiente.volumetric_fog_albedo = Color(0.95, 0.72, 0.5)
	ambiente.volumetric_fog_anisotropy = 0.5
	ambiente.volumetric_fog_length = 60.0
	ambiente.volumetric_fog_sky_affect = 0.0
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	mundo.add_to_group("ambiente")
	add_child(mundo)

	var sol := DirectionalLight3D.new()
	sol.light_color = Color(1.0, 0.72, 0.45)
	sol.light_energy = 1.35
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 60.0
	# Bajo, hacia el oeste: las sombras largas cruzan el sendero.
	sol.rotation_degrees = Vector3(-14.0, -70.0, 0.0)
	sol.add_to_group("luna")
	add_child(sol)


func _crear_terreno() -> void:
	var columnas := int((TERRENO_HASTA.x - TERRENO_DESDE.x) / CELDA) + 1
	var filas := int((TERRENO_HASTA.y - TERRENO_DESDE.y) / CELDA) + 1
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fila in filas:
		for columna in columnas:
			var x := TERRENO_DESDE.x + columna * CELDA
			var z := TERRENO_DESDE.y + fila * CELDA
			var sendero := _sobre_el_sendero(x, z)
			mallas.set_color(_marcas(sendero, x, z))
			mallas.add_vertex(Vector3(x, _altura(sendero, x, z), z))
	for fila in filas - 1:
		for columna in columnas - 1:
			var a := fila * columnas + columna
			var b := a + 1
			var c := a + columnas + 1
			var d := a + columnas
			for indice in [a, b, c, a, c, d]:
				mallas.add_index(indice)
	mallas.generate_normals()
	_solido("Terreno", mallas.commit(), _material_del_suelo())


func _material_del_suelo() -> ShaderMaterial:
	if _suelo == null:
		var ruido := FastNoiseLite.new()
		ruido.frequency = 0.03
		var textura := NoiseTexture2D.new()
		textura.noise = ruido
		textura.seamless = true
		_suelo = ShaderMaterial.new()
		_suelo.shader = load("res://shaders/sabana_suelo.gdshader")
		_suelo.set_shader_parameter("ruido", textura)
		_suelo.set_shader_parameter("tierra_color", load(TEXTURA_TIERRA % "diff"))
		_suelo.set_shader_parameter("tierra_relieve", load(TEXTURA_TIERRA % "nor_gl"))
		_suelo.set_shader_parameter("barro_color", load(TEXTURA_BARRO % "diff"))
		if ResourceLoader.exists(TEXTURA_LATERITA % "diff"):
			_suelo.set_shader_parameter("laterita_color", load(TEXTURA_LATERITA % "diff"))
			_suelo.set_shader_parameter("laterita_relieve", load(TEXTURA_LATERITA % "nor_gl"))
			_suelo.set_shader_parameter("con_laterita", true)
	return _suelo


## Los límites del paso y de la arena: paredes que no se ven.
func _crear_limites() -> void:
	var cortes := []
	for i in SENDERO.size():
		var antes: Vector3 = SENDERO[maxi(i - 1, 0)]
		var despues: Vector3 = SENDERO[mini(i + 1, SENDERO.size() - 1)]
		var avance := ((despues - antes) * Vector3(1.0, 0.0, 1.0)).normalized()
		var costado := avance.cross(Vector3.UP) * (ANCHOS[i] * 0.5)
		cortes.append([SENDERO[i] - costado, SENDERO[i] + costado])
	var pared := SurfaceTool.new()
	pared.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in cortes.size() - 1:
		var izquierda: Vector3 = cortes[i][0]
		var derecha: Vector3 = cortes[i][1]
		_tramo_de_pared(pared, izquierda, cortes[i + 1][0], derecha - izquierda)
		_tramo_de_pared(pared, derecha, cortes[i + 1][1], izquierda - derecha)
	_tramo_de_pared(pared, cortes[0][0], cortes[0][1], SENDERO[1] - SENDERO[0])
	# La arena, abierta hacia donde entra el sendero.
	var entrada := SENDERO[-1] - ARENA
	var hacia_la_entrada := atan2(entrada.x, entrada.z)
	var hueco := asin(ANCHOS[-1] * 0.5 / RADIO_ARENA)
	var pasos := 48
	for i in pasos:
		var desde := hacia_la_entrada + lerpf(hueco, TAU - hueco, float(i) / pasos)
		var hasta := hacia_la_entrada + lerpf(hueco, TAU - hueco, float(i + 1) / pasos)
		var a := _punto_de_la_arena(desde, RADIO_ARENA)
		_tramo_de_pared(pared, a, _punto_de_la_arena(hasta, RADIO_ARENA), ARENA - a)
	_solido("Limites", pared.commit(), null)


func _punto_de_la_arena(angulo: float, radio: float) -> Vector3:
	return ARENA + Vector3(sin(angulo), 0.0, cos(angulo)) * radio


## El agua marrón de la aguada y de la charca de la arena.
func _crear_agua() -> void:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.05
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	var relieve := NoiseTexture2D.new()
	relieve.noise = ruido
	relieve.seamless = true
	relieve.as_normal_map = true
	var agua := ShaderMaterial.new()
	agua.shader = load("res://shaders/agua.gdshader")
	agua.set_shader_parameter("es_rio", true)
	agua.set_shader_parameter("color_hondo", Color(0.2, 0.15, 0.09))
	agua.set_shader_parameter("color_orilla", Color(0.3, 0.23, 0.14))
	agua.set_shader_parameter("color_destello", Color(0.55, 0.4, 0.25))
	agua.set_shader_parameter("ruido", textura)
	agua.set_shader_parameter("ruido_relieve", relieve)
	var rio := PlaneMesh.new()
	rio.size = Vector2(TERRENO_HASTA.x - TERRENO_DESDE.x, ANCHO_RIO + 18.0)
	rio.subdivide_width = 1
	var plano := MeshInstance3D.new()
	plano.name = "Aguada"
	plano.mesh = rio
	plano.material_override = agua
	plano.position = Vector3(0.0, NIVEL_DEL_AGUA, Z_RIO)
	add_child(plano)
	var charca := CylinderMesh.new()
	charca.top_radius = RADIO_CHARCA + 0.8
	charca.bottom_radius = RADIO_CHARCA + 0.8
	charca.height = 0.02
	var plano_charca := MeshInstance3D.new()
	plano_charca.name = "Charca"
	plano_charca.mesh = charca
	plano_charca.material_override = agua
	plano_charca.position = LUGAR_CHARCA + Vector3.UP * NIVEL_AGUA_CHARCA
	add_child(plano_charca)
	# Un vado de piedras planas que asoman del agua, donde cruza el sendero.
	# Son sólidas desde el fondo: se cruza saltando de una a otra (antes eran
	# solo dibujo y el jugador las atravesaba).
	var piedras := _material_roca(1.5)
	for i in 9:
		var t := (i + 0.5) / 9.0
		var lugar := SENDERO[4].lerp(SENDERO[5], 0.25 + t * 0.5)
		lugar += Vector3(_azar.randf_range(-1.5, 1.5), 0.0, 0.0)
		var piedra := MeshInstance3D.new()
		var malla := SphereMesh.new()
		malla.radius = _azar.randf_range(0.45, 0.7)
		malla.height = malla.radius * 0.6
		piedra.mesh = malla
		piedra.material_override = piedras
		piedra.position = Vector3(lugar.x, NIVEL_DEL_AGUA - 0.02, lugar.z)
		add_child(piedra)
		var arriba := piedra.position.y + malla.height * 0.5
		var abajo := -PROFUNDIDAD_RIO - 0.3
		var cilindro := CylinderShape3D.new()
		cilindro.radius = malla.radius * 0.9
		cilindro.height = arriba - abajo
		var forma := CollisionShape3D.new()
		forma.shape = cilindro
		var cuerpo := StaticBody3D.new()
		cuerpo.name = "PiedraDelVado"
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		cuerpo.position = Vector3(lugar.x, (arriba + abajo) * 0.5, lugar.z)
		cuerpo.add_child(forma)
		add_child(cuerpo)


## La pista de tierra donde aterrizó el helicóptero: la manga de viento y la
## carpa del campamento.
func _crear_pista() -> void:
	var poste := Fabrica.cilindro(0.06, 5.0, Color(0.85, 0.85, 0.8), Vector3(8.5, 2.5, 238.0))
	add_child(poste)
	var manga := CylinderMesh.new()
	manga.top_radius = 0.12
	manga.bottom_radius = 0.32
	manga.height = 1.6
	var tela := MeshInstance3D.new()
	tela.mesh = manga
	tela.material_override = Fabrica.material(Color(0.95, 0.42, 0.12))
	tela.position = Vector3(9.3, 4.75, 238.0)
	tela.rotation_degrees = Vector3(0.0, 0.0, 80.0)
	add_child(tela)
	# Carpa de lona de dos aguas (era un cono de cuatro lados: parecía una
	# pirámide).
	var carpa := Campamento.carpa(Color(0.6, 0.55, 0.38), 3.4, 3.0, 2.2)
	add_child(carpa)
	carpa.global_position = Vector3(-8.0, altura(-8.0, 241.0), 241.0)
	carpa.rotation_degrees.y = 200.0


## El kopje: rocas redondas apiladas a un costado del sendero, rodeadas de
## pasto alto.
## La roca grande del kopje, que se trepa como las de la montaña: la cara
## mira al sendero y la roca sigue hacia afuera. Arriba, tres cartuchos.
func _crear_kopje_trepable() -> void:
	var tramo: int = KOPJE_TREPABLE[0]
	var pie := _al_costado(tramo, KOPJE_TREPABLE[1], KOPJE_TREPABLE[2])
	var afuera := (pie - SENDERO[tramo].lerp(SENDERO[tramo + 1], KOPJE_TREPABLE[1])) * Vector3(1, 0, 1)
	afuera = afuera.normalized()
	pie.y = altura(pie.x, pie.z)
	var roca := RocaTrepable.new()
	roca.name = "Kopje"
	add_child(roca)
	roca.look_at_from_position(pie, pie + afuera, Vector3.UP)
	roca.armar(ANCHO_KOPJE + 2.0, ANCHO_KOPJE - 1.0, ALTO_KOPJE, FONDO_KOPJE, _material_roca(3.0))
	_obstaculos.append(Vector4(pie.x + afuera.x * FONDO_KOPJE * 0.5, pie.z + afuera.z * FONDO_KOPJE * 0.5, ANCHO_KOPJE * 0.5, 0.0))
	var arriba := pie + afuera * FONDO_KOPJE * 0.5 + Vector3.UP * ALTO_KOPJE
	for j in BALAS_POR_PILA:
		var objeto := Recolectable.new()
		objeto.tipo = Recolectable.Tipo.BALA
		objeto.add_to_group("balas_sabana")
		add_child(objeto)
		objeto.global_position = arriba + Vector3(cos(TAU * j / BALAS_POR_PILA), 0.0, sin(TAU * j / BALAS_POR_PILA)) * 0.45


func _crear_kopje() -> void:
	var material := _material_roca(4.0)
	var centro := SENDERO[9].lerp(SENDERO[10], 0.55) + Vector3(-12.0, 0.0, 0.0)
	for i in ROCAS_KOPJE:
		var angulo := _azar.randf() * TAU
		var lejos := _azar.randf_range(0.0, 6.0)
		var radio := _azar.randf_range(1.2, 3.2) * (1.3 - lejos / 10.0)
		var lugar := centro + Vector3(cos(angulo), 0.0, sin(angulo)) * lejos
		lugar.y = altura(lugar.x, lugar.z) + radio * 0.35 + (2.0 - lejos * 0.3)
		_roca(lugar, Vector3(radio, radio * 0.75, radio * 0.9), material)
	# Unas sueltas a los dos lados del sendero.
	for i in 10:
		var tramo := _azar.randi_range(8, 10)
		var lugar := SENDERO[tramo].lerp(SENDERO[tramo + 1], _azar.randf())
		var lado := 1.0 if _azar.randf() < 0.5 else -1.0
		var sobre := _sobre_el_sendero(lugar.x, lugar.z)
		var costado := Vector3(_tramo[tramo].x, 0.0, _tramo[tramo].y).normalized().cross(Vector3.UP)
		lugar += costado * lado * (_ancho(sobre) * 0.5 + _azar.randf_range(-1.0, 3.0))
		var radio := _azar.randf_range(0.6, 1.4)
		lugar.y = altura(lugar.x, lugar.z) + radio * 0.2
		_roca(lugar, Vector3(radio, radio * 0.7, radio), material)


func _material_roca(metros: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(TEXTURA_ROCA % "diff")
	material.albedo_color = Color(1.0, 0.86, 0.72)
	material.normal_enabled = true
	material.normal_texture = load(TEXTURA_ROCA % "nor_gl")
	material.roughness_texture = load(TEXTURA_ROCA % "rough")
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE / metros
	return material


## Una roca del tamaño pedido (ancho, alto, fondo), centrada en "lugar":
## uno de los bloques de granito de Poly Haven estirado a esa medida, sólido.
## Sin el modelo, una esfera deformada.
func _roca(lugar: Vector3, tamano: Vector3, material: Material) -> void:
	var modelo := _malla_modelo(ROCAS[_azar.randi() % ROCAS.size()])
	if modelo != null:
		var propia := modelo.get_aabb().size
		var escala := tamano / Vector3(maxf(propia.x, 0.1), maxf(propia.y, 0.1), maxf(propia.z, 0.1))
		var base := Basis(Vector3.UP, _azar.randf() * TAU) * Basis.from_scale(escala)
		var pie := lugar - Vector3.UP * tamano.y * 0.6
		var cuerpo_roca := StaticBody3D.new()
		cuerpo_roca.collision_layer = Reglas.CAPA_MUNDO
		var instancia_roca := MeshInstance3D.new()
		instancia_roca.mesh = modelo
		instancia_roca.basis = base
		cuerpo_roca.add_child(instancia_roca)
		var puntos := PackedVector3Array()
		for punto in (_forma_de(modelo) as ConvexPolygonShape3D).points:
			puntos.append(base * punto)
		var convexa := ConvexPolygonShape3D.new()
		convexa.points = puntos
		var forma_roca := CollisionShape3D.new()
		forma_roca.shape = convexa
		cuerpo_roca.add_child(forma_roca)
		add_child(cuerpo_roca)
		cuerpo_roca.global_position = pie
		_obstaculos.append(Vector4(lugar.x, lugar.z, maxf(tamano.x, tamano.z), 0.0))
		return
	var esfera := SphereMesh.new()
	esfera.radial_segments = 14
	esfera.rings = 8
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var giro := Basis(Vector3.UP, _azar.randf() * TAU).scaled(tamano)
	mallas.append_from(esfera, 0, Transform3D(giro, Vector3.ZERO))
	var malla := mallas.commit()
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	var instancia := MeshInstance3D.new()
	instancia.mesh = malla
	instancia.material_override = material
	cuerpo.add_child(instancia)
	var forma := CollisionShape3D.new()
	forma.shape = malla.create_convex_shape()
	cuerpo.add_child(forma)
	add_child(cuerpo)
	cuerpo.global_position = lugar
	_obstaculos.append(Vector4(lugar.x, lugar.z, maxf(tamano.x, tamano.z), 0.0))


## Los termiteros del cubil: conos altos de tierra roja, a los dos lados del
## paso angosto.
func _crear_termiteros() -> void:
	var material := Fabrica.material_textura("arena", 0.4, Color(0.85, 0.45, 0.28))
	for i in TERMITEROS:
		var tramo := 6 + i % 3
		var lugar := SENDERO[tramo].lerp(SENDERO[tramo + 1], _azar.randf())
		var sobre := _sobre_el_sendero(lugar.x, lugar.z)
		var costado := Vector3(_tramo[tramo].x, 0.0, _tramo[tramo].y).normalized().cross(Vector3.UP)
		var lado := 1.0 if i % 2 == 0 else -1.0
		lugar += costado * lado * (_ancho(sobre) * 0.5 - _azar.randf_range(0.2, 1.5))
		var alto := _azar.randf_range(1.8, 3.4)
		var base := _azar.randf_range(1.0, 1.5)
		lugar.y = altura(lugar.x, lugar.z)
		var cono := CylinderMesh.new()
		cono.top_radius = base * 0.18
		cono.bottom_radius = base
		cono.height = alto
		cono.radial_segments = 10
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		var instancia := MeshInstance3D.new()
		instancia.mesh = cono
		instancia.material_override = material
		instancia.position.y = alto * 0.5 - 0.2
		instancia.rotation.z = _azar.randf_range(-0.08, 0.08)
		cuerpo.add_child(instancia)
		var forma := CollisionShape3D.new()
		forma.shape = cono.create_convex_shape()
		forma.position = instancia.position
		cuerpo.add_child(forma)
		# Con la textura de laterita: un montículo irregular con dos o tres
		# puntas, y el choque sale de esa misma malla (con el cono, más
		# angosto, el jugador y las hienas se metían adentro de los bultos).
		if ResourceLoader.exists(TEXTURA_LATERITA % "diff"):
			instancia.mesh = _malla_de_termitero(alto, base, i)
			instancia.material_override = _material_termitero()
			instancia.position.y = -0.2
			forma.shape = instancia.mesh.create_convex_shape(true, true)
			forma.position = instancia.position
		add_child(cuerpo)
		cuerpo.global_position = lugar
		_obstaculos.append(Vector4(lugar.x, lugar.z, base, 0.0))
	# Huesos tirados en el cubil.
	var hueso := Fabrica.material(Color(0.86, 0.82, 0.72))
	for i in 12:
		var tramo := 6 + i % 3
		var lugar := SENDERO[tramo].lerp(SENDERO[tramo + 1], _azar.randf())
		lugar += Vector3(_azar.randf_range(-3.0, 3.0), 0.0, _azar.randf_range(-3.0, 3.0))
		var pieza := Fabrica.cilindro(0.04, _azar.randf_range(0.3, 0.6), hueso.albedo_color)
		pieza.position = Vector3(lugar.x, altura(lugar.x, lugar.z) + 0.04, lugar.z)
		pieza.rotation = Vector3(PI / 2.0, _azar.randf() * TAU, 0.0)
		add_child(pieza)


## Un termitero de tierra roja: la punta principal y una o dos más bajas al
## costado, con el borde ondulado por ruido. El origen queda al pie.
func _malla_de_termitero(alto: float, base: float, semilla: int) -> ArrayMesh:
	var ruido := FastNoiseLite.new()
	ruido.seed = 300 + semilla
	ruido.frequency = 0.9
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var puntas := [[Vector3.ZERO, alto, base]]
	var giro := semilla * 2.1
	puntas.append([Vector3(cos(giro), 0.0, sin(giro)) * base * 0.55, alto * 0.62, base * 0.55])
	if semilla % 2 == 0:
		puntas.append([Vector3(cos(giro + 2.3), 0.0, sin(giro + 2.3)) * base * 0.6, alto * 0.42, base * 0.45])
	const ANILLOS := 12
	const LADOS := 20
	for punta: Array in puntas:
		var centro: Vector3 = punta[0]
		var alto_punta: float = punta[1]
		var radio: float = punta[2]
		var puntos: Array[PackedVector3Array] = []
		for a in ANILLOS + 1:
			var h := float(a) / ANILLOS
			var anillo := PackedVector3Array()
			# Una torre de barro: ancha y grumosa abajo, con contrafuertes que
			# suben y una punta roma (con el cono liso en punta parecían
			# pirámides naranjas).
			var r := radio * maxf(pow(1.0 - h, 0.55), 0.14)
			for l in LADOS:
				var angulo := TAU * l / LADOS
				var dir := Vector3(cos(angulo), 0.0, sin(angulo))
				# El primer anillo queda enterrado (sin borde que asome como tela).
				var p := centro + dir * r + Vector3.UP * (h * alto_punta if a > 0 else -0.5)
				# Bultos grandes y estrías verticales, como las de barro seco.
				var bulto := ruido.get_noise_3dv(p * 0.8) * 0.28 + ruido.get_noise_3dv(p * 2.6) * 0.08
				var estria := 0.16 * maxf(sin(angulo * 4.0 + semilla + ruido.get_noise_2d(p.y * 1.5, semilla) * 1.5), 0.0)
				p += dir * (bulto + estria) * radio * (1.0 - h * 0.5)
				# El anillo enterrado va más adentro: si el piso baja, la pared no
				# asoma como un borde de tela.
				if a == 0:
					p = centro + dir * radio * 0.7 + Vector3.DOWN * 0.5
				p.y += ruido.get_noise_3dv(p * 1.7) * 0.12 * h
				anillo.append(p)
			puntos.append(anillo)
		for a in ANILLOS:
			for l in LADOS:
				var m := (l + 1) % LADOS
				var a0: Vector3 = puntos[a][l]
				var a1: Vector3 = puntos[a][m]
				var b0: Vector3 = puntos[a + 1][l]
				var b1: Vector3 = puntos[a + 1][m]
				for v in [a0, b0, a1, a1, b0, b1]:
					mallas.set_uv(Vector2(v.x + v.z, v.y) / 2.0)
					mallas.add_vertex(v)
		# Tapa de arriba.
		var tope: Vector3 = centro + Vector3.UP * alto_punta * 1.04
		for l in LADOS:
			var m := (l + 1) % LADOS
			for v in [puntos[ANILLOS][l], tope, puntos[ANILLOS][m]]:
				mallas.set_uv(Vector2(v.x + v.z, v.y) / 2.0)
				mallas.add_vertex(v)
	# Con índices, las normales se promedian: superficie redondeada (sin
	# índices quedaba en facetas, como tela plegada).
	mallas.index()
	mallas.generate_normals()
	mallas.generate_tangents()
	return mallas.commit()


func _material_termitero() -> StandardMaterial3D:
	if not _mallas_cargadas.has("material_termitero"):
		var material := StandardMaterial3D.new()
		material.albedo_texture = load(TEXTURA_LATERITA % "diff")
		# Tierra roja apagada, no naranja (se veía como plástico).
		material.albedo_color = Color(0.85, 0.66, 0.55)
		material.normal_enabled = true
		material.normal_texture = load(TEXTURA_LATERITA % "nor_gl")
		material.roughness = 0.95
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE / 1.5
		_mallas_cargadas["material_termitero"] = material
	return _mallas_cargadas["material_termitero"]


## La arena del elefante: el baobab, las pilas de troncos (cobertura) y unas
## rocas.
func _crear_arena() -> void:
	var corteza := Fabrica.material_textura("corteza", 0.5, Color(0.72, 0.62, 0.55))
	var baobab := StaticBody3D.new()
	baobab.name = "Baobab"
	baobab.collision_layer = Reglas.CAPA_MUNDO
	add_child(baobab)
	baobab.global_position = LUGAR_BAOBAB
	var tronco := CylinderMesh.new()
	tronco.top_radius = RADIO_BAOBAB * 0.75
	tronco.bottom_radius = RADIO_BAOBAB
	tronco.height = 9.0
	tronco.radial_segments = 16
	var instancia := MeshInstance3D.new()
	instancia.mesh = tronco
	instancia.material_override = corteza
	instancia.position.y = 4.3
	baobab.add_child(instancia)
	# El baobab africano de Valery.Li (Sketchfab, CC-BY), de 13 m: el tronco
	# mide lo que el cilindro de choque. Sin el modelo, cilindro y ramas.
	var modelo := _malla_modelo("baobab")
	if modelo != null:
		instancia.mesh = modelo
		instancia.material_override = null
		instancia.position.y = -0.2
		instancia.rotation.y = 0.6
	var forma := CollisionShape3D.new()
	var cilindro := CylinderShape3D.new()
	cilindro.radius = RADIO_BAOBAB
	cilindro.height = 9.0
	forma.shape = cilindro
	forma.position.y = 4.5
	baobab.add_child(forma)
	var hojas := Fabrica.material(Color(0.33, 0.38, 0.16))
	for i in 7:
		var angulo := TAU * i / 7.0 + _azar.randf_range(-0.3, 0.3)
		var hacia := Vector3(cos(angulo), _azar.randf_range(0.6, 1.1), sin(angulo)).normalized()
		var largo := _azar.randf_range(2.5, 4.0)
		var rama := _rama(Vector3.UP * 8.4, Vector3.UP * 8.4 + hacia * largo, _azar.randf_range(0.25, 0.4), corteza)
		var mata := Fabrica.esfera(_azar.randf_range(0.9, 1.3), hojas.albedo_color, Vector3.UP * 8.4 + hacia * (largo + 0.4))
		mata.scale = Vector3(1.0, 0.55, 1.0)
		# (El azar se gasta igual con o sin el modelo: lo que se arma después
		# queda en el mismo lugar.)
		if modelo != null:
			rama.free()
			mata.free()
			continue
		baobab.add_child(rama)
		baobab.add_child(mata)
	_obstaculos.append(Vector4(LUGAR_BAOBAB.x, LUGAR_BAOBAB.z, RADIO_BAOBAB + 0.5, 0.0))
	# La cobertura son las pilas de troncos y el baobab (con rocas sueltas al
	# azar, el jugador quedaba trabado contra una mientras el elefante pisaba).
	for pila: Vector3 in PILAS_DE_TRONCOS:
		_pila_de_troncos(pila, corteza)


func _pila_de_troncos(lugar: Vector3, material: Material) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	add_child(cuerpo)
	cuerpo.global_position = lugar
	cuerpo.rotation.y = _azar.randf() * PI
	var filas := [[-0.45, 0.25], [0.45, 0.25], [0.0, 0.7]]
	for fila: Array in filas:
		var tronco := CylinderMesh.new()
		tronco.top_radius = 0.28
		tronco.bottom_radius = 0.3
		tronco.height = 3.2
		var instancia := MeshInstance3D.new()
		instancia.mesh = tronco
		instancia.material_override = material
		instancia.position = Vector3(fila[0], fila[1], 0.0)
		instancia.rotation.x = PI / 2.0
		cuerpo.add_child(instancia)
	cuerpo.add_child(Fabrica.colision_caja(Vector3(1.6, 1.0, 3.2), Vector3.UP * 0.5))
	_obstaculos.append(Vector4(lugar.x, lugar.z, 1.8, 0.0))


## Una rama: un cilindro de "desde" a "hasta".
func _rama(desde: Vector3, hasta: Vector3, radio: float, material: Material) -> MeshInstance3D:
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = radio * 0.6
	cilindro.bottom_radius = radio
	cilindro.height = desde.distance_to(hasta)
	cilindro.radial_segments = 8
	var instancia := MeshInstance3D.new()
	instancia.mesh = cilindro
	instancia.material_override = material
	instancia.transform = Transform3D(_base_hacia(hasta - desde), (desde + hasta) * 0.5)
	return instancia


## Base con el eje Y hacia "direccion" (para orientar cilindros).
func _base_hacia(direccion: Vector3) -> Basis:
	var y := direccion.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


## Acacias de copa plana fuera del paso, en tres formas que se repiten.
func _crear_acacias() -> void:
	var corteza := Fabrica.material_textura("corteza", 0.6, Color(0.5, 0.42, 0.36))
	var hojas := StandardMaterial3D.new()
	hojas.albedo_color = Color(0.36, 0.42, 0.17)
	hojas.roughness = 0.95
	hojas.backlight_enabled = true
	hojas.backlight = Color(0.25, 0.25, 0.05)
	var formas: Array[ArrayMesh] = []
	for i in 3:
		formas.append(_malla_de_acacia(corteza, hojas))
	var lugares: Array = [[], [], []]
	var puestas := 0
	var intentos := 0
	while puestas < ACACIAS and intentos < ACACIAS * 20:
		intentos += 1
		var x := _azar.randf_range(PLANTAS_DESDE.x + 4.0, TERRENO_HASTA.x - 4.0)
		var z := _azar.randf_range(PLANTAS_DESDE.y + 4.0, TERRENO_HASTA.y - 4.0)
		var afuera := _fuera_del_recorrido(x, z)
		if afuera < 2.0 or afuera > 45.0 or absf(z - z_del_rio(x)) < ANCHO_RIO * 0.5 + 2.0:
			continue
		# Ninguna en el camino por donde se va el 4x4 (lo atravesaba).
		if absf(x - LUGAR_4X4.x) < 6.0 and z < LUGAR_4X4.z + 4.0:
			continue
		var escala := _azar.randf_range(0.8, 1.3)
		var giro := Basis(Vector3.UP, _azar.randf() * TAU).scaled(Vector3.ONE * escala)
		lugares[puestas % 3].append(Transform3D(giro, Vector3(x, altura(x, z) - 0.1, z)))
		puestas += 1
	# Con el modelo de Sketchfab (7 m de alto): achicado para que la copa
	# quede a 5 o 6 m, y en tres proporciones (normal, más chata y ancha, más
	# alta y angosta) para que no se vean todas iguales.
	var acacia := _malla_modelo("acacia")
	if acacia != null:
		var proporciones := [Vector3(0.75, 0.75, 0.75), Vector3(0.85, 0.6, 0.85), Vector3(0.62, 0.82, 0.62)]
		for i in 3:
			var achicadas: Array[Transform3D] = []
			for lugar: Transform3D in lugares[i]:
				achicadas.append(Transform3D(lugar.basis * Basis.from_scale(proporciones[i]), lugar.origin))
			_sembrar(acacia, achicadas, "Acacias%d" % i, true, DISTANCIA_ACACIAS, "")
		return
	for i in 3:
		var instancias := MultiMesh.new()
		instancias.transform_format = MultiMesh.TRANSFORM_3D
		instancias.mesh = formas[i]
		instancias.instance_count = lugares[i].size()
		for k in lugares[i].size():
			instancias.set_instance_transform(k, lugares[i][k])
		var multi := MultiMeshInstance3D.new()
		multi.name = "Acacias%d" % i
		multi.multimesh = instancias
		add_child(multi)


## Una acacia: tronco inclinado que se abre en ramas y una copa plana y ancha.
func _malla_de_acacia(corteza: Material, hojas: Material) -> ArrayMesh:
	var tronco := SurfaceTool.new()
	tronco.begin(Mesh.PRIMITIVE_TRIANGLES)
	var alto := _azar.randf_range(3.5, 5.0)
	var inclinado := Vector3(_azar.randf_range(-0.6, 0.6), alto, _azar.randf_range(-0.6, 0.6))
	_cilindro_en(tronco, Vector3.ZERO, inclinado, 0.22, 0.14)
	var copa := SurfaceTool.new()
	copa.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ancho := _azar.randf_range(3.0, 4.5)
	for i in 4:
		var angulo := TAU * i / 4.0 + _azar.randf_range(-0.4, 0.4)
		var punta := inclinado + Vector3(cos(angulo) * ancho * 0.6, _azar.randf_range(0.8, 1.4), sin(angulo) * ancho * 0.6)
		_cilindro_en(tronco, inclinado, punta, 0.12, 0.05)
		var esfera := SphereMesh.new()
		esfera.radial_segments = 12
		esfera.rings = 6
		var tamano := Vector3(ancho * 0.7, 0.45, ancho * 0.7)
		copa.append_from(esfera, 0, Transform3D(Basis.from_scale(tamano), punta + Vector3.UP * 0.25))
	var malla := tronco.commit()
	copa.generate_normals()
	copa.commit(malla)
	malla.surface_set_material(0, corteza)
	malla.surface_set_material(1, hojas)
	return malla


func _cilindro_en(mallas: SurfaceTool, desde: Vector3, hasta: Vector3, radio_abajo: float, radio_arriba: float) -> void:
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = radio_arriba
	cilindro.bottom_radius = radio_abajo
	cilindro.height = desde.distance_to(hasta)
	cilindro.radial_segments = 7
	cilindro.rings = 1
	mallas.append_from(cilindro, 0, Transform3D(_base_hacia(hasta - desde), (desde + hasta) * 0.5))


## Matas de pasto seco por toda la sabana, y pasto alto en el kopje.
func _crear_pasto() -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/hierba_seca.gdshader")
	var bajas: Array[Transform3D] = []
	var altas: Array[Transform3D] = []
	var intentos := 0
	while bajas.size() < MATAS_DE_PASTO and intentos < MATAS_DE_PASTO * 6:
		intentos += 1
		var x := _azar.randf_range(PLANTAS_DESDE.x, TERRENO_HASTA.x)
		var z := _azar.randf_range(PLANTAS_DESDE.y, TERRENO_HASTA.y)
		var sobre := _sobre_el_sendero(x, z)
		if sobre["distancia"] < ANCHO_SENDERO or _fuera(sobre, x, z) > 30.0 or en_el_rio(x, z):
			continue
		if Vector2(x - ARENA.x, z - ARENA.z).length() < RADIO_ARENA - 2.0:
			continue
		var escala := _azar.randf_range(0.5, 0.9)
		bajas.append(Transform3D(Basis(Vector3.UP, _azar.randf() * TAU).scaled(Vector3(escala * 1.3, escala, escala * 1.3)), Vector3(x, altura(x, z), z)))
	# El pasto alto: alrededor del kopje, también dentro del paso (las leonas
	# se esconden ahí).
	while altas.size() < MATAS_ALTAS:
		var tramo := 8 + _azar.randi_range(0, 2)
		var lugar := SENDERO[tramo].lerp(SENDERO[tramo + 1], _azar.randf())
		lugar += Vector3(_azar.randf_range(-12.0, 12.0), 0.0, _azar.randf_range(-6.0, 6.0))
		if _sobre_el_sendero(lugar.x, lugar.z)["distancia"] < ANCHO_SENDERO * 0.5:
			continue
		var escala := _azar.randf_range(1.2, 1.6)
		altas.append(Transform3D(Basis(Vector3.UP, _azar.randf() * TAU).scaled(Vector3(escala, escala, escala)), Vector3(lugar.x, altura(lugar.x, lugar.z), lugar.z)))
	for grupo in [bajas, altas]:
		var cruz := _malla_de_mata(material)
		var instancias := MultiMesh.new()
		instancias.transform_format = MultiMesh.TRANSFORM_3D
		instancias.mesh = cruz
		instancias.instance_count = grupo.size()
		for k in grupo.size():
			instancias.set_instance_transform(k, grupo[k])
		var multi := MultiMeshInstance3D.new()
		multi.name = "Pasto" if grupo == bajas else "PastoAlto"
		multi.multimesh = instancias
		multi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		multi.visibility_range_end = 90.0
		add_child(multi)


## Dos láminas cruzadas de 1,2 m de ancho y 1 m de alto, paradas en el piso.
func _malla_de_mata(material: Material) -> ArrayMesh:
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	for giro in [0.0, PI / 2.0, PI / 4.0]:
		var lamina := QuadMesh.new()
		lamina.size = Vector2(1.2, 1.0)
		lamina.center_offset = Vector3(0.0, 0.5, 0.0)
		mallas.append_from(lamina, 0, Transform3D(Basis(Vector3.UP, giro), Vector3.ZERO))
	var malla := mallas.commit()
	malla.surface_set_material(0, material)
	return malla


## Arbustos y arbolitos sueltos (Poly Haven, de la colección Namaqualand)
## fuera del paso, sin chocar: dan altura y verde entre el pasto seco. Con su
## propio azar para no mover lo que se arma después.
func _crear_arbustos() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA + 7
	var fraccion: float = Calidad.actual()["plantas"]
	for arbusto: Array in ARBUSTOS:
		var malla := _malla_modelo(arbusto[0])
		if malla == null:
			continue
		var lugares: Array[Transform3D] = []
		var intentos := 0
		while lugares.size() < int(arbusto[1] * fraccion) and intentos < 4000:
			intentos += 1
			var x := azar.randf_range(PLANTAS_DESDE.x + 2.0, TERRENO_HASTA.x - 2.0)
			var z := azar.randf_range(PLANTAS_DESDE.y + 2.0, TERRENO_HASTA.y - 2.0)
			var sobre := _sobre_el_sendero(x, z)
			if sobre["distancia"] < ANCHO_SENDERO * 1.5 or _fuera(sobre, x, z) > 40.0 or en_el_rio(x, z):
				continue
			if Vector2(x - ARENA.x, z - ARENA.z).length() < RADIO_ARENA + 2.0:
				continue
			var escala := azar.randf_range(arbusto[2], arbusto[3])
			var giro := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * escala)
			lugares.append(Transform3D(giro, Vector3(x, altura(x, z) - 0.05, z)))
		_sembrar(malla, lugares, "Arbustos_" + arbusto[0], false, 0.0, "plantas")


## La malla de un modelo de MODELOS, con las hojas preparadas (recorte de
## transparencia y de las dos caras). Null si el archivo no está.
func _malla_modelo(nombre: String) -> Mesh:
	if _mallas_cargadas.has(nombre):
		return _mallas_cargadas[nombre]
	var malla: Mesh = null
	if ResourceLoader.exists(MODELOS[nombre]):
		var escena: Node = (load(MODELOS[nombre]) as PackedScene).instantiate()
		var instancias := escena.find_children("*", "MeshInstance3D", true, false)
		if not instancias.is_empty():
			malla = (instancias[0] as MeshInstance3D).mesh
			for i in malla.get_surface_count():
				var material := malla.surface_get_material(i) as BaseMaterial3D
				# Algunas hojas llegan opacas del glTF (y se ven cuadrados
				# blancos): se reconocen también por el nombre del material.
				var es_hoja := false
				if material:
					for palabra in ["leaf", "leaves", "branch", "twig"]:
						es_hoja = es_hoja or palabra in material.resource_name.to_lower()
				# Nada es metálico en la sabana (con el mapa de metal de las
				# hojas reflejaban el cielo y se veían blancas).
				if material:
					material.metallic = 0.0
					material.metallic_texture = null
				if material and (es_hoja or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED):
					# Hojas mate: con el brillo del modelo, el sol bajo las
					# ponía blancas.
					material.roughness = 1.0
					material.roughness_texture = null
					material.normal_enabled = false
					material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
					material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					material.alpha_scissor_threshold = 0.4
					material.cull_mode = BaseMaterial3D.CULL_DISABLED
		escena.free()
	_mallas_cargadas[nombre] = malla
	return malla


## La forma convexa de una malla (una por malla).
func _forma_de(malla: Mesh) -> Shape3D:
	var clave := "forma_%d" % malla.get_instance_id()
	if not _mallas_cargadas.has(clave):
		_mallas_cargadas[clave] = malla.create_convex_shape(true, true)
	return _mallas_cargadas[clave]


## Siembra una malla en los lugares dados, en celdas de 40 m (cada celda se
## recorta fuera de cámara y de lejos). Con grupo "plantas", Calidad decide
## hasta dónde se ven; si no, "distancia".
func _sembrar(malla: Mesh, lugares: Array[Transform3D], nombre: String, sombras: bool, distancia: float, grupo: String) -> void:
	var celdas := {}
	for lugar in lugares:
		var celda := Vector2i(floori(lugar.origin.x / 40.0), floori(lugar.origin.z / 40.0))
		if not celdas.has(celda):
			celdas[celda] = []
		celdas[celda].append(lugar)
	for celda: Vector2i in celdas:
		var centro := Vector3((celda.x + 0.5) * 40.0, 0.0, (celda.y + 0.5) * 40.0)
		var en_celda: Array = celdas[celda]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = malla
		multi.instance_count = en_celda.size()
		for k in en_celda.size():
			var lugar: Transform3D = en_celda[k]
			lugar.origin -= centro
			multi.set_instance_transform(k, lugar)
		var instancia := MultiMeshInstance3D.new()
		instancia.name = "%s_%d_%d" % [nombre, celda.x, celda.y]
		instancia.multimesh = multi
		instancia.position = centro
		if not sombras:
			instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if grupo != "":
			instancia.add_to_group(grupo)
			instancia.visibility_range_end = Calidad.actual()["distancia_plantas"]
		elif distancia > 0.0:
			instancia.visibility_range_end = distancia
		add_child(instancia)


## La señal de la arena: un mástil con bandera junto al baobab, para
## encontrarla de lejos (la brújula apunta ahí).
func _crear_meta() -> void:
	_meta = Node3D.new()
	_meta.name = "Meta"
	# Al pie del baobab (en el medio de la arena quedaba detrás del elefante
	# y la luz parecía su ojo).
	_meta.position = LUGAR_BAOBAB + (ARENA - LUGAR_BAOBAB).normalized() * (RADIO_BAOBAB + 1.0)
	add_child(_meta)
	# De día no hay antorchas ni luces (pedido de Ed, 7/12): un mástil con
	# una bandera roja que se ve de lejos contra el pasto seco.
	_meta.add_child(Fabrica.cilindro(0.07, 5.0, Color(0.42, 0.3, 0.18), Vector3.UP * 2.5))
	var asta := Node3D.new()
	asta.position = Vector3.UP * 4.4
	_meta.add_child(asta)
	asta.add_child(Fabrica.caja(Vector3(0.03, 0.9, 1.4), Color(0.75, 0.12, 0.08), Vector3(0.0, 0.0, 0.72)))
	var tween := asta.create_tween().set_loops()
	tween.tween_property(asta, "rotation:y", 0.25, 1.1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(asta, "rotation:y", -0.15, 1.3).set_trans(Tween.TRANS_SINE)


# --- El elefante, el tesoro y el 4x4 ------------------------------------------


func _crear_elefante() -> void:
	_elefante = Elefante.new()
	_elefante.name = "Elefante"
	_elefante.objetivo = _jugador
	_elefante.centro_zona = ARENA
	_elefante.radio_zona = RADIO_ARENA
	add_child(_elefante)
	_elefante.global_position = LUGAR_ELEFANTE
	_elefante.rotation.y = Fabrica.angulo_hacia(SENDERO[-1] - LUGAR_ELEFANTE)
	_elefante.desperto.connect(_al_despertar_elefante)
	_elefante.se_durmio.connect(_al_dormirse_elefante)
	_elefante.vida_cambiada.connect(_hud.actualizar_gorila)
	_elefante.murio.connect(_al_vencer_elefante)


func _al_despertar_elefante() -> void:
	_pelea = true
	if not _punto_de_control:
		_punto_de_control = true
		Partida.punto_de_control("sabana", _jugador.puntos, _jugador.corazones, _jugador.balas)
	if ResourceLoader.load_threaded_get_status(Cofre.MODELO) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(Cofre.MODELO)
	_hud.mostrar_gorila(true, "Elefante")
	_hud.actualizar_gorila(_elefante.vida, _elefante.vida_max)
	_hud.apuntar_a(_elefante)
	_hud.mostrar_aviso("¡El elefante! Agachate ante el chorro, correte de los troncos y alejate si se para", 5.0)


func _al_dormirse_elefante() -> void:
	_pelea = false
	_hud.mostrar_gorila(false)
	_hud.apuntar_a(_meta)


func _al_vencer_elefante(_enemigo: Enemigo) -> void:
	_pelea = false
	_jugador.sumar_puntos(Reglas.PUNTOS["elefante"])
	_hud.mostrar_puntos_ganados(Reglas.PUNTOS["elefante"])
	_hud.mostrar_gorila(false)
	_hud.mostrar_aviso("¡Venciste al elefante! Agarrá el tesoro al pie del baobab", 5.0)
	var cofre := Cofre.new()
	cofre.name = "Cofre"
	cofre.abierto.connect(_al_abrir_cofre)
	add_child(cofre)
	cofre.global_position = _lugar_del_cofre()
	cofre.look_at(ARENA, Vector3.UP, true)
	_meta.queue_free()
	_hud.apuntar_a(cofre)


## Al pie del baobab, del lado de la arena; si el jugador está parado ahí, un
## poco más allá (el cofre es sólido).
func _lugar_del_cofre() -> Vector3:
	var hacia_la_arena := (ARENA - LUGAR_BAOBAB) * Vector3(1, 0, 1)
	# A 4,5 m del tronco: más cerca, yendo del cofre al 4x4 se quedaba
	# trabado contra el baobab.
	var lugar := LUGAR_BAOBAB + hacia_la_arena.normalized() * (RADIO_BAOBAB + 4.5)
	if (_jugador.global_position - lugar).length() < 1.5:
		lugar += hacia_la_arena.normalized().cross(Vector3.UP) * 2.5
	lugar.y = altura(lugar.x, lugar.z)
	return lugar


func _al_abrir_cofre() -> void:
	_land_rover.arrancar()
	_hud.apuntar_a(_land_rover)
	_hud.mostrar_aviso("¡Tenés el tesoro! El 4x4 prendió las luces: subite", 5.0)


## El 4x4 espera apagado en el borde norte de la arena, mirando a la salida.
## El helicóptero rojo que los trajo de la montaña queda estacionado al lado
## de la llegada, con el rotor frenando de a poco (no se puede subir).
func _crear_helicoptero_llegada() -> void:
	var helicoptero := Helicoptero.new()
	helicoptero.name = "HelicopteroLlegada"
	helicoptero.modelo = Helicoptero.Modelo.ROJO
	var adelante := (SENDERO[1] - SENDERO[0]) * Vector3(1, 0, 1)
	var lugar := INICIO + adelante.normalized().cross(Vector3.UP) * LADO_HELICOPTERO - adelante.normalized() * 4.0
	lugar.y = altura(lugar.x, lugar.z)
	helicoptero.piso_debajo = lugar.y
	helicoptero.levantar_polvo = func(punto: Vector3, hacia: Vector3, cuanto: float) -> void:
		Efectos.polvareda(self, punto, hacia * 2.0, cuanto * 0.5)
	add_child(helicoptero)
	helicoptero.global_position = lugar
	helicoptero.rotation.y = Fabrica.angulo_hacia(adelante)
	helicoptero._subida.monitoring = false
	helicoptero._girando = 1.0
	helicoptero.arrancar(false)


func _crear_land_rover() -> void:
	_land_rover = LandRover.new()
	_land_rover.name = "LandRover"
	add_child(_land_rover)
	_land_rover.global_position = LUGAR_4X4 + Vector3.UP * altura(LUGAR_4X4.x, LUGAR_4X4.z)
	_land_rover.rotation.y = Fabrica.angulo_hacia(LUGAR_4X4 - ARENA)
	_land_rover.abordado.connect(_victoria, CONNECT_DEFERRED)
	_land_rover.falta_oro.connect(_hud.mostrar_aviso.bind("Primero vencé al elefante y agarrá el tesoro", 3.0))
	_obstaculos.append(Vector4(LUGAR_4X4.x, LUGAR_4X4.z, 3.0, 0.0))


# --- Animales ---------------------------------------------------------------


func _crear_animales() -> void:
	Animal.a_la_vez = Ajustes.numero("atacan_a_la_vez") + ATACAN_DE_MAS
	for jauria: Array in JAURIAS:
		var centro := SENDERO[jauria[0]].lerp(SENDERO[jauria[0] + 1], jauria[1])
		var giro := _azar.randf() * TAU
		var cuantas: int = jauria[2]
		for i in cuantas:
			var angulo := giro + TAU * i / float(cuantas)
			_animal("hiena", centro + Vector3(sin(angulo), 0.0, cos(angulo)) * RADIO_JAURIA, _azar.randf() * TAU)
	for hipo: Array in HIPOPOTAMOS:
		var lugar := _al_costado(hipo[0], hipo[1], hipo[2])
		if hipo[3]:
			lugar.z = z_del_rio(lugar.x) + _azar.randf_range(-2.0, 2.0)
		var animal := _animal("hipopotamo", lugar, PI * 0.5 * signf(hipo[2]))
		animal.casa = lugar
		animal.correa = CORREA_HIPOPOTAMO
		animal.en_el_agua = hipo[3]
	for leona: Array in LEONAS:
		var lugar := _al_costado(leona[0], leona[1], leona[2])
		_animal("leona", lugar, Fabrica.angulo_hacia(SENDERO[leona[0]] - lugar))
	var lugar_leon := _al_costado(LEON[0], LEON[1], LEON[2])
	_animal("leon", lugar_leon, Fabrica.angulo_hacia(SENDERO[LEON[0]] - lugar_leon))


## Un punto a "metros" del medio del sendero (negativo: a la izquierda).
func _al_costado(tramo: int, parte: float, metros: float) -> Vector3:
	var punto := SENDERO[tramo].lerp(SENDERO[tramo + 1], parte)
	var adelante := (SENDERO[tramo + 1] - SENDERO[tramo]) * Vector3(1, 0, 1)
	return punto + adelante.normalized().cross(Vector3.UP) * metros


func _animal(especie: String, lugar: Vector3, giro: float) -> Animal:
	var animal := Animal.new()
	animal.especie = especie
	animal.objetivo = _jugador
	animal.murio.connect(_al_vencer_animal)
	animal.agua = _agua_en
	add_child(animal)
	lugar.y = altura(lugar.x, lugar.z) + 0.1
	animal.global_position = lugar
	animal.rotation.y = giro
	return animal


# --- Objetos ----------------------------------------------------------------


func _crear_objetos() -> void:
	var balas := Dificultad.objetos(PILAS_DE_BALAS.size() * BALAS_POR_PILA)
	for i in PILAS_DE_BALAS.size():
		var base := _lugar_de_objeto(PILAS_DE_BALAS[i], 1.0 if i % 2 == 0 else -1.0)
		var en_esta := Dificultad.por_pila(balas, PILAS_DE_BALAS.size(), i)
		for j in en_esta:
			var corrida := Vector3(cos(TAU * j / en_esta), 0.0, sin(TAU * j / en_esta)) * 0.45
			_objeto(Recolectable.Tipo.BALA, base + corrida, "balas_sabana")
	var cuantos := mini(Dificultad.objetos(maxi(Ajustes.numero("corazones_camino") - 1, 0)), LUGARES_DE_CORAZONES.size())
	for i in cuantos:
		var lugar: Array = LUGARES_DE_CORAZONES[int((i + 0.5) / cuantos * LUGARES_DE_CORAZONES.size())]
		_objeto(Recolectable.Tipo.CORAZON, _lugar_de_objeto(lugar, -1.0 if i % 2 == 0 else 1.0), "corazones_sabana")


func _lugar_de_objeto(lugar: Array, lado: float) -> Vector3:
	var tramo: int = lugar[0]
	var punto := SENDERO[tramo].lerp(SENDERO[tramo + 1], lugar[1])
	var adelante := (SENDERO[tramo + 1] - SENDERO[tramo]) * Vector3(1, 0, 1)
	punto += adelante.normalized().cross(Vector3.UP) * lado * COSTADO_OBJETOS
	return punto


func _objeto(tipo: Recolectable.Tipo, lugar: Vector3, grupo: String) -> void:
	var objeto := Recolectable.new()
	objeto.tipo = tipo
	objeto.add_to_group(grupo)
	add_child(objeto)
	lugar.y = maxf(altura(lugar.x, lugar.z), NIVEL_DEL_AGUA if en_el_rio(lugar.x, lugar.z) else -INF)
	objeto.global_position = lugar


func _reponer_objetos_de_la_arena(delta: float) -> void:
	_espera_balas -= delta
	_espera_corazon -= delta
	if _espera_balas <= 0.0:
		_espera_balas = ESPERA_REPONER_BALAS
		if get_tree().get_nodes_in_group("balas_arena").size() < BALAS_ARENA_MINIMO:
			for i in BALAS_POR_REPOSICION:
				_objeto_en_la_arena(Recolectable.Tipo.BALA)
	if _espera_corazon <= 0.0:
		_espera_corazon = ESPERA_REPONER_CORAZON
		if get_tree().get_nodes_in_group("corazones_arena").is_empty():
			_objeto_en_la_arena(Recolectable.Tipo.CORAZON)


## Un lugar al azar de la arena, lejos del baobab, la charca, los troncos y
## el 4x4.
func _objeto_en_la_arena(tipo: Recolectable.Tipo) -> void:
	var lugar := ARENA
	for intento in 20:
		var angulo := _azar_arena.randf() * TAU
		lugar = ARENA + Vector3(cos(angulo), 0.0, sin(angulo)) * _azar_arena.randf_range(4.0, RADIO_ARENA - 3.0)
		if _lugar_libre(lugar, 1.0) and lugar.distance_to(LUGAR_CHARCA) > RADIO_CHARCA + 1.5 and lugar.distance_to(LUGAR_4X4) > 5.0:
			break
	var es_bala := tipo == Recolectable.Tipo.BALA
	_objeto(tipo, lugar, "balas_arena" if es_bala else "corazones_arena")


## Si en ese lugar no hay una roca, un termitero, el baobab o troncos.
func _lugar_libre(lugar: Vector3, margen: float) -> bool:
	for obstaculo in _obstaculos:
		if Vector2(lugar.x - obstaculo.x, lugar.z - obstaculo.y).length() < obstaculo.z + margen:
			return false
	return true


# --- Geometría --------------------------------------------------------------


func _tramo_de_pared(mallas: SurfaceTool, desde: Vector3, hasta: Vector3, adentro: Vector3) -> void:
	var abajo := Vector3.DOWN * (PROFUNDIDAD_PARED + PROFUNDIDAD_RIO)
	var arriba := Vector3.UP * ALTO_PARED
	_cuadro(mallas, desde + abajo, hasta + abajo, hasta + arriba, desde + arriba, adentro)


func _cuadro(mallas: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, frente: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var esquinas := [a, b, c, d]
	if normal.dot(frente) < 0.0:
		normal = -normal
		esquinas = [a, d, c, b]
	for indice in [0, 1, 2, 0, 2, 3]:
		mallas.set_normal(normal)
		mallas.add_vertex(esquinas[indice])


func _solido(nombre: String, malla: Mesh, material: Material) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	if material != null:
		var instancia := MeshInstance3D.new()
		instancia.mesh = malla
		instancia.material_override = material
		cuerpo.add_child(instancia)
	var forma := malla.create_trimesh_shape()
	forma.backface_collision = true
	var colision := CollisionShape3D.new()
	colision.shape = forma
	cuerpo.add_child(colision)
	add_child(cuerpo)
	return cuerpo


## El agua del río (ver Jugador.agua).
func _agua_en(x: float, z: float) -> float:
	# El río, hasta donde llega el agua (no un ancho fijo: en las orillas la
	# zanja sigue bajo el agua), y la charca de la arena del elefante.
	# (Donde el piso queda más alto que el agua el jugador no frena: ver Jugador.)
	if absf(z - z_del_rio(x)) < ANCHO_RIO * 0.5 + 9.0:
		return NIVEL_DEL_AGUA
	if Vector2(x - LUGAR_CHARCA.x, z - LUGAR_CHARCA.z).length() < RADIO_CHARCA + 0.8:
		return NIVEL_AGUA_CHARCA
	return -INF
