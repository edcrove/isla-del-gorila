extends NivelAbierto
## Nivel 8, el último: el Amazonas inundado (PLAN_NIVEL_8.md). La lancha de la
## isla volcánica entra por un río ancho y amarra en el muelle de una casa
## sobre pilotes. Noche de tormenta, con relámpagos y lluvia: el bosque
## inundado (cardúmenes de pirañas en el canal), el dosel (monos aulladores que
## tiran frutos desde las ramas), el lago (familias de nutrias gigantes), el
## ceibo gigante y el claro del jaguar. Con el tesoro, el barco de río toca la
## bocina: al irse muestra los ocho cofres del viaje y sale el cartel de
## ¡Ganaste el juego!, con los créditos.

const CLARO := Vector3(0.0, 0.0, -50.0)
const RADIO_CLARO := 22.0
const NIVEL_AGUA := -0.45
## El canal de las pirañas corre al costado del sendero en el bosque inundado.
const CANAL := 7.5
const LAGO := Vector3(-24.0, 0.0, 64.0)
const RADIO_LAGO := 16.0
const RIO_Z := 262.0
## El río ancho al norte del claro, por donde se va el barco al final: corre de
## oeste a este, con su orilla sur a 4 m del borde del claro.
const RIO_NORTE_Z := -92.0
const ANCHO_RIO_NORTE := 30.0
## El muelle de tablas: del borde del claro hasta el costado del barco.
const MUELLE_X := 4.0
const TEXTURA_BARRO := "res://assets/texturas/brown_mud_leaves_01/brown_mud_leaves_01_%s_4k.jpg"
const TEXTURA_HOJAS := "res://assets/texturas/forest_leaves_02/forest_leaves_02_%s_4k.jpg"
const RAICES_CLARO := [Vector3(-12.0, 0.0, -42.0), Vector3(12.0, 0.0, -44.0), Vector3(-6.0, 0.0, -62.0), Vector3(9.0, 0.0, -60.0)]
const ENTRE_RELAMPAGOS := Vector2(5.0, 11.0)

var _sol: DirectionalLight3D
var _espera_relampago := 4.0
var _relampago := 0.0
var _corteza: StandardMaterial3D
var _lluvia: CPUParticles3D


