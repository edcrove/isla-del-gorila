class_name Hud
extends CanvasLayer
## Lo que se ve encima del juego: corazones, balas, arma, cansancio,
## brújula con radar, vida del gorila, avisos, pausa y carteles de
## victoria/derrota.

signal jugar_de_nuevo
signal ir_al_menu

const COLOR_TEXTO := Color(0.95, 0.92, 0.8)
## Bronce envejecido: el color de las líneas del panel y de la brújula.
const COLOR_BRONCE := Color(0.8, 0.65, 0.38)
## Segundos que los botones del cartel final tardan en poder apretarse.
const ESPERA_BOTONES_FINAL := 1.0
## Dibuja solo la silueta del icono, de un color (para el arma, en bronce).
const SILUETA := "shader_type canvas_item;
uniform vec4 color : source_color = vec4(1.0);
void fragment() {
	COLOR = vec4(color.rgb, texture(TEXTURE, UV).a * color.a);
}"
const IMAGEN_GANASTE := preload("res://assets/graficos/final_ganaste.jpg")
const IMAGEN_PERDISTE := preload("res://assets/graficos/final_perdiste.jpg")
const ICONO_CORAZON := preload("res://assets/graficos/hud_corazon.png")
const ICONO_CARTUCHO := preload("res://assets/graficos/hud_cartucho.png")
const ICONO_ESCOPETA := preload("res://assets/graficos/hud_escopeta.png")
const ICONO_MACHETE := preload("res://assets/graficos/hud_machete.png")
const ICONO_PICO := preload("res://assets/graficos/hud_pico.png")

var _jugador: Jugador
var _corazones: Corazones
var _nombre: Label
var _cartuchos: Cartuchos
var _mira: Mira
var _radar: Radar
var _puntos: Label
var _puntos_ganados: Label
var _puntos_final: Label
var _tabla_final: Control
var _icono_arma: TextureRect
var _oro: Label
var _aguante: ProgressBar
var _aviso: Label
var _barra_gorila: ProgressBar
var _caja_gorila: VBoxContainer
var _titulo_gorila: Label
var _pausa: Control
var _caja_pausa: Control
var _ajustes: PantallaAjustes
var _final: Control
var _imagen_final: TextureRect
var _titulo_final: Label
var _boton_final: Button
var _boton_menu_final: Button
var _tiempo_aviso := 0.0
var _rojo: ColorRect
## La ayuda de controles de la pausa (cambia si se juega con el control).
var _ayuda: Label
var _panel: Control

static var _fuente: SystemFont
## Pausa sola si la ventana pierde el foco. Las capturas automáticas abren
## ventanas que lo pierden a cada rato: lo apagan.
static var pausar_sin_foco := true


## Letra con remates para el panel de juego (la del sistema: Georgia en Mac).
static func fuente() -> Font:
	if _fuente == null:
		_fuente = SystemFont.new()
		_fuente.font_names = PackedStringArray([
			"Georgia", "Baskerville", "Times New Roman", "DejaVu Serif", "Liberation Serif", "serif",
		])
	return _fuente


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


func _notification(que: int) -> void:
	if (
		que == NOTIFICATION_APPLICATION_FOCUS_OUT and pausar_sin_foco
		and _final != null and not get_tree().paused and _puede_pausar()
	):
		_alternar_pausa()


