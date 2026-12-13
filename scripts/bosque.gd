extends NivelAbierto
## Nivel 5: el bosque templado (PLAN_NIVEL_5.md). Se llega en el globo del
## desierto, que baja en un prado. Amanecer de otoño, sin niebla: el
## bosque de pinos y hayas (piaras de jabalíes), el arroyo con el dique de
## castores (alces en el agua), el bosque viejo (búhos), la cascada
## que se trepa (arriba, jabalíes y balas) y el claro del oso frente a la
## cueva. Con el tesoro, el hidroavión amarrado al muelle del lago arranca y
## lleva al Ártico (nivel 6).

## El lago grande al noreste del claro (como en el mapa de arte concepto): de
## unos 340 x 280 m, con la orilla irregular en pendiente, juncos y piedras, una
## isla, y montañas del otro lado. Cerca del claro la orilla es pareja para que
## no se meta en la pelea. Un muelle sale del claro hacia el lago y termina en
## una plataforma en T; el hidroavión (22,5 m de envergadura) espera amarrado
## detrás de ella, mirando al agua abierta.
const LAGO := Vector3(175.0, 0.0, -135.0)
const RADIOS_LAGO := Vector2(170.0, 140.0)
const ISLA := Vector3(255.0, 0.0, -180.0)
## Hacia dónde sale el muelle desde el medio del claro, dónde empieza y
## termina (metros desde el medio) y el ancho de la T.
const RUMBO_MUELLE := Vector3(0.8956, 0.0, -0.4452)
const MUELLE_DESDE := 20.0
const MUELLE_HASTA := 64.0
const ANCHO_T := 14.0
## El agua del lago queda unos centímetros debajo de la orilla, que está a la
## altura del terreno de alrededor (pedido de Ed: el lago no va en un hueco).
const NIVEL_AGUA := -0.1
const ORILLA := NIVEL_AGUA + 0.08
## El fondo del lago y cuánto suben las lomas que lo rodean.
const FONDO_LAGO := -4.0
const ALTO_LOMAS := 10.0
const ALTO_MONTANAS := 45.0
## El arroyo cruza el sendero de oeste a este a esta z.
const Z_ARROYO := 122.0
const ANCHO_ARROYO := 12.0
## La cascada: tramo, parte y a cuántos metros del medio queda la cara.
const CASCADA := [6, 0.5, 5.5]
const ALTO_CASCADA := 5.5
const ARENA_OSO := Vector3(0.0, 0.0, -48.0)
const RADIO_CLARO := 22.0
const TEXTURA_HOJAS := "res://assets/texturas/forest_leaves_02/forest_leaves_02_%s_2k.jpg"
const TEXTURA_BARRO := "res://assets/texturas/brown_mud_leaves_01/brown_mud_leaves_01_%s_4k.jpg"
const TRONCOS_CLARO := [Vector3(-11.0, 0.0, -42.0), Vector3(12.0, 0.0, -40.0), Vector3(-6.0, 0.0, -56.0)]
const ROCAS_CLARO := [Vector3(8.0, 0.0, -54.0), Vector3(-15.0, 0.0, -50.0), Vector3(3.0, 0.0, -36.0)]

var _corteza: StandardMaterial3D
var _musgo: StandardMaterial3D
var _material_roca: StandardMaterial3D


