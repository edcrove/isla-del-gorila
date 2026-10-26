class_name GiroTorso
extends SkeletonModifier3D
## Gira el torso (los tres huesos de la columna) alrededor de la vertical,
## encima de lo que haga la animación: así las piernas pueden ir hacia donde
## camina el personaje y el pecho, los brazos y el arma hacia donde apunta.
## También calma el vaivén de hombros de las animaciones de Quaternius (el pecho
## gira ±55° respecto de la cadera al trotar): en un cuerpo realista parecía
## partido en dos.

const HUESOS := ["Spine", "Chest", "UpperChest"]
## Adelante en el espacio del esqueleto (los modelos miran a +Z).
const ADELANTE := Vector3(0.0, 0.0, 1.0)
## Qué tan rápido entra y sale la calma (por segundo), para que no salte al
## pasar de quieto a trotar.
const VELOCIDAD_CALMA := 4.0

## Radianes de giro total del torso (positivo: hacia la izquierda del personaje).
var angulo := 0.0
## Cuánto del vaivén de hombros de la animación se cancela (0: nada, 1: todo).
var calma := 0.0

var _calma := 0.0
var _huesos: Array[int] = []
var _cadera := -1
var _cuello := -1


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null:
		return
	_calma = move_toward(_calma, calma, VELOCIDAD_CALMA * delta)
	if is_zero_approx(angulo) and is_zero_approx(_calma):
		return
	if _huesos.is_empty():
		for nombre in HUESOS:
			_huesos.append(esqueleto.find_bone(nombre))
		_cadera = esqueleto.find_bone("Hips")
		_cuello = esqueleto.find_bone("Neck")
	# La vertical del mundo, vista desde el esqueleto.
	var arriba := (esqueleto.global_basis.inverse() * Vector3.UP).normalized()
	var vaiven := _adelante(esqueleto, _cadera, arriba).signed_angle_to(
		_adelante(esqueleto, _huesos[-1], arriba), arriba
	)
	var total := angulo - vaiven * _calma
	for hueso in _huesos:
		_girar(esqueleto, hueso, arriba, total / _huesos.size())
	# La animación ya gira el cuello contra el vaivén (la cabeza mira adelante):
	# lo que se le sacó al pecho vuelve en el cuello, si no la cabeza se bamboleaba.
	_girar(esqueleto, _cuello, arriba, vaiven * _calma)


## Gira el hueso sobre la vertical, en su propio espacio.
func _girar(esqueleto: Skeleton3D, hueso: int, arriba: Vector3, radianes: float) -> void:
	var eje := (esqueleto.get_bone_global_pose(hueso).basis.inverse() * arriba).normalized()
	var pose := esqueleto.get_bone_pose(hueso)
	pose.basis = pose.basis * Basis(eje, radianes)
	esqueleto.set_bone_pose(hueso, pose)


## Hacia dónde mira el hueso, sobre la horizontal.
func _adelante(esqueleto: Skeleton3D, hueso: int, arriba: Vector3) -> Vector3:
	var reposo := esqueleto.get_bone_global_rest(hueso).basis
	var adelante := esqueleto.get_bone_global_pose(hueso).basis * (reposo.inverse() * ADELANTE)
	return adelante - arriba * adelante.dot(arriba)