func _configurar() -> void:
	nombre_nivel = "amazonas"
	nivel_siguiente = ""
	sendero = [
		Vector3(0.0, 0.0, 250.0),  # 0: el muelle de la casa sobre pilotes
		Vector3(0.0, 0.0, 230.0),  # 1: el bosque inundado
		Vector3(8.0, 0.0, 196.0),
		Vector3(-4.0, 0.0, 160.0),  # 3: el dosel
		Vector3(4.0, 0.0, 124.0),
		Vector3(-6.0, 0.0, 88.0),  # 5: la orilla del lago
		Vector3(2.0, 0.0, 50.0),  # 6: el ceibo gigante
		Vector3(0.0, 0.0, 10.0),
		Vector3(0.0, 0.0, -28.0),  # 8: entrada al claro del jaguar
	]
	anchos = [20.0, 12.0, 12.0, 14.0, 14.0, 16.0, 14.0, 14.0, 12.0]
	arena = CLARO
	radio_arena = RADIO_CLARO
	# Al este llega más allá de donde termina la salida del barco (en x = 90
	# terminaban el agua y la orilla).
	terreno_desde = Vector2(-90.0, -150.0)
	terreno_hasta = Vector2(180.0, 290.0)
	plantas_hasta = Vector2(90.0, 290.0)
	semilla = 88
	relieve_camino = 0.15
	relieve_afuera = 1.0
	suelo = {
		"fondo": {"textura": TEXTURA_HOJAS, "tinte": Color(0.55, 0.62, 0.4), "tinte_2": Color(0.4, 0.45, 0.3), "metros": 4.0},
		"camino": {"textura": TEXTURA_BARRO, "tinte": Color(0.6, 0.5, 0.4), "metros": 3.0},
		"extra": {"textura": TEXTURA_BARRO, "tinte": Color(0.35, 0.3, 0.24), "metros": 3.0},
		"rugosidad_extra": 0.3,
	}
	# Noche de tormenta: cielo casi negro y verdoso; los relámpagos alumbran.
	cielo = {
		"arriba": Color(0.03, 0.04, 0.05), "horizonte": Color(0.08, 0.1, 0.1),
		"suelo_horizonte": Color(0.06, 0.08, 0.06), "suelo_abajo": Color(0.02, 0.03, 0.02),
		"sol": Color(0.55, 0.65, 0.85), "energia_sol": 0.35, "giro_sol": Vector3(-50.0, 30.0, 0.0),
		"ambiente": 0.4, "niebla": Color(0.1, 0.13, 0.12), "densidad_niebla": 0.006,
		"niebla_volumetrica": 0.004, "exposicion": 1.4, "sol_tamano": 1.0,
	}
	# 20 animales: 8 pirañas en dos cardúmenes, 6 monos aulladores en dos
	# grupos y 6 nutrias (dos familias de dos en el lago y dos más antes del claro).
	animales = [
		["pirana", 1, 0.5, CANAL, 4, 1.4], ["pirana", 2, 0.55, -CANAL, 4, 1.4],
		["mono", 3, 0.3, 6.0], ["mono", 3, 0.55, -6.0], ["mono", 3, 0.8, 6.0],
		["mono", 4, 0.3, -6.0], ["mono", 4, 0.55, 6.0], ["mono", 4, 0.8, -6.0],
		# Las del lago, de a dos: antes quedaban del otro lado de la pared
		# invisible y no atacaban; ahora llegan (auditoría del 10/12, fila 7),
		# y con tres por familia el bot de siempre perdía ahí sin balas.
		["nutria", 5, 0.4, -9.0, 2, 1.6], ["nutria", 5, 0.75, -9.0, 2, 1.6],
		["nutria", 6, 0.55, -5.0, 2, 1.4],
	]
	# Tiros (8 + 6 + 16 = 30) / balas (27) = 1,1.
	# 11 pilas (33 balas; los animales del camino piden 30, antes había 27).
	pilas_de_balas = [[0, 0.4], [0, 0.7], [1, 0.2], [2, 0.1], [2, 0.6], [3, 0.1], [4, 0.1], [4, 0.6], [4, 0.9], [5, 0.05], [5, 0.2], [6, 0.3], [7, 0.3]]
	lugares_de_corazones = [[0, 0.6], [3, 0.0], [5, 0.0], [7, 0.1]]
	especie_jefe = "jaguar"
	nombre_jefe = "Jaguar"
	lugar_jefe = CLARO + Vector3(0.0, 0.0, -8.0)
	vehiculo = "barco_rio"
	# El barco espera amarrado al muelle, mirando río abajo (al este), y se va
	# por el medio del río.
	lugar_vehiculo = Vector3(6.0, 0.0, RIO_NORTE_Z + 6.0)
	altura_vehiculo = NIVEL_AGUA - 0.1
	giro_vehiculo = Fabrica.angulo_hacia(Vector3.RIGHT)
	ruta_vehiculo = [Vector3(30.0, 0.0, RIO_NORTE_Z + 2.0), Vector3(60.0, 0.0, RIO_NORTE_Z - 1.0), Vector3(85.0, 0.0, RIO_NORTE_Z - 6.0), Vector3(140.0, 0.0, RIO_NORTE_Z - 14.0)]
	lugar_subida_vehiculo = CLARO + Vector3(MUELLE_X, 0.0, -RADIO_CLARO + 3.0)
	aviso_inicio = "Llegaste al Amazonas, el último tramo. Ojo con el agua honda: hay pirañas"
	aviso_jefe = "¡El jaguar! Si se agazapa, salta: correte de costado. Y alejate de sus zarpazos"
	aviso_vencido = "¡Venciste al jaguar! Agarrá el último tesoro"
	aviso_cofre = "¡Tenés el último tesoro! El barco de río tocó la bocina: subite"
	aviso_falta_oro = "Primero vencé al jaguar y agarrá el tesoro"
	arma_secundaria = "lanza"
	imagen_ganaste = "res://assets/graficos/final_ganaste.jpg"
	# En la pelea se reponen balas y corazones (con menos, el bot de siempre
	# llegaba sin balas a la mitad de la pelea).
	espera_reponer_corazon = 28.0
	# El jaguar tiene 120 de vida: más balas (con 4,5 s el bot perdía a 28).
	# 10/12: 2,4 (antes 2,8): con el salto de verdad del jaguar el bot de
	# siempre perdía a 26 de vida, sin balas.
	espera_reponer_balas = 2.4
	balas_por_reposicion = 5
	balas_arena_minimo = 12
	segundos_salida = 9.0


