extends NivelAbierto
## Nivel 7: la isla volcánica (PLAN_NIVEL_7.md). El trineo del Ártico lleva a
## un puerto y un barco pesquero deja al jugador en una playa de arena negra.
## Atardecer rojo con ceniza, sin antorchas: la selva de bambú (macacos que
## roban balas), el río de lava que se cruza por piedras (cobras que escupen;
## pisar la lava saca un corazón), la cueva de lava (bandadas de zorros
## voladores), la ladera de ceniza (rocas que ruedan) y el cráter del dragón
## (antes un Komodo). El volcán tira una roca encendida cada tanto (sombra y silbido 1,5 s
## antes); en la fase 2 de la pelea, cada 4 s. Con el tesoro, la lancha de la
## caleta lleva al Amazonas (nivel 8).

const CRATER := Vector3(0.0, 0.0, -50.0)
const RADIO_CRATER := 22.0
## El mar (el de la playa y el de la caleta del oeste, donde espera la lancha).
const NIVEL_MAR := -0.5
const CALETA := Vector3(-38.0, 0.0, -50.0)
## El río de lava cruza el sendero a esta z; se pasa por piedras negras.
const Z_LAVA := 150.0
const ANCHO_LAVA := 14.0
const NIVEL_LAVA := -0.9
const ROCA_VOLCAN := 20.0
const ROCA_VOLCAN_PELEA := 6.0
const ROCAS_LADERA := 7.0
const TEXTURA_ARENA := "res://assets/texturas/coast_sand_01/coast_sand_01_%s_4k.jpg"
const TEXTURA_ROCA := "res://assets/texturas/aerial_rocks_02/aerial_rocks_02_%s_2k.jpg"
const TEXTURA_HOJAS := "res://assets/texturas/forest_leaves_02/forest_leaves_02_%s_4k.jpg"
const PALMERAS_CRATER := [Vector3(-14.0, 0.0, -40.0), Vector3(13.0, 0.0, -42.0), Vector3(-8.0, 0.0, -62.0), Vector3(10.0, 0.0, -60.0)]
const ROCAS_CRATER := [Vector3(-4.0, 0.0, -36.0), Vector3(16.0, 0.0, -52.0), Vector3(-17.0, 0.0, -54.0)]

var _negra: StandardMaterial3D
var _espera_volcan := 10.0
var _espera_ladera := 3.0
var _ultimo_firme := Vector3.ZERO
var _cono: Vector3


