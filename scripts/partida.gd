extends Node
## Datos que pasan de una pantalla a otra (autoload "Partida").

enum Personaje { NENA, VARON }

const ESCENA_MENU := "res://escenas/menu_inicio.tscn"
const ESCENA_SELECCION := "res://escenas/seleccion.tscn"
const ESCENA_ISLA := "res://escenas/isla.tscn"
const ESCENA_MONTANA := "res://escenas/montana.tscn"
const ESCENA_SABANA := "res://escenas/sabana.tscn"
## Niveles 4 a 8 (ver NivelAbierto).
const ESCENA_DESIERTO := "res://escenas/desierto.tscn"
const ESCENA_BOSQUE := "res://escenas/bosque.tscn"
const ESCENA_ARTICO := "res://escenas/artico.tscn"
const ESCENA_VOLCAN := "res://escenas/volcan.tscn"
const ESCENA_AMAZONAS := "res://escenas/amazonas.tscn"
## Los niveles tardan un par de segundos en armarse: mientras tanto se muestra
## un cartel con este texto.
const CARTELES_DE_CARGA := {
	ESCENA_ISLA: "Cruzando a la isla…",
	ESCENA_MONTANA: "Navegando hacia la montaña…",
	ESCENA_SABANA: "Volando hacia la sabana…",
	ESCENA_DESIERTO: "Cruzando hacia el desierto…",
	ESCENA_BOSQUE: "Volando en globo hacia el bosque…",
	ESCENA_ARTICO: "Volando hacia el Ártico…",
	ESCENA_VOLCAN: "Navegando hacia la isla del volcán…",
	ESCENA_AMAZONAS: "Remontando el Amazonas…",
}
## Escena de cada nivel que se guarda al llegar.
const ESCENAS_GUARDADAS := {
	"isla": ESCENA_ISLA, "montana": ESCENA_MONTANA, "sabana": ESCENA_SABANA, "desierto": ESCENA_DESIERTO,
	"bosque": ESCENA_BOSQUE, "artico": ESCENA_ARTICO, "volcan": ESCENA_VOLCAN, "amazonas": ESCENA_AMAZONAS,
}
## El orden de los niveles que se guardan (el que sigue a cada uno).
const ORDEN := ["montana", "sabana", "desierto", "bosque", "artico", "volcan", "amazonas"]

var personaje := Personaje.NENA
var nombre := "Explorador"
## Personajes que el menú armó y dibujó de antemano (ModeloHumano.precalentar):
## se guardan hasta que la selección arma los suyos, para que sus mallas y
## texturas sigan cargadas al cambiar de escena.
var reserva_personajes: Array = []
var personajes_precalentados := false
## El cartel de carga, mientras se está armando un nivel.
var cargando: CanvasLayer
## Lo que el jugador trae del nivel anterior: "puntos", "corazones" y "balas".
## Vacío: empieza de cero.
var equipaje := {}
## Partida guardada al llegar a la montaña. Las pruebas y el bot usan otro
## archivo para no pisar la del jugador.
var ruta_guardado := "user://partida.json"
## El nivel cuya partida arranca en la entrada de la zona del jefe (el punto
## de control: ver punto_de_control), o "". Lo lee ese nivel al armarse.
var en_el_jefe := ""
## La última pantalla a la que se pidió ir.
var destino := ""
## Las pruebas lo apagan: queda anotado en "destino" a dónde se iba, sin
## cambiar de escena (reemplazaría a la prueba).
var cambia_escenas := true


## Cambia de pantalla. Un nivel tarda un par de segundos en armarse: antes se
## muestra un cartel, así no parece que el juego se colgó.
func ir_a(escena: String) -> void:
	get_tree().paused = false
	destino = escena
	if not cambia_escenas:
		return
	if not CARTELES_DE_CARGA.has(escena) or DisplayServer.get_name() == "headless":
		get_tree().change_scene_to_file.call_deferred(escena)
		return
	if cargando != null:
		return
	cargando = _cartel_de_carga(CARTELES_DE_CARGA[escena])
	# Dos cuadros para que el cartel llegue a dibujarse antes de trabarse armando el nivel.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(escena)
	await get_tree().process_frame
	await get_tree().process_frame
	cargando.queue_free()
	cargando = null


## El barco llegó a la montaña (nivel 2): lo que el jugador trae viaja con él y
## la partida queda guardada, para poder seguir desde acá otro día.
func llegar_a_la_montana(puntos: int, corazones: int, balas: int) -> void:
	_llegar_a("montana", puntos, corazones, balas)


## El helicóptero llegó a la sabana (nivel 3): lo mismo, con lo que el jugador
## trae de la montaña.
func llegar_a_la_sabana(puntos: int, corazones: int, balas: int) -> void:
	_llegar_a("sabana", puntos, corazones, balas)


## Del nivel 4 en adelante (ver NivelAbierto): lo mismo, a cualquier nivel.
func llegar_a(nivel: String, puntos: int, corazones: int, balas: int) -> void:
	_llegar_a(nivel, puntos, corazones, balas)


