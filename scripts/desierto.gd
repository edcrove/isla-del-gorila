extends NivelAbierto
## Nivel 4: el desierto (PLAN_NIVEL_4.md). Se llega en el 4x4 de la sabana
## hasta un campamento al borde de la arena. El recorrido va de sur a norte
## (hacia -Z), a mediodía: el mar de dunas rojas (caracales en las crestas),
## el oasis con palmeras (buitres en las secas), el cañón seco (escorpiones
## entre las piedras), la pared del cañón que se trepa (arriba, balas) y el
## salar del rinoceronte, con árboles muertos y rocas: si el rinoceronte
## carga contra uno queda aturdido. Con el tesoro, el globo del borde del
## salar prende el quemador y lleva al bosque (nivel 5).

## Qué hay en cada tramo del sendero (del punto i al i + 1).
enum Zona { CAMPAMENTO, DUNAS, OASIS, CANON, PARED, LLEGADA }

const ZONAS := [
	Zona.CAMPAMENTO, Zona.DUNAS, Zona.DUNAS, Zona.DUNAS, Zona.OASIS,
	Zona.CANON, Zona.CANON, Zona.PARED, Zona.LLEGADA,
]
const ARENA_DESIERTO := Vector3(0.0, 0.0, -62.0)
const RADIO_SALAR := 24.0
const LUGAR_OASIS := Vector3(-14.0, 0.0, 108.0)
const RADIO_OASIS := 7.0
const NIVEL_AGUA_OASIS := -0.5
## La pared del cañón que se trepa: tramo, parte y a cuántos metros del medio
## del sendero queda su cara; alto, ancho y fondo.
const PARED := [7, 0.5, 5.0]
const ALTO_PARED_CANON := 5.0
const ANCHO_PARED_CANON := 7.0
const FONDO_PARED_CANON := 5.0
const TEXTURA_ARENA := "res://assets/texturas/coast_sand_01/coast_sand_01_%s_4k.jpg"
const TEXTURA_LATERITA := "res://assets/texturas/red_laterite_soil_stones/red_laterite_soil_stones_%s_2k.jpg"
## Árboles muertos y rocas del salar: la cobertura, y donde el rinoceronte
## se aturde si carga contra ellos.
const ARBOLES_SALAR := [Vector3(-12.0, 0.0, -54.0), Vector3(11.0, 0.0, -50.0), Vector3(-8.0, 0.0, -74.0), Vector3(14.0, 0.0, -70.0)]
const ROCAS_SALAR := [Vector3(0.0, 0.0, -48.0), Vector3(-16.0, 0.0, -64.0), Vector3(17.0, 0.0, -60.0), Vector3(-3.0, 0.0, -71.0)]

var _arena_material: StandardMaterial3D
var _roca_roja: StandardMaterial3D


