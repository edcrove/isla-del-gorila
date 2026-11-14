extends Node
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"
func _ready() -> void:
	var isla: Node3D = load("res://escenas/isla.tscn").instantiate()
	add_child(isla)
	var jugador: Jugador = isla.get_node("Jugador")
	var cam: CamaraSeguimiento = isla.get_node("Camara")
	await get_tree().create_timer(1.0).timeout
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var a: Animal = animales[0]
	jugador.global_position = a.global_position + Vector3(0, 0.1, 9)
	a.set_physics_process(false)
	cam.giro = 0.0
	await get_tree().create_timer(1.5).timeout
	print("modo mouse ", Input.mouse_mode, " mira visible ", isla.get_node("Hud")._mira.visible, " pos ", isla.get_node("Hud")._mira.position)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("tam imagen ", img.get_size(), " visible ", get_viewport().get_visible_rect())
	img.save_png(SALIDA + "mira_blanco.png")
	cam.giro = 0.9
	Input.action_press("izquierda")
	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png(SALIDA + "mira_giro.png")
	Input.action_release("izquierda")
	get_tree().quit()
