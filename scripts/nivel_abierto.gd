class_name NivelAbierto
extends Node3D
## Base de los niveles 4 a 8 (desierto, bosque, Ártico, isla volcánica y
## Amazonas), armada sobre la sabana (ver sabana.gd y PLAN_NIVEL_4.md a
## PLAN_NIVEL_8.md): un sendero con zonas, el terreno que lo rodea, animales en
## el camino, balas y corazones, la zona del jefe al final, el cofre y el
## vehículo con que se escapa. Cada nivel pone sus datos en _configurar() y su
## paisaje en _crear_paisaje(); lo demás es igual en todos.
## Se llega con lo que el jugador traía del nivel anterior (se guarda al
## llegar) y al arrancar hay 5 balas y un corazón en el piso; morir vuelve al
## inicio del nivel con lo guardado, o a la entrada de la zona del jefe con lo
## que traía al entrar si ya había llegado ahí; escapar lleva al que sigue (o,
## en el último, al cartel de ¡Ganaste el juego!).

# --- Lo que pone cada nivel en _configurar() ---------------------------------

## Nombre del nivel para Partida ("desierto", "bosque"...).
var nombre_nivel := ""
## El que sigue ("" en el último: termina el juego).
var nivel_siguiente := ""
## Por dónde pasa el medio del sendero y su ancho en cada punto.
var sendero: Array[Vector3] = []
var anchos: Array[float] = []
var ancho_camino := 3.2
## La zona del jefe: un claro redondo al final.
var arena := Vector3.ZERO
var radio_arena := 22.0
var terreno_desde := Vector2(-90.0, -130.0)
var terreno_hasta := Vector2(90.0, 280.0)
var celda := 2.0
## Dónde van las plantas sueltas (NAN: todo el terreno). Si el terreno se
## estira para que no se vea el borde en la salida, las plantas siguen donde
## estaban (si no, quedaban más ralas cerca del camino).
var plantas_desde := Vector2(NAN, NAN)
var plantas_hasta := Vector2(NAN, NAN)
## Metros que se puede caminar más allá del ancho del sendero, entre los
## árboles (0: la pared va justo al borde del paso).
var margen_limites := 0.0
var semilla := 41
## Cuánto ondula el suelo en el sendero y fuera de él (metros).
var relieve_camino := 0.25
var relieve_afuera := 1.6
## Las texturas del suelo (ver suelo_nivel.gdshader): carpeta y tinte de cada
## capa, y cada cuántos metros se repiten.
var suelo := {}
## El cielo, el sol y la niebla (ver _crear_ambiente).
var cielo := {}
## Animales: [especie, tramo, parte, metros al costado, cuántos, radio de la
## manada]; las aves van en "aves": [especie, tramo, parte, altura de vuelo].
var animales: Array = []
var aves: Array = []
## Pilas de cartuchos y lugares de corazones: [tramo, parte].
var pilas_de_balas: Array = []
var balas_por_pila := 3
var lugares_de_corazones: Array = []
## El jefe y el vehículo de salida (ver Jefe y VehiculoSalida).
var especie_jefe := "rinoceronte"
var nombre_jefe := "Rinoceronte"
var lugar_jefe := Vector3.ZERO
var vehiculo := "globo"
var lugar_vehiculo := Vector3.ZERO
## Si no es NAN, la altura donde queda el vehículo (el hidroavión y los barcos
## flotan en el agua); si no, apoyado en el suelo.
var altura_vehiculo := NAN
## Hacia dónde mira el vehículo mientras espera (NAN: de espaldas a la arena)
## y por dónde se va (ver VehiculoSalida.ruta; vacía: derecho).
var giro_vehiculo := NAN
var ruta_vehiculo: Array[Vector3] = []
## Dónde se sube al vehículo si espera lejos de la arena (ver VehiculoSalida.lugar_subida).
var lugar_subida_vehiculo := Vector3(NAN, NAN, NAN)
var segundos_salida := 7.0
## Lo que se dice al llegar, al despertar al jefe, al vencerlo y al abrir el cofre.
var aviso_inicio := ""
var aviso_jefe := ""
var aviso_vencido := ""
var aviso_cofre := ""
var aviso_falta_oro := ""
var arma_secundaria := "machete"
var musica := "selva"
var imagen_ganaste := ""
## En la zona del jefe se reponen balas y corazones (más despacio en cada nivel).
var balas_arena_minimo := 6
## Cuántas aparecen cada vez.
var balas_por_reposicion := 3
var espera_reponer_balas := 6.0
var espera_reponer_corazon := 35.0
## Atacan de a uno más que lo que diga el ajuste.
var atacan_de_mas := 0
## Más allá de esto fuera del paso, vuelve al sendero.
var fuera_maximo := 5.0
var altura_caida := -15.0

const ALTO_PARED := 4.0
const PROFUNDIDAD_PARED := 2.0
const COSTADO_OBJETOS := 0.8

var _ruido := FastNoiseLite.new()
var _azar := RandomNumberGenerator.new()
var _azar_arena := RandomNumberGenerator.new()
var _desde: Array[Vector2] = []
var _tramo: Array[Vector2] = []
var _largo: Array[float] = []
var _largo_total := 0.0
var _meta: Node3D
var _gano := false
var _pelea := false
## Si ya se guardó el punto de control de la zona del jefe.
var _punto_de_control := false
var _espera_balas := 0.0
var _espera_corazon := 0.0
## Rocas, troncos y árboles que frenan (x, z, radio): los objetos no van encima.
var _obstaculos: Array[Vector4] = []
var _jefe: Jefe
var _vehiculo: VehiculoSalida
var _material_suelo: ShaderMaterial
var _cargados := {}

@onready var _jugador: Jugador = $Jugador
@onready var _camara: CamaraSeguimiento = $Camara
@onready var _hud: Hud = $Hud


func _configurar() -> void:
	pass


## El paisaje propio del nivel (rocas, árboles, agua...). Se llama después de
## armar el terreno y antes de los animales.
func _crear_paisaje() -> void:
	pass


## Lo que el nivel suma a la altura del suelo en (x, z); "afuera" es cuántos
## metros queda del paso o de la arena (0 adentro).
func _relieve(_x: float, _z: float, _afuera: float, h: float) -> float:
	return h


