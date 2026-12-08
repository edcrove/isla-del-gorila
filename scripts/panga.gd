class_name Panga
## La panga de la sabana (lo que el machete en la isla y el pico en la
## montaña): el machete de África oriental, como en la ficha
## arte-concepto/nivel-3/: hoja ancha y pesada de un solo filo que se ensancha
## hacia la punta, cortada en ángulo, y mango de madera con dos remaches.
## Mide 60 cm. Está en los mismos ejes que el machete (ver Pico): la hoja a lo
## largo de Y, la empuñadura 22 cm por debajo del origen, el filo hacia +Z.

const EMPUNADURA := Vector2(-0.32, -0.17)
const BASE_HOJA := -0.17
const PUNTA := 0.28
## Ancho de la hoja (del lomo, en Z = 0, hacia el filo, +Z) en la base y en la
## punta; la punta se corta en ángulo, del lomo hacia abajo del filo.
const ANCHO_BASE := 0.045
const ANCHO_PUNTA := 0.075
const CORTE := 0.06
const ESPESOR := 0.006
const ACERO := Color(0.55, 0.56, 0.58)
const MADERA := Color(0.33, 0.2, 0.11)


static func crear() -> Node3D:
	var panga := Node3D.new()
	panga.name = "Panga"
	# Acero gastado: manchas de óxido y rayones por ruido (la rugosidad y el
	# color cambian a lo largo de la hoja).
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
	acero.roughness = 0.55
	acero.roughness_texture = manchas
	acero.uv1_triplanar = true
	acero.uv1_scale = Vector3.ONE * 3.0
	# Mango de madera con veta (Poly Haven, CC0), pegada a la panga (no al
	# mundo, que la haría correr al moverla).
	var madera := Fabrica.material_textura("tablas", 9.0, Color(MADERA.r * 1.7, MADERA.g * 1.7, MADERA.b * 1.7))
	madera.uv1_world_triplanar = false
	madera.roughness = 0.8
	# La hoja: un perfil de cinco puntos en el plano YZ, con espesor en X.
	var perfil := PackedVector2Array([
		Vector2(BASE_HOJA, -0.006),
		Vector2(PUNTA, -0.006),
		Vector2(PUNTA - CORTE, ANCHO_PUNTA),
		Vector2(BASE_HOJA + 0.03, ANCHO_BASE),
		Vector2(BASE_HOJA, ANCHO_BASE * 0.7),
	])
	var hoja := MeshInstance3D.new()
	hoja.mesh = _prisma(perfil, ESPESOR)
	hoja.material_override = acero
	panga.add_child(hoja)
	# El mango, ovalado, con la virola de metal y dos remaches.
	var mango := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 0.017
	cilindro.bottom_radius = 0.019
	cilindro.height = EMPUNADURA.y - EMPUNADURA.x
	cilindro.radial_segments = 10
	mango.mesh = cilindro
	mango.material_override = madera
	mango.position = Vector3(0.0, (EMPUNADURA.x + EMPUNADURA.y) * 0.5, 0.012)
	mango.scale = Vector3(0.8, 1.0, 1.1)
	panga.add_child(mango)
	for y in [EMPUNADURA.x + 0.04, EMPUNADURA.y - 0.04]:
		var remache := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = 0.005
		esfera.height = 0.01
		remache.mesh = esfera
		remache.material_override = acero
		remache.position = Vector3(0.015, y, 0.012)
		panga.add_child(remache)
	return panga


## Un prisma de "espesor" (en X) con el perfil (y, z) dado, en sentido horario.
static func _prisma(perfil: PackedVector2Array, espesor: float) -> ArrayMesh:
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := perfil.size()
	for lado in [-1.0, 1.0]:
		var x: float = lado * espesor * 0.5
		for i in range(1, n - 1):
			var a := Vector3(x, perfil[0].x, perfil[0].y)
			var b := Vector3(x, perfil[i].x, perfil[i].y)
			var c := Vector3(x, perfil[i + 1].x, perfil[i + 1].y)
			if lado > 0.0:
				for v in [a, b, c]:
					mallas.add_vertex(v)
			else:
				for v in [a, c, b]:
					mallas.add_vertex(v)
	for i in n:
		var p := perfil[i]
		var q := perfil[(i + 1) % n]
		var a := Vector3(-espesor * 0.5, p.x, p.y)
		var b := Vector3(espesor * 0.5, p.x, p.y)
		var c := Vector3(espesor * 0.5, q.x, q.y)
		var d := Vector3(-espesor * 0.5, q.x, q.y)
		for v in [a, b, c, a, c, d]:
			mallas.add_vertex(v)
	mallas.generate_normals()
	var malla := mallas.commit()
	return malla
