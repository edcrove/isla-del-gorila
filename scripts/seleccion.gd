extends Control
## Elegir nena o varón (mismas habilidades) y escribir el nombre.

const LARGO_MAXIMO_NOMBRE := 14

var _nena: Button
var _varon: Button
var _nombre: LineEdit


func _ready() -> void:
	Pantallas.fondo_selva(self)
	var caja := Pantallas.caja_centrada(self)
	caja.add_child(Pantallas.titulo("Elegí tu personaje", 56))

	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 40)
	var grupo := ButtonGroup.new()
	_nena = _tarjeta("Mujer", "nena", grupo)
	_varon = _tarjeta("Hombre", "varon", grupo)
	fila.add_child(_varon)
	fila.add_child(_nena)
	caja.add_child(fila)
	(_nena if Partida.personaje == Partida.Personaje.NENA else _varon).button_pressed = true

	caja.add_child(Pantallas.texto("¿Cómo se llama?", 26))
	_nombre = LineEdit.new()
	_nombre.placeholder_text = "Escribí tu nombre"
	_nombre.max_length = LARGO_MAXIMO_NOMBRE
	_nombre.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nombre.custom_minimum_size = Vector2(360, 56)
	_nombre.add_theme_font_size_override("font_size", 28)
	_nombre.text_submitted.connect(func(_t: String) -> void: _empezar())
	caja.add_child(_nombre)

	_nombre.text = Ajustes.nombre()
	var empezar := Pantallas.boton("¡A la isla!", _empezar)
	caja.add_child(empezar)
	caja.add_child(Pantallas.boton("Volver", Partida.ir_a.bind(Partida.ESCENA_MENU)))
	# Con el teclado: izquierda y derecha eligen el personaje, abajo va al
	# nombre y al botón. (Antes el foco arrancaba en el nombre, donde las
	# flechas mueven el cursor del texto: no se llegaba a las tarjetas.)
	for tarjeta: Button in [_varon, _nena]:
		tarjeta.focus_neighbor_bottom = tarjeta.get_path_to(_nombre)
		tarjeta.focus_entered.connect(func() -> void: tarjeta.button_pressed = true)
	_varon.focus_neighbor_right = _varon.get_path_to(_nena)
	_nena.focus_neighbor_left = _nena.get_path_to(_varon)
	_nombre.focus_neighbor_top = _nombre.get_path_to(_nena if _nena.button_pressed else _varon)
	_nombre.focus_neighbor_bottom = _nombre.get_path_to(empezar)
	(_nena if _nena.button_pressed else _varon).grab_focus()
	ModeloHumano.soltar_reserva()


## ○ (o Esc) vuelve al menú.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Partida.ir_a(Partida.ESCENA_MENU)


func _empezar() -> void:
	var es_nena := _nena.button_pressed
	Partida.personaje = Partida.Personaje.NENA if es_nena else Partida.Personaje.VARON
	var nombre := _nombre.text.strip_edges()
	if nombre.is_empty():
		nombre = "Exploradora" if es_nena else "Explorador"
	Partida.nombre = nombre
	Ajustes.guardar_nombre(_nombre.text.strip_edges())
	# Empieza una partida nueva: recién ahora se borra la guardada (si se
	# borraba al elegir "Empezar una nueva" y el jugador volvía, la perdía).
	Partida.borrar_guardado()
	Partida.ir_a(Partida.ESCENA_ISLA)


## Botón grande con el personaje en 3D, girando despacio.
func _tarjeta(texto: String, quien: String, grupo: ButtonGroup) -> Button:
	var boton := Button.new()
	boton.toggle_mode = true
	boton.button_group = grupo
	boton.custom_minimum_size = Vector2(260, 340)
	# El elegido queda con borde dorado.
	var elegido := StyleBoxFlat.new()
	elegido.bg_color = Color(0.15, 0.2, 0.12)
	elegido.border_color = Pantallas.COLOR_TITULO
	elegido.set_border_width_all(5)
	elegido.set_corner_radius_all(8)
	boton.add_theme_stylebox_override("pressed", elegido)
	boton.add_theme_stylebox_override("hover_pressed", elegido)
	boton.add_child(_vista_personaje(quien))
	var nombre := Pantallas.texto(texto, 30)
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nombre.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	nombre.grow_horizontal = Control.GROW_DIRECTION_BOTH
	nombre.offset_top = -52
	nombre.offset_bottom = -10
	boton.add_child(nombre)
	return boton


## El personaje se dibuja en su propio SubViewport a la resolución real de la
## pantalla (el tamaño de la tarjeta por el escalado de la ventana: con un
## SubViewportContainer se dibujaría al tamaño lógico y se vería borroso).
func _vista_personaje(quien: String) -> TextureRect:
	var contenedor := TextureRect.new()
	contenedor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	contenedor.stretch_mode = TextureRect.STRETCH_SCALE
	contenedor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenedor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	contenedor.offset_bottom = -50
	var vista := SubViewport.new()
	vista.own_world_3d = true
	vista.transparent_bg = true
	vista.msaa_3d = Viewport.MSAA_4X
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	contenedor.add_child(vista)
	contenedor.texture = vista.get_texture()
	var ajustar := func() -> void:
		# Pixeles de pantalla por unidad de la interfaz.
		var escala := get_viewport().get_final_transform().get_scale().x
		vista.size = Vector2i((contenedor.size * maxf(escala, 1.0)).round())
	contenedor.resized.connect(ajustar)

	var modelo := ModeloHumano.crear(quien)
	# Acá lleva solo la escopeta: con las dos armas en la misma mano, el
	# machete le cruzaba la pierna por detrás.
	(modelo.armas["machete"] as Node3D).visible = false
	vista.add_child(modelo)
	var giro := modelo.create_tween().set_loops()
	giro.tween_property(modelo, "rotation:y", TAU, 12.0).from(0.0)

	# El modelo mira hacia -Z: la cámara se pone de ese lado para verle la cara.
	var camara := Camera3D.new()
	camara.fov = 30.0
	vista.add_child(camara)
	camara.look_at_from_position(Vector3(0.0, 1.1, -4.2), Vector3(0.0, 0.9, 0.0))
	ModeloHumano.luces_de_estudio(vista)
	return contenedor
