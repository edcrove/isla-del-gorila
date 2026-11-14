extends Node3D
## Trotando de costado (apunta adelante, -Z; camina hacia +X), como lo arma
## Jugador._apuntar_con_la_camara. godot res://.medir/costado.tscn [-- etiqueta]
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/costado/"
## Cámaras: [posición, mira].
const CAMARAS := {
	"atras": [Vector3(0, 2.6, 4.2), Vector3(0, 1.0, 0)],
	"frente": [Vector3(0, 1.3, -3.4), Vector3(0, 0.95, 0)],
	"piernas": [Vector3(1.6, 0.7, -1.6), Vector3(0, 0.55, 0)],
}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	var etiqueta := "v1"
	if OS.get_cmdline_user_args().size() > 0:
		etiqueta = OS.get_cmdline_user_args()[0]
	get_window().size = Vector2i(900, 1100)
	RenderingServer.set_default_clear_color(Color(0.28, 0.28, 0.29))
	ModeloHumano.luces_de_estudio(self)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var mira := Vector3.FORWARD
	for quien in ["nena", "varon"]:
		var m := ModeloHumano.new()
		m.armar(quien)
		m.mostrar_arma("escopeta")
		add_child(m)
		m.mover("trotar")
		# Como Jugador._apuntar_con_la_camara: las piernas, a lo sumo "giro" de la mira.
		var giro := 1.75
		if OS.get_cmdline_user_args().size() > 1:
			giro = float(OS.get_cmdline_user_args()[1])
		var cuerpo := mira.rotated(Vector3.UP, -minf(giro, PI / 2.0))
		m.rotation.y = Fabrica.angulo_hacia(cuerpo)
		var falta := wrapf(Fabrica.angulo_hacia(mira) - m.rotation.y, -PI, PI)
		m.girar_torso(clampf(falta, -giro, giro))
		await get_tree().create_timer(0.5).timeout
		for paso in 3:
			await get_tree().create_timer(0.13).timeout
			m.process_mode = Node.PROCESS_MODE_DISABLED
			for nombre in CAMARAS:
				cam.look_at_from_position(CAMARAS[nombre][0], CAMARAS[nombre][1])
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s%s_%s_%s_%d.png" % [SALIDA, quien, etiqueta, nombre, paso])
			m.process_mode = Node.PROCESS_MODE_INHERIT
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()
