extends Node3D
## Personajes con los materiales del juego: godot res://.medir/estudio.tscn [-- nombre]
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/estudio/"

var _cam := Camera3D.new()

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	var nombre := "actual"
	if OS.get_cmdline_user_args().size() > 0:
		nombre = OS.get_cmdline_user_args()[0]
	get_window().size = Vector2i(1600, 1000)
	add_child(_cam)
	ModeloHumano.luces_de_estudio(self)
	var modelos := []
	for i in 2:
		var m := ModeloHumano.new()
		m.armar(["varon", "nena"][i])
		add_child(m)
		m.position.x = 0.5 - i * 1.0
		m.rotation.y = (-0.25 if i == 0 else 0.25)
		modelos.append(m)
	await get_tree().create_timer(1.0).timeout
	_cam.fov = 30
	_cam.look_at_from_position(Vector3(0, 1.1, -4.6), Vector3(0, 0.9, 0))
	await _foto(nombre + "_cuerpo")
	for i in 2:
		var cabeza: Vector3 = modelos[i].esqueleto.to_global(modelos[i].esqueleto.get_bone_global_pose(modelos[i].esqueleto.find_bone("Head")).origin)
		_cam.fov = 20
		_cam.look_at_from_position(cabeza + Vector3(0.1, 0.03, -0.9), cabeza + Vector3(0, 0.06, 0))
		await _foto(nombre + "_cara_" + str(i))
	var mano: Vector3 = modelos[0].armas["escopeta"].global_position
	_cam.fov = 25
	_cam.look_at_from_position(mano + Vector3(-0.3, 0.3, -1.4), mano + Vector3(0, -0.15, 0))
	await _foto(nombre + "_arma")
	var cadera: Vector3 = modelos[1].esqueleto.to_global(modelos[1].esqueleto.get_bone_global_pose(modelos[1].esqueleto.find_bone("Hips")).origin)
	_cam.fov = 12
	_cam.look_at_from_position(cadera + Vector3(0.5, 0.1, -1.0), cadera)
	await _foto(nombre + "_bolsillo")
	get_tree().quit()

func _foto(archivo: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + archivo + ".png")
