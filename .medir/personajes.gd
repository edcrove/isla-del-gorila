extends Node3D
## Captura de los dos personajes (frente, espalda y apuntando): godot res://.medir/personajes.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/"

func _ready() -> void:
	var cam := Camera3D.new(); cam.position = Vector3(0, 1.1, 3.6); cam.fov = 40; add_child(cam)
	var sol := DirectionalLight3D.new(); sol.rotation_degrees = Vector3(-40, 30, 0); sol.shadow_enabled = true; add_child(sol)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.15, 0.15, 0.17)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.6, 0.6, 0.65)
	add_child(env)
	var modelos := []
	for i in 2:
		var m := ModeloHumano.new(); add_child(m); m.armar(["nena", "varon"][i])
		m.position.x = -0.6 + 1.2 * i; m.mostrar_arma("")
		modelos.append(m)
	await get_tree().create_timer(0.5).timeout
	for m in modelos: m.rotation.y = PI
	await _guardar("frente")
	for m in modelos: m.rotation.y = 0
	await _guardar("espalda")
	for m in modelos: m.rotation.y = PI * 0.85; m.mover("escopeta"); m.mostrar_arma("escopeta")
	await get_tree().create_timer(0.6).timeout
	await _guardar("apunta")
	get_tree().quit()

func _guardar(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + "personajes_" + nombre + ".png")
