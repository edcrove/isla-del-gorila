class_name PantallaCreditos
extends PanelContainer
## Créditos: quién hizo cada cosa que usa el juego y con qué licencia. Sale de
## CREDITOS.md (el mismo archivo del repo, que va dentro del juego exportado),
## así no hay dos listas que mantener. Varios assets son CC-BY: piden crédito.

signal cerrada

const ARCHIVO := "res://CREDITOS.md"

## Píxeles por segundo que corre la lista con las flechas o el control.
const VELOCIDAD_ROLLO := 700.0

var _volver: Button
var _rollo: ScrollContainer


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
	_rollo = rollo
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	rollo.add_child(lista)
	for credito in leer():
		var texto := "%s — %s (%s)" % [credito["que"], credito["autor"], credito["licencia"]]
		# CC-BY pide nombrar la fuente: el enlace va al final del renglón.
		if credito["enlace"] != "":
			texto += " — " + credito["enlace"]
		var renglon := Pantallas.texto(texto, 16)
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


## ○ (o Esc) vuelve.
func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		cerrar()
		get_viewport().set_input_as_handled()


## Arriba y abajo (flechas, cruceta o palancas) recorren la lista: el único
## botón es Volver, así que no le roban el foco a nadie.
func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var paso := Input.get_axis("ui_up", "ui_down") + Input.get_axis("camara_arriba", "camara_abajo")
	if paso != 0.0:
		_rollo.scroll_vertical += int(clampf(paso, -1.0, 1.0) * VELOCIDAD_ROLLO * delta)


## [{que, autor, licencia, enlace}] de las tablas de CREDITOS.md ("enlace"
## vacío si la fila no tiene uno).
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
		var enlace := celdas[3].strip_edges() if celdas.size() > 3 else ""
		if not enlace.begins_with("http"):
			enlace = ""
		creditos.append({"que": que.replace("`", ""), "autor": celdas[1].strip_edges(), "licencia": licencia, "enlace": enlace})
	return creditos