func _relieve(x: float, z: float, afuera: float, h: float) -> float:
	# El bosque inundado: canales de agua a los dos lados del sendero.
	var en_sendero := _sobre_el_sendero(x, z)
	var tramo: int = en_sendero["tramo"]
	if tramo in [1, 2]:
		var del_medio: float = en_sendero["distancia"]
		h = minf(h, lerpf(h, -1.4, smoothstep(CANAL - 3.5, CANAL - 1.5, del_medio)))
	# El lago de las nutrias.
	var al_lago := Vector2(x - LAGO.x, z - LAGO.z).length()
	if al_lago < RADIO_LAGO + 3.0:
		h = minf(h, lerpf(h, -1.6, smoothstep(RADIO_LAGO + 3.0, RADIO_LAGO - 2.0, al_lago)))
	# El río ancho de la llegada, al sur.
	h = lerpf(h, -2.0, smoothstep(RIO_Z - 6.0, RIO_Z + 4.0, z))
	h += smoothstep(10.0, 40.0, afuera) * 3.0 * (0.5 + 0.5 * _ruido.get_noise_2d(x * 0.15, z * 0.15))
	# El río ancho del norte, donde espera el barco: la orilla baja suave.
	var al_rio := absf(z - _z_rio_norte(x))
	h = lerpf(h, -2.2, 1.0 - smoothstep(ANCHO_RIO_NORTE * 0.5 - 4.0, ANCHO_RIO_NORTE * 0.5 + 2.0, al_rio))
	return h


## Nada crece adentro del agua (el río del norte, los canales, el lago).
func _se_puede_sembrar(x: float, z: float) -> bool:
	return altura(x, z) > NIVEL_AGUA + 0.4


## El medio del río del norte, que serpentea un poco.
func _z_rio_norte(x: float) -> float:
	return RIO_NORTE_Z + sin(x * 0.03) * 4.0 - smoothstep(40.0, 110.0, x) * 10.0


func _marca_extra(x: float, z: float) -> float:
	var al_lago := Vector2(x - LAGO.x, z - LAGO.z).length()
	return 1.0 - smoothstep(RADIO_LAGO, RADIO_LAGO + 4.0, al_lago)


func _al_crear_animal(animal: Animal, _datos: Array) -> void:
	if animal.especie == "pirana":
		animal.casa = animal.global_position
		animal.correa = 4.0
		animal.en_el_agua = true
	elif animal.especie == "mono":
		# En una rama del dosel: sube a 4,5 m, sobre una plataforma de ramas.
		var lugar := animal.global_position
		var rama := StaticBody3D.new()
		rama.collision_layer = Reglas.CAPA_MUNDO
		add_child(rama)
		rama.global_position = lugar + Vector3.UP * 4.3
		var tabla := Fabrica.cilindro(0.18, 2.6, Color(0.35, 0.26, 0.18))
		tabla.rotation.z = PI / 2.0
		tabla.material_override = _corteza
		rama.add_child(tabla)
		rama.add_child(Fabrica.colision_caja(Vector3(2.6, 0.3, 1.2)))
		var tronco := Fabrica.cilindro(0.35, 9.0, Color(0.35, 0.26, 0.18), lugar + Vector3(1.4, 4.5, 0.0))
		tronco.material_override = _corteza
		add_child(tronco)
		animal.global_position = lugar + Vector3.UP * 4.6
		animal.casa = animal.global_position
		animal.correa = 0.5


