extends Node
## Datos que pasan de una pantalla a otra (autoload "Partida").

enum Personaje { NENA, VARON }

const ESCENA_MENU := "res://escenas/menu_inicio.tscn"
const ESCENA_SELECCION := "res://escenas/seleccion.tscn"
const ESCENA_ISLA := "res://escenas/isla.tscn"

var personaje := Personaje.NENA
var nombre := "Explorador"
## Personajes que el menú armó y dibujó de antemano (ModeloHumano.precalentar):
## se guardan hasta que la selección arma los suyos, para que sus mallas y
## texturas sigan cargadas al cambiar de escena.
var reserva_personajes: Array = []
var personajes_precalentados := false
## El cartel de carga, mientras se está armando la isla.
var cargando: CanvasLayer


## Cambia de pantalla. La isla tarda un par de segundos en armarse: antes se
## muestra un cartel, así no parece que el juego se colgó.
func ir_a(escena: String) -> void:
	get_tree().paused = false
	if escena != ESCENA_ISLA or DisplayServer.get_name() == "headless":
		get_tree().change_scene_to_file.call_deferred(escena)
		return
	if cargando != null:
		return
	cargando = _cartel_de_carga()
	# Dos cuadros para que el cartel llegue a dibujarse antes de trabarse armando la isla.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(escena)
	await get_tree().process_frame
	await get_tree().process_frame
	cargando.queue_free()
	cargando = null


func _cartel_de_carga() -> CanvasLayer:
	var capa := CanvasLayer.new()
	capa.layer = 90
	var fondo := Pantallas.imagen_de_fondo(Pantallas.FONDO_MENU, 0.7)
	capa.add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(centro)
	centro.add_child(Pantallas.titulo("Cruzando a la isla…", 48))
	add_child(capa)
	return capa
