extends SceneTree
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"
func _initialize() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.4, 0.5, 0.4)
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	mundo.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	sol.shadow_enabled = true
	mundo.add_child(sol)
	var piso := MeshInstance3D.new()
	piso.mesh = PlaneMesh.new()
	piso.mesh.size = Vector2(60, 60)
	piso.material_override = StandardMaterial3D.new()
	piso.material_override.albedo_color = Color(0.35, 0.3, 0.22)
	mundo.add_child(piso)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.current = true
	var s := ModeloAnimal.new()
	mundo.add_child(s)
	s.armar("serpiente", 2.4)
	for i in 120:
		await process_frame
		s.position += -s.transform.basis.z * 0.04
		s.mover(2.4)
	cam.global_position = s.global_position + Vector3(2.2, 1.6, 2.4)
	cam.look_at(s.global_position + Vector3(0, 0, 0.8))
	await process_frame
	root.get_texture().get_image().save_png(SALIDA + "anaconda.png")
	quit()
