extends Node3D
## Nivel 2: la montaña. Se llega en el barco, con el oro de la isla.
## El recorrido sigue el mapa de arte-concepto/mapa-nivel-2-montana.png:
## orilla, bosque, tres escalones de roca, cornisa sobre el barranco, pared,
## puente colgante sobre la quebrada y cima. Corre de sur a norte (hacia -Z) y
## después hacia el este.
## Los escalones y la pared son rocas que se pasan trepando (RocaTrepable).
## En el bosque hay manadas de lobos, en las terrazas cabras y en el aire
## águilas. En la cima duerme el yeti: vencido, deja el cofre, y con el tesoro
## llega el helicóptero que termina la partida.

## Qué hay en cada tramo del sendero (del punto i al i + 1).
enum Zona { ORILLA, BOSQUE, ESCALON, TERRAZA, CORNISA, PARED, PUENTE }

## Por dónde pasa el medio del sendero, de la orilla a la entrada de la cima:
## unos 390 m de recorrido y 51 m de subida.
const SENDERO: Array[Vector3] = [
	Vector3(0.0, 0.0, 190.0),  # 0: la orilla, donde quedó el barco
	Vector3(0.0, 0.0, 176.0),  # 1: empieza el bosque
	Vector3(0.0, 3.0, 156.0),
	Vector3(14.0, 6.0, 130.0),
	Vector3(-8.0, 9.0, 104.0),
	Vector3(10.0, 12.0, 78.0),
	Vector3(-4.0, 14.0, 54.0),
	Vector3(2.0, 15.0, 42.0),  # 7: pie del primer escalón
	Vector3(2.0, 20.0, 34.0),
	Vector3(-2.0, 20.0, 20.0),  # 9: pie del segundo
	Vector3(-2.0, 25.0, 12.0),
	Vector3(-6.0, 25.0, -2.0),  # 11: pie del tercero
	Vector3(-6.0, 30.0, -10.0),
	Vector3(-2.0, 30.0, -24.0),  # 13: empieza la cornisa
	Vector3(5.0, 30.7, -31.0),
	Vector3(12.0, 31.4, -38.0),
	Vector3(19.0, 32.1, -45.0),
	Vector3(26.0, 33.0, -52.0),  # 17: fin de la cornisa
	Vector3(32.0, 33.0, -62.0),  # 18: pie de la pared
	Vector3(32.0, 51.0, -88.0),  # 19: arriba de la pared
	Vector3(36.0, 51.0, -102.0),  # 20: cabecera del puente
	Vector3(80.0, 51.0, -120.0),  # 21: la otra cabecera
	Vector3(92.0, 51.0, -125.0),  # 22: entrada a la cima
]
const ZONAS: Array[Zona] = [
	Zona.ORILLA, Zona.BOSQUE, Zona.BOSQUE, Zona.BOSQUE, Zona.BOSQUE, Zona.BOSQUE, Zona.BOSQUE,
	Zona.ESCALON, Zona.TERRAZA, Zona.ESCALON, Zona.TERRAZA, Zona.ESCALON, Zona.TERRAZA,
	Zona.CORNISA, Zona.CORNISA, Zona.CORNISA, Zona.CORNISA, Zona.TERRAZA, Zona.PARED, Zona.TERRAZA,
	Zona.PUENTE, Zona.TERRAZA,
]
## Ancho del paso en cada punto: lo que queda libre entre los límites
## (invisibles: a los costados se ven la ladera, las rocas y el barranco).
## Ancho en el bosque y justo en el puente. La cornisa (unos 40 m) se angosta
## y se abre entre 2 y 10 m.
const ANCHO_PASO := 18.0
const ANCHOS: Array[float] = [
	18.0, 18.0, 18.0, 18.0, 18.0, 18.0, 18.0, 16.0, 16.0, 16.0, 16.0, 16.0, 16.0,
	10.0, 3.0, 8.0, 2.0, 10.0, 14.0, 12.0, 3.2, 3.2, 8.0,
]
## Cuánto sube la ladera (a la izquierda del que sube) y cuánto cae el barranco
## (a la derecha) por cada metro que uno se aleja del paso, en cada punto:
## suave en la orilla y el bosque, a pique en la cornisa.
const LADERA: Array[float] = [
	0.25, 0.3, 0.45, 0.55, 0.6, 0.6, 0.6, 0.5, 0.5, 0.5, 0.6, 0.6, 0.8,
	1.8, 3.0, 3.0, 3.0, 2.0, 1.5, 0.6, 0.5, 0.4, 0.3,
]
const BARRANCO: Array[float] = [
	0.2, 0.25, 0.3, 0.35, 0.4, 0.4, 0.45, 0.5, 0.6, 0.6, 0.7, 0.7, 0.9,
	1.8, 3.0, 3.0, 3.0, 2.5, 2.0, 2.0, 2.0, 1.5, 1.2,
]
## Los escalones y la pared: el sendero sube de golpe en el medio del tramo y
## ahí va una roca trepable. La cara queda FRENTE_ROCA antes del salto y la
## roca sigue FONDO_ROCA hacia adentro (tapa la rampa que deja la grilla del
## terreno, que como mucho ocupa una celda a cada lado del salto).
const FRENTE_ROCA := 2.5
const FONDO_ROCA := 5.0
## Cuánto más ancha que el paso es la roca (lo que sobra es adorno) y cuánto
## menos que el paso mide la parte por donde se trepa.
const SOBRA_ROCA := 10.0
const MARGEN_ROCA := 1.0
## La roca sobresale apenas del terreno de arriba, para que no titilen juntos.
const REBORDE_ROCA := 0.04
## La huella pisada en la nieve, en el medio del paso.
const ANCHO_SENDERO := 6.0
const INICIO := Vector3(0.0, 0.0, 184.0)
const RADIO_CIMA := 17.0
## El centro de la cima queda en la línea del último tramo del sendero.
const CIMA := Vector3(107.7, 51.0, -131.5)
## Los límites invisibles que encierran el paso y la cima.
const ALTO_PARED := 4.0
const PROFUNDIDAD_PARED := 1.0
## La plataforma de roca donde se posa el helicóptero: desde el centro de la
## cima, al costado (no del lado por donde se llega ni donde cae el yeti), y
## cuánto sobresale del piso.
const LUGAR_PLATAFORMA := Vector3(-3.5, 0.0, -8.5)
const ALTO_PLATAFORMA := 0.35
const RADIO_PLATAFORMA := {Helicoptero.Modelo.AS350: 6.0, Helicoptero.Modelo.AW101: 9.0, Helicoptero.Modelo.ROJO: 6.0}
## Ancho del borde en rampa de la plataforma (19° de pendiente: se sube caminando).
const BORDE_PLATAFORMA := 1.0
## Cuánto tarda en bajar el helicóptero y en irse con el jugador.
const SEGUNDOS_ATERRIZAJE := 6.0
const SEGUNDOS_DESPEGUE := 7.0
## Dónde duerme el yeti, desde el centro de la cima.
const LUGAR_YETI := Vector3(4.0, 0.0, -4.0)
const ANTORCHAS_CIMA := 6
const SEPARACION_ANTORCHAS := 14.0
const ANCHO_MINIMO_CON_ANTORCHA := 5.0
## Más lejos que esto del paso (o más abajo que la altura de caída) el jugador
## se salió del nivel: vuelve al sendero.
const FUERA_MAXIMO := 5.0
const ALTURA_CAIDA := -15.0

## El terreno: una grilla de puntos cada CELDA metros.
const CELDA := 2.0
const TERRENO_DESDE := Vector2(-120.0, -200.0)
const TERRENO_HASTA := Vector2(180.0, 216.0)
const NIVEL_DEL_AGUA := -0.4
## La quebrada que cruza el puente: cuánto baja en el medio.
const HONDO_QUEBRADA := 30.0
## El puente colgante: tablas, sogas de baranda y postes en las cabeceras.
const PUENTE_DESDE := 20
const ANCHO_PUENTE := 2.6
## Cuánto baja el puente en el medio, colgado de sus sogas (como en el mapa).
const COMBA_PUENTE := 2.8
## Tablas: cada cuánto va una (lo que sobra es la rendija entre tablas).
const PASO_TABLAS := 0.36
## A qué altura de las tablas va la soga de la baranda.
const ALTO_BARANDA := 1.05
const PINOS := 650
## Hasta este tramo crecen pinos: tupidos en el bosque, ralos en los escalones.
const ULTIMO_TRAMO_CON_PINOS := 12
const ROCAS := 280
## Texturas del suelo (Poly Haven, CC0): la nieve, la cara de roca para lo
## vertical y la roca vista desde el aire para lo que mira al cielo.
const TEXTURAS_DEL_SUELO := {
	"nieve": "res://assets/texturas/snow_02/snow_02_%s_2k.jpg",
	"roca": "res://assets/texturas/rock_face_03/rock_face_03_%s_2k.jpg",
	"roca_arriba": "res://assets/texturas/aerial_rocks_02/aerial_rocks_02_%s_2k.jpg",
}
## El hielo del río del fondo de la quebrada (ambientCG, CC0).
const TEXTURA_HIELO := "res://assets/texturas/ice004/Ice004_2K-JPG_%s.jpg"
## Los pinos nevados (EFX, CC-BY 4.0): tres pinos y un arbusto, con las ramas
## en láminas recortadas.
const ARCHIVO_PINOS := "res://assets/modelos/plantas/pinos_nevados/pinos_nevados.glb"
const SEMILLA := 7
## Las manadas de lobos del bosque: en qué tramo del sendero está cada una y
## en qué parte de él (de 0 a 1). La primera queda a unos 45 m del inicio.
## Nivel 2 más difícil que la isla (auditoría del 7/12): tres manadas en vez
## de dos, la última justo antes del primer escalón.
const MANADAS_DE_LOBOS := [[2, 0.6], [4, 0.5], [5, 0.6]]
const LOBOS_POR_MANADA := 3
## A cuántos metros del centro de la manada se para cada lobo.
const RADIO_MANADA := 2.5
## Las cabras monteses, de a una: en la segunda terraza, en la tercera y en la
## parte ancha del medio de la cornisa (tramo y parte, como los lobos).
const CABRAS := [[10, 0.7], [12, 0.75], [14, 0.9]]
## Las águilas reales: sobre qué tramo vuela cada una, en qué parte de él y a
## cuántos metros del sendero. Una cuida la pared (vuela por encima de su
## borde, que está a 18 m) y la otra el puente colgante.
## La tercera (auditoría del 7/12) caza sobre la cornisa angosta.
const AGUILAS := [[17, 0.9, 22.0], [20, 0.5, 12.0], [15, 0.3, 14.0]]
## Pilas de cartuchos de escopeta (de a 3), en lugares a pie (ni en las rocas
## que se trepan ni en el puente), antes de cada encuentro: tramo y parte.
const PILAS_DE_BALAS := [
	[1, 0.5], [3, 0.5], [4, 0.95], [5, 0.15], [6, 0.5], [8, 0.5], [12, 0.3], [16, 0.5], [19, 0.5], [21, 0.5],
]
const BALAS_POR_PILA := 3
## Dónde puede ir un corazón, en orden de subida. Se usan tantos como diga el
## ajuste "corazones_camino" (4 de entrada), repartidos entre estos.
const LUGARES_DE_CORAZONES := [
	[2, 0.3], [4, 0.8], [6, 0.3], [10, 0.3], [13, 0.5], [15, 0.5], [19, 0.8], [21, 0.8],
]
## Cuánto se corren del medio del sendero (a un lado o al otro).
const COSTADO_OBJETOS := 0.8
## Desde qué tramo del sendero hay ventisca: la cornisa, la pared, el puente y
## la cima, que están a la intemperie.
const TRAMO_VENTISCA := 13
## Durante la pelea con el yeti se reponen balas y corazones en la cima, como
## en la zona del gorila (Isla): con 15 balas como máximo no alcanza para los
## 20 tiros que aguanta, y la subida gasta casi todas las del camino.
const BALAS_CIMA_MINIMO := 8
const ESPERA_REPONER_BALAS := 5.0
const BALAS_POR_REPOSICION := 3
## En la isla es cada 15 s; acá, más espaciado (la montaña es más difícil).
const ESPERA_REPONER_CORAZON := 25.0