func _ready() -> void:
	super._ready()
	# La luz de este nivel: viniendo de otro, la del anterior sigue en el
	# grupo hasta que se libera.
	for luz in get_tree().get_nodes_in_group("luna"):
		if is_ancestor_of(luz):
			_sol = luz as DirectionalLight3D


## La tormenta: relámpagos que alumbran todo un instante y el trueno después.
## Al irse en el barco (el nivel ya no llama a _cada_cuadro) la tormenta sigue:
## la lluvia acompaña al barco y siguen los relámpagos. Antes se cortaba.
func _process(delta: float) -> void:
	if _gano:
		_cada_cuadro(delta, _jugador.global_position)


func _cada_cuadro(delta: float, _lugar: Vector3) -> void:
	_espera_relampago -= delta
	if _espera_relampago <= 0.0:
		_espera_relampago = _azar.randf_range(ENTRE_RELAMPAGOS.x, ENTRE_RELAMPAGOS.y)
		_relampago = 1.0
		get_tree().create_timer(_azar.randf_range(0.4, 1.4), false).timeout.connect(func() -> void:
			Sonido.efecto("golpe_suelo", -2.0, 0.35)
		)
	if _relampago > 0.0 and is_instance_valid(_sol):
		_relampago = maxf(_relampago - delta * 4.0, 0.0)
		var parpadeo := _relampago * (0.6 + 0.4 * sin(_relampago * 40.0))
		_sol.light_energy = 0.35 + parpadeo * 3.5
	if is_instance_valid(_lluvia):
		_lluvia.global_position = _jugador.global_position + Vector3.UP * 9.0


func _crear_paisaje() -> void:
	_corteza = _material_textura("bark_brown_02", 0.8, Color(0.6, 0.55, 0.48))
	_crear_agua()
	_crear_lluvia()
	_crear_casa()
	_crear_selva()
	_crear_ceibo()
	_crear_claro()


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
	# Agua de río barrosa, marrón verdosa, que se distingue de la noche (antes
	# era casi negra y no se veía dónde empezaba lo hondo).
	agua.set_shader_parameter("color_hondo", Color(0.15, 0.14, 0.09))
	agua.set_shader_parameter("color_orilla", Color(0.22, 0.2, 0.14))
	# Destello suave, del gris del cielo de tormenta: uno claro se veía como
	# manchas blancas y negras.
	agua.set_shader_parameter("color_destello", Color(0.2, 0.24, 0.25))
	agua.set_shader_parameter("umbral_destello", 0.5)
	agua.set_shader_parameter("reflejo_cielo", Color(0.07, 0.1, 0.1))
	agua.set_shader_parameter("ruido", textura)
	agua.set_shader_parameter("ruido_relieve", relieve)
	# Una sola lámina de agua oscura en todo el nivel: se ve donde el suelo
	# queda más bajo (los canales, el lago, el río).
	var plano := PlaneMesh.new()
	plano.size = Vector2(terreno_hasta.x - terreno_desde.x, terreno_hasta.y - terreno_desde.y + 40.0)
	var agua_nivel := MeshInstance3D.new()
	agua_nivel.name = "Agua"
	agua_nivel.mesh = plano
	agua_nivel.material_override = agua
	agua_nivel.position = Vector3((terreno_desde.x + terreno_hasta.x) * 0.5, NIVEL_AGUA, (terreno_desde.y + terreno_hasta.y) * 0.5 + 20.0)
	add_child(agua_nivel)


func _crear_lluvia() -> void:
	_lluvia = CPUParticles3D.new()
	_lluvia.amount = 900
	_lluvia.lifetime = 1.0
	_lluvia.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_lluvia.emission_box_extents = Vector3(16.0, 1.0, 16.0)
	_lluvia.direction = Vector3(0.1, -1.0, 0.0)
	_lluvia.spread = 3.0
	_lluvia.initial_velocity_min = 16.0
	_lluvia.initial_velocity_max = 20.0
	_lluvia.gravity = Vector3.ZERO
	var gota := QuadMesh.new()
	gota.size = Vector2(0.012, 0.45)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.7, 0.8, 0.9, 0.18)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	gota.surface_set_material(0, material)
	_lluvia.mesh = gota
	add_child(_lluvia)


