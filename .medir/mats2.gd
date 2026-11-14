extends SceneTree
func _init() -> void:
	for q in ["nicolas", "valentina"]:
		var n: Node = load("res://assets/modelos/personajes_realistas/%s.gltf" % q).instantiate()
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var mat := m.mesh.surface_get_material(s) as StandardMaterial3D
				print(q, " ", m.name, " | tr=", mat.transparency, " rough=", mat.roughness, " cc=", mat.clearcoat_enabled, " ", mat.clearcoat, " nrm=", mat.normal_enabled, " cull=", mat.cull_mode, " spec=", mat.metallic_specular, " col=", mat.albedo_color)
	quit()
