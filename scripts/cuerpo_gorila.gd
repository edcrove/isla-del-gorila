class_name CuerpoGorila
extends SkeletonModifier3D
## El cuerpo del gorila movido por código, cuadro a cuadro, sobre el esqueleto
## del modelo (un Bip01 de 3ds Max). Reemplaza a sus cuatro animaciones de
## Sketchfab, que se veían duras: andaba a los saltos con las dos manos juntas
## (un ciclo de 0,53 s) y el ataque duraba 0,2 s.
##
## - Anda en cuatro patas apoyando los nudillos, en secuencia diagonal (pie,
##   mano del otro lado, el otro pie, la otra mano). Cada mano y cada pie se
##   queda clavado en el piso mientras apoya (en el mundo, no en el cuerpo): no
##   patina aunque acelere, frene o gire. Al levantarse va hacia donde va a
##   estar su lugar cuando apoye de nuevo.
## - El peso va en los hombros: bajan cuando una mano tiene que estirarse, y se
##   ladean hacia la mano que apoya.
## - Quieto respira (más fuerte después de correr o atacar), mueve el peso y
##   mira alrededor; si tiene a quién mirar, gira la cabeza hacia ahí.
## - Las acciones (golpe al pecho, manotazo, embestida, golpe al piso, tirar,
##   rugir...) son poses clave en el tiempo (ACCIONES) que se mezclan con el
##   andar: entran y salen de a poco, sin cortes.
## - Los tiros lo sacuden (reaccionar): un empujón amortiguado, no una pose fija.

## Los ejes del cuerpo en el espacio del esqueleto (que viene de 3ds Max:
## arriba es +Z): x su izquierda, y arriba, z adelante.
const CUERPO := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))

## Brazo o pierna: raíz, medio y punta (muñeca o tobillo).
const MIEMBROS := {
	"mano_i": ["Bip01 L UpperArm", "Bip01 L Forearm", "Bip01 L Hand"],
	"mano_d": ["Bip01 R UpperArm", "Bip01 R Forearm", "Bip01 R Hand"],
	"pie_i": ["Bip01 L Thigh", "Bip01 L Calf", "Bip01 L Foot"],
	"pie_d": ["Bip01 R Thigh", "Bip01 R Calf", "Bip01 R Foot"],
}
## Hacia dónde salen los codos (atrás y afuera, como los del gorila al apoyar
## los nudillos) y las rodillas (adelante y afuera), del lado izquierdo; el
## derecho es el espejo. Con los brazos en el aire (en una acción), los codos
## van afuera y abajo.
const POLO_CODO := Vector3(0.55, 0.1, -1.0)
const POLO_CODO_ARRIBA := Vector3(0.9, -0.5, -0.3)
const POLO_RODILLA := Vector3(0.45, 0.1, 1.0)

## Andar: en qué momento del ciclo despega cada uno (secuencia diagonal, como
## los gorilas), qué parte del ciclo apoya, y cuánto avanza el cuerpo en un
## ciclo (unidades del esqueleto: la cadera está a 1,05) según la rapidez.
const FASE_ANDAR := {"pie_i": 0.0, "mano_d": 0.22, "pie_d": 0.5, "mano_i": 0.72}
const APOYO_ANDAR := 0.64
## Galope (al cargar): las dos manos casi juntas y después los dos pies.
const FASE_GALOPE := {"mano_i": 0.0, "mano_d": 0.1, "pie_i": 0.5, "pie_d": 0.62}
const APOYO_GALOPE := 0.4
## Largo del ciclo: crece con la rapidez (u/s) y se topea.
const CICLO_BASE := 0.75
const CICLO_POR_RAPIDEZ := 0.28
const CICLO_MAXIMO := 2.6
## A partir de esta rapidez (u/s) pasa a galopar (y vuelve a andar por debajo
## de la otra: así no titubea entre los dos).
const GALOPE_DESDE := 2.6
const GALOPE_HASTA := 2.1
## Cuánto se levantan al dar el paso (u).
const ALTO_PASO := {"mano": 0.16, "pie": 0.1}
const ALTO_PASO_GALOPE := {"mano": 0.32, "pie": 0.22}
## Quieto: si una mano o un pie quedó más lejos que esto de su lugar, da un
## paso para acomodarse (de a uno).
const ACOMODAR := 0.16
const TIEMPO_ACOMODAR := 0.34
## Más lejos que esto, despega aunque le falte para terminar de apoyar.
const ESTIRADO := 0.55
## Por debajo de esta rapidez (u/s) no anda: está quieto.
const QUIETO := 0.12
## Alcance de los brazos que se usa al apoyar (de 1): el resto, los hombros bajan.
const ALCANCE := 0.96
## Dormido y más lejos que esto de la cámara (m), no se lo mueve.
const LEJOS := 60.0

