class_name Hud
extends CanvasLayer
## Lo que se ve encima del juego: corazones, balas, arma, cansancio,
## brújula con radar, vida del gorila, avisos, pausa y carteles de
## victoria/derrota.

signal jugar_de_nuevo
signal ir_al_menu

const COLOR_TEXTO := Color(0.95, 0.92, 0.8)
const IMAGEN_GANASTE := preload("res://assets/graficos/final_ganaste.jpg")
const IMAGEN_PERDISTE := preload("res://assets/graficos/final_perdiste.jpg")
const ICONO_CORAZON := preload("res://assets/graficos/hud_corazon.png")
const ICONO_CARTUCHO := preload("res://assets/graficos/hud_cartucho.png")
const ICONO_ESCOPETA := preload("res://assets/graficos/hud_escopeta.png")
const ICONO_MACHETE := preload("res://assets/graficos/hud_machete.png")

var _jugador: Jugador
var _corazones: Corazones
var _nombre: Label
var _balas: Label
var _cartuchos: Cartuchos
var _mira: Mira
var _radar: Radar
var _puntos: Label
var _puntos_ganados: Label
var _puntos_final: Label
var _tabla_final: Control
var _arma: Label
var _icono_arma: TextureRect
var _oro: Label
var _aguante: ProgressBar
var _aviso: Label
var _barra_gorila: ProgressBar
var _caja_gorila: VBoxContainer
var _pausa: Control
var _final: Control
var _imagen_final: TextureRect
var _titulo_final: Label
var _boton_final: Button
var _tiempo_aviso := 0.0
var _rojo: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_armar_destello()
	_mira = Mira.new()
	_mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mira)
	_armar_panel()
	_armar_radar()
	_armar_aviso()
	_armar_gorila()
	_armar_pausa()
	_armar_final()
	_capturar_mouse(true)


func _exit_tree() -> void:
	_capturar_mouse(false)


