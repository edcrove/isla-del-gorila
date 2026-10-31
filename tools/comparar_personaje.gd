extends Node3D
## Un personaje realista en las vistas de la hoja de referencia (FRENTE, LADO,
## ESPALDA y un 3/4), en Idle y sin arma, con la cámara de
## tools/blender_comparar.py (teleobjetivo a 8,6 m):
##   QUIEN=nena ETIQUETA=v1 SALIDA=/ruta/ godot --path . res://tools/comparar_personaje.tscn
## Deja <SALIDA>/<quien>_<etiqueta>_<vista>.png. La ventana a veces sale de
## 3600x2196 en vez de 600x1000: recortar el centro antes de comparar.

## (nombre, giro del personaje): LADO mira a la derecha de la imagen.
const VISTAS := [["frente", 0.0], ["lado", -PI / 2], ["espalda", PI], ["frente34", -0.35]]


func _ready() -> void:
	var quien := OS.get_environment("QUIEN") if OS.has_environment("QUIEN") else "nena"
	var salida := OS.get_environment("SALIDA")
	DirAccess.make_dir_recursive_absolute(salida)
	get_window().size = Vector2i(600, 1000)
	RenderingServer.set_default_clear_color(Color(0.16, 0.16, 0.17))
	ModeloHumano.luces_de_estudio(self)
	var camara := Camera3D.new()
	camara.fov = 14
	add_child(camara)
	camara.look_at_from_position(Vector3(0, 0.95, -8.6), Vector3(0, 0.88, 0))
	var modelo := ModeloHumano.new()
	modelo.armar(quien)
	modelo.mostrar_arma("")
	add_child(modelo)
	await get_tree().create_timer(1.0).timeout
	for vista in VISTAS:
		modelo.rotation.y = vista[1]
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(
			salida.path_join("%s_%s_%s.png" % [quien, OS.get_environment("ETIQUETA"), vista[0]]))
	get_tree().quit()