var _ruido := FastNoiseLite.new()
var _suelo: ShaderMaterial
var _contados := {}
var _rocas_sueltas: ShaderMaterial
var _azar := RandomNumberGenerator.new()
var _azar_cima := RandomNumberGenerator.new()
var _pelea_yeti := false
var _espera_balas := 0.0
var _espera_corazon := 0.0
## El sendero visto de arriba, tramo por tramo: de dónde sale, hacia dónde va,
## cuánto mide y cuánto se lleva recorrido al empezarlo.
var _desde: Array[Vector2] = []
var _tramo: Array[Vector2] = []
var _largo: Array[float] = []
var _recorrido: Array[float] = []
var _largo_total := 0.0
var _meta: Node3D
var _gano := false
var _yeti: Yeti
var _nevada: Nevada
var _huellas: Huellas
var _nubecitas: Nubecitas

@onready var _jugador: Jugador = $Jugador
## Qué helicóptero llega al final (el rojo; los otros dos quedan para comparar).
@export var modelo_helicoptero := Helicoptero.Modelo.ROJO

@onready var _camara: CamaraSeguimiento = $Camara
@onready var _hud: Hud = $Hud


## Si ya se guardó el punto de control de la zona del jefe (ver Partida).
var _punto_de_control := false

func _ready() -> void:
	_ruido.seed = SEMILLA
	_ruido.frequency = 0.07
	_azar.seed = SEMILLA
	_azar_cima.seed = SEMILLA + 2000
	_medir_sendero()
	_crear_ambiente()
	ModeloHumano.luces_de_juego(_camara)
	_crear_terreno()
	_crear_limites()
	_crear_orilla()
	_crear_puente()
	_crear_rocas_trepables()
	_crear_rocas()
	_crear_pinos()
	_crear_antorchas()
	_crear_meta()
	_crear_plataforma()
	# Al final: usan el azar del nivel y, antes, cambiarían de lugar rocas y pinos.
	var antes := get_child_count()
	_crear_animales()
	Dificultad.ajustar_animales(self, antes, altura)
	_crear_objetos()

	_crear_nevada()

	# En la montaña, en lugar del machete, el pico de nieve.
	_jugador.secundaria = "pico"
	_jugador.get_node("Linterna").add_to_group("linterna")
	Calidad.aplicar(get_tree())
	_jugador.global_position = INICIO + Vector3.UP * 0.5
	Recolectable.dejar_al_empezar(self, INICIO, SENDERO[1] - SENDERO[0], altura)
	# Punto de control (murió con el yeti), o para probar la pelea sin subir:
	# `-- cima` al final del comando.
	var en_el_jefe := Partida.arranca_en_el_jefe("montana") or OS.get_cmdline_user_args().has("cima")
	if en_el_jefe:
		_jugador.global_position = SENDERO[SENDERO.size() - 1] + Vector3.UP * 0.5
		# Mirando a la cima, donde está el yeti (antes quedaba mirando al norte).
		_jugador.rotation.y = Fabrica.angulo_hacia((CIMA - SENDERO[SENDERO.size() - 1]) * Vector3(1, 0, 1))
	_traer_equipaje()
	_jugador.murio.connect(_al_morir_jugador)
	_jugador.agua = _agua_en
	_hud.conectar(_jugador)
	_crear_yeti()
	_hud.apuntar_a(_meta)
	_hud.jugar_de_nuevo.connect(_jugar_de_nuevo)
	_hud.ir_al_menu.connect(Partida.ir_a.bind(Partida.ESCENA_MENU))
	_hud.mostrar_aviso("Volviste a la entrada de la cima, con lo que traías al entrar" if en_el_jefe else "Llegaste a la montaña. Subí hasta la cima", 5.0)
	_camara.colocar()
	Sonido.musica("montana")
	Sonido.ambiente("")


## Red de seguridad: los límites son paredes finas, y si algo empuja al jugador
## fuera del paso (a la ladera, al barranco o al vacío) vuelve al sendero en
## vez de quedar atrapado o caer para siempre.
func _physics_process(delta: float) -> void:
	# Ya arriba del helicóptero: se va lejos del sendero y la red de seguridad
	# lo bajaba de nuevo al piso, cuadro por cuadro, mientras despegaba.
	if _gano:
		return
	var lugar := _jugador.global_position
	if _pelea_yeti:
		_reponer_objetos_de_la_cima(delta)
	_nevada.viento = 1.0 if _sobre_el_sendero(lugar.x, lugar.z)["tramo"] >= TRAMO_VENTISCA else 0.0
	# Entrar a la cima despierta al yeti.
	if _jugador.vivo and is_instance_valid(_yeti) and _yeti.esta_vivo() and Vector2(lugar.x - CIMA.x, lugar.z - CIMA.z).length() < RADIO_CIMA - 1.0:
		_yeti.despertar()
	if lugar.y > ALTURA_CAIDA and _fuera_del_recorrido(lugar.x, lugar.z) < FUERA_MAXIMO:
		return
	var sendero := _sobre_el_sendero(lugar.x, lugar.z)
	var vuelve: Vector3 = INICIO if sendero["atras"] else sendero["punto"]
	_jugador.global_position = vuelve + Vector3.UP * 0.5
	_jugador.velocity = Vector3.ZERO


# --- Reglas del nivel -------------------------------------------------------


## Los puntos, los corazones y las balas con que el jugador llegó de la isla.
func _traer_equipaje() -> void:
	if Partida.equipaje.is_empty():
		return
	_jugador.puntos = Partida.equipaje["puntos"]
	_jugador.corazones = Partida.equipaje["corazones"]
	_jugador.balas = Partida.equipaje["balas"]
	_jugador.estado_cambiado.emit()


func _al_vencer_animal(enemigo: Enemigo) -> void:
	var puntos: int = Reglas.PUNTOS[enemigo.get("especie")]
	_jugador.sumar_puntos(puntos)
	_hud.mostrar_puntos_ganados(puntos)


## Subir al helicóptero termina el nivel: despega con el jugador y la cámara
## lo sigue; al irse, vuela a la sabana.
func _victoria(jugador: Jugador, helicoptero: Helicoptero) -> void:
	# La llamada es diferida: entre medio pudo morir.
	if _gano or not jugador.vivo or not jugador.controlable:
		return
	_gano = true
	jugador.subir_al_barco(helicoptero.asiento)
	_hud.ocultar_para_el_final()
	_camara.seguir_posicion = false
	_camara.objetivo = helicoptero
	Sonido.parar_musica()
	helicoptero.despegar(SEGUNDOS_DESPEGUE).tween_callback(_ganar)


## El helicóptero lleva a la sabana (nivel 3) con lo que el jugador trae: la
## partida termina allá.
func _ganar() -> void:
	Sonido.efecto("victoria")
	Partida.llegar_a_la_sabana(_jugador.puntos, _jugador.corazones, _jugador.balas)


func _al_morir_jugador() -> void:
	await get_tree().create_timer(1.5).timeout
	Sonido.parar_musica()
	Sonido.efecto("derrota")
	_terminar_partida(false)


## Guarda el puntaje en los récords y muestra el cartel final.
func _terminar_partida(gano: bool) -> void:
	var puesto := Records.agregar(Partida.nombre, _jugador.puntos, gano)
	_hud.mostrar_final(gano, _jugador.puntos, puesto, preload("res://assets/graficos/final_ganaste_montana.jpg"))


## Después de ganar se vuelve a empezar el juego desde la isla; si no (murió o
## reinició desde la pausa), otra vez la montaña con lo guardado al llegar.
func _jugar_de_nuevo() -> void:
	if _gano:
		Partida.ir_a(Partida.ESCENA_ISLA)
	else:
		Partida.reintentar_montana()


# --- El recorrido -----------------------------------------------------------


func _medir_sendero() -> void:
	for i in SENDERO.size() - 1:
		_desde.append(Vector2(SENDERO[i].x, SENDERO[i].z))
		_tramo.append(Vector2(SENDERO[i + 1].x, SENDERO[i + 1].z) - _desde[i])
		_largo.append(_tramo[i].length())
		_recorrido.append(_largo_total)
		_largo_total += _largo[i]


## Dónde cae un punto respecto del sendero: el tramo más cercano ("tramo") y
## en qué parte de él (de 0 a 1), el punto del sendero más cercano ("punto"),
## a qué distancia está, de qué lado ("lado": negativo a la izquierda del que
## sube, positivo a la derecha) y si quedó atrás del inicio.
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
	# La derecha del que avanza por (dx, dz) es (-dz, dx).
	var derecha := Vector2(-_tramo[tramo].y, _tramo[tramo].x)
	return {
		"tramo": tramo,
		"parte": parte,
		"distancia": sqrt(distancia),
		"lado": signf((punto - cerca).dot(derecha)),
		"atras": atras,
		"punto": Vector3(cerca.x, _altura_del_sendero(tramo, parte), cerca.y),
	}


## Si en ese tramo el sendero sube de golpe (se pasa trepando una roca).
func _es_salto(tramo: int) -> bool:
	return ZONAS[tramo] == Zona.ESCALON or ZONAS[tramo] == Zona.PARED


## A qué altura va el sendero en una parte (de 0 a 1) de un tramo: sube parejo,
## salvo en los escalones y la pared, donde salta en el medio.
func _altura_del_sendero(tramo: int, parte: float) -> float:
	if ZONAS[tramo] == Zona.PUENTE:
		return altura_del_puente(parte)
	if _es_salto(tramo):
		return SENDERO[tramo].y if parte < 0.5 else SENDERO[tramo + 1].y
	return lerpf(SENDERO[tramo].y, SENDERO[tramo + 1].y, parte)


## A cuántos metros queda un punto del paso o de la cima (negativo: adentro).
func _fuera_del_recorrido(x: float, z: float) -> float:
	return _fuera(_sobre_el_sendero(x, z), x, z)


