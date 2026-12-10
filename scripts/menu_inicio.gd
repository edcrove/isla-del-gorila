extends Control
## Pantalla de inicio: nombre del juego, "Jugar", los récords y los ajustes.

var _records: Control
var _ajustes: PantallaAjustes
var _creditos: PantallaCreditos
var _jugar: Button
## Solo si hay una partida guardada.
var _continuar: Button
## Título y botones: se ocultan mientras están abiertos los ajustes.
var _contenido: Control
var _pantalla_completa: Button
var _sonido: Button
## El botón que tenía el foco al abrir Ajustes o Créditos.
var _foco_antes: Control


func _ready() -> void:
	Pantallas.fondo_selva(self)
	var caja := Pantallas.caja_centrada(self)
	_contenido = caja
	caja.add_child(Pantallas.titulo("La Isla del Gorila", 76))
	caja.add_child(Pantallas.texto("Cruzá la selva, vencé al gorila y escapá con el tesoro", 24))
	caja.add_child(Pantallas.espacio(24))
	# Los botones a la izquierda; los récords se abren a su derecha,
	# así no se salen de la pantalla por abajo.
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 48)
	caja.add_child(fila)
	var botones := VBoxContainer.new()
	botones.add_theme_constant_override("separation", 12)
	fila.add_child(botones)
	# Con una partida guardada (se guarda al llegar a la montaña), se puede
	# seguir desde ahí sin pasar otra vez por la isla.
	if Partida.hay_guardado():
		_continuar = Pantallas.boton("Continuar", Partida.continuar)
		botones.add_child(_continuar)
	_jugar = Pantallas.boton("Jugar", Partida.ir_a.bind(Partida.ESCENA_SELECCION))
	botones.add_child(_jugar)
	botones.add_child(Pantallas.boton("Récords", _mostrar_records))
	botones.add_child(Pantallas.boton("Ajustes", _mostrar_ajustes))
	botones.add_child(Pantallas.boton("Créditos", _mostrar_creditos))
	# La tecla entre paréntesis solo con teclado: con el control se aprietan con ✕.
	_pantalla_completa = Pantallas.boton("", Controles.alternar_pantalla_completa)
	_sonido = Pantallas.boton("", Sonido.alternar_silencio)
	_nombrar_botones(Controles.usando_joystick)
	Controles.control_cambiado.connect(_nombrar_botones)
	botones.add_child(_pantalla_completa)
	botones.add_child(_sonido)
	botones.add_child(Pantallas.boton("Salir", get_tree().quit))
	(_continuar if _continuar else _jugar).grab_focus()
	_records = Pantallas.tabla_records(Records.lista())
	_records.visible = false
	_records.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(_records)
	# Los ajustes van solos en el medio de la pantalla (al costado de los
	# botones, con el título arriba, se salían por abajo).
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)
	_ajustes = PantallaAjustes.new()
	_ajustes.visible = false
	_ajustes.cerrada.connect(_cerrar_ajustes)
	centro.add_child(_ajustes)
	_creditos = PantallaCreditos.new()
	_creditos.visible = false
	_creditos.cerrada.connect(_cerrar_ajustes)
	centro.add_child(_creditos)
	Sonido.musica("menu")
	Sonido.ambiente("")
	ModeloHumano.precalentar(self)


func _nombrar_botones(joystick: bool) -> void:
	_pantalla_completa.text = "Pantalla completa" if joystick else "Pantalla completa (F)"
	_sonido.text = "Sonido sí/no" if joystick else "Sonido sí/no (M)"


func _mostrar_records() -> void:
	_records.visible = not _records.visible


func _mostrar_ajustes() -> void:
	_foco_antes = get_viewport().gui_get_focus_owner()
	_records.visible = false
	_contenido.visible = false
	_ajustes.abrir()


func _mostrar_creditos() -> void:
	_foco_antes = get_viewport().gui_get_focus_owner()
	_records.visible = false
	_contenido.visible = false
	_creditos.abrir()


## Vuelve el foco al botón que abrió Ajustes o Créditos (con el control, antes
## saltaba siempre a "Jugar").
func _cerrar_ajustes() -> void:
	_contenido.visible = true
	if is_instance_valid(_foco_antes) and _foco_antes.is_visible_in_tree():
		_foco_antes.grab_focus()
	else:
		_jugar.grab_focus()