## Cuánto de la tercera capa del suelo (sal, barro, hielo...) va en (x, z).
func _marca_extra(_x: float, _z: float) -> float:
	return 0.0


func _ready() -> void:
	_configurar()
	_ruido.seed = semilla
	_ruido.frequency = 0.05
	_azar.seed = semilla
	_azar_arena.seed = semilla + 2000
	_medir_sendero()
	_crear_ambiente()
	ModeloHumano.luces_de_juego(_camara)
	_crear_terreno()
	_crear_limites()
	_crear_paisaje()
	_crear_meta()
	_crear_vehiculo()
	var antes := get_child_count()
	_crear_animales()
	Dificultad.ajustar_animales(self, antes, altura)
	_crear_objetos()
	_jugador.secundaria = arma_secundaria
	_jugador.get_node("Linterna").add_to_group("linterna")
	Calidad.aplicar(get_tree())
	var inicio := sendero[0].lerp(sendero[1], 0.25)
	inicio.y = altura(inicio.x, inicio.z)
	_jugador.global_position = inicio + Vector3.UP * 0.5
	_jugador.rotation.y = Fabrica.angulo_hacia(sendero[1] - sendero[0])
	Recolectable.dejar_al_empezar(self, inicio, sendero[1] - sendero[0], altura)
	# Punto de control (murió con el jefe), o para probar la pelea con el
	# jefe sin cruzar: `-- arena` al final.
	var en_el_jefe := Partida.arranca_en_el_jefe(nombre_nivel) or OS.get_cmdline_user_args().has("arena")
	if en_el_jefe:
		var entrada := sendero[-1]
		_jugador.global_position = Vector3(entrada.x, altura(entrada.x, entrada.z) + 0.5, entrada.z)
		_jugador.rotation.y = Fabrica.angulo_hacia(arena - entrada)
	_traer_equipaje()
	_jugador.murio.connect(_al_morir_jugador)
	_jugador.agua = _agua_en
	_hud.conectar(_jugador)
	_crear_jefe()
	_hud.apuntar_a(_meta)
	_hud.jugar_de_nuevo.connect(_jugar_de_nuevo)
	_hud.ir_al_menu.connect(Partida.ir_a.bind(Partida.ESCENA_MENU))
	# Volviendo al punto de control, no el aviso de llegada al nivel.
	_hud.mostrar_aviso("Volviste a la entrada de la zona del jefe, con lo que traías al entrar" if en_el_jefe else aviso_inicio, 5.0)
	_camara.colocar()
	Sonido.musica(musica)
	Sonido.ambiente("")


func _physics_process(delta: float) -> void:
	if _gano:
		# La cámara acompaña los giros del vehículo que se va por su ruta.
		if is_instance_valid(_vehiculo):
			_camara.giro = lerp_angle(_camara.giro, _vehiculo.rotation.y, minf(delta * 1.5, 1.0))
		return
	var lugar := _jugador.global_position
	if _pelea:
		_reponer_objetos_de_la_arena(delta)
	if _jugador.vivo and is_instance_valid(_jefe) and _jefe.esta_vivo() and Vector2(lugar.x - arena.x, lugar.z - arena.z).length() < radio_arena - 1.0:
		_jefe.despertar()
	_cada_cuadro(delta, lugar)
	if lugar.y > altura_caida and _fuera_del_recorrido(lugar.x, lugar.z) < fuera_maximo:
		return
	var en_sendero := _sobre_el_sendero(lugar.x, lugar.z)
	var vuelve: Vector3 = sendero[0] if en_sendero["atras"] else en_sendero["punto"]
	vuelve.y = altura(vuelve.x, vuelve.z)
	_jugador.global_position = vuelve + Vector3.UP * 0.5
	_jugador.velocity = Vector3.ZERO


## La altura del agua en (x, z), o -INF si ahí no hay agua (ver Jugador.agua:
## metido en el agua camina más despacio y deja ondas).
func _agua_en(_x: float, _z: float) -> float:
	return -INF


## Lo que el nivel hace en cada cuadro (el agua que frena, la lava que quema).
func _cada_cuadro(_delta: float, _lugar: Vector3) -> void:
	pass


# --- Reglas del nivel -------------------------------------------------------


func _traer_equipaje() -> void:
	if Partida.equipaje.is_empty():
		return
	_jugador.puntos = Partida.equipaje["puntos"]
	_jugador.corazones = Partida.equipaje["corazones"]
	_jugador.balas = Partida.equipaje["balas"]
	_jugador.estado_cambiado.emit()


func _al_vencer_animal(enemigo: Enemigo) -> void:
	var puntos: int = Reglas.PUNTOS.get(enemigo.get("especie"), 5)
	_jugador.sumar_puntos(puntos)
	_hud.mostrar_puntos_ganados(puntos)


## Subir con el tesoro: el vehículo se va con el jugador y, al irse, el nivel
## que sigue (o el cartel final en el último).
func _victoria(jugador: Jugador) -> void:
	if _gano or not jugador.vivo or not jugador.controlable:
		return
	_gano = true
	jugador.subir_al_barco(_vehiculo.asiento)
	# Si el vehículo tiene lugar de copiloto, va el otro protagonista.
	if _vehiculo.asiento_2:
		var otro := ModeloHumano.crear("varon" if Partida.personaje == Partida.Personaje.NENA else "nena", jugador.ropa)
		otro.name = "Copiloto"
		_vehiculo.asiento_2.add_child(otro)
		otro.mover("quieto")
	_hud.ocultar_para_el_final()
	_camara.objetivo = _vehiculo
	_camara.giro = _vehiculo.rotation.y
	_camara.distancia = 24.0 if vehiculo == "hidroavion_uruguay" else 14.0 if vehiculo in ["globo", "hidroavion", "barco_rio"] else 9.0
	_camara.angulo_grados = 18.0
	_camara.suavizado = 25.0
	Sonido.parar_musica()
	_vehiculo.salir(segundos_salida, func(lugar: Vector3, empuje: Vector3, tamano: float) -> void: _levantar(lugar, empuje, tamano), altura).tween_callback(_ganar)


