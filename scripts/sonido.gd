extends Node
## Efectos de sonido y música (autoload "Sonido").
## Los archivos están en assets/sonidos y los genera tools/generar_sonidos.py.

const EFECTOS := [
	"disparo",
	"sin_balas",
	"machete",
	"golpe",
	"dano",
	"bala",
	"corazon",
	"serpiente",
	"pantera",
	"cocodrilo",
	"rugido",
	"coco",
	"cofre",
	"victoria",
	"derrota",
]
const CANALES := 10

var _efectos := {}
var _canales: Array[AudioStreamPlayer] = []
var _musica: AudioStreamPlayer
var _musica_actual := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nombre in EFECTOS:
		var ruta := "res://assets/sonidos/%s.wav" % nombre
		if ResourceLoader.exists(ruta):
			_efectos[nombre] = load(ruta)
	for i in CANALES:
		var canal := AudioStreamPlayer.new()
		add_child(canal)
		_canales.append(canal)
	_musica = AudioStreamPlayer.new()
	_musica.volume_db = -6.0
	_musica.finished.connect(_musica.play)
	add_child(_musica)


func efecto(nombre: String, volumen_db := 0.0, tono := 1.0) -> void:
	if not _efectos.has(nombre):
		return
	for canal in _canales:
		if not canal.playing:
			canal.stream = _efectos[nombre]
			canal.volume_db = volumen_db
			canal.pitch_scale = tono
			canal.play()
			return


func musica(nombre: String) -> void:
	if nombre == _musica_actual and _musica.playing:
		return
	var ruta := "res://assets/sonidos/musica_%s.wav" % nombre
	if not ResourceLoader.exists(ruta):
		return
	_musica_actual = nombre
	_musica.stream = load(ruta)
	_musica.play()


func parar_musica() -> void:
	_musica_actual = ""
	_musica.stop()
