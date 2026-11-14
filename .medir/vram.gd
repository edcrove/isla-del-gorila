extends SceneTree
## Memoria de video que usa cada pantalla (para placas chicas, p. ej. 1 GB).
## godot --path . -s res://.medir/vram.gd

func _mb(que: int) -> float:
	return RenderingServer.get_rendering_info(que) / 1048576.0


func _medir(nombre: String, ruta: String) -> void:
	var nodo: Node = load(ruta).instantiate()
	root.add_child(nodo)
	for i in 30:
		await process_frame
	print("%-10s video total %6.0f MB | texturas %6.0f MB | buffers %6.0f MB" % [nombre,
		_mb(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
		_mb(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),
		_mb(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)])
	nodo.queue_free()
	for i in 5:
		await process_frame


func _initialize() -> void:
	await process_frame
	await _medir("isla", "res://escenas/isla.tscn")
	quit()
