class_name Cofre
extends Area3D
## Cofre del tesoro: aparece al vencer al gorila.
## Cofre de madera con herrajes (Poly Haven, CC0) lleno de monedas de oro y
## algunas piedras preciosas. Al abrirlo la tapa se levanta y el oro brilla.

signal abierto

const MODELO := "res://assets/modelos/tesoro/treasure_chest_4k.gltf"
## El original mide 96 cm de ancho.
const ESCALA := 1.5
## Hueco de adentro (en metros ya escalado): ancho, profundidad y altura del borde.
const HUECO := Vector2(1.3, 0.66)
const ALTO_BORDE := 0.63
const MONEDAS_ADENTRO := 260
const MONEDAS_AFUERA := 40
const RADIO_MONEDA := 0.035
const ORO := Color(1.0, 0.76, 0.28)
const GEMAS := [Color(0.9, 0.1, 0.15), Color(0.1, 0.7, 0.3), Color(0.15, 0.35, 1.0)]

var _tapa: Node3D
var _tesoro: Node3D
var _luz: OmniLight3D
var _abierto := false


func _ready() -> void:
	collision_layer = Reglas.CAPA_RECOLECTABLES
	collision_mask = Reglas.CAPA_JUGADOR
	add_child(Fabrica.colision_caja(Vector3(2.0, 1.5, 1.6), Vector3.UP * 0.75))
	# El cofre en sí es sólido (la zona de arriba es más grande: se lo abre al tocarlo).
	var solido := StaticBody3D.new()
	solido.collision_layer = Reglas.CAPA_MUNDO
	solido.add_child(Fabrica.colision_caja(Vector3(1.45, 1.0, 1.0), Vector3.UP * 0.5))
	add_child(solido)
	var recurso: PackedScene = (
		ResourceLoader.load_threaded_get(MODELO)
		if ResourceLoader.load_threaded_get_status(MODELO) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		else load(MODELO)
	)
	var modelo: Node3D = recurso.instantiate()
	modelo.scale = Vector3.ONE * ESCALA
	add_child(modelo)
	# La tapa gira sobre su bisagra (atrás); la cerradura se levanta con ella.
	_tapa = modelo.find_child("treasure_chest_lid", true, false)
	var cerradura: Node3D = modelo.find_child("treasure_chest_lock", true, false)
	cerradura.reparent(_tapa)
	_tesoro = Node3D.new()
	add_child(_tesoro)
	_armar_tesoro()
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.8, 0.3)
	_luz.light_energy = 2.0
	_luz.omni_range = 6.0
	_luz.position = Vector3.UP * 1.5
	add_child(_luz)
	body_entered.connect(_al_entrar)


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if _abierto or jugador == null or not jugador.vivo:
		return
	_abierto = true
	jugador.recoger_oro()
	Sonido.efecto("cofre")
	Sonido.efecto("monedas")
	var tween := create_tween()
	tween.tween_property(_tapa, "rotation:x", deg_to_rad(-105.0), 0.6).set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(_luz, "light_energy", 5.0, 0.6)
	Efectos.brillo(get_parent(), global_position + Vector3.UP * ALTO_BORDE, ORO)
	abierto.emit()


## Montaña de monedas adentro (más alta en el medio), unas cuantas tiradas
## adelante y piedras preciosas encima. Siempre igual: azar con semilla fija.
func _armar_tesoro() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 11
	var lugares: Array[Transform3D] = []
	for i in MONEDAS_ADENTRO:
		var x := azar.randf_range(-0.5, 0.5)
		var z := azar.randf_range(-0.5, 0.5)
		lugares.append(_moneda(azar, _sobre_el_monton(x, z), 0.5))
	for i in MONEDAS_AFUERA:
		var angulo := azar.randf_range(-0.9, 0.9)
		var distancia := azar.randf_range(0.6, 1.3)
		var punto := Vector3(sin(angulo) * distancia, 0.01, cos(angulo) * distancia)
		lugares.append(_moneda(azar, punto, 0.15))
	var malla := CylinderMesh.new()
	malla.top_radius = RADIO_MONEDA
	malla.bottom_radius = RADIO_MONEDA
	malla.height = 0.008
	malla.radial_segments = 16
	malla.rings = 1
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = malla
	multi.instance_count = lugares.size()
	for i in lugares.size():
		multi.set_instance_transform(i, lugares[i])
	var monedas := MultiMeshInstance3D.new()
	monedas.multimesh = multi
	monedas.material_override = _metal(ORO, 0.6)
	monedas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tesoro.add_child(monedas)
	for i in 7:
		var gema := MeshInstance3D.new()
		var forma := SphereMesh.new()
		forma.radius = 0.05
		forma.height = 0.08
		forma.radial_segments = 6
		forma.rings = 3
		gema.mesh = forma
		var color: Color = GEMAS[i % GEMAS.size()]
		var material := _metal(color, 1.5)
		material.metallic = 0.2
		material.roughness = 0.05
		gema.material_override = material
		gema.position = _sobre_el_monton(azar.randf_range(-0.4, 0.4), azar.randf_range(-0.3, 0.3))
		gema.position.y += 0.02
		_tesoro.add_child(gema)


## Punto sobre la montaña de monedas (x y z van de -0,5 a 0,5 del hueco):
## sobresale del borde en el medio.
func _sobre_el_monton(x: float, z: float) -> Vector3:
	var monton := (1.0 - 4.0 * x * x) * (1.0 - 4.0 * z * z)
	return Vector3(x * HUECO.x, ALTO_BORDE - 0.06 + monton * 0.18, z * HUECO.y)


## Moneda en un punto, un poco inclinada (más inclinada cuanto más "desorden").
func _moneda(azar: RandomNumberGenerator, punto: Vector3, desorden: float) -> Transform3D:
	var giro := Basis.from_euler(
		Vector3(azar.randf_range(-desorden, desorden), azar.randf() * TAU, azar.randf_range(-desorden, desorden))
	)
	return Transform3D(giro, punto)


func _metal(color: Color, brillo: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 1.0
	material.roughness = 0.3
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = brillo
	return material