func _fuera(sendero: Dictionary, x: float, z: float) -> float:
	var tramo: int = sendero["tramo"]
	var ancho := lerpf(ANCHOS[tramo], ANCHOS[tramo + 1], sendero["parte"])
	var del_paso: float = sendero["distancia"] - ancho * 0.5
	return minf(del_paso, Vector2(x - CIMA.x, z - CIMA.z).length() - RADIO_CIMA)


## Altura del terreno en un punto. El paso (y la cima) son lisos y están a la
## altura del sendero; fuera de ellos sube la ladera de un lado y cae el
## barranco del otro, cada vez más quebrados cuanto más lejos. Bajo el puente
## se abre la quebrada.
func altura(x: float, z: float) -> float:
	return _altura(_sobre_el_sendero(x, z), x, z)


func _altura(sendero: Dictionary, x: float, z: float) -> float:
	var tramo: int = sendero["tramo"]
	var parte: float = sendero["parte"]
	var base: float = sendero["punto"].y
	var fuera_del_paso: float = sendero["distancia"] - lerpf(ANCHOS[tramo], ANCHOS[tramo + 1], parte) * 0.5
	var fuera_de_la_cima := Vector2(x - CIMA.x, z - CIMA.z).length() - RADIO_CIMA
	var fuera := fuera_del_paso
	var pendiente := 0.0
	var en_la_cima := fuera_de_la_cima < fuera_del_paso
	if en_la_cima:
		# Alrededor de la cima: un reborde de rocas y después la caída.
		base = CIMA.y
		fuera = fuera_de_la_cima
		pendiente = -1.1
	elif ZONAS[tramo] == Zona.PUENTE:
		# La quebrada: a pique en las dos cabeceras y honda en el medio, y
		# sigue igual hacia los costados del puente.
		var hondo := HONDO_QUEBRADA * pow(sin(PI * parte), 0.45)
		return base - hondo + _ruido.get_noise_2d(x, z) * minf(hondo * 0.3, 1.5)
	elif sendero["atras"]:
		# Detrás del inicio: la orilla, que baja despacio hasta el agua.
		pendiente = -0.14
	elif sendero["lado"] < 0.0:
		pendiente = lerpf(LADERA[tramo], LADERA[tramo + 1], parte)
	else:
		pendiente = -lerpf(BARRANCO[tramo], BARRANCO[tramo + 1], parte)
	if fuera <= 0.0:
		return base
	# Arranca sin escalón y tiende a la pendiente pedida.
	var alto := base + pendiente * fuera * fuera / (fuera + 2.5)
	if en_la_cima:
		alto += 1.4 * exp(-pow(fuera - 2.0, 2.0) * 0.4)
	var quebrado := clampf(fuera / 4.0, 0.0, 1.0) * (0.9 + 0.04 * minf(fuera, 40.0))
	alto += _ruido.get_noise_2d(x, z) * quebrado * 2.2
	alto += _ruido.get_noise_2d(x * 3.1 + 40.0, z * 3.1) * quebrado * 0.5
	return clampf(alto, -6.0, base + 45.0)


## El color de cada punto del terreno le dice al material qué hay ahí: rojo, la
## huella pisada (el medio del sendero y la cima); verde, roca a la vista (los
## escalones y la pared); azul, el hielo del río del fondo de la quebrada.
func _marcas(sendero: Dictionary, x: float, z: float) -> Color:
	var tramo: int = sendero["tramo"]
	var zona := ZONAS[tramo]
	var distancia: float = sendero["distancia"]
	var medio := minf(ANCHO_SENDERO, lerpf(ANCHOS[tramo], ANCHOS[tramo + 1], sendero["parte"]) - 2.0) * 0.5
	var huella := 1.0 - smoothstep(medio - 1.0, medio + 0.8, distancia)
	huella = maxf(huella, 1.0 - smoothstep(RADIO_CIMA - 2.0, RADIO_CIMA, Vector2(x - CIMA.x, z - CIMA.z).length()))
	var roca := 0.0
	var hielo := 0.0
	if zona == Zona.ESCALON or zona == Zona.PARED:
		roca = 1.0 - smoothstep(14.0, 24.0, distancia)
		huella = 0.0
	elif zona == Zona.PUENTE:
		huella = 0.0
		hielo = smoothstep(0.8, 0.97, sin(PI * sendero["parte"]))
		roca = 1.0 - hielo
	return Color(huella, roca, hielo)


# --- Armado de la montaña ---------------------------------------------------


## Noche de luna, como en la isla, pero más clara y con el cielo a la vista:
## estrellas, la luna y picos nevados a lo lejos.
func _crear_ambiente() -> void:
	var cielo := ShaderMaterial.new()
	cielo.shader = load("res://shaders/cielo_montana.gdshader")
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = Sky.new()
	ambiente.sky.sky_material = cielo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.3, 0.4, 0.55)
	ambiente.ambient_light_energy = 0.36
	ambiente.tonemap_exposure = 1.1
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.glow_enabled = true
	ambiente.fog_enabled = true
	ambiente.fog_light_color = Color(0.045, 0.08, 0.16)
	ambiente.fog_density = 0.008
	# La niebla tapa lo lejano del terreno, no el cielo.
	ambiente.fog_sky_affect = 0.0
	ambiente.volumetric_fog_enabled = true
	ambiente.volumetric_fog_density = 0.005
	ambiente.volumetric_fog_albedo = Color(0.4, 0.5, 0.7)
	ambiente.volumetric_fog_anisotropy = 0.55
	ambiente.volumetric_fog_length = 40.0
	ambiente.volumetric_fog_sky_affect = 0.0
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	mundo.add_to_group("ambiente")
	add_child(mundo)

	var luna := DirectionalLight3D.new()
	luna.light_color = Color(0.6, 0.72, 1.0)
	luna.light_energy = 0.6
	luna.light_volumetric_fog_energy = 0.5
	luna.shadow_enabled = true
	luna.directional_shadow_max_distance = 45.0
	luna.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
	luna.add_to_group("luna")
	add_child(luna)


## El suelo de toda la montaña, en una sola malla.
## La nieve que cae, la ventisca en lo alto (ver "nevada.gd"), las huellas y
## las nubecitas del frío.
func _crear_nevada() -> void:
	_nevada = Nevada.new()
	_nevada.seguir = _jugador
	var mundo: WorldEnvironment = get_tree().get_first_node_in_group("ambiente")
	_nevada.ambiente = mundo.environment
	add_child(_nevada)
	_huellas = Huellas.new()
	_huellas.jugador = _jugador
	_huellas.hay_nieve = _hay_nieve_para_pisar
	add_child(_huellas)
	# El aliento del jugador y de los animales (el águila vuela lejos: no) y
	# el polvo al correr. Va después de crear los animales.
	_nubecitas = Nubecitas.new()
	_nubecitas.jugador = _jugador
	_nubecitas.hay_nieve = _hay_nieve_para_pisar
	add_child(_nubecitas)
	for hijo in get_children():
		if hijo is Animal:
			_nubecitas.agregar_animal(hijo)


## En el puente se pisan tablas: ahí no quedan huellas.
func _hay_nieve_para_pisar(lugar: Vector3) -> bool:
	var sendero := _sobre_el_sendero(lugar.x, lugar.z)
	return sendero["tramo"] != PUENTE_DESDE or sendero["parte"] <= 0.0 or sendero["parte"] >= 1.0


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
			var al_borde := _llevar_al_borde(sendero, x, z)
			if al_borde != Vector2(x, z):
				x = al_borde.x
				z = al_borde.y
				sendero = _sobre_el_sendero(x, z)
			mallas.set_color(_marcas(sendero, x, z))
			mallas.add_vertex(Vector3(x, _altura(sendero, x, z), z))
	# Visto de arriba, cada cuadro va en sentido horario: la cara mira al cielo.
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


## Nieve y roca con texturas (Poly Haven, CC0), según la pendiente. El suelo
## usa el color de sus vértices para marcar el sendero, la roca y el hielo; las
## rocas sueltas y las trepables, que no lo tienen, van como roca con manchas
## de nieve arriba. Se arma una sola vez y lo comparten todos.
func _material_del_suelo(con_color_del_vertice := true) -> ShaderMaterial:
	if _suelo == null:
		var ruido := FastNoiseLite.new()
		ruido.frequency = 0.03
		var textura := NoiseTexture2D.new()
		textura.noise = ruido
		textura.seamless = true
		_suelo = ShaderMaterial.new()
		_suelo.shader = load("res://shaders/montana_suelo.gdshader")
		_suelo.set_shader_parameter("ruido", textura)
		for parte: String in TEXTURAS_DEL_SUELO:
			var ruta: String = TEXTURAS_DEL_SUELO[parte]
			_suelo.set_shader_parameter(parte + "_color", load(ruta % "diff"))
			_suelo.set_shader_parameter(parte + "_relieve", load(ruta % "nor_gl"))
			_suelo.set_shader_parameter(parte + "_rugosidad", load(ruta % "rough"))
		_suelo.set_shader_parameter("hielo_color", load(TEXTURA_HIELO % "Color"))
		_suelo.set_shader_parameter("hielo_relieve", load(TEXTURA_HIELO % "NormalGL"))
		_suelo.set_shader_parameter("hielo_rugosidad", load(TEXTURA_HIELO % "Roughness"))
		_rocas_sueltas = _suelo.duplicate()
		_rocas_sueltas.set_shader_parameter("usar_color_del_vertice", false)
		# Las rocas son chicas: la textura más apretada.
		_rocas_sueltas.set_shader_parameter("metros_roca", 2.5)
	return _suelo if con_color_del_vertice else _rocas_sueltas


## Los puntos de la grilla que caen cerca del borde del paso se corren justo
## hasta el borde: así la ladera y el barranco empiezan donde termina el paso,
## y no una celda antes o después. Sin esto, una cornisa de 2 m (lo mismo que
## mide una celda) no llegaba a tener piso plano.
func _llevar_al_borde(sendero: Dictionary, x: float, z: float) -> Vector2:
	var tramo: int = sendero["tramo"]
	var distancia: float = sendero["distancia"]
	var medio := lerpf(ANCHOS[tramo], ANCHOS[tramo + 1], sendero["parte"]) * 0.5
	var punto := Vector2(x, z)
	if ZONAS[tramo] == Zona.PUENTE or sendero["atras"] or distancia < 0.01:
		return punto
	if absf(distancia - medio) > CELDA * 0.5 or punto.distance_to(Vector2(CIMA.x, CIMA.z)) < RADIO_CIMA + CELDA:
		return punto
	var cerca := Vector2(sendero["punto"].x, sendero["punto"].z)
	return cerca + (punto - cerca) * (medio / distancia)


