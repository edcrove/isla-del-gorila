class_name BrazosAlCostado
extends SkeletonModifier3D
## Quieto, baja los brazos hacia el cuerpo, encima de lo que haga la animación:
## en el Idle de Quaternius el brazo se abre unos 20° y queda un hueco entre el
## brazo y el torso; en la hoja de referencia el brazo cuelga pegado al cuerpo
## hasta el codo y el antebrazo se abre hacia la mano (las manos quedaban ya a
## la misma distancia de los muslos: el antebrazo no se toca).

## Hueso -> [el que sigue (para saber hacia dónde apunta), radianes que baja].
const HUESOS := {
	"LeftUpperArm": ["LeftLowerArm", deg_to_rad(13.0)],
	"RightUpperArm": ["RightLowerArm", deg_to_rad(13.0)],
}
## Qué tan rápido entra y sale (por segundo), para que no salte al arrancar.
const VELOCIDAD := 3.0
## Ángulo mínimo que queda entre el brazo y la vertical (que no se meta en la cadera).
const MINIMO := deg_to_rad(4.0)
## Adelante en el espacio del esqueleto (los modelos miran a +Z).
const ADELANTE := Vector3(0.0, 0.0, 1.0)

## 1 quieto, 0 con cualquier otro movimiento.
var cuanto := 0.0
## Otro ángulo para un brazo (nombre del hueso -> radianes), en lugar del de
## HUESOS. Negativo, lo abre: en un cuerpo de hombros angostos, bajarlos tanto
## mete las manos en los muslos.
var baja := {}

var _cuanto := 0.0
var _huesos := {}


func _process_modification_with_delta(delta: float) -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null:
		return
	_cuanto = move_toward(_cuanto, cuanto, VELOCIDAD * delta)
	if is_zero_approx(_cuanto):
		return
	if _huesos.is_empty():
		for nombre in HUESOS:
			_huesos[esqueleto.find_bone(nombre)] = [esqueleto.find_bone(HUESOS[nombre][0]), HUESOS[nombre][1]]
	# La vertical del mundo, vista desde el esqueleto.
	var abajo := -(esqueleto.global_basis.inverse() * Vector3.UP).normalized()
	for hueso: int in _huesos:
		var global := esqueleto.get_bone_global_pose(hueso)
		var brazo := esqueleto.get_bone_global_pose(_huesos[hueso][0]).origin - global.origin
		# Solo de costado (visto de frente): el codo sigue doblado como en la animación.
		brazo = (brazo - ADELANTE * brazo.dot(ADELANTE)).normalized()
		var eje := brazo.cross(abajo)
		if eje.length() < 0.01:
			continue
		var angulo: float = baja.get(esqueleto.get_bone_name(hueso), _huesos[hueso][1])
		var giro := minf(angulo, brazo.angle_to(abajo) - MINIMO) * _cuanto
		if giro <= 0.0 and angulo >= 0.0:
			continue
		var local := (global.basis.orthonormalized().inverse() * eje).normalized()
		var pose := esqueleto.get_bone_pose(hueso)
		pose.basis = pose.basis * Basis(local, giro)
		esqueleto.set_bone_pose(hueso, pose)