func _configurar() -> void:
	nombre_nivel = "desierto"
	nivel_siguiente = "bosque"
	sendero = [
		Vector3(0.0, 0.0, 250.0),  # 0: el campamento
		Vector3(0.0, 0.0, 228.0),  # 1: empiezan las dunas
		Vector3(12.0, 0.0, 196.0),
		Vector3(-6.0, 0.0, 160.0),
		Vector3(-4.0, 0.0, 124.0),  # 4: el oasis
		Vector3(4.0, 0.0, 96.0),  # 5: entrada al cañón
		Vector3(-2.0, 0.0, 66.0),
		Vector3(2.0, 0.0, 36.0),  # 7: la pared del cañón
		Vector3(0.0, 0.0, 8.0),  # 8: arriba de la meseta
		Vector3(0.0, 0.0, -38.0),  # 9: entrada al salar
	]
	anchos = [24.0, 18.0, 16.0, 16.0, 24.0, 12.0, 9.0, 9.0, 14.0, 14.0]
	arena = ARENA_DESIERTO
	radio_arena = RADIO_SALAR
	# El globo sube 38 m: con el terreno de antes se veía dónde terminaba. Se
	# estira para los costados y para atrás; las plantas quedan donde estaban.
	terreno_desde = Vector2(-220.0, -260.0)
	terreno_hasta = Vector2(220.0, 280.0)
	plantas_desde = Vector2(-90.0, -110.0)
	plantas_hasta = Vector2(90.0, 280.0)
	semilla = 44
	relieve_camino = 0.3
	relieve_afuera = 1.2
	suelo = {
		"fondo": {"textura": TEXTURA_ARENA, "tinte": Color(1.25, 0.82, 0.55), "tinte_2": Color(1.1, 0.66, 0.42), "metros": 5.0},
		"camino": {"textura": TEXTURA_LATERITA, "tinte": Color(1.35, 1.0, 0.75), "metros": 3.0},
		"extra": {"textura": TEXTURA_ARENA, "tinte": Color(1.45, 1.42, 1.35), "metros": 3.0},
		"grietas": 0.75,
		"rugosidad_extra": 0.8,
	}
	# Mediodía: sol alto y blanco, sombras cortas, cielo celeste pálido.
	cielo = {
		"arriba": Color(0.28, 0.5, 0.85), "horizonte": Color(0.85, 0.82, 0.74),
		"suelo_horizonte": Color(0.85, 0.65, 0.45), "suelo_abajo": Color(0.5, 0.35, 0.22),
		"sol": Color(1.0, 0.97, 0.9), "energia_sol": 1.7, "giro_sol": Vector3(-68.0, -30.0, 0.0),
		"ambiente": 0.7, "niebla": Color(0.95, 0.85, 0.7), "densidad_niebla": 0.0016,
		"niebla_volumetrica": 0.0015, "exposicion": 0.95,
	}
	# 15 animales: 5 caracales (dos parejas en las dunas, uno en la meseta),
	# 6 escorpiones en el cañón y 3 buitres; uno más al entrar al salar.
	animales = [
		["caracal", 1, 0.6, 9.0], ["caracal", 2, 0.35, 9.0], ["caracal", 2, 0.55, -10.0],
		["caracal", 3, 0.45, -9.0], ["caracal", 3, 0.7, 10.0],
		["escorpion", 5, 0.3, 2.5], ["escorpion", 5, 0.75, -2.5], ["escorpion", 6, 0.2, -2.0],
		["escorpion", 6, 0.5, 2.0], ["escorpion", 6, 0.8, -2.5], ["escorpion", 7, 0.15, 2.0],
		["caracal", 8, 0.4, 5.0],
	]
	aves = [["buitre", 4, 0.3, 9.0], ["buitre", 4, 0.75, 10.0], ["buitre", 7, 0.6, 11.0]]
	# Balas: tiros que hacen falta (19) / balas del camino (12 + 3 arriba de la
	# pared) = 1,27, dentro de la meta de 1,2 a 1,4 (PLAN_NIVEL_4.md).
	# 7 pilas (21 balas, lo que piden los animales del camino; antes 12).
	pilas_de_balas = [[0, 0.5], [1, 0.4], [2, 0.5], [3, 0.5], [4, 0.2], [5, 0.1], [6, 0.3]]
	lugares_de_corazones = [[0, 0.6], [4, 0.5], [6, 0.9], [8, 0.6]]
	especie_jefe = "rinoceronte"
	nombre_jefe = "Rinoceronte"
	lugar_jefe = ARENA_DESIERTO + Vector3(0.0, 0.0, -8.0)
	vehiculo = "globo"
	lugar_vehiculo = ARENA_DESIERTO + Vector3(0.0, 0.0, -RADIO_SALAR - 2.5)
	aviso_inicio = "Llegaste al desierto. Cruzá las dunas y el cañón hasta el salar"
	aviso_jefe = "¡El rinoceronte! Ponete delante de una roca o un árbol: si carga y choca, queda aturdido"
	aviso_vencido = "¡Venciste al rinoceronte! Agarrá el tesoro del salar"
	aviso_cofre = "¡Tenés el tesoro! El globo prendió el quemador: subite a la canasta"
	aviso_falta_oro = "Primero vencé al rinoceronte y agarrá el tesoro"
	arma_secundaria = "cimitarra"
	musica = "selva"
	# En la pelea se reponen balas y corazones (con menos, el bot de siempre
	# llegaba sin balas a la mitad de la pelea con el rinoceronte).
	espera_reponer_corazon = 30.0
	espera_reponer_balas = 4.5
	balas_por_reposicion = 4
	balas_arena_minimo = 9