## Los límites del paso y de la cima: paredes que no se ven. Sin ellas se
## podría bajar al barranco o perderse ladera arriba.
func _crear_limites() -> void:
	var cortes := _cortes()
	var pared := SurfaceTool.new()
	pared.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in cortes.size() - 1:
		var izquierda: Vector3 = cortes[i][0]
		var derecha: Vector3 = cortes[i][1]
		_tramo_de_pared(pared, izquierda, cortes[i + 1][0], derecha - izquierda)
		_tramo_de_pared(pared, derecha, cortes[i + 1][1], izquierda - derecha)
	# El fondo, detrás del inicio: de ahí vino el barco.
	_tramo_de_pared(pared, cortes[0][0], cortes[0][1], SENDERO[1] - SENDERO[0])
	# La cima, abierta hacia donde entra el sendero.
	var entrada := SENDERO[-1] - CIMA
	var hacia_la_entrada := atan2(entrada.x, entrada.z)
	var hueco := asin(ANCHOS[-1] * 0.5 / RADIO_CIMA)
	var pasos := 40
	for i in pasos:
		var desde := hacia_la_entrada + lerpf(hueco, TAU - hueco, float(i) / pasos)
		var hasta := hacia_la_entrada + lerpf(hueco, TAU - hueco, float(i + 1) / pasos)
		var a := _punto_de_la_cima(desde, RADIO_CIMA)
		_tramo_de_pared(pared, a, _punto_de_la_cima(hasta, RADIO_CIMA), CIMA - a)
	_solido("Limites", pared.commit(), null)


## El borde izquierdo y el derecho del paso en cada punto (el corte queda a
## mitad de camino entre el tramo que llega y el que sale, para que no haya
## huecos en las curvas). Donde el sendero salta (una roca trepable) hay dos
## cortes más, uno abajo y otro arriba: si no, el límite quedaría en rampa,
## con un hueco por debajo al pie de la roca.
func _cortes() -> Array:
	var cortes := []
	for i in SENDERO.size():
		var antes: Vector3 = SENDERO[maxi(i - 1, 0)]
		var despues: Vector3 = SENDERO[mini(i + 1, SENDERO.size() - 1)]
		var avance := ((despues - antes) * Vector3(1.0, 0.0, 1.0)).normalized()
		# Yendo hacia -Z, esto apunta hacia +X: la derecha del que sube.
		var costado := avance.cross(Vector3.UP) * (ANCHOS[i] * 0.5)
		cortes.append([SENDERO[i] - costado, SENDERO[i] + costado])
		# En el puente el límite sigue la curva de las tablas: si fuera recto,
		# en el medio quedaría un hueco por debajo.
		if i < ZONAS.size() and ZONAS[i] == Zona.PUENTE:
			var tramos_del_puente := 12
			for k in range(1, tramos_del_puente):
				var parte := float(k) / tramos_del_puente
				var medio := SENDERO[i].lerp(SENDERO[i + 1], parte)
				medio.y = altura_del_puente(parte)
				var al_lado := costado.normalized() * lerpf(ANCHOS[i], ANCHOS[i + 1], parte) * 0.5
				cortes.append([medio - al_lado, medio + al_lado])
		if i < ZONAS.size() and _es_salto(i):
			var tramo := (SENDERO[i + 1] - SENDERO[i]) * Vector3(1.0, 0.0, 1.0)
			var hacia := tramo.normalized()
			var al_lado := hacia.cross(Vector3.UP) * ((ANCHOS[i] + ANCHOS[i + 1]) * 0.25)
			# El corte va en la cara de la roca (FRENTE_ROCA antes del salto): si
			# fuera en el medio, arriba de la roca quedaba una franja sin pared al
			# costado y se entraba a los bloques del borde.
			for paso: float in [-0.05, 0.05]:
				var medio := SENDERO[i] + tramo * 0.5 + hacia * (paso - FRENTE_ROCA)
				medio.y = SENDERO[i].y if paso < 0.0 else SENDERO[i + 1].y
				cortes.append([medio - al_lado, medio + al_lado])
	return cortes


## La altura de las tablas del puente; "parte" va de 0 (una cabecera) a 1 (la
## otra). Cuelga en curva: más bajo en el medio.
func altura_del_puente(parte: float) -> float:
	var desde := SENDERO[PUENTE_DESDE].y
	var hasta := SENDERO[PUENTE_DESDE + 1].y
	return lerpf(desde, hasta, parte) - COMBA_PUENTE * 4.0 * parte * (1.0 - parte)


## Un punto del borde de la cima; el ángulo se mide desde el sur (+Z).
func _punto_de_la_cima(angulo: float, radio: float) -> Vector3:
	return CIMA + Vector3(sin(angulo), 0.0, cos(angulo)) * radio


## La orilla donde quedó el barco, y el agua del fiordo.
func _crear_orilla() -> void:
	var plano := PlaneMesh.new()
	plano.size = TERRENO_HASTA - TERRENO_DESDE + Vector2(300.0, 300.0)
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	agua.mesh = plano
	agua.position = Vector3((TERRENO_DESDE.x + TERRENO_HASTA.x) * 0.5, NIVEL_DEL_AGUA, (TERRENO_DESDE.y + TERRENO_HASTA.y) * 0.5)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.02, 0.05, 0.09)
	material.roughness = 0.12
	material.metallic = 0.4
	agua.material_override = material
	add_child(agua)

	# El mismo barco de la isla, amarrado de costado a la orilla sur.
	var barco := Barco.new()
	barco.name = "Barco"
	add_child(barco)
	barco.position = SENDERO[0] + Vector3(0.0, 0.0, 2.6)
	barco.rotation.y = PI


