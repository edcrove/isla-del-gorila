extends Node
## Efectos de sonido, música y ambiente (autoload "Sonido").
## Los archivos están en assets/sonidos (los prepara tools/preparar_sonidos.py).
## Un efecto puede tener varias versiones ("golpe_1", "golpe_2"...): se elige una al azar.

const CARPETA := "res://assets/sonidos/"
const CANALES := 12
const VOLUMEN_MUSICA := -8.0
const VOLUMEN_AMBIENTE := -10.0
const FUNDIDO := 1.0
## Dos canales de mezcla, cada uno con su volumen (pestaña Sonido de Ajustes).
const BUS_MUSICA := "Musica"
const BUS_EFECTOS := "Efectos"

var _efectos := {}
var _canales: Array[AudioStreamPlayer] = []
var _musica: AudioStreamPlayer
var _ambiente: AudioStreamPlayer
var _musica_actual := ""
## El fundido en curso: parar_musica() lo corta para que el tema no vuelva.
var _fundido: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in [BUS_MUSICA, BUS_EFECTOS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_cargar_efectos()
	for i in CANALES:
		var canal := AudioStreamPlayer.new()
		canal.bus = BUS_EFECTOS
		add_child(canal)
		_canales.append(canal)
	_musica = AudioStreamPlayer.new()
	_musica.volume_db = VOLUMEN_MUSICA
	_musica.bus = BUS_MUSICA
	add_child(_musica)
	# El ambiente de la selva (pájaros, insectos) va con los efectos.
	_ambiente = AudioStreamPlayer.new()
	_ambiente.volume_db = VOLUMEN_AMBIENTE
	_ambiente.bus = BUS_EFECTOS
	add_child(_ambiente)
	aplicar_ajustes()


## Pone los volúmenes guardados (0 a 10) y el silencio.
func aplicar_ajustes() -> void:
	_volumen(BUS_MUSICA, Ajustes.numero("volumen_musica"))
	_volumen(BUS_EFECTOS, Ajustes.numero("volumen_efectos"))
	AudioServer.set_bus_mute(0, Ajustes.numero("silencio") == 1)


func _volumen(bus: String, valor: int) -> void:
	var indice := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(indice, valor == 0)
	AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(valor, 1.0) / 10.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("silenciar"):
		alternar_silencio()
		get_viewport().set_input_as_handled()


## Apaga o prende todo el sonido del juego (tecla M). Queda guardado.
func alternar_silencio() -> void:
	AudioServer.set_bus_mute(0, not esta_silenciado())
	Ajustes.guardar_numero("silencio", 1 if esta_silenciado() else 0)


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
	if _fundido:
		_fundido.kill()
	var tween := create_tween()
	_fundido = tween
	if _musica.playing:
		tween.tween_property(_musica, "volume_db", -40.0, FUNDIDO * 0.5)
	tween.tween_callback(_empezar_musica.bind(tema))
	tween.tween_property(_musica, "volume_db", VOLUMEN_MUSICA, FUNDIDO * 0.5)


func parar_musica() -> void:
	_musica_actual = ""
	if _fundido:
		_fundido.kill()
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
