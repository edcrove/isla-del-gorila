class_name ModeloHumano
extends Node3D
## Nena o varón: Valentina o Nicolás realistas (MakeHuman) con las animaciones
## de la "Universal Animation Library" de Quaternius, adaptadas a su esqueleto.
## Las piernas siguen el movimiento; los brazos disparan o dan machetazos encima
## (un "one-shot" que solo mueve el torso, los brazos y la cabeza).

const CARPETA := "res://assets/modelos/personajes_realistas/"
## Las animaciones de Quaternius, adaptadas al esqueleto humanoide de Godot
## (mapa_huesos_quaternius.tres): sirven para cualquier personaje importado con
## un mapa de huesos (los dos usan mapa_huesos_mpfb.tres y "Fix Silhouette").
const ANIMACIONES := CARPETA + "animaciones_humanoide.glb"
## Nicolás y Valentina realistas, armados con MPFB en Blender
## (tools/blender_mpfb.py) como en arte-concepto/referencia-personajes.png.
## (Los dos protagonistas son modelos generados con Tripo; para volver a los
## de MPFB, poner "valentina.gltf" en "nena" o "nicolas.gltf" en "varon": lo
## demás se acomoda solo.)
## Con "_abrigo", los mismos con ropa de montaña, y con "_safari", con ropa de
## safari (nivel 3): los pide crear() con esa ropa. Lo mismo "_desierto",
## "_bosque", "_artico", "_volcan" y "_amazonas" (niveles 4 a 8).
const MODELOS := {
	"nena": "protagonista_tripo.glb",
	"varon": "protagonista_varon_tripo.glb",
	"nena_abrigo": "protagonista_tripo_abrigo.glb",
	"varon_abrigo": "protagonista_varon_tripo_abrigo.glb",
	"nena_safari": "protagonista_tripo_safari.glb",
	"varon_safari": "protagonista_varon_tripo_safari.glb",
	"nena_desierto": "protagonista_tripo_desierto.glb",
	"varon_desierto": "protagonista_varon_tripo_desierto.glb",
	"nena_bosque": "protagonista_tripo_bosque.glb",
	"varon_bosque": "protagonista_varon_tripo_bosque.glb",
	"nena_artico": "protagonista_tripo_artico.glb",
	"varon_artico": "protagonista_varon_tripo_artico.glb",
	"nena_volcan": "protagonista_tripo_volcan.glb",
	"varon_volcan": "protagonista_varon_tripo_volcan.glb",
	"nena_amazonas": "protagonista_tripo_amazonas.glb",
	"varon_amazonas": "protagonista_varon_tripo_amazonas.glb",
}
## Modelos que no vienen de MPFB: los arma una clase heredada de esta.
const CLASES := {
	"protagonista_tripo.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_abrigo.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_abrigo.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_safari.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_safari.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_desierto.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_desierto.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_bosque.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_bosque.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_artico.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_artico.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_volcan.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_volcan.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_tripo_amazonas.glb": "res://scripts/modelo_tripo.gd",
	"protagonista_varon_tripo_amazonas.glb": "res://scripts/modelo_tripo.gd",
}
## Color de ojos de cada uno, como en la referencia (tools/ojos.gd).
## (Fase 9: los de Valentina eran marrones; en el recuadro ROSTRO son gris azulado.)
## (Valentina, caras en 6 vistas: con ojos_grises.png, en el juego el iris se veía
## celeste y saturado; el suyo es más oscuro, gris azulado, como el recuadro ROSTRO.)
const OJOS := {"nena": "ojos_valentina.png", "varon": "ojos_grises.png"}
## Relieve del tejido o del cuero (del pack de texturas de la isla) encima de
## cada prenda, con la segunda UV que les pone tools/blender_mpfb.py a escala
## real: parte del nombre de la malla -> textura.
## "escala" achica la trama (la sarga del pantalón, a la escala de la UV,
## parecía corderoy).
const DETALLE := {
	# (Con 1.0 la musculosa parecía de toalla; en la referencia es jersey liso.)
	"tank": {"textura": "musculosa_bordo", "escala": 2.5},
	"shirt": {"textura": "camisa_oliva", "escala": 2.0},
	"pants": {"textura": "cargo_sarga", "escala": 4.0},
	"boots": {"textura": "cuero_botas", "escala": 1.0},
	"gloves": {"textura": "cuero_guantes", "escala": 1.0},
}
## Movimientos de las piernas y la animación de cada uno.
const MOVIMIENTOS := {
	"quieto": "Idle",
	"escopeta": "Pistol_Idle",
	"machete": "Sword_Idle",
	"trotar": "Jog_Fwd",
	"correr": "Sprint",
	"agachado": "Crouch_Idle",
	"agachado_mov": "Crouch_Fwd",
	"muerto": "Death01",
	# La biblioteca no trae una de trepar: se arma por código para cada
	# esqueleto (ver AnimacionTrepar y _armar_animaciones).
	"trepar": "Trepar",
	# Saltar: se agacha (la bajada de Jump_Land, recortada: ver
	# _armar_animaciones), se impulsa, vuela y cae doblando las rodillas.
	"salto_prepara": "SaltoPrepara",
	"salto": "Jump_Start",
	"en_el_aire": "Jump",
	"aterriza": "SaltoAterriza",
}
## Movimientos que se juegan una vez y quedan en el último cuadro.
const MOVIMIENTOS_SIN_VUELTA := ["muerto", "salto_prepara", "salto", "aterriza"]
## Cuánto tarda en mezclarse un movimiento con el siguiente (segundos).
const MEZCLA := 0.2
const MEZCLA_SALTO := 0.08
## Movimientos en los que los hombros se bambolean de más (ver GiroTorso).
const MOVIMIENTOS_CON_VAIVEN := ["trotar", "correr", "agachado_mov"]
## Cuánto de ese bamboleo se cancela: queda en unos ±15° al trotar.
const CALMA_HOMBROS := 0.7
## Huesos de las piernas (nombres humanoides de Godot): no los mueve el ataque.
const HUESOS_PIERNAS := [
	"Root", "Hips", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToes",
	"RightUpperLeg", "RightLowerLeg", "RightFoot", "RightToes",
]
## Cómo se agarran las armas respecto de la mano derecha: el caño de la
## escopeta sigue al antebrazo (bajado 14°, así queda derecho al apuntar) y la
## hoja del machete sale del lado del pulgar. "agarre" es el punto del archivo
## original que va en "posicion" (la empuñadura). La escopeta de dos caños se
## arma en tools/blender_utileria.py, en metros y con el origen en la empuñadura.
const ARMAS := {
	"escopeta":
	{
		"archivo": "res://assets/modelos/armas/escopeta_dos_canos.gltf",
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.03, 0.008, 0.017),
		"escala_textura": 0.3,
	},
	"machete":
	{
		"archivo": "res://assets/modelos/armas/machete.glb",
		"escala": Vector3.ONE * 1.15,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
		"escala_textura": 5.0,
	},
	# El pico de nieve de la montaña (lo reemplaza al machete ahí): armado por
	# código en los ejes del machete (ver Pico), se toma igual.
	"pico":
	{
		"crear": preload("res://scripts/pico.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
	# La panga de la sabana (ver Panga), igual que el pico.
	"panga":
	{
		"crear": preload("res://scripts/panga.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
	# Las de los niveles 4 a 8 (ver ArmaDeFilo), igual que la panga.
	"cimitarra":
	{
		"crear": preload("res://scripts/cimitarra.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
	"hacha":
	{
		"crear": preload("res://scripts/hacha.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
	"arpon":
	{
		"crear": preload("res://scripts/arpon.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
	"parang":
	{
		"crear": preload("res://scripts/parang.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
	"lanza":
	{
		"crear": preload("res://scripts/lanza.gd"),
		"escala": Vector3.ONE,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
}
## Las armas vienen con colores planos (low poly): las partes de metal llevan
## el metal gastado del pack de texturas y las de madera, madera lustrada.
const METAL_ARMAS := ["Black", "Barrel", "Body", "DarkGray", "Bolts", "Trigger", "Grey_Dark", "Flat_White"]
const MADERA_ARMAS := ["Grip", "Handle", "Rosewood"]
## Capa de render del personaje (además de la normal): las luces de
## luces_de_juego() alumbran solo a él.
const CAPA_VISUAL := 2
## Rugosidad mínima y brillo de borde (pelusa) por tejido, buscado en el nombre
## de la malla o del material; "tela" es el resto.
const TELAS := {
	"lona": {"rugosidad": 0.95, "rim": 0.12},
	"cordon": {"rugosidad": 0.9, "rim": 0.0},
	"tank": {"rugosidad": 0.85, "rim": 0.45},
	"musculosa": {"rugosidad": 0.85, "rim": 0.45},
	"shirt": {"rugosidad": 0.88, "rim": 0.3},
	"camisa": {"rugosidad": 0.88, "rim": 0.3},
	"pants": {"rugosidad": 0.9, "rim": 0.25},
	"sarga": {"rugosidad": 0.9, "rim": 0.25},
	"tela": {"rugosidad": 0.85, "rim": 0.35},
}

var esqueleto: Skeleton3D
var armas := {}
var _quien := ""
## Escopeta a dos manos: solo con ella a la vista.
var _dos_manos: DosManos
## Manos y pies en la roca al trepar (la maneja el Jugador).
var escalada: EscaladaIK
var _arbol: AnimationTree
var _raiz: AnimationNodeBlendTree
var _movimiento := ""
var _giro_torso: GiroTorso
var _brazos: BrazosAlCostado


## El personaje armado, con la clase que le toca a su modelo. "ropa" pide otra
## versión del mismo personaje ("abrigo", en la montaña); si no la hay, queda
## la de siempre.
static func crear(quien: String, ropa := "") -> ModeloHumano:
	# (Si el modelo de esa ropa todavía no está, el de siempre.)
	if ropa != "" and MODELOS.has(quien + "_" + ropa) and ResourceLoader.exists(CARPETA + MODELOS[quien + "_" + ropa]):
		quien += "_" + ropa
	var modelo: ModeloHumano
	if CLASES.has(MODELOS[quien]):
		modelo = (load(CLASES[MODELOS[quien]]) as GDScript).new()
	else:
		modelo = ModeloHumano.new()
	modelo.armar(quien)
	return modelo


func armar(quien: String) -> void:
	_quien = quien
	var cuerpo: Node3D = load(CARPETA + MODELOS[quien]).instantiate()
	# Los modelos miran hacia +Z; en el juego "adelante" es -Z.
	cuerpo.rotation.y = PI
	add_child(cuerpo)
	esqueleto = cuerpo.find_child("GeneralSkeleton", true, false)
	_mejorar_materiales()
	_armar_armas()
	_armar_animaciones(cuerpo)
	_giro_torso = GiroTorso.new()
	esqueleto.add_child(_giro_torso)
	_brazos = BrazosAlCostado.new()
	esqueleto.add_child(_brazos)
	_brazos.cuanto = 1.0 if _movimiento == "quieto" else 0.0
	_armar_dos_manos()
	escalada = EscaladaIK.new()
	escalada.active = false
	esqueleto.add_child(escalada)
	for visible: VisualInstance3D in find_children("*", "VisualInstance3D", true, false):
		visible.layers |= CAPA_VISUAL


## Carga y dibuja una vez a los dos personajes fuera de pantalla, como en la
## selección, mientras se ve `donde` (el menú). Así la selección aparece sin
## esperar: las mallas y texturas ya están en memoria y la placa de video ya
## compiló los materiales (el primer dibujo costaba hasta 0,6 s).
static func precalentar(donde: Node) -> void:
	# Sin pantalla (las pruebas) no se dibuja nada: no hay nada que calentar.
	if Partida.personajes_precalentados or DisplayServer.get_name() == "headless":
		return
	Partida.personajes_precalentados = true
	var rutas: Array[String] = [ANIMACIONES]
	# Los de la selección; los de abrigo se cargan al llegar a la montaña.
	for quien: String in ["nena", "varon"]:
		rutas.append(CARPETA + MODELOS[quien])
	# Leer los archivos en otro hilo: el menú sigue respondiendo.
	for ruta in rutas:
		ResourceLoader.load_threaded_request(ruta)
	for ruta in rutas:
		while ResourceLoader.load_threaded_get_status(ruta) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await donde.get_tree().process_frame
			if not is_instance_valid(donde) or not donde.is_inside_tree():
				return
		ResourceLoader.load_threaded_get(ruta)
	# Un SubViewport igual al de la selección (transparente, MSAA 4x), chiquito
	# y sin textura en pantalla: dibuja pero no se ve.
	var vista := SubViewport.new()
	vista.own_world_3d = true
	vista.transparent_bg = true
	vista.msaa_3d = Viewport.MSAA_4X
	vista.size = Vector2i(64, 96)
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	donde.add_child(vista)
	luces_de_estudio(vista)
	var camara := Camera3D.new()
	camara.fov = 30.0
	vista.add_child(camara)
	camara.look_at_from_position(Vector3(0.0, 1.1, -4.2), Vector3(0.0, 0.9, 0.0))
	for quien: String in ["nena", "varon"]:
		var modelo := crear(quien)
		vista.add_child(modelo)
		Partida.reserva_personajes.append(modelo)
	for i in 2:
		await RenderingServer.frame_post_draw
	if not is_instance_valid(vista):
		return
	# Los modelos quedan guardados (fuera del árbol) hasta soltar_reserva().
	for modelo in Partida.reserva_personajes:
		vista.remove_child(modelo)
	vista.queue_free()


## La selección ya armó sus personajes: los de reserva no hacen falta.
static func soltar_reserva() -> void:
	for modelo in Partida.reserva_personajes:
		if is_instance_valid(modelo):
			modelo.free()
	Partida.reserva_personajes.clear()


## Luces para mostrar al personaje solo (la pantalla de selección), mirando
## hacia -Z: una principal cálida con sombras suaves, un relleno frío del otro
## lado y un contraluz que recorta la silueta; el cielo da el ambiente y los
## reflejos (el fondo queda transparente).
static func luces_de_estudio(donde: Node) -> void:
	var principal := DirectionalLight3D.new()
	principal.light_color = Color(1.0, 0.93, 0.84)
	principal.light_energy = 1.6
	principal.shadow_enabled = true
	principal.shadow_blur = 1.5
	principal.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	principal.directional_shadow_max_distance = 8.0
	donde.add_child(principal)
	principal.look_at_from_position(Vector3(-2.0, 3.0, -3.0), Vector3(0.0, 1.0, 0.0))
	var relleno := DirectionalLight3D.new()
	relleno.light_color = Color(0.75, 0.85, 1.0)
	relleno.light_energy = 0.35
	donde.add_child(relleno)
	relleno.look_at_from_position(Vector3(3.0, 1.5, -2.0), Vector3(0.0, 1.0, 0.0))
	var contraluz := DirectionalLight3D.new()
	contraluz.light_color = Color(1.0, 0.95, 0.85)
	contraluz.light_energy = 1.4
	# Con sombras: sin ellas atravesaba la cabeza y encendía desde atrás el costado
	# de la nariz y el labio de abajo (una raya blanca del lagrimal a la fosa nasal).
	contraluz.shadow_enabled = true
	contraluz.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	contraluz.directional_shadow_max_distance = 8.0
	donde.add_child(contraluz)
	contraluz.look_at_from_position(Vector3(1.5, 2.5, 3.0), Vector3(0.0, 1.0, 0.0))

	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.45, 0.55, 0.65)
	cielo.sky_horizon_color = Color(0.6, 0.62, 0.55)
	# Piso claro de estudio: con el piso oscuro, lo que mira hacia abajo (el
	# fondo de la mochila, los dobladillos) salía negro del todo.
	cielo.ground_bottom_color = Color(0.32, 0.31, 0.28)
	cielo.ground_horizon_color = Color(0.45, 0.45, 0.4)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.sky = Sky.new()
	ambiente.sky.sky_material = cielo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	ambiente.ambient_light_energy = 0.55
	ambiente.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	ambiente.tonemap_mode = Environment.TONE_MAPPER_AGX
	# Blanco de AgX en 6: las docs lo recomiendan para luz fotorrealista.
	ambiente.tonemap_agx_white = 6.0
	ambiente.ssao_enabled = true
	ambiente.ssao_radius = 0.4
	ambiente.ssao_intensity = 1.5
	# Que la oclusión se note también bajo luz directa (comisuras, pliegues).
	ambiente.ssao_light_affect = 0.2
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	donde.add_child(mundo)


## De noche el personaje se perdía en la selva: dos luces que siguen a la
## cámara y alumbran solo a él (CAPA_VISUAL), un relleno suave desde el lado de
## la cámara y un contraluz de luna desde atrás que le recorta la silueta.
static func luces_de_juego(camara: Camera3D) -> void:
	var relleno := DirectionalLight3D.new()
	relleno.light_color = Color(0.85, 0.88, 0.95)
	relleno.light_energy = 0.3
	relleno.light_cull_mask = CAPA_VISUAL
	relleno.rotation_degrees = Vector3(-10.0, 25.0, 0.0)
	# Solo alumbran: si no, el cielo dibuja un sol por cada una (se veían dos
	# soles, y el segundo seguía a la cámara).
	relleno.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	camara.add_child(relleno)
	var contraluz := DirectionalLight3D.new()
	# Cálido, como en las imágenes de referencia: recorta la silueta contra la
	# selva azulada. (Era azul, del color de la luna, y se perdía.)
	contraluz.light_color = Color(1.0, 0.8, 0.58)
	contraluz.light_energy = 1.0
	contraluz.light_cull_mask = CAPA_VISUAL
	contraluz.rotation_degrees = Vector3(-35.0, 165.0, 0.0)
	contraluz.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	camara.add_child(contraluz)


## "hacia_atras" pasa la animación al revés (caminar de espaldas).
## "ritmo" acelera o frena la animación (trotar y correr, al paso de lo que avanza).
func mover(movimiento: String, hacia_atras := false, ritmo := 1.0) -> void:
	_arbol.set("parameters/velocidad_mov/scale", -ritmo if hacia_atras else ritmo)
	if movimiento == _movimiento:
		return
	# Los del salto se mezclan rápido: la anticipación dura 0,15 s.
	var rapido := movimiento.begins_with("salto") or _movimiento.begins_with("salto") or movimiento == "aterriza"
	(_raiz.get_node("mov") as AnimationNodeTransition).xfade_time = MEZCLA_SALTO if rapido else MEZCLA
	_movimiento = movimiento
	_arbol.set("parameters/mov/transition_request", movimiento)
	if _giro_torso:
		_giro_torso.calma = CALMA_HOMBROS if movimiento in MOVIMIENTOS_CON_VAIVEN else 0.0
	if _brazos:
		_brazos.cuanto = 1.0 if movimiento == "quieto" else 0.0


## Gira el torso (y los brazos con el arma) respecto de las piernas.
func girar_torso(angulo: float) -> void:
	if _giro_torso:
		_giro_torso.angulo = angulo


## Ataque de los brazos, por encima de lo que estén haciendo las piernas.
func atacar(animacion: String, velocidad := 1.0) -> void:
	(_raiz.get_node("a_ataque") as AnimationNodeAnimation).animation = animacion
	_arbol.set("parameters/velocidad_ataque/scale", velocidad)
	_arbol.set("parameters/ataque/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func golpeado() -> void:
	_arbol.set("parameters/golpe/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func mostrar_arma(nombre: String) -> void:
	for arma in armas:
		armas[arma].visible = arma == nombre
	_dos_manos.active = nombre == "escopeta"


## Las animaciones de Quaternius son de pistola, a una mano: con la escopeta,
## DosManos lleva los dos brazos a una posición "baja lista" (después del giro
## del torso, que mueve el pecho).
func _armar_dos_manos() -> void:
	_dos_manos = DosManos.new()
	_dos_manos.arbol = _arbol
	_dos_manos.arma = armas["escopeta"]
	_dos_manos.active = false
	esqueleto.add_child(_dos_manos)


## Ajusta los materiales que vienen de MakeHuman (todos transparentes y con el
## mismo brillo): piel opaca con dispersión subsuperficial, pelo más oscuro y
## menos brillante, ojos húmedos, tela mate con
## un poco de brillo de pelusa en los bordes y el relieve del tejido o del cuero
## (del pack de texturas de la isla) con la segunda UV a escala real.
func _mejorar_materiales() -> void:
	# Recursivo por si alguna pieza llega dentro de un nodo intermedio (hoy
	# todas son hijas directas del esqueleto).
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var material := malla.mesh.surface_get_material(superficie).duplicate() as StandardMaterial3D
			if material == null:
				push_warning("%s: superficie %d sin StandardMaterial3D" % [malla.name, superficie])
				continue
			_ajustar_material(material, malla.name)
			malla.set_surface_override_material(superficie, material)
		if "copete" in malla.name or "costados" in malla.name or "nuca" in malla.name:
			# El pelo pegado al cráneo no da sombra: sus tarjetas se sombreaban
			# entre sí y la coronilla se veía rayada de vetas negras.
			malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif "tank" in malla.name or "correas_mochila" in malla.name:
			# (Las correas: su punta de abajo dejaba una mancha oscura bajo el
			# busto de Valentina.)
			# La musculosa tampoco: el busto proyectaba sobre la tela de abajo
			# una sombra de borde duro con forma de W (no era la geometría: con
			# la tela lisa y tensa seguía igual) y se veía triangular.
			malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ajustar_material(material: StandardMaterial3D, nombre: String) -> void:
	if nombre in ["Nicolas", "Valentina"]:
		# La piel.
		material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		material.cull_mode = BaseMaterial3D.CULL_BACK
		# Un poco brillante: en la selva, con calor (como en la referencia).
		# Specular 0.5: el valor físico (las docs de Godot piden no tocarlo).
		# La rugosidad viene por zonas en la textura (zona T y labios más
		# brillantes, barba mate: tools/blender_mpfb.py); el valor la multiplica.
		material.roughness = 1.0 if material.roughness_texture else 0.52
		material.metallic_specular = 0.5
		material.subsurf_scatter_enabled = true
		material.subsurf_scatter_skin_mode = true
		material.subsurf_scatter_strength = 0.35
		return
	if "high-poly" in nombre:
		# Los ojos (la córnea es la parte transparente de la textura).
		material.albedo_texture = load(CARPETA + "texturas/" + OJOS.get(_quien, "ojos_marrones.png"))
		material.roughness = 0.1
		# (Con más reflejo, el cielo del estudio aclaraba el iris hasta el gris.)
		material.metallic_specular = 0.45
		# Capa húmeda: un brillo chico y nítido encima, como el de la córnea.
		material.clearcoat_enabled = true
		material.clearcoat = 1.0
		material.clearcoat_roughness = 0.05
		return
	if "eyebrow" in nombre or "eyelashes" in nombre:
		# La textura de las cejas venía puesta también como relieve. Más
		# oscuras, como en la referencia (las de MakeHuman son castaño claro).
		material.normal_enabled = false
		material.albedo_color = Color(0.55, 0.44, 0.36)
		material.roughness = 0.8
		material.metallic_specular = 0.2
		return
	if "pelo_casco" in nombre:
		# El pelo de casco (tools/blender_mpfb.py, _pelo_casco): una malla con
		# la forma de los mechones, textura de hebras que se repite y relieve.
		# El color por vértice trae la sombra de los surcos y, en el alfa, el
		# borde que se desvanece en flecos (línea de la frente, patillas, nuca
		# y puntas); se multiplica por el alfa por hebra de la textura y se
		# recorta. (Mezclado con prepaso de profundidad no sirve: el alfa por
		# hebra deja todo el pelo translúcido y se ve el cráneo.)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = 0.3
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.vertex_color_use_as_albedo = true
		# Poco brillo y relieve a la mitad: con rugosidad 0,5 y el relieve
		# entero parecía plástico mojado con rayas blancas, y con anisotropía
		# (0,6) pelo engominado. El color va en la textura, medido contra la
		# referencia de perfil.
		material.roughness = 0.6
		material.metallic_specular = 0.15
		material.normal_scale = 0.5
		return
	if "pelo_tarjetas" in nombre or "mechones" in nombre or "flequillo" in nombre or "copete" in nombre or "costados" in nombre or "nuca" in nombre or nombre.ends_with("_cola"):
		# Pelo de tarjetas (tools/blender_mpfb.py): ya viene teñido. Recortado
		# (alpha scissor): cada mechón tiene su borde y el FXAA lo suaviza.
		# (Mezclado, las capas se ordenaban mal y se veía el rectángulo de cada
		# tarjeta. Con alpha hash hacía falta el reescalado temporal para
		# alisar el tramado, que costaba 13 FPS; sin él se veía granulado.
		# Con MSAA y alfa a cobertura quedaba bien pero más lento que antes.)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = 0.3
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.normal_enabled = false
		# Banda de brillo a lo largo del mechón (anisotropía) y luz que lo
		# atraviesa de atrás. Con más specular el reflejo del cielo lo volvía gris.
		material.roughness = 0.5
		material.metallic_specular = 0.18
		material.anisotropy_enabled = true
		material.anisotropy = 0.6
		material.backlight_enabled = true
		material.backlight = Color(0.3, 0.18, 0.1)
		if "mechones" in nombre or "flequillo" in nombre:
			# Los mechones sueltos sobre la cara son pocos pelos finos: con alpha
			# hash quedaban como puntitos. Mezclados (con prepaso de profundidad)
			# se ven suaves; son pocos, así que el orden casi no se nota.
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		return
	if "gomita" in nombre:
		# La gomita del atado: casi negra y apenas satinada (como tela, con el
		# brillo de pelusa, se veía gris).
		material.albedo_color = Color(0.03, 0.027, 0.025)
		material.roughness = 0.55
		material.metallic_specular = 0.3
		return
	if "short02" in nombre or "ponytail" in nombre:
		# El pelo: transparente con prepaso de profundidad (el borde con la frente
		# queda suave), castaño menos rojizo y con muy poco brillo (con más, las
		# tiras de pelo que miran a la luz se veían blancas).
		material.albedo_color = Color(0.62, 0.56, 0.53)
		# El borde de la nuca se desvanece con el alpha del color por vértice
		# (tools/blender_mpfb.py, _borde_suave).
		material.vertex_color_use_as_albedo = true
		material.roughness = 0.8
		material.metallic_specular = 0.08
		return
	if "boots" in nombre or "gloves" in nombre or material.resource_name.begins_with("cuero"):
		# Cuero: algo de brillo.
		material.roughness = minf(material.roughness, 0.55)
		material.metallic_specular = 0.45
	elif material.resource_name == "polimero_negro":
		# La pistola de utilería de la funda.
		material.roughness = 0.45
		material.metallic_specular = 0.5
	elif "hebilla" in nombre or material.resource_name.begins_with("metal") or material.resource_name == "bronce_ojalillos":
		# Hebillas y ojalillos. Con la textura de metal gastado parecían
		# camuflados: metal liso (de bronce los de Nicolás, como en la referencia).
		material.albedo_texture = null
		material.roughness_texture = null
		material.metallic_texture = null
		if "mochila" in nombre:
			# Las hebillas de la mochila, pavonadas como en la ficha: plateadas
			# parecían bloques blancos sobre la cinta oscura, y con (0,3, 0,29,
			# 0,27) o (0,42, 0,4, 0,36) se perdían en la cinta casi negra. En la
			# foto de los dos son oscuras con brillo: con (0,56, 0,53, 0,48)
			# se veían gris claro y con (0,34, 0,32, 0,29) se perdían otra vez.
			# (Con roughness 0.28 brillaban como parches plateados sobre la correa,
			# y con (0,3, 0,29, 0,27) y 0.6 todavía se veían grises con brillo.)
			material.albedo_color = Color(0.11, 0.105, 0.1)
			material.roughness = 0.8
			material.metallic = 0.35
			return
		elif "Nicolas" in nombre and "ojalillos" not in nombre:
			# Hebilla, reloj y medalla de él: acero pavonado, como en la
			# referencia (de bronce, la hebilla era un cuadrado dorado que
			# llamaba la atención). La caja del reloj, negra.
			# La hebilla del cinturón, de bronce viejo oscuro (pavonada se perdía
			# sobre el cuero negro).
			material.albedo_color = Color(0.05, 0.05, 0.055) if nombre.ends_with("reloj") else Color(0.36, 0.27, 0.15) if nombre.ends_with("hebilla") else Color(0.2, 0.2, 0.19)
			material.metallic = 0.85
			material.roughness = 0.45
			return
		else:
			material.albedo_color = Color(0.78, 0.6, 0.32) if "ojalillos" in nombre else Color(0.72, 0.7, 0.66)
		material.metallic = 1.0
		material.roughness = 0.35
	else:
		# Tela: mate, con pelusa que brilla de costado; cada tejido con lo suyo
		# (la lona de la mochila y el cordón, sin brillo; el jersey de la
		# musculosa, con más pelusa que el algodón de la camisa y la sarga).
		var tejido := TELAS["tela"]
		for clave in TELAS:
			if clave in nombre or clave in material.resource_name:
				tejido = TELAS[clave]
				break
		material.roughness = maxf(material.roughness, tejido["rugosidad"])
		material.metallic_specular = 0.3
		material.rim_enabled = tejido["rim"] > 0.0
		material.rim = tejido["rim"]
		material.rim_tint = 0.6
		if "mochila" in nombre:
			# Lona encerada y cintas de cuero, como en la foto de los dos de
			# espaldas: con el relieve entero y la pelusa de la tela, parecía
			# fieltro.
			material.normal_scale = 0.4
			material.rim = minf(material.rim, 0.1)
			material.roughness = 0.82
	for parte in DETALLE:
		if parte in nombre:
			material.detail_enabled = true
			material.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
			# Solo el relieve: multiplicar por el blanco por defecto deja el color igual.
			material.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			material.detail_normal = load(CARPETA + "texturas/" + DETALLE[parte]["textura"] + "_normal.png")
			material.uv2_scale = Vector3.ONE * DETALLE[parte]["escala"]


func _armar_armas() -> void:
	var mano := BoneAttachment3D.new()
	mano.bone_name = "RightHand"
	esqueleto.add_child(mano)
	for nombre in ARMAS:
		var datos: Dictionary = ARMAS[nombre]
		var arma: Node3D = datos["crear"].crear() if datos.has("crear") else load(datos["archivo"]).instantiate()
		arma.scale = datos["escala"]
		arma.rotation.x = PI / 2.0 - deg_to_rad(14.0)
		arma.position = datos["posicion"] - arma.basis * datos["agarre"]
		mano.add_child(arma)
		armas[nombre] = arma
		if datos.has("archivo"):
			_materiales_arma(arma, datos["escala_textura"])
		else:
			# Escondido hasta que se lo elija (la selección no lo conoce).
			arma.visible = false


## Metal y madera de verdad sobre los colores planos del modelo (mapeo
## triplanar en el espacio del arma: no tiene UVs).
func _materiales_arma(arma: Node3D, escala: float) -> void:
	for malla: MeshInstance3D in arma.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var original := malla.mesh.surface_get_material(superficie) as StandardMaterial3D
			var material := original.duplicate() as StandardMaterial3D
			var nombre := original.resource_name
			if nombre == "metal_gastado":
				# La escopeta de tools/blender_utileria.py ya trae sus texturas: el
				# mapa de metálico, con sus manchas de óxido, la hacía parecer camuflada.
				material.metallic_texture = null
				material.metallic = 0.85
				material.albedo_color = Color(1.3, 1.3, 1.35)
			elif nombre == "madera_culata":
				material.clearcoat_enabled = true
				material.clearcoat = 0.35
				material.clearcoat_roughness = 0.35
			elif METAL_ARMAS.any(func(parte): return parte in nombre):
				material.albedo_texture = load(CARPETA + "texturas/metal_gastado_diff.png")
				# Acero gastado (las partes negras, más oscuras): la textura ya es
				# gris oscura; con el color casi negro del modelo se veía negro.
				var oscuro := original.albedo_color.get_luminance() < 0.3
				material.albedo_color = Color(0.65, 0.65, 0.68) if oscuro else Color(1.0, 1.0, 1.03)
				material.metallic = 0.9
				material.metallic_texture = load(CARPETA + "texturas/metal_gastado_metal.png")
				material.roughness = 1.0
				material.roughness_texture = load(CARPETA + "texturas/metal_gastado_rough.png")
				material.normal_enabled = true
				material.normal_texture = load(CARPETA + "texturas/metal_gastado_normal.png")
				material.uv1_triplanar = true
				material.uv1_scale = Vector3.ONE * escala
			elif MADERA_ARMAS.any(func(parte): return parte in nombre):
				material.albedo_color = original.albedo_color.darkened(0.45)
				material.metallic = 0.0
				material.roughness = 0.45
				material.metallic_specular = 0.45
				material.clearcoat_enabled = true
				material.clearcoat = 0.4
				material.clearcoat_roughness = 0.3
			else:
				material.metallic = 0.0
				material.roughness = 0.6
			malla.set_surface_override_material(superficie, material)


func _armar_animaciones(cuerpo: Node3D) -> void:
	var fuente: Node = load(ANIMACIONES).instantiate()
	var reproductor_fuente := fuente.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var biblioteca := reproductor_fuente.get_animation_library("")
	fuente.free()
	# Una copia por modelo: la de trepar depende de su esqueleto.
	biblioteca = biblioteca.duplicate()
	biblioteca.add_animation(AnimacionTrepar.NOMBRE, AnimacionTrepar.crear(esqueleto, biblioteca.get_animation("Idle")))
	# Jump_Land cae parado, se agacha hasta 0,17 s y se levanta hasta 0,77 s:
	# la bajada sirve de anticipación del salto y lo demás de aterrizaje.
	var cae := biblioteca.get_animation("Jump_Land")
	biblioteca.add_animation("SaltoPrepara", _recorte(cae, 0.03, 0.17))
	biblioteca.add_animation("SaltoAterriza", _recorte(cae, 0.0, 0.8))
	for movimiento in MOVIMIENTOS:
		var animacion := biblioteca.get_animation(MOVIMIENTOS[movimiento])
		animacion.loop_mode = (
			Animation.LOOP_NONE if movimiento in MOVIMIENTOS_SIN_VUELTA else Animation.LOOP_LINEAR
		)
	var reproductor := AnimationPlayer.new()
	reproductor.name = "Animaciones"
	cuerpo.add_child(reproductor)
	reproductor.add_animation_library("", biblioteca)

	_raiz = AnimationNodeBlendTree.new()
	var mov := AnimationNodeTransition.new()
	mov.xfade_time = MEZCLA
	mov.input_count = MOVIMIENTOS.size()
	_raiz.add_node("mov", mov)
	var i := 0
	for movimiento in MOVIMIENTOS:
		mov.set_input_name(i, movimiento)
		_raiz.add_node("a_" + movimiento, _animacion(MOVIMIENTOS[movimiento]))
		_raiz.connect_node("mov", i, "a_" + movimiento)
		i += 1

	var ataque := AnimationNodeOneShot.new()
	ataque.fadein_time = 0.05
	ataque.fadeout_time = 0.15
	ataque.filter_enabled = true
	for hueso in esqueleto.get_bone_count():
		var nombre := esqueleto.get_bone_name(hueso)
		if nombre not in HUESOS_PIERNAS:
			ataque.set_filter_path(NodePath("%GeneralSkeleton:" + nombre), true)
	_raiz.add_node("a_ataque", _animacion("Pistol_Shoot"))
	_raiz.add_node("velocidad_ataque", AnimationNodeTimeScale.new())
	_raiz.add_node("ataque", ataque)
	_raiz.connect_node("velocidad_ataque", 0, "a_ataque")
	_raiz.add_node("velocidad_mov", AnimationNodeTimeScale.new())
	_raiz.connect_node("velocidad_mov", 0, "mov")
	_raiz.connect_node("ataque", 0, "velocidad_mov")
	_raiz.connect_node("ataque", 1, "velocidad_ataque")

	var golpe := AnimationNodeOneShot.new()
	golpe.fadein_time = 0.05
	golpe.fadeout_time = 0.1
	_raiz.add_node("a_golpe", _animacion("Hit_Chest"))
	_raiz.add_node("golpe", golpe)
	_raiz.connect_node("golpe", 0, "ataque")
	_raiz.connect_node("golpe", 1, "a_golpe")
	_raiz.connect_node("output", 0, "golpe")

	_arbol = AnimationTree.new()
	_arbol.tree_root = _raiz
	cuerpo.add_child(_arbol)
	_arbol.anim_player = _arbol.get_path_to(reproductor)
	_arbol.active = true
	mover("quieto")


## Un pedazo de "animacion", de "desde" a "hasta" segundos, empezando en 0.
static func _recorte(animacion: Animation, desde: float, hasta: float) -> Animation:
	var pedazo := Animation.new()
	pedazo.length = hasta - desde
	for pista in animacion.get_track_count():
		var tipo := animacion.track_get_type(pista)
		if tipo not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		var nueva := pedazo.add_track(tipo)
		pedazo.track_set_path(nueva, animacion.track_get_path(pista))
		var tiempos := [desde, hasta]
		for clave in animacion.track_get_key_count(pista):
			var t := animacion.track_get_key_time(pista, clave)
			if t > desde and t < hasta:
				tiempos.append(t)
		tiempos.sort()
		for t: float in tiempos:
			match tipo:
				Animation.TYPE_POSITION_3D:
					pedazo.position_track_insert_key(nueva, t - desde, animacion.position_track_interpolate(pista, t))
				Animation.TYPE_ROTATION_3D:
					pedazo.rotation_track_insert_key(nueva, t - desde, animacion.rotation_track_interpolate(pista, t))
				Animation.TYPE_SCALE_3D:
					pedazo.scale_track_insert_key(nueva, t - desde, animacion.scale_track_interpolate(pista, t))
	return pedazo


func _animacion(nombre: String) -> AnimationNodeAnimation:
	var nodo := AnimationNodeAnimation.new()
	nodo.animation = nombre
	return nodo