## Las dunas: crestas largas y altas fuera del paso (el sendero va por los
## valles); el cañón: paredes de roca a los costados; la meseta, alta.
func _relieve(x: float, z: float, afuera: float, h: float) -> float:
	var en_sendero := _sobre_el_sendero(x, z)
	var zona: int = ZONAS[mini(en_sendero["tramo"], ZONAS.size() - 1)]
	var cresta := absf(sin(x * 0.11 + z * 0.035 + _ruido.get_noise_2d(x * 0.3, z * 0.3) * 2.0))
	var dunas := pow(1.0 - cresta, 1.5) * 11.0 * smoothstep(0.5, 9.0, afuera)
	var dunas_peso := 1.0
	if zona in [Zona.CANON, Zona.PARED]:
		dunas_peso = 0.3
		h += smoothstep(0.0, 4.0, afuera) * (9.0 + _ruido.get_noise_2d(x * 0.5, z * 0.5) * 2.0)
	elif zona == Zona.CAMPAMENTO or zona == Zona.LLEGADA:
		dunas_peso = 0.5
	h += dunas * dunas_peso
	# La meseta arriba de la pared y el salar, más altos que el cañón.
	var arriba := smoothstep(sendero[7].z, sendero[8].z, z)
	h += arriba * ALTO_PARED_CANON * (1.0 - smoothstep(0.0, 3.0, afuera) * 0.0)
	# El oasis, un pozo con agua.
	var al_oasis := Vector2(x - LUGAR_OASIS.x, z - LUGAR_OASIS.z).length()
	if al_oasis < RADIO_OASIS + 2.0:
		h = minf(h, lerpf(h, -1.2, smoothstep(RADIO_OASIS + 2.0, RADIO_OASIS - 2.0, al_oasis)))
	# El salar, chato.
	var al_salar := Vector2(x - arena.x, z - arena.z).length()
	h = lerpf(h, ALTO_PARED_CANON + _ruido.get_noise_2d(x, z) * 0.15, 1.0 - smoothstep(RADIO_SALAR - 2.0, RADIO_SALAR + 8.0, al_salar))
	return h


## La sal blanca y agrietada del salar.
func _marca_extra(x: float, z: float) -> float:
	var al_salar := Vector2(x - arena.x, z - arena.z).length()
	return 1.0 - smoothstep(RADIO_SALAR - 1.0, RADIO_SALAR + 6.0, al_salar)


func _crear_paisaje() -> void:
	_roca_roja = _material_textura("rock_face_03", 3.0, Color(1.25, 0.72, 0.5))
	_arena_material = _material_textura("aerial_rocks_02", 2.0, Color(1.2, 0.85, 0.6))
	_crear_campamento()
	_crear_estacas()
	_crear_oasis()
	_crear_canon()
	_crear_pared()
	_crear_salar()
	_crear_rocas_sueltas()


## La pista de tierra del campamento: la carpa, bidones y el 4x4 que los trajo
## de la sabana, estacionado.
func _crear_campamento() -> void:
	# Carpa de lona y bidones de chapa (ver Campamento; eran un prisma y
	# cilindros de un solo color).
	var carpa := Campamento.carpa(Color(0.78, 0.7, 0.52), 3.4, 3.2, 2.3)
	var lugar_carpa := Vector3(-9.0, 0.0, 244.0)
	lugar_carpa.y = altura(lugar_carpa.x, lugar_carpa.z)
	add_child(carpa)
	carpa.global_position = lugar_carpa
	carpa.rotation_degrees.y = 15.0 + 180.0
	for i in 4:
		var lugar := Vector3(-6.5 + i * 0.7, 0.0, 240.5 + (i % 2) * 0.6)
		lugar.y = altura(lugar.x, lugar.z)
		var bidon := Campamento.bidon([Color(0.55, 0.14, 0.1), Color(0.2, 0.33, 0.24)][i % 2])
		add_child(bidon)
		bidon.global_position = lugar
		bidon.rotation.y = i * 1.3
	# Una bandera en el campamento (de día, sin antorchas).
	var mastil := Vector3(7.0, 0.0, 246.0)
	mastil.y = altura(mastil.x, mastil.z)
	add_child(Fabrica.cilindro(0.06, 4.5, Color(0.42, 0.3, 0.18), mastil + Vector3.UP * 2.25))
	add_child(Fabrica.caja(Vector3(0.03, 0.8, 1.2), Color(0.9, 0.75, 0.2), mastil + Vector3(0.0, 4.0, 0.62)))
	var land_rover := LandRover.new()
	land_rover.name = "LandRoverLlegada"
	add_child(land_rover)
	var lugar_4x4 := Vector3(9.0, 0.0, 238.0)
	land_rover.global_position = lugar_4x4 + Vector3.UP * altura(lugar_4x4.x, lugar_4x4.z)
	land_rover.rotation.y = Fabrica.angulo_hacia(Vector3(0.3, 0.0, 1.0))
	_obstaculos.append(Vector4(lugar_4x4.x, lugar_4x4.z, 3.0, 0.0))