## Lo que levanta el vehículo al irse (polvo, agua o nieve).
func _levantar(lugar: Vector3, empuje: Vector3, tamano: float) -> void:
	if vehiculo in ["lancha", "barco_rio", "hidroavion", "hidroavion_uruguay"]:
		# En el agua: gotas y espuma a la altura del agua, no polvo. (Con la
		# altura del vehículo, más baja, el anillo quedaba bajo el agua.)
		var agua := _agua_en(lugar.x, lugar.z)
		lugar.y = agua if agua > -INF else _vehiculo.global_position.y
		Efectos.salpicadura(self, lugar, empuje, tamano * 0.8)
		return
	Efectos.polvareda(self, lugar, empuje, tamano, Efectos.NIEVE if vehiculo == "trineo" else Efectos.TIERRA_ROJA)


func _ganar() -> void:
	if nivel_siguiente != "":
		Partida.llegar_a(nivel_siguiente, _jugador.puntos, _jugador.corazones, _jugador.balas)
		return
	Sonido.efecto("victoria")
	Partida.borrar_guardado()
	_terminar_partida(true)


func _al_morir_jugador() -> void:
	await get_tree().create_timer(1.5).timeout
	Sonido.parar_musica()
	Sonido.efecto("derrota")
	_terminar_partida(false)


func _terminar_partida(gano: bool) -> void:
	var puesto := Records.agregar(Partida.nombre, _jugador.puntos, gano)
	var imagen: Texture2D = load(imagen_ganaste) if imagen_ganaste != "" and ResourceLoader.exists(imagen_ganaste) else null
	_hud.mostrar_final(gano, _jugador.puntos, puesto, imagen)


func _jugar_de_nuevo() -> void:
	if _gano:
		Partida.ir_a(Partida.ESCENA_ISLA)
	else:
		Partida.reintentar(nombre_nivel)


# --- El recorrido -----------------------------------------------------------


func _medir_sendero() -> void:
	for i in sendero.size() - 1:
		_desde.append(Vector2(sendero[i].x, sendero[i].z))
		_tramo.append(Vector2(sendero[i + 1].x, sendero[i + 1].z) - _desde[i])
		_largo.append(_tramo[i].length())
		_largo_total += _largo[i]


## Dónde cae un punto respecto del sendero: el tramo más cercano, en qué parte
## de él, el punto más cercano, la distancia, de qué lado y si quedó atrás.
func _sobre_el_sendero(x: float, z: float) -> Dictionary:
	var punto := Vector2(x, z)
	var tramo := 0
	var parte := 0.0
	var distancia := INF
	var atras := false
	for i in _desde.size():
		var sin_recortar := (punto - _desde[i]).dot(_tramo[i]) / (_largo[i] * _largo[i])
		var en_tramo := clampf(sin_recortar, 0.0, 1.0)
		var hasta_ahi := punto.distance_squared_to(_desde[i] + _tramo[i] * en_tramo)
		if hasta_ahi < distancia:
			distancia = hasta_ahi
			tramo = i
			parte = en_tramo
			atras = i == 0 and sin_recortar < 0.0
	var cerca := _desde[tramo] + _tramo[tramo] * parte
	var derecha := Vector2(-_tramo[tramo].y, _tramo[tramo].x)
	return {
		"tramo": tramo,
		"parte": parte,
		"distancia": sqrt(distancia),
		"lado": signf((punto - cerca).dot(derecha)),
		"atras": atras,
		"punto": Vector3(cerca.x, 0.0, cerca.y),
	}


func _ancho(en_sendero: Dictionary) -> float:
	var tramo: int = en_sendero["tramo"]
	return lerpf(anchos[tramo], anchos[tramo + 1], en_sendero["parte"])


func _fuera_del_recorrido(x: float, z: float) -> float:
	return _fuera(_sobre_el_sendero(x, z), x, z)


func _fuera(en_sendero: Dictionary, x: float, z: float) -> float:
	var del_paso: float = en_sendero["distancia"] - _ancho(en_sendero) * 0.5
	return minf(del_paso, Vector2(x - arena.x, z - arena.z).length() - radio_arena)


func altura(x: float, z: float) -> float:
	return _altura(_sobre_el_sendero(x, z), x, z)


func _altura(en_sendero: Dictionary, x: float, z: float) -> float:
	var afuera := maxf(_fuera(en_sendero, x, z), 0.0)
	var h := _ruido.get_noise_2d(x, z) * relieve_camino
	h += (_ruido.get_noise_2d(x * 0.4 + 300.0, z * 0.4) * relieve_afuera + relieve_afuera * 0.3) * smoothstep(0.0, 14.0, afuera)
	return _relieve(x, z, afuera, h)


## Rojo: el camino (y la zona del jefe); azul: la tercera capa del nivel.
func _marcas(en_sendero: Dictionary, x: float, z: float) -> Color:
	var distancia: float = en_sendero["distancia"]
	var camino := 1.0 - smoothstep(ancho_camino * 0.5 - 0.3, ancho_camino * 0.5 + 1.2, distancia)
	camino *= 0.6 + 0.4 * _ruido.get_noise_2d(x * 3.0, z * 3.0)
	return Color(clampf(camino, 0.0, 1.0), 0.0, clampf(_marca_extra(x, z), 0.0, 1.0))


# --- El paisaje -------------------------------------------------------------


