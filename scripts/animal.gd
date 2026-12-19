class_name Animal
extends Enemigo
## Serpiente, pantera o cocodrilo (la isla), lobo o cabra montés (la montaña).
## Ciclo de ataque:
## persigue -> se prepara (ojos rojos) -> ataca -> retrocede unos pasos -> espera -> vuelve.
## La cabra no muerde de cerca: se prepara desde lejos y embiste en línea recta
## (se la esquiva saliendo de su camino, o se la frena con un tiro).
## Atacan de a uno (o de a los que diga "a_la_vez"): mientras uno persigue al
## jugador, los demás lo acechan (ver _acechar: lo miran y se le acercan hasta
## unos metros, sin atacar) hasta que ese muera o lo pierda. El turno solo lo
## toma uno que puede llegar al jugador (ver _podria_atacar): antes lo tomaba,
## o lo trababa, uno que no podía (la piraña con el jugador en tierra, el que
## tiene correa), y los demás no hacían nada. Si el jugador se le escapa (le saca unos metros más allá de donde lo
## ve), deja de perseguirlo y toma el turno el que esté más cerca de los que
## lo ven. Uno que recibe un golpe toma el turno aunque no le tocara.

enum Estado { QUIETO, PERSIGUIENDO, PREPARANDO, RETROCEDIENDO, ESPERANDO, MUERTO, EMBISTIENDO }

