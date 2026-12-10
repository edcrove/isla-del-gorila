class_name ArmaDeFilo
## Las armas de golpe de los niveles 4 a 8, armadas por código como la panga
## (ver Panga) y en sus mismos ejes: el largo a lo largo de Y, la empuñadura
## 22 cm por debajo del origen y el filo hacia +Z. Hacen lo mismo que el
## machete (mismo golpe, daño y alcance); cambia solo cómo se ven:
##   cimitarra (desierto): hoja curva y ancha, guarda de bronce, mango de cuero.
##   hacha (bosque): mango largo de madera y cabeza de acero.
##   arpon (Ártico): asta de madera y punta de acero con una lengüeta.
##   parang (isla volcánica): hoja recta que se ensancha y se curva en la punta.
##   lanza (Amazonas): asta larga y punta de hoja ancha atada con cuerda.

const EMPUNADURA := Vector2(-0.32, -0.17)
const ACERO := Color(0.6, 0.61, 0.63)
const BRONCE := Color(0.72, 0.55, 0.25)
const CUERO := Color(0.25, 0.14, 0.08)
const MADERA := Color(0.5, 0.34, 0.18)


static func armar(tipo: String) -> Node3D:
	var arma := Node3D.new()
	arma.name = tipo.capitalize()
	var acero := _acero()
	match tipo:
		"cimitarra":
			# Lomo y filo, de la guarda a la punta: se curva hacia el lomo.
			var perfil := PackedVector2Array([
				Vector2(-0.17, 0.0), Vector2(0.05, -0.004), Vector2(0.22, -0.016), Vector2(0.36, -0.04),
				Vector2(0.47, -0.085), Vector2(0.43, -0.04), Vector2(0.33, 0.018), Vector2(0.2, 0.048),
				Vector2(0.05, 0.056), Vector2(-0.08, 0.048), Vector2(-0.17, 0.04),
			])
			_hoja(arma, perfil, 0.006, acero)
			arma.add_child(_pieza(BoxMesh.new(), Vector3(0.02, 0.022, 0.13), Vector3(0.0, -0.172, 0.02), _material(BRONCE, 0.8, 0.35)))
			_mango(arma, EMPUNADURA, 0.016, _material(CUERO, 0.0, 0.7))
			arma.add_child(_pieza(SphereMesh.new(), Vector3(0.026, 0.026, 0.026), Vector3(0.0, EMPUNADURA.x - 0.01, 0.012), _material(BRONCE, 0.8, 0.35)))
		"hacha":
			_mango(arma, Vector2(EMPUNADURA.x, 0.36), 0.019, _madera())
			var cabeza := PackedVector2Array([
				Vector2(0.26, -0.03), Vector2(0.36, -0.03), Vector2(0.38, 0.06), Vector2(0.42, 0.13),
				Vector2(0.22, 0.13), Vector2(0.26, 0.06),
			])
			_hoja(arma, cabeza, 0.03, acero)
		"arpon":
			_mango(arma, Vector2(EMPUNADURA.x, 0.42), 0.017, _madera())
			var punta := PackedVector2Array([
				Vector2(0.4, -0.012), Vector2(0.62, 0.0), Vector2(0.4, 0.012), Vector2(0.47, 0.03),
				Vector2(0.43, 0.012),
			])
			_hoja(arma, punta, 0.012, acero)
			arma.add_child(_pieza(CylinderMesh.new(), Vector3(0.024, 0.05, 0.024), Vector3(0.0, 0.41, 0.0), acero))
		"parang":
			var perfil := PackedVector2Array([
				Vector2(-0.17, -0.004), Vector2(0.3, -0.004), Vector2(0.36, 0.01), Vector2(0.37, 0.045),
				Vector2(0.3, 0.07), Vector2(0.1, 0.06), Vector2(-0.1, 0.045), Vector2(-0.17, 0.04),
			])
			_hoja(arma, perfil, 0.006, acero)
			_mango(arma, EMPUNADURA, 0.018, _madera())
		"lanza":
			_mango(arma, Vector2(EMPUNADURA.x, 0.78), 0.016, _madera())
			var hoja := PackedVector2Array([
				Vector2(0.74, 0.0), Vector2(0.86, -0.03), Vector2(1.02, 0.0), Vector2(0.86, 0.03),
			])
			_hoja(arma, hoja, 0.008, acero)
			arma.add_child(_pieza(CylinderMesh.new(), Vector3(0.024, 0.07, 0.024), Vector3(0.0, 0.75, 0.0), _material(Color(0.55, 0.45, 0.3), 0.0, 0.95)))
	return arma


static func _hoja(arma: Node3D, perfil: PackedVector2Array, espesor: float, material: Material) -> void:
	var hoja := MeshInstance3D.new()
	hoja.mesh = Panga._prisma(perfil, espesor)
	hoja.material_override = material
	arma.add_child(hoja)


static func _mango(arma: Node3D, desde_hasta: Vector2, radio: float, material: Material) -> void:
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = radio
	cilindro.bottom_radius = radio * 1.1
	cilindro.height = desde_hasta.y - desde_hasta.x
	cilindro.radial_segments = 10
	var mango := MeshInstance3D.new()
	mango.mesh = cilindro
	mango.material_override = material
	mango.position = Vector3(0.0, (desde_hasta.x + desde_hasta.y) * 0.5, 0.012)
	arma.add_child(mango)


static func _pieza(malla: PrimitiveMesh, tamano: Vector3, lugar: Vector3, material: Material) -> MeshInstance3D:
	if malla is BoxMesh:
		(malla as BoxMesh).size = tamano
	elif malla is SphereMesh:
		(malla as SphereMesh).radius = tamano.x * 0.5
		(malla as SphereMesh).height = tamano.y
	elif malla is CylinderMesh:
		(malla as CylinderMesh).top_radius = tamano.x * 0.5
		(malla as CylinderMesh).bottom_radius = tamano.x * 0.5
		(malla as CylinderMesh).height = tamano.y
	var pieza := MeshInstance3D.new()
	pieza.mesh = malla
	pieza.material_override = material
	pieza.position = lugar
	return pieza


static func _material(color: Color, metal: float, rugosidad: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = rugosidad
	return material


static func _acero() -> StandardMaterial3D:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.02
	ruido.fractal_octaves = 4
	var manchas := NoiseTexture2D.new()
	manchas.noise = ruido
	manchas.width = 256
	manchas.height = 256
	manchas.seamless = true
	var acero := StandardMaterial3D.new()
	acero.albedo_color = ACERO
	acero.albedo_texture = manchas
	acero.metallic = 0.85
	acero.roughness = 0.45
	acero.roughness_texture = manchas
	acero.uv1_triplanar = true
	acero.uv1_scale = Vector3.ONE * 3.0
	return acero


static func _madera() -> StandardMaterial3D:
	var madera := Fabrica.material_textura("tablas", 9.0, Color(MADERA.r * 1.7, MADERA.g * 1.7, MADERA.b * 1.7))
	madera.uv1_world_triplanar = false
	madera.roughness = 0.8
	return madera