func _crear_ambiente() -> void:
	var c := cielo
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = c.get("arriba", Color(0.3, 0.5, 0.8))
	material.sky_horizon_color = c.get("horizonte", Color(0.75, 0.8, 0.85))
	material.sky_curve = c.get("curva", 0.12)
	material.ground_horizon_color = c.get("suelo_horizonte", Color(0.6, 0.55, 0.45))
	material.ground_bottom_color = c.get("suelo_abajo", Color(0.3, 0.25, 0.2))
	material.sun_angle_max = c.get("sol_tamano", 20.0)
	material.sun_curve = 0.08
	if c.has("estrellas"):
		material.sky_cover = c["estrellas"]
		material.sky_cover_modulate = Color(1.0, 1.0, 1.0, 0.6)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = Sky.new()
	ambiente.sky.sky_material = material
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	ambiente.ambient_light_energy = c.get("ambiente", 0.6)
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.tonemap_exposure = c.get("exposicion", 1.0)
	ambiente.glow_enabled = true
	ambiente.fog_enabled = true
	ambiente.fog_light_color = c.get("niebla", Color(0.8, 0.75, 0.65))
	ambiente.fog_density = c.get("densidad_niebla", 0.002)
	ambiente.fog_sky_affect = 0.0
	ambiente.volumetric_fog_density = c.get("niebla_volumetrica", 0.002)
	ambiente.volumetric_fog_albedo = c.get("niebla", Color(0.8, 0.75, 0.65))
	ambiente.volumetric_fog_anisotropy = 0.5
	ambiente.volumetric_fog_length = 60.0
	ambiente.volumetric_fog_sky_affect = 0.0
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	mundo.add_to_group("ambiente")
	add_child(mundo)
	var sol := DirectionalLight3D.new()
	sol.light_color = c.get("sol", Color(1.0, 0.95, 0.85))
	sol.light_energy = c.get("energia_sol", 1.3)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 60.0
	sol.rotation_degrees = c.get("giro_sol", Vector3(-55.0, -40.0, 0.0))
	sol.add_to_group("luna")
	add_child(sol)


func _crear_terreno() -> void:
	var columnas := int((terreno_hasta.x - terreno_desde.x) / celda) + 1
	var filas := int((terreno_hasta.y - terreno_desde.y) / celda) + 1
	var mallas := SurfaceTool.new()
	mallas.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fila in filas:
		for columna in columnas:
			var x := terreno_desde.x + columna * celda
			var z := terreno_desde.y + fila * celda
			var en_sendero := _sobre_el_sendero(x, z)
			mallas.set_color(_marcas(en_sendero, x, z))
			mallas.add_vertex(Vector3(x, _altura(en_sendero, x, z), z))
	for fila in filas - 1:
		for columna in columnas - 1:
			var a := fila * columnas + columna
			var b := a + 1
			var c := a + columnas + 1
			var d := a + columnas
			for indice in [a, b, c, a, c, d]:
				mallas.add_index(indice)
	mallas.generate_normals()
	_solido("Terreno", mallas.commit(), _suelo())


func _suelo() -> ShaderMaterial:
	if _material_suelo != null:
		return _material_suelo
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.03
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	_material_suelo = ShaderMaterial.new()
	_material_suelo.shader = load("res://shaders/suelo_nivel.gdshader")
	_material_suelo.set_shader_parameter("ruido", textura)
	for capa in ["fondo", "camino", "extra"]:
		var datos: Dictionary = suelo.get(capa, {})
		var ruta: String = datos.get("textura", "res://assets/texturas/coast_sand_01/coast_sand_01_%s_4k.jpg")
		var color := _textura(ruta, "diff")
		if color:
			_material_suelo.set_shader_parameter(capa + "_color", color)
		if capa != "extra":
			var relieve := _textura(ruta, "nor_gl")
			if relieve:
				_material_suelo.set_shader_parameter(capa + "_relieve", relieve)
		_material_suelo.set_shader_parameter("tinte_" + capa, datos.get("tinte", Color.WHITE))
		_material_suelo.set_shader_parameter("metros_" + capa, datos.get("metros", 4.0))
	_material_suelo.set_shader_parameter("tinte_fondo_2", suelo.get("fondo", {}).get("tinte_2", suelo.get("fondo", {}).get("tinte", Color.WHITE) * 0.85))
	_material_suelo.set_shader_parameter("rugosidad_fondo", suelo.get("rugosidad_fondo", 0.95))
	_material_suelo.set_shader_parameter("rugosidad_extra", suelo.get("rugosidad_extra", 0.9))
	_material_suelo.set_shader_parameter("grietas", suelo.get("grietas", 0.0))
	return _material_suelo


## Los límites del paso y de la arena: paredes que no se ven (ver Reglas.CAPA_BARRERA).
func _crear_limites() -> void:
	var cortes := []
	for i in sendero.size():
		var antes: Vector3 = sendero[maxi(i - 1, 0)]
		var despues: Vector3 = sendero[mini(i + 1, sendero.size() - 1)]
		var avance := ((despues - antes) * Vector3(1.0, 0.0, 1.0)).normalized()
		var costado := avance.cross(Vector3.UP) * (anchos[i] * 0.5 + margen_limites)
		cortes.append([sendero[i] - costado, sendero[i] + costado])
	var pared := SurfaceTool.new()
	pared.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in cortes.size() - 1:
		var izquierda: Vector3 = cortes[i][0]
		var derecha: Vector3 = cortes[i][1]
		_tramo_de_pared(pared, izquierda, cortes[i + 1][0], derecha - izquierda)
		_tramo_de_pared(pared, derecha, cortes[i + 1][1], izquierda - derecha)
	_tramo_de_pared(pared, cortes[0][0], cortes[0][1], sendero[1] - sendero[0])
	var entrada := sendero[-1] - arena
	var hacia_la_entrada := atan2(entrada.x, entrada.z)
	var hueco := asin(clampf(anchos[-1] * 0.5 / radio_arena, 0.0, 0.9))
	var pasos := 48
	for i in pasos:
		var desde := hacia_la_entrada + lerpf(hueco, TAU - hueco, float(i) / pasos)
		var hasta := hacia_la_entrada + lerpf(hueco, TAU - hueco, float(i + 1) / pasos)
		var a := _punto_de_la_arena(desde, radio_arena)
		_tramo_de_pared(pared, a, _punto_de_la_arena(hasta, radio_arena), arena - a)
	# Con margen, el final del paso queda más ancho que la boca de la zona del
	# jefe: dos tramos lo cierran contra ella.
	if margen_limites > 0.0:
		var boca_izquierda := _punto_de_la_arena(hacia_la_entrada - hueco, radio_arena)
		var boca_derecha := _punto_de_la_arena(hacia_la_entrada + hueco, radio_arena)
		var izquierda_cerca := boca_izquierda if (cortes[-1][0] as Vector3).distance_to(boca_izquierda) < (cortes[-1][0] as Vector3).distance_to(boca_derecha) else boca_derecha
		var derecha_cerca := boca_derecha if izquierda_cerca == boca_izquierda else boca_izquierda
		_tramo_de_pared(pared, cortes[-1][0], izquierda_cerca, sendero[-2] - sendero[-1])
		_tramo_de_pared(pared, cortes[-1][1], derecha_cerca, sendero[-2] - sendero[-1])
	# Solo frenan al jugador: los animales que viven del otro lado (en el monte o
	# en el agua) pueden venir a morder, y la mira y los tiros pasan.
	_solido("Limites", pared.commit(), null).collision_layer = Reglas.CAPA_BARRERA


