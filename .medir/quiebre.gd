extends SceneTree
func _initialize() -> void:
	await process_frame
	var s := ModeloAnimal.new()
	root.add_child(s)
	s.armar("serpiente", 2.4)
	for i in 150:
		await process_frame
		s.position += -s.transform.basis.z * 0.05
		s.mover(3.0)
	var e: Skeleton3D = s._esqueleto
	var pts := []
	for k in s._columna.size():
		pts.append(e.global_transform * e.get_bone_global_pose(s._columna[k]).origin)
	var linea := ""
	for k in range(1, pts.size() - 1):
		var a: Vector3 = (pts[k] - pts[k-1]); var b: Vector3 = (pts[k+1] - pts[k])
		var ang := rad_to_deg(Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z)))
		if absf(ang) > 8.0: linea += "%d:%.0f " % [k, ang]
	print("angulos grandes ", linea)
	print("camino ", s._camino.size(), " pivote x ", s._pivote.position.x)
	# largo del camino en espacio esqueleto
	var a_e := e.global_transform.affine_inverse()
	var largo := 0.0
	for i in range(1, s._camino.size()):
		largo += (a_e * s._camino[i]).distance_to(a_e * s._camino[i-1])
	print("largo camino esqueleto ", largo, " cuerpo ", s._distancias[s._distancias.size()-1])
	quit()
