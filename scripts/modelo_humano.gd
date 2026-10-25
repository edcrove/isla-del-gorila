class_name ModeloHumano
extends Node3D
## Nena o varón: cuerpo de Quaternius (CC0) con ropa de explorador, pelo y las
## animaciones de la "Universal Animation Library" (mismo esqueleto de 65 huesos).
## Las piernas siguen el movimiento; los brazos disparan o dan machetazos encima
## (un "one-shot" que solo mueve el torso, los brazos y la cabeza).

const CARPETA := "res://assets/modelos/personajes/"
const ANIMACIONES := CARPETA + "animaciones_humanos.glb"
const PIEZAS := {
	"nena":
	{
		"cuerpo": "Superhero_Female_FullBody.gltf",
		"ropa": "Female_Ranger.gltf",
		"pelo": ["Hair_Long.gltf"],
		"camisa": Color(0.62, 0.12, 0.1),
	},
	"varon":
	{
		"cuerpo": "Superhero_Male_FullBody.gltf",
		"ropa": "Male_Ranger.gltf",
		"pelo": ["Hair_SimpleParted.gltf", "Hair_Beard.gltf"],
		"camisa": Color(0.36, 0.4, 0.24),
	},
}
## La textura del pelo (y de las cejas) es gris para teñirla: marrón oscuro.
const COLOR_PELO := Color(0.3, 0.17, 0.09)
## Del cuerpo se usa solo la cabeza (y el cuello): el resto lo tapa la ropa, y
## si queda el cuerpo musculoso abajo, la piel atraviesa los pantalones y la
## camisa. Las manos vienen con la ropa.
const HUESOS_CABEZA := ["Head", "neck_01"]
## Partes de la ropa que no se usan: la capucha taparía el pelo y desde
## arriba no se distinguiría la nena del varón; la hombrera de metal es de
## fantasía (no de explorador).
const SIN_USAR := ["Hood", "Pauldron"]
## Colores de la ropa (como en el arte de referencia): camisa según el
## personaje (oliva él, roja ella) y pantalón caqui. Lo verde de la textura
## se tiñe; el cuero y las botas quedan igual.
const PANTALON := Color(0.5, 0.44, 0.3)
const ROPA := preload("res://shaders/ropa.gdshader")
## Mochila de lona en la espalda (sigue al hueso de la espalda): alto en
## metros y cuánto queda separada del cuerpo.
const MOCHILA := "res://assets/modelos/mochila/scene.gltf"
const ALTO_MOCHILA := 0.62
const SEPARACION_MOCHILA := 0.2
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
## Huesos de las piernas: no los mueve el ataque.
const HUESOS_PIERNAS := ["root", "pelvis", "thigh", "calf", "foot", "ball"]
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
	var piezas: Dictionary = PIEZAS[quien]
	var cuerpo: Node3D = load(CARPETA + piezas["cuerpo"]).instantiate()
	# Los modelos miran hacia +Z; en el juego "adelante" es -Z.
	cuerpo.rotation.y = PI
	add_child(cuerpo)
	esqueleto = cuerpo.find_child("Skeleton3D", true, false)
	var piel: MeshInstance3D
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", false, false):
		if malla.name.to_lower().begins_with("superhero"):
			piel = malla
	piel.mesh = _solo_la_cabeza(piel)
	_ponerse(load(CARPETA + piezas["ropa"]).instantiate())
	_tenir_ropa(piezas["camisa"])
	for archivo in piezas["pelo"]:
		_ponerse(load(CARPETA + archivo).instantiate())
	_tenir_pelo()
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


## Pasa las mallas de otro archivo (ropa, pelo) al esqueleto del cuerpo.
func _ponerse(extra: Node) -> void:
	for malla: MeshInstance3D in extra.find_children("*", "MeshInstance3D", true, false):
		if SIN_USAR.any(func(parte): return parte in malla.name):
			continue
		malla.owner = null
		malla.get_parent().remove_child(malla)
		esqueleto.add_child(malla)
		malla.skeleton = NodePath("..")
	extra.free()