func _configurar() -> void:
	nombre_nivel = "volcan"
	nivel_siguiente = "amazonas"
	sendero = [
		Vector3(0.0, 0.0, 250.0),  # 0: la playa negra
		Vector3(0.0, 0.0, 230.0),  # 1: la selva
		Vector3(-10.0, 0.0, 196.0),
		Vector3(0.0, 0.0, 166.0),  # 3: el río de lava
		Vector3(2.0, 0.0, 134.0),  # 4: la cueva de lava
		Vector3(-4.0, 0.0, 96.0),  # 5: la ladera de ceniza
		Vector3(4.0, 0.0, 56.0),
		Vector3(0.0, 0.0, 18.0),
		Vector3(0.0, 0.0, -28.0),  # 8: entrada al cráter
	]
	anchos = [26.0, 14.0, 12.0, 14.0, 9.0, 12.0, 14.0, 14.0, 12.0]
	arena = CRATER
	radio_arena = RADIO_CRATER
	# Al oeste llega más allá de donde termina la salida de la lancha (las lomas
	# de la caleta terminaban en un corte recto en x = -90).
	terreno_desde = Vector2(-180.0, -110.0)
	terreno_hasta = Vector2(90.0, 280.0)
	plantas_desde = Vector2(-90.0, -110.0)
	semilla = 77
	relieve_camino = 0.3
	relieve_afuera = 2.5
	suelo = {
		"fondo": {"textura": TEXTURA_ARENA, "tinte": Color(0.3, 0.28, 0.27), "tinte_2": Color(0.22, 0.2, 0.2), "metros": 4.0},
		"camino": {"textura": TEXTURA_ROCA, "tinte": Color(0.5, 0.45, 0.42), "metros": 3.0},
		"extra": {"textura": TEXTURA_HOJAS, "tinte": Color(0.75, 0.68, 0.35), "metros": 3.0},
		"rugosidad_extra": 0.9,
	}
	# Atardecer rojo con ceniza; la lava ilumina desde abajo.
	cielo = {
		"arriba": Color(0.3, 0.12, 0.1), "horizonte": Color(1.0, 0.45, 0.2),
		"suelo_horizonte": Color(0.4, 0.2, 0.12), "suelo_abajo": Color(0.12, 0.08, 0.06),
		"sol": Color(1.0, 0.55, 0.3), "energia_sol": 1.1, "giro_sol": Vector3(-12.0, -110.0, 0.0),
		"ambiente": 0.5, "niebla": Color(0.55, 0.35, 0.25), "densidad_niebla": 0.004,
		"niebla_volumetrica": 0.004, "exposicion": 1.1, "sol_tamano": 25.0,
	}
	# 21 animales: 6 macacos (4 en la selva, 2 en la ladera), 4 cobras junto a
	# la lava, 10 zorros voladores en la cueva (dos bandadas de 5) y una cobra
	# más en el cráter.
	animales = [
		["macaco", 1, 0.5, 5.0, 2, 1.5], ["macaco", 2, 0.6, -5.0, 2, 1.5],
		["cobra", 2, 0.75, 5.0], ["cobra", 2, 0.9, -5.0], ["cobra", 3, 0.85, 5.0], ["cobra", 3, 0.95, -5.0],
		["macaco", 6, 0.4, 5.0], ["macaco", 6, 0.7, -5.0],
		["cobra", 6, 0.6, 4.0],
	]
	aves = [
		["zorro_volador", 4, 0.3, 5.0], ["zorro_volador", 4, 0.35, 5.5], ["zorro_volador", 4, 0.4, 6.0],
		["zorro_volador", 4, 0.3, 6.5], ["zorro_volador", 4, 0.35, 5.0],
		["zorro_volador", 4, 0.75, 5.0], ["zorro_volador", 4, 0.8, 5.5], ["zorro_volador", 4, 0.85, 6.0],
		["zorro_volador", 4, 0.75, 6.5], ["zorro_volador", 4, 0.8, 5.0],
	]
	# Tiros (6 + 10 + 10 = 26) / balas (24 + los que sueltan los macacos) = 1,1.
	pilas_de_balas = [[0, 0.4], [0, 0.7], [1, 0.3], [1, 0.8], [2, 0.5], [2, 0.9], [4, 0.1], [5, 0.3], [6, 0.2], [7, 0.4]]
	lugares_de_corazones = [[0, 0.6], [3, 0.0], [4, 0.95], [7, 0.6]]
	especie_jefe = "dragon"
	nombre_jefe = "Dragón"
	lugar_jefe = CRATER + Vector3(0.0, 0.0, -8.0)
	vehiculo = "lancha"
	# La lancha espera en una caleta del mar, al oeste del cráter, al final de
	# un muelle; se va mar adentro (antes trepaba la ladera del cono).
	lugar_vehiculo = CALETA
	altura_vehiculo = NIVEL_MAR - 0.05
	giro_vehiculo = Fabrica.angulo_hacia(Vector3.LEFT)
	ruta_vehiculo = [Vector3(-62.0, 0.0, CRATER.z - 2.0), Vector3(-95.0, 0.0, CRATER.z - 8.0), Vector3(-160.0, 0.0, CRATER.z - 16.0)]
	lugar_subida_vehiculo = CRATER + Vector3(-RADIO_CRATER + 3.0, 0.0, 0.0)
	aviso_inicio = "Llegaste a la isla del volcán. No pises la lava y mirá el cielo: el volcán tira rocas"
	aviso_jefe = "¡El dragón! Corré de costado cuando tire fuego y cuidado con la cola"
	aviso_vencido = "¡Venciste al dragón! Agarrá el tesoro del cráter"
	aviso_cofre = "¡Tenés el tesoro! La lancha de la caleta arrancó: subite"
	aviso_falta_oro = "Primero vencé al dragón y agarrá el tesoro"
	arma_secundaria = "parang"
	# En la pelea se reponen balas y corazones (con menos, el bot de siempre
	# llegaba sin balas a la mitad de la pelea).
	espera_reponer_corazon = 36.0
	espera_reponer_balas = 3.0
	balas_por_reposicion = 5
	balas_arena_minimo = 9


