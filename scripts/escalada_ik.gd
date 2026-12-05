class_name EscaladaIK
extends SkeletonModifier3D
## Manos y pies apoyados en la roca al trepar: cinemática inversa de dos huesos
## para cada brazo (hombro y codo) y cada pierna (cadera y rodilla), hacia los
## puntos que elige el Escalador. La animación de trepar (AnimacionTrepar)
## pone el resto del cuerpo; esto lleva cada mano y cada pie a su presa.
## (Los TwoBoneIK3D de Godot 4.7 no movían nada con este esqueleto: ver
## DosManos, que resuelve igual los brazos con la escopeta.)

const MIEMBROS := {
	"mano_i": ["LeftUpperArm", "LeftLowerArm", "LeftHand"],
	"mano_d": ["RightUpperArm", "RightLowerArm", "RightHand"],
	"pie_i": ["LeftUpperLeg", "LeftLowerLeg", "LeftFoot"],
	"pie_d": ["RightUpperLeg", "RightLowerLeg", "RightFoot"],
}
## Hacia dónde sale el codo o la rodilla (izquierda, arriba, adelante = hacia
## la roca), para el lado izquierdo; el derecho es el espejo. Codos afuera y
## abajo; rodillas afuera y hacia la roca, como quien escala.
const POLO := {
	"mano": Vector3(0.75, -0.55, -0.35),
	"pie": Vector3(0.55, 0.15, 0.8),
}
## Las manos agarradas: cuánto se cierra cada falange (grados) y sobre qué eje.
const CIERRE := {"Proximal": 45.0, "Intermediate": 55.0, "Distal": 35.0}
const EJE_CIERRE := {"mano_d": Vector3.LEFT, "mano_i": Vector3.RIGHT}

## Dónde va cada mano y cada pie, en el mundo (si falta, queda la animación).
var objetivos := {}
## Cuánto manda cada uno (0: la animación; 1: la presa).
var pesos := {}
## Hacia dónde mira la cara de la roca (hacia el que trepa), en el mundo.
var frente := Vector3.BACK
## Mezcla general (para entrar y salir de la pared sin saltos).
var peso := 1.0
## Cuánto se corre la cadera (en el mundo): abajo y hacia la roca, con las
## rodillas dobladas y el peso en las piernas.
var cadera := Vector3.ZERO

## El torso, en radianes y repartido entre Spine, Chest y UpperChest:
## x se encorva hacia la roca (negativo: se arquea hacia atrás, estirado),
## y gira el pecho hacia la izquierda del que trepa y z lo ladea (la cabeza
## hacia la izquierda; sube el hombro derecho).
var torso := Vector3.ZERO
## Adónde mira la cabeza (en el mundo; sin punto, como la deja la animación)
## y cuánto.
var mirar := Vector3(NAN, NAN, NAN)
var mirar_peso := 0.0

## Cuánto le faltó a cada uno para llegar, en metros (para las pruebas).
var errores := {}

var _huesos := {}
var _dedos := {}
var _cadera := -1
var _columna: Array[int] = []
var _cuello := -1
var _cabeza := -1
## Cuánto gira la cabeza (y el cuello) como mucho hacia lo que mira.
const GIRO_CABEZA := 1.0


func _process_modification_with_delta(_delta: float) -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null or peso <= 0.0:
		return
	if _huesos.is_empty():
		_buscar_huesos(esqueleto)
	var al_esqueleto := esqueleto.global_transform.affine_inverse()
	var adelante := (al_esqueleto.basis * -frente).normalized()
	var arriba := (al_esqueleto.basis * Vector3.UP).normalized()
	var ejes := Basis(arriba.cross(adelante).normalized(), arriba, adelante)
	if cadera != Vector3.ZERO and _cadera >= 0:
		var pose := esqueleto.get_bone_global_pose(_cadera)
		pose.origin += (al_esqueleto.basis * cadera) * peso
		esqueleto.set_bone_global_pose(_cadera, pose)
	_doblar_columna(esqueleto, ejes)
	_mirar(esqueleto, al_esqueleto, ejes)
	for miembro: String in MIEMBROS:
		if not objetivos.has(miembro) or not _huesos.has(miembro):
			continue
		var cuanto: float = pesos.get(miembro, 1.0) * peso
		if cuanto <= 0.0:
			continue
		var objetivo: Vector3 = al_esqueleto * (objetivos[miembro] as Vector3)
		var espejo := Vector3(-1, 1, 1) if miembro.ends_with("_d") else Vector3.ONE
		var polo: Vector3 = ejes * ((POLO["mano" if miembro.begins_with("mano") else "pie"] as Vector3) * espejo)
		_alcanzar(esqueleto, _huesos[miembro], objetivo, polo, cuanto)
		errores[miembro] = esqueleto.get_bone_global_pose(_huesos[miembro][2]).origin.distance_to(objetivo) * esqueleto.global_basis.get_scale().x
		if miembro.begins_with("mano"):
			# Los dedos hacia arriba y hacia la roca, y cerrados sobre la presa.
			_apuntar(esqueleto, _huesos[miembro][2], _huesos[miembro][3], (arriba * 0.8 + adelante * 0.55).normalized(), cuanto)
			_cerrar(esqueleto, miembro, cuanto)
		else:
			# La puntera contra la roca, un poco hacia abajo.
			_apuntar(esqueleto, _huesos[miembro][2], _huesos[miembro][3], (adelante * 0.9 - arriba * 0.35).normalized(), cuanto)