## Estacas de madera a los dos lados del camino por las dunas, y mojones en el
## cañón (de día no van antorchas).
func _crear_estacas() -> void:
	for tramo in range(1, 5):
		var pasos := int(_largo[tramo] / 9.0)
		for i in pasos:
			var lugar := _al_costado(tramo, (i + 0.5) / pasos, 2.6 * (1.0 if i % 2 == 0 else -1.0))
			_estaca(lugar)
	for tramo in [5, 6]:
		var pasos := int(_largo[tramo] / 12.0)
		for i in pasos:
			_mojon(_al_costado(tramo, (i + 0.5) / pasos, 3.0 * (1.0 if i % 2 == 0 else -1.0)), _roca_roja)


## El oasis: el agua verde, palmeras datileras (algunas secas, donde esperan
## los buitres) y el pozo de piedra.
func _crear_oasis() -> void:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.05
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	var relieve := NoiseTexture2D.new()
	relieve.noise = ruido
	relieve.seamless = true
	relieve.as_normal_map = true
	var agua := ShaderMaterial.new()
	agua.shader = load("res://shaders/agua.gdshader")
	agua.set_shader_parameter("es_rio", true)
	agua.set_shader_parameter("color_hondo", Color(0.06, 0.2, 0.16))
	agua.set_shader_parameter("color_orilla", Color(0.15, 0.32, 0.22))
	agua.set_shader_parameter("color_destello", Color(0.5, 0.65, 0.55))
	agua.set_shader_parameter("ruido", textura)
	agua.set_shader_parameter("ruido_relieve", relieve)
	var disco := CylinderMesh.new()
	disco.top_radius = RADIO_OASIS + 1.6
	disco.bottom_radius = RADIO_OASIS + 1.6
	disco.height = 0.02
	var charca := MeshInstance3D.new()
	charca.name = "Oasis"
	charca.mesh = disco
	charca.material_override = agua
	charca.position = LUGAR_OASIS + Vector3.UP * NIVEL_AGUA_OASIS
	add_child(charca)
	var verdes := 0
	for i in 12:
		var angulo := TAU * i / 12.0 + _azar.randf_range(-0.2, 0.2)
		var lugar := LUGAR_OASIS + Vector3(cos(angulo), 0.0, sin(angulo)) * (RADIO_OASIS + _azar.randf_range(1.5, 4.0))
		var alto := _azar.randf_range(5.0, 7.5)
		var seca := i % 4 == 0
		# Ninguna sobre el sendero ni pegada a él (el tronco es sólido). Antes
		# este filtro terminaba en "pass" y no hacía nada.
		if _fuera_del_recorrido(lugar.x, lugar.z) < 1.5:
			continue
		_palmera(lugar, alto, seca)
		verdes += 0 if seca else 1
	# Más palmeras sueltas por el oasis, del otro lado del sendero.
	for i in 6:
		var lugar := _al_costado(4, _azar.randf_range(0.2, 0.8), _azar.randf_range(8.0, 14.0))
		_palmera(lugar, _azar.randf_range(5.0, 8.0), i == 2)
	# El pozo de piedra, junto al sendero.
	var pozo := _al_costado(4, 0.55, 5.0)
	pozo.y = altura(pozo.x, pozo.z)
	var brocal := CylinderMesh.new()
	brocal.top_radius = 0.9
	brocal.bottom_radius = 1.0
	brocal.height = 0.8
	var piedra := MeshInstance3D.new()
	piedra.mesh = brocal
	piedra.material_override = _material_textura("mossy_stone_wall", 1.5, Color(1.2, 1.0, 0.85))
	piedra.position = pozo + Vector3.UP * 0.4
	add_child(piedra)
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	cuerpo.add_child(Fabrica.colision_caja(Vector3(1.9, 0.8, 1.9), pozo + Vector3.UP * 0.4))
	add_child(cuerpo)
	for x in [-0.8, 0.8]:
		add_child(Fabrica.cilindro(0.05, 1.6, Color(0.4, 0.28, 0.16), pozo + Vector3(x, 1.2, 0.0)))
	var travesano := Fabrica.cilindro(0.05, 1.7, Color(0.4, 0.28, 0.16), pozo + Vector3(0.0, 2.0, 0.0))
	travesano.rotation.z = PI / 2.0
	add_child(travesano)
	_obstaculos.append(Vector4(pozo.x, pozo.z, 1.2, 0.0))