## Con la partida terminada (muerto, o ya arriba del barco) no hay pausa: el
## cartel final aparecía encima del menú de pausa.
func _puede_pausar() -> bool:
	return not _final.visible and _jugador != null and _jugador.vivo and _jugador.controlable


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
	# En la pausa el aviso está escondido y su tiempo no corre (si no, al volver
	# ya no estaba).
	if _tiempo_aviso > 0.0 and not get_tree().paused:
		_tiempo_aviso -= delta
		_aviso.modulate.a = clampf(_tiempo_aviso, 0.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa") and (get_tree().paused or _puede_pausar()):
		_alternar_pausa()
		get_viewport().set_input_as_handled()
	# ○ en la pausa sigue jugando (con los Ajustes abiertos, los cierran ellos).
	elif event.is_action_pressed("ui_cancel") and get_tree().paused and _pausa.visible and _caja_pausa.visible:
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
		# El mismo clic no dispara (el jugador lee el botón por su cuenta).
		if is_instance_valid(_jugador):
			_jugador.no_disparar(0.2)


## La mira se ve jugando con el mouse: va al punto adonde iría el tiro y se
## pone roja si hay un animal en la mira.
func _mover_mira() -> void:
	var camara := get_viewport().get_camera_3d()
	var jugando := (
		_jugador != null and camara != null and _jugador.vivo and _jugador.controlable
		and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Controles.usando_joystick)
		and not get_tree().paused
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


## Para la escena del barco: se va todo lo de la partida y queda solo la imagen.
func ocultar_para_el_final() -> void:
	_panel.visible = false
	_radar.visible = false
	_aviso.visible = false


## La barra de vida del jefe (el gorila en la isla, el yeti en la montaña).
func mostrar_gorila(visible_ahora: bool, nombre := "Gorila gigante") -> void:
	_caja_gorila.visible = visible_ahora
	_titulo_gorila.text = nombre


func actualizar_gorila(vida: int, maxima: int) -> void:
	_barra_gorila.max_value = maxima
	_barra_gorila.value = vida


## Cartel final con el puntaje y el top 10 ("puesto" es el lugar que sacó en
## los récords, o -1 si no entró).
## "imagen": la de ganar de cada nivel (sin ella, la del barco de la isla).
func mostrar_final(gano: bool, puntos: int, puesto: int, imagen: Texture2D = null) -> void:
	var texto := "Hiciste %d puntos" % puntos
	if puesto == 0 and puntos > 0:
		texto += " · ¡Nuevo récord!"
	elif puesto > 0:
		texto += " · Puesto %d en los récords" % (puesto + 1)
	_puntos_final.text = texto
	for hijo in _tabla_final.get_children():
		hijo.queue_free()
	_tabla_final.add_child(Pantallas.tabla_records(Records.lista(), puesto))
	_imagen_final.texture = (imagen if imagen else IMAGEN_GANASTE) if gano else IMAGEN_PERDISTE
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
	# Corta el anterior: con dos seguidos, el primero borraba al segundo.
	if _tween_puntos:
		_tween_puntos.kill()
	_tween_puntos = create_tween()
	_tween_puntos.tween_interval(0.8)
	_tween_puntos.tween_property(_puntos_ganados, "modulate:a", 0.0, 0.6)


var _tween_puntos: Tween


func _actualizar() -> void:
	_corazones.cantidad = _jugador.corazones
	_corazones.queue_redraw()
	_puntos.text = str(_jugador.puntos)
	_cartuchos.cantidad = _jugador.balas
	_cartuchos.queue_redraw()
	var es_escopeta := _jugador.arma == Jugador.Arma.ESCOPETA
	var de_golpe := ICONO_PICO if _jugador.secundaria == "pico" else ICONO_MACHETE
	_icono_arma.texture = ICONO_ESCOPETA if es_escopeta else de_golpe
	_oro.visible = _jugador.tiene_oro


func _destello_rojo() -> void:
	_rojo.color.a = 0.35
	create_tween().tween_property(_rojo, "color:a", 0.0, 0.45)


func _alternar_pausa() -> void:
	var pausar := not get_tree().paused
	get_tree().paused = pausar
	_pausa.visible = pausar
	# El aviso de abajo tapaba la última línea de la ayuda.
	_aviso.visible = not pausar
	_ajustes.visible = false
	_caja_pausa.visible = true
	_capturar_mouse(not pausar)
	if pausar:
		_ayuda.text = _texto_controles()
		(_pausa.find_child("Seguir", true, false) as Button).grab_focus()


func _mostrar_ajustes() -> void:
	_caja_pausa.visible = false
	_ajustes.abrir()


func _cerrar_ajustes() -> void:
	_caja_pausa.visible = true
	(_pausa.find_child("Seguir", true, false) as Button).grab_focus()


func _mostrar_final(texto: String, color: Color) -> void:
	_titulo_final.text = texto
	_titulo_final.add_theme_color_override("font_color", color)
	_final.visible = true
	_capturar_mouse(false)
	_caja_gorila.visible = false
	# Espacio y Enter son disparar y agacharse, y también aceptan un botón:
	# quien venía apretándolos salteaba el cartel sin verlo. Los botones se
	# habilitan un momento después.
	_boton_final.disabled = true
	_boton_menu_final.disabled = true
	get_tree().create_timer(ESPERA_BOTONES_FINAL).timeout.connect(_habilitar_final)


func _habilitar_final() -> void:
	_boton_final.disabled = false
	_boton_menu_final.disabled = false
	_boton_final.grab_focus()


# --- Armado ----------------------------------------------------------------


func _armar_destello() -> void:
	_rojo = ColorRect.new()
	_rojo.color = Color(0.8, 0.0, 0.0, 0.0)
	_rojo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rojo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_rojo)


