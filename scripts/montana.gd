extends Node3D
## Nivel 2: la montaña. Se llega en el barco, con el oro de la isla.
## El recorrido sigue el mapa de arte-concepto/mapa-nivel-2-montana.png:
## orilla, bosque, tres escalones de roca, cornisa sobre el barranco, pared,
## puente colgante sobre la quebrada y cima. Corre de sur a norte (hacia -Z) y
## después hacia el este.
## Los escalones y la pared son rocas que se pasan trepando (RocaTrepable).
## En el bosque hay manadas de lobos. Todavía no hay cabras, águilas ni yeti:
## llegar a la señal de la cima termina la partida.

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
## A esta distancia de la señal de la cima se termina el nivel.
const RADIO_META := 2.5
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
const PINOS := 650
## Hasta este tramo crecen pinos: tupidos en el bosque, ralos en los escalones.
const ULTIMO_TRAMO_CON_PINOS := 12
const ROCAS := 280
const SEMILLA := 7
## Las manadas de lobos del bosque: en qué tramo del sendero está cada una y
## en qué parte de él (de 0 a 1). La primera queda a unos 45 m del inicio.
const MANADAS_DE_LOBOS := [[2, 0.6], [4, 0.5]]
const LOBOS_POR_MANADA := 3
## A cuántos metros del centro de la manada se para cada lobo.
const RADIO_MANADA := 2.5
## Las cabras monteses, de a una: en la segunda terraza, en la tercera y en la
## parte ancha del medio de la cornisa (tramo y parte, como los lobos).
const CABRAS := [[10, 0.7], [12, 0.75], [14, 0.9]]
## Las águilas reales: sobre qué tramo vuela cada una, en qué parte de él y a
## cuántos metros del sendero. Una cuida la pared (vuela por encima de su
## borde, que está a 18 m) y la otra el puente colgante.
const AGUILAS := [[17, 0.9, 22.0], [20, 0.5, 12.0]]

var _ruido := FastNoiseLite.new()
var _azar := RandomNumberGenerator.new()
## El sendero visto de arriba, tramo por tramo: de dónde sale, hacia dónde va,
## cuánto mide y cuánto se lleva recorrido al empezarlo.
var _desde: Array[Vector2] = []
var _tramo: Array[Vector2] = []
var _largo: Array[float] = []
var _recorrido: Array[float] = []
var _largo_total := 0.0
var _meta: Node3D
var _gano := false

@onready var _jugador: Jugador = $Jugador
@onready var _camara: CamaraSeguimiento = $Camara
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_ruido.seed = SEMILLA
	_ruido.frequency = 0.07
	_azar.seed = SEMILLA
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
	# Al final: usan el azar del nivel y, antes, cambiarían de lugar rocas y pinos.
	_crear_animales()

	_jugador.get_node("Linterna").add_to_group("linterna")
	Calidad.aplicar(get_tree())
	_jugador.global_position = INICIO + Vector3.UP * 0.5
	_traer_equipaje()
	_jugador.murio.connect(_al_morir_jugador)
	_hud.conectar(_jugador)
	_hud.apuntar_a(_meta)
	_hud.jugar_de_nuevo.connect(_jugar_de_nuevo)
	_hud.ir_al_menu.connect(Partida.ir_a.bind(Partida.ESCENA_MENU))
	_hud.mostrar_aviso("Llegaste a la montaña. Subí hasta la cima", 5.0)
	Sonido.musica("selva")
	Sonido.ambiente("")


## Red de seguridad: los límites son paredes finas, y si algo empuja al jugador
## fuera del paso (a la ladera, al barranco o al vacío) vuelve al sendero en
## vez de quedar atrapado o caer para siempre.
func _physics_process(_delta: float) -> void:
	var lugar := _jugador.global_position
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