## Datos de cada especie. "tiempo_preparacion" es el aviso antes del mordiscón:
## si el jugador se aleja en ese tiempo, el ataque falla. "giro" es cuánto puede
## girar el cuerpo (radianes por segundo): avanzan siempre hacia donde miran,
## así que para cambiar de dirección primero giran (no se deslizan de costado).
## Todos llevan "arco" (ver _girar_en_arco): ninguno gira sobre su eje como en
## un plato giratorio; el mono, que no se mueve de su rama, solo se da vuelta.
const ESPECIES := {
	"serpiente":
	{
		"vida": Reglas.VIDA_SERPIENTE,
		"velocidad": 3.6,
		"rango_ataque": 1.4,
		"tiempo_preparacion": 0.4,
		"tamano": Vector3(0.35, 0.3, 1.5),
		"largo_modelo": 3.4,
		"giro": 6.0,
		"arco": {"radio": 0.9, "parado": 1.6, "acelera": 6.0, "frena": 10.0, "patas_atras": 0.0},
	},
	"pantera":
	{
		"vida": Reglas.VIDA_PANTERA,
		"velocidad": 6.0,
		"rango_ataque": 1.7,
		"tiempo_preparacion": 0.45,
		"tamano": Vector3(0.6, 0.9, 1.6),
		"largo_modelo": 2.0,
		"giro": 8.0,
		"arco": {"radio": 1.2, "parado": 3.0, "acelera": 11.0, "frena": 15.0, "patas_atras": 0.5},
	},
	"cocodrilo":
	{
		"vida": Reglas.VIDA_COCODRILO,
		"velocidad": 2.2,
		"rango_ataque": 2.1,
		"tiempo_preparacion": 0.6,
		"tamano": Vector3(0.9, 0.5, 2.4),
		"largo_modelo": 3.2,
		"giro": 4.0,
		"arco": {"radio": 1.4, "parado": 1.4, "acelera": 5.0, "frena": 8.0, "patas_atras": 0.0},
	},
	# Nivel 2. Más rápido que el jugador caminando (4,5 m/s) y más lento que
	# corriendo (8). No trae animación de mordida: salta (ver ModeloAnimal).
	"lobo":
	{
		"vida": Reglas.VIDA_LOBO,
		# 7/12 (auditoría): de 5,5 a 6,5 y de 0,5 a 0,4 s de aviso, para que el
		# nivel 2 sea más difícil que la isla (la pantera corre a 6).
		"velocidad": 6.5,
		"rango_ataque": 1.7,
		"tiempo_preparacion": 0.4,
		"tamano": Vector3(0.5, 0.8, 1.3),
		# Del hocico al último hueso de la cola; con la punta de la cola mide
		# 1,6 m, y 0,9 m de alto en la cabeza.
		"largo_modelo": 1.22,
		"giro": 7.0,
		"arco": {"radio": 1.1, "parado": 3.0, "acelera": 11.0, "frena": 15.0, "patas_atras": 0.45},
	},
	# Nivel 2. Se acerca al trote y, desde "rango_ataque", avisa y embiste: más
	# rápido que el jugador corriendo (8 m/s), pero derecho, sin doblar.
	# "embestida": rapidez, metros que corre como mucho, con cuánto empuja al
	# jugador si lo topa (un golpe común empuja con 7) y cuánto descansa después.
	"cabra":
	{
		"vida": Reglas.VIDA_CABRA,
		"velocidad": 4.5,
		"rango_ataque": 8.0,
		"tiempo_preparacion": 0.8,
		"tamano": Vector3(0.6, 1.2, 1.4),
		# Del hocico al último hueso de la cola; la malla mide 1,36 m de largo,
		# 1,27 m de alto en la cabeza y 1,56 m con los cuernos.
		"largo_modelo": 1.1,
		"giro": 5.0,
		"embestida": {"velocidad": 10.0, "metros": 13.0, "empuje": 13.0, "descanso": 1.3},
		"arco": {"radio": 1.2, "parado": 2.8, "acelera": 8.0, "frena": 13.0, "patas_atras": 0.5, "salta": 26.0},
	},
	# Nivel 3 (ModeloSabana). Opcionales: "deteccion" (metros, en vez de
	# RANGO_DETECCION), "sonido" (el efecto al alertarse), "jauria" (si otra
	# de la jauría ya lo persigue, lo encara por el otro lado), "acecha" (se
	# queda quieta mientras el jugador la mira), "hundido" (metros que se mete
	# en el agua mientras espera, si "en_el_agua").
	# La hiena: más rápida que el lobo (6,5), avisa menos y caza en jauría.
	"hiena":
	{
		"vida": Reglas.VIDA_HIENA,
		"velocidad": 6.8,
		"rango_ataque": 1.6,
		"tiempo_preparacion": 0.42,
		"tamano": Vector3(0.5, 0.85, 1.4),
		"largo_modelo": 0.0,
		"giro": 8.0,
		"jauria": true,
		"sonido": "hiena",
		# Gira en arco (nunca sobre su eje): "radio" en metros andando;
		# parada, gira de a pasitos a "parado" radianes por segundo. Arranca y
		# frena con "acelera" y "frena" (m/s²). "patas_atras": metros de las
		# patas de atrás al centro (gira alrededor de ellas).
		"arco": {"radio": 1.3, "parado": 3.0, "acelera": 9.0, "frena": 14.0, "patas_atras": 0.45},
	},
	# Leona: al acecho en el pasto alto; desde 10 m salta con una carrera corta.
	"leona":
	{
		"vida": Reglas.VIDA_LEON,
		"velocidad": 4.0,
		"rango_ataque": 10.0,
		# 1 s de aviso (era 0,7: para un chico el salto llegaba antes de reaccionar).
		"tiempo_preparacion": 1.0,
		"tamano": Vector3(0.6, 1.0, 1.8),
		"largo_modelo": 0.0,
		"giro": 6.0,
		"acecha": true,
		"sonido": "leona",
		"embestida": {"velocidad": 12.0, "metros": 13.0, "empuje": 11.0, "descanso": 1.2},
		# "salta": con qué aceleración (m/s²) arranca la embestida.
		"arco": {"radio": 1.5, "parado": 2.5, "acelera": 8.0, "frena": 14.0, "patas_atras": 0.55, "salta": 32.0},
	},
	"leon":
	{
		"vida": Reglas.VIDA_LEON,
		"velocidad": 4.5,
		"rango_ataque": 10.0,
		"tiempo_preparacion": 0.8,
		"tamano": Vector3(0.7, 1.2, 2.0),
		"largo_modelo": 0.0,
		"giro": 5.0,
		"sonido": "leon",
		"embestida": {"velocidad": 11.0, "metros": 13.0, "empuje": 14.0, "descanso": 1.4},
		"arco": {"radio": 1.8, "parado": 2.2, "acelera": 7.0, "frena": 12.0, "patas_atras": 0.65, "salta": 28.0},
	},
	# Hipopótamo: en la aguada, hundido; ve al jugador recién a 9 m, embiste
	# y no lo sigue lejos del agua (ver "correa").
	"hipopotamo":
	{
		"vida": Reglas.VIDA_HIPOPOTAMO,
		"velocidad": 4.0,
		"rango_ataque": 7.0,
		"tiempo_preparacion": 0.8,
		"tamano": Vector3(1.3, 1.5, 3.0),
		"largo_modelo": 0.0,
		"giro": 3.5,
		"deteccion": 9.0,
		"hundido": 0.6,
		"sonido": "hipopotamo",
		"embestida": {"velocidad": 9.0, "metros": 11.0, "empuje": 15.0, "descanso": 1.5},
		"arco": {"radio": 2.2, "parado": 1.8, "acelera": 5.0, "frena": 9.0, "patas_atras": 0.95, "salta": 14.0},
	},
	# Nivel 4, el desierto (PLAN_NIVEL_4.md, tabla de dificultad: el más rápido
	# a 7 m/s y 0,33 s de aviso). El caracal espera echado en la cresta de las
	# dunas y baja corriendo; más rápido que la hiena y con menos aviso.
	"caracal":
	{
		"vida": Reglas.VIDA_CARACAL,
		"velocidad": 7.0,
		"rango_ataque": 1.5,
		"tiempo_preparacion": 0.33,
		"tamano": Vector3(0.4, 0.6, 1.0),
		"largo_modelo": 0.0,
		# ×1,3 del tamaño real (1,07 m de largo): al lado del protagonista se
		# veía como un gato. Agranda el modelo, la caja y el alcance.
		"escala": 1.3,
		"giro": 9.0,
		"sonido": "leona",
		"arco": {"radio": 1.0, "parado": 3.5, "acelera": 11.0, "frena": 16.0, "patas_atras": 0.3},
	},
	# Nivel 5, el bosque (PLAN_NIVEL_5.md: el más rápido a 7,2 m/s). El
	# jabalí embiste de a uno, corto y rápido: pasa de largo, frena, se da
	# vuelta y vuelve.
	"jabali":
	{
		"vida": Reglas.VIDA_JABALI,
		"velocidad": 7.2,
		"rango_ataque": 6.0,
		"tiempo_preparacion": 0.5,
		"tamano": Vector3(0.6, 0.9, 1.4),
		"largo_modelo": 0.0,
		"giro": 7.0,
		"jauria": true,
		"embestida": {"velocidad": 11.0, "metros": 9.0, "empuje": 11.0, "descanso": 0.9},
		"arco": {"radio": 1.1, "parado": 3.0, "acelera": 10.0, "frena": 15.0, "patas_atras": 0.45, "salta": 30.0},
	},
	# El alce pasta en el arroyo; desde 8 m baja las astas y embiste, como la
	# cabra pero más pesado y más lejos.
	"alce":
	{
		"vida": Reglas.VIDA_ALCE,
		"velocidad": 4.5,
		"rango_ataque": 8.0,
		"tiempo_preparacion": 1.0,
		"tamano": Vector3(1.0, 2.0, 2.6),
		"largo_modelo": 0.0,
		"giro": 4.0,
		"deteccion": 11.0,
		"embestida": {"velocidad": 10.0, "metros": 13.0, "empuje": 15.0, "descanso": 1.5},
		"arco": {"radio": 2.0, "parado": 2.0, "acelera": 6.0, "frena": 10.0, "patas_atras": 0.9, "salta": 16.0},
	},
	# Nivel 6, el Ártico (PLAN_NIVEL_6.md: el más rápido a 7,4 m/s, 0,30 s de
	# aviso). El zorro ártico: chico, blanco y muy rápido; muerde y escapa.
	"zorro":
	{
		"vida": Reglas.VIDA_ZORRO,
		"velocidad": 7.4,
		"rango_ataque": 1.4,
		"tiempo_preparacion": 0.3,
		"tamano": Vector3(0.35, 0.5, 0.9),
		"largo_modelo": 0.0,
		"giro": 9.0,
		"sonido": "hiena",
		"arco": {"radio": 0.9, "parado": 3.5, "acelera": 12.0, "frena": 16.0, "patas_atras": 0.25},
	},
	# El buey almizclero: en manada; desde 10 m embiste en línea.
	"buey":
	{
		"vida": Reglas.VIDA_BUEY,
		"velocidad": 4.2,
		"rango_ataque": 10.0,
		"tiempo_preparacion": 1.0,
		"tamano": Vector3(1.0, 1.5, 2.3),
		"largo_modelo": 0.0,
		"giro": 4.0,
		"jauria": true,
		"sonido": "hipopotamo",
		"embestida": {"velocidad": 10.5, "metros": 13.0, "empuje": 15.0, "descanso": 1.4},
		"arco": {"radio": 2.0, "parado": 2.0, "acelera": 6.0, "frena": 10.0, "patas_atras": 0.8, "salta": 16.0},
	},
	# Nivel 7, la isla volcánica (PLAN_NIVEL_7.md: el más rápido a 7,5 m/s,
	# 0,28 s de aviso). El macaco no muerde: roba 2 balas y escapa.
	"macaco":
	{
		"vida": Reglas.VIDA_MACACO,
		"velocidad": 7.5,
		"rango_ataque": 1.3,
		"tiempo_preparacion": 0.5,
		"tamano": Vector3(0.4, 0.6, 0.8),
		"largo_modelo": 0.0,
		"giro": 9.0,
		"roba_balas": 2,
		"sonido": "hiena",
		"arco": {"radio": 0.8, "parado": 4.0, "acelera": 12.0, "frena": 16.0, "patas_atras": 0.2},
	},
	# La cobra escupidora: de lejos escupe y nubla la vista; de cerca muerde.
	"cobra":
	{
		"vida": Reglas.VIDA_COBRA,
		"velocidad": 3.2,
		"rango_ataque": 1.6,
		"tiempo_preparacion": 0.28,
		"tamano": Vector3(0.35, 0.6, 1.2),
		"largo_modelo": 0.0,
		"giro": 6.0,
		"deteccion": 9.0,
		"escupe": 6.0,
		"sonido": "serpiente",
		"arco": {"radio": 0.7, "parado": 2.2, "acelera": 7.0, "frena": 11.0, "patas_atras": 0.0},
	},
	# Nivel 8, el Amazonas (PLAN_NIVEL_8.md: el más rápido a 7,6 m/s, 0,25 s).
	# La piraña: solo en el agua honda; sale a morder y vuelve al fondo.
	"pirana":
	{
		"vida": Reglas.VIDA_PIRANA,
		"velocidad": 7.6,
		"rango_ataque": 1.0,
		"tiempo_preparacion": 0.25,
		"tamano": Vector3(0.3, 0.3, 0.45),
		"largo_modelo": 0.0,
		"giro": 10.0,
		"deteccion": 7.0,
		"hundido": 0.4,
		"jauria": true,
		"arco": {"radio": 0.5, "parado": 1.0, "acelera": 14.0, "frena": 10.0, "patas_atras": 0.0},
	},
	# El mono aullador: no baja de las ramas; tira frutos en arco.
	"mono":
	{
		"vida": Reglas.VIDA_MONO,
		"velocidad": 0.0,
		"rango_ataque": 14.0,
		"tiempo_preparacion": 1.0,
		"tamano": Vector3(0.5, 0.7, 0.8),
		"largo_modelo": 0.0,
		"giro": 4.0,
		"deteccion": 15.0,
		"tira": 3.2,
		"sonido": "pecho",
	},
	# La nutria gigante: en familia, rápida; sale del agua a morder.
	"nutria":
	{
		"vida": Reglas.VIDA_NUTRIA,
		"velocidad": 7.2,
		"rango_ataque": 1.4,
		"tiempo_preparacion": 0.3,
		"tamano": Vector3(0.45, 0.5, 1.4),
		"largo_modelo": 0.0,
		"giro": 8.0,
		"jauria": true,
		"sonido": "hiena",
		"arco": {"radio": 1.0, "parado": 3.5, "acelera": 11.0, "frena": 16.0, "patas_atras": 0.35},
	},
	# El escorpión: escondido entre las piedras del cañón, ve al jugador recién
	# a 9 m (con 4 m el sendero le pasaba lejos y ninguno atacaba); lento
	# pero con aviso corto (levanta la cola).
	"escorpion":
	{
		"vida": Reglas.VIDA_ESCORPION,
		"velocidad": 2.6,
		"rango_ataque": 1.1,
		"tiempo_preparacion": 0.45,
		"tamano": Vector3(0.6, 0.3, 0.7),
		"largo_modelo": 0.0,
		# ×1,4: 65 cm de largo, lo que pedía PLAN_NIVEL_4.md.
		"escala": 1.4,
		"giro": 6.0,
		"deteccion": 9.0,
		"arco": {"radio": 0.4, "parado": 3.0, "acelera": 8.0, "frena": 12.0, "patas_atras": 0.0},
	},
}