func _configurar() -> void:
	nombre_nivel = "bosque"
	nivel_siguiente = "artico"
	sendero = [
		Vector3(0.0, 0.0, 250.0),  # 0: el prado donde bajó el globo
		Vector3(0.0, 0.0, 226.0),  # 1: entra al bosque
		Vector3(-10.0, 0.0, 192.0),
		Vector3(6.0, 0.0, 156.0),
		Vector3(0.0, 0.0, 130.0),  # 4: el arroyo
		Vector3(-4.0, 0.0, 100.0),  # 5: el bosque viejo
		Vector3(4.0, 0.0, 62.0),
		Vector3(0.0, 0.0, 30.0),  # 7: arriba de la cascada
		Vector3(0.0, 0.0, -24.0),  # 8: entrada al claro del oso
	]
	anchos = [26.0, 16.0, 14.0, 14.0, 18.0, 14.0, 10.0, 14.0, 12.0]
	arena = ARENA_OSO
	radio_arena = RADIO_CLARO
	terreno_desde = Vector2(-160.0, -380.0)
	terreno_hasta = Vector2(420.0, 280.0)
	celda = 2.5
	# Se camina entre los árboles hasta 20 m afuera del sendero.
	margen_limites = 20.0
	semilla = 55
	relieve_camino = 0.3
	relieve_afuera = 2.2
	suelo = {
		"fondo": {"textura": TEXTURA_HOJAS, "tinte": Color(1.05, 0.85, 0.6), "tinte_2": Color(0.85, 0.6, 0.38), "metros": 4.0},
		"camino": {"textura": TEXTURA_BARRO, "tinte": Color(0.8, 0.68, 0.55), "metros": 3.0},
		"extra": {"textura": TEXTURA_BARRO, "tinte": Color(0.45, 0.38, 0.28), "metros": 3.0},
		"rugosidad_extra": 0.5,
	}
	# Amanecer de otoño: sol bajo y dorado. Sin niebla (pedido de Ed, 11/12).
	cielo = {
		"arriba": Color(0.42, 0.55, 0.72), "horizonte": Color(0.95, 0.78, 0.6),
		# Debajo del horizonte, el color de la niebla: al despegar el hidroavión
		# se ve más allá del terreno y quedaba una franja marrón.
		"suelo_horizonte": Color(0.82, 0.78, 0.72), "suelo_abajo": Color(0.7, 0.66, 0.6),
		"sol": Color(1.0, 0.82, 0.6), "energia_sol": 1.2, "giro_sol": Vector3(-18.0, 60.0, 0.0),
		"ambiente": 0.55, "niebla": Color(0.82, 0.78, 0.72), "densidad_niebla": 0.0,
		"niebla_volumetrica": 0.0, "exposicion": 1.05,
	}
	# 18 animales: 11 jabalíes en piaras, 3 alces y 4 búhos.
	animales = [
		["jabali", 1, 0.7, 7.0, 2, 2.0], ["jabali", 2, 0.6, -7.0, 3, 2.2],
		["alce", 3, 0.85, -9.0], ["alce", 4, 0.5, 9.0], ["alce", 5, 0.4, -9.0],
		["jabali", 7, 0.3, 5.0, 3, 2.0], ["jabali", 7, 0.75, -6.0, 3, 1.8],
	]
	aves = [["buho", 5, 0.75, 6.0], ["buho", 6, 0.3, 6.0], ["buho", 6, 0.7, 7.0], ["buho", 7, 0.5, 6.0]]
	# Tiros que hacen falta (22 + 9 + 4 = 35) / balas (30 + 3 arriba de la
	# cascada = 33) = 1,06: por debajo de la meta (1,3 a 1,5), porque con
	# menos el bot de siempre llegaba al oso sin balas. Repartidas antes de
	# cada encuentro.
	# (La del arroyo, [4, 0.2], caía 45 cm bajo el agua: ahora antes del puente.)
	pilas_de_balas = [[0, 0.3], [0, 0.7], [1, 0.4], [2, 0.2], [2, 0.8], [3, 0.5], [3, 0.7], [5, 0.2], [6, 0.6], [7, 0.1]]
	lugares_de_corazones = [[0, 0.6], [3, 0.2], [5, 0.2], [7, 0.6]]
	especie_jefe = "oso"
	nombre_jefe = "Oso pardo"
	lugar_jefe = ARENA_OSO + Vector3(0.0, 0.0, -10.0)
	vehiculo = "hidroavion_uruguay"
	lugar_vehiculo = _lugar_avion()
	# El casco va medio metro bajo el agua: los flotadores laterales la tocan.
	altura_vehiculo = NIVEL_AGUA - 0.5
	giro_vehiculo = Fabrica.angulo_hacia(RUMBO_MUELLE)
	lugar_subida_vehiculo = ARENA_OSO + RUMBO_MUELLE * (RADIO_CLARO - 3.0)
	aviso_inicio = "Llegaste al bosque. Seguí las marcas de los árboles hasta el claro del oso"
	aviso_jefe = "¡El oso! Pega dos zarpazos seguidos y, si se para en dos patas, se te tira encima: alejate"
	aviso_vencido = "¡Venciste al oso! Agarrá el tesoro del claro"
	aviso_cofre = "¡Tenés el tesoro! El hidroavión arrancó en el muelle: subite"
	aviso_falta_oro = "Primero vencé al oso y agarrá el tesoro"
	arma_secundaria = "hacha"
	# Con 40 s y 6 balas el bot de siempre perdía con el oso a 10 de vida.
	espera_reponer_corazon = 32.0
	espera_reponer_balas = 3.0
	balas_por_reposicion = 4
	balas_arena_minimo = 9


func _relieve(x: float, z: float, afuera: float, h: float) -> float:
	# El arroyo, una zanja poco honda.
	var al_arroyo := absf(z - _z_arroyo(x))
	if al_arroyo < ANCHO_ARROYO * 0.5 + 3.0:
		h = minf(h, lerpf(h, -1.0, smoothstep(ANCHO_ARROYO * 0.5 + 3.0, ANCHO_ARROYO * 0.5 - 1.0, al_arroyo)))
	# Arriba de la cascada el terreno sube.
	h += smoothstep(sendero[6].z + 8.0, sendero[7].z - 6.0, z) * ALTO_CASCADA
	var al_lago := _al_lago(x, z)
	# Colinas fuera del paso (no junto al lago: la orilla va pareja).
	h += smoothstep(4.0, 30.0, afuera) * smoothstep(30.0, 80.0, al_lago) * 6.0 * (0.5 + 0.5 * _ruido.get_noise_2d(x * 0.2, z * 0.2))
	# Fuera del arroyo el piso no baja del agua (el plano del lago está a esa
	# altura y se veían charcos). Las lomas empiezan lejos de la orilla y, más
	# lejos del lago y del paso, montañas.
	if absf(z - _z_arroyo(x)) > ANCHO_ARROYO * 0.5 + 8.0:
		h = maxf(h, NIVEL_AGUA + 0.2)
	h += smoothstep(40.0, 120.0, al_lago) * smoothstep(20.0, 50.0, afuera) * ALTO_LOMAS * (0.55 + 0.45 * _ruido.get_noise_2d(x * 0.012 + 50.0, z * 0.012))
	h += smoothstep(100.0, 220.0, al_lago) * smoothstep(60.0, 130.0, afuera) * ALTO_MONTANAS * (0.5 + 0.5 * _ruido.get_noise_2d(x * 0.008 - 90.0, z * 0.008))
	# Del claro al lago el piso baja parejo, sin lomas: desde el claro se ve el
	# agua y el muelle no queda enterrado.
	var al_muelle := Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(ARENA_OSO.x, ARENA_OSO.z), Vector2(LAGO.x, LAGO.z)).distance_to(Vector2(x, z))
	h = lerpf(h, minf(h, 0.2), 1.0 - smoothstep(14.0, 34.0, al_muelle))
	# Cerros en los bordes del terreno: tapan el fin del mapa desde el aire
	# (no junto al lago).
	var al_borde := minf(minf(x - terreno_desde.x, terreno_hasta.x - x), minf(z - terreno_desde.y, terreno_hasta.y - z))
	h += pow(1.0 - smoothstep(0.0, 120.0, al_borde), 1.6) * smoothstep(25.0, 70.0, al_lago) * 60.0 * (0.6 + 0.4 * _ruido.get_noise_2d(x * 0.015, z * 0.015))
	# La orilla: el terreno llega parejo hasta unos centímetros sobre el agua y
	# adentro baja enseguida al fondo, sin escalón ni bajada en la orilla.
	if al_lago >= 0.0:
		h = lerpf(ORILLA, h, smoothstep(6.0, 45.0, al_lago))
	else:
		h = lerpf(ORILLA - 0.06, FONDO_LAGO, smoothstep(0.0, 10.0, -al_lago))
	# La isla.
	var a_la_isla := Vector2(x - ISLA.x, z - ISLA.z).length()
	h = lerpf(h, 1.0 + 0.8 * _ruido.get_noise_2d(x * 0.1, z * 0.1), 1.0 - smoothstep(8.0, 22.0, a_la_isla))
	return h


