extends SceneTree
func _init() -> void:
	var s: Node = load("res://assets/modelos/personajes_realistas/valentina.gltf").instantiate()
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var mat := m.get_active_material(0) as BaseMaterial3D
		var aabb := m.get_aabb()
		print(m.name, " verts=", m.mesh.surface_get_array_len(0), " transp=", mat.transparency if mat else -1, " cull=", mat.cull_mode if mat else -1, " aabb=", aabb.position.snapped(Vector3.ONE*0.01), aabb.size.snapped(Vector3.ONE*0.01))
	quit()