## Una palmera datilera: tronco curvo con anillos y una copa de hojas largas
## que cuelgan (la seca, sin hojas o con hojas marrones caídas).
func _palmera(lugar: Vector3, alto: float, seca: bool) -> void:
	lugar.y = altura(lugar.x, lugar.z) - 0.1
	# Las verdes, el modelo de Tripo (ver CREDITOS.md); las secas, por código.
	var modelo := _malla_de("res://assets/modelos/plantas/palmera_datilera/palmera_datilera.glb")
	if modelo and not seca:
		var instancia := MeshInstance3D.new()
		instancia.mesh = modelo
		instancia.position = lugar
		instancia.rotation.y = _azar.randf() * TAU
		instancia.scale = Vector3.ONE * alto / 7.0
		add_child(instancia)
		var choque := StaticBody3D.new()
		choque.collision_layer = Reglas.CAPA_MUNDO
		choque.add_child(Fabrica.colision_caja(Vector3(0.5, 3.0, 0.5), Vector3.UP * 1.5))
		add_child(choque)
		choque.global_position = lugar
		_obstaculos.append(Vector4(lugar.x, lugar.z, 0.6, 0.0))
		return
	var nodo := Node3D.new()
	nodo.position = lugar
	nodo.rotation.y = _azar.randf() * TAU
	add_child(nodo)
	var corteza := _material_textura("bark_brown_02", 0.6, Color(0.95, 0.8, 0.6))
	var inclina := _azar.randf_range(0.0, 0.18)
	var anterior := Vector3.ZERO
	var tramos := 6
	for i in tramos:
		var t := float(i + 1) / tramos
		var punto := Vector3(sin(inclina) * alto * t * t, alto * t, 0.0)
		var cilindro := CylinderMesh.new()
		cilindro.top_radius = 0.2 - 0.04 * t
		cilindro.bottom_radius = 0.24 - 0.04 * t
		cilindro.height = anterior.distance_to(punto)
		cilindro.radial_segments = 8
		var pieza := MeshInstance3D.new()
		pieza.mesh = cilindro
		pieza.material_override = corteza
		var y := (punto - anterior).normalized()
		var x := y.cross(Vector3.FORWARD).normalized()
		pieza.transform = Transform3D(Basis(x, y, x.cross(y)), (anterior + punto) * 0.5)
		nodo.add_child(pieza)
		anterior = punto
	var hojas := Fabrica.material(Color(0.42, 0.33, 0.15) if seca else Color(0.25, 0.42, 0.14))
	hojas.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cuantas := 3 if seca else 11
	for i in cuantas:
		var angulo := TAU * i / cuantas + _azar.randf_range(-0.15, 0.15)
		var largo := _azar.randf_range(2.2, 3.2)
		var cae := _azar.randf_range(0.5, 0.9) if not seca else 1.4
		var hoja := MeshInstance3D.new()
		var lamina := BoxMesh.new()
		lamina.size = Vector3(0.5, 0.02, largo)
		hoja.mesh = lamina
		hoja.material_override = hojas
		hoja.position = anterior + Vector3(cos(angulo), 0.0, sin(angulo)) * largo * 0.42 + Vector3.DOWN * largo * 0.2 * cae
		hoja.rotation = Vector3(cae * 0.45, -angulo + PI / 2.0, 0.0)
		nodo.add_child(hoja)
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	var forma := CollisionShape3D.new()
	var cilindro_choque := CylinderShape3D.new()
	cilindro_choque.radius = 0.3
	cilindro_choque.height = 3.0
	forma.shape = cilindro_choque
	forma.position = Vector3.UP * 1.5
	cuerpo.add_child(forma)
	nodo.add_child(cuerpo)
	_obstaculos.append(Vector4(lugar.x, lugar.z, 0.6, 0.0))