## Jugando, el mouse queda atrapado en la ventana y gira la cámara; en la pausa
## y en el cartel final se suelta para usar los botones.
func _capturar_mouse(si: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if si else Input.MOUSE_MODE_VISIBLE


func conectar(jugador: Jugador) -> void:
	_jugador = jugador
	_radar.jugador = jugador
	_nombre.text = Partida.nombre
	jugador.estado_cambiado.connect(_actualizar)
	jugador.aviso.connect(mostrar_aviso)
	jugador.herido.connect(_destello_rojo)
	_actualizar()


func _process(delta: float) -> void:
	_mover_mira()
	if _jugador:
		_aguante.value = _jugador.aguante / _jugador.aguante_max * 100.0
		_aguante.modulate = Color(1.0, 0.45, 0.2) if _jugador.cansado else Color.WHITE
	if _tiempo_aviso > 0.0:
		_tiempo_aviso -= delta
		_aviso.modulate.a = clampf(_tiempo_aviso, 0.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa") and not _final.visible:
		_alternar_pausa()
		get_viewport().set_input_as_handled()
	# Si el mouse se soltó (por ejemplo al cambiar de ventana), un clic lo
	# vuelve a atrapar sin disparar.
	elif (
		event is InputEventMouseButton and event.pressed
		and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
		and not get_tree().paused and not _final.visible
	):
		_capturar_mouse(true)
		get_viewport().set_input_as_handled()


## La mira se ve jugando con el mouse: va al punto adonde iría el tiro y se
## pone roja si hay un animal en la mira.
func _mover_mira() -> void:
	var camara := get_viewport().get_camera_3d()
	var jugando := (
		_jugador != null and camara != null and _jugador.vivo and _jugador.controlable
		and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not get_tree().paused
	)
	_mira.visible = jugando
	if not jugando:
		return
	var mira := _jugador.punto_de_mira()
	if camara.is_position_behind(mira["punto"]):
		_mira.visible = false
		return
	_mira.position = camara.unproject_position(mira["punto"])
	_mira.en_blanco = mira["enemigo"]
	_mira.queue_redraw()


func mostrar_aviso(texto: String, segundos := 3.5) -> void:
	_aviso.text = texto
	_tiempo_aviso = segundos
	_aviso.modulate.a = 1.0


## Adónde apunta la flecha de la brújula: el gorila, después el cofre y al
## final el barco.
func apuntar_a(objetivo: Node3D) -> void:
	_radar.objetivo = objetivo


func mostrar_gorila(visible_ahora: bool) -> void:
	_caja_gorila.visible = visible_ahora


func actualizar_gorila(vida: int, maxima: int) -> void:
	_barra_gorila.max_value = maxima
	_barra_gorila.value = vida


## Cartel final con el puntaje y el top 10 ("puesto" es el lugar que sacó en
## los récords, o -1 si no entró).
func mostrar_final(gano: bool, puntos: int, puesto: int) -> void:
	var texto := "Hiciste %d puntos" % puntos
	if puesto == 0:
		texto += " · ¡Nuevo récord!"
	elif puesto > 0:
		texto += " · Puesto %d en los récords" % (puesto + 1)
	_puntos_final.text = texto
	for hijo in _tabla_final.get_children():
		hijo.queue_free()
	_tabla_final.add_child(Pantallas.tabla_records(Records.lista(), puesto))
	_imagen_final.texture = IMAGEN_GANASTE if gano else IMAGEN_PERDISTE
	if gano:
		_mostrar_final("¡Ganaste!", Color(1.0, 0.85, 0.3))
	else:
		_mostrar_final("Inténtalo de nuevo", Color(0.95, 0.4, 0.3))


## "+10" al lado de los puntos, que se desvanece.
func mostrar_puntos_ganados(cantidad: int) -> void:
	if cantidad <= 0:
		return
	_puntos_ganados.text = "+%d" % cantidad
	_puntos_ganados.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(0.8)
	tween.tween_property(_puntos_ganados, "modulate:a", 0.0, 0.6)


func _actualizar() -> void:
	_corazones.cantidad = _jugador.corazones
	_corazones.queue_redraw()
	_puntos.text = "Puntos: %d" % _jugador.puntos
	_cartuchos.cantidad = _jugador.balas
	_cartuchos.queue_redraw()
	_balas.text = "%d / %d" % [_jugador.balas, Reglas.BALAS_MAX]
	_balas.modulate = Color(1.0, 0.45, 0.35) if _jugador.balas == 0 else Color.WHITE
	var es_escopeta := _jugador.arma == Jugador.Arma.ESCOPETA
	_arma.text = "%s   (Q cambia)" % ("Escopeta" if es_escopeta else "Machete")
	_icono_arma.texture = ICONO_ESCOPETA if es_escopeta else ICONO_MACHETE
	_oro.visible = _jugador.tiene_oro


func _destello_rojo() -> void:
	_rojo.color.a = 0.35
	create_tween().tween_property(_rojo, "color:a", 0.0, 0.45)


func _alternar_pausa() -> void:
	var pausar := not get_tree().paused
	get_tree().paused = pausar
	_pausa.visible = pausar
	_capturar_mouse(not pausar)
	if pausar:
		(_pausa.find_child("Seguir", true, false) as Button).grab_focus()


func _mostrar_final(texto: String, color: Color) -> void:
	_titulo_final.text = texto
	_titulo_final.add_theme_color_override("font_color", color)
	_final.visible = true
	_capturar_mouse(false)
	_caja_gorila.visible = false
	_boton_final.grab_focus()


# --- Armado ----------------------------------------------------------------


func _armar_destello() -> void:
	_rojo = ColorRect.new()
	_rojo.color = Color(0.8, 0.0, 0.0, 0.0)
	_rojo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rojo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_rojo)


func _armar_panel() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(24, 18)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_constant_override("separation", 6)
	add_child(panel)
	_nombre = _etiqueta(26)
	panel.add_child(_nombre)
	var fila_puntos := HBoxContainer.new()
	fila_puntos.add_theme_constant_override("separation", 12)
	_puntos = _etiqueta(22)
	fila_puntos.add_child(_puntos)
	_puntos_ganados = _etiqueta(22)
	_puntos_ganados.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_puntos_ganados.modulate.a = 0.0
	fila_puntos.add_child(_puntos_ganados)
	panel.add_child(fila_puntos)
	_corazones = Corazones.new()
	_corazones.custom_minimum_size = Vector2(150, 42)
	panel.add_child(_corazones)
	# Un cartucho de escopeta por cada bala (los que faltan, apagados).
	var fila_balas := HBoxContainer.new()
	fila_balas.add_theme_constant_override("separation", 10)
	_cartuchos = Cartuchos.new()
	_cartuchos.custom_minimum_size = Vector2(Reglas.BALAS_MAX * Cartuchos.PASO, Cartuchos.ALTO + 4.0)
	fila_balas.add_child(_cartuchos)
	_balas = _etiqueta(20)
	_balas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_balas.add_child(_balas)
	panel.add_child(fila_balas)
	var fila_arma := HBoxContainer.new()
	fila_arma.add_theme_constant_override("separation", 10)
	_icono_arma = TextureRect.new()
	_icono_arma.custom_minimum_size = Vector2(84, 30)
	_icono_arma.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icono_arma.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila_arma.add_child(_icono_arma)
	_arma = _etiqueta(20)
	_arma.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_arma.add_child(_arma)
	panel.add_child(fila_arma)
	var fila := HBoxContainer.new()
	fila.add_child(_etiqueta(18, "Aguante"))
	_aguante = _barra(Color(0.35, 0.75, 0.3))
	_aguante.custom_minimum_size = Vector2(150, 16)
	_aguante.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(_aguante)
	panel.add_child(fila)
	_oro = _etiqueta(22, "¡Tenés el oro! Subí al barco")
	_oro.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_oro.visible = false
	panel.add_child(_oro)


func _armar_radar() -> void:
	_radar = Radar.new()
	_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lado := Radar.TAMANO + Radar.MARGEN * 2.0
	_radar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_radar.offset_left = -lado - 12.0
	_radar.offset_right = -12.0
	_radar.offset_top = 8.0
	_radar.offset_bottom = 8.0 + lado
	add_child(_radar)


func _armar_aviso() -> void:
	_aviso = _etiqueta(28)
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_aviso.offset_top = -110
	_aviso.offset_bottom = -60
	_aviso.modulate.a = 0.0
	add_child(_aviso)


func _armar_gorila() -> void:
	_caja_gorila = VBoxContainer.new()
	_caja_gorila.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_caja_gorila.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_caja_gorila.offset_top = 18
	_caja_gorila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titulo := _etiqueta(22, "Gorila gigante")
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caja_gorila.add_child(titulo)
	_barra_gorila = _barra(Color(0.85, 0.2, 0.15))
	_barra_gorila.custom_minimum_size = Vector2(420, 22)
	_caja_gorila.add_child(_barra_gorila)
	_caja_gorila.visible = false
	add_child(_caja_gorila)


func _armar_pausa() -> void:
	_pausa = _pantalla_oscura()
	var caja := _caja_centrada(_pausa)
	caja.add_child(_titulo("Pausa", COLOR_TEXTO))
	var seguir := _boton("Seguir", _alternar_pausa)
	seguir.name = "Seguir"
	caja.add_child(seguir)
	caja.add_child(_boton("Pantalla completa (F)", Controles.alternar_pantalla_completa))
	caja.add_child(_boton("Sonido sí/no (M)", Sonido.alternar_silencio))
	caja.add_child(_boton("Volver al menú", ir_al_menu.emit))
	caja.add_child(_etiqueta(18, _texto_controles()))


func _armar_final() -> void:
	_final = _pantalla_oscura()
	(_final as ColorRect).color.a = 1.0
	var imagen := Pantallas.imagen_de_fondo(null, 0.45)
	_imagen_final = imagen as TextureRect
	_final.add_child(imagen)
	var caja := _caja_centrada(_final)
	_titulo_final = _titulo("", COLOR_TEXTO)
	caja.add_child(_titulo_final)
	_puntos_final = _etiqueta(26)
	_puntos_final.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(_puntos_final)
	_tabla_final = CenterContainer.new()
	caja.add_child(_tabla_final)
	_boton_final = _boton("Jugar de nuevo", jugar_de_nuevo.emit)
	caja.add_child(_boton_final)
	caja.add_child(_boton("Volver al menú", ir_al_menu.emit))


func _barra(color: Color) -> ProgressBar:
	var barra := ProgressBar.new()
	barra.show_percentage = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	fondo.set_corner_radius_all(4)
	var relleno := StyleBoxFlat.new()
	relleno.bg_color = color
	relleno.set_corner_radius_all(4)
	barra.add_theme_stylebox_override("background", fondo)
	barra.add_theme_stylebox_override("fill", relleno)
	return barra


func _pantalla_oscura() -> Control:
	var fondo := ColorRect.new()
	fondo.color = Color(0.0, 0.0, 0.0, 0.65)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.visible = false
	add_child(fondo)
	return fondo


func _caja_centrada(padre: Control) -> VBoxContainer:
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	padre.add_child(centro)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 16)
	centro.add_child(caja)
	return caja


