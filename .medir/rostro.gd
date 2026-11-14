extends Node3D
## Primer plano de las caras en Godot (luz de estudio del juego), para
## compararlas con los recuadros ROSTRO de la referencia: godot res://.medir/rostro.tscn
const SALIDA := "/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/9d6522b5-81c2-4894-aa85-b3a03c84ef5e/scratchpad/caras/"
## Dirección de la cámara desde la cabeza (el modelo mira hacia -Z).
const VISTAS := {"frente": Vector3(0, 0.05, -1), "tres_cuartos": Vector3(0.55, 0.05, -0.83), "giro": Vector3(0.75, 0.05, -0.66), "perfil": Vector3(1, 0.05, 0)}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	var etiqueta := OS.get_environment("ETIQUETA") if OS.get_environment("ETIQUETA") != "" else "godot"
	get_window().size = Vector2i(900, 900)
	RenderingServer.set_default_clear_color(Color(0.16, 0.16, 0.17))
	ModeloHumano.luces_de_estudio(self)
	if OS.get_environment("NATIVO") != "":
		get_viewport().scaling_3d_scale = 1.0
	var cam := Camera3D.new()
	cam.fov = 14
	add_child(cam)
	for quien in ["varon", "nena"]:
		var m := ModeloHumano.new()
		m.armar(quien)
		add_child(m)
		_probar(m, OS.get_environment("PRUEBA"))
		await get_tree().create_timer(0.8).timeout
		var hueso := m.esqueleto.find_bone("Head")
		var cabeza := m.esqueleto.global_transform * m.esqueleto.get_bone_global_pose(hueso).origin + Vector3(0, 0.05, 0)
		for vista in VISTAS:
			cam.look_at_from_position(cabeza + (VISTAS[vista] as Vector3).normalized() * 1.5, cabeza)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var nombre: String = ("nicolas_" if quien == "varon" else "valentina_") + etiqueta + "_" + vista
			get_viewport().get_texture().get_image().save_png(SALIDA + nombre + ".png")
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()


## Variantes de material para comparar (env PRUEBA, separadas por comas):
## hash / tijera (modo de alfa de las tarjetas), brillo (specular, rugosidad,
## anisotropía y contraluz en el pelo), aniso_neg, base_oscura, piel_spec, sin_sss.
func _probar(m: ModeloHumano, prueba: String) -> void:
	var cuales := prueba.split(",", false)
	if "ambiente" in cuales:
		var mundo := find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment
		mundo.environment.tonemap_agx_white = 6.0
		mundo.environment.ssao_light_affect = 0.2
	for malla: MeshInstance3D in m.esqueleto.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			var mat := malla.get_surface_override_material(i) as StandardMaterial3D
			if mat == null:
				continue
			var n := String(malla.name)
			var tarjeta := "pelo_tarjetas" in n or "mechones" in n or "flequillo" in n or "copete" in n or n.ends_with("_cola")
			if tarjeta:
				if "tijera" in cuales:
					mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					mat.alpha_scissor_threshold = 0.45
				if "mechones_blend" in cuales and ("mechones" in n or "flequillo" in n):
					mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
				if "sin_spec_pelo" in cuales:
					mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
				if "suave2" in cuales:
					mat.metallic_specular = 0.18
					mat.roughness = 0.5
					mat.anisotropy_enabled = true
					mat.anisotropy = 0.6
					mat.backlight_enabled = true
					mat.backlight = Color(0.3, 0.18, 0.1)
				if "suave" in cuales:
					mat.metallic_specular = 0.3
					mat.roughness = 0.55
					mat.anisotropy_enabled = true
					mat.anisotropy = 0.5
					mat.backlight_enabled = true
					mat.backlight = Color(0.3, 0.18, 0.1)
				if "brillo" in cuales or "aniso_neg" in cuales:
					mat.metallic_specular = 0.5
					mat.roughness = 0.4
					mat.anisotropy_enabled = true
					mat.anisotropy = -0.7 if "aniso_neg" in cuales else 0.7
					mat.backlight_enabled = true
					mat.backlight = Color(0.35, 0.22, 0.12)
			elif ("short02" in n or "ponytail" in n) and "base_oscura" in cuales:
				mat.albedo_color = Color(0.4, 0.36, 0.34)
			elif "high-poly" in n and "ojos_cc" in cuales:
				mat.clearcoat_enabled = true
				mat.clearcoat = 1.0
				mat.clearcoat_roughness = 0.05
				mat.roughness = 0.35
			elif n in ["Nicolas", "Valentina"]:
				if "sin_normal_piel" in cuales:
					mat.normal_enabled = false
				if "piel_spec" in cuales:
					mat.metallic_specular = 0.5
				if "spec35" in cuales:
					mat.metallic_specular = 0.35
				if "rug65" in cuales:
					mat.roughness_texture = null
					mat.roughness = 0.65
				if "rug_x" in cuales:
					mat.roughness = 1.0
					mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				if "sin_sss" in cuales:
					mat.subsurf_scatter_enabled = false
