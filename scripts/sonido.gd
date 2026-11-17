extends Node
## Efectos de sonido, música y ambiente (autoload "Sonido").
## Los archivos están en assets/sonidos (los prepara tools/preparar_sonidos.py).
## Un efecto puede tener varias versiones ("golpe_1", "golpe_2"...): se elige una al azar.

const CARPETA := "res://assets/sonidos/"
const CANALES := 12
const VOLUMEN_MUSICA := -8.0
const VOLUMEN_AMBIENTE := -10.0
const FUNDIDO := 1.0

var _efectos := {}
var _canales: Array[AudioStreamPlayer] = []
var _musica: AudioStreamPlayer
var _ambiente: AudioStreamPlayer
var _musica_actual := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cargar_efectos()
	for i in CANALES:
		var canal := AudioStreamPlayer.new()
		add_child(canal)
		_canales.append(canal)
	_musica = AudioStreamPlayer.new()
	_musica.volume_db = VOLUMEN_MUSICA
	add_child(_musica)
	_ambiente = AudioStreamPlayer.new()
	_ambiente.volume_db = VOLUMEN_AMBIENTE
	add_child(_ambiente)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("silenciar"):
		alternar_silencio()
		get_viewport().set_input_as_handled()


## Apaga o prende todo el sonido del juego (tecla M).
func alternar_silencio() -> void:
	AudioServer.set_bus_mute(0, not esta_silenciado())


func esta_silenciado() -> bool:
	return AudioServer.is_bus_mute(0)


func efecto(nombre: String, volumen_db := 0.0, tono := 1.0) -> void:
	if not _efectos.has(nombre):
		return
	var versiones: Array = _efectos[nombre]
	for canal in _canales:
		if not canal.playing:
			canal.stream = versiones.pick_random()
			canal.volume_db = volumen_db
			canal.pitch_scale = tono
			canal.play()
			return


## Cambia de tema con un fundido corto. Los temas se repiten solos.
func musica(nombre: String) -> void:
	if nombre == _musica_actual and _musica.playing:
		return
	var tema := _cargar_en_bucle(CARPETA + "musica_%s.mp3" % nombre)
	if tema == null:
		return
	_musica_actual = nombre
	var tween := create_tween()
	if _musica.playing:
		tween.tween_property(_musica, "volume_db", -40.0, FUNDIDO * 0.5)
	tween.tween_callback(_empezar_musica.bind(tema))
	tween.tween_property(_musica, "volume_db", VOLUMEN_MUSICA, FUNDIDO * 0.5)


func parar_musica() -> void:
	_musica_actual = ""
	_musica.stop()


## Sonido de fondo de la selva (pájaros, insectos). Vacío para apagarlo.
func ambiente(nombre: String) -> void:
	if nombre.is_empty():
		_ambiente.stop()
		return
	var sonido := _cargar_en_bucle(CARPETA + "ambiente_%s.mp3" % nombre)
	if sonido and _ambiente.stream != sonido:
		_ambiente.stream = sonido
		_ambiente.play()


func _empezar_musica(tema: AudioStream) -> void:
	_musica.stream = tema
	_musica.volume_db = -40.0
	_musica.play()


func _cargar_en_bucle(ruta: String) -> AudioStream:
	if not ResourceLoader.exists(ruta):
		return null
	var sonido: AudioStream = load(ruta)
	if sonido is AudioStreamMP3:
		(sonido as AudioStreamMP3).loop = true
	return sonido


func _cargar_efectos() -> void:
	for archivo in ResourceLoader.list_directory(CARPETA):
		if archivo.begins_with("musica_") or archivo.begins_with("ambiente_"):
			continue
		var base := archivo.get_basename()
		var partes := base.rsplit("_", true, 1)
		var nombre := partes[0] if partes.size() == 2 and partes[1].is_valid_int() else base
		if not _efectos.has(nombre):
			_efectos[nombre] = []
		_efectos[nombre].append(load(CARPETA + archivo))