func _titulo(texto: String, color: Color) -> Label:
	var titulo := _etiqueta(64, texto)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", color)
	return titulo


func _boton(texto: String, al_tocar: Callable) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(320, 56)
	boton.add_theme_font_size_override("font_size", 26)
	boton.pressed.connect(al_tocar)
	return boton


func _etiqueta(tamano: int, texto := "") -> Label:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.add_theme_color_override("font_color", COLOR_TEXTO)
	etiqueta.add_theme_color_override("font_outline_color", Color.BLACK)
	etiqueta.add_theme_constant_override("outline_size", 6)
	return etiqueta


static func _texto_controles() -> String:
	return (
		"\n"
		. join(
			[
				"Moverse: flechas o W A S D",
				"Correr: Shift      Agacharse: Enter o C",
				"Disparar: Espacio o clic      Apuntar: mouse",
				"Cambiar arma: Q      Pausa: Esc",
				"Sonido sí/no: M      Datos de depuración: I",
			]
		)
	)


## Corazones dibujados a mano (no dependen de que la fuente tenga el símbolo).
class Corazones:
	extends Control

	var cantidad := 3

	func _draw() -> void:
		var alto := 36.0
		var ancho := alto * ICONO_CORAZON.get_width() / ICONO_CORAZON.get_height()
		for i in Reglas.CORAZONES_MAX:
			# Los que faltan, apagados y en gris.
			var color := Color.WHITE if i < cantidad else Color(0.2, 0.2, 0.2, 0.7)
			draw_texture_rect(ICONO_CORAZON, Rect2(Vector2(4 + i * 46, 3), Vector2(ancho, alto)), false, color)


