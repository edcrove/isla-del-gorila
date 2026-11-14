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


func ir_a(escena: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(escena)
