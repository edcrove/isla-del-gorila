class_name GiroTorso
extends SkeletonModifier3D
## Gira el torso (los tres huesos de la columna) alrededor de la vertical,
## encima de lo que haga la animación: así las piernas pueden ir hacia donde
## camina el personaje y el pecho, los brazos y el arma hacia donde apunta.

const HUESOS := ["spine_01", "spine_02", "spine_03"]

## Radianes de giro total del torso (positivo: hacia la izquierda del personaje).
var angulo := 0.0

var _huesos: Array[int] = []


func _process_modification() -> void:
	var esqueleto := get_skeleton()
	if esqueleto == null or is_zero_approx(angulo):
		return
	if _huesos.is_empty():
		for nombre in HUESOS:
			_huesos.append(esqueleto.find_bone(nombre))
	# La vertical del mundo, vista desde el esqueleto.
	var arriba := (esqueleto.global_basis.inverse() * Vector3.UP).normalized()
	for hueso in _huesos:
		var global := esqueleto.get_bone_global_pose(hueso)
		# Cada hueso gira una parte del total, sobre la vertical en su propio espacio.
		var eje := (global.basis.inverse() * arriba).normalized()
		var pose := esqueleto.get_bone_pose(hueso)
		pose.basis = pose.basis * Basis(eje, angulo / _huesos.size())
		esqueleto.set_bone_pose(hueso, pose)