## Un cartucho de escopeta por bala; los que faltan, apagados.
class Cartuchos:
	extends Control

	const PASO := 19.0
	const ALTO := 36.0

	var cantidad := 0

	func _draw() -> void:
		var ancho := ALTO * ICONO_CARTUCHO.get_width() / ICONO_CARTUCHO.get_height()
		for i in Reglas.BALAS_MAX:
			var color := Color.WHITE if i < cantidad else Color(0.2, 0.2, 0.2, 0.6)
			draw_texture_rect(ICONO_CARTUCHO, Rect2(Vector2(1.0 + i * PASO, 2.0), Vector2(ancho, ALTO)), false, color)


## Mira en cruz: cuatro rayitas con un punto en el medio y borde oscuro para
## que se vea sobre cualquier fondo.
class Mira:
	extends Control

	const LARGO := 9.0
	const HUECO := 5.0

	var en_blanco := false

	func _draw() -> void:
		var color := Color(1.0, 0.25, 0.2) if en_blanco else Color(1.0, 1.0, 1.0, 0.9)
		for borde in [true, false]:
			var c := Color(0, 0, 0, 0.6) if borde else color
			var ancho := 4.0 if borde else 2.0
			for eje in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				draw_line(eje * HUECO, eje * (HUECO + LARGO), c, ancho)
			draw_circle(Vector2.ZERO, 2.5 if borde else 1.5, c)