const RANGO_DETECCION := 13.0
## Si el jugador se aleja hasta acá, el que lo perseguía se da por vencido.
const RANGO_OLVIDO := RANGO_DETECCION + 5.0
const VELOCIDAD_RETROCESO := 3.0
## Con "arco": la rapidez a la que afloja para doblar cerrado.
const ANDAR_PARA_GIRAR := 1.8
## Pasos hacia atrás después de atacar.
const TIEMPO_RETROCESO := 0.6
## Pausa después de retroceder, antes de volver a atacar. Ajustar probando.
const TIEMPO_ENTRE_ATAQUES := 0.9
## Distancia a la que todavía sirve el ataque si el jugador se alejó un poco.
const TOLERANCIA_ATAQUE := 0.5
## Embestida: topa al jugador si lo tiene a esta distancia adelante (o menos),
## a no más de esto del medio de su camino y a no más de esto de alto.
const ALCANCE_TOPETAZO := 0.8
const ANCHO_TOPETAZO := 0.9
const ALTO_TOPETAZO := 1.5
## Los de las terrazas: no ven al jugador si está en otro nivel (más de esto de
## diferencia de altura) y no pisan donde el suelo baja más que CAIDA_MAXIMA.
const ALTO_DE_VISTA := 2.5
const CAIDA_MAXIMA := 1.5
## Y suben solos un reborde de hasta esta altura (las rocas trepables
## sobresalen 4 cm del suelo de la terraza: su cuerpo, una caja, se trababa).
const ALTO_REBORDE := 0.3

