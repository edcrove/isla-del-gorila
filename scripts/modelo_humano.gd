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
const MODELOS := {"nena": "valentina.gltf", "varon": "nicolas.gltf"}
## Relieve del tejido o del cuero (del pack de texturas de la isla) encima de
## cada prenda, con la segunda UV que les pone tools/blender_mpfb.py a escala
## real: parte del nombre de la malla -> textura.
## "escala" achica la trama (la sarga del pantalón, a la escala de la UV,
## parecía corderoy).
const DETALLE := {
	"tank": {"textura": "musculosa_bordo", "escala": 1.0},
	"shirt": {"textura": "camisa_oliva", "escala": 2.0},
	"pants": {"textura": "cargo_sarga", "escala": 4.0},
	"boots": {"textura": "cuero_botas", "escala": 1.0},
	"gloves": {"textura": "cuero_guantes", "escala": 1.0},
}
## Mochila de lona en la espalda (sigue al hueso de la espalda): alto en
## metros, cuánto queda separada del cuerpo y cuánto más arriba del hueso.
const MOCHILA := "res://assets/modelos/mochila/scene.gltf"
const ALTO_MOCHILA := 0.66
const SEPARACION_MOCHILA := 0.13
const ALTURA_MOCHILA := 0.1
## Como en la referencia: mochila de lona oliva, sin la pala, la bolsa de dormir
## la cantimplora ni la taza que trae el modelo (partes del archivo por nombre). La lona se
## tiñe; el cuero y las hebillas quedan como están.
const SIN_USAR_MOCHILA := ["shovel", "handle_Low", "blanket", "belt3", "cup", "Flask", "strap_12", "strap_9", "rope"]
const LONA_MOCHILA := "backpack_main"
const COLOR_LONA := Color(0.62, 0.66, 0.42)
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
}
## Huesos de las piernas (nombres humanoides de Godot): no los mueve el ataque.
const HUESOS_PIERNAS := [
	"Root", "Hips", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToes",
	"RightUpperLeg", "RightLowerLeg", "RightFoot", "RightToes",
]
## Cómo se agarran las armas respecto de la mano derecha: el caño de la
## escopeta sigue al antebrazo (bajado 14°, así queda derecho al apuntar) y la
## hoja del machete sale del lado del pulgar. "agarre" es el punto del archivo
## original que va en "posicion" (la empuñadura). La escopeta viene muy gruesa:
## se afina más de lo que se acorta (queda de 80 cm, con caños de 5 cm).
const ARMAS := {
	"escopeta":
	{
		"archivo": "res://assets/modelos/armas/escopeta.glb",
		"escala": Vector3(0.045, 0.045, 0.085),
		"agarre": Vector3(0.0, -0.8, 1.6),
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
}
## Las armas vienen con colores planos (low poly): las partes de metal llevan
## el metal gastado del pack de texturas y las de madera, madera lustrada.
const METAL_ARMAS := ["Black", "Barrel", "Body", "DarkGray", "Bolts", "Trigger", "Grey_Dark", "Flat_White"]
const MADERA_ARMAS := ["Grip", "Handle", "Rosewood"]
## Capa de render del personaje (además de la normal): las luces de
## luces_de_juego() alumbran solo a él.
const CAPA_VISUAL := 2

var esqueleto: Skeleton3D
var armas := {}
var _arbol: AnimationTree
var _raiz: AnimationNodeBlendTree
var _movimiento := ""
var _giro_torso: GiroTorso


func armar(quien: String) -> void:
	var cuerpo: Node3D = load(CARPETA + MODELOS[quien]).instantiate()
	# Los modelos miran hacia +Z; en el juego "adelante" es -Z.
	cuerpo.rotation.y = PI
	add_child(cuerpo)
	esqueleto = cuerpo.find_child("GeneralSkeleton", true, false)
	_mejorar_materiales()
	_armar_mochila()
	_armar_armas()
	_armar_animaciones(cuerpo)
	_giro_torso = GiroTorso.new()
	esqueleto.add_child(_giro_torso)
	for visible: VisualInstance3D in find_children("*", "VisualInstance3D", true, false):
		visible.layers |= CAPA_VISUAL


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
	donde.add_child(contraluz)
	contraluz.look_at_from_position(Vector3(1.5, 2.5, 3.0), Vector3(0.0, 1.0, 0.0))

	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.45, 0.55, 0.65)
	cielo.sky_horizon_color = Color(0.6, 0.62, 0.55)
	cielo.ground_bottom_color = Color(0.12, 0.14, 0.1)
	cielo.ground_horizon_color = Color(0.35, 0.36, 0.3)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.sky = Sky.new()
	ambiente.sky.sky_material = cielo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	ambiente.ambient_light_energy = 0.55
	ambiente.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	ambiente.tonemap_mode = Environment.TONE_MAPPER_AGX
	ambiente.ssao_enabled = true
	ambiente.ssao_radius = 0.4
	ambiente.ssao_intensity = 1.5
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	donde.add_child(mundo)


