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
const DETALLE := {
	"tank": "musculosa_bordo",
	"shirt": "camisa_oliva",
	"pants": "cargo_sarga",
	"boots": "cuero_botas",
	"gloves": "cuero_guantes",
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
	},
	"machete":
	{
		"archivo": "res://assets/modelos/armas/machete.glb",
		"escala": Vector3.ONE * 1.15,
		"agarre": Vector3.ZERO,
		"posicion": Vector3(0.0, 0.09, 0.23),
	},
}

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
	_poner_detalle()
	_armar_mochila()
	_armar_armas()
	_armar_animaciones(cuerpo)
	_giro_torso = GiroTorso.new()
	esqueleto.add_child(_giro_torso)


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


func _poner_detalle() -> void:
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", false, false):
		for parte in DETALLE:
			if parte not in malla.name:
				continue
			var material := malla.get_active_material(0).duplicate() as StandardMaterial3D
			material.detail_enabled = true
			material.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
			# Solo el relieve: multiplicar por el blanco por defecto deja el color igual.
			material.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			material.detail_normal = load(CARPETA + "texturas/" + DETALLE[parte] + "_normal.png")
			malla.set_surface_override_material(0, material)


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
