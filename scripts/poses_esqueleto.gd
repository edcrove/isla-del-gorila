class_name PosesEsqueleto
## Arma animaciones a partir de poses dichas como direcciones de huesos, sobre
## el esqueleto humanoide de cada modelo (así sirven para cualquier cuerpo).
## Una pose es un diccionario:
## - "<Hueso>": Vector3, hacia dónde apunta ese hueso (de su comienzo al de su
##   hijo), en los ejes del personaje: +X su izquierda, +Y arriba, +Z adelante.
##   Ej.: "LeftUpperArm": Vector3(0.3, -1, 0.2) es el brazo izquierdo colgando,
##   un poco afuera y adelante. El resto de los huesos sigue a su padre.
## - "_inclinar": grados que la cadera se inclina hacia adelante (negativo:
##   hacia atrás). Inclina todo el cuerpo; los huesos de la pose se ponen
##   después, así que las piernas quedan donde diga la pose.
## - "_cadera": Vector3, cuánto se corre la cadera (metros, ejes del personaje).
## - "_torcer": grados que gira el torso sobre la columna (positivo: el hombro
##   derecho va hacia adelante, como al tirar con la derecha).
## - "_apoyar": si el pie más bajo se apoya en el piso (por defecto, sí): la
##   cadera se baja o se sube lo que haga falta.

const PIES := ["LeftFoot", "RightFoot", "LeftToes", "RightToes"]
## Hacia qué hijo apunta cada hueso.
const HIJO := {
	"Spine": "Chest", "Chest": "UpperChest", "UpperChest": "Neck", "Neck": "Head",
	"LeftShoulder": "LeftUpperArm", "LeftUpperArm": "LeftLowerArm", "LeftLowerArm": "LeftHand",
	"LeftHand": "LeftMiddleProximal", "RightShoulder": "RightUpperArm", "RightUpperArm": "RightLowerArm",
	"RightLowerArm": "RightHand", "RightHand": "RightMiddleProximal",
	"LeftUpperLeg": "LeftLowerLeg", "LeftLowerLeg": "LeftFoot", "LeftFoot": "LeftToes",
	"RightUpperLeg": "RightLowerLeg", "RightLowerLeg": "RightFoot", "RightFoot": "RightToes",
}


## La animación: "cuadros" es una lista de [segundo, pose]; entre cuadros se
## interpola. Todos los huesos que aparecen en alguna pose llevan pista; si un
## cuadro no lo nombra, ahí queda en su descanso.
static func animacion(esqueleto: Skeleton3D, cuadros: Array, largo: float, en_bucle: bool) -> Animation:
	var animacion := Animation.new()
	animacion.length = largo
	animacion.loop_mode = Animation.LOOP_LINEAR if en_bucle else Animation.LOOP_NONE
	var huesos := ["Hips"]
	for cuadro: Array in cuadros:
		for hueso: String in cuadro[1]:
			if not hueso.begins_with("_") and hueso not in huesos and esqueleto.find_bone(hueso) >= 0:
				huesos.append(hueso)
	var pistas := {}
	for hueso: String in huesos:
		var pista := animacion.add_track(Animation.TYPE_ROTATION_3D)
		animacion.track_set_path(pista, "%GeneralSkeleton:" + hueso)
		pistas[hueso] = pista
	var posicion := animacion.add_track(Animation.TYPE_POSITION_3D)
	animacion.track_set_path(posicion, "%GeneralSkeleton:Hips")
	for cuadro: Array in cuadros:
		var resultado := posar(esqueleto, cuadro[1])
		for hueso: String in huesos:
			animacion.rotation_track_insert_key(pistas[hueso], cuadro[0], resultado["giros"][hueso])
		# Las pistas de posición van divididas por el motion_scale del esqueleto
		# (Godot las multiplica al reproducirlas: sin esto el yeti flotaba).
		animacion.position_track_insert_key(posicion, cuadro[0], resultado["cadera"] / esqueleto.motion_scale)
	return animacion


