class_name DosManos
extends SkeletonModifier3D
## Escopeta a dos manos sobre las animaciones de pistola de Quaternius (a una
## mano): la derecha va a una posición "baja lista" fija respecto del pecho,
## con la muñeca orientada para que el arma apunte adelante y abajo, y la
## izquierda, al guardamanos. La cinemática inversa de cada brazo (hombro y
## codo, dos huesos) está resuelta acá: los TwoBoneIK3D de Godot 4.7 no movían
## nada con este esqueleto. Al disparar, el brazo derecho vuelve a la animación
## y la izquierda sigue el guardamanos: apunta con las dos.

## La muñeca derecha respecto del pecho (izquierda, arriba, adelante), en metros.
const MANO_DERECHA := Vector3(-0.12, -0.10, 0.24)
## Hacia dónde apunta la escopeta en reposo (izquierda, arriba, adelante).
const DIRECCION := Vector3(0.6, -0.2, 0.75)
## La muñeca izquierda en el espacio de la escopeta: debajo de los caños.
## (Con -0.13, casi pegada a la mano derecha, el brazo izquierdo cruzaba todo
## el pecho y el hombro se hundía: el brazo salía de la axila como un tubo
## finito. Con -0.35 la mano de Nicolás llegaba a la boca del caño.)
const GUARDAMANOS := Vector3(0.0, -0.045, -0.25)
## Hacia dónde sale el codo (izquierda, arriba, adelante): también decide cómo se dobla el brazo si llega estirado.
const CODO := {"Right": Vector3(-0.7, 0.4, -0.5), "Left": Vector3(0.5, -0.6, 0.6)}
## Qué tan rápido pasa de la pose a la animación de disparo y vuelve (por segundo).
const VELOCIDAD_MEZCLA := 8.0
## Adelante y arriba en el espacio del esqueleto (los modelos miran a +Z).
const ADELANTE := Vector3(0.0, 0.0, 1.0)
## Cuánto más se cierra cada falange sobre la escopeta (grados): la derecha
## en puño sobre la empuñadura, la izquierda abrazando los caños.
const CIERRE := {
	"Right": {"Proximal": 70.0, "Intermediate": 80.0, "Distal": 50.0},
	"Left": {"Proximal": 50.0, "Intermediate": 55.0, "Distal": 35.0},
}
const CIERRE_PULGAR := {"Proximal": 20.0, "Distal": 25.0}
## Eje local de cierre de las falanges de cada mano.
const EJE_CIERRE := {"Right": Vector3.LEFT, "Left": Vector3.RIGHT}

var arbol: AnimationTree
var arma: Node3D
## 1: la pose; 0: la animación de disparo manda sobre el brazo derecho.
var mezcla := 0.0
## Achica las distancias (la mano derecha respecto del pecho y la izquierda a
## lo largo del guardamanos) para un cuerpo de brazos más cortos.
var escala := 1.0

var _pecho := -1
var _adelante: Vector3
var _arriba_esqueleto := Vector3.UP
## Por lado: hombro, codo, muñeca.
var _brazos := {}
## Falanges de las dos manos: hueso, cierre (radianes) y eje.
var _dedos := []


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null:
		return
	if _pecho < 0:
		_pecho = esqueleto.find_bone("UpperChest")
		var reposo := esqueleto.get_bone_global_rest(_pecho).basis.inverse()
		_adelante = reposo * ADELANTE
		for lado in CODO:
			_brazos[lado] = [lado + "UpperArm", lado + "LowerArm", lado + "Hand"].map(esqueleto.find_bone)
	var objetivo := 0.0 if arbol.get("parameters/ataque/active") else 1.0
	mezcla = move_toward(mezcla, objetivo, VELOCIDAD_MEZCLA * delta)
	var pecho := esqueleto.get_bone_global_pose(_pecho)
	var ejes := _ejes(pecho.basis)
	# Brazo derecho a su lugar y la muñeca orientada: la escopeta cuelga de la
	# mano con el giro fijo de "arma", el caño (su -Z) tiene que apuntar a DIRECCION.
	_alcanzar(esqueleto, "Right", pecho.origin + ejes * (MANO_DERECHA * escala), ejes, mezcla)
	var mano := _brazos["Right"][2] as int
	var actual := esqueleto.get_bone_global_pose(mano)
	var deseada := Basis.looking_at((ejes * DIRECCION).normalized(), ejes.y) * arma.basis.inverse()
	var muneca := Transform3D(actual.basis.orthonormalized().slerp(deseada, mezcla), actual.origin)
	esqueleto.set_bone_global_pose(mano, muneca)
	# La izquierda, al guardamanos de donde haya quedado la escopeta (también al disparar).
	_alcanzar(esqueleto, "Left", muneca * arma.transform * (GUARDAMANOS * Vector3(1.0, 1.0, escala)), ejes, 1.0)
	_cerrar_dedos(esqueleto)


