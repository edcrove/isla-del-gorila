extends Node3D

func _ready() -> void:
	var modelo := ModeloHumano.new()
	modelo.armar("nena")
	modelo.mostrar_arma("")
	add_child(modelo)
	await get_tree().create_timer(1.0).timeout
	var e := modelo.esqueleto
	var mano := e.find_bone("LeftHand")
	print("con ", e.get_bone_global_pose(mano).origin, " mods ", e.get_children().map(func(n): return n.get_class() + ":" + str(n.get_script().get_global_name() if n.get_script() else "")))
	var abajo := -(e.global_basis.inverse() * Vector3.UP).normalized()
	print("abajo ", abajo, " escala ", e.global_basis.get_scale())
	for n in ["LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", "Hips"]:
		print(n, " ", e.get_bone_global_pose(e.find_bone(n)).origin)
	modelo._brazos.cuanto = 0.0
	await get_tree().create_timer(1.0).timeout
	print("sin ", e.get_bone_global_pose(mano).origin)
	get_tree().quit()
