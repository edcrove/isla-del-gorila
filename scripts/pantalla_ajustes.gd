class_name PantallaAjustes
extends PanelContainer
## Ajustes del juego, en pestañas. Se abre desde el menú de inicio y desde la
## pausa. Cada cambio se guarda al instante (ver Ajustes).
## Pestaña Juego: dificultad (cuántos animales, corazones y balas hay en los
## tres niveles, ver Dificultad), cuántos atacan a la vez y corazones en el
## camino. Valen para la próxima partida: cada nivel se arma al empezar.
## Pestaña Gráficos: calidad baja, media o alta (ver Calidad).
## Pestaña Sonido: volumen de la música y de los efectos.
## Pestaña Controles: sensibilidad del mouse e invertir el eje vertical.

signal cerrada

const NOMBRES_NUMEROS := {
	"atacan_a_la_vez": "Animales que atacan a la vez",
	"corazones_camino": "Corazones en el camino",
}

## Un selector por especie y uno por cada número de Ajustes.NUMEROS.
var _numeros := {}
var _dificultad: OptionButton
var _calidad: OptionButton
var _invertir: CheckButton
var _pestanas: TabContainer
var _volver: Button


func _ready() -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.03, 0.05, 0.04, 0.88)
	estilo.border_color = Color(0.8, 0.65, 0.38, 0.7)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(22)
	add_theme_stylebox_override("panel", estilo)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	add_child(caja)
	caja.add_child(Pantallas.titulo("Ajustes", 40))
	_pestanas = TabContainer.new()
	_pestanas.add_theme_font_size_override("font_size", 22)
	_pestanas.custom_minimum_size = Vector2(560, 0)
	caja.add_child(_pestanas)
	agregar_pestana("Juego", _armar_juego())
	agregar_pestana("Gráficos", _armar_graficos())
	agregar_pestana("Sonido", _armar_sonido())
	agregar_pestana("Controles", _armar_controles())
	_volver = Pantallas.boton("Volver", cerrar)
	caja.add_child(_volver)


## Suma una pestaña (las de gráficos, sonido y controles se agregan así).
func agregar_pestana(nombre: String, contenido: Control) -> void:
	var margen := MarginContainer.new()
	margen.name = nombre
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 16)
	margen.add_child(contenido)
	_pestanas.add_child(margen)


func abrir() -> void:
	visible = true
	_volver.grab_focus()


func cerrar() -> void:
	visible = false
	cerrada.emit()


## Con el control: ○ vuelve y L1 / R1 cambian de pestaña (las flechas
## recorren lo de adentro).
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel"):
		cerrar()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pestana_anterior") or event.is_action_pressed("pestana_siguiente"):
		if event.is_action_pressed("pestana_anterior"):
			_pestanas.select_previous_available()
		else:
			_pestanas.select_next_available()
		_pestanas.get_tab_bar().grab_focus()
		get_viewport().set_input_as_handled()


func _armar_juego() -> Control:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	var tabla := GridContainer.new()
	tabla.columns = 2
	tabla.add_theme_constant_override("h_separation", 24)
	tabla.add_theme_constant_override("v_separation", 8)
	caja.add_child(tabla)
	tabla.add_child(Pantallas.texto("Dificultad", 22))
	_dificultad = OptionButton.new()
	for nombre: String in Dificultad.NOMBRES:
		_dificultad.add_item(nombre)
	_dificultad.selected = Ajustes.numero("dificultad")
	_dificultad.item_selected.connect(func(elegida: int) -> void: Ajustes.guardar_numero("dificultad", elegida))
	tabla.add_child(_dificultad)
	var explica := Pantallas.texto("Fácil: la mitad de los animales, 50 % más de corazones y balas, y los jefes con la mitad de vida.\nDifícil: el doble de animales, 30 % menos de corazones y balas, y jefes más rápidos que avisan menos.", 16)
	explica.modulate.a = 0.75
	for clave: String in NOMBRES_NUMEROS:
		var dato: Dictionary = Ajustes.NUMEROS[clave]
		_numeros[clave] = _fila(
			tabla, NOMBRES_NUMEROS[clave], Ajustes.numero(clave), dato["minimo"], dato["maximo"],
			_guardar_numero.bind(clave)
		)
	caja.add_child(explica)
	var nota := Pantallas.texto("Valen para la próxima partida", 18)
	nota.modulate.a = 0.75
	caja.add_child(nota)
	caja.add_child(Pantallas.boton("Restaurar valores por defecto", _restaurar_juego))
	return caja


func _armar_graficos() -> Control:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 24)
	caja.add_child(fila)
	var etiqueta := Pantallas.texto("Calidad", 24)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(etiqueta)
	_calidad = OptionButton.new()
	_calidad.add_theme_font_size_override("font_size", 24)
	_calidad.get_popup().add_theme_font_size_override("font_size", 24)
	_calidad.custom_minimum_size = Vector2(180, 0)
	for nombre: String in Calidad.NOMBRES:
		_calidad.add_item(nombre)
	_calidad.selected = Calidad.nivel()
	_calidad.item_selected.connect(_guardar_calidad)
	fila.add_child(_calidad)
	var nota := Pantallas.texto(
		"Si el juego va a los saltos, probá Media o Baja:\nmenos resolución, menos sombras y menos plantas.\nLa cantidad de plantas cambia en la próxima partida.", 18
	)
	nota.modulate.a = 0.75
	caja.add_child(nota)
	return caja