## Metros hasta la orilla del lago (negativo: adentro del agua), aproximados.
## Un óvalo con la orilla ondulada: bahías grandes y entrantes chicos, salvo
## cerca del claro.
func _al_lago(x: float, z: float) -> float:
	var d := Vector2((x - LAGO.x) / RADIOS_LAGO.x, (z - LAGO.z) / RADIOS_LAGO.y)
	var angulo := atan2(d.y, d.x)
	var giro := Vector2(cos(angulo), sin(angulo))
	var ondas := 0.26 * _ruido.get_noise_2d(giro.x * 9.0, giro.y * 9.0) + 0.07 * _ruido.get_noise_2d(giro.x * 30.0 + 500.0, giro.y * 30.0)
	ondas *= smoothstep(45.0, 110.0, Vector2(x - ARENA_OSO.x, z - ARENA_OSO.z).length())
	return (d.length() - 1.0 - ondas) * RADIOS_LAGO.y


## Nada crece adentro del agua; en la orilla, los árboles llegan hasta el borde.
func _se_puede_sembrar(x: float, z: float) -> bool:
	return altura(x, z) > NIVEL_AGUA + 0.05 and _al_lago(x, z) > 1.5


func _z_arroyo(x: float) -> float:
	return Z_ARROYO + sin(x * 0.05) * 6.0


## El barro de las orillas del arroyo y del lago.
func _marca_extra(x: float, z: float) -> float:
	var al_arroyo := absf(z - _z_arroyo(x))
	return maxf(1.0 - smoothstep(ANCHO_ARROYO * 0.5, ANCHO_ARROYO * 0.5 + 3.0, al_arroyo), 1.0 - smoothstep(0.0, 2.5, _al_lago(x, z)))


## El agua del arroyo y la del lago (en el agua se camina más despacio: ver
## Jugador.agua).
func _agua_en(x: float, z: float) -> float:
	if absf(z - _z_arroyo(x)) < ANCHO_ARROYO * 0.5 + 7.0:
		return -0.55
	return NIVEL_AGUA if _al_lago(x, z) < 4.0 else -INF


func _al_crear_animal(animal: Animal, datos: Array) -> void:
	if animal.especie == "alce" and datos[1] == 4:
		animal.casa = animal.global_position
		animal.correa = 16.0


func _crear_paisaje() -> void:
	_corteza = _material_textura("bark_brown_02", 0.8, Color(0.9, 0.82, 0.72))
	_musgo = _material_textura("mossy_stone_wall", 1.5, Color(0.75, 0.9, 0.65))
	_material_roca = _material_textura("rock_face_03", 3.0, Color(0.8, 0.8, 0.78))
	_crear_agua()
	_crear_prado()
	_crear_arboles()
	_crear_arroyo()
	_crear_bosque_viejo()
	_crear_cascada()
	_crear_claro()
	_crear_muelle()
	_crear_orilla()


func _crear_agua() -> void:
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
	agua.set_shader_parameter("color_hondo", Color(0.06, 0.12, 0.13))
	agua.set_shader_parameter("color_orilla", Color(0.15, 0.22, 0.2))
	agua.set_shader_parameter("color_destello", Color(0.6, 0.62, 0.58))
	agua.set_shader_parameter("ruido", textura)
	agua.set_shader_parameter("ruido_relieve", relieve)
	var arroyo := PlaneMesh.new()
	arroyo.size = Vector2(terreno_hasta.x - terreno_desde.x, ANCHO_ARROYO + 14.0)
	var plano := MeshInstance3D.new()
	plano.name = "Arroyo"
	plano.mesh = arroyo
	plano.material_override = agua
	plano.position = Vector3((terreno_desde.x + terreno_hasta.x) * 0.5, -0.55, Z_ARROYO)
	add_child(plano)
	# El lago sigue más allá del terreno, hasta el horizonte.
	var lago := PlaneMesh.new()
	lago.size = RADIOS_LAGO * 2.0 * 1.4
	var plano_lago := MeshInstance3D.new()
	plano_lago.name = "Lago"
	plano_lago.mesh = lago
	plano_lago.material_override = agua
	plano_lago.position = Vector3(LAGO.x, NIVEL_AGUA, LAGO.z)
	add_child(plano_lago)