## El puente colgante sobre la quebrada, como en la referencia: cuelga en
## curva de cuatro postes gruesos atados con soga; tablas gastadas y
## desparejas, con rendijas y algo de nieve; dos sogas abajo que las sostienen,
## dos de baranda y, entre ellas, tirantes cruzados; carámbanos colgando.
## Se pisa sobre tramos rectos que siguen la curva.
func _crear_puente() -> void:
	var desde := SENDERO[PUENTE_DESDE]
	var hasta := SENDERO[PUENTE_DESDE + 1]
	var largo := (hasta - desde).length()
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA + 7
	var puente := StaticBody3D.new()
	puente.name = "Puente"
	puente.collision_layer = Reglas.CAPA_MUNDO
	add_child(puente)
	# El nodo queda en la primera cabecera, mirando hacia la otra: en él, el
	# puente va hacia -Z y "z" es cuánto se avanzó.
	var al_frente := (hasta - desde) * Vector3(1.0, 0.0, 1.0)
	puente.look_at_from_position(desde, desde + al_frente, Vector3.UP)
	var largo_plano := al_frente.length()
	var punto := func(avance: float, x: float, alto: float) -> Vector3:
		var parte := clampf(avance / largo_plano, 0.0, 1.0)
		return Vector3(x, altura_del_puente(parte) - desde.y + alto, -avance)

	# El piso que se pisa: tramos rectos que siguen la curva.
	var tramos := 12
	for k in tramos:
		var a: Vector3 = punto.call(largo_plano * k / tramos - 0.3, 0.0, 0.0)
		var b: Vector3 = punto.call(largo_plano * (k + 1) / tramos + 0.3, 0.0, 0.0)
		var colision := Fabrica.colision_caja(Vector3(ANCHO_PUENTE, 0.2, a.distance_to(b)), Vector3.ZERO)
		colision.transform = Transform3D(Basis.looking_at(b - a, Vector3.UP), (a + b) * 0.5 + Vector3.DOWN * 0.1)
		puente.add_child(colision)

	# Las tablas: tablones viejos de puntas desparejas y algo combados, cada
	# uno con su veta, torcidos, de grosor y tono distintos; algunos partidos y
	# alguno que falta. Contra las sogas, montoncitos de nieve.
	var tablas := StandardMaterial3D.new()
	tablas.albedo_texture = load(Fabrica.TEXTURAS["tablas"] % "diff")
	tablas.normal_enabled = true
	tablas.normal_texture = load(Fabrica.TEXTURAS["tablas"] % "nor_gl")
	tablas.roughness_texture = load(Fabrica.TEXTURAS["tablas"] % "rough")
	tablas.vertex_color_use_as_albedo = true
	# La textura es de madera oscura: aclarada, queda gastada y gris como en la
	# referencia (el tono de cada tabla la oscurece de a poco).
	tablas.albedo_color = Color(1.9, 1.8, 1.65)
	var modelos_de_tabla := []
	var por_modelo := []
	for m in 8:
		modelos_de_tabla.append(_malla_de_tabla(azar, m % 9))
		por_modelo.append({"lugares": [] as Array[Transform3D], "tonos": [] as Array[Color]})
	var nevadas: Array[Transform3D] = []
	var cuantas := int(largo_plano / PASO_TABLAS)
	for n in cuantas:
		# Alguna falta (debajo igual se pisa: es el piso de los tramos).
		if n > 2 and n < cuantas - 3 and azar.randf() < 0.05:
			continue
		var avance := (n + 0.5) * largo_plano / cuantas + azar.randf_range(-0.07, 0.07)
		var largo_tabla := ANCHO_PUENTE * azar.randf_range(0.8, 1.12)
		var corrida_lado := azar.randf_range(-0.16, 0.16)
		# Partida: más corta y pegada a un costado.
		if azar.randf() < 0.13:
			var queda := azar.randf_range(0.5, 0.75)
			corrida_lado = (1.0 - queda) * largo_tabla * 0.5 * (-1.0 if azar.randf() < 0.5 else 1.0)
			largo_tabla *= queda
		var centro: Vector3 = punto.call(avance, corrida_lado, -0.05 + azar.randf_range(-0.02, 0.03))
		var adelante: Vector3 = (punto.call(avance + 0.2, 0.0, 0.0) - punto.call(avance - 0.2, 0.0, 0.0)).normalized()
		var base := Basis.looking_at(adelante, Vector3.UP)
		base = base.rotated(Vector3.UP, azar.randf_range(-0.15, 0.15))
		base = base * Basis(Vector3.FORWARD, azar.randf_range(-0.07, 0.07))
		base = base * Basis(Vector3.RIGHT, azar.randf_range(-0.09, 0.09))
		var tamano := Vector3(largo_tabla, azar.randf_range(0.05, 0.09), azar.randf_range(0.2, 0.32))
		var cual: Dictionary = por_modelo[azar.randi() % por_modelo.size()]
		cual["lugares"].append(Transform3D(base.scaled_local(tamano), centro))
		# Madera gastada y clara, como en la referencia, y alguna más oscura.
		var gris := azar.randf_range(0.7, 1.0) if azar.randf() < 0.8 else azar.randf_range(0.4, 0.6)
		cual["tonos"].append(Color(gris, gris * azar.randf_range(0.93, 1.0), gris * azar.randf_range(0.86, 0.97)))
		# Nieve suelta encima: manchitas en cualquier parte de la tabla.
		for m in azar.randi_range(0, 3):
			var mancha := Vector3(azar.randf_range(0.06, 0.28), 0.012, tamano.z * azar.randf_range(0.3, 0.8))
			var donde := base * Vector3(azar.randf_range(-0.45, 0.45) * tamano.x, tamano.y * 0.5, azar.randf_range(-0.2, 0.2) * tamano.z)
			nevadas.append(Transform3D(base.scaled_local(mancha), centro + donde))
		for lado: float in [-1.0, 1.0]:
			if azar.randf() < 0.55:
				var nieve := Vector3(azar.randf_range(0.15, 0.4), 0.05, tamano.z * azar.randf_range(0.6, 1.0))
				var corrida := base * Vector3(lado * (ANCHO_PUENTE * 0.5 - nieve.x * 0.5 - 0.06) - corrida_lado, tamano.y * 0.5 + 0.01, 0.0)
				nevadas.append(Transform3D(base.scaled_local(nieve), centro + corrida))
	for m in modelos_de_tabla.size():
		if not por_modelo[m]["lugares"].is_empty():
			puente.add_child(_varias(modelos_de_tabla[m], por_modelo[m]["lugares"], tablas, por_modelo[m]["tonos"]))
	# Montoncitos redondeados, no placas.
	var montoncito := SphereMesh.new()
	montoncito.radial_segments = 8
	montoncito.rings = 4
	var blanco := Fabrica.material(Color(0.58, 0.6, 0.66))
	puente.add_child(_varias(montoncito, nevadas, blanco))

	# Las sogas, gruesas y trenzadas: dos abajo, en los bordes de las tablas,
	# y dos de baranda, que salen de lo alto de los postes y cuelgan más que
	# las tablas. Ninguna va pareja: tienen ondas y se ladean. Entre ellas, una
	# red despareja de tirantes ondulados, con nudos, y una soga a media altura
	# que se comba entre tirante y tirante. De las barandas cuelgan carámbanos.
	var sogas := SurfaceTool.new()
	sogas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nudos: Array[Transform3D] = []
	var hielo_de_sogas: Array[Transform3D] = []
	var medio_ancho := ANCHO_PUENTE * 0.5
	var onda := func(avance: float, fase: float, cuanto: float) -> float:
		return cuanto * (sin(avance * 0.9 + fase) * 0.6 + sin(avance * 2.3 + fase * 1.7) * 0.4)
	for lado: float in [-1.0, 1.0]:
		var x := lado * (medio_ancho + 0.04)
		var fase := azar.randf() * TAU
		var de_baranda := func(avance: float) -> Vector3:
			var p := clampf(avance / largo_plano, 0.0, 1.0)
			var cuelga := 0.4 * (1.0 - 4.0 * p * (1.0 - p))
			var corrida: float = onda.call(avance, fase, 0.035)
			return punto.call(avance, x + lado * corrida, ALTO_BARANDA + cuelga + onda.call(avance, fase + 2.0, 0.04))
		var de_abajo := func(avance: float) -> Vector3:
			return punto.call(avance, x + lado * onda.call(avance, fase + 4.0, 0.02), -0.06 + onda.call(avance, fase + 1.0, 0.015))
		var baranda: Array[Vector3] = []
		var abajo: Array[Vector3] = []
		var avance := -0.7
		while avance <= largo_plano + 0.7:
			baranda.append(de_baranda.call(avance))
			abajo.append(de_abajo.call(avance))
			avance += 0.3
		_soga_trenzada(sogas, baranda, 0.05)
		_soga_trenzada(sogas, abajo, 0.04)
		# Los tirantes: separaciones desparejas, alguno que falta.
		var medios: Array[Vector3] = []
		avance = azar.randf_range(0.2, 0.5)
		while avance < largo_plano - 0.2:
			if azar.randf() > 0.07:
				var de_arriba: Vector3 = de_baranda.call(avance)
				var al_pie: Vector3 = de_abajo.call(avance + azar.randf_range(-0.15, 0.15))
				var ladeo := (al_pie - de_arriba).cross(Vector3.UP).normalized() * azar.randf_range(-0.05, 0.05)
				var tirante: Array[Vector3] = []
				for k in 6:
					var parte := k / 5.0
					tirante.append(de_arriba.lerp(al_pie, parte) + ladeo * sin(PI * parte))
				_soga_continua(sogas, tirante, azar.randf_range(0.013, 0.02))
				nudos.append(Transform3D(Basis.from_scale(Vector3.ONE * azar.randf_range(0.8, 1.3)), de_arriba))
				nudos.append(Transform3D(Basis.from_scale(Vector3.ONE * azar.randf_range(0.6, 1.0)), al_pie))
				medios.append(de_arriba.lerp(al_pie, azar.randf_range(0.45, 0.6)))
				# Carámbanos colgando de la baranda.
				if azar.randf() < 0.35:
					for c in azar.randi_range(1, 3):
						var largo_hielo := azar.randf_range(0.08, 0.3)
						var de_donde: Vector3 = de_baranda.call(avance + azar.randf_range(0.1, 0.4))
						hielo_de_sogas.append(Transform3D(Basis.from_scale(Vector3(1.0, largo_hielo, 1.0)), de_donde + Vector3.DOWN * (0.04 + largo_hielo * 0.5)))
			avance += azar.randf_range(0.45, 0.8)
		# La soga del medio se comba entre tirante y tirante.
		var red: Array[Vector3] = []
		for k in medios.size():
			red.append(medios[k])
			if k + 1 < medios.size():
				red.append((medios[k] + medios[k + 1]) * 0.5 + Vector3.DOWN * azar.randf_range(0.02, 0.06))
		_soga_continua(sogas, red, 0.018)
	sogas.generate_normals()
	var instancia_sogas := MeshInstance3D.new()
	instancia_sogas.mesh = sogas.commit()
	# La corteza, en chiquito, da a la soga la fibra y la mugre.
	var de_soga := Fabrica.material_textura("corteza", 7.0, Color(0.95, 0.8, 0.62))
	de_soga.roughness = 1.0
	instancia_sogas.material_override = de_soga
	puente.add_child(instancia_sogas)
	var nudo := SphereMesh.new()
	nudo.radius = 0.035
	nudo.height = 0.06
	nudo.radial_segments = 6
	nudo.rings = 3
	puente.add_child(_varias(nudo, nudos, de_soga))

	# Los postes: troncos gruesos y gastados, chuecos, con nudos, cortados en
	# bisel, con vueltas de soga y nieve arriba.
	var corteza := Fabrica.material_textura("corteza", 0.8, Color(0.62, 0.52, 0.42))
	var de_soga_poste := Fabrica.material_textura("corteza", 7.0, Color(0.95, 0.8, 0.62))
	de_soga_poste.roughness = 1.0
	var nieve_poste := Fabrica.material(Color(0.6, 0.66, 0.78))
	for punta: float in [0.0, 1.0]:
		var avance := -0.8 if punta == 0.0 else largo_plano + 0.8
		for lado: float in [-1.0, 1.0]:
			var pie: Vector3 = punto.call(avance, lado * (medio_ancho + 0.3), 0.0)
			var poste := Node3D.new()
			poste.position = pie
			poste.rotation = Vector3(azar.randf_range(-0.09, 0.09), azar.randf() * TAU, azar.randf_range(-0.09, 0.09))
			puente.add_child(poste)
			var tronco := MeshInstance3D.new()
			var alto_tronco := azar.randf_range(2.3, 2.7)
			tronco.mesh = _tronco_rustico(azar, alto_tronco)
			tronco.material_override = corteza
			poste.add_child(tronco)
			# El choque va en el cuerpo del puente (como hijo del poste no choca).
			var cilindro := CylinderShape3D.new()
			cilindro.radius = 0.26
			cilindro.height = alto_tronco
			var choque := CollisionShape3D.new()
			choque.shape = cilindro
			choque.transform = poste.transform * Transform3D(Basis.IDENTITY, Vector3.UP * (alto_tronco * 0.5 - 0.5))
			puente.add_child(choque)
			var vueltas := SurfaceTool.new()
			vueltas.begin(Mesh.PRIMITIVE_TRIANGLES)
			# Apretadas contra el tronco: el radio es el del tronco a esa altura.
			for tramo_soga: Vector2 in [Vector2(0.12, 0.42), Vector2(1.25, 1.62)]:
				var radio_ahi := lerpf(0.28, 0.2, (tramo_soga.x + 0.5) / alto_tronco) + 0.025
				_vueltas_de_soga(vueltas, azar, tramo_soga.x, tramo_soga.y, radio_ahi)
			vueltas.generate_normals()
			var sogas_del_poste := MeshInstance3D.new()
			sogas_del_poste.mesh = vueltas.commit()
			sogas_del_poste.material_override = de_soga_poste
			poste.add_child(sogas_del_poste)
			var monton := SphereMesh.new()
			monton.radius = 0.2
			monton.height = 0.14
			var nieve := MeshInstance3D.new()
			nieve.mesh = monton
			nieve.material_override = nieve_poste
			nieve.position = Vector3(0.0, alto_tronco - 0.54, 0.0)
			poste.add_child(nieve)
			# La antorcha va afuera del poste, como antes.
			puente.add_child(Fabrica.antorcha(punto.call(avance, lado * (medio_ancho + 1.0), 0.0)))

	# Carámbanos colgando del borde de las tablas.
	var carambanos: Array[Transform3D] = hielo_de_sogas
	for n in 70:
		var avance := azar.randf_range(0.5, largo_plano - 0.5)
		var lado := -1.0 if azar.randf() < 0.5 else 1.0
		var largo_hielo := azar.randf_range(0.15, 0.55)
		var arriba: Vector3 = punto.call(avance, lado * azar.randf_range(medio_ancho - 0.25, medio_ancho), -0.08)
		var base := Basis.from_scale(Vector3(1.0, largo_hielo, 1.0))
		carambanos.append(Transform3D(base, arriba + Vector3.DOWN * largo_hielo * 0.5))
	var cono := CylinderMesh.new()
	cono.top_radius = 0.03
	cono.bottom_radius = 0.0
	cono.height = 1.0
	cono.radial_segments = 6
	var hielo := Fabrica.material(Color(0.7, 0.76, 0.82))
	hielo.roughness = 0.1
	hielo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hielo.albedo_color.a = 0.75
	puente.add_child(_varias(cono, carambanos, hielo))


## Un tronco de "alto" metros (desde medio metro bajo el suelo): más grueso
## abajo, con la sección despareja, nudos, algo chueco y la punta cortada en
## bisel.
func _tronco_rustico(azar: RandomNumberGenerator, alto: float) -> ArrayMesh:
	var lados := 12
	var pisos := 16
	var desfase := [azar.randf() * TAU, azar.randf() * TAU, azar.randf() * TAU]
	var nudos := []
	for n in 3:
		nudos.append(Vector2(azar.randf() * TAU, azar.randf_range(0.2, alto - 0.9)))
	var bisel := azar.randf() * TAU
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anillos := []
	for j in pisos + 1:
		var parte := float(j) / pisos
		var y := -0.5 + parte * alto
		var centro := Vector3(sin(parte * 2.3 + desfase[0]) * 0.04, y, cos(parte * 1.7 + desfase[1]) * 0.04)
		var radio := lerpf(0.28, 0.2, parte) * azar.randf_range(0.97, 1.03)
		var anillo := []
		for i in lados:
			var a := TAU * i / lados
			var r := radio * (1.0 + 0.07 * sin(3.0 * a + desfase[2]) + 0.04 * sin(5.0 * a + desfase[0]) + azar.randf_range(-0.025, 0.025))
			for nudo: Vector2 in nudos:
				var cerca := exp(-pow(angle_difference(a, nudo.x) / 0.35, 2.0) - pow((y - nudo.y) / 0.12, 2.0))
				r += 0.06 * cerca
			var punto := centro + Vector3(cos(a) * r, 0.0, sin(a) * r)
			# La punta cortada en bisel, más alta de un lado.
			if j == pisos:
				punto.y += 0.05 * cos(a - bisel)
			anillo.append(punto)
		anillos.append(anillo)
	for j in pisos:
		for i in lados:
			var a: Vector3 = anillos[j][i]
			var b: Vector3 = anillos[j][(i + 1) % lados]
			var c: Vector3 = anillos[j + 1][(i + 1) % lados]
			var d: Vector3 = anillos[j + 1][i]
			for esquina: Vector3 in [a, c, b, a, d, c]:
				mallas.add_vertex(esquina)
	# La tapa de arriba.
	var tapa := Vector3.ZERO
	for punto: Vector3 in anillos[pisos]:
		tapa += punto / lados
	for i in lados:
		for esquina: Vector3 in [tapa, anillos[pisos][(i + 1) % lados], anillos[pisos][i]]:
			mallas.add_vertex(esquina)
	mallas.generate_normals()
	return mallas.commit()