func _punto_de_la_arena(angulo: float, radio: float) -> Vector3:
	return arena + Vector3(sin(angulo), 0.0, cos(angulo)) * radio


## La señal de la zona del jefe: un mástil con bandera (de día no hay
## antorchas, pedido de Ed del 7/12), para encontrarla de lejos.
func _crear_meta() -> void:
	_meta = Node3D.new()
	_meta.name = "Meta"
	var lugar := arena + (sendero[-1] - arena).normalized() * (radio_arena * 0.45)
	lugar.y = altura(lugar.x, lugar.z)
	_meta.position = lugar
	add_child(_meta)
	_meta.add_child(Fabrica.cilindro(0.07, 5.0, Color(0.42, 0.3, 0.18), Vector3.UP * 2.5))
	var asta := Node3D.new()
	asta.position = Vector3.UP * 4.4
	_meta.add_child(asta)
	asta.add_child(Fabrica.caja(Vector3(0.03, 0.9, 1.4), Color(0.75, 0.12, 0.08), Vector3(0.0, 0.0, 0.72)))
	var tween := asta.create_tween().set_loops()
	tween.tween_property(asta, "rotation:y", 0.25, 1.1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(asta, "rotation:y", -0.15, 1.3).set_trans(Tween.TRANS_SINE)


## En la pelea el mástil se esconde en el piso: quedaba entre la cámara y el
## jugador, justo por donde se entra y por donde carga el jefe, y lo tapaba.
## Vuelve a salir si el jefe se duerme (para encontrar la arena de nuevo).
func _bajar_meta(bajar: bool) -> void:
	if not is_instance_valid(_meta):
		return
	var alto := altura(_meta.position.x, _meta.position.z)
	var tween := _meta.create_tween()
	tween.tween_property(_meta, "position:y", alto - 5.5 if bajar else alto, 0.8).set_trans(Tween.TRANS_SINE)


# --- El jefe, el tesoro y la salida -----------------------------------------


func _crear_jefe() -> void:
	_jefe = Jefe.new()
	_jefe.name = "Jefe"
	_jefe.especie = especie_jefe
	_jefe.objetivo = _jugador
	_jefe.centro_zona = arena
	_jefe.radio_zona = radio_arena
	add_child(_jefe)
	var lugar := lugar_jefe
	lugar.y = altura(lugar.x, lugar.z) + 0.1
	_jefe.global_position = lugar
	_jefe.rotation.y = Fabrica.angulo_hacia(sendero[-1] - lugar)
	_jefe.desperto.connect(_al_despertar_jefe)
	_jefe.se_durmio.connect(_al_dormirse_jefe)
	_jefe.vida_cambiada.connect(_hud.actualizar_gorila)
	_jefe.murio.connect(_al_vencer_jefe)


func _al_despertar_jefe() -> void:
	_pelea = true
	if not _punto_de_control:
		_punto_de_control = true
		Partida.punto_de_control(nombre_nivel, _jugador.puntos, _jugador.corazones, _jugador.balas)
	if ResourceLoader.load_threaded_get_status(Cofre.MODELO) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(Cofre.MODELO)
	_hud.mostrar_gorila(true, nombre_jefe)
	_hud.actualizar_gorila(_jefe.vida, _jefe.vida_max)
	_hud.apuntar_a(_jefe)
	_hud.mostrar_aviso(aviso_jefe, 5.0)
	_bajar_meta(true)


func _al_dormirse_jefe() -> void:
	_pelea = false
	_hud.mostrar_gorila(false)
	_hud.apuntar_a(_meta)
	_bajar_meta(false)


func _al_vencer_jefe(_enemigo: Enemigo) -> void:
	_pelea = false
	var puntos: int = Reglas.PUNTOS.get(especie_jefe, 100)
	_jugador.sumar_puntos(puntos)
	_hud.mostrar_puntos_ganados(puntos)
	_hud.mostrar_gorila(false)
	_hud.mostrar_aviso(aviso_vencido, 5.0)
	var cofre := Cofre.new()
	cofre.name = "Cofre"
	cofre.abierto.connect(_al_abrir_cofre)
	add_child(cofre)
	cofre.global_position = _lugar_del_cofre()
	cofre.look_at(sendero[-1], Vector3.UP, true)
	_meta.queue_free()
	_hud.apuntar_a(cofre)


## En el medio de la zona del jefe, lejos de donde está parado el jugador.
func _lugar_del_cofre() -> Vector3:
	var lugar := arena
	for intento in 12:
		if _lugar_libre(lugar, 1.5) and (_jugador.global_position - lugar).length() > 1.5:
			break
		lugar = arena + Vector3(cos(intento * 1.7), 0.0, sin(intento * 1.7)) * (2.5 + intento * 0.5)
	lugar.y = altura(lugar.x, lugar.z)
	return lugar


func _al_abrir_cofre() -> void:
	_vehiculo.arrancar()
	_hud.apuntar_a(_vehiculo)
	_hud.mostrar_aviso(aviso_cofre, 5.0)


func _crear_vehiculo() -> void:
	_vehiculo = VehiculoSalida.new()
	_vehiculo.name = "Vehiculo"
	_vehiculo.nombre = vehiculo
	if not is_nan(lugar_subida_vehiculo.x):
		var subida := lugar_subida_vehiculo
		subida.y = altura(subida.x, subida.z)
		_vehiculo.lugar_subida = subida
	add_child(_vehiculo)
	var lugar := lugar_vehiculo
	lugar.y = altura(lugar.x, lugar.z) if is_nan(altura_vehiculo) else altura_vehiculo
	_vehiculo.global_position = lugar
	_vehiculo.rotation.y = Fabrica.angulo_hacia((lugar - arena) * Vector3(1, 0, 1)) if is_nan(giro_vehiculo) else giro_vehiculo
	_vehiculo.ruta = ruta_vehiculo
	_vehiculo.abordado.connect(_victoria, CONNECT_DEFERRED)
	_vehiculo.falta_oro.connect(_hud.mostrar_aviso.bind(aviso_falta_oro, 3.0))
	_obstaculos.append(Vector4(lugar.x, lugar.z, 3.0, 0.0))


# --- Animales ---------------------------------------------------------------


func _crear_animales() -> void:
	Animal.a_la_vez = Ajustes.numero("atacan_a_la_vez") + atacan_de_mas
	for grupo: Array in animales:
		var especie: String = grupo[0]
		var centro := _al_costado(grupo[1], grupo[2], grupo[3])
		var cuantos: int = grupo[4] if grupo.size() > 4 else 1
		var radio: float = grupo[5] if grupo.size() > 5 else 3.0
		var giro := _azar.randf() * TAU
		for i in cuantos:
			var lugar := centro
			if cuantos > 1:
				var angulo := giro + TAU * i / float(cuantos)
				lugar += Vector3(sin(angulo), 0.0, cos(angulo)) * radio
			var animal := _animal(especie, lugar, Fabrica.angulo_hacia(sendero[grupo[1]] - lugar))
			_al_crear_animal(animal, grupo)
			_poner_donde_pisa(animal)
	for ave: Array in aves:
		var tramo: int = ave[1]
		var bicho := Aguila.new()
		bicho.especie = ave[0]
		bicho.casa = sendero[tramo].lerp(sendero[tramo + 1], ave[2])
		bicho.casa.y = altura(bicho.casa.x, bicho.casa.z)
		bicho.altura_de_vuelo = ave[3]
		bicho.objetivo = _jugador
		bicho.murio.connect(_al_vencer_animal)
		add_child(bicho)


## Los del agua no salen del agua (las pirañas mordían desde el barro seco del
## sendero desde que la pared invisible solo frena al jugador).
func _poner_donde_pisa(animal: Animal) -> void:
	if animal.en_el_agua:
		animal.puede_pisar = func(x: float, z: float) -> bool: return altura(x, z) < _agua_en(x, z) - 0.15


## Para que el nivel acomode un animal recién puesto (casa, correa, agua).
func _al_crear_animal(_animal_nuevo: Animal, _datos: Array) -> void:
	pass


## Un punto a "metros" del medio del sendero (negativo: a la izquierda).
func _al_costado(tramo: int, parte: float, metros: float) -> Vector3:
	var punto := sendero[tramo].lerp(sendero[tramo + 1], parte)
	var adelante := (sendero[tramo + 1] - sendero[tramo]) * Vector3(1, 0, 1)
	return punto + adelante.normalized().cross(Vector3.UP) * metros


func _animal(especie: String, lugar: Vector3, giro: float) -> Animal:
	var animal := Animal.new()
	animal.especie = especie
	animal.objetivo = _jugador
	animal.murio.connect(_al_vencer_animal)
	animal.agua = _agua_en
	add_child(animal)
	lugar.y = altura(lugar.x, lugar.z) + 0.1
	animal.global_position = lugar
	animal.rotation.y = giro
	return animal


# --- Objetos ----------------------------------------------------------------


func _crear_objetos() -> void:
	var balas := Dificultad.objetos(pilas_de_balas.size() * balas_por_pila)
	for i in pilas_de_balas.size():
		var base := _lugar_de_objeto(pilas_de_balas[i], 1.0 if i % 2 == 0 else -1.0)
		var en_esta := Dificultad.por_pila(balas, pilas_de_balas.size(), i)
		for j in en_esta:
			var corrida := Vector3(cos(TAU * j / en_esta), 0.0, sin(TAU * j / en_esta)) * 0.45
			_objeto(Recolectable.Tipo.BALA, base + corrida, "balas_nivel")
	var cuantos := mini(Dificultad.objetos(maxi(Ajustes.numero("corazones_camino") - 1, 0)), lugares_de_corazones.size())
	for i in cuantos:
		var lugar: Array = lugares_de_corazones[int((i + 0.5) / cuantos * lugares_de_corazones.size())]
		_objeto(Recolectable.Tipo.CORAZON, _lugar_de_objeto(lugar, -1.0 if i % 2 == 0 else 1.0), "corazones_nivel")


func _lugar_de_objeto(lugar: Array, lado: float) -> Vector3:
	var tramo: int = lugar[0]
	var punto := sendero[tramo].lerp(sendero[tramo + 1], lugar[1])
	var adelante := (sendero[tramo + 1] - sendero[tramo]) * Vector3(1, 0, 1)
	punto += adelante.normalized().cross(Vector3.UP) * lado * COSTADO_OBJETOS
	return punto


func _objeto(tipo: Recolectable.Tipo, lugar: Vector3, grupo: String) -> Recolectable:
	var objeto := Recolectable.new()
	objeto.tipo = tipo
	objeto.add_to_group(grupo)
	add_child(objeto)
	lugar.y = altura(lugar.x, lugar.z)
	objeto.global_position = lugar
	return objeto


func _reponer_objetos_de_la_arena(delta: float) -> void:
	_espera_balas -= delta
	_espera_corazon -= delta
	if _espera_balas <= 0.0:
		_espera_balas = espera_reponer_balas
		if get_tree().get_nodes_in_group("balas_arena").size() < balas_arena_minimo:
			for i in balas_por_reposicion:
				_objeto_en_la_arena(Recolectable.Tipo.BALA)
	if _espera_corazon <= 0.0:
		_espera_corazon = espera_reponer_corazon
		if get_tree().get_nodes_in_group("corazones_arena").is_empty():
			_objeto_en_la_arena(Recolectable.Tipo.CORAZON)


func _objeto_en_la_arena(tipo: Recolectable.Tipo) -> void:
	var lugar := arena
	for intento in 20:
		var angulo := _azar_arena.randf() * TAU
		lugar = arena + Vector3(cos(angulo), 0.0, sin(angulo)) * _azar_arena.randf_range(4.0, radio_arena - 3.0)
		# Nunca bajo el agua (en el Amazonas caían en el borde del claro, hondo).
		if _lugar_libre(lugar, 1.0) and lugar.distance_to(lugar_vehiculo) > 5.0 and altura(lugar.x, lugar.z) > _agua_en(lugar.x, lugar.z) + 0.1:
			break
	var es_bala := tipo == Recolectable.Tipo.BALA
	_objeto(tipo, lugar, "balas_arena" if es_bala else "corazones_arena")


func _lugar_libre(lugar: Vector3, margen: float) -> bool:
	for obstaculo in _obstaculos:
		if Vector2(lugar.x - obstaculo.x, lugar.z - obstaculo.y).length() < obstaculo.z + margen:
			return false
	return true


# --- Ayudas para el paisaje de cada nivel -----------------------------------


## Una malla de un archivo (la primera MeshInstance3D), o null si no está.
func _malla_de(ruta: String) -> Mesh:
	if _cargados.has(ruta):
		return _cargados[ruta]
	var malla: Mesh = null
	if ResourceLoader.exists(ruta):
		var escena: Node = (load(ruta) as PackedScene).instantiate()
		var instancias := escena.find_children("*", "MeshInstance3D", true, false)
		if not instancias.is_empty():
			malla = (instancias[0] as MeshInstance3D).mesh
		escena.free()
	_cargados[ruta] = malla
	return malla


## Una textura de Poly Haven o de ambientCG: "ruta" con %s donde va el tipo
## ("diff", "nor_gl", "rough"); prueba los nombres que usa cada sitio y las
## dos resoluciones. Null si no está.
func _textura(ruta: String, tipo: String) -> Texture2D:
	var otros := {"diff": ["diff", "diffuse", "Color"], "nor_gl": ["nor_gl", "NormalGL"], "rough": ["rough", "Roughness"]}
	for nombre: String in otros[tipo]:
		for res in ["", "2k", "4k"]:
			var probar := ruta % nombre
			if res != "":
				probar = probar.replace("_2k.", "_%s." % res).replace("_4k.", "_%s." % res)
			if ResourceLoader.exists(probar):
				return load(probar)
	# ambientCG: Carpeta/Nombre_2K-JPG_Color.jpg
	var carpeta := ruta.get_base_dir()
	for archivo in ResourceLoader.list_directory(carpeta):
		for nombre: String in otros[tipo]:
			if archivo.ends_with("_%s.jpg" % nombre):
				return load(carpeta + "/" + archivo)
	return null


func _material_textura(carpeta: String, metros: float, tinte := Color.WHITE, _resolucion := "2k") -> StandardMaterial3D:
	var clave := "%s_%s_%s" % [carpeta, metros, tinte]
	if _cargados.has(clave):
		return _cargados[clave]
	var ruta := "res://assets/texturas/%s/%s_%%s_2k.jpg" % [carpeta, carpeta]
	var material := StandardMaterial3D.new()
	var color := _textura(ruta, "diff")
	if color:
		material.albedo_texture = color
		var relieve := _textura(ruta, "nor_gl")
		if relieve:
			material.normal_enabled = true
			material.normal_texture = relieve
		var rugosidad := _textura(ruta, "rough")
		if rugosidad:
			material.roughness_texture = rugosidad
	material.albedo_color = tinte
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE / metros
	_cargados[clave] = material
	return material


## Una roca sólida del tamaño pedido (ancho, alto, fondo), centrada en "lugar":
## una esfera deformada por ruido.
func _roca(lugar: Vector3, tamano: Vector3, material: Material, nombre := "") -> StaticBody3D:
	var malla := _malla_de_roca(_azar.randi() % 6)
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	if nombre != "":
		cuerpo.name = nombre
	var instancia := MeshInstance3D.new()
	instancia.mesh = malla
	instancia.material_override = material
	var base := Basis(Vector3.UP, _azar.randf() * TAU).scaled(tamano)
	instancia.basis = base
	cuerpo.add_child(instancia)
	var forma := CollisionShape3D.new()
	var convexa := ConvexPolygonShape3D.new()
	var puntos := PackedVector3Array()
	for p in (_cargados["forma_roca_%d" % (_cargados["ultima_roca"])] as PackedVector3Array):
		puntos.append(base * p)
	convexa.points = puntos
	forma.shape = convexa
	cuerpo.add_child(forma)
	add_child(cuerpo)
	cuerpo.global_position = lugar
	_obstaculos.append(Vector4(lugar.x, lugar.z, maxf(tamano.x, tamano.z) * 0.5, 0.0))
	return cuerpo


## Una de seis rocas de 1 m, deformadas por ruido (y los puntos de su forma).
func _malla_de_roca(cual: int) -> ArrayMesh:
	_cargados["ultima_roca"] = cual
	var clave := "malla_roca_%d" % cual
	if _cargados.has(clave):
		return _cargados[clave]
	var ruido := FastNoiseLite.new()
	ruido.seed = 700 + cual
	ruido.frequency = 1.4
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 16
	esfera.rings = 10
	var arrays := esfera.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var forma := PackedVector3Array()
	for i in vertices.size():
		var v := vertices[i]
		var empuje := 1.0 + ruido.get_noise_3dv(v * 2.0) * 0.35
		# Más planas abajo: se apoyan.
		if v.y < -0.2:
			v.y = lerpf(v.y, -0.2, 0.5)
		vertices[i] = v * empuje
		if i % 3 == 0:
			forma.append(vertices[i])
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var mallas := SurfaceTool.new()
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mallas.create_from(malla, 0)
	mallas.generate_normals()
	mallas.generate_tangents()
	malla = mallas.commit()
	_cargados[clave] = malla
	_cargados["forma_roca_%d" % cual] = forma
	return malla


## Siembra una malla en los lugares dados, en celdas de 40 m que se recortan
## de lejos (como en la sabana).
func _sembrar(malla: Mesh, lugares: Array[Transform3D], nombre: String, sombras: bool, distancia: float) -> void:
	var celdas := {}
	for lugar in lugares:
		var c := Vector2i(floori(lugar.origin.x / 40.0), floori(lugar.origin.z / 40.0))
		if not celdas.has(c):
			celdas[c] = []
		celdas[c].append(lugar)
	for c: Vector2i in celdas:
		var centro := Vector3((c.x + 0.5) * 40.0, 0.0, (c.y + 0.5) * 40.0)
		var en_celda: Array = celdas[c]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = malla
		multi.instance_count = en_celda.size()
		for k in en_celda.size():
			var lugar: Transform3D = en_celda[k]
			lugar.origin -= centro
			multi.set_instance_transform(k, lugar)
		var instancia := MultiMeshInstance3D.new()
		instancia.name = "%s_%d_%d" % [nombre, c.x, c.y]
		instancia.multimesh = multi
		instancia.position = centro
		if not sombras:
			instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if distancia > 0.0:
			instancia.visibility_range_end = distancia
		add_child(instancia)


## Lugares al azar fuera del paso (entre "cerca" y "lejos" metros), con su
## giro y escala.
func _lugares_afuera(cuantos: int, cerca: float, lejos: float, escala: Vector2, azar: RandomNumberGenerator, hundir := 0.1) -> Array[Transform3D]:
	var lugares: Array[Transform3D] = []
	var intentos := 0
	while lugares.size() < cuantos and intentos < cuantos * 25:
		intentos += 1
		var desde := terreno_desde if is_nan(plantas_desde.x) else plantas_desde
		var hasta := terreno_hasta if is_nan(plantas_hasta.x) else plantas_hasta
		var x := azar.randf_range(desde.x + 3.0, hasta.x - 3.0)
		var z := azar.randf_range(desde.y + 3.0, hasta.y - 3.0)
		var afuera := _fuera_del_recorrido(x, z)
		if afuera < cerca or afuera > lejos or not _se_puede_sembrar(x, z):
			continue
		var e := azar.randf_range(escala.x, escala.y)
		lugares.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3.ONE * e), Vector3(x, altura(x, z) - hundir, z)))
	return lugares


