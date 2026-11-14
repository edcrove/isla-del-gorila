extends SceneTree
func _init() -> void:
	var n: Node = load("res://assets/modelos/personajes_realistas/valentina.gltf").instantiate()
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if not ("bolsillos" in m.name or "funda" in m.name or "pants" in m.name): continue
		var mat := m.mesh.surface_get_material(0) as StandardMaterial3D
		var t := mat.albedo_texture
		print(m.name, " ", mat.resource_name, " filter=", mat.texture_filter, " tex=", t.resource_path if t else "-", " ", t.get_size() if t else "", " uv1=", mat.uv1_scale)
		var arr := m.mesh.surface_get_arrays(0)
		var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		var mn := Vector2(INF, INF); var mx := -mn
		for u in uv: mn = mn.min(u); mx = mx.max(u)
		print("  uv range ", mn, " ", mx, " verts ", uv.size())
	quit()
