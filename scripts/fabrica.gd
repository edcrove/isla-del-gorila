class_name Fabrica
extends RefCounted
## Atajos para armar las piezas de "caja gris" por código.


static func material(color: Color, brillo := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	if brillo > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = brillo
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