## El prado de llegada: el cerco, la cabaña del guardabosques y el globo que
## los trajo, posado en el pasto.
func _crear_prado() -> void:
	var tablas := _material_textura("weathered_planks", 1.5, Color(0.95, 0.85, 0.75))
	var cabana := Vector3(-11.0, 0.0, 240.0)
	cabana.y = altura(cabana.x, cabana.z)
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	add_child(cuerpo)
	cuerpo.global_position = cabana
	var paredes := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(5.0, 2.8, 4.0)
	paredes.mesh = caja
	paredes.material_override = tablas
	paredes.position.y = 1.4
	cuerpo.add_child(paredes)
	var techo := MeshInstance3D.new()
	var prisma := PrismMesh.new()
	prisma.size = Vector3(5.8, 1.6, 4.6)
	techo.mesh = prisma
	techo.material_override = Campamento.material_paja(Color(0.42, 0.3, 0.2))
	techo.position.y = 3.6
	cuerpo.add_child(techo)
	cuerpo.add_child(Fabrica.colision_caja(Vector3(5.0, 3.0, 4.0), Vector3.UP * 1.5))
	_obstaculos.append(Vector4(cabana.x, cabana.z, 3.2, 0.0))
	# El cerco de madera a un costado del prado.
	for i in 12:
		var poste := Vector3(8.0, 0.0, 236.0 + i * 2.0)
		poste.y = altura(poste.x, poste.z)
		add_child(Fabrica.cilindro(0.07, 1.2, Color(0.45, 0.33, 0.22), poste + Vector3.UP * 0.6))
		if i < 11:
			for alto in [0.5, 0.95]:
				var travesano := Fabrica.caja(Vector3(0.06, 0.08, 2.0), Color(0.5, 0.37, 0.25), poste + Vector3(0.0, alto, 1.0))
				add_child(travesano)
	# El globo del desierto, desinflándose en el prado (no se sube).
	var globo := VehiculoSalida.new()
	globo.name = "GloboLlegada"
	globo.nombre = "globo"
	globo.con_subida = false
	add_child(globo)
	var lugar_globo := Vector3(12.0, 0.0, 250.0)
	lugar_globo.y = altura(lugar_globo.x, lugar_globo.z)
	globo.global_position = lugar_globo
	globo.rotation.z = 0.08
	_obstaculos.append(Vector4(lugar_globo.x, lugar_globo.z, 2.5, 0.0))
	# Matas de pasto alto con flores en el prado (láminas cruzadas, como el
	# pasto de la sabana).
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/hierba_seca.gdshader")
	var cruz := SurfaceTool.new()
	cruz.begin(Mesh.PRIMITIVE_TRIANGLES)
	for giro in [0.0, PI / 2.0, PI / 4.0]:
		var lamina := QuadMesh.new()
		lamina.size = Vector2(1.0, 0.7)
		lamina.center_offset = Vector3(0.0, 0.35, 0.0)
		cruz.append_from(lamina, 0, Transform3D(Basis(Vector3.UP, giro), Vector3.ZERO))
	var mata := cruz.commit()
	mata.surface_set_material(0, material)
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 3
	var lugares: Array[Transform3D] = []
	for i in 900:
		var x := azar.randf_range(-40.0, 40.0)
		var z := azar.randf_range(200.0, 270.0)
		if _sobre_el_sendero(x, z)["distancia"] < ancho_camino:
			continue
		var e := azar.randf_range(0.6, 1.1)
		lugares.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * e), Vector3(x, altura(x, z), z)))
	_sembrar(mata, lugares, "Pasto", false, 80.0)