func _llegar_a(nivel: String, puntos: int, corazones: int, balas: int) -> void:
	en_el_jefe = ""
	_guardar(nivel, puntos, corazones, balas, false)
	ir_a(ESCENAS_GUARDADAS[nivel])


## El punto de control: al entrar a la zona del jefe queda guardado lo que el
## jugador trae en ese momento; si muere, "Jugar de nuevo" (o Continuar) lo
## deja ahí, en la entrada, sin volver a cruzar el nivel.
func punto_de_control(nivel: String, puntos: int, corazones: int, balas: int) -> void:
	_guardar(nivel, puntos, corazones, balas, true)


## Para el nivel al armarse: si arranca en la entrada de la zona del jefe.
## Vale una vez (se vuelve a anotar al seguir la partida guardada).
func arranca_en_el_jefe(nivel: String) -> bool:
	var si := en_el_jefe == nivel
	en_el_jefe = ""
	return si


func _guardar(nivel: String, puntos: int, corazones: int, balas: int, jefe: bool) -> void:
	equipaje = {"puntos": puntos, "corazones": corazones, "balas": balas}
	var datos := equipaje.duplicate()
	datos["nivel"] = nivel
	datos["personaje"] = personaje
	datos["nombre"] = nombre
	datos["jefe"] = jefe
	var archivo := FileAccess.open(ruta_guardado, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(datos, "\t"))


## Dónde quedó la partida guardada, para decirlo en el menú ("el volcán").
const LUGARES := {
	"isla": "la isla", "montana": "la montaña", "sabana": "la sabana", "desierto": "el desierto",
	"bosque": "el bosque", "artico": "el Ártico", "volcan": "el volcán", "amazonas": "el Amazonas",
}


func lugar_guardado() -> String:
	var datos := _leer_guardado()
	var lugar: String = LUGARES.get(datos.get("nivel", ""), "")
	if bool(datos.get("jefe", false)):
		lugar += ", frente al jefe"
	return lugar


func hay_guardado() -> bool:
	return not _leer_guardado().is_empty()


## Sigue la partida guardada: vuelve al inicio del nivel guardado (la montaña o
## la sabana) con el personaje,
## los puntos, los corazones y las balas con que llegó.
func continuar() -> void:
	var datos := _leer_guardado()
	if datos.is_empty():
		return
	personaje = clampi(int(datos.get("personaje", 0)), 0, Personaje.size() - 1) as Personaje
	nombre = str(datos.get("nombre", nombre))
	equipaje = {
		"puntos": maxi(int(datos.get("puntos", 0)), 0),
		"corazones": clampi(int(datos.get("corazones", Reglas.CORAZONES_MAX)), 1, Reglas.CORAZONES_MAX),
		"balas": clampi(int(datos.get("balas", Reglas.BALAS_INICIALES)), 0, Reglas.BALAS_MAX),
	}
	en_el_jefe = str(datos["nivel"]) if bool(datos.get("jefe", false)) else ""
	ir_a(ESCENAS_GUARDADAS[datos["nivel"]])


## Empezar la montaña otra vez (al morir o al reiniciar desde la pausa): con lo
## guardado al llegar, no con lo que quedaba al morir.
func reintentar_montana() -> void:
	_reintentar("montana")


## Lo mismo en la sabana.
func reintentar_sabana() -> void:
	_reintentar("sabana")


## Empezar otra vez cualquier nivel guardado.
func reintentar(nivel: String) -> void:
	_reintentar(nivel)


func _reintentar(nivel: String) -> void:
	if _leer_guardado().get("nivel", "") == nivel:
		continuar()
	else:
		ir_a(ESCENAS_GUARDADAS[nivel])


## Borra la partida guardada si es de ese nivel (una isla nueva no sigue el
## punto de control de una isla anterior).
func olvidar_guardado_de(nivel: String) -> void:
	if _leer_guardado().get("nivel", "") == nivel:
		borrar_guardado()


## Al terminar el juego ya no hay nada que continuar.
func borrar_guardado() -> void:
	equipaje = {}
	if FileAccess.file_exists(ruta_guardado):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta_guardado))


func _leer_guardado() -> Dictionary:
	if not FileAccess.file_exists(ruta_guardado):
		return {}
	var datos = JSON.parse_string(FileAccess.get_file_as_string(ruta_guardado))
	if datos is Dictionary and ESCENAS_GUARDADAS.has(datos.get("nivel", "")):
		return datos
	return {}


func _cartel_de_carga(texto: String) -> CanvasLayer:
	var capa := CanvasLayer.new()
	capa.layer = 90
	var fondo := Pantallas.imagen_de_fondo(Pantallas.FONDO_MENU, 0.7)
	capa.add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(centro)
	centro.add_child(Pantallas.titulo(texto, 48))
	add_child(capa)
	return capa