## Una acción: largo (segundos), poses clave [segundo, pose] y momentos con
## nombre (para que el juego haga el daño justo cuando pega). Cada pose
## hereda lo que no diga de la anterior. "curva" dice cómo se llega a esa
## clave: "suave" (arranca y llega despacio), "golpe" (acelera hasta pegar) o
## "salida" (sale rápido y llega despacio).
## Los canales:
## - alto, adelante: la cadera (u).
## - erguir: grados que se para (la parte de adelante sube, sobre la cadera).
## - torcer: grados que giran los hombros hacia la izquierda.
## - ladear: grados que se inclina hacia su izquierda.
## - agachar: grados que baja la cabeza (negativo: la levanta).
## - boca: cuánto abre la boca (0 a 1).
## - mano_i, mano_d: dónde va cada mano (u, ejes del cuerpo desde el piso bajo
##   la cadera, en reposo) y peso_i, peso_d cuánto manda eso sobre el andar.
##   pecho_i, pecho_d: cuánto se mueve ese lugar con el pecho (1: va pegado al
##   pecho aunque se pare; 0: queda fijo respecto del piso).
const NEUTRO := {
	"alto": 0.0, "adelante": 0.0, "erguir": 0.0, "torcer": 0.0, "ladear": 0.0, "agachar": 0.0,
	"boca": 0.0, "mano_i": Vector3(0.46, 0.3, 1.09), "mano_d": Vector3(-0.46, 0.3, 1.09),
	"peso_i": 0.0, "peso_d": 0.0, "pecho_i": 0.0, "pecho_d": 0.0,
}
## La última clave de casi todas: vuelve a la pose neutra, saliendo rápido.
const VUELTA := {
	"alto": 0.0, "adelante": 0.0, "erguir": 0.0, "torcer": 0.0, "ladear": 0.0, "agachar": 0.0,
	"boca": 0.0, "mano_i": Vector3(0.46, 0.3, 1.09), "mano_d": Vector3(-0.46, 0.3, 1.09),
	"peso_i": 0.0, "peso_d": 0.0, "pecho_i": 0.0, "pecho_d": 0.0, "curva": "salida",
}
## "plantar" en una clave: las manos que están en el piso por la acción
## quedan apoyadas ahí (después no se arrastran de vuelta: dan un paso).
## "mantener": la acción no termina, queda en la última pose (al morir).
const ACCIONES := {
	# Se para y se golpea el pecho, alternando las manos, y ruge.
	"pecho":
	{
		"largo": 1.9, "momentos": {"pecho": 0.52},
		"claves":
		[
			[0.0, {}],
			[0.38, {"erguir": 62.0, "alto": -0.22, "adelante": -0.05, "agachar": -12.0, "boca": 0.4,
				"mano_i": Vector3(0.55, 1.05, 0.75), "mano_d": Vector3(-0.55, 1.05, 0.75),
				"peso_i": 1.0, "peso_d": 1.0, "pecho_i": 1.0, "pecho_d": 1.0}],
			[0.52, {"mano_i": Vector3(0.2, 1.15, 0.98), "mano_d": Vector3(-0.62, 1.0, 0.6), "ladear": 4.0, "curva": "golpe", "boca": 0.9}],
			[0.66, {"mano_i": Vector3(0.6, 1.0, 0.6), "mano_d": Vector3(-0.2, 1.15, 0.98), "ladear": -4.0, "curva": "golpe"}],
			[0.8, {"mano_i": Vector3(0.2, 1.15, 0.98), "mano_d": Vector3(-0.62, 1.0, 0.6), "ladear": 4.0, "curva": "golpe"}],
			[0.94, {"mano_i": Vector3(0.6, 1.0, 0.6), "mano_d": Vector3(-0.2, 1.15, 0.98), "ladear": -4.0, "curva": "golpe"}],
			[1.08, {"mano_i": Vector3(0.2, 1.15, 0.98), "mano_d": Vector3(-0.62, 1.0, 0.6), "ladear": 3.0, "curva": "golpe"}],
			[1.22, {"mano_i": Vector3(0.62, 1.1, 0.7), "mano_d": Vector3(-0.62, 1.1, 0.7), "ladear": 0.0, "agachar": -22.0, "boca": 1.0}],
			[1.5, {"erguir": 55.0, "boca": 0.8}],
			[1.9, VUELTA],
		],
	},
	# Manotazo con la izquierda: se carga (hombros girados, el brazo atrás y
	# arriba), barre de afuera hacia adentro y sigue de largo.
	"manotazo":
	{
		"largo": 1.25, "momentos": {"golpe": 0.56},
		"claves":
		[
			[0.0, {}],
			[0.42, {"erguir": 30.0, "alto": -0.1, "torcer": 38.0, "ladear": 8.0, "agachar": -6.0, "boca": 0.5,
				"mano_i": Vector3(0.95, 1.5, 0.3), "peso_i": 1.0, "pecho_i": 0.5}],
			[0.56, {"curva": "golpe", "torcer": -42.0, "ladear": -8.0, "erguir": 20.0, "agachar": 6.0, "boca": 1.0,
				"mano_i": Vector3(-0.4, 0.8, 1.8)}],
			[0.74, {"curva": "salida", "torcer": -48.0, "erguir": 10.0, "mano_i": Vector3(-0.8, 0.45, 1.35), "boca": 0.6}],
			[1.25, VUELTA],
		],
	},
	# Embestida: se agazapa, salta hacia adelante con los dos brazos por
	# delante y cae apoyando las manos lejos.
	"embestida":
	{
		"largo": 1.4, "momentos": {"salto": 0.42, "golpe": 0.62},
		"claves":
		[
			[0.0, {}],
			[0.42, {"alto": -0.2, "adelante": -0.15, "erguir": -6.0, "agachar": 18.0, "boca": 0.3}],
			[0.52, {"curva": "golpe", "alto": 0.04, "adelante": 0.3, "erguir": 18.0, "agachar": -4.0, "boca": 1.0,
				"mano_i": Vector3(0.5, 1.0, 1.9), "mano_d": Vector3(-0.5, 1.0, 1.9),
				"peso_i": 1.0, "peso_d": 1.0, "pecho_i": 0.4, "pecho_d": 0.4}],
			[0.66, {"curva": "golpe", "erguir": 8.0, "adelante": 0.35, "mano_i": Vector3(0.5, 0.6, 2.05), "mano_d": Vector3(-0.5, 0.6, 2.05)}],
			[0.82, {"curva": "golpe", "erguir": -4.0, "alto": -0.08, "adelante": 0.2, "agachar": 8.0, "boca": 0.5,
				"mano_i": Vector3(0.5, 0.3, 1.7), "mano_d": Vector3(-0.5, 0.3, 1.7), "pecho_i": 0.0, "pecho_d": 0.0,
				"plantar": true}],
			[1.0, {"peso_i": 0.0, "peso_d": 0.0}],
			[1.4, VUELTA],
		],
	},
	# Golpe al piso: se para con los dos puños bien arriba, los lleva un poco
	# más atrás y los baja juntos contra el suelo.
	"golpe_piso":
	{
		"largo": 1.8, "momentos": {"golpe": 0.9},
		"claves":
		[
			[0.0, {}],
			[0.5, {"erguir": 68.0, "alto": -0.24, "adelante": -0.1, "agachar": -18.0, "boca": 0.7,
				"mano_i": Vector3(0.38, 2.55, 0.45), "mano_d": Vector3(-0.38, 2.55, 0.45), "peso_i": 1.0, "peso_d": 1.0}],
			[0.72, {"erguir": 74.0, "mano_i": Vector3(0.32, 2.7, 0.15), "mano_d": Vector3(-0.32, 2.7, 0.15), "boca": 0.9, "agachar": -24.0}],
			[0.9, {"curva": "golpe", "erguir": -4.0, "alto": -0.16, "adelante": 0.05, "agachar": 18.0, "boca": 1.0,
				"mano_i": Vector3(0.36, 0.28, 1.5), "mano_d": Vector3(-0.36, 0.28, 1.5), "plantar": true}],
			[1.15, {"boca": 0.5, "agachar": 10.0, "peso_i": 0.0, "peso_d": 0.0}],
			[1.8, VUELTA],
		],
	},
	# Tira un coco: se para, lleva la derecha atrás de la cabeza y la descarga.
	"tirar":
	{
		"largo": 1.25, "momentos": {"soltar": 0.6},
		"claves":
		[
			[0.0, {}],
			[0.45, {"erguir": 48.0, "alto": -0.14, "torcer": -22.0, "ladear": -6.0, "agachar": -10.0, "boca": 0.3,
				"mano_d": Vector3(-0.45, 2.45, -0.15), "peso_d": 1.0}],
			[0.62, {"curva": "golpe", "torcer": 24.0, "ladear": 4.0, "erguir": 30.0, "mano_d": Vector3(-0.25, 1.7, 1.7), "boca": 0.8}],
			[0.8, {"curva": "salida", "erguir": 15.0, "torcer": 20.0, "mano_d": Vector3(-0.3, 0.6, 1.5)}],
			[1.25, VUELTA],
		],
	},
	# Ruge con la cabeza en alto, sacudiéndola (enojado por los tiros).
	"rugir":
	{
		"largo": 1.4, "momentos": {},
		"claves":
		[
			[0.0, {}],
			[0.3, {"erguir": 22.0, "alto": -0.05, "agachar": -28.0, "boca": 1.0, "torcer": 8.0}],
			[0.6, {"torcer": -8.0, "ladear": 3.0}],
			[0.9, {"torcer": 6.0, "ladear": -3.0, "boca": 0.9}],
			[1.4, VUELTA],
		],
	},
	# Frena de golpe al terminar una carga sin alcanzar a nadie.
	"frenar":
	{
		"largo": 0.8, "momentos": {},
		"claves": [[0.0, {}], [0.18, {"erguir": 16.0, "adelante": -0.12, "agachar": -8.0, "boca": 0.4}], [0.8, VUELTA]],
	},
	# Muere: un último rugido y se desploma de panza.
	"morir":
	{
		"largo": 1.6, "momentos": {}, "mantener": true,
		"claves":
		[
			[0.0, {}],
			[0.35, {"erguir": 35.0, "alto": -0.1, "agachar": -30.0, "boca": 1.0}],
			[0.8, {"curva": "golpe", "erguir": -8.0, "alto": -0.55, "agachar": 25.0, "boca": 0.5, "ladear": 12.0,
				"mano_i": Vector3(0.95, 0.25, 1.0), "mano_d": Vector3(-0.95, 0.25, 1.0), "peso_i": 1.0, "peso_d": 1.0}],
			[1.6, {"alto": -0.62, "ladear": 15.0, "boca": 0.3, "agachar": 30.0}],
		],
	},
}

