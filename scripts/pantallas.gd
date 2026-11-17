class_name Pantallas
extends RefCounted
## Piezas comunes de las pantallas de menú.

const COLOR_TEXTO := Color(0.95, 0.92, 0.8)
const COLOR_TITULO := Color(1.0, 0.8, 0.3)
const FONDO_MENU := preload("res://assets/graficos/fondo_menu.jpg")


static func fondo_selva(padre: Control) -> void:
	padre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	padre.add_child(imagen_de_fondo(FONDO_MENU, 0.35))


## Una imagen que cubre toda la pantalla, oscurecida para que se lea el texto
## de encima.
static func imagen_de_fondo(textura: Texture2D, oscuridad: float) -> Control:
	var fondo := TextureRect.new()
	fondo.texture = textura
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sombra := ColorRect.new()
	sombra.color = Color(0.0, 0.0, 0.0, oscuridad)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_child(sombra)
	return fondo


static func caja_centrada(padre: Control) -> VBoxContainer:
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	padre.add_child(centro)
	var caja := VBoxContainer.new()
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 18)
	centro.add_child(caja)
	return caja


static func titulo(texto: String, tamano: int) -> Label:
	var etiqueta := texto_simple(texto, tamano)
	etiqueta.add_theme_color_override("font_color", COLOR_TITULO)
	return etiqueta


static func texto(contenido: String, tamano: int) -> Label:
	return texto_simple(contenido, tamano)


static func texto_simple(contenido: String, tamano: int) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = contenido
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.add_theme_color_override("font_color", COLOR_TEXTO)
	etiqueta.add_theme_color_override("font_outline_color", Color.BLACK)
	etiqueta.add_theme_constant_override("outline_size", 8)
	return etiqueta


static func boton(texto_boton: String, al_tocar: Callable) -> Button:
	var nuevo := Button.new()
	nuevo.text = texto_boton
	nuevo.custom_minimum_size = Vector2(320, 60)
	nuevo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	nuevo.add_theme_font_size_override("font_size", 28)
	nuevo.pressed.connect(al_tocar)
	return nuevo


static func espacio(alto: float) -> Control:
	var hueco := Control.new()
	hueco.custom_minimum_size = Vector2(0, alto)
	return hueco


## Tabla de los mejores puntajes. "destacar" es la fila a resaltar (-1: ninguna).
static func tabla_records(records: Array, destacar := -1) -> Control:
	if records.is_empty():
		return texto("Todavía no hay récords", 22)
	var tabla := GridContainer.new()
	tabla.columns = 4
	tabla.add_theme_constant_override("h_separation", 28)
	tabla.add_theme_constant_override("v_separation", 2)
	for encabezado in ["#", "Nombre", "Puntos", ""]:
		tabla.add_child(_celda(encabezado, COLOR_TITULO))
	for i in records.size():
		var record: Dictionary = records[i]
		var color := Color(1.0, 0.85, 0.3) if i == destacar else COLOR_TEXTO
		tabla.add_child(_celda("%d" % (i + 1), color))
		tabla.add_child(_celda(str(record.get("nombre", "?")), color))
		tabla.add_child(_celda("%d" % int(record.get("puntos", 0)), color))
		tabla.add_child(_celda("ganó" if record.get("gano", false) else "", color))
	return tabla


static func _celda(contenido: String, color: Color) -> Label:
	var celda := texto_simple(contenido, 20)
	celda.add_theme_color_override("font_color", color)
	celda.add_theme_constant_override("outline_size", 6)
	return celda
