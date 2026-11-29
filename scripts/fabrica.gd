class_name Fabrica
extends RefCounted
## Atajos para armar las piezas de "caja gris" por código.

## Texturas de Poly Haven (CC0): color, relieve y rugosidad.
const TEXTURAS := {
	"hojarasca": "res://assets/texturas/forest_leaves_02/forest_leaves_02_%s_4k.jpg",
	"barro": "res://assets/texturas/brown_mud_leaves_01/brown_mud_leaves_01_%s_4k.jpg",
	"arena": "res://assets/texturas/coast_sand_01/coast_sand_01_%s_4k.jpg",
	"piedra": "res://assets/texturas/mossy_stone_wall/mossy_stone_wall_%s_4k.jpg",
	"tablas": "res://assets/texturas/weathered_planks/weathered_planks_%s_4k.jpg",
	"corteza": "res://assets/texturas/bark_brown_02/bark_brown_02_%s_4k.jpg",
}
## Cómo se llama el mapa de color en cada textura (Poly Haven no es parejo).
const NOMBRE_COLOR := {"hojarasca": "diffuse"}


static func material(color: Color, brillo := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	if brillo > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = brillo
	return mat


## Material con textura repetida en el mundo (triplanar): no hace falta
## preparar coordenadas UV en las mallas armadas por código.
## "escala" es cuántas veces se repite la textura por metro.
static func material_textura(nombre: String, escala: float, tinte := Color.WHITE) -> StandardMaterial3D:
	var ruta: String = TEXTURAS[nombre]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(ruta % NOMBRE_COLOR.get(nombre, "diff"))
	mat.albedo_color = tinte
	mat.normal_enabled = true
	mat.normal_texture = load(ruta % "nor_gl")
	mat.roughness_texture = load(ruta % "rough")
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE * escala
	return mat


static func caja(
	tamano: Vector3, color: Color, posicion := Vector3.ZERO, brillo := 0.0
) -> MeshInstance3D:
	var malla := BoxMesh.new()
	malla.size = tamano
	return _instancia(malla, color, posicion, brillo)


static func esfera(
	radio: float, color: Color, posicion := Vector3.ZERO, brillo := 0.0
) -> MeshInstance3D:
	var malla := SphereMesh.new()
	malla.radius = radio
	malla.height = radio * 2.0
	return _instancia(malla, color, posicion, brillo)


static func cilindro(
	radio: float, alto: float, color: Color, posicion := Vector3.ZERO
) -> MeshInstance3D:
	var malla := CylinderMesh.new()
	malla.top_radius = radio
	malla.bottom_radius = radio
	malla.height = alto
	return _instancia(malla, color, posicion, 0.0)


static func colision_caja(tamano: Vector3, posicion := Vector3.ZERO) -> CollisionShape3D:
	var forma := BoxShape3D.new()
	forma.size = tamano
	var colision := CollisionShape3D.new()
	colision.shape = forma
	colision.position = posicion
	return colision


static func colision_esfera(radio: float, posicion := Vector3.ZERO) -> CollisionShape3D:
	var forma := SphereShape3D.new()
	forma.radius = radio
	var colision := CollisionShape3D.new()
	colision.shape = forma
	colision.position = posicion
	return colision


## Antorcha clavada en el piso, con su luz.
static func antorcha(punto: Vector3) -> Node3D:
	var nodo := Node3D.new()
	nodo.position = punto
	nodo.add_child(cilindro(0.08, 1.6, Color(0.2, 0.12, 0.05), Vector3.UP * 0.8))
	nodo.add_child(esfera(0.18, Color(1.0, 0.55, 0.15), Vector3.UP * 1.7, 6.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.55, 0.2)
	# Focos cálidos chicos: con más alcance teñían de rojo todo el claro.
	luz.light_energy = 2.2
	luz.omni_range = 4.5
	luz.position = Vector3.UP * 1.9
	nodo.add_child(luz)
	return nodo


## Mira hacia una dirección horizontal (los modelos miran hacia -Z).
static func angulo_hacia(direccion: Vector3) -> float:
	return atan2(-direccion.x, -direccion.z)


static func _instancia(
	malla: Mesh, color: Color, posicion: Vector3, brillo: float
) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.mesh = malla
	instancia.material_override = material(color, brillo)
	instancia.position = posicion
	return instancia