## Copia de la malla del cuerpo con solo los triángulos de la cabeza y el cuello
## (los que se mueven con esos huesos).
func _solo_la_cabeza(piel: MeshInstance3D) -> ArrayMesh:
	var huesos := PackedInt32Array()
	for i in piel.skin.get_bind_count():
		if piel.skin.get_bind_name(i) in HUESOS_CABEZA:
			huesos.append(i)
	var datos := piel.mesh.surface_get_arrays(0)
	var indices: PackedInt32Array = datos[Mesh.ARRAY_INDEX]
	var pesos: PackedFloat32Array = datos[Mesh.ARRAY_WEIGHTS]
	var por_vertice := pesos.size() / (datos[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var de_la_cabeza := func(vertice: int) -> bool:
		var peso := 0.0
		for j in por_vertice:
			if (datos[Mesh.ARRAY_BONES] as PackedInt32Array)[vertice * por_vertice + j] in huesos:
				peso += pesos[vertice * por_vertice + j]
		return peso >= 0.5
	var quedan := PackedInt32Array()
	for t in range(0, indices.size(), 3):
		if de_la_cabeza.call(indices[t]) and de_la_cabeza.call(indices[t + 1]) and de_la_cabeza.call(indices[t + 2]):
			quedan.append_array([indices[t], indices[t + 1], indices[t + 2]])
	datos[Mesh.ARRAY_INDEX] = quedan
	# Canales extra que no se usan (y que necesitarían su formato aparte).
	for canal in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:
		datos[canal] = null
	var cabeza := ArrayMesh.new()
	var formato := Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if por_vertice == 8 else 0
	cabeza.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos, [], {}, formato)
	cabeza.surface_set_material(0, piel.get_active_material(0))
	return cabeza


## La mochila se ubica una vez detrás del pecho (con el cuerpo en reposo) y
## queda pegada al hueso de la espalda.
func _armar_mochila() -> void:
	var espalda := BoneAttachment3D.new()
	espalda.bone_name = "spine_03"
	esqueleto.add_child(espalda)
	var mochila: Node3D = load(MOCHILA).instantiate()
	espalda.add_child(mochila)
	# Todo en el espacio del personaje (todavía puede no estar en la escena).
	var al_esqueleto := Transform3D.IDENTITY
	var nodo: Node3D = esqueleto
	while nodo != self:
		al_esqueleto = nodo.transform * al_esqueleto
		nodo = nodo.get_parent()
	var hueso := al_esqueleto * esqueleto.get_bone_global_pose(esqueleto.find_bone("spine_03"))
	# El personaje mira hacia -Z: la espalda queda hacia +Z. En el archivo, la
	# cara de afuera de la mochila mira a +Z y las correas a -Z.
	var base := Basis.looking_at(Vector3.FORWARD).scaled(Vector3.ONE * ALTO_MOCHILA / 0.71)
	# Centro de la bolsa en el archivo (el origen queda en una esquina).
	var centro := base * Vector3(0.0, 0.33, 0.08)
	var lugar := Transform3D(base, hueso.origin + Vector3.BACK * SEPARACION_MOCHILA - centro)
	mochila.transform = hueso.affine_inverse() * lugar


func _tenir_ropa(camisa: Color) -> void:
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var original := malla.get_active_material(superficie) as StandardMaterial3D
			if original == null or original.resource_name != "MI_Ranger":
				continue
			var tela := ShaderMaterial.new()
			tela.shader = ROPA
			tela.set_shader_parameter("textura", original.albedo_texture)
			tela.set_shader_parameter("relieve", original.normal_texture)
			tela.set_shader_parameter("orm", original.roughness_texture)
			tela.set_shader_parameter("tinte", PANTALON if "Legs" in malla.name else camisa)
			malla.set_surface_override_material(superficie, tela)


func _tenir_pelo() -> void:
	var tenido: StandardMaterial3D
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var material := malla.get_active_material(superficie)
			if material is StandardMaterial3D and material.resource_name.begins_with("MI_Hair"):
				if tenido == null:
					tenido = material.duplicate()
					tenido.albedo_color = COLOR_PELO
				malla.set_surface_override_material(superficie, tenido)


func _armar_armas() -> void:
	var mano := BoneAttachment3D.new()
	mano.bone_name = "hand_r"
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
		if not HUESOS_PIERNAS.any(func(pierna): return nombre.begins_with(pierna)):
			ataque.set_filter_path(NodePath("Armature/Skeleton3D:" + nombre), true)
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