@export var especie := "serpiente"

## Rapidez a la que un golpe lo corre (m/s): el empuje dura un instante.
const VELOCIDAD_EMPUJE := 10.0

## Cuántos pueden perseguir al jugador a la vez (ver Ajustes).
static var a_la_vez := 1
## Los que lo están persiguiendo ahora, del más viejo al más nuevo.
static var _cazadores: Array[Animal] = []

var objetivo: Jugador
var limite_radio := INF
## Para cruzar el río por el puente cuando el jugador está del otro lado.
var rio: Rio
## Vive en una terraza de la montaña: no baja los escalones de roca ni persigue
## al que está en otro nivel.
var en_terrazas := false
## Sabana: dónde vive y hasta cuántos metros de ahí persigue (INF: sin
## límite); si el jugador se va más lejos, vuelve a su lugar. "en_el_agua":
## espera hundido (ver "hundido").
var casa := Vector3.INF
var correa := INF
var en_el_agua := false
## Dónde puede pisar: (x, z) -> bool. Lo pone el nivel (los del agua no salen
## del agua; ninguno entra a la lava). Sin poner: en cualquier lado.
var puede_pisar := Callable()
## Dónde está el agua (x, z) -> altura, o -INF (lo pone el nivel): muerto en
## el agua salpica en vez de levantar polvo.
var agua := Callable()

var _estado := Estado.QUIETO
var _temporizador := 0.0
var _velocidad := 3.0
var _rango_ataque := 1.5
var _tiempo_preparacion := 0.5
var _giro := 3.0
## Con "arco": rapidez hacia adelante que lleva ahora (acelera y frena de a poco).
var _avance := 0.0
var _tamano := Vector3.ONE
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _desvio := 0.0
var _lado_desvio := 1.0
var _modelo: ModeloAnimal
## Lo que le falta recorrer de un empujón (un tiro o un machetazo).
var _empuje := Vector3.ZERO
## Si un empujón lo sacó mientras se preparaba para morder, lo que le faltaba
## de esa preparación: al volver a llegar muerde con ese resto, no de cero.
var _preparacion_pendiente := -1.0
## Datos de la embestida de su especie (vacío si no embiste) y hacia dónde va
## la que está haciendo.
var _embestida := {}
var _rumbo_embestida := Vector3.FORWARD
## Chocó contra algo que no pudo pasar (un árbol, un límite del paso).
var _chocado := false
var _deteccion := RANGO_DETECCION
var _datos := {}
## Niveles 7 y 8: "roba_balas" (el macaco: en vez de morder, le saca balas, y
## las suelta si lo bajan) y "escupe" (la cobra: de lejos escupe y nubla la
## vista; "escupe" son los metros, y cada cuántos segundos puede).
var _robadas := 0
## Persiguiendo sin poder llegar (el borde del agua o de la lava): al rato
## suelta el turno y espera un poco antes de volver a tomarlo.
var _sin_llegar := 0.0
var _no_tomar := 0.0
## Muerto corriendo: lo que le queda del envión (se frena de a poco).
var _inercia := Vector3.ZERO
const FRENADA_MUERTO := 9.0
var _espera_escupida := 0.0
const ENTRE_ESCUPIDAS := 3.5


func _ready() -> void:
	super._ready()
	var datos: Dictionary = ESPECIES[especie]
	vida = datos["vida"]
	vida_max = vida
	_velocidad = datos["velocidad"]
	_rango_ataque = datos["rango_ataque"]
	_tiempo_preparacion = datos["tiempo_preparacion"]
	_giro = datos["giro"]
	var escala: float = datos.get("escala", 1.0)
	_tamano = datos["tamano"] * escala
	_rango_ataque *= escala
	_embestida = datos.get("embestida", {})
	_deteccion = datos.get("deteccion", RANGO_DETECCION)
	_datos = datos
	_armar_cuerpo(datos["largo_modelo"])


func centro() -> Vector3:
	return global_position + Vector3.UP * _tamano.y * 0.5


func radio() -> float:
	return maxf(_tamano.x, _tamano.z) * 0.5


## Más o menos dónde tiene el hocico (adelante y arriba): de ahí sale el aliento.
func boca() -> Vector3:
	return global_position - global_basis.z * _tamano.z * 0.5 + Vector3.UP * _tamano.y * 0.8


func recibir_danio(cantidad: int, desde: Vector3) -> void:
	if not esta_vivo():
		return
	vida -= cantidad
	Sonido.efecto("golpe", -3.0)
	_modelo.destello()
	if vida <= 0:
		_morir()
	elif _estado == Estado.QUIETO:
		# Herido, pelea aunque no fuera su turno: el más viejo de los que
		# perseguían le deja el lugar.
		_tomar_turno()
		alertar()


## El golpe lo corre en la dirección del golpe. Si se estaba preparando para
## morder, tiene que volver a acercarse: eso es lo que atrasa el ataque.
func empujar(direccion: Vector3, metros: float) -> void:
	direccion.y = 0.0
	if not esta_vivo() or metros <= 0.0 or direccion.length() < 0.01:
		return
	_empuje = direccion.normalized() * metros
	_avance *= 0.3
	if _estado == Estado.EMBISTIENDO:
		# Un golpe en plena carrera la frena.
		_terminar_embestida()
	if _estado == Estado.PREPARANDO:
		_preparacion_pendiente = maxf(_temporizador, 0.0)
		_estado = Estado.PERSIGUIENDO
		_modelo.preparar(false)


func alertar() -> void:
	if _estado != Estado.QUIETO or not esta_vivo() or not _es_mi_turno():
		return
	if not _cazadores.has(self):
		_cazadores.append(self)
	_estado = Estado.PERSIGUIENDO
	Sonido.efecto(_datos.get("sonido", especie), -6.0, randf_range(0.9, 1.1))


## Los que siguen persiguiendo de verdad (saca a los que ya no existen).
static func _cazadores_vivos() -> Array[Animal]:
	for i in range(_cazadores.size() - 1, -1, -1):
		if not is_instance_valid(_cazadores[i]) or not _cazadores[i].is_inside_tree():
			_cazadores.remove_at(i)
	return _cazadores