## Vueltas de soga apretadas alrededor de un poste, de "desde" a "hasta"
## metros de alto, algo desparejas.
func _vueltas_de_soga(mallas: SurfaceTool, azar: RandomNumberGenerator, desde: float, hasta: float, radio: float) -> void:
	var grosor := 0.034
	var vueltas := (hasta - desde) / (grosor * 2.1)
	var pasos := int(vueltas * 20)
	var giro := azar.randf() * TAU
	var puntos: Array[Vector3] = []
	for k in pasos + 1:
		var parte := float(k) / pasos
		var a := giro + parte * vueltas * TAU
		var r := radio + 0.01 * sin(a * 2.0)
		puntos.append(Vector3(cos(a) * r, lerpf(desde, hasta, parte) + 0.012 * sin(a * 0.5), sin(a) * r))
	_soga_trenzada(mallas, puntos, grosor)


## Una soga que sigue los puntos sin cortes (los anillos se comparten, así se
## ve redonda). Usa índices: va en un SurfaceTool propio.
func _soga_continua(mallas: SurfaceTool, puntos: Array[Vector3], radio: float, lados := 7) -> void:
	var primero := _vertices_de(mallas)
	for k in puntos.size():
		var adelante := puntos[mini(k + 1, puntos.size() - 1)] - puntos[maxi(k - 1, 0)]
		var referencia := Vector3.UP if absf(adelante.normalized().y) < 0.9 else Vector3.RIGHT
		var u := adelante.cross(referencia).normalized() * radio
		var v := adelante.cross(u).normalized() * radio
		for i in lados:
			var a := TAU * i / lados
			mallas.add_vertex(puntos[k] + u * cos(a) + v * sin(a))
	for k in puntos.size() - 1:
		for i in lados:
			var a := primero + k * lados + i
			var b := primero + (k + 1) * lados + i
			var c := primero + (k + 1) * lados + (i + 1) % lados
			var d := primero + k * lados + (i + 1) % lados
			for indice in [a, b, c, a, c, d]:
				mallas.add_index(indice)
	_contados[mallas] = primero + puntos.size() * lados


## Una soga trenzada: tres hebras que se enroscan alrededor de los puntos.
func _soga_trenzada(mallas: SurfaceTool, puntos: Array[Vector3], radio: float) -> void:
	# Puntos cada 5 cm, para que la vuelta de las hebras se vea.
	var finos: Array[Vector3] = []
	for k in puntos.size() - 1:
		var pasos := maxi(int(puntos[k].distance_to(puntos[k + 1]) / 0.05), 1)
		for i in pasos:
			finos.append(puntos[k].lerp(puntos[k + 1], float(i) / pasos))
	finos.append(puntos[-1])
	var vuelta := radio * 9.0
	for hebra in 3:
		var hebra_puntos: Array[Vector3] = []
		var recorrido := 0.0
		for k in finos.size():
			if k > 0:
				recorrido += finos[k].distance_to(finos[k - 1])
			var adelante := finos[mini(k + 1, finos.size() - 1)] - finos[maxi(k - 1, 0)]
			var referencia := Vector3.UP if absf(adelante.normalized().y) < 0.9 else Vector3.RIGHT
			var u := adelante.cross(referencia).normalized()
			var v := adelante.cross(u).normalized()
			var a := recorrido / vuelta * TAU + TAU * hebra / 3.0
			hebra_puntos.append(finos[k] + (u * cos(a) + v * sin(a)) * radio * 0.5)
		_soga_continua(mallas, hebra_puntos, radio * 0.58, 5)


## Cuántos vértices lleva un SurfaceTool armado con _soga_continua.
func _vertices_de(mallas: SurfaceTool) -> int:
	return _contados.get(mallas, 0)


## Un tablón de 1 x 1 x 1 (se estira al ubicarlo): largo en X, grueso en Y,
## ancho en Z. Las puntas, desparejas; el tablón, algo combado. Toma una de las
## nueve tablas de la textura ("columna"), a lo largo.
func _malla_de_tabla(azar: RandomNumberGenerator, columna: int) -> ArrayMesh:
	var a_lo_largo := 8
	var filas := [-0.5, 0.0, 0.5]
	var comba := azar.randf_range(-0.5, 0.5)
	var puntas := []
	for z in filas:
		puntas.append(Vector2(-0.5 + azar.randf_range(-0.03, 0.04), 0.5 + azar.randf_range(-0.04, 0.03)))
	var desde_v := azar.randf()
	var vertice := func(i: int, f: int, arriba: bool) -> Array:
		var parte := float(i) / a_lo_largo
		var x := lerpf(puntas[f].x, puntas[f].y, parte)
		var y := (0.5 if arriba else -0.5) + comba * (x * x * 4.0 - 0.5)
		var z: float = filas[f]
		var uv := Vector2((columna + 0.08 + (z + 0.5) * 0.84) / 9.0, desde_v + (x + 0.5) * 0.65)
		return [Vector3(x, y, z), uv]
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	for arriba: bool in [true, false]:
		var frente := Vector3.UP if arriba else Vector3.DOWN
		for i in a_lo_largo:
			for f in filas.size() - 1:
				_cuadro_uv(mallas, [vertice.call(i, f, arriba), vertice.call(i + 1, f, arriba), vertice.call(i + 1, f + 1, arriba), vertice.call(i, f + 1, arriba)], frente)
	# Los cantos de los costados y de las puntas.
	for f: int in [0, filas.size() - 1]:
		var frente := Vector3.BACK if f > 0 else Vector3.FORWARD
		for i in a_lo_largo:
			_cuadro_uv(mallas, [vertice.call(i, f, false), vertice.call(i + 1, f, false), vertice.call(i + 1, f, true), vertice.call(i, f, true)], frente)
	for i: int in [0, a_lo_largo]:
		var frente := Vector3.RIGHT if i > 0 else Vector3.LEFT
		for f in filas.size() - 1:
			_cuadro_uv(mallas, [vertice.call(i, f, false), vertice.call(i, f + 1, false), vertice.call(i, f + 1, true), vertice.call(i, f, true)], frente)
	mallas.generate_normals()
	mallas.generate_tangents()
	return mallas.commit()


## Un cuadro con coordenadas de textura: cuatro [punto, uv], mirando a "frente".
func _cuadro_uv(mallas: SurfaceTool, esquinas: Array, frente: Vector3) -> void:
	var a: Vector3 = esquinas[0][0]
	var b: Vector3 = esquinas[1][0]
	var c: Vector3 = esquinas[2][0]
	var orden := [0, 1, 2, 0, 2, 3]
	if (c - a).cross(b - a).dot(frente) < 0.0:
		orden = [0, 2, 1, 0, 3, 2]
	for k: int in orden:
		mallas.set_uv(esquinas[k][1])
		mallas.add_vertex(esquinas[k][0])


## Muchas copias de una malla en una sola pieza (MultiMesh), con un tono por
## copia si se da.
func _varias(malla: Mesh, lugares: Array[Transform3D], material: Material, tonos: Array[Color] = []) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = not tonos.is_empty()
	multi.mesh = malla
	multi.instance_count = lugares.size()
	for i in lugares.size():
		multi.set_instance_transform(i, lugares[i])
		if not tonos.is_empty():
			multi.set_instance_color(i, tonos[i])
	var instancia := MultiMeshInstance3D.new()
	instancia.multimesh = multi
	instancia.material_override = material
	return instancia


## Las rocas que cortan el camino y se pasan trepando: una por escalón y la
## pared. Ocupan todo el ancho del paso (y algo más, de adorno): no hay forma
## de rodearlas.
func _crear_rocas_trepables() -> void:
	var material := _material_del_suelo(false).duplicate()
	material.set_shader_parameter("metros_roca", 6.0)
	# Las repisas de las capas (ver RocaTrepable) se cubren de nieve enteras,
	# como en la referencia; con la marca de roca quedaba nieve solo en
	# manchas (se veía moteado).
	material.set_shader_parameter("marcas", Vector3.ZERO)
	# Más clara que el suelo: de noche, con la luna de costado, la pared
	# quedaba casi negra y no se leía el relieve (una luz encima costaba 3 a
	# 4 cuadros por segundo; esto, nada).
	material.set_shader_parameter("tinte_roca", Color(1.0, 1.04, 1.2))
	# Nieve en las repisas y arriba de los bloques de la roca fracturada (ver
	# RocaTrepable.relieve): se agarra también en lo que mira poco para arriba.
	material.set_shader_parameter("nieve_desde", 0.32)
	material.set_shader_parameter("nieve_hasta", 0.5)
	material.set_shader_parameter("nieve_manchas", 0.5)
	for i in ZONAS.size():
		if not _es_salto(i):
			continue
		var tramo := (SENDERO[i + 1] - SENDERO[i]) * Vector3(1.0, 0.0, 1.0)
		var hacia := tramo.normalized()
		var ancho := (ANCHOS[i] + ANCHOS[i + 1]) * 0.5
		var pie := SENDERO[i] + tramo * 0.5 - hacia * FRENTE_ROCA
		var roca := RocaTrepable.new()
		roca.name = "Roca%d" % i
		add_child(roca)
		# La roca se extiende hacia su -Z: hacia donde sigue el sendero.
		roca.look_at_from_position(pie, pie + hacia, Vector3.UP)
		roca.armar(ancho + SOBRA_ROCA, ancho - MARGEN_ROCA, SENDERO[i + 1].y - SENDERO[i].y + REBORDE_ROCA, FONDO_ROCA, material)