## La casa sobre pilotes con su muelle y faroles (de noche sí), y la lancha
## de la isla volcánica amarrada.
func _crear_casa() -> void:
	var tablas := _material_textura("weathered_planks", 1.4, Color(0.75, 0.68, 0.6))
	var casa := Vector3(-12.0, 0.0, 252.0)
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	add_child(cuerpo)
	cuerpo.global_position = casa + Vector3.UP * 1.6
	var piso := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(7.0, 0.2, 6.0)
	piso.mesh = caja
	piso.material_override = tablas
	cuerpo.add_child(piso)
	var paredes := MeshInstance3D.new()
	var caja_paredes := BoxMesh.new()
	caja_paredes.size = Vector3(5.0, 2.6, 4.0)
	paredes.mesh = caja_paredes
	paredes.material_override = tablas
	paredes.position.y = 1.4
	cuerpo.add_child(paredes)
	var techo := MeshInstance3D.new()
	var prisma := PrismMesh.new()
	prisma.size = Vector3(6.4, 1.8, 5.4)
	techo.mesh = prisma
	techo.material_override = Campamento.material_paja(Color(0.55, 0.46, 0.26))
	techo.position.y = 3.6
	cuerpo.add_child(techo)
	cuerpo.add_child(Fabrica.colision_caja(Vector3(7.0, 3.0, 6.0), Vector3.UP * 1.4))
	for x in [-3.0, 3.0]:
		for z in [-2.5, 2.5]:
			var pilote := Fabrica.cilindro(0.15, 4.0, Color(0.3, 0.24, 0.18), casa + Vector3(x, -0.4, z))
			pilote.material_override = _corteza
			add_child(pilote)
	_obstaculos.append(Vector4(casa.x, casa.z, 4.5, 0.0))
	for lugar in [casa + Vector3(3.6, 1.7, 3.0), casa + Vector3(-3.6, 1.7, 3.0), Vector3(3.0, 0.0, 244.0)]:
		_farol(lugar)
	var lancha := VehiculoSalida.new()
	lancha.name = "LanchaLlegada"
	lancha.nombre = "lancha"
	lancha.con_subida = false
	add_child(lancha)
	lancha.global_position = Vector3(10.0, NIVEL_AGUA - 0.1, RIO_Z + 4.0)
	lancha.rotation.y = 1.4


