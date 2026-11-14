extends SceneTree
func _init() -> void:
	for q in ["nicolas", "valentina"]:
		var n: Node = load("res://assets/modelos/personajes_realistas/%s.gltf" % q).instantiate()
		var esq: Skeleton3D = n.find_child("GeneralSkeleton", true, false)
		var directas := esq.find_children("*", "MeshInstance3D", false, false)
		var todas := n.find_children("*", "MeshInstance3D", true, false)
		print(q, ": mallas totales ", todas.size(), " hijas directas del esqueleto ", directas.size())
		for m in todas:
			if m.get_parent() != esq:
				print("  fuera del esqueleto: ", m.name, " padre=", m.get_parent().name)
		for m in directas:
			if "mochila" in m.name:
				print("  ", m.name, " material=", m.mesh.surface_get_material(0).resource_name)
	quit()
