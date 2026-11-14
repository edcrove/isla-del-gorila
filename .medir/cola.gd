extends Node3D
## La cola de caballo de Valentina de atrás, de cerca y a distancia de juego:
## ETIQUETA=x godot res://.medir/cola.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/cola/"
const VISTAS := {"atras": [Vector3(0, 0.15, 1), 1.5, 16.0], "atras34": [Vector3(0.7, 0.1, 0.7), 1.5, 16.0], "perfil": [Vector3(1, 0.05, 0), 1.5, 16.0], "juego": [Vector3(0.25, 0.45, 1), 3.2, 30.0], "nuca": [Vector3(0.55, -0.05, 0.85), 1.0, 13.0, -0.04]}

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
	_probar(m, OS.get_environment("PRUEBA"))
	await get_tree().create_timer(0.8).timeout
	var hueso := m.esqueleto.find_bone("Head")
	var cabeza := m.esqueleto.global_transform * m.esqueleto.get_bone_global_pose(hueso).origin + Vector3(0, 0.0, 0.05)
	for vista in VISTAS:
		var v: Array = VISTAS[vista]
		cam.fov = v[2]
		cam.look_at_from_position(cabeza + (v[0] as Vector3).normalized() * float(v[1]), cabeza + Vector3(0, float(v[3]) if v.size() > 3 else -0.05, 0))
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(SALIDA + etiqueta + "_" + vista + ".png")
	get_tree().quit()


## PRUEBA: sin_<nombre> esconde mallas; base_lisa, sin textura en el casquete; sin_sombra_pelo.
func _probar(m: ModeloHumano, prueba: String) -> void:
	var cuales := prueba.split(",", false)
	for malla: MeshInstance3D in m.esqueleto.find_children("*", "MeshInstance3D", true, false):
		var n := String(malla.name)
		for c in cuales:
			if c.begins_with("sin_") and c.substr(4) in n:
				malla.visible = false
		var tarjeta := "copete" in n or "costados" in n or n.ends_with("_cola") or "mechones" in n
		if "sin_sombra_pelo" in cuales and tarjeta:
			malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in malla.mesh.get_surface_count():
			var mat := malla.get_surface_override_material(i) as StandardMaterial3D
			if mat == null:
				continue
			if "ponytail" in n and "base_lisa" in cuales:
				mat.albedo_texture = null
				mat.albedo_color = Color(0.17, 0.105, 0.065)