## Los lobos del bosque, de a manadas: cada uno parado alrededor del centro de
## la suya. No trepan ni cruzan los límites del paso, así que cada manada
## queda en su tramo. Más arriba, las cabras: cada una en su terraza, mirando
## hacia abajo, por donde llega el jugador. Y en el aire, las águilas.
func _crear_animales() -> void:
	Animal.a_la_vez = Ajustes.numero("atacan_a_la_vez")
	for aguila_en: Array in AGUILAS:
		var tramo: int = aguila_en[0]
		var aguila := Aguila.new()
		aguila.casa = SENDERO[tramo].lerp(SENDERO[tramo + 1], aguila_en[1])
		aguila.altura_de_vuelo = aguila_en[2]
		aguila.objetivo = _jugador
		aguila.murio.connect(_al_vencer_animal)
		add_child(aguila)
	for cabra_en: Array in CABRAS:
		var tramo: int = cabra_en[0]
		var lugar := SENDERO[tramo].lerp(SENDERO[tramo + 1], cabra_en[1])
		lugar.y = altura(lugar.x, lugar.z) + 0.1
		var cabra := Animal.new()
		cabra.especie = "cabra"
		cabra.en_terrazas = true
		cabra.objetivo = _jugador
		cabra.murio.connect(_al_vencer_animal)
		add_child(cabra)
		cabra.global_position = lugar
		cabra.rotation.y = Fabrica.angulo_hacia(SENDERO[tramo] - SENDERO[tramo + 1])
	for manada: Array in MANADAS_DE_LOBOS:
		var tramo: int = manada[0]
		var centro := SENDERO[tramo].lerp(SENDERO[tramo + 1], manada[1])
		var giro := _azar.randf() * TAU
		for i in LOBOS_POR_MANADA:
			var angulo := giro + TAU * i / LOBOS_POR_MANADA
			var lugar := centro + Vector3(sin(angulo), 0.0, cos(angulo)) * RADIO_MANADA
			lugar.y = altura(lugar.x, lugar.z) + 0.1
			var lobo := Animal.new()
			lobo.especie = "lobo"
			lobo.objetivo = _jugador
			lobo.murio.connect(_al_vencer_animal)
			add_child(lobo)
			lobo.global_position = lugar
			lobo.rotation.y = _azar.randf() * TAU


## Balas y corazones tirados a lo largo de la subida (los mismos del nivel 1).
func _crear_objetos() -> void:
	var balas := Dificultad.objetos(PILAS_DE_BALAS.size() * BALAS_POR_PILA)
	for i in PILAS_DE_BALAS.size():
		var base := _lugar_de_objeto(PILAS_DE_BALAS[i], 1.0 if i % 2 == 0 else -1.0)
		var en_esta := Dificultad.por_pila(balas, PILAS_DE_BALAS.size(), i)
		for j in en_esta:
			var corrida := Vector3(cos(TAU * j / en_esta), 0.0, sin(TAU * j / en_esta)) * 0.45
			_objeto(Recolectable.Tipo.BALA, base + corrida, "balas_montana")
	var cuantos := mini(Dificultad.objetos(Ajustes.numero("corazones_camino")), LUGARES_DE_CORAZONES.size())
	for i in cuantos:
		var lugar: Array = LUGARES_DE_CORAZONES[int((i + 0.5) / cuantos * LUGARES_DE_CORAZONES.size())]
		_objeto(Recolectable.Tipo.CORAZON, _lugar_de_objeto(lugar, -1.0 if i % 2 == 0 else 1.0), "corazones_montana")


## Un punto del sendero (tramo y parte), corrido a un costado, sobre el suelo.
func _lugar_de_objeto(lugar: Array, lado: float) -> Vector3:
	var tramo: int = lugar[0]
	var punto := SENDERO[tramo].lerp(SENDERO[tramo + 1], lugar[1])
	var adelante := (SENDERO[tramo + 1] - SENDERO[tramo]) * Vector3(1, 0, 1)
	punto += adelante.normalized().cross(Vector3.UP) * lado * COSTADO_OBJETOS
	punto.y = altura(punto.x, punto.z)
	return punto


func _objeto(tipo: Recolectable.Tipo, lugar: Vector3, grupo: String) -> void:
	var objeto := Recolectable.new()
	objeto.tipo = tipo
	objeto.add_to_group(grupo)
	add_child(objeto)
	lugar.y = altura(lugar.x, lugar.z)
	objeto.global_position = lugar


## Rocas a los dos lados del paso y alrededor de la cima (del lado de afuera de
## los límites: no hace falta que frenen).
func _crear_rocas() -> void:
	var plantas := Node3D.new()
	plantas.name = "Plantas"
	add_child(plantas)
	var lugares: Array[Transform3D] = []
	var intentos := 0
	while lugares.size() < ROCAS and intentos < ROCAS * 40:
		intentos += 1
		var x := _azar.randf_range(TERRENO_DESDE.x, TERRENO_HASTA.x)
		var z := _azar.randf_range(TERRENO_DESDE.y, TERRENO_HASTA.y)
		var sendero := _sobre_el_sendero(x, z)
		var fuera := _fuera(sendero, x, z)
		if fuera < 0.6 or fuera > 12.0 or ZONAS[sendero["tramo"]] == Zona.PUENTE:
			continue
		var piso := _altura(sendero, x, z)
		# En una pared quedarían colgando.
		if absf(altura(x + 1.5, z) - piso) > 1.5 or absf(altura(x, z + 1.5) - piso) > 1.5:
			continue
		var tamano := _azar.randf_range(0.7, 2.0)
		var base := Basis(Vector3.UP, _azar.randf() * TAU).scaled(Vector3.ONE * tamano)
		lugares.append(Transform3D(base, Vector3(x, piso - 0.25 * tamano, z)))
	Vegetacion.sembrar(plantas, "rocas", lugares, _azar, false, 1.0, Calidad.actual()["distancia_plantas"])
	# Son las rocas con musgo de la isla: acá, roca gris con nieve arriba.
	for roca: MultiMeshInstance3D in plantas.get_children():
		roca.material_override = _material_del_suelo(false)


## El bosque de pinos nevados de la parte baja: tupido hasta los escalones,
## ralo entre ellos y nada más arriba. Cada uno es uno de los tres pinos del
## modelo, al azar.
func _crear_pinos() -> void:
	var pinos := _pinos_del_modelo()
	var variantes := pinos.size()
	var lugares := []
	for i in variantes:
		lugares.append([])
	var intentos := 0
	var plantados := 0
	while plantados < PINOS and intentos < PINOS * 40:
		intentos += 1
		var x := _azar.randf_range(TERRENO_DESDE.x, TERRENO_HASTA.x)
		var z := _azar.randf_range(TERRENO_DESDE.y, TERRENO_HASTA.y)
		var sendero := _sobre_el_sendero(x, z)
		var zona := ZONAS[sendero["tramo"]]
		if sendero["atras"] or _fuera(sendero, x, z) < 2.0:
			continue
		if zona != Zona.BOSQUE and zona != Zona.ORILLA:
			if sendero["tramo"] > ULTIMO_TRAMO_CON_PINOS or _azar.randf() < 0.7:
				continue
		var piso := _altura(sendero, x, z)
		# Ni en el agua ni en una pared de roca.
		if piso < 0.4 or absf(altura(x + 1.5, z) - piso) > 1.6 or absf(altura(x, z + 1.5) - piso) > 1.6:
			continue
		var alto := _azar.randf_range(6.0, 11.0)
		var base := Basis(Vector3.UP, _azar.randf() * TAU).scaled(Vector3(alto * 0.9, alto, alto * 0.9) / 10.0)
		lugares[_azar.randi() % variantes].append(Transform3D(base, Vector3(x, piso - 0.3, z)))
		plantados += 1
	for i in variantes:
		for parte: Dictionary in pinos[i]:
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = parte["malla"]
			multi.instance_count = lugares[i].size()
			for j in lugares[i].size():
				multi.set_instance_transform(j, lugares[i][j] * parte["base"])
			var instancia := MultiMeshInstance3D.new()
			instancia.name = "Pinos%d" % i
			instancia.multimesh = multi
			add_child(instancia)


## Los pinos del modelo, cada uno como una lista de partes (tronco y ramas)
## con su malla y dónde va: parado en el origen y de 10 m de alto, que es el
## tamaño con el que los ubica _crear_pinos. El arbusto y el piso que trae el
## archivo no se usan.
func _pinos_del_modelo() -> Array:
	var escena: Node3D = load(ARCHIVO_PINOS).instantiate()
	var pinos := []
	for arbol: Node in escena.find_children("SnowTree*", "Node3D", true, false):
		if arbol is MeshInstance3D:
			continue
		var partes := []
		var caja := AABB()
		for malla: MeshInstance3D in arbol.find_children("*", "MeshInstance3D", true, false):
			var lugar := _en_la_escena(malla, escena)
			var de_esta := lugar * malla.mesh.get_aabb()
			caja = de_esta if partes.is_empty() else caja.merge(de_esta)
			partes.append({"malla": malla.mesh, "base": lugar})
		if partes.is_empty():
			continue
		var pie := Vector3(caja.get_center().x, caja.position.y, caja.get_center().z)
		var a_diez := Transform3D(Basis.from_scale(Vector3.ONE * 10.0 / caja.size.y), Vector3.ZERO)
		a_diez = a_diez.translated_local(-pie)
		for parte: Dictionary in partes:
			parte["base"] = a_diez * parte["base"]
		pinos.append(partes)
	escena.free()
	return pinos


## Dónde está un nodo, visto desde la raíz de su escena (sin estar en el árbol).
func _en_la_escena(nodo: Node3D, raiz: Node3D) -> Transform3D:
	var lugar := nodo.transform
	var padre := nodo.get_parent()
	while padre != raiz and padre is Node3D:
		lugar = (padre as Node3D).transform * lugar
		padre = padre.get_parent()
	return lugar


## Antorchas al borde de la huella, cada unos 14 m y alternando de lado, y
## alrededor de la cima, para que de noche se vea por dónde sigue. Las
## cabeceras del puente tienen las suyas.
func _crear_antorchas() -> void:
	var lado := 1.0
	for i in SENDERO.size() - 1:
		if ZONAS[i] == Zona.PUENTE:
			continue
		var avance := SENDERO[i + 1] - SENDERO[i]
		var derecha := (avance * Vector3(1.0, 0.0, 1.0)).normalized().cross(Vector3.UP)
		var cuantas := maxi(roundi(_largo[i] / SEPARACION_ANTORCHAS), 1)
		for n in cuantas:
			var parte := (n + 0.5) / cuantas
			# Donde está la roca trepable no va: se corre al pie de la cara.
			if _es_salto(i) and absf(parte - 0.5) * _largo[i] < FONDO_ROCA:
				parte = maxf(0.5 - (FRENTE_ROCA + 1.5) / _largo[i], 0.0)
			var ancho := lerpf(ANCHOS[i], ANCHOS[i + 1], parte)
			# Donde el paso se angosta no entra: quedaría en el medio del camino.
			if ancho < ANCHO_MINIMO_CON_ANTORCHA:
				continue
			var al_costado := minf(ANCHO_SENDERO * 0.5 + 1.2, ancho * 0.5 - 0.8)
			var lugar := SENDERO[i] + avance * parte + derecha * al_costado * lado
			lugar.y = _altura_del_sendero(i, parte)
			add_child(Fabrica.antorcha(lugar))
			lado = -lado
	for i in ANTORCHAS_CIMA:
		add_child(Fabrica.antorcha(_punto_de_la_cima(TAU * (i + 0.5) / ANTORCHAS_CIMA, RADIO_CIMA - 1.5)))