## De noche el personaje se perdía en la selva: dos luces que siguen a la
## cámara y alumbran solo a él (CAPA_VISUAL), un relleno suave desde el lado de
## la cámara y un contraluz de luna desde atrás que le recorta la silueta.
static func luces_de_juego(camara: Camera3D) -> void:
	var relleno := DirectionalLight3D.new()
	relleno.light_color = Color(0.85, 0.88, 0.95)
	relleno.light_energy = 0.4
	relleno.light_cull_mask = CAPA_VISUAL
	relleno.rotation_degrees = Vector3(-10.0, 25.0, 0.0)
	camara.add_child(relleno)
	var contraluz := DirectionalLight3D.new()
	contraluz.light_color = Color(0.65, 0.75, 1.0)
	contraluz.light_energy = 1.1
	contraluz.light_cull_mask = CAPA_VISUAL
	contraluz.rotation_degrees = Vector3(-35.0, 165.0, 0.0)
	camara.add_child(contraluz)


## "hacia_atras" pasa la animación al revés (caminar de espaldas).
func mover(movimiento: String, hacia_atras := false) -> void:
	_arbol.set("parameters/velocidad_mov/scale", -1.0 if hacia_atras else 1.0)
	if movimiento == _movimiento:
		return
	_movimiento = movimiento
	_arbol.set("parameters/mov/transition_request", movimiento)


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


## Ajusta los materiales que vienen de MakeHuman (todos transparentes y con el
## mismo brillo): piel opaca con dispersión subsuperficial, pelo más oscuro y
## menos brillante, ojos húmedos, tela mate con
## un poco de brillo de pelusa en los bordes y el relieve del tejido o del cuero
## (del pack de texturas de la isla) con la segunda UV a escala real.
func _mejorar_materiales() -> void:
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", false, false):
		for superficie in malla.mesh.get_surface_count():
			var material := malla.mesh.surface_get_material(superficie).duplicate() as StandardMaterial3D
			_ajustar_material(material, malla.name)
			malla.set_surface_override_material(superficie, material)


func _ajustar_material(material: StandardMaterial3D, nombre: String) -> void:
	if nombre in ["Nicolas", "Valentina"]:
		# La piel.
		material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		material.cull_mode = BaseMaterial3D.CULL_BACK
		# Un poco brillante: en la selva, con calor (como en la referencia).
		material.roughness = 0.52
		material.metallic_specular = 0.4
		material.subsurf_scatter_enabled = true
		material.subsurf_scatter_skin_mode = true
		material.subsurf_scatter_strength = 0.35
		return
	if "high-poly" in nombre:
		# Los ojos (la córnea es la parte transparente de la textura).
		material.albedo_texture = load(CARPETA + "texturas/ojos_marrones.png")
		material.roughness = 0.08
		material.metallic_specular = 0.7
		return
	if "eyebrow" in nombre or "eyelashes" in nombre:
		# La textura de las cejas venía puesta también como relieve. Más
		# oscuras, como en la referencia (las de MakeHuman son castaño claro).
		material.normal_enabled = false
		material.albedo_color = Color(0.45, 0.4, 0.37)
		material.roughness = 0.8
		material.metallic_specular = 0.2
		return
	if "short02" in nombre or "ponytail" in nombre:
		# El pelo: transparente con prepaso de profundidad (el borde con la frente
		# queda suave), castaño menos rojizo y con muy poco brillo (con más, las
		# tiras de pelo que miran a la luz se veían blancas).
		material.albedo_color = Color(0.62, 0.56, 0.53)
		material.roughness = 0.8
		material.metallic_specular = 0.08
		return
	if "boots" in nombre or "gloves" in nombre or material.resource_name.begins_with("cuero"):
		# Cuero: algo de brillo.
		material.roughness = minf(material.roughness, 0.55)
		material.metallic_specular = 0.45
	elif "hebilla" in nombre:
		# Con la textura de metal gastado parecía camuflada: metal liso (de
		# bronce la de Nicolás, como en la referencia).
		material.albedo_texture = null
		material.roughness_texture = null
		material.metallic_texture = null
		material.albedo_color = Color(0.78, 0.6, 0.32) if "Nicolas" in nombre else Color(0.72, 0.7, 0.66)
		material.metallic = 1.0
		material.roughness = 0.35
	else:
		# Tela: mate, con pelusa que brilla de costado.
		material.roughness = maxf(material.roughness, 0.85)
		material.metallic_specular = 0.3
		material.rim_enabled = true
		material.rim = 0.35
		material.rim_tint = 0.6
	for parte in DETALLE:
		if parte in nombre:
			material.detail_enabled = true
			material.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
			# Solo el relieve: multiplicar por el blanco por defecto deja el color igual.
			material.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			material.detail_normal = load(CARPETA + "texturas/" + DETALLE[parte]["textura"] + "_normal.png")
			material.uv2_scale = Vector3.ONE * DETALLE[parte]["escala"]


