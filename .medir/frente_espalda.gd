extends Node3D
## Cada personaje de frente y de espaldas: godot res://.medir/frente_espalda.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/frente_espalda/"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	get_window().size = Vector2i(1000, 1400)
	RenderingServer.set_default_clear_color(Color(0.28, 0.28, 0.29))
	ModeloHumano.luces_de_estudio(self)
	var cam := Camera3D.new()
	cam.fov = 26
	add_child(cam)
	for quien in ["varon", "nena"]:
		var m := ModeloHumano.new()
		m.armar(quien)
		m.mostrar_arma("escopeta")
		add_child(m)
		await get_tree().create_timer(0.8).timeout
		for lado in [["frente", 0.0], ["espalda", PI]]:
			m.rotation.y = lado[1]
			cam.look_at_from_position(Vector3(0, 1.0, -4.6), Vector3(0, 0.92, 0))
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var nombre: String = ("nicolas_" if quien == "varon" else "valentina_") + lado[0]
			get_viewport().get_texture().get_image().save_png(SALIDA + nombre + ".png")
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()