func _es_mi_turno() -> bool:
	var cazadores := _cazadores_vivos()
	return cazadores.has(self) or cazadores.size() < a_la_vez


func _soltar_turno() -> void:
	_cazadores.erase(self)


## Se mete entre los que persiguen; si no hay lugar, sale el más viejo.
func _tomar_turno() -> void:
	var cazadores := _cazadores_vivos()
	if cazadores.has(self):
		return
	while cazadores.size() >= maxi(a_la_vez, 1):
		cazadores.pop_front()
	cazadores.append(self)


func _distancia_al_objetivo() -> float:
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	return al_jugador.length() - radio()


## Cuando nadie persigue al jugador, el turno es del que está más cerca de los
## que lo ven (si no, lo agarraba cualquiera, según el orden en que se procesan).
## Los de otra terraza no cuentan: en el mapa pueden estar más cerca, pero no bajan.
func _soy_el_mas_cercano(distancia: float) -> bool:
	for otro in get_tree().get_nodes_in_group("enemigos"):
		if (
			otro != self
			and otro is Animal
			and otro._estado == Estado.QUIETO
			and otro.objetivo == objetivo
			and otro._distancia_al_objetivo() < distancia
			and otro._podria_atacar(otro._distancia_al_objetivo())
		):
			return false
	return true


## Si puede tomar el turno: lo ve, está en lo suyo y puede llegar a morderlo.
## (Antes contaba cualquiera que estuviera más cerca, aunque no pudiera
## llegar: una piraña junto al sendero, o el león atado a su lugar, trababan
## a todos los de atrás.)
func _podria_atacar(distancia: float) -> bool:
	return (
		esta_vivo() and is_physics_processing() and _no_tomar <= 0.0
		and objetivo != null and objetivo.vivo
		and distancia < _deteccion
		and not _en_otro_nivel()
		and _alcanza_su_zona(objetivo.global_position)
		and _puede_llegar()
	)


## Los que tienen correa atacan al que llega hasta donde muerden desde su
## lugar (el mono, con 0,5 m de correa en su rama, no veía nunca a nadie).
func _alcanza_su_zona(lugar: Vector3) -> bool:
	return casa == Vector3.INF or _plano_hasta_desde(lugar, casa) < correa + _rango_ataque + 0.5


## Si puede pisar hasta donde muerde al jugador (los del agua no salen del
## agua; nadie entra a la lava).
func _puede_llegar() -> bool:
	if not puede_pisar.is_valid():
		return true
	var desde_el := (global_position - objetivo.global_position) * Vector3(1, 0, 1)
	var punto := objetivo.global_position + desde_el.normalized() * minf(_rango_ataque * 0.8, desde_el.length())
	return puede_pisar.call(punto.x, punto.z)


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO:
		_seguir_de_largo(delta)
		return
	if objetivo == null:
		return
	_temporizador -= delta
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	var distancia := _distancia_al_objetivo()
	var hacia := al_jugador.normalized() if al_jugador.length() > 0.01 else Vector3.FORWARD
	# Hacia dónde quiere ir y qué tan rápido (0 = quieto); el cuerpo gira hacia
	# ahí y avanza en la dirección en la que mira.
	var rumbo := hacia if _estado != Estado.QUIETO else -transform.basis.z
	var rapidez := 0.0

	# Otro herido le sacó el turno: vuelve a esperar.
	if _estado != Estado.QUIETO and not _cazadores.has(self):
		_estado = Estado.QUIETO
		_preparacion_pendiente = -1.0
		_modelo.preparar(false)

	# La cobra escupe de lejos mientras persigue: nubla la vista.
	if _datos.has("escupe") and _estado == Estado.PERSIGUIENDO:
		_espera_escupida -= delta
		if _espera_escupida <= 0.0 and distancia > _rango_ataque + 0.5 and distancia < float(_datos["escupe"]) and _a_la_vista():
			_espera_escupida = ENTRE_ESCUPIDAS
			_modelo.atacar()
			Sonido.efecto(_datos.get("sonido", especie), -4.0, 1.3)
			Efectos.impacto(get_parent(), objetivo.global_position + Vector3.UP * 1.5, Color(0.7, 0.85, 0.3), 16)
			objetivo.nublar(1.0)

	_no_tomar -= delta
	var acecha := false
	match _estado:
		Estado.QUIETO:
			var puede := _podria_atacar(distancia)
			if puede and _es_mi_turno() and _soy_el_mas_cercano(distancia):
				alertar()
			elif puede and _velocidad > 0.0:
				# Lo ve pero no es su turno: lo acecha (antes se quedaba quieto).
				acecha = true
				var acechar := _acechar(hacia, distancia)
				rumbo = acechar[0]
				rapidez = acechar[1]
			elif puede:
				rumbo = hacia
			elif casa != Vector3.INF and _plano_hasta(casa) > 1.5:
				# Vuelve a su lugar (el hipopótamo, al agua).
				rumbo = (casa - global_position) * Vector3(1, 0, 1)
				rumbo = rumbo.normalized()
				rapidez = _velocidad * 0.6
		Estado.PERSIGUIENDO:
			_sin_llegar = _sin_llegar + delta if not _puede_llegar() else 0.0
			if (
				not objetivo.vivo or distancia > _deteccion + 5.0 or _en_otro_nivel()
				or not _alcanza_su_zona(objetivo.global_position) or _sin_llegar > 1.5
			):
				if _sin_llegar > 1.5:
					_no_tomar = 3.0
				_sin_llegar = 0.0
				_estado = Estado.QUIETO
				_preparacion_pendiente = -1.0
				_soltar_turno()
			elif _datos.get("acecha", false) and _lo_mira() and distancia > _rango_ataque:
				# Al acecho: quieta mientras el jugador la mira; solo gira hacia él.
				rapidez = 0.0
			elif distancia <= _rango_ataque and _a_la_vista():
				_estado = Estado.PREPARANDO
				_temporizador = _tiempo_preparacion
				if _preparacion_pendiente >= 0.0:
					_temporizador = _preparacion_pendiente
				_preparacion_pendiente = -1.0
				_modelo.preparar(true, _temporizador)
			else:
				var camino := _por_donde_ir() - global_position
				camino.y = 0.0
				rumbo = _esquivar_obstaculos(camino.normalized() if camino.length() > 0.01 else hacia, delta)
				rapidez = _velocidad
		Estado.PREPARANDO:
			if _temporizador <= 0.0:
				if _embestida.is_empty():
					_morder(distancia)
				else:
					_embestir()
		Estado.EMBISTIENDO:
			# Derecho hacia donde apuntó, sin corregir: quien se corre, la esquiva.
			rumbo = _rumbo_embestida
			rapidez = _embestida["velocidad"]
			if _topa_al_jugador(al_jugador):
				_topar()
				rapidez = 0.0
			elif _temporizador <= 0.0 or _chocado:
				_terminar_embestida()
				rapidez = 0.0
		Estado.RETROCEDIENDO:
			# Unos pasos para atrás, sin darse vuelta.
			rumbo = -transform.basis.z
			rapidez = -VELOCIDAD_RETROCESO
			if _temporizador <= 0.0:
				_estado = Estado.ESPERANDO
				_temporizador = TIEMPO_ENTRE_ATAQUES
		Estado.ESPERANDO:
			if _temporizador <= 0.0:
				_estado = Estado.PERSIGUIENDO

	var mover := _girar_en_arco(rumbo, rapidez, delta) if _datos.has("arco") else _girar_hacia(rumbo, delta) * rapidez
	# El empujón se recorre rápido y no deja avanzar mientras dura.
	if _empuje != Vector3.ZERO:
		var paso := minf(VELOCIDAD_EMPUJE * delta, _empuje.length())
		mover = _empuje.normalized() * (paso / delta)
		_empuje = _empuje.move_toward(Vector3.ZERO, paso)
	# En el borde de su terraza, del agua o de la lava se planta (y ahí termina
	# la embestida).
	var adelante := global_position + mover.normalized() * 0.8 if mover.length() > 0.01 else global_position
	var no_puede: bool = puede_pisar.is_valid() and mover.length() > 0.01 and not puede_pisar.call(adelante.x, adelante.z)
	if no_puede or (en_terrazas and mover.length() > 0.01 and not _hay_piso_hacia(mover)):
		mover = Vector3.ZERO
		_empuje = Vector3.ZERO
		if _estado == Estado.EMBISTIENDO:
			_terminar_embestida()
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	_chocado = is_on_wall() and not (en_terrazas and _subir_el_reborde(mover))
	var real := Vector2(velocity.x, velocity.z).length()
	if _chocado and _datos.has("arco"):
		_avance = minf(_avance, real)
	_modelo.tranquilo = _estado == Estado.QUIETO and not acecha
	_modelo.mover(-real if rapidez < 0.0 else real)
	_mantener_en_la_isla()
	if _datos.has("hundido"):
		var hundido: float = _datos["hundido"] if en_el_agua and _estado == Estado.QUIETO and real < 0.5 else 0.0
		_modelo.position.y = move_toward(_modelo.position.y, -hundido, delta * 1.5)


