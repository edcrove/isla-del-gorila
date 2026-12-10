class_name Campamento
extends RefCounted
## Las cosas de los campamentos (la carpa, los bidones, los techos de paja),
## con materiales hechos por código: lona con trama, chapa pintada con
## manchas de óxido y paja en hebras. Antes eran prismas y cilindros de un
## solo color, sin textura (auditoría del 10/12, fila 38).

static var _materiales := {}


## Lona: trama fina con algo de relieve y manchas de tierra.
static func material_lona(color: Color) -> StandardMaterial3D:
	var clave := "lona" + color.to_html()
	if _materiales.has(clave):
		return _materiales[clave]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _ruido(0.09, color.darkened(0.18), color.lightened(0.06), 1)
	mat.normal_enabled = true
	mat.normal_texture = _ruido(0.35, Color.BLACK, Color.WHITE, 2, true)
	mat.normal_scale = 0.5
	mat.roughness = 0.95
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE * 0.6
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_materiales[clave] = mat
	return mat


## Chapa pintada (bidones): el color con manchas de óxido y algo de brillo.
static func material_chapa(color: Color) -> StandardMaterial3D:
	var clave := "chapa" + color.to_html()
	if _materiales.has(clave):
		return _materiales[clave]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _ruido(0.12, Color(0.42, 0.24, 0.12), color, 3, false, 0.25)
	mat.metallic = 0.45
	mat.roughness = 0.55
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE * 0.9
	_materiales[clave] = mat
	return mat


## Paja de techo: hebras finas a lo largo (la textura estirada en un sentido).
static func material_paja(color: Color) -> StandardMaterial3D:
	var clave := "paja" + color.to_html()
	if _materiales.has(clave):
		return _materiales[clave]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _ruido(0.6, color.darkened(0.4), color.lightened(0.15), 4)
	mat.normal_enabled = true
	mat.normal_texture = _ruido(0.6, Color.BLACK, Color.WHITE, 4, true)
	mat.roughness = 1.0
	# Estirada: hebras que bajan por la pendiente del techo.
	mat.uv1_scale = Vector3(16.0, 1.2, 1.0)
	_materiales[clave] = mat
	return mat


## Una carpa de dos aguas: dos paños de lona, la de atrás cerrada y la de
## adelante con la entrada oscura, el palo de la cumbrera, vientos y estacas.
## Sólida (choca). Mira hacia -Z.
static func carpa(color: Color, largo := 3.4, ancho := 3.0, alto := 2.2) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	var lona := material_lona(color)
	var inclinacion := atan2(alto, ancho * 0.5)
	var lado_paño := Vector2(ancho * 0.5, alto).length()
	for lado in [-1.0, 1.0]:
		var paño := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3(lado_paño, 0.04, largo)
		paño.mesh = caja
		paño.material_override = lona
		paño.position = Vector3(lado * ancho * 0.25, alto * 0.5, 0.0)
		paño.rotation.z = -lado * inclinacion
		cuerpo.add_child(paño)
	# Las puntas: atrás cerrada; adelante, la lona y la entrada oscura.
	for punta in [-1.0, 1.0]:
		var tapa := MeshInstance3D.new()
		var prisma := PrismMesh.new()
		prisma.size = Vector3(ancho, alto, 0.03)
		tapa.mesh = prisma
		tapa.material_override = lona
		tapa.position = Vector3(0.0, alto * 0.5, punta * largo * 0.5)
		cuerpo.add_child(tapa)
	var entrada := MeshInstance3D.new()
	var hueco := PrismMesh.new()
	hueco.size = Vector3(ancho * 0.45, alto * 0.72, 0.02)
	entrada.mesh = hueco
	entrada.material_override = Fabrica.material(Color(0.06, 0.05, 0.04))
	entrada.position = Vector3(0.0, alto * 0.36, -largo * 0.5 - 0.02)
	cuerpo.add_child(entrada)
	var madera := Color(0.4, 0.3, 0.2)
	var cumbrera := Fabrica.cilindro(0.04, largo + 0.5, madera, Vector3(0.0, alto + 0.02, 0.0))
	cumbrera.rotation.x = PI / 2.0
	cuerpo.add_child(cumbrera)
	for punta in [-1.0, 1.0]:
		cuerpo.add_child(Fabrica.cilindro(0.035, alto + 0.15, madera, Vector3(0.0, (alto + 0.15) * 0.5, punta * (largo * 0.5 + 0.2))))
		# Los vientos: de la punta del palo a una estaca en el piso.
		var punta_palo := Vector3(0.0, alto + 0.1, punta * (largo * 0.5 + 0.2))
		var estaca := Vector3(0.0, 0.05, punta * (largo * 0.5 + 1.6))
		var cuerda := Fabrica.cilindro(0.012, punta_palo.distance_to(estaca), Color(0.75, 0.7, 0.58), (punta_palo + estaca) * 0.5)
		cuerda.look_at_from_position((punta_palo + estaca) * 0.5, estaca, Vector3.RIGHT)
		cuerda.rotate_object_local(Vector3.RIGHT, PI / 2.0)
		cuerpo.add_child(cuerda)
		cuerpo.add_child(Fabrica.cilindro(0.03, 0.3, madera, estaca))
	cuerpo.add_child(Fabrica.colision_caja(Vector3(ancho, alto, largo), Vector3.UP * alto * 0.5))
	return cuerpo


## Un bidón de 200 litros: chapa pintada con dos aros y el borde de la tapa.
static func bidon(color: Color) -> Node3D:
	var bidon := Node3D.new()
	var chapa := material_chapa(color)
	var cuerpo := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 0.29
	cilindro.bottom_radius = 0.29
	cilindro.height = 0.88
	cuerpo.mesh = cilindro
	cuerpo.material_override = chapa
	cuerpo.position.y = 0.44
	bidon.add_child(cuerpo)
	for y in [0.3, 0.6, 0.87]:
		var aro := MeshInstance3D.new()
		var toro := TorusMesh.new()
		toro.inner_radius = 0.285
		toro.outer_radius = 0.31
		aro.mesh = toro
		aro.material_override = chapa
		aro.position.y = y
		bidon.add_child(aro)
	return bidon


## Ruido de colores entre "oscuro" y "claro" ("normal": mapa de relieve).
## "manchas" (0 a 1): cuánto del color "oscuro" aparece (para el óxido).
static func _ruido(frecuencia: float, oscuro: Color, claro: Color, semilla: int, normal := false, manchas := 0.5) -> NoiseTexture2D:
	var ruido := FastNoiseLite.new()
	ruido.seed = semilla
	ruido.frequency = frecuencia
	ruido.fractal_octaves = 4
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	textura.width = 256
	textura.height = 256
	if normal:
		textura.as_normal_map = true
		textura.bump_strength = 4.0
		return textura
	var degradado := Gradient.new()
	degradado.offsets = PackedFloat32Array([0.0, manchas, minf(manchas + 0.2, 1.0)])
	degradado.colors = PackedColorArray([oscuro, oscuro.lerp(claro, 0.5), claro])
	textura.color_ramp = degradado
	return textura