func _relieve(x: float, z: float, afuera: float, h: float) -> float:
	# El río de lava: una zanja ancha.
	var a_la_lava := absf(z - _z_lava(x))
	if a_la_lava < ANCHO_LAVA * 0.5 + 2.0:
		h = minf(h, lerpf(h, -1.6, smoothstep(ANCHO_LAVA * 0.5 + 2.0, ANCHO_LAVA * 0.5 - 1.0, a_la_lava)))
	# La ladera de ceniza sube hacia el cráter, y el cono del volcán atrás.
	h += smoothstep(sendero[5].z + 10.0, sendero[8].z, z) * 7.0
	h += smoothstep(6.0, 40.0, afuera) * 8.0 * (0.4 + 0.6 * _ruido.get_noise_2d(x * 0.1, z * 0.1))
	var al_cono := Vector2(x - _cono.x, z - _cono.z).length()
	h += maxf(0.0, 1.0 - al_cono / 70.0) * 40.0
	# La caleta del oeste: un brazo de mar que llega hasta el borde del cráter.
	var a_la_caleta := _distancia_al_tramo(Vector2(x, z), Vector2(CALETA.x - 4.0, CALETA.z), Vector2(-200.0, CALETA.z - 20.0))
	# Adentro del cráter no baja: la arena del jefe queda plana; la orilla cae
	# a la caleta justo afuera de la pared.
	var en_el_crater := 1.0 - smoothstep(RADIO_CRATER - 1.0, RADIO_CRATER + 4.0, Vector2(x - CRATER.x, z - CRATER.z).length())
	h = lerpf(h, -2.6, (1.0 - smoothstep(8.0, 26.0, a_la_caleta)) * (1.0 - en_el_crater))
	return h


