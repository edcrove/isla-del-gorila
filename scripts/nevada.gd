class_name Nevada
extends Node3D
## La nieve que cae en la montaña. Sigue a quien se le diga (el jugador), como
## las luciérnagas de la isla: los copos quedan en el mundo y el que camina los
## atraviesa.
## Con "viento" en 1 se suma la ventisca: copos rápidos y de costado, y la
## niebla se cierra. El cambio entre calma y ventisca es gradual.

## Hacia dónde sopla la ventisca (metros por segundo).
const VIENTO := Vector3(9.0, -1.5, 4.0)
## Cuánto tarda en pasar de calma a ventisca, o al revés.
const SEGUNDOS_DEL_CAMBIO := 3.0
## La niebla con ventisca, en veces la de la calma. Se cierra solo la niebla
## común (azul oscura): la volumétrica, más espesa, deja la montaña como
## bloques grises lisos.
const NIEBLA_EN_VENTISCA := 2.2
## El viento en calma, en veces el de la ventisca (mueve apenas las llamas).
const BRISA := 0.15

## A quién siguen los copos.
var seguir: Node3D
## La niebla que se cierra con la ventisca (la del WorldEnvironment del nivel).
var ambiente: Environment
## 0, calma; 1, ventisca. Lo pone el nivel según dónde está el jugador.
var viento := 0.0

## Lo que llega a haber de ventisca ahora (va hacia "viento" de a poco).
var _ventisca_ahora := 0.0
var _niebla_calma := 0.0
var _copos: CPUParticles3D
var _rafagas: CPUParticles3D


func _ready() -> void:
	_copos = _emisor(900, 7.0, Vector3(18.0, 1.0, 18.0), Vector3(0.0, -1.3, 0.0), _copo(0.1))
	_copos.position = Vector3.UP * 8.0
	# Que bamboleen un poco al caer.
	_copos.initial_velocity_min = 0.2
	_copos.initial_velocity_max = 0.6
	_copos.spread = 180.0
	add_child(_copos)
	_rafagas = _emisor(1200, 2.2, Vector3(16.0, 5.0, 16.0), VIENTO, _trazo())
	# Cada trazo apunta hacia donde va: se ve como nieve barrida por el viento.
	_rafagas.particle_flag_align_y = true
	_rafagas.position = Vector3.UP * 2.5 - VIENTO * 0.6
	_rafagas.direction = VIENTO.normalized()
	_rafagas.spread = 8.0
	_rafagas.initial_velocity_min = VIENTO.length() * 0.8
	_rafagas.initial_velocity_max = VIENTO.length() * 1.2
	_rafagas.gravity = Vector3.ZERO
	_rafagas.emitting = false
	add_child(_rafagas)
	if ambiente:
		_niebla_calma = ambiente.fog_density


func _process(delta: float) -> void:
	if seguir:
		global_position = seguir.global_position
	_ventisca_ahora = move_toward(_ventisca_ahora, viento, delta / SEGUNDOS_DEL_CAMBIO)
	_rafagas.emitting = _ventisca_ahora > 0.3
	if ambiente:
		ambiente.fog_density = _niebla_calma * lerpf(1.0, NIEBLA_EN_VENTISCA, _ventisca_ahora)
	# Las llamas de las antorchas se tumban con el viento (en calma, una brisa).
	Antorcha.poner_viento(VIENTO * lerpf(BRISA, 1.0, _ventisca_ahora))


func _exit_tree() -> void:
	Antorcha.poner_viento(Vector3.ZERO)


## Hay ventisca de verdad (para las pruebas).
func hay_ventisca() -> bool:
	return _rafagas.emitting


func _emisor(cuantos: int, vida: float, caja: Vector3, gravedad: Vector3, malla: Mesh) -> CPUParticles3D:
	var emisor := CPUParticles3D.new()
	emisor.amount = cuantos
	emisor.lifetime = vida
	emisor.preprocess = vida
	emisor.local_coords = false
	emisor.layers = Huellas.CAPA_NO_SUELO
	emisor.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emisor.emission_box_extents = caja
	emisor.gravity = gravedad
	emisor.scale_amount_min = 0.6
	emisor.scale_amount_max = 1.4
	# Aparecen y se van de a poco, sin saltar.
	var aparece := Curve.new()
	aparece.add_point(Vector2(0.0, 0.0))
	aparece.add_point(Vector2(0.1, 1.0))
	aparece.add_point(Vector2(0.85, 1.0))
	aparece.add_point(Vector2(1.0, 0.0))
	emisor.scale_amount_curve = aparece
	emisor.mesh = malla
	return emisor


## Un copo: un punto borroso que siempre mira a la cámara.
func _copo(tamano: float) -> QuadMesh:
	var copo := QuadMesh.new()
	copo.size = Vector2(tamano, tamano)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.albedo_color = Color(0.85, 0.9, 1.0)
	material.albedo_texture = _punto_suave()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	copo.material = material
	return copo


## Un trazo de ventisca: un palito fino y largo, medio transparente, que se ve
## desde cualquier lado (un quad de frente se perdería al girar la cámara).
func _trazo() -> BoxMesh:
	var trazo := BoxMesh.new()
	trazo.size = Vector3(0.014, 0.4, 0.014)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.85, 0.9, 1.0, 0.3)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	trazo.material = material
	return trazo


## Un punto blanco de bordes borrosos, para que el copo no se vea cuadrado.
static func _punto_suave() -> GradientTexture2D:
	var degrade := Gradient.new()
	degrade.set_color(0, Color(1, 1, 1, 1))
	degrade.set_color(1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = degrade
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 32
	textura.height = 32
	return textura