## Panel de arriba a la izquierda, sin marcos: nombre y puntos, corazones,
## una fila de cartuchos, y el arma con la línea de aguante. (Antes tenía
## rótulos — "Puntos:", "Escopeta (Q cambia)", "Aguante", "5 / 15" — e iconos
## grandes: ocupaba un cuarto de la pantalla y tapaba la selva.)
func _armar_panel() -> void:
	var panel := VBoxContainer.new()
	_panel = panel
	panel.position = Vector2(22, 14)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_constant_override("separation", 7)
	add_child(panel)
	var fila_nombre := HBoxContainer.new()
	fila_nombre.add_theme_constant_override("separation", 14)
	_nombre = _etiqueta_fina(18)
	fila_nombre.add_child(_nombre)
	_puntos = _etiqueta_fina(18)
	_puntos.add_theme_color_override("font_color", COLOR_BRONCE)
	fila_nombre.add_child(_puntos)
	_puntos_ganados = _etiqueta_fina(18)
	_puntos_ganados.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_puntos_ganados.modulate.a = 0.0
	fila_nombre.add_child(_puntos_ganados)
	panel.add_child(fila_nombre)
	_corazones = Corazones.new()
	_corazones.custom_minimum_size = Vector2(Reglas.CORAZONES_MAX * Corazones.PASO, Corazones.ALTO + 2.0)
	panel.add_child(_corazones)
	# Un cartucho de escopeta por cada bala (los que faltan, solo el contorno).
	_cartuchos = Cartuchos.new()
	_cartuchos.custom_minimum_size = Vector2(Reglas.BALAS_MAX * Cartuchos.PASO, Cartuchos.ALTO + 2.0)
	panel.add_child(_cartuchos)
	var fila_arma := HBoxContainer.new()
	fila_arma.add_theme_constant_override("separation", 12)
	_icono_arma = TextureRect.new()
	_icono_arma.custom_minimum_size = Vector2(70, 22)
	_icono_arma.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icono_arma.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var silueta := Shader.new()
	silueta.code = SILUETA
	var material := ShaderMaterial.new()
	material.shader = silueta
	material.set_shader_parameter("color", COLOR_BRONCE)
	_icono_arma.material = material
	fila_arma.add_child(_icono_arma)
	_aguante = _barra(Color(0.36, 0.66, 0.27), COLOR_BRONCE)
	_aguante.custom_minimum_size = Vector2(112, 6)
	_aguante.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_arma.add_child(_aguante)
	panel.add_child(fila_arma)
	# Solo el estado: qué hacer con el oro lo dice el aviso de abajo (antes
	# salían los dos carteles a la vez con casi el mismo texto).
	_oro = _etiqueta_fina(18, "Llevás el oro")
	_oro.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_oro.visible = false
	panel.add_child(_oro)


func _armar_radar() -> void:
	_radar = Radar.new()
	_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lado := Radar.TAMANO + Radar.MARGEN * 2.0
	_radar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_radar.offset_left = -lado - 10.0
	_radar.offset_right = -10.0
	_radar.offset_top = 6.0
	_radar.offset_bottom = 6.0 + lado
	add_child(_radar)