## El cañón seco: paredes de roca roja a los dos lados y piedras planas sueltas
## en el piso (debajo esperan los escorpiones).
func _crear_canon() -> void:
	for tramo in [5, 6]:
		var pasos := int(_largo[tramo] / 3.5)
		for i in pasos:
			for lado in [-1.0, 1.0]:
				var parte := (i + _azar.randf_range(0.2, 0.8)) / pasos
				var en_sendero := _sobre_el_sendero(sendero[tramo].lerp(sendero[tramo + 1], parte).x, sendero[tramo].lerp(sendero[tramo + 1], parte).z)
				var lugar := _al_costado(tramo, parte, lado * (_ancho(en_sendero) * 0.5 + _azar.randf_range(0.8, 2.5)))
				var alto := _azar.randf_range(5.0, 9.0)
				lugar.y = altura(lugar.x, lugar.z) + alto * 0.3
				_roca(lugar, Vector3(_azar.randf_range(3.0, 5.0), alto, _azar.randf_range(3.0, 5.0)), _roca_roja)
	# Piedras planas en el piso.
	for i in 16:
		var tramo := 5 + i % 2
		var lugar := _al_costado(tramo, _azar.randf(), _azar.randf_range(-3.5, 3.5))
		var radio := _azar.randf_range(0.5, 0.9)
		var losa := MeshInstance3D.new()
		losa.mesh = _malla_de_roca(i % 6)
		losa.material_override = _roca_roja
		losa.scale = Vector3(radio * 2.0, radio * 0.35, radio * 1.6)
		losa.position = Vector3(lugar.x, altura(lugar.x, lugar.z) + 0.05, lugar.z)
		losa.rotation.y = _azar.randf() * TAU
		add_child(losa)


## La pared del cañón: se trepa a la meseta (como el kopje de la sabana);
## arriba, tres cartuchos y rocas con forma de hongo.
func _crear_pared() -> void:
	var tramo: int = PARED[0]
	var pie := _al_costado(tramo, PARED[1], PARED[2])
	var afuera := (pie - sendero[tramo].lerp(sendero[tramo + 1], PARED[1])) * Vector3(1, 0, 1)
	afuera = afuera.normalized()
	pie.y = altura(pie.x, pie.z)
	var roca := RocaTrepable.new()
	roca.name = "ParedCanon"
	add_child(roca)
	roca.look_at_from_position(pie, pie + afuera, Vector3.UP)
	roca.armar(ANCHO_PARED_CANON + 2.0, ANCHO_PARED_CANON - 1.0, ALTO_PARED_CANON, FONDO_PARED_CANON, _roca_roja)
	_obstaculos.append(Vector4(pie.x + afuera.x * FONDO_PARED_CANON * 0.5, pie.z + afuera.z * FONDO_PARED_CANON * 0.5, ANCHO_PARED_CANON * 0.5, 0.0))
	var arriba := pie + afuera * FONDO_PARED_CANON * 0.5 + Vector3.UP * ALTO_PARED_CANON
	for j in balas_por_pila:
		var objeto := Recolectable.new()
		objeto.tipo = Recolectable.Tipo.BALA
		objeto.add_to_group("balas_nivel")
		add_child(objeto)
		objeto.global_position = arriba + Vector3(cos(TAU * j / balas_por_pila), 0.0, sin(TAU * j / balas_por_pila)) * 0.45
	# Rocas con forma de hongo en la meseta: un pie angosto y un sombrero ancho.
	for i in 5:
		var lugar := _al_costado(8, _azar.randf_range(0.1, 0.9), (1.0 if i % 2 == 0 else -1.0) * _azar.randf_range(9.0, 14.0))
		lugar.y = altura(lugar.x, lugar.z)
		var alto := _azar.randf_range(2.5, 4.5)
		var pie_hongo := MeshInstance3D.new()
		pie_hongo.mesh = _malla_de_roca(i % 6)
		pie_hongo.material_override = _roca_roja
		pie_hongo.scale = Vector3(1.0, alto, 1.0)
		pie_hongo.position = lugar + Vector3.UP * alto * 0.45
		add_child(pie_hongo)
		_roca(lugar + Vector3.UP * alto, Vector3(3.2, 1.4, 2.8), _roca_roja)