## Pinos y hayas de otoño fuera del paso; los cercanos al paso chocan.
func _crear_arboles() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 11
	# Pinos y hayas de otoño de Tripo (ver CREDITOS.md); sin ellos, por código.
	var pino := _malla_de("res://assets/modelos/plantas/pino/pino.glb")
	var haya := _malla_de("res://assets/modelos/plantas/haya_naranja/haya_naranja.glb")
	var haya_amarilla := _malla_de("res://assets/modelos/plantas/haya_amarilla/haya_amarilla.glb")
	if pino == null:
		pino = _malla_de_pino()
	if haya == null:
		haya = _malla_de_haya(Color(0.85, 0.45, 0.12))
	if haya_amarilla == null:
		haya_amarilla = _malla_de_haya(Color(0.92, 0.72, 0.2))
	var mallas := [pino, haya, haya_amarilla, pino]
	var grupos: Array = [[], [], [], []]
	# Denso junto al paso (unos 600 por hectárea, como un bosque de verdad) y
	# más ralo lejos, alrededor del lago y en las lomas (el fondo, sin choque).
	var lugares := _lugares_afuera(2200, 1.0, 55.0, Vector2(0.8, 1.35), azar, 0.2)
	lugares.append_array(_lugares_afuera(1800, 55.0, 130.0, Vector2(0.9, 1.5), azar, 0.2))
	# Lejos (más de 130 m del paso, alrededor del lago y en los cerros), árboles
	# simples: se ven de lejos y cuestan una vigésima parte.
	var lejanos := _lugares_afuera(5000, 130.0, 600.0, Vector2(1.0, 1.6), azar, 0.2)
	for k in lugares.size():
		var lugar := lugares[k]
		var en_el_agua := absf(lugar.origin.z - _z_arroyo(lugar.origin.x)) < ANCHO_ARROYO * 0.5 + 2.0
		if en_el_agua:
			continue
		# Del claro al muelle, sin árboles: desde el claro se ve el lago.
		var al_muelle := Vector2(lugar.origin.x, lugar.origin.z)
		if Geometry2D.get_closest_point_to_segment(al_muelle, Vector2(ARENA_OSO.x, ARENA_OSO.z), Vector2(_lugar_avion().x, _lugar_avion().z)).distance_to(al_muelle) < 14.0:
			continue
		grupos[k % 4].append(lugar)
		# Los que quedan al borde del paso chocan (el jugador no los atraviesa).
		if _fuera_del_recorrido(lugar.origin.x, lugar.origin.z) < margen_limites + 3.0:
			var cuerpo := StaticBody3D.new()
			cuerpo.collision_layer = Reglas.CAPA_MUNDO
			var forma := CollisionShape3D.new()
			var cilindro := CylinderShape3D.new()
			cilindro.radius = 0.35
			cilindro.height = 4.0
			forma.shape = cilindro
			forma.position.y = 2.0
			cuerpo.add_child(forma)
			add_child(cuerpo)
			cuerpo.global_position = lugar.origin
			_obstaculos.append(Vector4(lugar.origin.x, lugar.origin.z, 0.7, 0.0))
	for i in 4:
		var cerca_paso: Array[Transform3D] = []
		var medio: Array[Transform3D] = []
		for lugar: Transform3D in grupos[i]:
			(cerca_paso if _fuera_del_recorrido(lugar.origin.x, lugar.origin.z) < 55.0 else medio).append(lugar)
		_sembrar(mallas[i], cerca_paso, "Arboles%d" % i, true, 300.0)
		_sembrar(mallas[i], medio, "ArbolesMedio%d" % i, false, 450.0)
	var simples := [_malla_de_pino(), _malla_de_haya(Color(0.85, 0.45, 0.12)), _malla_de_haya(Color(0.92, 0.72, 0.2)), _malla_de_pino()]
	var por_tipo: Array = [[], [], [], []]
	for k in lejanos.size():
		var lugar := lejanos[k]
		if Geometry2D.get_closest_point_to_segment(Vector2(lugar.origin.x, lugar.origin.z), Vector2(ARENA_OSO.x, ARENA_OSO.z), Vector2(_lugar_avion().x, _lugar_avion().z)).distance_to(Vector2(lugar.origin.x, lugar.origin.z)) < 14.0:
			continue
		por_tipo[k % 4].append(lugar)
	for i in 4:
		var en_grupo: Array[Transform3D] = []
		en_grupo.assign(por_tipo[i])
		_sembrar(simples[i], en_grupo, "ArbolesLejos%d" % i, false, 1000.0)
	# Marcas pintadas en los árboles del borde del sendero (de día, sin
	# antorchas): manchas blancas y rojas a la altura de la vista.
	for tramo in range(1, 8):
		var pasos := int(_largo[tramo] / 10.0)
		for i in pasos:
			var lado := 1.0 if i % 2 == 0 else -1.0
			var en_sendero := _sobre_el_sendero(sendero[tramo].lerp(sendero[tramo + 1], (i + 0.5) / pasos).x, sendero[tramo].lerp(sendero[tramo + 1], (i + 0.5) / pasos).z)
			var lugar := _al_costado(tramo, (i + 0.5) / pasos, lado * (_ancho(en_sendero) * 0.5 - 0.6))
			lugar.y = altura(lugar.x, lugar.z)
			var tronco := Fabrica.cilindro(0.25, 6.0, Color(0.4, 0.3, 0.22), lugar + Vector3.UP * 3.0)
			tronco.material_override = _corteza
			add_child(tronco)
			var hacia := (_al_costado(tramo, (i + 0.5) / pasos, 0.0) - lugar).normalized()
			var marca := Fabrica.caja(Vector3(0.22, 0.14, 0.04), Color(0.95, 0.95, 0.92), lugar + Vector3.UP * 1.6 + hacia * 0.25)
			marca.rotation.y = Fabrica.angulo_hacia(hacia)
			add_child(marca)
			var roja := Fabrica.caja(Vector3(0.22, 0.07, 0.045), Color(0.85, 0.12, 0.08), lugar + Vector3.UP * 1.6 + hacia * 0.25)
			roja.rotation.y = marca.rotation.y
			add_child(roja)
			var cuerpo := StaticBody3D.new()
			cuerpo.collision_layer = Reglas.CAPA_MUNDO
			cuerpo.add_child(Fabrica.colision_caja(Vector3(0.5, 4.0, 0.5), Vector3.UP * 2.0))
			add_child(cuerpo)
			cuerpo.global_position = lugar
			_obstaculos.append(Vector4(lugar.x, lugar.z, 0.6, 0.0))


## Un pino: tronco y cinco conos de ramas, de 9 m.
func _malla_de_pino() -> ArrayMesh:
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.12
	tronco.bottom_radius = 0.3
	tronco.height = 9.0
	tronco.radial_segments = 8
	mallas.append_from(tronco, 0, Transform3D(Basis(), Vector3.UP * 4.5))
	var malla := mallas.commit()
	var ramas := SurfaceTool.new()
	ramas.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var cono := CylinderMesh.new()
		cono.top_radius = 0.0
		cono.bottom_radius = 2.4 - i * 0.4
		cono.height = 2.6
		cono.radial_segments = 10
		ramas.append_from(cono, 0, Transform3D(Basis(), Vector3.UP * (3.0 + i * 1.35)))
	ramas.generate_normals()
	ramas.commit(malla)
	malla.surface_set_material(0, _corteza)
	var verde := Fabrica.material(Color(0.13, 0.28, 0.15))
	verde.roughness = 0.95
	malla.surface_set_material(1, verde)
	return malla


## Una haya de otoño: tronco y una copa de esferas del color pedido.
func _malla_de_haya(color: Color) -> ArrayMesh:
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.15
	tronco.bottom_radius = 0.35
	tronco.height = 6.0
	tronco.radial_segments = 8
	mallas.append_from(tronco, 0, Transform3D(Basis(), Vector3.UP * 3.0))
	var malla := mallas.commit()
	var copa := SurfaceTool.new()
	copa.begin(Mesh.PRIMITIVE_TRIANGLES)
	var azar := RandomNumberGenerator.new()
	azar.seed = int(color.r * 100.0)
	for i in 7:
		var esfera := SphereMesh.new()
		esfera.radius = azar.randf_range(1.3, 1.9)
		esfera.height = esfera.radius * 1.6
		esfera.radial_segments = 10
		esfera.rings = 6
		var lugar := Vector3(azar.randf_range(-1.4, 1.4), azar.randf_range(5.5, 7.8), azar.randf_range(-1.4, 1.4))
		copa.append_from(esfera, 0, Transform3D(Basis(), lugar))
	copa.generate_normals()
	copa.commit(malla)
	malla.surface_set_material(0, _corteza)
	var hojas := Fabrica.material(color)
	hojas.roughness = 0.95
	hojas.backlight_enabled = true
	hojas.backlight = color * 0.4
	malla.surface_set_material(1, hojas)
	return malla


