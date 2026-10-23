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
	_nena = _tarjeta("Nena", Color(0.75, 0.35, 0.15), grupo)
	_varon = _tarjeta("Varón", Color(0.15, 0.35, 0.6), grupo)
	fila.add_child(_nena)
	fila.add_child(_varon)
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

	caja.add_child(Pantallas.boton("¡A la isla!", _empezar))
	caja.add_child(Pantallas.boton("Volver", Partida.ir_a.bind(Partida.ESCENA_MENU)))
	_nombre.grab_focus()


func _empezar() -> void:
	var es_nena := _nena.button_pressed
	Partida.personaje = Partida.Personaje.NENA if es_nena else Partida.Personaje.VARON
	var nombre := _nombre.text.strip_edges()
	if nombre.is_empty():
		nombre = "Exploradora" if es_nena else "Explorador"
	Partida.nombre = nombre
	Partida.ir_a(Partida.ESCENA_ISLA)


## Botón grande con un dibujito del personaje (caja gris).
func _tarjeta(texto: String, color: Color, grupo: ButtonGroup) -> Button:
	var boton := Button.new()
	boton.toggle_mode = true
	boton.button_group = grupo
	boton.custom_minimum_size = Vector2(220, 260)
	# El elegido queda con borde dorado.
	var elegido := StyleBoxFlat.new()
	elegido.bg_color = Color(0.15, 0.2, 0.12)
	elegido.border_color = Pantallas.COLOR_TITULO
	elegido.set_border_width_all(5)
	elegido.set_corner_radius_all(8)
	boton.add_theme_stylebox_override("pressed", elegido)
	boton.add_theme_stylebox_override("hover_pressed", elegido)
	var figura := Figura.new()
	figura.color = color
	figura.es_nena = texto == "Nena"
	figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	figura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boton.add_child(figura)
	var nombre := Pantallas.texto(texto, 30)
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nombre.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	nombre.grow_horizontal = Control.GROW_DIRECTION_BOTH
	nombre.offset_top = -52
	nombre.offset_bottom = -10
	boton.add_child(nombre)
	return boton


class Figura:
	extends Control

	var color := Color.WHITE
	var es_nena := true

	func _draw() -> void:
		var x := size.x / 2.0
		var piel := Color(0.85, 0.65, 0.5)
		var pelo := Color(0.25, 0.12, 0.05)
		draw_rect(Rect2(x - 38, 110, 76, 90), color)
		draw_circle(Vector2(x, 80), 32, piel)
		if es_nena:
			draw_circle(Vector2(x, 66), 30, pelo)
			draw_rect(Rect2(x + 22, 66, 14, 54), pelo)
			draw_circle(Vector2(x, 84), 24, piel)
		else:
			draw_rect(Rect2(x - 34, 46, 68, 20), Color(0.1, 0.4, 0.15))
			draw_rect(Rect2(x - 50, 60, 40, 8), Color(0.1, 0.4, 0.15))
