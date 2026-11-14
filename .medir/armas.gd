extends Node3D
## Armas en la mano (lado derecho): godot res://.medir/armas.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/"

func _ready() -> void:
	var cam := Camera3D.new(); cam.position = Vector3(0.2, 1.15, 1.5); cam.fov = 40; add_child(cam)
	cam.look_at(Vector3(0.2, 1.0, 0))
	var sol := DirectionalLight3D.new(); sol.rotation_degrees = Vector3(-35, 25, 0); add_child(sol)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.3, 0.3, 0.32)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	add_child(env)
	var datos := [["nena", "quieto", PI], ["varon", "quieto", PI]]
	for i in datos.size():
		var m := ModeloHumano.new(); add_child(m); m.armar(datos[i][0])
		m.position.x = i * 0.7 - 0.15
		m.rotation.y = datos[i][2]
		m.mover(datos[i][1]); m.mostrar_arma("")
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + "detalle.png")
	get_tree().quit()