## El dique de castores (ramas apiladas que cruzan el arroyo) y el puente de
## troncos donde pasa el sendero.
func _crear_arroyo() -> void:
	var cruce := sendero[4]
	cruce.z = _z_arroyo(cruce.x)
	_crear_puente()
	var dique := Vector3(cruce.x + 14.0, -0.5, _z_arroyo(cruce.x + 14.0))
	for i in 40:
		var rama := Fabrica.cilindro(0.06, randf_range(1.2, 2.4), Color(0.35, 0.26, 0.18), dique + Vector3(randf_range(-0.6, 0.6), randf_range(0.0, 0.7), randf_range(-ANCHO_ARROYO * 0.5, ANCHO_ARROYO * 0.5)))
		rama.rotation = Vector3(randf_range(-1.4, 1.4), randf() * TAU, randf_range(-1.4, 1.4))
		rama.material_override = _corteza
		add_child(rama)


## El puente de tablas del arroyo (como en el mapa de arte concepto): sigue el
## sendero de orilla a orilla, con rampas en las puntas y barandas. Es sólido:
## se cruza caminando por arriba (antes eran troncos sin choque y se pasaba
## por el agua).
func _crear_puente() -> void:
	var adelante := ((sendero[5] - sendero[4]) * Vector3(1, 0, 1)).normalized()
	var medio := sendero[4] + adelante * ((_z_arroyo(sendero[4].x) - sendero[4].z) / adelante.z)
	medio.y = 0.0
	var medio_largo := ANCHO_ARROYO * 0.5 + 3.0
	var rampa := 2.6
	var alto := 0.45
	var ancho := 3.0
	var tablas := _material_textura("weathered_planks", 1.2, Color(0.85, 0.75, 0.62))
	var puente := StaticBody3D.new()
	puente.name = "Puente"
	puente.collision_layer = Reglas.CAPA_MUNDO
	add_child(puente)
	puente.global_position = medio
	puente.rotation.y = Fabrica.angulo_hacia(adelante)
	# En el espacio del puente, -Z es "adelante" (hacia el claro).
	var partes := [
		[Vector3(0.0, alto, 0.0), medio_largo * 2.0, 0.0],
		[Vector3(0.0, alto * 0.5, -medio_largo - rampa * 0.5), rampa, atan2(alto, rampa)],
		[Vector3(0.0, alto * 0.5, medio_largo + rampa * 0.5), rampa, -atan2(alto, rampa)],
	]
	for parte: Array in partes:
		var largo: float = parte[1]
		var tabla := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3(ancho, 0.14, largo + 0.05)
		tabla.mesh = caja
		tabla.material_override = tablas
		tabla.position = parte[0]
		tabla.rotation.x = -parte[2]
		puente.add_child(tabla)
		var choque := Fabrica.colision_caja(Vector3(ancho, 0.3, largo))
		choque.position = parte[0] + Vector3.DOWN * 0.08
		choque.rotation.x = -parte[2]
		puente.add_child(choque)
	# Pilotes y barandas (las barandas también frenan: no se cae al agua).
	var postes := int(medio_largo * 2.0 / 2.0) + 1
	for i in postes:
		var z := lerpf(-medio_largo, medio_largo, float(i) / (postes - 1))
		for lado in [-1.0, 1.0]:
			var poste := Fabrica.cilindro(0.08, 2.2, Color(0.35, 0.26, 0.18), Vector3(lado * (ancho * 0.5 - 0.08), 0.2, z))
			poste.material_override = _corteza
			puente.add_child(poste)
	for lado in [-1.0, 1.0]:
		var baranda := Fabrica.cilindro(0.06, medio_largo * 2.0, Color(0.35, 0.26, 0.18), Vector3(lado * (ancho * 0.5 - 0.08), alto + 0.8, 0.0))
		baranda.rotation.x = PI / 2.0
		baranda.material_override = _corteza
		puente.add_child(baranda)
		var tope := Fabrica.colision_caja(Vector3(0.15, 1.0, medio_largo * 2.0))
		tope.position = Vector3(lado * (ancho * 0.5 - 0.08), alto + 0.5, 0.0)
		puente.add_child(tope)
		# La baranda frena hasta 1 m sobre las tablas y el salto sube 1,1 m: el
		# jugador la saltaba y caía al arroyo. Para él sigue hasta 3 m (en
		# Reglas.CAPA_BARRERA, que no frena a los tiros ni a los animales).
		var barrera := StaticBody3D.new()
		barrera.collision_layer = Reglas.CAPA_BARRERA
		barrera.collision_mask = 0
		barrera.position = Vector3(lado * (ancho * 0.5 - 0.08), alto + 1.5, 0.0)
		barrera.add_child(Fabrica.colision_caja(Vector3(0.15, 3.0, medio_largo * 2.0)))
		puente.add_child(barrera)


