extends SceneTree
func _initialize() -> void:
	await process_frame
	var s := ModeloAnimal.new()
	root.add_child(s)
	s.armar("serpiente", 2.4)
	for i in 30:
		await process_frame
		s.position += -s.transform.basis.z * 0.05
		s.mover(3.0)
	var e: Skeleton3D = s._esqueleto
	print("escala modelo ", s._modelo.scale, " camino ", s._camino.size(), " dist final ", s._distancias[s._distancias.size()-1])
	for k in [0, 1, 10, 50, 97]:
		var b: int = s._columna[k]
		print(k, " pose global ", e.get_bone_global_pose(b).origin, " reposo ", s._reposo[k].origin, " mundo ", e.global_transform * e.get_bone_global_pose(b).origin)
	print("camino[0] ", s._camino[0], " camino[-1] ", s._camino[s._camino.size()-1])
	quit()
