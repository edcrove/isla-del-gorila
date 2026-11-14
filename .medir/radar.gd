extends Node
## Captura de la brújula con radar en la isla: godot res://.medir/radar.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/"

func _ready() -> void:
	Partida.personaje = Partida.Personaje.VARON
	Partida.nombre = "Prueba"
	var isla: Node3D = load("res://escenas/isla.tscn").instantiate()
	add_child(isla)
	await get_tree().process_frame
	var jugador: Jugador = isla.get_node("Jugador")
	jugador.global_position = Vector3(12.0, 0.1, -32.0)
	var animales := get_tree().get_nodes_in_group("enemigos").filter(func(e): return e is Animal)
	var lugares := [Vector3(8, 0, -6), Vector3(-14, 0, 4), Vector3(20, 0, 15), Vector3(-6, 0, 22)]
	for i in lugares.size():
		animales[i].global_position = jugador.global_position + lugares[i]
		animales[i].limite_radio = INF
	await get_tree().create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + "radar.png")
	get_tree().quit()