static func _distancia_al_tramo(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## Nada crece adentro del mar.
func _se_puede_sembrar(x: float, z: float) -> bool:
	return altura(x, z) > NIVEL_MAR + 0.4


func _z_lava(x: float) -> float:
	return Z_LAVA + sin(x * 0.06) * 5.0


## El pasto dorado del cráter.
func _marca_extra(x: float, z: float) -> float:
	return 1.0 - smoothstep(RADIO_CRATER - 3.0, RADIO_CRATER + 3.0, Vector2(x - arena.x, z - arena.z).length())


func _ready() -> void:
	_cono = CRATER + Vector3(0.0, 0.0, -95.0)
	super._ready()


## La lava quema: saca un corazón y vuelve a la última piedra firme. El
## volcán tira rocas; en la ladera ruedan piedras.
func _cada_cuadro(delta: float, lugar: Vector3) -> void:
	var en_la_lava := absf(lugar.z - _z_lava(lugar.x)) < ANCHO_LAVA * 0.5 - 0.5 and lugar.y < NIVEL_LAVA + 0.25
	if en_la_lava and not _gano:
		_jugador.recibir_danio(1, lugar)
		Efectos.impacto(self, lugar, Color(1.0, 0.45, 0.1), 20)
		var vuelve := _ultimo_firme if _ultimo_firme != Vector3.ZERO else sendero[3]
		_jugador.global_position = vuelve + Vector3.UP * 0.4
		_jugador.velocity = Vector3.ZERO
	elif _jugador.is_on_floor() and lugar.y > NIVEL_LAVA + 0.4:
		_ultimo_firme = lugar
	_espera_volcan -= delta
	if _espera_volcan <= 0.0:
		_espera_volcan = ROCA_VOLCAN_PELEA if (_pelea and is_instance_valid(_jefe) and _jefe.furioso()) else ROCA_VOLCAN
		_roca_del_volcan(lugar)
	var en_sendero := _sobre_el_sendero(lugar.x, lugar.z)
	if en_sendero["tramo"] in [5, 6]:
		_espera_ladera -= delta
		if _espera_ladera <= 0.0:
			_espera_ladera = ROCAS_LADERA
			_roca_que_rueda(en_sendero)


## Una roca encendida del volcán cae cerca del jugador: el aro marca dónde.
func _roca_del_volcan(cerca: Vector3) -> void:
	var destino := cerca + Vector3(_azar.randf_range(-3.0, 3.0), 0.0, _azar.randf_range(-3.0, 3.0))
	destino.y = altura(destino.x, destino.z)
	var roca := ProyectilElefante.new()
	roca.tipo = ProyectilElefante.Tipo.TRONCO
	roca.malla_propia = _roca_encendida()
	roca.objetivo = _jugador
	roca.destino = destino
	roca.rodar_hacia = Vector3.ZERO
	add_child(roca)
	roca.lanzar(Transform3D(Basis(), destino + Vector3(6.0, 40.0, -14.0)))
	Sonido.efecto("helicoptero_despegue", -14.0, 2.2)


## Una piedra que rueda ladera abajo cruzando el sendero.
func _roca_que_rueda(en_sendero: Dictionary) -> void:
	var tramo: int = en_sendero["tramo"]
	var adelante := (sendero[tramo + 1] - sendero[tramo]).normalized()
	var costado := adelante.cross(Vector3.UP)
	var lado := 1.0 if _azar.randf() < 0.5 else -1.0
	var cruce := _jugador.global_position + adelante * _azar.randf_range(4.0, 9.0)
	cruce.y = altura(cruce.x, cruce.z)
	var roca := ProyectilElefante.new()
	roca.tipo = ProyectilElefante.Tipo.TRONCO
	var malla := MeshInstance3D.new()
	malla.mesh = _malla_de_roca(2)
	malla.scale = Vector3.ONE * 0.9
	malla.material_override = _negra
	roca.malla_propia = malla
	roca.objetivo = _jugador
	roca.destino = cruce - costado * lado * 5.0
	roca.rodar_hacia = costado * lado
	add_child(roca)
	roca.lanzar(Transform3D(Basis(), roca.destino + Vector3.UP * 4.0 - costado * lado * 4.0))


func _roca_encendida() -> Node3D:
	var malla := MeshInstance3D.new()
	malla.mesh = _malla_de_roca(_azar.randi() % 6)
	malla.scale = Vector3.ONE * 0.9
	var brasa := StandardMaterial3D.new()
	brasa.albedo_color = Color(0.2, 0.08, 0.05)
	brasa.emission_enabled = true
	brasa.emission = Color(1.0, 0.35, 0.05)
	brasa.emission_energy_multiplier = 2.5
	malla.material_override = brasa
	return malla


func _crear_paisaje() -> void:
	_negra = _material_textura("rock_face_03", 3.0, Color(0.28, 0.26, 0.25))
	_crear_mar()
	_crear_lava()
	_crear_playa()
	_crear_selva()
	_crear_cueva()
	_crear_crater()
	_crear_volcan()


func _crear_mar() -> void:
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
	agua.set_shader_parameter("color_hondo", Color(0.03, 0.08, 0.1))
	agua.set_shader_parameter("color_orilla", Color(0.08, 0.14, 0.15))
	agua.set_shader_parameter("color_destello", Color(0.9, 0.5, 0.3))
	# Pocos destellos y grandes: con muchos, el mar abierto de la caleta parecía
	# un tejido de pelos naranjas.
	agua.set_shader_parameter("umbral_destello", 0.42)
	agua.set_shader_parameter("ruido", textura)
	agua.set_shader_parameter("ruido_relieve", relieve)
	# El mar al sur de la playa y la caleta junto al cráter.
	for lugar_tamano in [[Vector3(0.0, NIVEL_MAR, 285.0), Vector2(220.0, 60.0)], [Vector3(-160.0, NIVEL_MAR, -55.0), Vector2(270.0, 170.0)]]:
		var plano := PlaneMesh.new()
		plano.size = lugar_tamano[1]
		var mar := MeshInstance3D.new()
		mar.mesh = plano
		mar.material_override = agua
		mar.position = lugar_tamano[0]
		add_child(mar)
	# El muelle de la caleta, al costado de la lancha.
	var alto := NIVEL_MAR + 0.55
	_muelle(Vector3(-27.0, alto, CALETA.z + 2.6), Vector3(CALETA.x - 2.5, alto, CALETA.z + 2.6), null)


## La lava: una franja que brilla y se mueve despacio, con piedras negras
## planas para cruzar.
func _crear_lava() -> void:
	var sombreador := Shader.new()
	sombreador.code = """shader_type spatial;
render_mode unshaded;
uniform sampler2D ruido : repeat_enable;
void fragment() {
	vec2 uv = UV * vec2(18.0, 2.0);
	float n = texture(ruido, uv * 0.3 + vec2(TIME * 0.02, TIME * 0.01)).r;
	float m = texture(ruido, uv * 0.9 - vec2(TIME * 0.03, 0.0)).r;
	float calor = smoothstep(0.35, 0.75, n * 0.7 + m * 0.5);
	vec3 costra = vec3(0.12, 0.04, 0.02);
	vec3 brasa = mix(vec3(1.0, 0.25, 0.0), vec3(1.0, 0.85, 0.3), smoothstep(0.75, 1.0, calor));
	ALBEDO = mix(costra, brasa * 2.2, calor);
}"""
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.04
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	var lava := ShaderMaterial.new()
	lava.shader = sombreador
	lava.set_shader_parameter("ruido", textura)
	var plano := PlaneMesh.new()
	plano.size = Vector2(terreno_hasta.x - terreno_desde.x, ANCHO_LAVA + 6.0)
	plano.subdivide_width = 30
	var rio := MeshInstance3D.new()
	rio.name = "Lava"
	rio.mesh = plano
	rio.material_override = lava
	rio.position = Vector3((terreno_desde.x + terreno_hasta.x) * 0.5, NIVEL_LAVA, Z_LAVA)
	rio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rio)
	# El brillo de la lava ilumina las orillas.
	for x in [-20.0, 0.0, 20.0]:
		var luz := OmniLight3D.new()
		luz.light_color = Color(1.0, 0.4, 0.1)
		luz.light_energy = 2.5
		luz.omni_range = 18.0
		luz.position = Vector3(x, 1.0, _z_lava(x))
		add_child(luz)
	# Las piedras: discos negros sólidos, uno tras otro, donde cruza el sendero.
	var desde := sendero[3]
	var hasta := sendero[4]
	# Una cada 1,8 m, que se tocan: con 3,5 m el jugador (y el bot) caía en
	# los huecos.
	var pasos := int(desde.distance_to(hasta) / 1.8)
	for i in pasos:
		var parte := (i + 0.5) / pasos
		var lugar := desde.lerp(hasta, parte)
		if absf(lugar.z - _z_lava(lugar.x)) > ANCHO_LAVA * 0.5 + 1.5:
			continue
		lugar.x += _azar.randf_range(-0.25, 0.25)
		# Dos filas: un paso de unos 4 m de ancho.
		for fila in [-1.1, 1.1]:
			_piedra_de_lava(lugar + Vector3(fila, 0.0, 0.0))


