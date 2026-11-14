extends SceneTree
func _init() -> void:
	for f in ["res://assets/modelos/armas/escopeta.glb", "res://assets/modelos/armas/machete.glb"]:
		var n: Node = load(f).instantiate()
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var mat := m.mesh.surface_get_material(s) as StandardMaterial3D
				print(f.get_file(), " ", m.name, " ", mat.resource_name, " col=", mat.albedo_color, " tex=", mat.albedo_texture != null, " met=", mat.metallic, " rough=", mat.roughness, " nrm=", mat.normal_enabled)
	quit()