## Mientras otro tiene el turno: lo mira de frente y se mueve a unos metros
## ("DISTANCIA_ACECHO"), despacio, rodeándolo un poco, sin salir de su zona.
## Devuelve [rumbo, rapidez].
const DISTANCIA_ACECHO := 7.0
func _acechar(hacia: Vector3, distancia: float) -> Array:
	var ideal := maxf(DISTANCIA_ACECHO, _rango_ataque + 4.0)
	var lento := minf(_velocidad * 0.35, 2.2)
	# Con correa: no se aleja de su lugar para acecharlo (solo lo mira).
	if casa != Vector3.INF and _plano_hasta(casa) > correa - 0.5 and hacia.dot(casa - global_position) < 0.0:
		return [hacia, 0.0]
	if distancia > ideal + 1.5:
		return [hacia, lento]
	if distancia < ideal - 2.5:
		# Retrocede sin darse vuelta: de frente al jugador.
		return [hacia, -lento * 0.6]
	# A la distancia: rodea despacio, cambiando de lado cada tanto.
	var lado := 1.0 if sin(Time.get_ticks_msec() / 1000.0 * 0.3 + get_instance_id() % 7) > 0.0 else -1.0
	return [hacia.rotated(Vector3.UP, lado * 1.2), lento * 0.5]


## Sabana: si ese lugar está dentro de lo que persigue desde su casa.
func _en_su_zona(lugar: Vector3) -> bool:
	return casa == Vector3.INF or _plano_hasta_desde(lugar, casa) < correa


func _plano_hasta(lugar: Vector3) -> float:
	return _plano_hasta_desde(global_position, lugar)


