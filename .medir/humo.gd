extends Node3D
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal/5460884a-d60f-4236-8073-e51ac7d2c636/scratchpad/fotos/"
func _ready() -> void:
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.12, 0.16, 0.12)
	add_child(amb)
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(1.5, 1.4, 3.0)
	cam.look_at(Vector3(0.8, 1.2, 0))
	cam.current = true
	await get_tree().process_frame
	Efectos.humo(self, Vector3(0, 1.2, 0), Vector3.RIGHT)
	for k in 6:
		await get_tree().create_timer(0.25).timeout
		get_viewport().get_texture().get_image().save_png(SALIDA + "humo_seq%d.png" % k)
	get_tree().quit()
