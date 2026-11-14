extends Node3D
## Giro (yaw, grados) del pecho respecto de la cadera, después de los modificadores.
var _m: ModeloHumano
var _filas := []

func _ready() -> void:
	_m = ModeloHumano.new()
	add_child(_m)
	_m.armar("varon")
	_m.esqueleto.skeleton_updated.connect(_medir)
	for caso in [["escopeta", 0.0], ["trotar", 0.0], ["trotar", 0.8]]:
		_m.mover(caso[0])
		_m.girar_torso(caso[1])
		await get_tree().create_timer(0.8).timeout
		_filas.clear()
		await get_tree().create_timer(0.7).timeout
		print(caso, ": ", " ".join(_filas.slice(0, 40, 4)))
	get_tree().quit()

func _medir() -> void:
	var esq := _m.esqueleto
	var y := []
	for nombre in ["Hips", "UpperChest"]:
		var b := esq.find_bone(nombre)
		var reposo := esq.get_bone_global_rest(b).basis
		var adelante := esq.get_bone_global_pose(b).basis * (reposo.inverse() * Vector3(0, 0, 1))
		y.append(rad_to_deg(atan2(adelante.x, adelante.z)))
	_filas.append("%.0f" % (y[1] - y[0]))