## Los giros locales de cada hueso (como los guarda una animación) y la
## posición local de la cadera para una pose.
static func posar(esqueleto: Skeleton3D, pose: Dictionary) -> Dictionary:
	var ejes := ejes_del_cuerpo(esqueleto)
	var globales := {}
	var giros := {}
	var cadera := Vector3.ZERO
	var padre_cadera := Transform3D()
	# De los padres a los hijos.
	var pendientes: Array = Array(esqueleto.get_parentless_bones())
	while not pendientes.is_empty():
		var indice: int = pendientes.pop_front()
		pendientes.append_array(Array(esqueleto.get_bone_children(indice)))
		var nombre := esqueleto.get_bone_name(indice)
		var padre := esqueleto.get_bone_parent(indice)
		var global_padre: Transform3D = globales[padre] if padre >= 0 else Transform3D()
		var global_hueso := global_padre * esqueleto.get_bone_rest(indice)
		if nombre == "Hips":
			global_hueso.basis = Basis(ejes.x, deg_to_rad(pose.get("_inclinar", 0.0))) * global_hueso.basis
		# El torso girado sobre la columna (hombros hacia un lado): se aplica en
		# la columna, antes de su dirección, así arrastra pecho, hombros y cabeza.
		if nombre == "Spine" and pose.has("_torcer"):
			var pecho := esqueleto.find_bone("Chest")
			var columna := (global_hueso.basis * esqueleto.get_bone_rest(pecho).origin).normalized() if pecho >= 0 else ejes.y
			global_hueso.basis = Basis(columna, deg_to_rad(pose["_torcer"])) * global_hueso.basis
			global_hueso.origin += ejes * (pose.get("_cadera", Vector3.ZERO) as Vector3)
		if pose.has(nombre) and HIJO.has(nombre):
			var hijo := esqueleto.find_bone(HIJO[nombre])
			if hijo < 0 and nombre == "Chest":
				hijo = esqueleto.find_bone("Neck")
			if hijo >= 0:
				var ahora := (global_hueso.basis * esqueleto.get_bone_rest(hijo).origin).normalized()
				var quiero := (ejes * (pose[nombre] as Vector3)).normalized()
				global_hueso.basis = Basis(Quaternion(ahora, quiero)) * global_hueso.basis
		globales[indice] = global_hueso
		var local := global_padre.affine_inverse() * global_hueso
		giros[nombre] = local.basis.get_rotation_quaternion()
		if nombre == "Hips":
			cadera = local.origin
			padre_cadera = global_padre
	# Apoyado: con las piernas dobladas los pies subían (el yeti quedaba 35 cm
	# en el aire). Se baja la cadera hasta que el pie más bajo quede a la
	# altura que tiene parado en descanso.
	if pose.get("_apoyar", true):
		var bajo_descanso := INF
		var bajo_ahora := INF
		for pie in PIES:
			var i := esqueleto.find_bone(pie)
			if i >= 0:
				bajo_descanso = minf(bajo_descanso, esqueleto.get_bone_global_rest(i).origin.dot(ejes.y))
				bajo_ahora = minf(bajo_ahora, (globales[i] as Transform3D).origin.dot(ejes.y))
		if bajo_ahora < INF:
			cadera += padre_cadera.basis.inverse() * (ejes.y * (bajo_descanso - bajo_ahora))
	return {"giros": giros, "cadera": cadera}


## Los ejes del personaje en el espacio del esqueleto: la izquierda, de hombro
## a hombro; arriba, de la cadera a la cabeza; adelante, hacia donde mira.
static func ejes_del_cuerpo(esqueleto: Skeleton3D) -> Basis:
	var lugar := func(hueso: String) -> Vector3:
		return esqueleto.get_bone_global_rest(esqueleto.find_bone(hueso)).origin
	var izquierda: Vector3 = (lugar.call("LeftUpperArm") - lugar.call("RightUpperArm")).normalized()
	var arriba: Vector3 = (lugar.call("Head") - lugar.call("Hips")).normalized()
	var adelante := izquierda.cross(arriba).normalized()
	arriba = adelante.cross(izquierda).normalized()
	return Basis(izquierda, arriba, adelante)


## Una pose con los dos lados: "brazo_izq"/"pierna_izq" con direcciones para el
## lado izquierdo y lo mismo para el derecho, que se dan también en ejes del
## lado izquierdo (x hacia afuera) y se espejan. Así una pose se escribe una
## vez por lado sin pensar en signos.
static func lados(izquierdo: Dictionary, derecho: Dictionary, resto: Dictionary = {}) -> Dictionary:
	var pose := resto.duplicate()
	for hueso: String in izquierdo:
		pose["Left" + hueso] = izquierdo[hueso]
	for hueso: String in derecho:
		var v: Vector3 = derecho[hueso]
		pose["Right" + hueso] = Vector3(-v.x, v.y, v.z)
	return pose
