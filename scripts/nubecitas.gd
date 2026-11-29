class_name Nubecitas
extends Node3D
## Las nubecitas del frío: el aliento del jugador y de los animales cada pocos
## segundos, y el polvo de nieve que se levanta al correr (y el que pidan otros:
## un proyectil que cae, el helicóptero).
## Son emisores de una sola vez que se reusan: cada nube toma el que sigue de
## la lista y lo vuelve a disparar donde haga falta.

## Cada cuántos segundos respira (al azar entre estos dos).
const RESPIRA_ENTRE := Vector2(2.2, 3.4)
## Los animales más lejos que esto no respiran: no se vería.
const DISTANCIA_ALIENTO := 30.0
## Cada cuánto levanta polvo corriendo, y desde qué rapidez cuenta como correr
## (camina a 4,5 m/s y corre a 8).
const CADA_POLVO := 0.18
const RAPIDEZ_CORRER := 6.0
const CUANTOS_ALIENTOS := 16
const CUANTOS_POLVOS := 12

## Quién respira y levanta polvo al correr.
var jugador: Jugador
## Si en ese lugar hay nieve suelta (el nivel la pone: en el puente, no).
var hay_nieve: Callable = func(_lugar: Vector3) -> bool: return true

var _alientos: Array[CPUParticles3D] = []
var _polvos: Array[CPUParticles3D] = []
var _siguiente_aliento := 0
var _siguiente_polvo := 0
## Cada uno que respira, con cuánto le falta para la próxima.
var _animales: Array[Animal] = []
var _faltan: Array[float] = []
var _falta_jugador := 1.0
var _falta_polvo := 0.0
var _azar := RandomNumberGenerator.new()
## Cuántas nubes salieron de cada tipo (para las pruebas).
var alientos_echados := 0
var polvos_levantados := 0


func _ready() -> void:
	_azar.randomize()
	var copo := _mancha()
	for i in CUANTOS_ALIENTOS:
		_alientos.append(_emisor(14, 1.3, 0.13, Color(0.8, 0.85, 1.0, 0.16), copo))
	for i in CUANTOS_POLVOS:
		_polvos.append(_emisor(22, 0.8, 0.2, Color(0.78, 0.83, 0.98, 0.22), copo))


func agregar_animal(animal: Animal) -> void:
	_animales.append(animal)
	_faltan.append(_azar.randf_range(0.0, RESPIRA_ENTRE.y))


func _process(delta: float) -> void:
	if not jugador:
		return
	_falta_jugador -= delta
	if _falta_jugador <= 0.0 and jugador.trepando == null:
		_falta_jugador = _azar.randf_range(RESPIRA_ENTRE.x, RESPIRA_ENTRE.y)
		var mira := jugador.direccion_mirada
		echar_aliento(jugador.global_position + Vector3.UP * 1.48 + mira * 0.15, mira)
	for i in _animales.size():
		var animal := _animales[i]
		if not is_instance_valid(animal) or not animal.esta_vivo():
			continue
		_faltan[i] -= delta
		if _faltan[i] > 0.0:
			continue
		_faltan[i] = _azar.randf_range(RESPIRA_ENTRE.x, RESPIRA_ENTRE.y)
		if animal.global_position.distance_to(jugador.global_position) < DISTANCIA_ALIENTO:
			echar_aliento(animal.boca(), -animal.global_basis.z)


func _physics_process(delta: float) -> void:
	if not jugador:
		return
	_falta_polvo -= delta
	var rapidez := Vector2(jugador.velocity.x, jugador.velocity.z).length()
	if _falta_polvo > 0.0 or rapidez < RAPIDEZ_CORRER or not jugador.is_on_floor():
		return
	_falta_polvo = CADA_POLVO
	var lugar := jugador.global_position
	if hay_nieve.call(lugar):
		# Sale para atrás, al revés de hacia donde corre.
		var atras := -Vector3(jugador.velocity.x, 0.0, jugador.velocity.z).normalized()
		levantar_polvo(lugar + Vector3.UP * 0.08, atras, 1.0)


## Una nubecita que sale de la boca hacia adelante y se deshace subiendo.
func echar_aliento(lugar: Vector3, hacia: Vector3) -> void:
	var nube := _alientos[_siguiente_aliento]
	_siguiente_aliento = (_siguiente_aliento + 1) % CUANTOS_ALIENTOS
	nube.direction = (hacia * Vector3(1, 0, 1)).normalized() + Vector3.UP * 0.25
	_disparar(nube, lugar)
	alientos_echados += 1


## Polvo de nieve que salta del suelo. "cuanto" lo agranda (1 = un paso).
func levantar_polvo(lugar: Vector3, hacia: Vector3, cuanto: float) -> void:
	var nube := _polvos[_siguiente_polvo]
	_siguiente_polvo = (_siguiente_polvo + 1) % CUANTOS_POLVOS
	nube.direction = hacia + Vector3.UP * 0.8
	nube.spread = 45.0
	nube.scale_amount_min = 0.7 * cuanto
	nube.scale_amount_max = 1.3 * cuanto
	nube.initial_velocity_max = 1.6 * sqrt(cuanto)
	_disparar(nube, lugar)
	polvos_levantados += 1


func _disparar(nube: CPUParticles3D, lugar: Vector3) -> void:
	nube.global_position = lugar
	nube.restart()


func _emisor(cuantas: int, vida: float, tamano: float, tono: Color, textura: Texture2D) -> CPUParticles3D:
	var nube := CPUParticles3D.new()
	nube.one_shot = true
	nube.emitting = false
	nube.amount = cuantas
	nube.lifetime = vida
	# Todas juntas: con salida escalonada las que esperan se ven como un punto negro.
	nube.explosiveness = 1.0
	nube.randomness = 0.5
	nube.local_coords = false
	# Es niebla: no hace sombra (si no, queda un punto negro en la nieve).
	nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nube.layers = Huellas.CAPA_NO_SUELO
	nube.spread = 30.0
	nube.initial_velocity_min = 0.4
	nube.initial_velocity_max = 1.0
	nube.damping_min = 1.2
	nube.damping_max = 2.0
	nube.gravity = Vector3(0, 0.15, 0)
	nube.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	nube.emission_sphere_radius = 0.06
	# Crece mientras se va borrando.
	var crece := Curve.new()
	crece.max_value = 2.0
	crece.add_point(Vector2(0, 0.4))
	crece.add_point(Vector2(1, 1.6))
	nube.scale_amount_curve = crece
	var borra := Gradient.new()
	borra.set_color(0, tono)
	borra.set_color(1, Color(tono, 0.0))
	nube.color_ramp = borra
	var plano := QuadMesh.new()
	plano.size = Vector2(tamano, tamano)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = textura
	plano.material = material
	nube.mesh = plano
	add_child(nube)
	return nube


## Una mancha redonda de bordes muy borrosos.
static func _mancha() -> GradientTexture2D:
	var degrade := Gradient.new()
	degrade.set_color(0, Color(1, 1, 1, 1))
	degrade.set_color(1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = degrade
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 64
	textura.height = 64
	return textura