## El bosque viejo: árboles caídos cubiertos de musgo y troncos huecos.
func _crear_bosque_viejo() -> void:
	# Los caídos, a lo largo del sendero y fuera del paso (cruzados, el bot y
	# el jugador quedaban trabados contra ellos).
	for i in 10:
		var tramo := 5
		var lado := 1.0 if i % 2 == 0 else -1.0
		var lugar := _al_costado(tramo, _azar.randf_range(0.1, 0.9), lado * (anchos[tramo] * 0.5 + _azar.randf_range(1.5, 5.0)))
		lugar.y = altura(lugar.x, lugar.z) + 0.35
		var largo := _azar.randf_range(4.0, 7.0)
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		add_child(cuerpo)
		cuerpo.global_position = lugar
		cuerpo.rotation.y = Fabrica.angulo_hacia(sendero[tramo + 1] - sendero[tramo]) + PI / 2.0 + _azar.randf_range(-0.3, 0.3)
		var tronco := Fabrica.cilindro(0.4, largo, Color(0.4, 0.4, 0.3))
		tronco.rotation.z = PI / 2.0
		tronco.material_override = _musgo
		cuerpo.add_child(tronco)
		cuerpo.add_child(Fabrica.colision_caja(Vector3(largo, 0.8, 0.8)))
		_obstaculos.append(Vector4(lugar.x, lugar.z, largo * 0.5, 0.0))
	for i in 18:
		var tramo := 5 + i % 2
		var lugar := _al_costado(tramo, _azar.randf(), (1.0 if i % 2 == 0 else -1.0) * (anchos[tramo] * 0.5 + _azar.randf_range(0.8, 5.0)))
		lugar.y = altura(lugar.x, lugar.z) + 0.2
		_roca(lugar, Vector3(1.2, 0.8, 1.0) * _azar.randf_range(0.7, 1.4), _musgo)


## La cascada: la roca que se trepa junto al agua que cae, con tres cartuchos
## arriba.
func _crear_cascada() -> void:
	var tramo: int = CASCADA[0]
	var pie := _al_costado(tramo, CASCADA[1], CASCADA[2])
	var afuera := (pie - sendero[tramo].lerp(sendero[tramo + 1], CASCADA[1])) * Vector3(1, 0, 1)
	afuera = afuera.normalized()
	pie.y = altura(pie.x, pie.z)
	var roca := RocaTrepable.new()
	roca.name = "Cascada"
	add_child(roca)
	roca.look_at_from_position(pie, pie + afuera, Vector3.UP)
	roca.armar(9.0, 6.0, ALTO_CASCADA, 5.0, _material_roca)
	_obstaculos.append(Vector4(pie.x + afuera.x * 2.5, pie.z + afuera.z * 2.5, 4.5, 0.0))
	var arriba := pie + afuera * 2.5 + Vector3.UP * ALTO_CASCADA
	for j in balas_por_pila:
		var objeto := Recolectable.new()
		objeto.tipo = Recolectable.Tipo.BALA
		objeto.add_to_group("balas_nivel")
		add_child(objeto)
		objeto.global_position = arriba + Vector3(cos(TAU * j / balas_por_pila), 0.0, sin(TAU * j / balas_por_pila)) * 0.45
	# El agua que cae: una lámina blanca y celeste que se mueve, al costado.
	var costado := afuera.cross(Vector3.UP)
	var caida := MeshInstance3D.new()
	var lamina := QuadMesh.new()
	lamina.size = Vector2(3.0, ALTO_CASCADA + 1.5)
	caida.mesh = lamina
	var material := ShaderMaterial.new()
	var sombreador := Shader.new()
	sombreador.code = """shader_type spatial;
render_mode cull_disabled;
void fragment() {
	float raya = fract(UV.x * 7.0 + sin(UV.x * 31.0) * 0.3);
	float baja = fract(UV.y * 2.0 - TIME * 1.6 + raya * 0.7);
	vec3 color = mix(vec3(0.7, 0.82, 0.86), vec3(1.0), smoothstep(0.4, 0.9, baja));
	ALBEDO = color;
	ALPHA = 0.6 + 0.35 * baja;
	ROUGHNESS = 0.2;
}"""
	material.shader = sombreador
	caida.material_override = material
	caida.position = pie + costado * 6.5 + afuera * 1.0 + Vector3.UP * (ALTO_CASCADA * 0.5 + 0.2)
	caida.rotation.y = Fabrica.angulo_hacia(-afuera)
	add_child(caida)
	Efectos.polvo(self, caida.position - Vector3.UP * ALTO_CASCADA * 0.5, 0.6)


## El claro del oso: troncos caídos y rocas (la cobertura), la boca de la
## cueva al norte y la colmena en un árbol hueco.
func _crear_claro() -> void:
	for lugar: Vector3 in TRONCOS_CLARO:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) + 0.4
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		add_child(cuerpo)
		cuerpo.global_position = donde
		cuerpo.rotation.y = _azar.randf() * PI
		var tronco := Fabrica.cilindro(0.45, 4.5, Color(0.4, 0.3, 0.2))
		tronco.rotation.z = PI / 2.0
		tronco.material_override = _corteza
		cuerpo.add_child(tronco)
		cuerpo.add_child(Fabrica.colision_caja(Vector3(4.5, 0.9, 0.9)))
		_obstaculos.append(Vector4(donde.x, donde.z, 2.3, 0.0))
	for lugar: Vector3 in ROCAS_CLARO:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) + 0.6
		_roca(donde, Vector3(2.4, 1.8, 2.0), _material_roca)
	# La cueva: un arco de rocas grandes al oeste del claro.
	var cueva := arena + Vector3(-RADIO_CLARO - 2.0, 0.0, -4.0)
	for i in 7:
		var angulo := PI * i / 6.0
		var lugar := cueva + Vector3(0.0, sin(angulo) * 4.5, cos(angulo) * 4.5)
		lugar.y += altura(cueva.x, cueva.z)
		_roca(lugar, Vector3(3.0, 2.6, 2.4), _material_roca)
	var boca := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 3.4
	disco.bottom_radius = 3.4
	disco.height = 0.2
	boca.mesh = disco
	boca.material_override = Fabrica.material(Color(0.02, 0.02, 0.02))
	boca.rotation.z = PI / 2.0
	boca.position = cueva + Vector3(-1.0, altura(cueva.x, cueva.z) + 1.5, 0.0)
	add_child(boca)
	# La colmena en el árbol hueco.
	var arbol := arena + Vector3(RADIO_CLARO - 3.0, 0.0, 6.0)
	arbol.y = altura(arbol.x, arbol.z)
	var tronco_hueco := Fabrica.cilindro(0.6, 7.0, Color(0.35, 0.28, 0.2), arbol + Vector3.UP * 3.5)
	tronco_hueco.material_override = _corteza
	add_child(tronco_hueco)
	add_child(Fabrica.esfera(0.45, Color(0.85, 0.65, 0.2), arbol + Vector3(-0.6, 3.2, 0.0)))
	var cuerpo_arbol := StaticBody3D.new()
	cuerpo_arbol.collision_layer = Reglas.CAPA_MUNDO
	cuerpo_arbol.add_child(Fabrica.colision_caja(Vector3(1.2, 7.0, 1.2), Vector3.UP * 3.5))
	add_child(cuerpo_arbol)
	cuerpo_arbol.global_position = arbol
	_obstaculos.append(Vector4(arbol.x, arbol.z, 1.0, 0.0))


