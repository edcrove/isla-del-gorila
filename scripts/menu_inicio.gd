extends Control
## Pantalla de inicio: nombre del juego, "Jugar", los récords y cuántos
## animales hay en la isla.

const NOMBRES_ANIMALES := {"serpiente": "Serpientes", "pantera": "Panteras", "cocodrilo": "Cocodrilos"}

var _records: Control
var _animales: Control
## Un selector de cantidad por especie.
var _numeros := {}


func _ready() -> void:
	Pantallas.fondo_selva(self)
	var caja := Pantallas.caja_centrada(self)
	caja.add_child(Pantallas.titulo("La Isla del Gorila", 76))
	caja.add_child(Pantallas.texto("Cruzá la selva, vencé al gorila y escapá con el tesoro", 24))
	caja.add_child(Pantallas.espacio(24))
	# Los botones a la izquierda; récords y animales se abren a su derecha,
	# así no se salen de la pantalla por abajo.
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 48)
	caja.add_child(fila)
	var botones := VBoxContainer.new()
	botones.add_theme_constant_override("separation", 18)
	fila.add_child(botones)
	var jugar := Pantallas.boton("Jugar", Partida.ir_a.bind(Partida.ESCENA_SELECCION))
	botones.add_child(jugar)
	botones.add_child(Pantallas.boton("Récords", _mostrar_records))
	botones.add_child(Pantallas.boton("Animales", _mostrar_animales))
	botones.add_child(Pantallas.boton("Pantalla completa (F)", Controles.alternar_pantalla_completa))
	botones.add_child(Pantallas.boton("Sonido sí/no (M)", Sonido.alternar_silencio))
	botones.add_child(Pantallas.boton("Salir", get_tree().quit))
	jugar.grab_focus()
	_records = Pantallas.tabla_records(Records.lista())
	_records.visible = false
	_records.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(_records)
	_animales = _armar_animales()
	_animales.visible = false
	_animales.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(_animales)
	Sonido.musica("menu")
	Sonido.ambiente("")
	ModeloHumano.precalentar(self)


func _mostrar_records() -> void:
	_records.visible = not _records.visible
	_animales.visible = false


func _mostrar_animales() -> void:
	_animales.visible = not _animales.visible
	_records.visible = false


## Cuántos animales de cada especie hay en la isla. Cada cambio se guarda.
func _armar_animales() -> Control:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 12)
	var tabla := GridContainer.new()
	tabla.columns = 2
	tabla.add_theme_constant_override("h_separation", 24)
	tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	caja.add_child(tabla)
	var cantidades := Ajustes.animales()
	for especie: String in NOMBRES_ANIMALES:
		tabla.add_child(Pantallas.texto(NOMBRES_ANIMALES[especie], 26))
		var numero := SpinBox.new()
		numero.min_value = 0
		numero.max_value = Ajustes.MAXIMO_POR_ESPECIE
		numero.value = cantidades[especie]
		numero.custom_minimum_size = Vector2(140, 0)
		numero.get_line_edit().add_theme_font_size_override("font_size", 26)
		numero.value_changed.connect(_guardar_animales.unbind(1))
		tabla.add_child(numero)
		_numeros[especie] = numero
	caja.add_child(Pantallas.boton("Restaurar valores por defecto", _restaurar_animales))
	return caja


func _guardar_animales() -> void:
	var cantidades := {}
	for especie: String in _numeros:
		cantidades[especie] = int(_numeros[especie].value)
	Ajustes.guardar_animales(cantidades)


func _restaurar_animales() -> void:
	Ajustes.restaurar_animales()
	for especie: String in _numeros:
		_numeros[especie].value = Ajustes.ANIMALES_POR_DEFECTO[especie]
