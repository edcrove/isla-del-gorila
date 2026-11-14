extends SceneTree
func _init() -> void:
	var n: Node = load("res://assets/modelos/personajes_realistas/nicolas.gltf").instantiate()
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if not ("pants" in m.name or "shirt" in m.name or "boots" in m.name): continue
		var mat := m.mesh.surface_get_material(0) as StandardMaterial3D
		print(m.name, " normal=", mat.normal_enabled, " tex=", mat.normal_texture.resource_path.get_file() if mat.normal_texture else "-", " scale=", mat.normal_scale, " uv1=", mat.uv1_scale, " uv2=", mat.uv2_scale, " detail=", mat.detail_enabled)
	quit()