## Hacia dónde mira (en el mundo; sin punto, mira alrededor) y cuánto.
var mirar := Vector3(NAN, NAN, NAN)
var mirar_peso := 1.0
## Dormido: echado, la cabeza baja y respirando lento.
var dormido := false
## Muerto: no respira, no mira ni da pasos.
var muerto := false
## Para las pruebas: cuánto le faltó a cada mano y pie para llegar (m) y cuáles
## están apoyados.
var errores := {}
## Dónde quedó cada muñeca y tobillo en el mundo (para las pruebas: lo que
## Godot deja leer después del cuadro es la pose sin este modificador).
var puntas := {}
## Cuánto tiempo lleva gastado moviendo el cuerpo, y en cuántos cuadros.
var microsegundos := 0
var cuadros := 0

var _listo := false
var _huesos := {}
var _miembros := {}
## Por mano o pie: apoyado, dónde (en el mundo), desde dónde despegó, hacia
## dónde va, cuánto del paso lleva (0 a 1) y cuánto dura (s).
var _patas := {}
var _fase := 0.0
var _andaba := false
var _galope := false
var _peso_galope := 0.0
var _vel := Vector3.ZERO
var _giro := 0.0
var _pos_anterior := Vector3(NAN, NAN, NAN)
var _yaw_anterior := 0.0
var _tiempo := 0.0
## Cuánto lo cansó lo último que hizo (0 a 1): respira más fuerte.
var _cansancio := 0.0
## Mirar alrededor cuando no tiene a quién mirar.
var _mirada := Vector2.ZERO
var _mirada_meta := Vector2.ZERO
var _proxima_mirada := 1.5
## Cabeza: dirección suavizada (en el esqueleto).
var _cabeza_dir := Vector3.ZERO
## La acción que está haciendo, cuánto lleva, a qué velocidad, y su peso
## (sube al empezar y baja al terminar).
var _accion := ""
var _accion_t := 0.0
var _accion_vel := 1.0
var _claves: Array = []
## La pose de la acción anterior al cortarla (para que no salte).
var _pose_saliente := {}
var _peso_saliente := 0.0
## Reacción a un golpe: [erguir, ladear, torcer], como resorte amortiguado.
var _sacudida := Vector3.ZERO
var _sacudida_vel := Vector3.ZERO
## Los hombros bajan cuando las manos tienen que estirarse (suavizado).
var _hombros := 0.0
## Y la cadera, para los pies (u).
var _cadera := 0.0
var _dormir := 0.0
var _plantar_pendiente := false
var _al_azar := RandomNumberGenerator.new()


# --- Lo que usa el modelo -------------------------------------------------------


## Empieza una acción (ver ACCIONES). "velocidad" la acelera o la frena.
func hacer(nombre: String, velocidad := 1.0) -> void:
	if not ACCIONES.has(nombre):
		push_error("gorila: no hay acción %s" % nombre)
		return
	if _accion != "":
		_pose_saliente = _pose_accion()
		_peso_saliente = _peso_accion()
	_accion = nombre
	_accion_t = 0.0
	_accion_vel = velocidad
	_claves = _resolver(ACCIONES[nombre]["claves"])