## Un muelle de tablas sobre pilotes, de "desde" a "hasta" (a la altura de las
## tablas). Solo se ve: la pared de la arena no deja caminar por él.
func _muelle(desde: Vector3, hasta: Vector3, corteza: Material) -> void:
	var tablas := _material_textura("weathered_planks", 1.4, Color(0.75, 0.68, 0.6))
	var largo := (hasta - desde).length()
	var giro := Fabrica.angulo_hacia(hasta - desde)
	var piso := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(2.4, 0.16, largo)
	piso.mesh = caja
	piso.material_override = tablas
	piso.position = (desde + hasta) * 0.5
	piso.rotation.y = giro
	add_child(piso)
	var costado := (hasta - desde).normalized().cross(Vector3.UP) * 1.1
	var pilotes := int(largo / 2.5) + 1
	for i in pilotes:
		var punto := desde.lerp(hasta, float(i) / maxf(pilotes - 1, 1))
		for lado in [-1.0, 1.0]:
			var pilote := Fabrica.cilindro(0.12, 3.0, Color(0.3, 0.24, 0.18), punto + costado * lado + Vector3.DOWN * 1.2)
			if corteza:
				pilote.material_override = corteza
			add_child(pilote)


## Si en (x, z) puede ir una planta o una piedra (no adentro del agua).
func _se_puede_sembrar(_x: float, _z: float) -> bool:
	return true


