extends SceneTree
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"
func _initialize() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.55, 0.65, 0.75)
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	mundo.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	mundo.add_child(sol)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.current = true
	for t in [["res://assets/modelos/velero/scene.gltf", 20.0]]:
		var n: Node3D = load(t[0]).instantiate()
		mundo.add_child(n)
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var b := m.global_transform * m.get_aabb()
			print(m.name, " ", b.position, " -> ", b.end)
		var d: float = t[1]
		cam.global_position = Vector3(d * 0.8, d * 0.4, d * 0.6)
		cam.look_at(Vector3(0, d * 0.15, 0))
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png(SALIDA + "modelo_%s.png" % t[0].get_file().get_basename())
		n.free()
	quit()