func accion() -> String:
	return _accion


## En qué segundo de la acción pasa ese momento (con la velocidad dada).
static func momento(nombre: String, cual: String, velocidad := 1.0) -> float:
	return float(ACCIONES[nombre]["momentos"].get(cual, 0.0)) / velocidad


static func largo(nombre: String, velocidad := 1.0) -> float:
	return float(ACCIONES[nombre]["largo"]) / velocidad


## Un tiro o un golpe desde "desde" (en el mundo): se echa para atrás y para
## el costado, y se le pasa solo.
func reaccionar(desde: Vector3, fuerza := 1.0) -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null:
		return
	var local := CUERPO.inverse() * (esqueleto.global_transform.affine_inverse() * desde)
	var lado := signf(local.x) if absf(local.x) > 0.05 else 1.0
	_sacudida_vel += Vector3(330.0, -170.0 * lado, 130.0 * lado) * fuerza
	_cansancio = minf(_cansancio + 0.15, 1.0)


func cansar(cuanto: float) -> void:
	_cansancio = clampf(_cansancio + cuanto, 0.0, 1.0)


# --- Cada cuadro ----------------------------------------------------------------


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null:
		return
	# Dormido y lejos de la cámara nadie lo ve: no se lo mueve (queda en su
	# pose de reposo, en cuatro patas).
	var camara := get_viewport().get_camera_3d()
	if dormido and _dormir >= 1.0 and camara and camara.global_position.distance_to(esqueleto.global_position) > LEJOS:
		return
	var desde := Time.get_ticks_usec()
	if not _listo:
		_preparar(esqueleto)
	delta = minf(delta, 1.0 / 20.0)
	_tiempo += delta
	_medir_movimiento(esqueleto, delta)
	_avanzar_accion(delta)
	_avanzar_sacudida(delta)
	_cansancio = maxf(_cansancio - delta * 0.12, 0.0)
	_dormir = move_toward(_dormir, 1.0 if dormido else 0.0, delta * 0.8)
	var pose := _pose_total()
	_poner_descanso(esqueleto)
	_mover_patas(esqueleto, delta)
	_posar_tronco(esqueleto, pose, delta)
	_posar_cabeza(esqueleto, pose, delta)
	_posar_miembros(esqueleto, pose)
	_plantar_pendiente = false
	microsegundos += Time.get_ticks_usec() - desde
	cuadros += 1


func _preparar(esqueleto: Skeleton3D) -> void:
	_listo = true
	_al_azar.seed = 1234
	for nombre in ["Bip01 Pelvis", "Bip01 Spine", "Bip01 Spine1", "Bip01 Spine2", "Bip01 Neck",
			"Bip01 Head", "Bone01", "Bip01 L Clavicle", "Bip01 R Clavicle"]:
		_huesos[nombre] = _buscar(esqueleto, nombre)
	for miembro: String in MIEMBROS:
		var indices: Array = []
		for nombre: String in MIEMBROS[miembro]:
			indices.append(_buscar(esqueleto, nombre))
		_miembros[miembro] = indices
		_patas[miembro] = {
			"apoyada": true, "donde": Vector3.ZERO, "desde": Vector3.ZERO, "hacia": Vector3.ZERO,
			"paso": 0.0, "dura": TIEMPO_ACOMODAR, "por_fase": false,
			# Su lugar en reposo (en el esqueleto).
			"casa": esqueleto.get_bone_global_rest(indices[2]).origin,
		}
	_plantar_todo(esqueleto)


func _buscar(esqueleto: Skeleton3D, nombre: String) -> int:
	for i in esqueleto.get_bone_count():
		if esqueleto.get_bone_name(i).begins_with(nombre + "_"):
			return i
	push_error("gorila: no hay hueso %s" % nombre)
	return -1


## Todas las manos y pies en su lugar (al empezar, o si lo movieron de golpe).
func _plantar_todo(esqueleto: Skeleton3D) -> void:
	for miembro: String in _patas:
		var pata: Dictionary = _patas[miembro]
		pata["apoyada"] = true
		pata["donde"] = esqueleto.global_transform * (pata["casa"] as Vector3)


func _poner_descanso(esqueleto: Skeleton3D) -> void:
	for i in esqueleto.get_bone_count():
		esqueleto.set_bone_pose(i, esqueleto.get_bone_rest(i))


## Rapidez y giro del cuerpo, medidos en el mundo (así cuenta también cuando
## lo empujan los tiros).
func _medir_movimiento(esqueleto: Skeleton3D, delta: float) -> void:
	var lugar := esqueleto.global_position
	var yaw := esqueleto.global_basis.get_euler().y
	if not _pos_anterior.is_finite() or lugar.distance_to(_pos_anterior) > 4.0:
		_pos_anterior = lugar
		_yaw_anterior = yaw
		_vel = Vector3.ZERO
		_plantar_todo(esqueleto)
		return
	var vel := (lugar - _pos_anterior) / delta
	vel.y = 0.0
	var mezcla := 1.0 - exp(-12.0 * delta)
	_vel = _vel.lerp(vel, mezcla)
	_giro = lerpf(_giro, wrapf(yaw - _yaw_anterior, -PI, PI) / delta, mezcla)
	_pos_anterior = lugar
	_yaw_anterior = yaw


# --- Manos y pies ----------------------------------------------------------------


