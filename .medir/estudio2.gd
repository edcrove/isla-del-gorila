extends SceneTree
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"

func _foto(nombre: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(SALIDA + nombre + ".png")

func _initialize() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.55, 0.65, 0.6)
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	mundo.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	sol.shadow_enabled = true
	mundo.add_child(sol)
	var piso := MeshInstance3D.new()
	piso.mesh = PlaneMesh.new()
	piso.mesh.size = Vector2(40, 40)
	mundo.add_child(piso)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.current = true
	var s := ModeloAnimal.new()
	mundo.add_child(s)
	s.armar("serpiente", 2.4)
	s.mover(3.6)
	await create_timer(0.4).timeout
	cam.global_position = Vector3(3.2, 0.25, 0.5)
	cam.look_at(Vector3(0, 0.1, 0))
	await _foto("serpiente_costado")
	s.free()
	for quien in ["nena", "varon"]:
		var h := ModeloHumano.new()
		mundo.add_child(h)
		h.armar(quien)
		h.mostrar_arma("escopeta")
		h.mover("quieto")
		h.rotation.y = deg_to_rad(-150)
		await create_timer(0.5).timeout
		cam.global_position = Vector3(1.6, 1.4, 2.6)
		cam.look_at(Vector3(0, 0.95, 0))
		await _foto(quien + "_ropa")
		h.rotation.y = deg_to_rad(30)
		await _foto(quien + "_espalda")
		h.free()
	quit()