## Final provisorio: llegar a la señal de la cima gana la partida.
func _al_llegar_a_la_cima(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or _gano:
		return
	_gano = true
	jugador.controlable = false
	Sonido.parar_musica()
	Sonido.efecto("victoria")
	Partida.borrar_guardado()
	_terminar_partida(true)


func _al_morir_jugador() -> void:
	await get_tree().create_timer(1.5).timeout
	Sonido.parar_musica()
	Sonido.efecto("derrota")
	_terminar_partida(false)


## Guarda el puntaje en los récords y muestra el cartel final.
func _terminar_partida(gano: bool) -> void:
	var puesto := Records.agregar(Partida.nombre, _jugador.puntos, gano)
	_hud.mostrar_final(gano, _jugador.puntos, puesto)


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

	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.03
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/montana_suelo.gdshader")
	material.set_shader_parameter("ruido", textura)
	_solido("Terreno", mallas.commit(), material)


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
		if i < ZONAS.size() and _es_salto(i):
			var tramo := (SENDERO[i + 1] - SENDERO[i]) * Vector3(1.0, 0.0, 1.0)
			var hacia := tramo.normalized()
			var al_lado := hacia.cross(Vector3.UP) * ((ANCHOS[i] + ANCHOS[i + 1]) * 0.25)
			for paso: float in [-0.05, 0.05]:
				var medio := SENDERO[i] + tramo * 0.5 + hacia * paso
				medio.y = SENDERO[i].y if paso < 0.0 else SENDERO[i + 1].y
				cortes.append([medio - al_lado, medio + al_lado])
	return cortes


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


## El puente colgante sobre la quebrada: tablas, dos sogas de baranda y un
## poste con antorcha a cada lado de las dos cabeceras.
func _crear_puente() -> void:
	var desde := SENDERO[PUENTE_DESDE]
	var hasta := SENDERO[PUENTE_DESDE + 1]
	var largo := desde.distance_to(hasta)
	var puente := StaticBody3D.new()
	puente.name = "Puente"
	puente.collision_layer = Reglas.CAPA_MUNDO
	add_child(puente)
	puente.look_at_from_position((desde + hasta) * 0.5, hasta, Vector3.UP)

	var tablas := Fabrica.material_textura("tablas", 0.6)
	var piso := Fabrica.caja(Vector3(ANCHO_PUENTE, 0.2, largo + 1.0), Color.WHITE, Vector3.DOWN * 0.1)
	piso.material_override = tablas
	puente.add_child(piso)
	puente.add_child(Fabrica.colision_caja(Vector3(ANCHO_PUENTE, 0.2, largo + 1.0), Vector3.DOWN * 0.1))
	var color_soga := Color(0.32, 0.24, 0.14)
	for lado: float in [-1.0, 1.0]:
		var x := lado * ANCHO_PUENTE * 0.5
		puente.add_child(Fabrica.caja(Vector3(0.07, 0.07, largo), color_soga, Vector3(x, 1.0, 0.0)))
		# Tirantes de la baranda a las tablas, cada metro y medio.
		for i in int(largo / 1.5) + 1:
			var z := -largo * 0.5 + i * 1.5
			puente.add_child(Fabrica.caja(Vector3(0.04, 1.0, 0.04), color_soga, Vector3(x, 0.5, z)))
		for punta: float in [-1.0, 1.0]:
			var poste := Vector3(lado * (ANCHO_PUENTE * 0.5 + 0.5), 0.0, punta * (largo * 0.5 + 0.2))
			puente.add_child(Fabrica.cilindro(0.16, 1.6, Color(0.22, 0.15, 0.09), poste + Vector3.UP * 0.8))
			puente.add_child(Fabrica.antorcha(poste + Vector3(lado * 0.7, 0.0, 0.0)))


## Las rocas que cortan el camino y se pasan trepando: una por escalón y la
## pared. Ocupan todo el ancho del paso (y algo más, de adorno): no hay forma
## de rodearlas.
func _crear_rocas_trepables() -> void:
	var material := Fabrica.material_textura("piedra", 0.2, Color(0.6, 0.66, 0.76))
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


## El bosque de pinos nevados de la parte baja: tupido hasta los escalones,
## ralo entre ellos y nada más arriba. Son figuras armadas por código (copas
## en pisos, con nieve arriba), hasta tener un modelo de pino.
func _crear_pinos() -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.9
	var variantes := 3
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
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = _malla_de_pino(SEMILLA + 100 + i)
		multi.instance_count = lugares[i].size()
		for j in lugares[i].size():
			multi.set_instance_transform(j, lugares[i][j])
		var instancia := MultiMeshInstance3D.new()
		instancia.name = "Pinos%d" % i
		instancia.multimesh = multi
		instancia.material_override = material
		add_child(instancia)


## Un pino de 10 m: tronco y seis pisos de copa, cada uno un cono algo
## irregular, verde oscuro abajo y nevado arriba.
func _malla_de_pino(semilla: int) -> ArrayMesh:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var verde := Color(0.035, 0.085, 0.06)
	var nevado := Color(0.55, 0.62, 0.74)
	var corteza := Color(0.11, 0.075, 0.05)
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cono(mallas, azar, 0.0, 3.2, 0.32, corteza, corteza, 6)
	var pisos := 6
	for piso in pisos:
		var parte := float(piso) / (pisos - 1)
		var desde := lerpf(1.6, 8.0, parte)
		var radio := lerpf(2.5, 0.75, parte) * azar.randf_range(0.85, 1.1)
		_cono(mallas, azar, desde, lerpf(2.9, 2.0, parte), radio, verde, nevado, 9)
	mallas.generate_normals()
	return mallas.commit()


## Un cono parado a la altura "desde": la base de un color, la punta de otro.
func _cono(mallas: SurfaceTool, azar: RandomNumberGenerator, desde: float, alto: float, radio: float, color_base: Color, color_punta: Color, lados: int) -> void:
	var borde: Array[Vector3] = []
	for i in lados:
		var angulo := TAU * i / lados
		var largo := radio * azar.randf_range(0.8, 1.15)
		borde.append(Vector3(cos(angulo) * largo, desde + azar.randf_range(-0.2, 0.15), sin(angulo) * largo))
	var punta := Vector3(azar.randf_range(-0.1, 0.1), desde + alto, azar.randf_range(-0.1, 0.1))
	for i in lados:
		# Visto de afuera, en sentido horario.
		for esquina: Array in [[borde[(i + 1) % lados], color_base], [borde[i], color_base], [punta, color_punta]]:
			mallas.set_color(esquina[1])
			mallas.add_vertex(esquina[0])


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


## La señal de la cima: un poste con una luz dorada. Tocarla termina el nivel.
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
	var llegada := Area3D.new()
	llegada.collision_layer = Reglas.CAPA_RECOLECTABLES
	llegada.collision_mask = Reglas.CAPA_JUGADOR
	llegada.add_child(Fabrica.colision_esfera(RADIO_META, Vector3.UP))
	llegada.body_entered.connect(_al_llegar_a_la_cima)
	_meta.add_child(llegada)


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