func _mover_patas(esqueleto: Skeleton3D, delta: float) -> void:
	var al_mundo := esqueleto.global_transform
	var escala := al_mundo.basis.get_scale().x
	# Rapidez en unidades del esqueleto por segundo (el giro también hace andar).
	var rapidez := _vel.length() / escala + absf(_giro) * 0.55
	if _galope and rapidez < GALOPE_HASTA:
		_galope = false
	elif not _galope and rapidez > GALOPE_DESDE:
		_galope = true
	_peso_galope = move_toward(_peso_galope, 1.0 if _galope else 0.0, delta * 3.0)
	var fases: Dictionary = FASE_GALOPE if _galope else FASE_ANDAR
	var apoyo := APOYO_GALOPE if _galope else APOYO_ANDAR
	var ciclo := minf(CICLO_BASE + CICLO_POR_RAPIDEZ * rapidez, CICLO_MAXIMO)
	var andando := rapidez > QUIETO
	var periodo := ciclo / maxf(rapidez, 0.01)
	if andando:
		# Al arrancar empieza por una mano (la izquierda despega enseguida).
		if not _andaba:
			_fase = 0.5
		_fase = fposmod(_fase + delta / periodo, 1.0)
	_andaba = andando
	var alguna_en_el_aire := false
	for miembro: String in _patas:
		alguna_en_el_aire = alguna_en_el_aire or not _patas[miembro]["apoyada"]
	for miembro: String in _patas:
		var pata: Dictionary = _patas[miembro]
		var casa: Vector3 = al_mundo * (pata["casa"] as Vector3)
		var lejos: float = (pata["donde"] as Vector3).distance_to(casa) / escala
		var p := fposmod(_fase - float(fases[miembro]), 1.0)
		if pata["apoyada"]:
			var despegar := false
			pata["por_fase"] = false
			if andando and p >= apoyo and p < apoyo + (1.0 - apoyo) * 0.5:
				despegar = true
				pata["por_fase"] = true
				pata["dura"] = (1.0 - apoyo) * periodo
			elif not andando and lejos > ACOMODAR and not alguna_en_el_aire and _accion_quieta() and not muerto:
				despegar = true
				pata["dura"] = TIEMPO_ACOMODAR
				alguna_en_el_aire = true
			elif lejos > ESTIRADO and not muerto:
				despegar = true
				pata["dura"] = TIEMPO_ACOMODAR * 0.7
			if despegar:
				pata["apoyada"] = false
				pata["desde"] = pata["donde"]
				pata["paso"] = 0.0
		if not pata["apoyada"]:
			var avance := delta / maxf(pata["dura"], 0.05)
			if andando and pata["por_fase"]:
				var en_fase := (p - apoyo) / (1.0 - apoyo) if p >= apoyo else 1.0
				pata["paso"] = clampf(maxf(pata["paso"] + avance * 0.5, en_fase), 0.0, 1.0)
			else:
				pata["paso"] = minf(pata["paso"] + avance, 1.0)
			# Va hacia donde va a estar su lugar cuando apoye, más la mitad
			# de lo que el cuerpo avanza mientras apoya.
			var falta: float = (1.0 - pata["paso"]) * pata["dura"]
			var adelanto := _vel * (falta + (apoyo * periodo * 0.5 if andando else 0.0))
			pata["hacia"] = casa + adelanto
			var t: float = pata["paso"]
			var suave := t * t * (3.0 - 2.0 * t)
			var tipo := "mano" if miembro.begins_with("mano") else "pie"
			var alto: float = lerpf(ALTO_PASO[tipo], ALTO_PASO_GALOPE[tipo], _peso_galope)
			alto *= clampf(lejos / 0.3, 0.35, 1.0) if not andando else 1.0
			var arriba := al_mundo.basis * CUERPO.y
			pata["donde"] = (pata["desde"] as Vector3).lerp(pata["hacia"], suave) + arriba * alto * sin(PI * t)
			if pata["paso"] >= 1.0:
				pata["apoyada"] = true
				pata["donde"] = pata["hacia"]
				if tipo == "mano":
					_hombros -= 0.025 * (1.0 + _peso_galope)


## Quieto, acomoda las manos y los pies solo si la acción no los usa.
func _accion_quieta() -> bool:
	return _accion == "" or _peso_accion() < 0.3


## Cuánto anda en el aire cada mano o pie (0 a 1, el alto del paso).
func _en_el_aire(miembro: String) -> float:
	var pata: Dictionary = _patas[miembro]
	return 0.0 if pata["apoyada"] else sin(PI * float(pata["paso"]))


# --- Acciones -------------------------------------------------------------------


func _avanzar_accion(delta: float) -> void:
	_peso_saliente = move_toward(_peso_saliente, 0.0, delta * 5.0)
	if _accion == "":
		return
	var antes := _accion_t
	_accion_t += delta * _accion_vel
	for clave: Array in _claves:
		if (clave[1] as Dictionary).get("plantar", false) and antes < float(clave[0]) and _accion_t >= float(clave[0]):
			_plantar_pendiente = true
	var largo_accion: float = ACCIONES[_accion]["largo"]
	if _accion_t >= largo_accion:
		if ACCIONES[_accion].get("mantener", false):
			_accion_t = largo_accion
		else:
			_accion = ""


## Cada clave con todos los canales (heredados de la anterior).
func _resolver(claves: Array) -> Array:
	var resueltas: Array = []
	var anterior := NEUTRO.duplicate()
	for clave: Array in claves:
		var pose := anterior.duplicate()
		pose.merge(clave[1], true)
		resueltas.append([clave[0], pose])
		anterior = pose.duplicate()
		anterior.erase("curva")
		anterior.erase("plantar")
	return resueltas


func _pose_accion() -> Dictionary:
	if _accion == "" or _claves.is_empty():
		return NEUTRO.duplicate()
	var t := _accion_t
	for i in range(1, _claves.size()):
		if t <= float(_claves[i][0]):
			var t0: float = _claves[i - 1][0]
			var t1: float = _claves[i][0]
			var u := clampf((t - t0) / maxf(t1 - t0, 0.001), 0.0, 1.0)
			var b: Dictionary = _claves[i][1]
			match b.get("curva", "suave"):
				"golpe":
					u = u * u * u
				"salida":
					u = 1.0 - pow(1.0 - u, 2.0)
				_:
					u = u * u * (3.0 - 2.0 * u)
			return _mezclar(_claves[i - 1][1], b, u)
	return _claves[-1][1]


## Sube al empezar la acción y baja al terminar (sin cortes).
func _peso_accion() -> float:
	if _accion == "":
		return 0.0
	var largo_accion: float = ACCIONES[_accion]["largo"]
	var saliendo := 1.0 if ACCIONES[_accion].get("mantener", false) else clampf((largo_accion - _accion_t) / 0.2, 0.0, 1.0)
	return clampf(_accion_t / 0.12, 0.0, 1.0) * saliendo


