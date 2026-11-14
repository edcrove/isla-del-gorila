extends Node3D
## Brazos, hombros y espalda de Valentina de cerca: ETIQUETA=x godot res://.medir/brazos.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/piel/"
## dirección desde el pecho, distancia, fov, altura del blanco
const VISTAS := {"frente": [Vector3(0, 0.05, -1), 2.2, 24.0, 1.3], "tres_cuartos": [Vector3(-0.75, 0.1, -0.65), 2.2, 24.0, 1.3],
	"espalda": [Vector3(0.1, 0.1, 1), 2.2, 24.0, 1.3], "brazo": [Vector3(-1, 0.05, -0.15), 1.6, 18.0, 1.25]}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	var etiqueta := OS.get_environment("ETIQUETA") if OS.get_environment("ETIQUETA") != "" else "godot"
	get_window().size = Vector2i(900, 900)
	RenderingServer.set_default_clear_color(Color(0.16, 0.16, 0.17))
	ModeloHumano.luces_de_estudio(self)
	var cam := Camera3D.new()
	add_child(cam)
	var m := ModeloHumano.new()
	m.armar("nena")
	add_child(m)
	await get_tree().create_timer(0.8).timeout
	for vista in VISTAS:
		var v: Array = VISTAS[vista]
		var blanco := Vector3(0, float(v[3]), 0)
		cam.fov = v[2]
		cam.look_at_from_position(blanco + (v[0] as Vector3).normalized() * float(v[1]), blanco)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(SALIDA + etiqueta + "_" + vista + ".png")
	get_tree().quit()
