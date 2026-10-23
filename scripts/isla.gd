extends Node3D
## Isla "caja gris": suelo, agua, árboles de cubos y ambiente oscuro con niebla.
## Se arma por código para poder cambiar tamaños sin tocar la escena.

const INICIO_JUGADOR := Vector3(0.0, 0.0, 40.0)

@export var radio_isla := 60.0
@export var cantidad_arboles := 160
## Zona sin árboles alrededor del punto de partida del jugador.
@export var radio_libre_inicio := 6.0
@export var semilla := 7


func _ready() -> void:
	_crear_ambiente()
	_crear_suelo()
	_crear_agua()
	_crear_arboles()


func _crear_ambiente() -> void:
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.02, 0.03, 0.04)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.25, 0.35, 0.3)
	ambiente.ambient_light_energy = 0.4
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.fog_enabled = true
	ambiente.fog_light_color = Color(0.08, 0.12, 0.1)
	ambiente.fog_density = 0.025
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	add_child(mundo)

	var luna := DirectionalLight3D.new()
	luna.light_color = Color(0.6, 0.7, 0.9)
	luna.light_energy = 0.35
	luna.shadow_enabled = true
	luna.rotation_degrees = Vector3(-55.0, 30.0, 0.0)
	add_child(luna)


func _crear_suelo() -> void:
	var forma := CylinderShape3D.new()
	forma.radius = radio_isla
	forma.height = 1.0
	var malla := CylinderMesh.new()
	malla.top_radius = radio_isla
	malla.bottom_radius = radio_isla
	malla.height = 1.0
	var suelo := _cuerpo_estatico(forma, malla, Color(0.12, 0.16, 0.08))
	suelo.position.y = -0.5
	suelo.name = "Suelo"
	add_child(suelo)


func _crear_agua() -> void:
	var malla := PlaneMesh.new()
	malla.size = Vector2.ONE * radio_isla * 6.0
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	agua.mesh = malla
	agua.position.y = -0.3
	agua.material_override = _material(Color(0.02, 0.06, 0.1))
	add_child(agua)


func _crear_arboles() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var arboles := Node3D.new()
	arboles.name = "Arboles"
	add_child(arboles)
	var colocados := 0
	while colocados < cantidad_arboles:
		var punto := Vector3(
			azar.randf_range(-radio_isla, radio_isla),
			0.0,
			azar.randf_range(-radio_isla, radio_isla)
		)
		if punto.length() > radio_isla - 2.0:
			continue
		if punto.distance_to(INICIO_JUGADOR) < radio_libre_inicio:
			continue
		var alto := azar.randf_range(3.0, 7.0)
		var ancho := azar.randf_range(0.6, 1.4)
		arboles.add_child(_arbol(punto, ancho, alto))
		colocados += 1


func _arbol(punto: Vector3, ancho: float, alto: float) -> StaticBody3D:
	var forma := BoxShape3D.new()
	forma.size = Vector3(ancho, alto, ancho)
	var malla := BoxMesh.new()
	malla.size = forma.size
	var arbol := _cuerpo_estatico(forma, malla, Color(0.08, 0.12, 0.06))
	arbol.position = punto + Vector3.UP * alto / 2.0
	return arbol


func _cuerpo_estatico(forma: Shape3D, malla: Mesh, color: Color) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	var colision := CollisionShape3D.new()
	colision.shape = forma
	cuerpo.add_child(colision)
	var visual := MeshInstance3D.new()
	visual.mesh = malla
	visual.material_override = _material(color)
	cuerpo.add_child(visual)
	return cuerpo


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
