extends Node
## FPS en la isla, apagando de a una las mejoras gráficas: godot res://.medir/fps.tscn
func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Partida.personaje = Partida.Personaje.NENA
	var isla: Node3D = load("res://escenas/isla.tscn").instantiate()
	add_child(isla)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("viewport ", get_viewport().size, " ventana ", DisplayServer.window_get_size())
	await get_tree().create_timer(3.0).timeout
	await _medir("todo")
	get_tree().quit()

func _medir(que: String) -> void:
	await get_tree().create_timer(1.0).timeout
	var cuadros := Engine.get_frames_drawn()
	var t := Time.get_ticks_msec()
	await get_tree().create_timer(4.0).timeout
	print(que, ": ", snappedf((Engine.get_frames_drawn() - cuadros) * 1000.0 / (Time.get_ticks_msec() - t), 0.1), " FPS")