func _armar_aviso() -> void:
	_aviso = _etiqueta_fina(24)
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
	_caja_gorila.add_theme_constant_override("separation", 5)
	var titulo := _etiqueta_fina(18, "Gorila gigante")
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caja_gorila.add_child(titulo)
	_titulo_gorila = titulo
	_barra_gorila = _barra(Color(0.7, 0.14, 0.1), COLOR_BRONCE)
	_barra_gorila.custom_minimum_size = Vector2(360, 10)
	_caja_gorila.add_child(_barra_gorila)
	_caja_gorila.visible = false
	add_child(_caja_gorila)


func _armar_pausa() -> void:
	_pausa = _pantalla_oscura()
	var caja := _caja_centrada(_pausa)
	_caja_pausa = caja
	caja.add_child(_titulo("Pausa", COLOR_TEXTO))
	var seguir := _boton("Seguir", _alternar_pausa)
	seguir.name = "Seguir"
	caja.add_child(seguir)
	caja.add_child(_boton("Ajustes", _mostrar_ajustes))
	caja.add_child(_confirmar("Reiniciar", jugar_de_nuevo.emit))
	caja.add_child(_confirmar("Volver al menú", ir_al_menu.emit))
	caja.add_child(_confirmar("Salir del juego", get_tree().quit))
	_ayuda = _etiqueta(18, _texto_controles())
	caja.add_child(_ayuda)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pausa.add_child(centro)
	_ajustes = PantallaAjustes.new()
	_ajustes.visible = false
	_ajustes.cerrada.connect(_cerrar_ajustes)
	centro.add_child(_ajustes)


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
	_boton_menu_final = _boton("Volver al menú", ir_al_menu.emit)
	caja.add_child(_boton_menu_final)


## Barra fina con un filo de 1 px del color del borde.
## Botón que pide un segundo toque: estas acciones pierden la partida en curso.
func _confirmar(texto: String, al_confirmar: Callable) -> Button:
	var boton := _boton(texto, func() -> void: pass)
	boton.pressed.connect(
		func() -> void:
			if boton.text == texto:
				boton.text = "¿Seguro? Tocá de nuevo"
			else:
				al_confirmar.call()
	)
	# Si se va a otro botón, vuelve a su texto.
	boton.focus_exited.connect(func() -> void: boton.text = texto)
	boton.visibility_changed.connect(func() -> void: boton.text = texto)
	return boton


func _barra(color: Color, borde: Color) -> ProgressBar:
	var barra := ProgressBar.new()
	barra.show_percentage = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.0, 0.0, 0.0, 0.45)
	fondo.set_corner_radius_all(3)
	fondo.set_border_width_all(1)
	fondo.border_color = Color(borde, 0.75)
	var relleno := StyleBoxFlat.new()
	relleno.bg_color = color
	relleno.set_corner_radius_all(3)
	relleno.set_border_width_all(1)
	relleno.border_color = Color(0.0, 0.0, 0.0, 0.0)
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
	caja.add_theme_constant_override("separation", 12)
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


## Texto del panel de juego: letra con remates, más chica y con borde fino.
func _etiqueta_fina(tamano: int, texto := "") -> Label:
	var etiqueta := _etiqueta(tamano, texto)
	etiqueta.add_theme_font_override("font", fuente())
	etiqueta.add_theme_constant_override("outline_size", 4)
	return etiqueta


## Con teclado o con el control de PS5, según lo último que se tocó.
static func _texto_controles() -> String:
	return Controles.texto_controles()


## Corazones dibujados a mano (no dependen de que la fuente tenga el símbolo).
class Corazones:
	extends Control

	const ALTO := 22.0
	const PASO := 30.0

	var cantidad := 3

	func _draw() -> void:
		var ancho := ALTO * ICONO_CORAZON.get_width() / ICONO_CORAZON.get_height()
		for i in Reglas.CORAZONES_MAX:
			# Los que faltan, apagados y en gris. Los llenos, un rojo más
			# profundo que el del icono (de gema, no de caramelo).
			var color := Color(0.86, 0.78, 0.78) if i < cantidad else Color(0.2, 0.2, 0.2, 0.6)
			draw_texture_rect(ICONO_CORAZON, Rect2(Vector2(1 + i * PASO, 1), Vector2(ancho, ALTO)), false, color)