## Los dedos cerrados sobre la escopeta: la animación es de pistola y, con
## las muñecas giradas para la escopeta, la derecha quedaba abierta al lado de
## la culata y la izquierda, plana sobre los caños (de espaldas se veía como
## una garra). Se suma un giro sobre un eje local de cada falange (los huesos
## apuntan por su +Y): -X en la derecha (con +X se doblaban para atrás).
func _cerrar_dedos(esqueleto: Skeleton3D) -> void:
	if _dedos.is_empty():
		for lado in CIERRE:
			for dedo in ["Index", "Middle", "Ring", "Little"]:
				for falange in CIERRE[lado]:
					_dedos.append([esqueleto.find_bone(lado + dedo + falange), deg_to_rad(CIERRE[lado][falange]), EJE_CIERRE[lado]])
			for falange in CIERRE_PULGAR:
				_dedos.append([esqueleto.find_bone(lado + "Thumb" + falange), deg_to_rad(CIERRE_PULGAR[falange]), EJE_CIERRE[lado]])
	for dedo in _dedos:
		if dedo[0] < 0:
			continue
		var giro := esqueleto.get_bone_pose_rotation(dedo[0])
		esqueleto.set_bone_pose_rotation(dedo[0], giro * Quaternion(dedo[2], dedo[1]))


## Cinemática inversa de dos huesos: primero se abre o cierra el codo para que
## la muñeca quede a la distancia justa, después se gira el hombro para que
## apunte al objetivo. "peso" mezcla con la pose de la animación.
func _alcanzar(esqueleto: Skeleton3D, lado: String, objetivo: Vector3, ejes: Basis, peso: float) -> void:
	var hombro: int = _brazos[lado][0]
	var codo: int = _brazos[lado][1]
	var muneca: int = _brazos[lado][2]
	var p_hombro := esqueleto.get_bone_global_pose(hombro).origin
	var p_codo := esqueleto.get_bone_global_pose(codo).origin
	var p_muneca := esqueleto.get_bone_global_pose(muneca).origin
	var brazo := p_hombro.distance_to(p_codo)
	var antebrazo := p_codo.distance_to(p_muneca)
	var distancia := clampf(p_hombro.distance_to(objetivo), absf(brazo - antebrazo) + 0.001, (brazo + antebrazo) * 0.995)
	var a := (p_hombro - p_codo).normalized()
	var b := (p_muneca - p_codo).normalized()
	var eje := a.cross(b)
	if eje.length() < 0.05:
		# Brazo estirado: el codo se dobla hacia CODO.
		eje = (objetivo - p_hombro).cross(ejes * CODO[lado])
	eje = eje.normalized()
	var angulo_actual := a.angle_to(b)
	var angulo := acos(clampf((brazo * brazo + antebrazo * antebrazo - distancia * distancia) / (2.0 * brazo * antebrazo), -1.0, 1.0))
	var pose_codo := esqueleto.get_bone_global_pose(codo)
	pose_codo.basis = Basis(eje, (angulo - angulo_actual) * peso) * pose_codo.basis
	esqueleto.set_bone_global_pose(codo, pose_codo)
	p_muneca = esqueleto.get_bone_global_pose(muneca).origin
	var giro := Quaternion(p_muneca - p_hombro, objetivo - p_hombro)
	# Y se gira el brazo entero alrededor de la línea hombro-muñeca para que el
	# codo salga hacia CODO: con el giro más corto, el brazo izquierdo cruzaba
	# por adentro del pecho para llegar al guardamanos.
	var linea := (objetivo - p_hombro).normalized()
	var codo_girado := giro * (esqueleto.get_bone_global_pose(codo).origin - p_hombro)
	var hacia: Vector3 = ejes * (CODO[lado] as Vector3)
	var actual: Vector3 = codo_girado - linea * codo_girado.dot(linea)
	var deseado: Vector3 = hacia - linea * hacia.dot(linea)
	if actual.length() > 0.01 and deseado.length() > 0.01:
		giro = Quaternion(linea, actual.signed_angle_to(deseado, linea)) * giro
	var pose_hombro := esqueleto.get_bone_global_pose(hombro)
	pose_hombro.basis = Basis(Quaternion.IDENTITY.slerp(giro, peso)) * pose_hombro.basis
	esqueleto.set_bone_global_pose(hombro, pose_hombro)


## Ejes del personaje: adelante según el pecho (así siguen al giro del torso)
## pero sobre la horizontal, que el pecho va inclinado en las animaciones y el
## caño se iba al piso. Columnas izquierda, arriba, adelante.
func _ejes(pecho: Basis) -> Basis:
	var arriba := _arriba_esqueleto
	var adelante := pecho * _adelante
	adelante = (adelante - arriba * adelante.dot(arriba)).normalized()
	return Basis(arriba.cross(adelante), arriba, adelante)