## La mochila se ubica una vez detrás del pecho (con el cuerpo en reposo) y
## queda pegada al hueso de la espalda.
func _armar_mochila() -> void:
	var espalda := BoneAttachment3D.new()
	espalda.bone_name = "UpperChest"
	esqueleto.add_child(espalda)
	var mochila: Node3D = load(MOCHILA).instantiate()
	espalda.add_child(mochila)
	# Todo en el espacio del personaje (todavía puede no estar en la escena).
	var al_esqueleto := Transform3D.IDENTITY
	var nodo: Node3D = esqueleto
	while nodo != self:
		al_esqueleto = nodo.transform * al_esqueleto
		nodo = nodo.get_parent()
	var hueso := al_esqueleto * esqueleto.get_bone_global_pose(esqueleto.find_bone("UpperChest"))
	# El personaje mira hacia -Z: la espalda queda hacia +Z. En el archivo, la
	# cara de afuera de la mochila mira a +Z y las correas a -Z.
	var base := Basis.looking_at(Vector3.FORWARD).scaled(Vector3.ONE * ALTO_MOCHILA / 0.71)
	# Centro de la bolsa en el archivo (el origen queda en una esquina).
	var centro := base * Vector3(0.0, 0.33, 0.08)
	var lugar := Transform3D(base, hueso.origin + Vector3.BACK * SEPARACION_MOCHILA + Vector3.UP * ALTURA_MOCHILA - centro)
	mochila.transform = hueso.affine_inverse() * lugar
	var lona: StandardMaterial3D
	var partes := mochila.find_children("*", "MeshInstance3D", true, false)
	# Lo que queda del lado del cuerpo (correas de abajo, hebillas) atraviesa a
	# un personaje delgado y asoma por delante: se esconde. En el archivo el
	# cuerpo queda hacia -Z.
	var espalda_bolsa := INF
	for parte: MeshInstance3D in partes:
		if LONA_MOCHILA in parte.name:
			espalda_bolsa = minf(espalda_bolsa, _caja_en(parte, mochila).position.z)
	for parte: MeshInstance3D in partes:
		if _caja_en(parte, mochila).get_center().z < espalda_bolsa:
			parte.visible = false
		if SIN_USAR_MOCHILA.any(func(nombre): return nombre in parte.name):
			parte.visible = false
		elif LONA_MOCHILA in parte.name:
			if lona == null:
				lona = parte.get_active_material(0).duplicate()
				lona.albedo_color = COLOR_LONA
			parte.set_surface_override_material(0, lona)


## La caja de una malla vista desde un nodo antecesor.
func _caja_en(malla: MeshInstance3D, desde: Node3D) -> AABB:
	var transformacion := Transform3D.IDENTITY
	var nodo: Node3D = malla
	while nodo != desde:
		transformacion = nodo.transform * transformacion
		nodo = nodo.get_parent()
	return transformacion * malla.get_aabb()


func _armar_armas() -> void:
	var mano := BoneAttachment3D.new()
	mano.bone_name = "RightHand"
	esqueleto.add_child(mano)
	for nombre in ARMAS:
		var datos: Dictionary = ARMAS[nombre]
		var arma: Node3D = load(datos["archivo"]).instantiate()
		arma.scale = datos["escala"]
		arma.rotation.x = PI / 2.0 - deg_to_rad(14.0)
		arma.position = datos["posicion"] - arma.basis * datos["agarre"]
		mano.add_child(arma)
		armas[nombre] = arma
		_materiales_arma(arma, datos["escala_textura"])


## Metal y madera de verdad sobre los colores planos del modelo (mapeo
## triplanar en el espacio del arma: no tiene UVs).
func _materiales_arma(arma: Node3D, escala: float) -> void:
	for malla: MeshInstance3D in arma.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var original := malla.mesh.surface_get_material(superficie) as StandardMaterial3D
			var material := original.duplicate() as StandardMaterial3D
			var nombre := original.resource_name
			if METAL_ARMAS.any(func(parte): return parte in nombre):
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
	for movimiento in MOVIMIENTOS:
		var animacion := biblioteca.get_animation(MOVIMIENTOS[movimiento])
		animacion.loop_mode = (
			Animation.LOOP_NONE if movimiento == "muerto" else Animation.LOOP_LINEAR
		)
	var reproductor := AnimationPlayer.new()
	reproductor.name = "Animaciones"
	cuerpo.add_child(reproductor)
	reproductor.add_animation_library("", biblioteca)

	_raiz = AnimationNodeBlendTree.new()
	var mov := AnimationNodeTransition.new()
	mov.xfade_time = 0.2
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


func _animacion(nombre: String) -> AnimationNodeAnimation:
	var nodo := AnimationNodeAnimation.new()
	nodo.animation = nombre
	return nodo
