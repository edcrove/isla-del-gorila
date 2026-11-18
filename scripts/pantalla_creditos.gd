class_name PantallaCreditos
extends PanelContainer
## Créditos: quién hizo cada cosa que usa el juego y con qué licencia. Sale de
## CREDITOS.md (el mismo archivo del repo, que va dentro del juego exportado),
## así no hay dos listas que mantener. Varios assets son CC-BY: piden crédito.

signal cerrada

const ARCHIVO := "res://CREDITOS.md"

var _volver: Button


func _ready() -> void:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.03, 0.05, 0.04, 0.92)
	estilo.border_color = Color(0.8, 0.65, 0.38, 0.7)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(22)
	add_theme_stylebox_override("panel", estilo)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 12)
	add_child(caja)
	caja.add_child(Pantallas.titulo("Créditos", 40))
	caja.add_child(Pantallas.texto("Idea de Nicolás y Valentina", 24))
	var rollo := ScrollContainer.new()
	rollo.custom_minimum_size = Vector2(900, 380)
	rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caja.add_child(rollo)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	rollo.add_child(lista)
	for credito in leer():
		var renglon := Pantallas.texto("%s — %s (%s)" % [credito["que"], credito["autor"], credito["licencia"]], 16)
		renglon.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		renglon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		renglon.add_theme_constant_override("outline_size", 3)
		lista.add_child(renglon)
	_volver = Pantallas.boton("Volver", cerrar)
	caja.add_child(_volver)


func abrir() -> void:
	visible = true
	_volver.grab_focus()


func cerrar() -> void:
	visible = false
	cerrada.emit()


## [{que, autor, licencia}] de las tablas de CREDITOS.md.
static func leer() -> Array:
	var creditos: Array = []
	if not FileAccess.file_exists(ARCHIVO):
		return creditos
	for linea in FileAccess.get_file_as_string(ARCHIVO).split("\n"):
		if not linea.begins_with("|"):
			continue
		var celdas := linea.trim_prefix("|").split("|")
		if celdas.size() < 3:
			continue
		var que := celdas[0].strip_edges()
		var licencia := celdas[2].strip_edges()
		# Se saltean los encabezados y la línea de guiones de cada tabla.
		if que.begins_with("-") or que.begins_with(":") or licencia.to_lower() == "licencia":
			continue
		creditos.append({"que": que.replace("`", ""), "autor": celdas[1].strip_edges(), "licencia": licencia})
	return creditos