func _buscar_huesos(esqueleto: Skeleton3D) -> void:
	_cadera = esqueleto.find_bone("Hips")
	for hueso in ["Spine", "Chest", "UpperChest"]:
		if esqueleto.find_bone(hueso) >= 0:
			_columna.append(esqueleto.find_bone(hueso))
	_cuello = esqueleto.find_bone("Neck")
	_cabeza = esqueleto.find_bone("Head")
	for miembro: String in MIEMBROS:
		var indices: Array = (MIEMBROS[miembro] as Array).map(esqueleto.find_bone)
		var punta := "LeftMiddleProximal" if miembro == "mano_i" else "RightMiddleProximal"
		if miembro.begins_with("pie"):
			punta = "LeftToes" if miembro == "pie_i" else "RightToes"
		if indices.has(-1):
			continue
		# El hueso que marca hacia dónde apunta la mano o el pie: el dedo del
		# medio o la puntera, o si el esqueleto no los tiene, su primer hijo.
		var hijo := esqueleto.find_bone(punta)
		if hijo < 0:
			var hijos := esqueleto.get_bone_children(indices[2])
			hijo = hijos[0] if hijos.size() > 0 else -1
		indices.append(hijo)
		_huesos[miembro] = indices
	for mano: String in EJE_CIERRE:
		var lado := "Left" if mano == "mano_i" else "Right"
		var falanges := []
		for dedo in ["Index", "Middle", "Ring", "Little"]:
			for falange: String in CIERRE:
				var hueso := esqueleto.find_bone(lado + dedo + falange)
				if hueso >= 0:
					falanges.append([hueso, deg_to_rad(CIERRE[falange])])
		_dedos[mano] = falanges


## Dos huesos (como DosManos._alcanzar): se abre o cierra el codo (o la
## rodilla) para que la punta quede a la distancia justa y se gira el hombro (o
## la cadera) hacia el objetivo, con el codo saliendo hacia "polo".
func _alcanzar(esqueleto: Skeleton3D, huesos: Array, objetivo: Vector3, polo: Vector3, cuanto: float) -> void:
	var raiz: int = huesos[0]
	var medio: int = huesos[1]
	var punta: int = huesos[2]
	var p_raiz := esqueleto.get_bone_global_pose(raiz).origin
	var p_medio := esqueleto.get_bone_global_pose(medio).origin
	var p_punta := esqueleto.get_bone_global_pose(punta).origin
	var largo_a := p_raiz.distance_to(p_medio)
	var largo_b := p_medio.distance_to(p_punta)
	var distancia := clampf(p_raiz.distance_to(objetivo), absf(largo_a - largo_b) + 0.001, (largo_a + largo_b) * 0.995)
	var a := (p_raiz - p_medio).normalized()
	var b := (p_punta - p_medio).normalized()
	var eje := a.cross(b)
	if eje.length() < 0.05:
		eje = (objetivo - p_raiz).cross(polo)
	eje = eje.normalized()
	var angulo := acos(clampf((largo_a * largo_a + largo_b * largo_b - distancia * distancia) / (2.0 * largo_a * largo_b), -1.0, 1.0))
	var pose_medio := esqueleto.get_bone_global_pose(medio)
	pose_medio.basis = Basis(eje, (angulo - a.angle_to(b)) * cuanto) * pose_medio.basis
	esqueleto.set_bone_global_pose(medio, pose_medio)
	p_punta = esqueleto.get_bone_global_pose(punta).origin
	var giro := Quaternion(p_punta - p_raiz, objetivo - p_raiz)
	var linea := (objetivo - p_raiz).normalized()
	var codo := giro * (esqueleto.get_bone_global_pose(medio).origin - p_raiz)
	var actual := codo - linea * codo.dot(linea)
	var deseado := polo - linea * polo.dot(linea)
	if actual.length() > 0.01 and deseado.length() > 0.01:
		giro = Quaternion(linea, actual.signed_angle_to(deseado, linea)) * giro
	var pose_raiz := esqueleto.get_bone_global_pose(raiz)
	pose_raiz.basis = Basis(Quaternion.IDENTITY.slerp(giro, cuanto)) * pose_raiz.basis
	esqueleto.set_bone_global_pose(raiz, pose_raiz)