static func _plano_hasta_desde(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Si el jugador lo está mirando (o apuntando) más o menos de frente.
func _lo_mira() -> bool:
	var hacia_mi := (global_position - objetivo.global_position) * Vector3(1, 0, 1)
	if hacia_mi.length() < 0.01:
		return true
	return objetivo.direccion_mirada.normalized().dot(hacia_mi.normalized()) > cos(deg_to_rad(35.0))


## Gira el cuerpo hacia "rumbo" sin pasarse de su rapidez de giro y devuelve
## hacia dónde puede avanzar: hacia adelante, a toda velocidad si le falta
## poco por girar y más despacio si le falta mucho (de costado o atrás, gira en
## el lugar).
func _girar_hacia(rumbo: Vector3, delta: float) -> Vector3:
	var falta := wrapf(Fabrica.angulo_hacia(rumbo) - rotation.y, -PI, PI)
	rotation.y += clampf(falta, -_giro * delta, _giro * delta)
	return -transform.basis.z * clampf(cos(falta) * 2.0, 0.0, 1.0)


func _morder(distancia: float) -> void:
	_modelo.atacar()
	# El mono aullador tira un fruto en arco hacia donde está el jugador.
	if _datos.has("tira"):
		var fruto := ProyectilElefante.new()
		fruto.tipo = ProyectilElefante.Tipo.TRONCO
		var bola := Fabrica.esfera(0.16, Color(0.55, 0.45, 0.12))
		fruto.malla_propia = bola
		fruto.objetivo = objetivo
		fruto.destino = objetivo.global_position + objetivo.velocity * Vector3(1, 0, 1) * 0.5
		fruto.rodar_hacia = Vector3.ZERO
		get_parent().add_child(fruto)
		fruto.lanzar(Transform3D(Basis(), global_position + Vector3.UP * 0.8))
		_estado = Estado.ESPERANDO
		_temporizador = float(_datos["tira"])
		return
	if (
		objetivo.vivo and distancia <= _rango_ataque + TOLERANCIA_ATAQUE and _a_la_vista()
		and not objetivo.fuera_de_alcance(global_position.y)
	):
		if _datos.has("roba_balas") and objetivo.balas > 0:
			var cuantas := mini(int(_datos["roba_balas"]), objetivo.balas)
			objetivo.balas -= cuantas
			_robadas += cuantas
			objetivo.estado_cambiado.emit()
			objetivo.aviso.emit("¡Un macaco te robó %d balas! Bajalo para recuperarlas" % cuantas)
			Sonido.efecto("sin_balas", -4.0, 1.4)
			# Escapa: se aleja más de lo común.
			_estado = Estado.RETROCEDIENDO
			_temporizador = TIEMPO_RETROCESO * 3.0
			return
		objetivo.recibir_danio(1, global_position)
	_estado = Estado.RETROCEDIENDO
	_temporizador = TIEMPO_RETROCESO


## Sale corriendo hacia donde está mirando (estuvo apuntando al jugador mientras
## se preparaba).
func _embestir() -> void:
	_estado = Estado.EMBISTIENDO
	_rumbo_embestida = -transform.basis.z
	_temporizador = _embestida["metros"] / _embestida["velocidad"]
	# Con "arco" arranca de a poco: corre un poco más para hacer los mismos metros.
	if _datos.has("arco") and _datos["arco"].has("salta"):
		_temporizador += _embestida["velocidad"] / (2.0 * _datos["arco"]["salta"])
	_modelo.preparar(false)
	_modelo.ojos_rojos(true)


## Lo tiene adelante, pegado, en su camino y más o menos a su altura.
func _topa_al_jugador(al_jugador: Vector3) -> bool:
	var adelante := al_jugador.dot(_rumbo_embestida)
	var de_costado := (al_jugador - _rumbo_embestida * adelante).length()
	return (
		objetivo.vivo
		and adelante > 0.0
		and adelante <= radio() + ALCANCE_TOPETAZO
		and de_costado <= ANCHO_TOPETAZO
		and absf(objetivo.global_position.y - global_position.y) < ALTO_TOPETAZO
		and not objetivo.fuera_de_alcance(global_position.y)
	)


## El topetazo: saca un corazón y manda al jugador lejos, hacia donde iba ella.
func _topar() -> void:
	_modelo.atacar()
	objetivo.recibir_danio(1, objetivo.global_position - _rumbo_embestida, _embestida["empuje"])
	_estado = Estado.RETROCEDIENDO
	_temporizador = TIEMPO_RETROCESO


## Erró, chocó o la frenaron: se queda un momento parada antes de volver.
func _terminar_embestida() -> void:
	_modelo.ojos_rojos(false)
	_estado = Estado.ESPERANDO
	_temporizador = _embestida["descanso"]


## Si lo que lo frena es un reborde bajo, se sube a él.
func _subir_el_reborde(mover: Vector3) -> bool:
	mover.y = 0.0
	if mover.length() < 0.01:
		return false
	var desde := global_position + mover.normalized() * (_tamano.z * 0.5 + 0.2) + Vector3.UP * ALTO_REBORDE
	var hasta := desde + Vector3.DOWN * ALTO_REBORDE
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, Reglas.CAPA_MUNDO, [get_rid()])
	var piso := get_world_3d().direct_space_state.intersect_ray(consulta)
	if piso.is_empty() or piso["position"].y <= global_position.y + 0.005:
		return false
	global_position.y = piso["position"].y + 0.02
	return true


func _en_otro_nivel() -> bool:
	return en_terrazas and absf(objetivo.global_position.y - global_position.y) > ALTO_DE_VISTA


