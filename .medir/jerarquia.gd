extends SceneTree
func _initialize() -> void:
	await process_frame
	var m := ModeloAnimal.new()
	root.add_child(m)
	m.armar("serpiente", 2.4)
	var e: Skeleton3D = m._esqueleto
	for k in [0, 1, 2, 10, 40, 48, 49, 50, 60, 96, 97]:
		var b: int = m._columna[k]
		var p := e.get_bone_parent(b)
		print(k, " ", e.get_bone_name(b), " padre ", e.get_bone_name(p) if p >= 0 else "-")
	print("head_1 padre ", e.get_bone_name(e.get_bone_parent(e.find_bone(m._nombre_hueso("head_1")))))
	print("raices ", e.get_parentless_bones())
	for r in e.get_parentless_bones(): print(" ", e.get_bone_name(r), " hijos ", e.get_bone_children(r).size())
	quit()
