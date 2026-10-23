class_name Efectos
extends RefCounted
## Efectos visuales cortos: partículas de impacto, polvo, humo y sacudida de cámara.
## Se crean, se reproducen una vez y se borran solos.

const IMPACTO := Color(1.0, 0.85, 0.5)
const POLVO := Color(0.45, 0.38, 0.28)
const HUMO := Color(0.7, 0.7, 0.7, 0.6)
const ASTILLAS := Color(0.35, 0.24, 0.14)


## Chispazo donde pega un tiro o un machetazo.
static func impacto(padre: Node, punto: Vector3, color := IMPACTO, cantidad := 14) -> void:
	var p := _particulas(cantidad, 0.35, color, 0.06)
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -9.0, 0)
	_lanzar(padre, p, punto)


## Nube de tierra: animales que caen, cocos que revientan, golpes del gorila.
static func polvo(padre: Node, punto: Vector3, tamano := 1.0) -> void:
	var p := _particulas(int(18 * tamano), 0.9, POLVO, 0.35 * tamano)
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 0.6 * tamano
	p.initial_velocity_max = 2.0 * tamano
	p.gravity = Vector3(0, 0.3, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	_lanzar(padre, p, punto)


## Humo que sale del caño de la escopeta.
static func humo(padre: Node, punto: Vector3, direccion: Vector3) -> void:
	var p := _particulas(8, 0.6, HUMO, 0.12)
	p.direction = direccion
	p.spread = 20.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.5
	p.gravity = Vector3(0, 0.8, 0)
	p.damping_min = 3.0
	p.damping_max = 4.0
	_lanzar(padre, p, punto)


## Brillo al juntar una bala o un corazón.
static func brillo(padre: Node, punto: Vector3, color: Color) -> void:
	var p := _particulas(16, 0.5, color, 0.05, true)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.5
	p.gravity = Vector3(0, 1.5, 0)
	_lanzar(padre, p, punto)


## Sacude la cámara activa (si es la de seguimiento).
static func sacudir(nodo: Node, fuerza: float, segundos := 0.25) -> void:
	var camara := nodo.get_viewport().get_camera_3d()
	if camara is CamaraSeguimiento:
		(camara as CamaraSeguimiento).sacudir(fuerza, segundos)


static func _particulas(
	cantidad: int, vida: float, color: Color, tamano: float, brilla := false
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = maxi(cantidad, 1)
	p.lifetime = vida
	var malla := QuadMesh.new()
	malla.size = Vector2.ONE * tamano
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	if brilla:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 3.0
	malla.material = mat
	p.mesh = malla
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	var degradado := Gradient.new()
	degradado.set_color(0, color)
	degradado.set_color(1, Color(color, 0.0))
	p.color_ramp = degradado
	return p


static func _lanzar(padre: Node, p: CPUParticles3D, punto: Vector3) -> void:
	if padre == null or not padre.is_inside_tree():
		return
	padre.add_child(p)
	p.global_position = punto
	p.emitting = true
	p.get_tree().create_timer(p.lifetime + 0.2, false).timeout.connect(p.queue_free)