## Si hay suelo donde va a pisar (un paso más allá de su cuerpo), sin un
## escalón para abajo.
func _hay_piso_hacia(direccion: Vector3) -> bool:
	direccion.y = 0.0
	var desde := global_position + direccion.normalized() * (radio() + 0.5) + Vector3.UP * 0.5
	var hasta := desde + Vector3.DOWN * (0.5 + CAIDA_MAXIMA)
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, Reglas.CAPA_MUNDO, [get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(consulta).is_empty()


## Que no haya nada en el medio (una baranda, la pared del río): sin esto
## mordían a través del puente.
func _a_la_vista() -> bool:
	var desde := global_position + Vector3.UP * 0.4
	var hasta := objetivo.global_position + Vector3.UP * 0.4
	# El mono mira desde su rama: el rayo arrancaba adentro de la rama y nunca
	# lo veía (no tiraba nunca).
	if _datos.has("tira"):
		desde += (hasta - desde).normalized() * 0.8
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, Reglas.CAPA_MUNDO, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(consulta).is_empty()


## Adónde ir para llegar al jugador: derecho, o si el río está en el medio,
## primero a la entrada del puente de este lado y, ya arriba, hasta la salida
## del otro (en la mitad del puente ya está "del lado" del jugador, pero si
## encara derecho choca contra la baranda).
## Como un animal de verdad: avanza para donde mira y dobla en arco (cuanto
## más rápido, más abierto); si tiene que girar mucho, afloja. Parado gira de
## a pasitos, alrededor de las patas de atrás. Devuelve la velocidad (m/s).
func _girar_en_arco(rumbo: Vector3, rapidez: float, delta: float) -> Vector3:
	var arco: Dictionary = _datos["arco"]
	var falta := wrapf(Fabrica.angulo_hacia(rumbo) - rotation.y, -PI, PI)
	var quiere := rapidez
	if rapidez > 0.0 and absf(falta) > 0.5:
		quiere = maxf(rapidez * 0.45, minf(rapidez, ANDAR_PARA_GIRAR))
	var frena := absf(quiere) < absf(_avance) or quiere * _avance < 0.0
	var acelera: float = arco.get("salta", arco["acelera"]) if _estado == Estado.EMBISTIENDO else arco["acelera"]
	_avance = move_toward(_avance, quiere, (arco["frena"] if frena else acelera) * delta)
	var anda := clampf(absf(_avance) / ANDAR_PARA_GIRAR, 0.0, 1.0)
	var giro_max: float = absf(_avance) / arco["radio"] + arco["parado"] * (1.0 - anda)
	var antes := -transform.basis.z
	rotation.y += clampf(falta, -giro_max * delta, giro_max * delta)
	var adelante := -transform.basis.z
	return adelante * _avance + (adelante - antes) * arco["patas_atras"] / delta


func _por_donde_ir() -> Vector3:
	var destino := objetivo.global_position
	if _datos.get("jauria", false):
		# En jauría: si otra ya lo persigue, lo encara desde el otro lado.
		for otro in _cazadores_vivos():
			if otro == self:
				break
			if otro._datos.get("jauria", false) and _distancia_al_objetivo() > _rango_ataque + 1.0:
				var del_otro := (destino - otro.global_position) * Vector3(1, 0, 1)
				if del_otro.length() > 0.1:
					return destino + del_otro.normalized() * 2.5
	if rio == null:
		return destino
	var punta := Rio.LARGO_PUENTE * 0.5 + 1.0
	var al_puente := global_position - Vector3(rio.x_puente, 0.0, rio.z_puente)
	var yo_arriba := absf(al_puente.x) < Rio.ANCHO_PUENTE * 0.5 - radio() and absf(al_puente.z) < punta + 0.5
	var el_arriba := absf(destino.x - rio.x_puente) < Rio.ANCHO_PUENTE * 0.5 and absf(destino.z - rio.z_puente) < punta
	var su_lado := signf(destino.z - rio.z_en(destino.x))
	if yo_arriba:
		if el_arriba or signf(al_puente.z) == su_lado and absf(al_puente.z) > punta - 0.5:
			return destino
		return Vector3(rio.x_puente, global_position.y, rio.z_puente + su_lado * punta)
	var mi_lado := signf(global_position.z - rio.z_en(global_position.x))
	if mi_lado == su_lado and not el_arriba:
		return destino
	return Vector3(rio.x_puente, global_position.y, rio.z_puente + mi_lado * punta)


## Si choca contra un árbol, rodea un rato hacia un costado.
func _esquivar_obstaculos(direccion: Vector3, delta: float) -> Vector3:
	if _chocado and _desvio <= 0.0:
		_desvio = 0.6
		_lado_desvio = 1.0 if randf() < 0.5 else -1.0
	if _desvio > 0.0:
		_desvio -= delta
		return direccion.rotated(Vector3.UP, _lado_desvio * deg_to_rad(70.0))
	return direccion


func _mantener_en_la_isla() -> void:
	var plano := Vector2(global_position.x, global_position.z)
	if plano.length() > limite_radio:
		plano = plano.normalized() * limite_radio
		global_position.x = plano.x
		global_position.z = plano.y


func _morir() -> void:
	# El macaco suelta las balas que robó.
	for i in _robadas:
		var bala := Recolectable.new()
		bala.tipo = Recolectable.Tipo.BALA
		bala.add_to_group("balas_nivel")
		get_parent().add_child.call_deferred(bala)
		bala.set_deferred("global_position", global_position + Vector3(cos(i * 2.1), 0.0, sin(i * 2.1)) * 0.5)
	_robadas = 0
	# Si venía corriendo sigue de largo unos metros mientras cae (antes se
	# frenaba en seco en el lugar).
	_inercia = Vector3(velocity.x, 0.0, velocity.z).limit_length(8.0)
	if _inercia.length() < 1.5:
		_inercia = Vector3.ZERO
	_estado = Estado.MUERTO
	_soltar_turno()
	collision_layer = 0
	collision_mask = Reglas.CAPA_MUNDO
	var nivel_agua: float = agua.call(global_position.x, global_position.z) if agua.is_valid() else -INF
	var en_el_agua := nivel_agua > global_position.y + 0.05
	_modelo.cae_en_el_agua = en_el_agua
	_modelo.morir()
	if en_el_agua:
		Efectos.salpicadura(get_parent(), Vector3(global_position.x, nivel_agua, global_position.z), Vector3.ZERO, 1.2)
	else:
		Efectos.polvo(get_parent(), global_position)
	Sonido.efecto("muerte", -6.0, randf_range(0.9, 1.1))
	# Queda tirado un rato y después se hunde despacio en el suelo (antes se
	# aplastaba de golpe como una hoja). Si está sobre algo fino (la rama del
	# mono, un puente de tablas) no se hunde: lo atravesaba y se veía colgando
	# abajo. Ahí se achica hasta desaparecer.
	var tween := create_tween()
	tween.tween_interval(4.0)
	if _sobre_el_suelo():
		tween.tween_property(self, "position:y", position.y - maxf(_tamano.y, 0.6) * 1.2, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		tween.tween_property(self, "scale", Vector3.ONE * 0.01, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)
	murio.emit(self)


## Muerto: se desliza con el envión que traía, pegado al piso, hasta frenar.
func _seguir_de_largo(delta: float) -> void:
	if _inercia == Vector3.ZERO:
		return
	velocity = _inercia
	velocity.y = -_gravedad * 0.5
	move_and_slide()
	_inercia = _inercia.move_toward(Vector3.ZERO, FRENADA_MUERTO * delta)


## Si lo que tiene abajo es el suelo del nivel (no una rama ni un puente).
func _sobre_el_suelo() -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.3, global_position + Vector3.DOWN * 1.0, Reglas.CAPA_MUNDO, [get_rid()])
	var piso := get_world_3d().direct_space_state.intersect_ray(rayo)
	if piso.is_empty():
		return true
	var cuerpo := piso["collider"] as Node
	return cuerpo != null and cuerpo.name in ["Terreno", "Suelo"]


func _armar_cuerpo(largo_modelo: float) -> void:
	add_child(Fabrica.colision_caja(_tamano, Vector3.UP * _tamano.y * 0.5))
	if ModeloPez.ARCHIVOS_PECES.has(especie):
		_modelo = ModeloPez.new()
	else:
		_modelo = ModeloSabana.new() if ModeloSabana.ARCHIVOS_SABANA.has(especie) else ModeloAnimal.new()
	add_child(_modelo)
	if _modelo is ModeloSabana:
		_modelo.escala = _datos.get("escala", 1.0)
	_modelo.armar(especie, largo_modelo)
