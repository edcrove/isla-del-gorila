extends CanvasLayer
## Datos para depurar en pantalla (autoload "Depuracion"): la tecla I los
## muestra o los oculta en cualquier pantalla.

const CADA := 0.25

var _texto: Label
var _espera := 0.0


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var fondo := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	estilo.set_content_margin_all(10)
	fondo.add_theme_stylebox_override("panel", estilo)
	# Abajo a la derecha: ahí no hay botones del menú ni datos del juego.
	fondo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	fondo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	fondo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	fondo.offset_right = -16
	fondo.offset_bottom = -16
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	_texto = Label.new()
	_texto.add_theme_font_size_override("font_size", 18)
	_texto.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	fondo.add_child(_texto)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("depurar"):
		visible = not visible
		_espera = 0.0
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = CADA
	_texto.text = "\n".join(_lineas())


func _lineas() -> PackedStringArray:
	var vista := get_viewport()
	var ventana := DisplayServer.window_get_size()
	var fps := Engine.get_frames_per_second()
	var lineas := PackedStringArray([
		"FPS %d   (%.1f ms por cuadro)" % [fps, 1000.0 / maxf(fps, 1.0)],
		"Lógica %.1f ms | física %.1f ms" % [
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0],
		"Llamadas de dibujo %d | objetos %d | triángulos %dk" % [
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000],
		# El contador de texturas de Godot se va a negativo al cambiar de
		# escena; el total de video sí es confiable.
		"Memoria de video %d MB" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576),
		"Memoria RAM %d MB | nodos %d" % [
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576,
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT)],
		"Ventana %dx%d | escala 3D %d %%" % [
			ventana.x, ventana.y, roundi(vista.scaling_3d_scale * 100.0)],
		"Placa: %s" % RenderingServer.get_video_adapter_name(),
		"Motor: %s" % ProjectSettings.get_setting_with_override("rendering/renderer/rendering_method"),
	])
	var enemigos := get_tree().get_nodes_in_group("enemigos")
	if not enemigos.is_empty():
		var vivos := enemigos.filter(func(e): return e is Animal and e.esta_vivo()).size()
		var total := enemigos.filter(func(e): return e is Animal).size()
		lineas.append("Animales vivos %d de %d" % [vivos, total])
	var jugador := get_tree().get_first_node_in_group("jugador") as Node3D
	if jugador:
		var p := jugador.global_position
		lineas.append("Jugador en (%.1f, %.1f, %.1f)" % [p.x, p.y, p.z])
	lineas.append("I oculta este panel")
	return lineas