## El salar: árboles muertos negros y rocas (la cobertura contra el
## rinoceronte) y el borde de dunas.
func _crear_salar() -> void:
	var negro := _material_textura("bark_brown_02", 0.8, Color(0.25, 0.2, 0.18))
	for lugar: Vector3 in ARBOLES_SALAR:
		_arbol_muerto(lugar, negro)
	for lugar: Vector3 in ROCAS_SALAR:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) + 0.6
		_roca(donde, Vector3(2.6, 1.8, 2.2), _arena_material)


func _arbol_muerto(lugar: Vector3, material: Material) -> void:
	lugar.y = altura(lugar.x, lugar.z) - 0.1
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	add_child(cuerpo)
	cuerpo.global_position = lugar
	var alto := _azar.randf_range(3.5, 5.0)
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.18
	tronco.bottom_radius = 0.4
	tronco.height = alto
	tronco.radial_segments = 8
	var instancia := MeshInstance3D.new()
	instancia.mesh = tronco
	instancia.material_override = material
	instancia.position.y = alto * 0.5
	instancia.rotation.z = _azar.randf_range(-0.12, 0.12)
	cuerpo.add_child(instancia)
	for i in 5:
		var angulo := TAU * i / 5.0 + _azar.randf_range(-0.3, 0.3)
		var desde := Vector3.UP * alto * _azar.randf_range(0.55, 0.95)
		var hacia := Vector3(cos(angulo), _azar.randf_range(0.3, 0.9), sin(angulo)).normalized()
		var largo := _azar.randf_range(1.0, 2.2)
		var rama := CylinderMesh.new()
		rama.top_radius = 0.03
		rama.bottom_radius = 0.1
		rama.height = largo
		rama.radial_segments = 6
		var pieza := MeshInstance3D.new()
		pieza.mesh = rama
		pieza.material_override = material
		var y := hacia
		var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
		pieza.transform = Transform3D(Basis(x, y, x.cross(y)), desde + hacia * largo * 0.5)
		cuerpo.add_child(pieza)
	var forma := CollisionShape3D.new()
	var cilindro := CylinderShape3D.new()
	cilindro.radius = 0.45
	cilindro.height = alto
	forma.shape = cilindro
	forma.position.y = alto * 0.5
	cuerpo.add_child(forma)
	_obstaculos.append(Vector4(lugar.x, lugar.z, 0.9, 0.0))


## Rocas sueltas por las dunas, fuera del paso.
func _crear_rocas_sueltas() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 9
	for lugar in _lugares_afuera(40, 4.0, 40.0, Vector2(0.8, 2.2), azar, 0.3):
		var tamano := Vector3(1.6, 0.9, 1.4) * lugar.basis.get_scale().x
		var donde := lugar.origin + Vector3.UP * tamano.y * 0.3
		_roca(donde, tamano, _arena_material)


func _agua_en(x: float, z: float) -> float:
	return NIVEL_AGUA_OASIS if Vector2(x - LUGAR_OASIS.x, z - LUGAR_OASIS.z).length() < RADIO_OASIS + 1.6 else -INF
