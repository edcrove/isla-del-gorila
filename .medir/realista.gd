extends Node3D
## Valentina realista con las animaciones del juego: godot res://.medir/realista.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/"
const ANIMS := ["Idle", "Jog_Fwd", "Crouch_Idle", "Idle", "Jog_Fwd", "Crouch_Idle"]

func _ready() -> void:
	var cam := Camera3D.new(); cam.position = Vector3(0, 1.0, 5.0); cam.fov = 40; add_child(cam)
	var sol := DirectionalLight3D.new(); sol.rotation_degrees = Vector3(-35, 25, 0); sol.shadow_enabled = true; add_child(sol)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.15, 0.15, 0.17)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.55, 0.55, 0.6)
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	add_child(env)
	var fuente: Node = load("res://assets/modelos/personajes_realistas/animaciones_humanoide.glb").instantiate()
	var biblioteca := (fuente.find_child("AnimationPlayer") as AnimationPlayer).get_animation_library("")
	for i in ANIMS.size():
		var v: Node3D = load("res://assets/modelos/personajes_realistas/%s.gltf" % ("valentina" if i < 3 else "nicolas")).instantiate()
		add_child(v)
		v.position.x = -2.5 + 1.0 * i; v.rotation.y = 0.35
		var ap := AnimationPlayer.new(); v.add_child(ap); ap.root_node = NodePath("..")
		ap.add_animation_library("", biblioteca)
		ap.play(ANIMS[i])
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + "realista_anims.png")
	get_tree().quit()
