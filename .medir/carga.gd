extends SceneTree
## Mide cuánto tarda cada paso de carga: menú, selección (los dos personajes) e isla.
## godot --path . -s res://.medir/carga.gd

func _medir(nombre: String, ruta: String) -> void:
	var t0 := Time.get_ticks_msec()
	var escena: PackedScene = load(ruta)
	var t1 := Time.get_ticks_msec()
	var nodo := escena.instantiate()
	root.add_child(nodo)
	var t2 := Time.get_ticks_msec()
	await process_frame
	await process_frame
	var t3 := Time.get_ticks_msec()
	print("%-10s load %5d ms | instanciar+_ready %5d ms | primeros 2 cuadros %5d ms | total %5d ms" % [
		nombre, t1 - t0, t2 - t1, t3 - t2, t3 - t0])
	# Tirones de los 4 segundos siguientes (shaders que compilan mientras se juega).
	var lentos: Array[String] = []
	var desde := Time.get_ticks_msec()
	var antes := desde
	while Time.get_ticks_msec() - desde < 4000:
		await process_frame
		var ahora := Time.get_ticks_msec()
		if ahora - antes > 50:
			lentos.append("%d ms en t=%.1f s" % [ahora - antes, (ahora - desde) / 1000.0])
		antes = ahora
	print("           cuadros de más de 50 ms en los 4 s siguientes: ", lentos if lentos else "ninguno")
	nodo.queue_free()
	await process_frame


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	await _medir("menu", "res://escenas/menu_inicio.tscn")
	await _medir("seleccion", "res://escenas/seleccion.tscn")
	await _medir("isla", "res://escenas/isla.tscn")
	print("TOTAL %d ms" % (Time.get_ticks_msec() - t0))
	quit()
