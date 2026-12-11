class_name FuegoDragon
extends Node3D
## La llamarada del dragón (ver Jefe): un chorro de fuego que sale de la boca
## mientras dura, con llamas que se agrandan, pasan de amarillo a rojo y se
## apagan en humo, y una luz naranja que parpadea. Jefe lo enciende, lo apunta
## cada cuadro (desde la punta del hocico) y lo apaga; el daño lo cuenta Jefe.

## Hasta dónde llega el chorro (metros).
var alcance := 15.0

var _llamas: CPUParticles3D
var _humo: CPUParticles3D
var _luz: OmniLight3D
var _encendido := false


func _ready() -> void:
	_llamas = _chorro(220, 0.7, 1.2, true)
	_llamas.color_ramp = _degradado([
		[0.0, Color(1.0, 0.85, 0.45, 0.9)], [0.2, Color(1.0, 0.5, 0.1, 0.85)],
		[0.55, Color(0.8, 0.18, 0.03, 0.6)], [1.0, Color(0.25, 0.1, 0.06, 0.0)],
	])
	add_child(_llamas)
	_llamas.emitting = false
	_humo = _chorro(60, 1.3, 1.8, false)
	_humo.color_ramp = _degradado([[0.0, Color(0.2, 0.16, 0.14, 0.0)], [0.3, Color(0.22, 0.18, 0.16, 0.45)], [1.0, Color(0.3, 0.28, 0.26, 0.0)]])
	_humo.gravity = Vector3(0.0, 2.5, 0.0)
	add_child(_humo)
	_humo.emitting = false
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.55, 0.2)
	_luz.omni_range = alcance
	_luz.light_energy = 0.0
	_luz.position = Vector3(0.0, 0.0, -alcance * 0.4)
	add_child(_luz)


func encender() -> void:
	_encendido = true
	_llamas.emitting = true
	_humo.emitting = true


func apagar() -> void:
	_encendido = false
	_llamas.emitting = false
	_humo.emitting = false


func encendido() -> bool:
	return _encendido


## Pone la boca del chorro en "desde", apuntando hacia "direccion".
func apuntar(desde: Vector3, direccion: Vector3) -> void:
	if direccion.length() < 0.01:
		return
	global_position = desde
	var arriba := Vector3.UP if absf(direccion.normalized().dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
	global_basis = Basis.looking_at(direccion, arriba)


func _process(delta: float) -> void:
	var quiere := (5.0 + 1.5 * sin(Time.get_ticks_msec() * 0.031)) if _encendido else 0.0
	_luz.light_energy = move_toward(_luz.light_energy, quiere, delta * 20.0)


## Partículas que salen hacia -Z (adelante del nodo) y quedan en el mundo (el
## chorro se curva si la cabeza gira, como una manguera).
func _chorro(cantidad: int, vida: float, tamano: float, brilla: bool) -> CPUParticles3D:
	var p := Efectos._particulas(cantidad, vida, Color.WHITE, tamano, brilla, true)
	p.one_shot = false
	p.explosiveness = 0.0
	p.emitting = false
	p.local_coords = false
	p.direction = Vector3(0.0, 0.0, -1.0)
	p.spread = 7.0
	p.initial_velocity_min = alcance / vida * 0.95
	p.initial_velocity_max = alcance / vida * 1.15
	p.gravity = Vector3(0.0, 1.5, 0.0)
	p.damping_min = 1.0
	p.damping_max = 2.0
	p.angle_min = 0.0
	p.angle_max = 360.0
	var crece := Curve.new()
	crece.max_value = 4.0
	crece.add_point(Vector2(0.0, 0.25))
	crece.add_point(Vector2(0.5, 1.6))
	crece.add_point(Vector2(1.0, 3.2))
	p.scale_amount_curve = crece
	if brilla:
		var mat := (p.mesh as QuadMesh).material as StandardMaterial3D
		mat.emission = Color(1.0, 0.45, 0.1)
		mat.emission_energy_multiplier = 1.0
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return p


static func _degradado(puntos: Array) -> Gradient:
	var offsets := PackedFloat32Array()
	var colores := PackedColorArray()
	for punto: Array in puntos:
		offsets.append(punto[0])
		colores.append(punto[1])
	var g := Gradient.new()
	g.offsets = offsets
	g.colors = colores
	return g
