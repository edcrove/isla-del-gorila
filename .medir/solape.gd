extends Node3D
## Solapamientos: cada personaje con escopeta (y trotando) desde varios ángulos,
## de cerca. godot res://.medir/solape.tscn [-- etiqueta]
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/solape/"
const ANGULOS := {"frente": 0.0, "tq_izq": 0.8, "perfil_izq": 1.57, "espalda_izq": 2.4, "espalda": PI, "espalda_der": -2.4, "perfil_der": -1.57, "tq_der": -0.8}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	var etiqueta := "v1"
	if OS.get_cmdline_user_args().size() > 0:
		etiqueta = OS.get_cmdline_user_args()[0]
	get_window().size = Vector2i(900, 1100)
	RenderingServer.set_default_clear_color(Color(0.28, 0.28, 0.29))
	ModeloHumano.luces_de_estudio(self)
	var cam := Camera3D.new()
	cam.fov = 22
	add_child(cam)
	for quien in ["nena", "varon"]:
		for estado in ["escopeta", "trotar"]:
			var m := ModeloHumano.new()
			m.armar(quien)
			m.mostrar_arma("escopeta")
			add_child(m)
			m.mover(estado)
			await get_tree().create_timer(0.9).timeout
			m.process_mode = Node.PROCESS_MODE_DISABLED
			for nombre in ANGULOS:
				m.rotation.y = ANGULOS[nombre]
				cam.look_at_from_position(Vector3(0, 1.25, -3.2), Vector3(0, 1.15, 0))
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s%s_%s_%s_%s.png" % [SALIDA, quien, etiqueta, estado, nombre])
			m.queue_free()
			await get_tree().process_frame
	get_tree().quit()