## Un cartucho de escopeta por bala; de los que faltan queda el contorno.
class Cartuchos:
	extends Control

	const PASO := 13.0
	const ALTO := 22.0

	var cantidad := 0

	func _draw() -> void:
		var ancho := ALTO * ICONO_CARTUCHO.get_width() / ICONO_CARTUCHO.get_height()
		for i in Reglas.BALAS_MAX:
			var lugar := Rect2(Vector2(1.0 + i * PASO, 1.0), Vector2(ancho, ALTO))
			if i < cantidad:
				draw_texture_rect(ICONO_CARTUCHO, lugar, false, Color(0.92, 0.86, 0.84))
			else:
				# Sin balas, los contornos van en rojo (antes avisaba el "0 / 15").
				var borde := Color(1.0, 0.35, 0.25, 0.8) if cantidad == 0 else Color(COLOR_BRONCE, 0.45)
				draw_rect(lugar.grow(-1.0), Color(0.0, 0.0, 0.0, 0.25))
				draw_rect(lugar.grow(-1.0), borde, false, 1.0)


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

	const TAMANO := 108.0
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
		# Un aro fino de bronce y un fondo apenas oscuro: los puntos se leen
		# sin que el disco tape la selva.
		draw_circle(centro, radio, Color(0.0, 0.0, 0.0, 0.3))
		draw_arc(centro, radio * 0.5, 0.0, TAU, 48, Color(COLOR_BRONCE, 0.2), 1.0, true)
		draw_arc(centro, radio, 0.0, TAU, 64, Color(COLOR_BRONCE, 0.9), 1.5, true)
		if jugador == null:
			return
		_orientar()
		_letras(centro, radio)
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			if enemigo.esta_vivo():
				_punto(centro, radio, enemigo)
		draw_colored_polygon(
			PackedVector2Array([centro + Vector2(0, -6), centro + Vector2(-4, 4), centro + Vector2(4, 4)]),
			COLOR_TEXTO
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

	## La N, en bronce; los otros tres rumbos, una rayita en el aro.
	func _letras(centro: Vector2, radio: float) -> void:
		var fuente := Hud.fuente()
		var tamano := 13
		for letra in PUNTOS_CARDINALES:
			var rumbo := _en_radar(PUNTOS_CARDINALES[letra])
			if letra != "N":
				draw_line(centro + rumbo * (radio - 6.0), centro + rumbo * radio, Color(COLOR_BRONCE, 0.9), 1.5, true)
				continue
			var lugar := centro + rumbo * (radio - 10.0)
			var medida := fuente.get_string_size(letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano)
			var base := lugar + Vector2(-medida.x * 0.5, (fuente.get_ascent(tamano) - fuente.get_descent(tamano)) * 0.5)
			draw_string_outline(fuente, base, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano, 4, SOMBRA)
			draw_string(fuente, base, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano, COLOR_BRONCE)

	func _punto(centro: Vector2, radio: float, enemigo: Enemigo) -> void:
		var hasta := (enemigo.global_position - jugador.global_position) * Vector3(1, 0, 1)
		if hasta.length() > ALCANCE:
			return
		var lugar := centro + _en_radar(hasta) / ALCANCE * (radio - 4.0)
		# Los jefes, con el punto grande (antes solo el gorila).
		var tamano := 5.5 if enemigo is Gorila or enemigo is Jefe or enemigo is Elefante or enemigo is Yeti else 2.8
		draw_circle(lugar, tamano + 1.2, SOMBRA)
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
		var base := centro + direccion * (radio - 6.0)
		var muesca := centro + direccion * (radio - 1.5)
		var punta := centro + direccion * (radio + MARGEN - 3.0)
		for borde in [true, false]:
			var extra := 2.0 if borde else 0.0
			var flecha := PackedVector2Array(
				[
					punta + direccion * extra,
					base + costado * (5.5 + extra) - direccion * extra,
					muesca - direccion * extra,
					base - costado * (5.5 + extra) - direccion * extra,
				]
			)
			draw_colored_polygon(flecha, SOMBRA if borde else ORO)
