class_name Antorcha
extends Node3D
## Antorcha clavada en el piso: poste, cabeza de trapo, llama procedural
## (shaders/llama.gdshader: fuego, chispas y humo en un solo cuadro) y una luz
## que titila al mismo ritmo que la llama. La usan la isla y la montaña.

const ALTO_POSTE := 1.6
## Donde nace la llama, sobre la cabeza.
const BASE_LLAMA := 1.72
## Cuánto sube el cuadro de la llama (fuego abajo, humo arriba).
const ALTO_CUADRO := 1.9
## Cuánto sigue el cuadro por debajo de la base (tapado por la cabeza).
const DEBAJO := 0.3
const ENERGIA := 2.2
const COLOR_LUZ := Color(1.0, 0.55, 0.2)
const COLOR_LUZ_BAJA := Color(1.0, 0.45, 0.14)

## Un solo material para todas: el viento se pone una vez y llega a todas.
static var _material: ShaderMaterial

var _semilla := 0.0
var _luz: OmniLight3D


func _init(punto := Vector3.ZERO) -> void:
	position = punto
	add_to_group("antorchas")
	_semilla = randf() * 100.0
	add_child(Fabrica.cilindro(0.08, ALTO_POSTE, Color(0.2, 0.12, 0.05), Vector3.UP * ALTO_POSTE * 0.5))
	# Cabeza: trapo con brea, un poco más ancha que el poste, con brasas.
	var cabeza := Fabrica.cilindro(0.1, 0.2, Color(0.05, 0.035, 0.025), Vector3.UP * (ALTO_POSTE + 0.04))
	var brasa := cabeza.material_override as StandardMaterial3D
	brasa.emission_enabled = true
	brasa.emission = Color(1.0, 0.35, 0.08)
	brasa.emission_energy_multiplier = 0.08
	add_child(cabeza)
	var llama := MeshInstance3D.new()
	llama.name = "Llama"
	var cuadro := QuadMesh.new()
	cuadro.size = Vector2(1.0, ALTO_CUADRO + DEBAJO)
	cuadro.center_offset = Vector3(0.0, (ALTO_CUADRO - DEBAJO) * 0.5, 0.0)
	# Partido en alto: el viento lo curva, no lo tuerce de una.
	cuadro.subdivide_depth = 8
	llama.mesh = cuadro
	llama.material_override = material()
	llama.set_instance_shader_parameter("semilla", _semilla)
	llama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# El shader lo gira y lo inclina: que no se recorte en el borde de la vista.
	llama.extra_cull_margin = 2.0
	llama.position = Vector3.UP * BASE_LLAMA
	add_child(llama)
	_luz = OmniLight3D.new()
	_luz.light_color = COLOR_LUZ
	# Focos cálidos chicos: con más alcance teñían de rojo todo el claro.
	_luz.light_energy = ENERGIA
	_luz.omni_range = 4.5
	_luz.position = Vector3.UP * 1.9
	add_child(_luz)


func _process(_delta: float) -> void:
	# El mismo reloj que TIME en el shader (se da vuelta a la hora).
	var t := fmod(Time.get_ticks_msec() / 1000.0, 3600.0)
	var tit := titilar(t, _semilla)
	_luz.light_energy = ENERGIA * (0.82 + 0.3 * tit)
	_luz.light_color = COLOR_LUZ_BAJA.lerp(COLOR_LUZ, tit)


## Entre 0 y 1, suave (la misma cuenta que en el shader).
static func titilar(t: float, s: float) -> float:
	return 0.5 + 0.5 * (0.5 * sin(t * 7.3 + s) + 0.3 * sin(t * 12.7 + s * 2.0) + 0.2 * sin(t * 3.1 + s * 3.0))


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = preload("res://shaders/llama.gdshader")
	return _material


## Viento en metros por segundo (en el mundo). Lo pone la nevada.
static func poner_viento(viento: Vector3) -> void:
	material().set_shader_parameter("viento", viento)