func _piedra_de_lava(lugar: Vector3) -> void:
	var piedra := StaticBody3D.new()
	piedra.collision_layer = Reglas.CAPA_MUNDO
	add_child(piedra)
	piedra.global_position = Vector3(lugar.x, NIVEL_LAVA + 0.65, lugar.z)
	var disco := CylinderMesh.new()
	disco.top_radius = 1.25
	disco.bottom_radius = 1.4
	disco.height = 1.4
	disco.radial_segments = 9
	var malla := MeshInstance3D.new()
	malla.mesh = disco
	malla.material_override = _negra
	malla.position.y = -0.7
	piedra.add_child(malla)
	var forma := CollisionShape3D.new()
	var cilindro := CylinderShape3D.new()
	cilindro.radius = 1.3
	cilindro.height = 1.4
	forma.shape = cilindro
	forma.position.y = -0.7
	piedra.add_child(forma)


## La playa negra: palmeras, el barco pesquero que los trajo y mojones.
func _crear_playa() -> void:
	var barco := VehiculoSalida.new()
	barco.name = "BarcoLlegada"
	barco.nombre = "barco_pesquero"
	barco.con_subida = false
	add_child(barco)
	barco.global_position = Vector3(14.0, -0.6, 262.0)
	barco.rotation.y = 1.3
	var palmera := _malla_de("res://assets/modelos/plantas/palmera_coco/palmera_coco.glb")
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 4
	var lugares: Array[Transform3D] = []
	for i in 16:
		var x := azar.randf_range(-30.0, 30.0)
		var z := azar.randf_range(236.0, 262.0)
		if _sobre_el_sendero(x, z)["distancia"] < 6.0:
			continue
		lugares.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * azar.randf_range(0.8, 1.15)), Vector3(x, altura(x, z) - 0.1, z)))
	if palmera:
		_sembrar(palmera, lugares, "Palmeras", true, 160.0)
	for tramo in range(0, 8):
		var pasos := int(_largo[tramo] / 14.0)
		for i in pasos:
			_mojon(_al_costado(tramo, (i + 0.5) / pasos, 3.0 * (1.0 if i % 2 == 0 else -1.0)), _negra)


