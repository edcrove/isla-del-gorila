extends SceneTree
func _init() -> void:
	var m := ModeloHumano.new()
	root.add_child(m)
	m.armar("nena")
	var arma: Node3D = m.armas["escopeta"]
	for malla: MeshInstance3D in arma.find_children("*", "MeshInstance3D", true, false):
		print(malla.name, " override=", malla.material_override, " surf0=", malla.get_surface_override_material(0), " active=", (malla.get_active_material(0) as StandardMaterial3D).albedo_color, " tex=", (malla.get_active_material(0) as StandardMaterial3D).albedo_texture)
	quit()
