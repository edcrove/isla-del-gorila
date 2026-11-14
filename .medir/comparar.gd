extends Node3D
## Valentina en las vistas de la hoja de referencia (FRENTE, LADO, ESPALDA),
## en Idle y sin arma: ETIQUETA=x godot res://.medir/comparar.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/prop/"
## (nombre, giro del personaje): LADO mira a la derecha de la imagen.
const VISTAS := [["frente", 0.0], ["lado", -PI / 2], ["espalda", PI], ["frente34", -0.35]]

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	get_window().size = Vector2i(600, 1000)
	RenderingServer.set_default_clear_color(Color(0.16, 0.16, 0.17))
	ModeloHumano.luces_de_estudio(self)
	var cam := Camera3D.new()
	cam.fov = 14
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 0.95, -8.6), Vector3(0, 0.88, 0))
	var m := ModeloHumano.new()
	m.armar("nena")
	m.mostrar_arma("")
	add_child(m)
	await get_tree().create_timer(1.0).timeout
	for vista in VISTAS:
		m.rotation.y = vista[1]
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(SALIDA + "g_%s_%s.png" % [OS.get_environment("ETIQUETA"), vista[0]])
	get_tree().quit()