## La selva: bambú, helechos y árboles de la selva fuera del paso.
func _crear_selva() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 8
	var bambu := _malla_de("res://assets/modelos/plantas/bambu/bambu.glb")
	var arbol := _malla_de("res://assets/modelos/plantas/arbol_selva/arbol_selva.glb")
	var palmera := _malla_de("res://assets/modelos/plantas/palmera_coco/palmera_coco.glb")
	var cerca: Array[Transform3D] = []
	var lejos: Array[Transform3D] = []
	for lugar in _lugares_afuera(380, 1.0, 40.0, Vector2(0.8, 1.3), azar, 0.2):
		var z := lugar.origin.z
		if z < sendero[3].z + 4.0 or z > sendero[1].z + 4.0:
			if z < sendero[5].z or z > sendero[1].z:
				continue
		if absf(z - _z_lava(lugar.origin.x)) < ANCHO_LAVA * 0.5 + 2.0:
			continue
		(cerca if _fuera_del_recorrido(lugar.origin.x, z) < 10.0 else lejos).append(lugar)
	if bambu:
		_sembrar(bambu, cerca, "Bambu", true, 120.0)
	if arbol:
		_sembrar(arbol, lejos, "ArbolesSelva", true, 200.0)
	elif palmera:
		_sembrar(palmera, lejos, "PalmerasSelva", true, 200.0)
	# Cintas de colores atadas en el camino (de atardecer, sin antorchas).
	for tramo in [1, 2]:
		var pasos := int(_largo[tramo] / 8.0)
		for i in pasos:
			_estaca(_al_costado(tramo, (i + 0.5) / pasos, 2.6 * (1.0 if i % 2 == 0 else -1.0)))


## La cueva de lava: arcos de roca negra sobre el sendero y grietas que brillan.
func _crear_cueva() -> void:
	var tramo := 4
	var adelante := (sendero[tramo + 1] - sendero[tramo]).normalized()
	var costado := adelante.cross(Vector3.UP)
	var pasos := int(_largo[tramo] / 4.5)
	var grieta := StandardMaterial3D.new()
	grieta.albedo_color = Color(0.2, 0.05, 0.0)
	grieta.emission_enabled = true
	grieta.emission = Color(1.0, 0.35, 0.05)
	grieta.emission_energy_multiplier = 3.0
	for i in pasos:
		var centro := sendero[tramo].lerp(sendero[tramo + 1], (i + 0.5) / pasos)
		centro.y = altura(centro.x, centro.z)
		# Pilares de -0,3 a 8,2 m (la roca es chata abajo): llegan al techo, cuya cara de abajo está a 7,7 m.
		for lado in [-1.0, 1.0]:
			_roca(centro + costado * lado * (anchos[tramo] * 0.5 + 1.2) + Vector3.UP * 3.2, Vector3(3.0, 10.0, 4.0), _negra)
		if i % 2 == 0:
			# El techo: una laja apoyada en los pilares, alta (los zorros voladores
			# pasan abajo, de 5 a 6,5 m).
			var techo := MeshInstance3D.new()
			techo.mesh = _malla_de_roca(i % 6)
			techo.material_override = _negra
			techo.scale = Vector3(anchos[tramo] + 6.0, 1.6, 4.5)
			techo.position = centro + Vector3.UP * 8.5
			# Lo ancho (x) cruza el sendero, de un pilar al otro.
			techo.rotation.y = Fabrica.angulo_hacia(adelante)
			add_child(techo)
		var luz := Fabrica.caja(Vector3(0.1, 1.6, 0.05), Color(1.0, 0.4, 0.1), centro + costado * (anchos[tramo] * 0.5 - 0.1) * (1.0 if i % 2 == 0 else -1.0) + Vector3.UP * 1.2)
		luz.material_override = grieta
		add_child(luz)
	var brillo := OmniLight3D.new()
	brillo.light_color = Color(1.0, 0.4, 0.15)
	brillo.light_energy = 1.5
	brillo.omni_range = 20.0
	brillo.position = sendero[tramo].lerp(sendero[tramo + 1], 0.5) + Vector3.UP * 3.0
	add_child(brillo)