## Una estaca de madera (marca el camino de día, en lugar de antorchas).
func _estaca(lugar: Vector3, alto := 1.1) -> void:
	lugar.y = altura(lugar.x, lugar.z)
	var estaca := Fabrica.cilindro(0.05, alto, Color(0.45, 0.32, 0.2), lugar + Vector3.UP * alto * 0.5)
	estaca.rotation.z = _azar.randf_range(-0.1, 0.1)
	add_child(estaca)
	var cinta := Fabrica.caja(Vector3(0.11, 0.08, 0.11), Color(0.85, 0.25, 0.12), lugar + Vector3.UP * (alto - 0.1))
	add_child(cinta)


## Un mojón: tres piedras apiladas.
func _mojon(lugar: Vector3, material: Material) -> void:
	lugar.y = altura(lugar.x, lugar.z)
	var alto := 0.0
	for i in 3:
		var r := 0.32 - i * 0.07
		var piedra := MeshInstance3D.new()
		piedra.mesh = _malla_de_roca(i)
		piedra.material_override = material
		piedra.scale = Vector3(r * 2.0, r * 1.3, r * 1.8)
		piedra.position = lugar + Vector3.UP * (alto + r * 0.6)
		alto += r * 1.15
		add_child(piedra)


# --- Geometría --------------------------------------------------------------


