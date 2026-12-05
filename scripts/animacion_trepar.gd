class_name AnimacionTrepar
## La animación de trepar una roca, armada por código sobre el esqueleto de cada
## personaje (la biblioteca de animaciones no trae una de trepar; antes se usaba
## la de nadar con el cuerpo levantado: braceaba de costado y pataleaba como
## rana).
## Mirando a la roca, sube una mano y el pie del otro lado mientras la otra
## mano tira desde el pecho y la otra pierna empuja estirada; después cambia.
## Las poses se dicen como direcciones de cada hueso del brazo y de la pierna en
## el espacio del personaje (mira hacia +Z, la izquierda es +X); el resto del
## cuerpo queda en su pose de descanso, parado.

const NOMBRE := "Trepar"
## Segundos de un ciclo entero (mano derecha arriba, izquierda arriba, de nuevo).
const CICLO := 1.4
## Cuánto baja la cadera en el medio del cambio de manos. 0: el vaivén del
## cuerpo lo pone el que trepa, con el ritmo de manos y pies (ver
## Escalador.estiramiento); este, siempre igual, se veía mecánico.
const HUNDIDA := 0.0

## Hacia dónde apunta cada hueso, para el lado izquierdo (x positiva). El lado
## derecho es el espejo. "arriba": la mano estirada buscando la próxima toma y
## el pie de ese lado abajo, empujando; "abajo": la mano agarrada a la altura
## del hombro, el codo afuera y abajo, y la rodilla de ese lado subida.
const POSE := {
	"arriba": {
		"UpperArm": Vector3(0.22, 1.0, 0.22),
		"LowerArm": Vector3(0.08, 1.0, 0.3),
		"UpperLeg": Vector3(0.12, -1.0, 0.08),
		"LowerLeg": Vector3(0.04, -1.0, 0.12),
		"Foot": Vector3(0.05, -0.6, 0.8),
	},
	"abajo": {
		"UpperArm": Vector3(0.85, -0.3, 0.35),
		"LowerArm": Vector3(-0.1, 0.85, 0.55),
		"UpperLeg": Vector3(0.3, -0.5, 0.5),
		"LowerLeg": Vector3(0.05, -1.0, -0.1),
		"Foot": Vector3(0.05, -0.55, 0.85),
	},
}
const CADENA := ["UpperArm", "LowerArm", "UpperLeg", "LowerLeg", "Foot"]
## Hacia qué hueso hijo apunta cada uno (para saber su dirección de descanso).
const HIJO := {
	"UpperArm": "LowerArm", "LowerArm": "Hand", "UpperLeg": "LowerLeg", "LowerLeg": "Foot", "Foot": "Toes",
}


## Arma la animación para este esqueleto. "parado" es una animación de donde se
## toma la altura de la cadera (la de quieto).
static func crear(esqueleto: Skeleton3D, parado: Animation) -> Animation:
	var animacion := Animation.new()
	animacion.length = CICLO
	animacion.loop_mode = Animation.LOOP_LINEAR
	var cadera := esqueleto.find_bone("Hips")
	var altura := esqueleto.get_bone_rest(cadera).origin
	var pista_cadera := parado.find_track(NodePath("%GeneralSkeleton:Hips"), Animation.TYPE_POSITION_3D)
	if pista_cadera >= 0:
		altura = parado.track_get_key_value(pista_cadera, 0)
	var posicion := animacion.add_track(Animation.TYPE_POSITION_3D)
	animacion.track_set_path(posicion, "%GeneralSkeleton:Hips")
	for paso in 5:
		var t := CICLO * paso / 4.0
		# Arriba cuando una mano está estirada (0 y la mitad); abajo en el cambio.
		var baja := HUNDIDA if paso % 2 == 1 else 0.0
		animacion.position_track_insert_key(posicion, t, altura - _ejes_del_cuerpo(esqueleto).y * baja)
	# La derecha arriba al empezar, la izquierda a la mitad del ciclo.
	var poses_izquierda := ["abajo", "arriba", "abajo"]
	var poses_derecha := ["arriba", "abajo", "arriba"]
	for lado in ["Left", "Right"]:
		var poses: Array = poses_izquierda if lado == "Left" else poses_derecha
		var pistas := {}
		for hueso: String in CADENA:
			var pista := animacion.add_track(Animation.TYPE_ROTATION_3D)
			animacion.track_set_path(pista, "%GeneralSkeleton:" + lado + hueso)
			pistas[hueso] = pista
		for i in poses.size():
			var giros := _giros(esqueleto, lado, POSE[poses[i]])
			for hueso: String in CADENA:
				if giros.has(hueso):
					animacion.rotation_track_insert_key(pistas[hueso], CICLO * i / 2.0, giros[hueso])
	return animacion


## Los giros locales (como los guarda una animación) que dejan cada hueso de la
## cadena apuntando hacia donde dice la pose, de arriba hacia abajo.
static func _giros(esqueleto: Skeleton3D, lado: String, pose: Dictionary) -> Dictionary:
	var espejo := Vector3(-1, 1, 1) if lado == "Right" else Vector3.ONE
	var ejes := _ejes_del_cuerpo(esqueleto)
	var giros := {}
	var global_padre := Transform3D()
	var primero := true
	for hueso: String in CADENA:
		var indice := esqueleto.find_bone(lado + hueso)
		var hijo := esqueleto.find_bone(lado + HIJO[hueso])
		if indice < 0 or hijo < 0:
			# Brazo y pierna son cadenas aparte: al pasar a la pierna se empieza
			# de nuevo desde su padre.
			primero = true
			continue
		if primero or hueso == "UpperLeg":
			global_padre = esqueleto.get_bone_global_rest(esqueleto.get_bone_parent(indice))
			primero = false
		var descanso := esqueleto.get_bone_rest(indice)
		var global_hueso := global_padre * descanso
		var hacia_ahora := (global_hueso.basis * esqueleto.get_bone_rest(hijo).origin).normalized()
		var hacia_pose: Vector3 = (ejes * (pose[hueso] * espejo)).normalized()
		var giro := Quaternion(hacia_ahora, hacia_pose)
		global_hueso.basis = Basis(giro) * global_hueso.basis
		giros[hueso] = (global_padre.basis.inverse() * global_hueso.basis).get_rotation_quaternion()
		global_padre = global_hueso
	return giros


## Los ejes del personaje en el espacio del esqueleto (el esqueleto puede venir
## girado dentro del modelo): la izquierda, de hombro a hombro; arriba, de la
## cadera a la cabeza; adelante, hacia donde mira.
static func _ejes_del_cuerpo(esqueleto: Skeleton3D) -> Basis:
	var lugar := func(hueso: String) -> Vector3:
		return esqueleto.get_bone_global_rest(esqueleto.find_bone(hueso)).origin
	var izquierda: Vector3 = (lugar.call("LeftUpperArm") - lugar.call("RightUpperArm")).normalized()
	var arriba: Vector3 = (lugar.call("Head") - lugar.call("Hips")).normalized()
	var adelante := izquierda.cross(arriba).normalized()
	arriba = adelante.cross(izquierda).normalized()
	return Basis(izquierda, arriba, adelante)