## El cráter: pasto dorado, palmeras de lontar en el borde y rocas (cobertura).
func _crear_crater() -> void:
	var palmera := _malla_de("res://assets/modelos/plantas/palmera_coco/palmera_coco.glb")
	for lugar: Vector3 in PALMERAS_CRATER:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) - 0.1
		if palmera:
			var instancia := MeshInstance3D.new()
			instancia.mesh = palmera
			instancia.position = donde
			instancia.rotation.y = _azar.randf() * TAU
			add_child(instancia)
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		cuerpo.add_child(Fabrica.colision_caja(Vector3(0.6, 4.0, 0.6), Vector3.UP * 2.0))
		add_child(cuerpo)
		cuerpo.global_position = donde
		_obstaculos.append(Vector4(donde.x, donde.z, 0.7, 0.0))
	for lugar: Vector3 in ROCAS_CRATER:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) + 0.6
		_roca(donde, Vector3(2.6, 1.8, 2.2), _negra)
	# Pasto alto dorado en el borde del cráter.
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/hierba_seca.gdshader")
	var cruz := SurfaceTool.new()
	cruz.begin(Mesh.PRIMITIVE_TRIANGLES)
	for giro in [0.0, PI / 2.0, PI / 4.0]:
		var lamina := QuadMesh.new()
		lamina.size = Vector2(1.2, 1.1)
		lamina.center_offset = Vector3(0.0, 0.55, 0.0)
		cruz.append_from(lamina, 0, Transform3D(Basis(Vector3.UP, giro), Vector3.ZERO))
	var mata := cruz.commit()
	mata.surface_set_material(0, material)
	var lugares: Array[Transform3D] = []
	for i in 500:
		var angulo := _azar.randf() * TAU
		var radio := _azar.randf_range(RADIO_CRATER - 6.0, RADIO_CRATER + 8.0)
		var p := CRATER + Vector3(cos(angulo), 0.0, sin(angulo)) * radio
		lugares.append(Transform3D(Basis(Vector3.UP, _azar.randf() * TAU), Vector3(p.x, altura(p.x, p.z), p.z)))
	_sembrar(mata, lugares, "PastoCrater", false, 90.0)


## El cono del volcán atrás, con humo que sale de la boca.
func _crear_volcan() -> void:
	var boca := _cono + Vector3.UP * (altura(_cono.x, _cono.z) + 1.0)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.35, 0.1)
	luz.light_energy = 8.0
	luz.omni_range = 40.0
	luz.position = boca
	add_child(luz)
	var humo := CPUParticles3D.new()
	humo.amount = 60
	humo.lifetime = 9.0
	humo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	humo.emission_sphere_radius = 6.0
	humo.direction = Vector3(0.2, 1.0, 0.0)
	humo.spread = 15.0
	humo.initial_velocity_min = 3.0
	humo.initial_velocity_max = 6.0
	humo.gravity = Vector3(0.3, 0.2, 0.0)
	humo.scale_amount_min = 6.0
	humo.scale_amount_max = 14.0
	var bocanada := QuadMesh.new()
	bocanada.size = Vector2.ONE
	var gris := StandardMaterial3D.new()
	gris.albedo_color = Color(0.25, 0.22, 0.22, 0.45)
	gris.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gris.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	gris.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bocanada.surface_set_material(0, gris)
	humo.mesh = bocanada
	humo.position = boca
	add_child(humo)


## Los de tierra no se meten en la zanja de la lava (las cobras de la orilla
## perseguían al jugador hasta adentro del río de lava).
func _poner_donde_pisa(animal: Animal) -> void:
	super._poner_donde_pisa(animal)
	if not animal.en_el_agua:
		animal.puede_pisar = func(x: float, z: float) -> bool: return absf(z - _z_lava(x)) > ANCHO_LAVA * 0.5 + 1.0


func _agua_en(x: float, z: float) -> float:
	# En la zanja de la lava no hay agua (estaba más abajo que el mar).
	if absf(z - _z_lava(x)) < ANCHO_LAVA * 0.5 + 3.0:
		return -INF
	return NIVEL_MAR