## Brújula con radar. Gira con la cámara (lo que está adelante queda arriba):
## los animales cercanos son puntos azules, el gorila uno más grande, y la
## flecha dorada del borde apunta al objetivo aunque esté lejos.
class Radar:
	extends Control

	const TAMANO := 150.0
	## Lugar alrededor del círculo para la flecha, que asoma por fuera.
	const MARGEN := 14.0
	## Metros que entran del centro al borde.
	const ALCANCE := 40.0
	const AZUL := Color(0.3, 0.62, 1.0)
	const ORO := Color(1.0, 0.82, 0.25)
	const SOMBRA := Color(0.0, 0.0, 0.0, 0.7)
	const PUNTOS_CARDINALES := {
		"N": Vector3.FORWARD, "E": Vector3.RIGHT, "S": Vector3.BACK, "O": Vector3.LEFT
	}

	var jugador: Jugador
	var objetivo: Node3D
	var _adelante := Vector3.FORWARD
	var _derecha := Vector3.RIGHT

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var centro := size * 0.5
		var radio := TAMANO * 0.5
		draw_circle(centro, radio, Color(0.0, 0.0, 0.0, 0.5))
		draw_arc(centro, radio * 0.5, 0.0, TAU, 48, Color(1, 1, 1, 0.12), 1.0, true)
		draw_arc(centro, radio, 0.0, TAU, 64, Color(1, 1, 1, 0.6), 2.0, true)
		if jugador == null:
			return
		_orientar()
		_letras(centro, radio)
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			if enemigo.esta_vivo():
				_punto(centro, radio, enemigo)
		draw_colored_polygon(
			PackedVector2Array([centro + Vector2(0, -7), centro + Vector2(-5, 5), centro + Vector2(5, 5)]),
			Color.WHITE
		)
		_flecha(centro, radio)

	## Hacia dónde mira la cámara, en el piso.
	func _orientar() -> void:
		var camara := get_viewport().get_camera_3d()
		if camara is CamaraSeguimiento:
			_adelante = (camara as CamaraSeguimiento).adelante()
		elif camara != null:
			_adelante = (-camara.global_basis.z * Vector3(1, 0, 1)).normalized()
		_derecha = Vector3(-_adelante.z, 0.0, _adelante.x)

	## Un desplazamiento en el mundo, visto en el radar (en metros).
	func _en_radar(desplazamiento: Vector3) -> Vector2:
		return Vector2(desplazamiento.dot(_derecha), -desplazamiento.dot(_adelante))

	func _letras(centro: Vector2, radio: float) -> void:
		var fuente := ThemeDB.fallback_font
		var tamano := 13
		for letra in PUNTOS_CARDINALES:
			var lugar := centro + _en_radar(PUNTOS_CARDINALES[letra]) * (radio - 11.0)
			var medida := fuente.get_string_size(letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano)
			var base := lugar + Vector2(-medida.x * 0.5, (fuente.get_ascent(tamano) - fuente.get_descent(tamano)) * 0.5)
			var color := Color(1.0, 0.4, 0.3) if letra == "N" else Color(1, 1, 1, 0.8)
			draw_string_outline(fuente, base, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano, 4, SOMBRA)
			draw_string(fuente, base, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano, color)

	func _punto(centro: Vector2, radio: float, enemigo: Enemigo) -> void:
		var hasta := (enemigo.global_position - jugador.global_position) * Vector3(1, 0, 1)
		if hasta.length() > ALCANCE:
			return
		var lugar := centro + _en_radar(hasta) / ALCANCE * (radio - 4.0)
		var tamano := 7.0 if enemigo is Gorila else 3.5
		draw_circle(lugar, tamano + 1.5, SOMBRA)
		draw_circle(lugar, tamano, AZUL)

	func _flecha(centro: Vector2, radio: float) -> void:
		if not is_instance_valid(objetivo):
			return
		var hasta := (objetivo.global_position - jugador.global_position) * Vector3(1, 0, 1)
		if hasta.length() < 0.5:
			return
		var direccion := _en_radar(hasta).normalized()
		var costado := Vector2(-direccion.y, direccion.x)
		# Punta de flecha con muesca atrás, asomando por fuera del círculo.
		var base := centro + direccion * (radio - 8.0)
		var muesca := centro + direccion * (radio - 2.0)
		var punta := centro + direccion * (radio + MARGEN - 2.0)
		for borde in [true, false]:
			var extra := 2.0 if borde else 0.0
			var flecha := PackedVector2Array(
				[
					punta + direccion * extra,
					base + costado * (7.0 + extra) - direccion * extra,
					muesca - direccion * extra,
					base - costado * (7.0 + extra) - direccion * extra,
				]
			)
			draw_colored_polygon(flecha, SOMBRA if borde else ORO)