## Gira el hueso (mano o pie) lo mínimo para que su hijo quede hacia "hacia".
func _apuntar(esqueleto: Skeleton3D, hueso: int, hijo: int, hacia: Vector3, cuanto: float) -> void:
	if hijo < 0:
		return
	var pose := esqueleto.get_bone_global_pose(hueso)
	var ahora := esqueleto.get_bone_global_pose(hijo).origin - pose.origin
	if ahora.length() < 0.001:
		return
	var giro := Quaternion(ahora.normalized(), hacia)
	pose.basis = Basis(Quaternion.IDENTITY.slerp(giro, cuanto)) * pose.basis
	esqueleto.set_bone_global_pose(hueso, pose)


func _cerrar(esqueleto: Skeleton3D, mano: String, cuanto: float) -> void:
	for falange: Array in _dedos.get(mano, []):
		var giro := esqueleto.get_bone_pose_rotation(falange[0])
		esqueleto.set_bone_pose_rotation(falange[0], giro * Quaternion(EJE_CIERRE[mano], falange[1] * cuanto))


## Encorva, gira y ladea el torso (ver "torso"), repartido en las vértebras:
## así los hombros (y con ellos las manos) acompañan al resto del cuerpo.
func _doblar_columna(esqueleto: Skeleton3D, ejes: Basis) -> void:
	if torso == Vector3.ZERO or _columna.is_empty():
		return
	# ejes: x a la izquierda del que trepa, y arriba, z hacia la roca.
	var giro := (
		Quaternion(ejes.x.normalized(), torso.x * peso)
		* Quaternion(ejes.y.normalized(), torso.y * peso)
		* Quaternion(-ejes.z.normalized(), torso.z * peso)
	)
	var parte := Quaternion.IDENTITY.slerp(giro, 1.0 / _columna.size())
	for hueso in _columna:
		var pose := esqueleto.get_bone_global_pose(hueso)
		pose.basis = Basis(parte) * pose.basis
		esqueleto.set_bone_global_pose(hueso, pose)


## La cabeza (y un poco el cuello) hacia "mirar": la próxima presa.
func _mirar(esqueleto: Skeleton3D, al_esqueleto: Transform3D, ejes: Basis) -> void:
	if mirar_peso <= 0.0 or not mirar.is_finite() or _cabeza < 0:
		return
	var pose := esqueleto.get_bone_global_pose(_cabeza)
	var hacia := (al_esqueleto * mirar - pose.origin).normalized()
	# Hacia dónde mira ahora: adelante del pecho (la columna ya doblada).
	var pecho := esqueleto.get_bone_global_pose(_columna[-1]).basis if not _columna.is_empty() else Basis()
	var reposo := esqueleto.get_bone_global_rest(_columna[-1]).basis if not _columna.is_empty() else Basis()
	var ahora := ((pecho * reposo.inverse()) * ejes.z).normalized()
	var angulo := minf(ahora.angle_to(hacia), GIRO_CABEZA)
	var eje := ahora.cross(hacia)
	if eje.length() < 0.001:
		return
	var giro := Quaternion(eje.normalized(), angulo * mirar_peso * peso)
	if _cuello >= 0:
		var cuello := esqueleto.get_bone_global_pose(_cuello)
		cuello.basis = Basis(Quaternion.IDENTITY.slerp(giro, 0.4)) * cuello.basis
		esqueleto.set_bone_global_pose(_cuello, cuello)
		pose = esqueleto.get_bone_global_pose(_cabeza)
	pose.basis = Basis(Quaternion.IDENTITY.slerp(giro, 0.6)) * pose.basis
	esqueleto.set_bone_global_pose(_cabeza, pose)
