extends Node3D
## Pies de cerca (Idle y en reposo): godot res://.medir/pies.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/"

func _ready() -> void:
	var cam := Camera3D.new(); cam.position = Vector3(0.6, 0.9, 3.0); cam.fov = 35; add_child(cam)
	cam.look_at(Vector3(0.6, 0.6, 0))
	var sol := DirectionalLight3D.new(); sol.rotation_degrees = Vector3(-35, 25, 0); add_child(sol)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.3, 0.3, 0.32)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	add_child(env)
	var piso := MeshInstance3D.new(); piso.mesh = PlaneMesh.new(); (piso.mesh as PlaneMesh).size = Vector2(6, 6); add_child(piso)
	var fuente: Node = load("res://assets/modelos/personajes_realistas/animaciones_humanoide.glb").instantiate()
	var biblioteca := (fuente.find_child("AnimationPlayer") as AnimationPlayer).get_animation_library("")
	for i in 3:
		var v: Node3D = load("res://assets/modelos/personajes_realistas/%s" % "valentina.gltf").instantiate()
		add_child(v)
		v.position.x = i * 0.6
		v.rotation.y = 0.0
		if true:
			var ap := AnimationPlayer.new(); v.add_child(ap); ap.root_node = NodePath("..")
			if v.has_node("AnimationPlayer"): v.get_node("AnimationPlayer").queue_free()
			ap.add_animation_library("", biblioteca); ap.play(["Idle", "Idle_Talking", "Idle_Torch"][i])
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + "pies.png")
	get_tree().quit()