func _farol(lugar: Vector3) -> void:
	if lugar.y == 0.0:
		lugar.y = altura(lugar.x, lugar.z)
	add_child(Fabrica.cilindro(0.05, 1.6, Color(0.3, 0.22, 0.15), lugar + Vector3.UP * 0.8))
	add_child(Fabrica.esfera(0.12, Color(1.0, 0.75, 0.35), lugar + Vector3.UP * 1.65, 3.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.7, 0.35)
	luz.light_energy = 1.8
	luz.omni_range = 9.0
	luz.position = lugar + Vector3.UP * 1.7
	add_child(luz)


## La selva: árboles de la selva y ceibos chicos fuera del paso, y raíces.
func _crear_selva() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla + 5
	var arbol := _malla_de("res://assets/modelos/plantas/arbol_selva/arbol_selva.glb")
	var palmera := _malla_de("res://assets/modelos/plantas/palmera_coco/palmera_coco.glb")
	var lugares := _lugares_afuera(420, 2.0, 40.0, Vector2(0.8, 1.3), azar, 0.3)
	var unos: Array[Transform3D] = []
	var otros: Array[Transform3D] = []
	for k in lugares.size():
		(unos if k % 3 != 0 else otros).append(lugares[k])
	if arbol:
		_sembrar(arbol, unos, "ArbolesSelva", true, 180.0)
	if palmera:
		_sembrar(palmera, otros, "Palmeras", true, 180.0)
	# Raíces altas a los costados del sendero (los nidos de las nutrias y donde
	# se sube uno a esquivar).
	for i in 16:
		var tramo := 1 + i % 7
		var lugar := _al_costado(tramo, _azar.randf(), (1.0 if i % 2 == 0 else -1.0) * (anchos[tramo] * 0.5 + _azar.randf_range(0.5, 3.0)))
		lugar.y = altura(lugar.x, lugar.z) + 0.3
		var raiz := Fabrica.cilindro(0.25, 3.5, Color(0.3, 0.24, 0.18), lugar)
		raiz.rotation = Vector3(_azar.randf_range(0.8, 1.3), _azar.randf() * TAU, 0.0)
		raiz.material_override = _corteza
		add_child(raiz)


## El ceibo gigante, junto al sendero: tronco enorme con raíces tabulares.
func _crear_ceibo() -> void:
	var lugar := _al_costado(6, 0.5, 12.0)
	lugar.y = altura(lugar.x, lugar.z) - 0.2
	var modelo := _malla_de("res://assets/modelos/plantas/ceibo/ceibo.glb")
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	add_child(cuerpo)
	cuerpo.global_position = lugar
	if modelo:
		var instancia := MeshInstance3D.new()
		instancia.mesh = modelo
		instancia.scale = Vector3.ONE * 1.3
		cuerpo.add_child(instancia)
	else:
		var tronco := Fabrica.cilindro(2.2, 26.0, Color(0.45, 0.4, 0.35), Vector3.UP * 13.0)
		tronco.material_override = _corteza
		cuerpo.add_child(tronco)
	var forma := CollisionShape3D.new()
	var cilindro := CylinderShape3D.new()
	cilindro.radius = 2.4
	cilindro.height = 20.0
	forma.shape = cilindro
	forma.position.y = 10.0
	cuerpo.add_child(forma)
	_obstaculos.append(Vector4(lugar.x, lugar.z, 3.0, 0.0))


## El claro del jaguar: raíces altas y troncos (la cobertura).
func _crear_claro() -> void:
	for lugar: Vector3 in RAICES_CLARO:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) + 0.5
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		add_child(cuerpo)
		cuerpo.global_position = donde
		cuerpo.rotation.y = _azar.randf() * PI
		var tronco := Fabrica.cilindro(0.5, 4.5, Color(0.35, 0.28, 0.2))
		tronco.rotation.z = PI / 2.0
		tronco.material_override = _corteza
		cuerpo.add_child(tronco)
		cuerpo.add_child(Fabrica.colision_caja(Vector3(4.5, 1.0, 1.0)))
		_obstaculos.append(Vector4(donde.x, donde.z, 2.3, 0.0))
	_crear_muelle()


## El muelle, del borde del claro al costado del barco, con dos faroles en la punta.
func _crear_muelle() -> void:
	var alto := NIVEL_AGUA + 0.55
	var hasta := lugar_vehiculo.z + 2.4
	_muelle(Vector3(MUELLE_X, alto, CLARO.z - RADIO_CLARO + 3.0), Vector3(MUELLE_X, alto, hasta), _corteza)
	for x in [-1.1, 1.1]:
		_farol(Vector3(MUELLE_X + x, alto + 0.08, hasta + 0.4))


## Al irse el barco: en la cubierta, los ocho cofres del viaje, uno por nivel.
func _victoria(jugador: Jugador) -> void:
	super._victoria(jugador)
	for i in 8:
		var cofre := Cofre.new()
		cofre.monitoring = false
		_vehiculo.add_child(cofre)
		cofre.position = Vector3(-1.2 + (i % 4) * 0.8, 1.2, -2.0 + (i / 4) * 1.0)
		cofre.scale = Vector3.ONE * 0.6


## El último nivel termina el juego: el cartel dice que se ganó el juego y
## muestra los créditos.
func _terminar_partida(gano: bool) -> void:
	super._terminar_partida(gano)
	if gano:
		_hud._titulo_final.text = "¡Ganaste el juego!"


func _agua_en(_x: float, _z: float) -> float:
	return NIVEL_AGUA
