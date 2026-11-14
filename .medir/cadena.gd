extends SceneTree
func _initialize() -> void:
	await process_frame
	var m := ModeloAnimal.new()
	root.add_child(m)
	m.armar("serpiente", 2.4)
	var e: Skeleton3D = m._esqueleto
	print("columna ", m._columna.size())
	for k in range(1, m._columna.size()):
		if e.get_bone_parent(m._columna[k]) != m._columna[k - 1]:
			print("corte en ", k, " ", e.get_bone_name(m._columna[k]), " padre ", e.get_bone_name(e.get_bone_parent(m._columna[k])))
	for k in range(60, 75):
		print(k, " ", e.get_bone_name(m._columna[k]), " d ", m._distancias[k] - m._distancias[k-1])
	quit()
