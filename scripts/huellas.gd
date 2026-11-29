class_name Huellas
extends Node3D
## Las huellas que el jugador deja en la nieve: una cada paso, alternando pie
## izquierdo y derecho, que se borran a los segundos.
## Son calcomanías (Decal) que se proyectan sobre el suelo de abajo, así siguen
## la forma de la ladera. Se reusan: cuando se termina la lista, la huella más
## vieja pasa adelante.

## Cada cuántos metros caminados queda una huella.
const PASO := 0.7
## Cuánto se separa cada pie del centro.
const SEPARACION_PIES := 0.17
## Cuántas huellas puede haber a la vez.
const CUANTAS := 40
## Cuánto dura entera, y cuánto tarda después en borrarse.
const SEGUNDOS_ENTERA := 5.0
const SEGUNDOS_BORRANDOSE := 4.0
## El tono de la nieve hundida (multiplica al del suelo).
const TONO := Color(0.36, 0.43, 0.62, 0.9)
## La capa visual de lo que no es suelo (nubecitas, copos): las huellas no se
## pintan encima (si no, el polvo que pasa por la huella queda con una mancha).
const CAPA_NO_SUELO := 1 << 9

## Quién deja las huellas.
var jugador: Jugador
## Si en ese lugar hay nieve para pisar (el nivel la pone: en el puente, no).
var hay_nieve: Callable = func(_lugar: Vector3) -> bool: return true

var _huellas: Array[Decal] = []
var _siguiente := 0
var _caminado := 0.0
var _antes := Vector3.ZERO
var _pie_izquierdo := true


func _ready() -> void:
	var forma := _forma_de_la_huella()
	for i in CUANTAS:
		var huella := Decal.new()
		huella.texture_albedo = forma
		# Algo más grandes que una bota de verdad: la cámara las ve de lejos.
		huella.size = Vector3(0.2, 0.6, 0.42)
		huella.modulate = TONO
		huella.cull_mask &= ~CAPA_NO_SUELO
		huella.visible = false
		# Que no se vea de lejos: es un detalle de cerca.
		huella.distance_fade_enabled = true
		huella.distance_fade_begin = 25.0
		huella.distance_fade_length = 5.0
		add_child(huella)
		_huellas.append(huella)
	if jugador:
		_antes = jugador.global_position


func _physics_process(_delta: float) -> void:
	if not jugador:
		return
	var ahora := jugador.global_position
	var movida := (ahora - _antes) * Vector3(1, 0, 1)
	_antes = ahora
	# Un salto grande (volver al sendero, cambiar de lugar) no es un paso.
	if movida.length() > 1.0 or not jugador.is_on_floor() or jugador.trepando:
		_caminado = 0.0
		return
	_caminado += movida.length()
	if _caminado < PASO:
		return
	_caminado = 0.0
	var hacia := movida.normalized()
	var costado := hacia.cross(Vector3.UP) * (SEPARACION_PIES if _pie_izquierdo else -SEPARACION_PIES)
	_pie_izquierdo = not _pie_izquierdo
	var lugar := ahora - costado
	if hay_nieve.call(lugar):
		_dejar(lugar, hacia)


## Cuántas huellas se ven ahora (para las pruebas).
func visibles() -> int:
	return _huellas.filter(func(huella: Decal) -> bool: return huella.visible).size()


func _dejar(lugar: Vector3, hacia: Vector3) -> void:
	var huella := _huellas[_siguiente]
	_siguiente = (_siguiente + 1) % CUANTAS
	huella.global_position = lugar
	# El largo de la huella (su eje Z) va hacia donde camina.
	huella.global_basis = Basis.looking_at(hacia, Vector3.UP)
	huella.modulate = TONO
	huella.visible = true
	if huella.has_meta("borrado"):
		(huella.get_meta("borrado") as Tween).kill()
	var borrado := create_tween()
	borrado.tween_interval(SEGUNDOS_ENTERA)
	borrado.tween_property(huella, "modulate:a", 0.0, SEGUNDOS_BORRANDOSE)
	borrado.tween_callback(huella.hide)
	huella.set_meta("borrado", borrado)


## La forma de una huella de bota: la suela adelante y el taco atrás, de bordes
## suaves (blanco donde se hunde, transparente alrededor).
static func _forma_de_la_huella() -> ImageTexture:
	const ANCHO := 32
	const LARGO := 72
	var imagen := Image.create(ANCHO, LARGO, false, Image.FORMAT_RGBA8)
	for y in LARGO:
		for x in ANCHO:
			var px := (x + 0.5) / ANCHO * 2.0 - 1.0
			var py := (y + 0.5) / LARGO
			# La suela, ovalada, en los dos tercios de adelante; el taco, atrás.
			var suela := Vector2(px / 0.95, (py - 0.33) / 0.31).length()
			var taco := Vector2(px / 0.8, (py - 0.8) / 0.17).length()
			# El arco: une la suela con el taco, más angosto.
			var arco := Vector2(px / 0.55, (py - 0.6) / 0.2).length()
			var forma := minf(minf(suela, taco), arco)
			# Bordes bien borrosos: nieve hundida, no un dibujo.
			var hundido := 1.0 - smoothstep(0.45, 1.0, forma)
			imagen.set_pixel(x, y, Color(1, 1, 1, hundido))
	imagen.generate_mipmaps()
	return ImageTexture.create_from_image(imagen)