## Dónde espera el hidroavión: detrás de la T, con la cola a metro y medio.
func _lugar_avion() -> Vector3:
	return ARENA_OSO + RUMBO_MUELLE * (MUELLE_HASTA + 2.4 + 1.5 + 8.6)


## El muelle largo del lago, con la plataforma en T y la bandera en la punta,
## donde espera amarrado el hidroavión (como en el mapa de arte concepto).
func _crear_muelle() -> void:
	var alto := NIVEL_AGUA + 0.4
	var desde := ARENA_OSO + RUMBO_MUELLE * MUELLE_DESDE + Vector3.UP * alto
	var hasta := ARENA_OSO + RUMBO_MUELLE * MUELLE_HASTA + Vector3.UP * alto
	var costado := RUMBO_MUELLE.cross(Vector3.UP)
	_muelle(desde, hasta, _corteza)
	var t := hasta + RUMBO_MUELLE * 1.2
	_muelle(t - costado * ANCHO_T * 0.5, t + costado * ANCHO_T * 0.5, _corteza)
	# Bolardos en la T y las amarras hasta la cola del avión.
	var cola := _lugar_avion() - RUMBO_MUELLE * 7.8 + Vector3.UP * (NIVEL_AGUA + 1.2)
	for lado in [-1.0, 1.0]:
		var bolardo: Vector3 = t + RUMBO_MUELLE * 0.8 + costado * lado * 3.0
		add_child(Fabrica.cilindro(0.16, 0.6, Color(0.25, 0.2, 0.15), bolardo + Vector3.UP * 0.3))
		var amarra := Fabrica.cilindro(0.025, 1.0, Color(0.75, 0.68, 0.5))
		var punta: Vector3 = cola + costado * lado * 0.4
		var ojal: Vector3 = bolardo + Vector3.UP * 0.5
		amarra.position = (ojal + punta) * 0.5
		add_child(amarra)
		amarra.look_at(punta, Vector3.UP)
		amarra.rotate_object_local(Vector3.RIGHT, PI / 2.0)
		amarra.scale = Vector3(1.0, ojal.distance_to(punta), 1.0)
	var mastil := t + costado * (ANCHO_T * 0.5 - 0.6)
	add_child(Fabrica.cilindro(0.06, 4.0, Color(0.42, 0.3, 0.18), mastil + Vector3.UP * 2.0))
	var bandera := Fabrica.caja(Vector3(0.03, 0.7, 1.1), Color(0.85, 0.12, 0.1), mastil + Vector3.UP * 3.6 - RUMBO_MUELLE * 0.56)
	bandera.rotation.y = Fabrica.angulo_hacia(RUMBO_MUELLE)
	add_child(bandera)


## La orilla del lago: juncos en el borde del agua y piedras, salvo junto al
## muelle.
func _crear_orilla() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 21
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/hierba_seca.gdshader")
	var cruz := SurfaceTool.new()
	cruz.begin(Mesh.PRIMITIVE_TRIANGLES)
	for giro in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var lamina := QuadMesh.new()
		lamina.size = Vector2(0.9, 1.6)
		lamina.center_offset = Vector3(0.0, 0.8, 0.0)
		cruz.append_from(lamina, 0, Transform3D(Basis(Vector3.UP, giro), Vector3.ZERO))
	var junco := cruz.commit()
	junco.surface_set_material(0, material)
	var juncos: Array[Transform3D] = []
	var piedras := 0
	var intentos := 0
	var muelle_a := Vector2(ARENA_OSO.x, ARENA_OSO.z)
	var muelle_b := muelle_a + Vector2(RUMBO_MUELLE.x, RUMBO_MUELLE.z) * (MUELLE_HASTA + 14.0)
	while juncos.size() < 1400 and intentos < 60000:
		intentos += 1
		var x := azar.randf_range(LAGO.x - RADIOS_LAGO.x * 1.3, LAGO.x + RADIOS_LAGO.x * 1.3)
		var z := azar.randf_range(LAGO.z - RADIOS_LAGO.y * 1.3, LAGO.z + RADIOS_LAGO.y * 1.3)
		var al_lago := _al_lago(x, z)
		if al_lago < -3.0 or al_lago > 2.0:
			continue
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), muelle_a, muelle_b).distance_to(Vector2(x, z)) < 8.0:
			continue
		if Vector2(x - ARENA_OSO.x, z - ARENA_OSO.z).length() < RADIO_CLARO + 2.0:
			continue
		var y := maxf(altura(x, z), NIVEL_AGUA - 0.4)
		if piedras < 40 and azar.randf() < 0.03:
			piedras += 1
			_roca(Vector3(x, y + 0.3, z), Vector3(1.6, 1.0, 1.3) * azar.randf_range(0.6, 1.6), _material_roca)
			continue
		var e := azar.randf_range(0.7, 1.3)
		juncos.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * e), Vector3(x, y, z)))
	_sembrar(junco, juncos, "Juncos", false, 140.0)