func _mezclar(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var pose := {}
	for canal: String in NEUTRO:
		var va: Variant = a.get(canal, NEUTRO[canal])
		var vb: Variant = b.get(canal, NEUTRO[canal])
		pose[canal] = lerp(va, vb, u)
	return pose


## La pose de la acción mezclada con la neutra (el andar) según su peso, y con
## lo que quedaba de la acción anterior si se la cortó.
func _pose_total() -> Dictionary:
	var pose := _mezclar(NEUTRO, _pose_accion(), _peso_accion())
	if _peso_saliente > 0.0 and not _pose_saliente.is_empty():
		pose = _mezclar(pose, _pose_saliente, _peso_saliente * (1.0 - _peso_accion()))
	# Dormido: echado, apoyado sobre los codos.
	if _dormir > 0.0:
		var echado := {"alto": -0.45, "erguir": -8.0, "agachar": 38.0}
		for canal: String in echado:
			pose[canal] = lerpf(pose[canal], echado[canal], _dormir * _suave(_dormir))
	return pose


func _avanzar_sacudida(delta: float) -> void:
	# Resorte amortiguado (vuelve en medio segundo, con un rebote chico).
	var rigidez := 90.0
	var freno := 11.0
	_sacudida_vel += (-_sacudida * rigidez - _sacudida_vel * freno) * delta
	_sacudida += _sacudida_vel * delta


static func _suave(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


# --- Tronco, cabeza, brazos y piernas ------------------------------------------


func _posar_tronco(esqueleto: Skeleton3D, pose: Dictionary, delta: float) -> void:
	var t := _tiempo
	var aire_mi := _en_el_aire("mano_i")
	var aire_md := _en_el_aire("mano_d")
	var aire_pi := _en_el_aire("pie_i")
	var aire_pd := _en_el_aire("pie_d")
	# Respira: el pecho sube y baja (más rápido y más hondo si está cansado o
	# durmiendo más lento).
	var ritmo := lerpf(0.32, 0.75, _cansancio) * lerpf(1.0, 0.6, _dormir)
	var respiro := sin(t * TAU * ritmo) * lerpf(1.0, 2.6, _cansancio) * (0.0 if muerto else 1.0)
	# Quieto mueve el peso de un lado al otro, despacio.
	var quieto := clampf(1.0 - _vel.length() / 1.5, 0.0, 1.0)
	var vaiven := sin(t * 0.7) * 0.6 + sin(t * 1.9 + 1.3) * 0.3
	# Los hombros bajan para que las manos que apoyan lleguen al piso.
	_hombros = lerpf(_hombros, _bajar_hombros(esqueleto) * (1.0 - _peso_mano_max(pose)), 1.0 - exp(-14.0 * delta))
	var erguir: float = pose["erguir"] + _sacudida.x + respiro * 0.6 - _hombros
	erguir += -4.0 * _peso_galope * sin(_fase * TAU * 2.0)
	var ladear: float = pose["ladear"] + _sacudida.y + (aire_mi - aire_md) * 5.0 + vaiven * 1.5 * quieto
	var torcer: float = pose["torcer"] + _sacudida.z
	# Los hombros giran hacia la mano que va adelante.
	torcer += _adelanto_manos(esqueleto) * 22.0 * (1.0 - _peso_mano_max(pose))
	_cadera = lerpf(_cadera, _bajar_cadera(esqueleto), 1.0 - exp(-14.0 * delta))
	var cadera_alto: float = pose["alto"] - 0.03 * clampf(_vel.length() / 3.0, 0.0, 1.0) - _cadera
	cadera_alto += -0.025 * (aire_pi + aire_pd) + 0.02 * _peso_galope * sin(_fase * TAU * 2.0 + 1.0)
	var pelvis: int = _huesos["Bip01 Pelvis"]
	var izquierda := CUERPO.x
	var arriba := CUERPO.y
	var adelante := CUERPO.z
	var global_pelvis := esqueleto.get_bone_global_pose(pelvis)
	global_pelvis.origin += CUERPO * Vector3(vaiven * 0.015 * quieto, cadera_alto, pose["adelante"])
	# Más de la mitad del pararse va en la cadera; el resto se reparte en la
	# columna (la espalda se endereza de abajo hacia arriba).
	global_pelvis.basis = (
		Basis(izquierda, deg_to_rad(-erguir * 0.62))
		* Basis(adelante, deg_to_rad(-(aire_pi - aire_pd) * 2.0))
		* global_pelvis.basis
	)
	esqueleto.set_bone_global_pose(pelvis, global_pelvis)
	var columna := ["Bip01 Spine", "Bip01 Spine1", "Bip01 Spine2"]
	var reparto := [0.3, 0.35, 0.35]
	for k in columna.size():
		var hueso: int = _huesos[columna[k]]
		var g := esqueleto.get_bone_global_pose(hueso)
		var giro_pelvis := esqueleto.get_bone_global_pose(pelvis).basis * esqueleto.get_bone_global_rest(pelvis).basis.inverse()
		var su_arriba := (giro_pelvis * arriba).normalized()
		var su_adelante := (giro_pelvis * adelante).normalized()
		var su_izquierda := (giro_pelvis * izquierda).normalized()
		var parte: float = reparto[k]
		g.basis = (
			Basis(su_arriba, deg_to_rad(torcer * parte))
			* Basis(su_adelante, deg_to_rad(-ladear * parte))
			* Basis(su_izquierda, deg_to_rad(-erguir * 0.38 * parte))
			* g.basis
		)
		esqueleto.set_bone_global_pose(hueso, g)
	# Las clavículas: suben al respirar y la de la mano que va en el aire se
	# adelanta un poco.
	for lado in ["L", "R"]:
		var hueso: int = _huesos["Bip01 %s Clavicle" % lado]
		var g := esqueleto.get_bone_global_pose(hueso)
		var signo := 1.0 if lado == "L" else -1.0
		var aire := aire_mi if lado == "L" else aire_md
		var pecho := esqueleto.get_bone_global_pose(_huesos["Bip01 Spine2"]).basis * esqueleto.get_bone_global_rest(_huesos["Bip01 Spine2"]).basis.inverse()
		g.basis = (
			Basis((pecho * adelante).normalized(), deg_to_rad(signo * (respiro * 1.2 + aire * 4.0)))
			* Basis((pecho * arriba).normalized(), deg_to_rad(signo * aire * 6.0))
			* g.basis
		)
		esqueleto.set_bone_global_pose(hueso, g)


## Cuántos grados tiene que bajar los hombros para que la mano apoyada más
## lejana llegue al piso.
func _bajar_hombros(esqueleto: Skeleton3D) -> float:
	var al_esqueleto := esqueleto.global_transform.affine_inverse()
	var peor := 0.0
	for miembro in ["mano_i", "mano_d"]:
		var pata: Dictionary = _patas[miembro]
		var indices: Array = _miembros[miembro]
		var hombro := esqueleto.get_bone_global_rest(indices[0]).origin
		var largo_brazo := (
			esqueleto.get_bone_rest(indices[1]).origin.length() + esqueleto.get_bone_rest(indices[2]).origin.length()
		)
		var mano: Vector3 = al_esqueleto * (pata["donde"] as Vector3)
		var horizontal := Vector2(mano.x - hombro.x, mano.y - hombro.y).length()
		var alto := hombro.z - mano.z
		var alcanza := sqrt(maxf(pow(largo_brazo * ALCANCE, 2.0) - horizontal * horizontal, 0.0))
		peor = maxf(peor, alto - alcanza)
	# El hombro está a 1,2 u de la cadera: grados para bajarlo eso (y un poco
	# más: no todo el giro baja el hombro).
	return rad_to_deg(peor / 1.2) * 1.6


## Cuánto tiene que bajar la cadera (u) para que el pie apoyado más lejano
## llegue al piso.
func _bajar_cadera(esqueleto: Skeleton3D) -> float:
	var al_esqueleto := esqueleto.global_transform.affine_inverse()
	var peor := 0.0
	for miembro in ["pie_i", "pie_d"]:
		var pata: Dictionary = _patas[miembro]
		var indices: Array = _miembros[miembro]
		var cadera := esqueleto.get_bone_global_rest(indices[0]).origin
		var largo_pierna := (
			esqueleto.get_bone_rest(indices[1]).origin.length() + esqueleto.get_bone_rest(indices[2]).origin.length()
		)
		var pie: Vector3 = al_esqueleto * (pata["donde"] as Vector3)
		var horizontal := Vector2(pie.x - cadera.x, pie.y - cadera.y).length()
		var alto := cadera.z - pie.z
		var alcanza := sqrt(maxf(pow(largo_pierna * ALCANCE, 2.0) - horizontal * horizontal, 0.0))
		peor = maxf(peor, alto - alcanza)
	return minf(peor, 0.12)


## Cuánto más adelante va la mano izquierda que la derecha (u).
func _adelanto_manos(esqueleto: Skeleton3D) -> float:
	var al_esqueleto := esqueleto.global_transform.affine_inverse()
	var izquierda: Vector3 = CUERPO.inverse() * (al_esqueleto * (_patas["mano_i"]["donde"] as Vector3))
	var derecha: Vector3 = CUERPO.inverse() * (al_esqueleto * (_patas["mano_d"]["donde"] as Vector3))
	return clampf(izquierda.z - derecha.z, -0.8, 0.8)


func _peso_mano_max(pose: Dictionary) -> float:
	return maxf(pose["peso_i"], pose["peso_d"])


func _posar_cabeza(esqueleto: Skeleton3D, pose: Dictionary, delta: float) -> void:
	var cuello: int = _huesos["Bip01 Neck"]
	var cabeza: int = _huesos["Bip01 Head"]
	var pecho_giro := (
		esqueleto.get_bone_global_pose(_huesos["Bip01 Spine2"]).basis
		* esqueleto.get_bone_global_rest(_huesos["Bip01 Spine2"]).basis.inverse()
	)
	var g_cabeza := esqueleto.get_bone_global_pose(cabeza)
	# Hacia dónde mira la cara ahora (adelante del pecho).
	var ahora := (pecho_giro * CUERPO.z).normalized()
	# Hacia dónde quiere mirar: lo que le dijeron, o alrededor.
	var quiere := ahora
	if muerto or _dormir > 0.5:
		quiere = ahora
	elif mirar.is_finite() and mirar_peso > 0.0:
		quiere = (esqueleto.global_transform.affine_inverse() * mirar - g_cabeza.origin).normalized()
	else:
		_proxima_mirada -= delta
		if _proxima_mirada <= 0.0:
			_proxima_mirada = _al_azar.randf_range(1.6, 4.0)
			_mirada_meta = Vector2(_al_azar.randf_range(-55.0, 55.0), _al_azar.randf_range(-12.0, 15.0))
			if _al_azar.randf() < 0.35:
				_mirada_meta = Vector2.ZERO
		_mirada = _mirada.lerp(_mirada_meta, 1.0 - exp(-4.0 * delta))
		quiere = (
			Basis(CUERPO.y, deg_to_rad(_mirada.x)) * Basis(CUERPO.x, deg_to_rad(-_mirada.y)) * CUERPO.z
		).normalized()
	# No gira más de lo que da el cuello; mira con algo de retraso.
	var angulo := minf(ahora.angle_to(quiere), deg_to_rad(75.0))
	var eje := ahora.cross(quiere)
	var meta := ahora
	if eje.length() > 0.001:
		meta = Quaternion(eje.normalized(), angulo) * ahora
	if _cabeza_dir == Vector3.ZERO:
		_cabeza_dir = meta
	_cabeza_dir = _cabeza_dir.slerp(meta, 1.0 - exp(-6.0 * delta)).normalized()
	var giro := Quaternion(ahora, _cabeza_dir) if ahora.angle_to(_cabeza_dir) > 0.001 else Quaternion.IDENTITY
	# Agachar (o levantar) la cabeza, y que no siga del todo el subir y bajar
	# del cuerpo (la cabeza se mantiene más quieta que los hombros).
	var izquierda := (pecho_giro * CUERPO.x).normalized()
	var agachar: float = pose["agachar"] - _hombros * 0.6 + _sacudida.x * 0.4
	# (Girar sobre la izquierda con ángulo positivo baja la cara.)
	giro = Quaternion(izquierda, deg_to_rad(agachar)) * giro
	var g_cuello := esqueleto.get_bone_global_pose(cuello)
	g_cuello.basis = Basis(Quaternion.IDENTITY.slerp(giro, 0.45)) * g_cuello.basis
	esqueleto.set_bone_global_pose(cuello, g_cuello)
	g_cabeza = esqueleto.get_bone_global_pose(cabeza)
	g_cabeza.basis = Basis(Quaternion.IDENTITY.slerp(giro, 0.55)) * g_cabeza.basis
	esqueleto.set_bone_global_pose(cabeza, g_cabeza)
	# La boca (el hueso de la mandíbula baja).
	var boca: float = pose["boca"]
	var mandibula: int = _huesos["Bone01"]
	if mandibula >= 0 and boca > 0.0:
		var g := esqueleto.get_bone_global_pose(mandibula)
		var cabeza_giro := esqueleto.get_bone_global_pose(cabeza).basis * esqueleto.get_bone_global_rest(cabeza).basis.inverse()
		g.basis = Basis((cabeza_giro * CUERPO.x).normalized(), deg_to_rad(boca * 28.0)) * g.basis
		esqueleto.set_bone_global_pose(mandibula, g)


func _posar_miembros(esqueleto: Skeleton3D, pose: Dictionary) -> void:
	var al_esqueleto := esqueleto.global_transform.affine_inverse()
	var escala := esqueleto.global_basis.get_scale().x
	var pecho_giro := (
		esqueleto.get_bone_global_pose(_huesos["Bip01 Spine2"])
		* esqueleto.get_bone_global_rest(_huesos["Bip01 Spine2"]).affine_inverse()
	)
	for miembro: String in MIEMBROS:
		var indices: Array = _miembros[miembro]
		var pata: Dictionary = _patas[miembro]
		var objetivo: Vector3 = al_esqueleto * (pata["donde"] as Vector3)
		var izquierdo := miembro.ends_with("_i")
		var espejo := Vector3(1, 1, 1) if izquierdo else Vector3(-1, 1, 1)
		var es_mano := miembro.begins_with("mano")
		var peso := 0.0
		var polo: Vector3 = CUERPO * (POLO_CODO * espejo if es_mano else POLO_RODILLA * espejo)
		if es_mano:
			var sufijo := "i" if izquierdo else "d"
			peso = pose["peso_" + sufijo]
			if peso > 0.0:
				var lugar: Vector3 = CUERPO * (pose[miembro] as Vector3)
				lugar = lugar.lerp(pecho_giro * lugar, pose["pecho_" + sufijo])
				objetivo = objetivo.lerp(lugar, peso)
				polo = polo.lerp(CUERPO * (POLO_CODO_ARRIBA * espejo), peso)
				if _plantar_pendiente and peso > 0.5:
					var apoyo_mano := objetivo
					apoyo_mano.z = (pata["casa"] as Vector3).z
					pata["donde"] = esqueleto.global_transform * apoyo_mano
					pata["apoyada"] = true
		var orientacion := esqueleto.get_bone_global_rest(indices[2]).basis
		_alcanzar(esqueleto, indices, objetivo, polo)
		# La mano o el pie: apoyado, plano como en reposo; en el aire, sigue al
		# brazo (la mano se cierra en puño).
		var g := esqueleto.get_bone_global_pose(indices[2])
		var sigue := g.basis
		var plano := orientacion
		var en_aire := _en_el_aire(miembro)
		if es_mano:
			# Al levantarse dobla la muñeca hacia atrás (los nudillos miran al piso).
			plano = Basis(CUERPO.x, deg_to_rad(-25.0 * en_aire)) * plano
		var mezcla := Quaternion(plano.orthonormalized()).slerp(Quaternion(sigue.orthonormalized()), peso)
		g.basis = Basis(mezcla).scaled(g.basis.get_scale())
		esqueleto.set_bone_global_pose(indices[2], g)
		errores[miembro] = esqueleto.get_bone_global_pose(indices[2]).origin.distance_to(objetivo) * escala
		puntas[miembro] = esqueleto.global_transform * esqueleto.get_bone_global_pose(indices[2]).origin


## Dos huesos (como EscaladaIK._alcanzar): se abre o cierra el codo (o la
## rodilla) para que la punta quede a la distancia justa y se gira el hombro (o
## la cadera) hacia el objetivo, con el codo saliendo hacia "polo".
static func _alcanzar(esqueleto: Skeleton3D, huesos: Array, objetivo: Vector3, polo: Vector3) -> void:
	var raiz: int = huesos[0]
	var medio: int = huesos[1]
	var punta: int = huesos[2]
	var p_raiz := esqueleto.get_bone_global_pose(raiz).origin
	var p_medio := esqueleto.get_bone_global_pose(medio).origin
	var p_punta := esqueleto.get_bone_global_pose(punta).origin
	var largo_a := p_raiz.distance_to(p_medio)
	var largo_b := p_medio.distance_to(p_punta)
	var distancia := clampf(p_raiz.distance_to(objetivo), absf(largo_a - largo_b) + 0.001, (largo_a + largo_b) * 0.999)
	var a := (p_raiz - p_medio).normalized()
	var b := (p_punta - p_medio).normalized()
	var eje := a.cross(b)
	if eje.length() < 0.05:
		eje = (objetivo - p_raiz).cross(polo)
	eje = eje.normalized()
	var angulo := acos(clampf((largo_a * largo_a + largo_b * largo_b - distancia * distancia) / (2.0 * largo_a * largo_b), -1.0, 1.0))
	var pose_medio := esqueleto.get_bone_global_pose(medio)
	pose_medio.basis = Basis(eje, angulo - a.angle_to(b)) * pose_medio.basis
	esqueleto.set_bone_global_pose(medio, pose_medio)
	p_punta = esqueleto.get_bone_global_pose(punta).origin
	var giro := Quaternion((p_punta - p_raiz).normalized(), (objetivo - p_raiz).normalized())
	var linea := (objetivo - p_raiz).normalized()
	var codo := giro * (esqueleto.get_bone_global_pose(medio).origin - p_raiz)
	var actual := codo - linea * codo.dot(linea)
	var deseado := polo - linea * polo.dot(linea)
	if actual.length() > 0.01 and deseado.length() > 0.01:
		giro = Quaternion(linea, actual.signed_angle_to(deseado, linea)) * giro
	var pose_raiz := esqueleto.get_bone_global_pose(raiz)
	pose_raiz.basis = Basis(giro) * pose_raiz.basis
	esqueleto.set_bone_global_pose(raiz, pose_raiz)