## La señal de la cima: un poste con una luz dorada, para encontrarla de
## lejos (la brújula apunta ahí). Ahí duerme el yeti; vencido, la señal se va
## y aparece el cofre: abrirlo termina el nivel.
func _crear_meta() -> void:
	_meta = Node3D.new()
	_meta.name = "Meta"
	_meta.position = CIMA
	add_child(_meta)
	_meta.add_child(Fabrica.cilindro(0.12, 3.0, Color(0.3, 0.2, 0.12), Vector3.UP * 1.5))
	_meta.add_child(Fabrica.esfera(0.35, Color(1.0, 0.85, 0.3), Vector3.UP * 3.2, 5.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.4)
	luz.light_energy = 3.0
	luz.omni_range = 9.0
	luz.position = Vector3.UP * 3.2
	_meta.add_child(luz)


## La plataforma de roca junto a la cima, donde se posa el helicóptero.
func _crear_plataforma() -> void:
	var radio: float = RADIO_PLATAFORMA[modelo_helicoptero]
	var plataforma := StaticBody3D.new()
	plataforma.name = "Plataforma"
	plataforma.collision_layer = Reglas.CAPA_MUNDO
	add_child(plataforma)
	plataforma.global_position = CIMA + LUGAR_PLATAFORMA
	var material := _material_del_suelo(false)
	# El borde baja en rampa hasta el piso: con un escalón de 35 cm el jugador
	# (y el yeti) se frenaba contra la losa y no llegaba a la puerta del
	# helicóptero.
	var losa := CylinderMesh.new()
	losa.top_radius = radio
	losa.bottom_radius = radio + BORDE_PLATAFORMA
	losa.height = ALTO_PLATAFORMA
	losa.radial_segments = 14
	var malla := MeshInstance3D.new()
	malla.mesh = losa
	malla.material_override = material
	malla.position.y = ALTO_PLATAFORMA * 0.5
	plataforma.add_child(malla)
	# Debajo, por si el piso de alrededor queda más bajo: la roca sigue.
	var base := CylinderMesh.new()
	base.top_radius = radio + BORDE_PLATAFORMA
	base.bottom_radius = radio + BORDE_PLATAFORMA + 0.4
	base.height = 2.0
	base.radial_segments = 14
	var debajo := MeshInstance3D.new()
	debajo.mesh = base
	debajo.material_override = material
	debajo.position.y = -base.height * 0.5
	plataforma.add_child(debajo)
	var forma := CollisionShape3D.new()
	forma.shape = losa.create_convex_shape()
	forma.position = malla.position
	plataforma.add_child(forma)


## Con el tesoro, llega el helicóptero: baja a la plataforma y espera.
func _llamar_helicoptero() -> void:
	var helicoptero := Helicoptero.new()
	helicoptero.name = "Helicoptero"
	helicoptero.modelo = modelo_helicoptero
	helicoptero.levantar_polvo = _nubecitas.levantar_polvo
	helicoptero.piso_debajo = CIMA.y + ALTO_PLATAFORMA
	add_child(helicoptero)
	helicoptero.global_position = CIMA + LUGAR_PLATAFORMA + Vector3.UP * ALTO_PLATAFORMA
	# De costado a la cima: la puerta mira hacia el centro, por donde llega
	# el jugador.
	var al_centro := (-LUGAR_PLATAFORMA * Vector3(1, 0, 1)).normalized()
	helicoptero.rotation.y = Fabrica.angulo_hacia(al_centro.cross(Vector3.UP))
	helicoptero.abordado.connect(_victoria.bind(helicoptero), CONNECT_DEFERRED)
	helicoptero.falta_oro.connect(_hud.mostrar_aviso.bind("Primero agarrá el tesoro del cofre", 3.0))
	helicoptero.aterrizar(SEGUNDOS_ATERRIZAJE)
	_hud.apuntar_a(helicoptero)
	_hud.mostrar_aviso("¡Tenés el tesoro! Llega el helicóptero: subite", 5.0)


## El yeti, jefe del nivel: en la cima, mirando hacia donde llega el sendero.
func _crear_yeti() -> void:
	_yeti = Yeti.new()
	_yeti.name = "Yeti"
	_yeti.objetivo = _jugador
	_yeti.centro_zona = CIMA
	_yeti.radio_zona = RADIO_CIMA - 1.0
	add_child(_yeti)
	_yeti.global_position = CIMA + LUGAR_YETI
	_yeti.rotation.y = Fabrica.angulo_hacia(SENDERO[SENDERO.size() - 1] - _yeti.global_position)
	_yeti.desperto.connect(_al_despertar_yeti)
	_yeti.se_durmio.connect(_al_dormirse_yeti)
	_yeti.vida_cambiada.connect(_hud.actualizar_gorila)
	_yeti.murio.connect(_al_vencer_yeti)


func _al_despertar_yeti() -> void:
	_pelea_yeti = true
	if not _punto_de_control:
		_punto_de_control = true
		Partida.punto_de_control("montana", _jugador.puntos, _jugador.corazones, _jugador.balas)
	# El cofre y el helicóptero se cargan mientras dura la pelea (como el barco
	# en la isla): cargados de golpe al vencer daban un tirón.
	for ruta: String in [Cofre.MODELO, Helicoptero.DATOS[modelo_helicoptero]["archivo"]]:
		if ResourceLoader.load_threaded_get_status(ruta) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(ruta)
	_hud.mostrar_gorila(true, "Yeti")
	_hud.actualizar_gorila(_yeti.vida, _yeti.vida_max)
	_hud.apuntar_a(_yeti)
	# Como el gorila: música de jefe y el botón de agacharse en el aviso (con
	# el control dice el botón del control).
	Sonido.musica("gorila")
	_hud.mostrar_aviso("¡El yeti! Agachate (%s) ante el hielo, correte de las rocas y salí de la nieve" % Controles.nombre("agacharse"), 5.0)


func _al_dormirse_yeti() -> void:
	_pelea_yeti = false
	Sonido.musica("montana")
	_hud.mostrar_gorila(false)
	_hud.apuntar_a(_meta)


func _al_vencer_yeti(_enemigo: Enemigo) -> void:
	_pelea_yeti = false
	Sonido.musica("montana")
	_jugador.sumar_puntos(Reglas.PUNTOS["yeti"])
	_hud.mostrar_puntos_ganados(Reglas.PUNTOS["yeti"])
	_hud.mostrar_gorila(false)
	_hud.mostrar_aviso("¡Venciste al yeti! Agarrá el tesoro", 5.0)
	var cofre := Cofre.new()
	cofre.name = "Cofre"
	cofre.abierto.connect(_llamar_helicoptero)
	add_child(cofre)
	cofre.global_position = _lugar_del_cofre()
	cofre.look_at(CIMA + (SENDERO[SENDERO.size() - 1] - CIMA) * Vector3(1, 0, 1), Vector3.UP, true)
	_meta.queue_free()
	_hud.apuntar_a(cofre)


## En el medio de la cima, salvo que el jugador esté parado ahí: el cofre es
## sólido y lo dejaba encajado. Entonces, a 2,5 m del otro lado.
func _lugar_del_cofre() -> Vector3:
	var desde_el_medio := (_jugador.global_position - CIMA) * Vector3(1, 0, 1)
	if desde_el_medio.length() > 1.5:
		return CIMA
	var otro_lado := -desde_el_medio.normalized() if desde_el_medio.length() > 0.05 else Vector3.FORWARD
	return CIMA + otro_lado * 2.5


## Como en la zona del gorila: si quedan pocas balas en la cima aparecen más,
## y un corazón cada tanto si no hay ninguno.
func _reponer_objetos_de_la_cima(delta: float) -> void:
	_espera_balas -= delta
	_espera_corazon -= delta
	if _espera_balas <= 0.0:
		_espera_balas = ESPERA_REPONER_BALAS
		if get_tree().get_nodes_in_group("balas_cima").size() < BALAS_CIMA_MINIMO:
			for i in BALAS_POR_REPOSICION:
				_objeto_en_la_cima(Recolectable.Tipo.BALA)
	if _espera_corazon <= 0.0:
		_espera_corazon = ESPERA_REPONER_CORAZON
		if get_tree().get_nodes_in_group("corazones_cima").is_empty():
			_objeto_en_la_cima(Recolectable.Tipo.CORAZON)


## Un lugar al azar de la cima, fuera de la plataforma del helicóptero (ahí
## quedaría tapado por la losa).
func _objeto_en_la_cima(tipo: Recolectable.Tipo) -> void:
	var lugar := CIMA
	for intento in 10:
		var angulo := _azar_cima.randf() * TAU
		var distancia := _azar_cima.randf_range(4.0, RADIO_CIMA - 3.0)
		lugar = CIMA + Vector3(cos(angulo), 0.0, sin(angulo)) * distancia
		var a_la_plataforma := (lugar - CIMA - LUGAR_PLATAFORMA) * Vector3(1, 0, 1)
		if a_la_plataforma.length() > RADIO_PLATAFORMA[modelo_helicoptero] + 1.0:
			break
	var es_bala := tipo == Recolectable.Tipo.BALA
	_objeto(tipo, lugar, "balas_cima" if es_bala else "corazones_cima")


# --- Geometría --------------------------------------------------------------


## Un tramo de pared de "desde" a "hasta" (dos puntos a la altura del piso),
## que mira hacia "adentro". Arranca un poco bajo el piso para no dejar luz.
func _tramo_de_pared(mallas: SurfaceTool, desde: Vector3, hasta: Vector3, adentro: Vector3) -> void:
	var abajo := Vector3.DOWN * PROFUNDIDAD_PARED
	var arriba := Vector3.UP * ALTO_PARED
	_cuadro(mallas, desde + abajo, hasta + abajo, hasta + arriba, desde + arriba, adentro)


## Agrega un rectángulo (dos triángulos) que mira hacia "frente". Godot toma
## como frente la cara cuyos vértices van en sentido horario: si quedó al
## revés, se invierte el orden.
func _cuadro(mallas: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, frente: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var esquinas := [a, b, c, d]
	if normal.dot(frente) < 0.0:
		normal = -normal
		esquinas = [a, d, c, b]
	for indice in [0, 1, 2, 0, 2, 3]:
		mallas.set_normal(normal)
		mallas.add_vertex(esquinas[indice])


## Una malla que se pisa o frena, con su cuerpo y su colisión. Sin material
## no se dibuja: es un límite invisible.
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
	# Los límites son una sola cara: que frenen también del lado de atrás.
	forma.backface_collision = true
	var colision := CollisionShape3D.new()
	colision.shape = forma
	cuerpo.add_child(colision)
	add_child(cuerpo)
	return cuerpo


## El agua (el lago y el mar alrededor; ver Jugador.agua).
func _agua_en(_x: float, _z: float) -> float:
	return NIVEL_DEL_AGUA