func _armar_sonido() -> Control:
	var tabla := GridContainer.new()
	tabla.columns = 2
	tabla.add_theme_constant_override("h_separation", 24)
	tabla.add_theme_constant_override("v_separation", 14)
	_numeros["volumen_musica"] = _deslizador(tabla, "Música", "volumen_musica", Sonido.aplicar_ajustes)
	_numeros["volumen_efectos"] = _deslizador(tabla, "Efectos", "volumen_efectos", Sonido.aplicar_ajustes)
	return tabla


func _armar_controles() -> Control:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	var tabla := GridContainer.new()
	tabla.columns = 2
	tabla.add_theme_constant_override("h_separation", 24)
	caja.add_child(tabla)
	_numeros["sensibilidad"] = _deslizador(tabla, "Sensibilidad de la cámara", "sensibilidad", _aplicar_controles)
	_invertir = CheckButton.new()
	_invertir.text = "Invertir el eje vertical"
	_invertir.add_theme_font_size_override("font_size", 24)
	_invertir.button_pressed = Ajustes.numero("invertir_vertical") == 1
	_invertir.toggled.connect(_guardar_invertir)
	caja.add_child(_invertir)
	var nota := Pantallas.texto(
		"Vale para el mouse y para la palanca derecha del control.\nSin mouse: Z y X, o coma y punto, giran la cámara.", 18
	)
	nota.modulate.a = 0.75
	caja.add_child(nota)
	return caja


## Un renglón "nombre: barra de 0 (o 1) a 10" que guarda y aplica al moverla.
func _deslizador(tabla: GridContainer, nombre: String, clave: String, aplicar: Callable) -> HSlider:
	var etiqueta := Pantallas.texto(nombre, 24)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabla.add_child(etiqueta)
	var dato: Dictionary = Ajustes.NUMEROS[clave]
	var barra := HSlider.new()
	barra.min_value = dato["minimo"]
	barra.max_value = dato["maximo"]
	barra.step = 1
	barra.value = Ajustes.numero(clave)
	barra.custom_minimum_size = Vector2(260, 32)
	barra.value_changed.connect(
		func(valor: float) -> void:
			Ajustes.guardar_numero(clave, int(valor))
			aplicar.call()
	)
	tabla.add_child(barra)
	return barra


func _guardar_invertir(si: bool) -> void:
	Ajustes.guardar_numero("invertir_vertical", 1 if si else 0)
	_aplicar_controles()


func _aplicar_controles() -> void:
	for camara in get_tree().get_nodes_in_group("camara_de_juego"):
		(camara as CamaraSeguimiento).aplicar_ajustes()


func _guardar_calidad(elegida: int) -> void:
	Ajustes.guardar_numero("calidad", elegida)
	Calidad.aplicar(get_tree())


## Un renglón "nombre: número" de la tabla; devuelve el selector.
func _fila(tabla: GridContainer, nombre: String, valor: int, minimo: int, maximo: int, al_cambiar: Callable) -> SpinBox:
	var etiqueta := Pantallas.texto(nombre, 24)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabla.add_child(etiqueta)
	var numero := SpinBox.new()
	numero.min_value = minimo
	numero.max_value = maximo
	numero.value = valor
	numero.custom_minimum_size = Vector2(130, 0)
	numero.get_line_edit().add_theme_font_size_override("font_size", 24)
	numero.value_changed.connect(al_cambiar.unbind(1))
	numero.get_line_edit().gui_input.connect(_cambiar_con_el_control.bind(numero))
	tabla.add_child(numero)
	return numero


## Con el control, izquierda y derecha bajan o suben el número (con el
## teclado mueven el cursor del texto, como siempre).
func _cambiar_con_el_control(event: InputEvent, numero: SpinBox) -> void:
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return
	if event.is_action_pressed("ui_left"):
		numero.value -= numero.step
	elif event.is_action_pressed("ui_right"):
		numero.value += numero.step
	else:
		return
	numero.get_line_edit().accept_event()


func _guardar_numero(clave: String) -> void:
	Ajustes.guardar_numero(clave, int(_numeros[clave].value))


func _restaurar_juego() -> void:
	Ajustes.restaurar_juego()
	_dificultad.selected = Ajustes.NUMEROS["dificultad"]["defecto"]
	# Solo los de la pestaña Juego: la música, los efectos y la cámara quedan
	# como estaban (antes volvían también a su valor de fábrica).
	for clave: String in _numeros:
		if clave in Ajustes.NUMEROS_DE_JUEGO:
			_numeros[clave].value = Ajustes.NUMEROS[clave]["defecto"]
