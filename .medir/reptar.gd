extends SceneTree
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"
func _initialize() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.5, 0.6, 0.5)
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	mundo.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-60, 30, 0)
	sol.shadow_enabled = true
	mundo.add_child(sol)
	var piso := MeshInstance3D.new()
	piso.mesh = PlaneMesh.new()
	piso.mesh.size = Vector2(60, 60)
	piso.material_override = StandardMaterial3D.new()
	piso.material_override.albedo_color = Color(0.55, 0.5, 0.4)
	mundo.add_child(piso)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.current = true
	var s := ModeloAnimal.new()
	mundo.add_child(s)
	s.armar("serpiente", 2.4)
	var t := 0.0
	var foto := 0
	var inicio := Time.get_ticks_msec()
	var cuadros := 0
	while t < 6.0:
		await process_frame
		var dt := minf(root.get_process_time() if false else 1.0 / 60.0, 1.0)
		t += dt
		cuadros += 1
		# avanza 3 m/s, girando de a poco a mitad de camino
		var giro := 0.0 if t < 2.5 else 0.6
		s.rotation.y += giro * dt
		s.position += -s.transform.basis.z * 3.0 * dt
		s.mover(3.0)
		cam.global_position = s.global_position + Vector3(0, 5.5, 0.01)
		cam.look_at(s.global_position)
		if (t > 2.4 and foto == 0) or (t > 5.9 and foto == 1):
			foto += 1
			root.get_texture().get_image().save_png(SALIDA + "reptar_%d.png" % foto)
			var e: Skeleton3D = s._esqueleto
			var pts := []
			for k in s._columna.size():
				pts.append(e.global_transform * e.get_bone_global_pose(s._columna[k]).origin)
			var linea := ""
			for k in range(1, pts.size() - 1):
				var a: Vector3 = (pts[k] - pts[k-1]); var b: Vector3 = (pts[k+1] - pts[k])
				var ang := rad_to_deg(Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z)))
				if absf(ang) > 8.0: linea += "%d:%.0f " % [k, ang]
			var c: PackedVector3Array = s._camino
			var malos := ""
			for i in range(1, c.size() - 1):
				var a2 := Vector2(c[i].x - c[i-1].x, c[i].z - c[i-1].z)
				var b2 := Vector2(c[i+1].x - c[i].x, c[i+1].z - c[i].z)
				if a2.length() > 0.0001 and b2.length() > 0.0001 and absf(rad_to_deg(a2.angle_to(b2))) > 20.0:
					malos += "%d:%.0f(%.3f,%.3f) " % [i, rad_to_deg(a2.angle_to(b2)), a2.length(), b2.length()]
			print(foto, " angulos ", linea, " camino ", c.size(), " | quiebres camino ", malos)
	print("ms por cuadro ~ ", (Time.get_ticks_msec() - inicio) / float(cuadros))
	quit()
