extends SceneTree
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"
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
	sol.rotation_degrees = Vector3(-60, 20, 0)
	mundo.add_child(sol)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.current = true
	var h := ModeloHumano.new()
	mundo.add_child(h)
	h.armar("varon")
	h.mostrar_arma("escopeta")
	for t in [["sin_giro", 0.0, false], ["giro_izq", 1.2, false], ["atras", 0.0, true]]:
		h.mover("trotar", t[2])
		h.girar_torso(t[1])
		await create_timer(0.4).timeout
		cam.global_position = Vector3(0, 4.5, 0.01)
		cam.look_at(Vector3(0, 0, 0))
		await process_frame
		root.get_texture().get_image().save_png(SALIDA + "torso_%s_arriba.png" % t[0])
	quit()