func _tramo_de_pared(mallas: SurfaceTool, desde: Vector3, hasta: Vector3, adentro: Vector3) -> void:
	var abajo := Vector3.DOWN * PROFUNDIDAD_PARED
	var arriba := Vector3.UP * ALTO_PARED
	var y_desde := Vector3.UP * altura(desde.x, desde.z)
	var y_hasta := Vector3.UP * altura(hasta.x, hasta.z)
	_cuadro(mallas, desde + abajo + y_desde, hasta + abajo + y_hasta, hasta + arriba + y_hasta, desde + arriba + y_desde, adentro)


func _cuadro(mallas: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, frente: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var esquinas := [a, b, c, d]
	if normal.dot(frente) < 0.0:
		normal = -normal
		esquinas = [a, d, c, b]
	for indice in [0, 1, 2, 0, 2, 3]:
		mallas.set_normal(normal)
		mallas.add_vertex(esquinas[indice])


func _solido(nombre: String, malla: Mesh, material: Material) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	if material != null:
		var instancia := MeshInstance3D.new()
		instancia.mesh = malla
		instancia.material_override = material
		cuerpo.add_child(instancia)
	var forma := malla.create_trimesh_shape()
	forma.backface_collision = true
	var colision := CollisionShape3D.new()
	colision.shape = forma
	cuerpo.add_child(colision)
	add_child(cuerpo)
	return cuerpo
