class_name ModeloAnimal
extends Node3D
## Modelo 3D de cada animal (Sketchfab, ver CREDITOS.md) y cómo se mueve.
## Cada archivo viene distinto (tamaño, hacia dónde mira, animaciones), así que acá
## se ordena todo: queda mirando hacia -Z, apoyado en el piso y del largo pedido.
##   gorila y cocodrilo: animaciones propias (quieto, correr, pisotón, ataque),
##              del mismo autor y con los mismos nombres.
##   pantera:   animaciones propias (quieta, caminar, correr, zarpazo); es un tigre
##              con el pelaje oscurecido (pantera negra).
##   serpiente: repta por código: una onda recorre su cadena de 98 huesos.

const CARPETA := "res://assets/modelos/animales/%s/scene.gltf"
## Huesos para saber hacia dónde mira cada archivo: de la pelvis (o la mitad
## del cuerpo) a la cabeza.
const HUESOS_FRENTE := {
	"gorila": ["Head", "Pelvis"],
	"pantera": ["head1_head", "Pelvis"],
	"cocodrilo": ["Bip01 Head", "Bip01 Pelvis"],
	"serpiente": ["head_1", "head.050"],
}
## Pantera: color que tiñe el pelaje del tigre y rapidez (m/s) a la que sus
## animaciones de caminar y correr avanzan sin patinar, ya escalada a 2 m.
const COLOR_PANTERA := Color(0.11, 0.1, 0.1)
const PANTERA_PASO_CAMINAR := 0.45
const PANTERA_PASO_CORRER := 4.7
## Gorila y cocodrilo: prefijo de sus animaciones ("gorillarun", "crocodileidle"...)
## y rapidez (m/s) a la que la de correr avanza sin patinar.
const PREFIJO := {"gorila": "gorilla", "cocodrilo": "crocodile"}
## (El cocodrilo daría pasos de 0,9 m/s: se lo apura un poco y patina menos
## que si fuera a su rapidez real, que se vería frenético.)
const PASO_CORRER := {"gorila": 3.0, "cocodrilo": 1.3}
## La serpiente real es finita: más gruesa se ve mejor desde la cámara alta.
const GROSOR_SERPIENTE := 1.8
## Onda de la serpiente: cuánto cambia de un hueso al siguiente (98 huesos en
## 2,4 m dan una onda de 1 m) y cuánto avanza la fase por metro recorrido.
const PASO_ONDA := 0.154
const ONDA_POR_METRO := PASO_ONDA / (2.4 / 98.0)
const COLOR_OJOS := Color(1.0, 0.85, 0.2)
const COLOR_OJOS_ENOJADO := Color(1.0, 0.1, 0.05)
## Hueso de la cabeza y dónde quedan los ojos respecto de él (adelante, arriba,
## separación entre ojos), en metros ya escalado.
## La serpiente tiene la cabeza de 4,5 cm de ancho: ojos chicos, a los costados
## y a ras de la piel (sin el radio fijo serían bolas saltonas).
const OJOS := {
	"gorila": {"hueso": "Head", "adelante": 0.16, "arriba": 0.06, "separacion": 0.07},
	"pantera": {"hueso": "head1_head", "adelante": 0.215, "arriba": 0.07, "separacion": 0.06},
	"cocodrilo":
	{"hueso": "Bip01 Head", "adelante": 0.12, "arriba": 0.165, "separacion": 0.095, "radio": 0.02},
	"serpiente":
	{"hueso": "head_1", "adelante": 0.035, "arriba": 0.0, "separacion": 0.016, "radio": 0.0055},
}

var especie := ""
var _pivote: Node3D
var _modelo: Node3D
var _esqueleto: Skeleton3D
var _animaciones: AnimationPlayer
var _ojos: StandardMaterial3D
var _destello: StandardMaterial3D
var _rapidez := 0.0
var _fase := 0.0
var _muerto := false
var _preparando := false
## Serpiente: huesos de la columna (de la cabeza a la cola) y su eje "arriba".
var _columna: Array[int] = []
var _ejes_arriba: Array[Vector3] = []
var _ejes_costado: Array[Vector3] = []


## "largo" es el largo del animal en metros (en el gorila, el alto).
func armar(nombre: String, largo: float) -> void:
	especie = nombre
	_pivote = Node3D.new()
	add_child(_pivote)
	_modelo = load(CARPETA % nombre).instantiate()
	_pivote.add_child(_modelo)
	var esqueletos := _modelo.find_children("*", "Skeleton3D", true, false)
	_esqueleto = esqueletos[0] if not esqueletos.is_empty() else null
	_animaciones = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _animaciones:
		var quieto: String = "Idle" if nombre == "pantera" else PREFIJO.get(nombre, "") + "idle"
		if not _animaciones.has_animation(quieto):
			quieto = _animaciones.get_animation_list()[0]
		_animaciones.play(quieto)
		_animaciones.advance(0.0)
	_ordenar(largo)
	_armar_ojos()
	_armar_destello()
	match especie:
		"pantera":
			_oscurecer_pelaje()
			_repetir(["Idle", "Walk", "Run"])
		"cocodrilo":
			_repetir(["crocodileidle", "crocodilerun"])
		"serpiente":
			_animaciones.stop()
			# Se apoya en el piso por un hueso raíz suelto: la columna quedaba
			# 22 cm en el aire. Se baja hasta que la panza toque el suelo.
			_modelo.position.y -= _pivote.to_local(_hueso("head_1")).y - 0.03
			_preparar_columna()
			_pivote.scale = Vector3(GROSOR_SERPIENTE, GROSOR_SERPIENTE, 1.0)


## Rapidez actual en metros por segundo (0 = quieto, negativa = para atrás).
func mover(rapidez: float) -> void:
	_rapidez = rapidez
	if _muerto or _animaciones == null:
		return
	match especie:
		"gorila", "cocodrilo":
			var prefijo: String = PREFIJO[especie]
			if _animaciones.current_animation in [prefijo + "attack", prefijo + "stomp"]:
				return
			if absf(rapidez) > 0.3:
				_animaciones.play(prefijo + "run", 0.2, rapidez / PASO_CORRER[especie])
			else:
				_animaciones.play(prefijo + "idle", 0.3)
		"pantera":
			if _preparando or _animaciones.current_animation == "Attack":
				return
			# Camina o corre según la rapidez, y ajusta el paso para no patinar.
			if rapidez > PANTERA_PASO_CAMINAR * 2.0:
				_animaciones.play("Run", 0.2, rapidez / PANTERA_PASO_CORRER)
			elif rapidez > 0.3:
				_animaciones.play("Walk", 0.2, rapidez / PANTERA_PASO_CAMINAR)
			elif rapidez < -0.3:
				# Retrocede caminando para atrás (sin pasarse de rápido).
				_animaciones.play("Walk", 0.2, maxf(rapidez / PANTERA_PASO_CAMINAR, -3.0))
			else:
				_animaciones.play("Idle", 0.3)


## Aviso antes de atacar: ojos rojos y una pose de "me preparo".
func preparar(si: bool) -> void:
	_preparando = si
	_ojos.emission = COLOR_OJOS_ENOJADO if si else COLOR_OJOS
	_ojos.albedo_color = _ojos.emission
	if not si or _muerto:
		return
	match especie:
		"gorila", "cocodrilo":
			_animaciones.play(PREFIJO[especie] + "stomp", 0.1)
		"pantera":
			# Se agazapa: baja la cabeza y echa el cuerpo para atrás.
			_animaciones.play("Idle", 0.15)
			var tween := create_tween()
			tween.tween_property(_pivote, "position:y", -0.12, 0.2)
			tween.parallel().tween_property(_pivote, "position:z", 0.2, 0.2)
		"serpiente":
			var tween := create_tween()
			tween.tween_property(_pivote, "rotation:x", deg_to_rad(8.0), 0.2)


## Mordida, zarpazo o golpe: se lanza hacia adelante y vuelve.
func atacar() -> void:
	preparar(false)
	if _muerto:
		return
	if especie == "gorila":
		_animaciones.play("gorillaattack", 0.05, 0.6)
		_animaciones.queue("gorillaidle")
		return
	if especie == "cocodrilo":
		_animaciones.play("crocodileattack", 0.05)
		_animaciones.queue("crocodileidle")
	if especie == "pantera":
		_animaciones.play("Attack", 0.05, 1.6)
		_animaciones.queue("Idle")
	var tween := create_tween()
	tween.tween_property(_pivote, "position:z", -0.7, 0.08)
	tween.parallel().tween_property(_pivote, "rotation:x", deg_to_rad(-4.0), 0.08)
	tween.tween_property(_pivote, "position:z", 0.0, 0.2)
	tween.parallel().tween_property(_pivote, "rotation:x", 0.0, 0.2)
	tween.parallel().tween_property(_pivote, "position:y", 0.0, 0.2)


## El gorila golpea el piso (se usa al despertar y al enfurecerse).
func pisoton() -> void:
	if especie == "gorila" and not _muerto:
		_animaciones.play("gorillastomp", 0.1)
		_animaciones.queue("gorillastomp")
		_animaciones.queue("gorillaidle")


func destello() -> void:
	_destello.albedo_color.a = 0.6
	create_tween().tween_property(_destello, "albedo_color:a", 0.0, 0.25)


## Cae de costado (el cocodrilo y la serpiente quedan panza arriba).
func morir() -> void:
	_muerto = true
	_ojos.emission_enabled = false
	if _animaciones and especie != "serpiente":
		_animaciones.pause()
	var giro := PI if especie in ["cocodrilo", "serpiente"] else PI / 2.0
	var tween := create_tween()
	tween.tween_property(_pivote, "rotation:z", giro, 0.5).set_trans(Tween.TRANS_BOUNCE)


func _process(_delta: float) -> void:
	if especie == "serpiente" and not _muerto:
		_reptar()


# --- Armado -------------------------------------------------------------------


## Gira el modelo para que mire hacia -Z, lo escala al largo pedido y lo
## apoya en el piso, centrado.
func _ordenar(largo: float) -> void:
	_modelo.rotation.y = _giro_hacia_adelante()
	var caja := _caja()
	var medida := caja.size.y if especie == "gorila" else caja.size.z
	var escala := largo / maxf(medida, 0.0001)
	_modelo.scale *= escala
	caja = _caja()
	var centro_x := caja.get_center().x
	# La pantera tiene huesos auxiliares (pisadas) corridos a un costado: se
	# centra por la columna.
	if especie == "pantera":
		centro_x = _pivote.to_local(_hueso("Pelvis")).x
	_modelo.position += Vector3(-centro_x, -caja.position.y, -caja.get_center().z)


## Cuánto hay que girar el archivo original para que mire hacia -Z.
## "Adelante" es de la pelvis (o la mitad del cuerpo) hacia la cabeza.
func _giro_hacia_adelante() -> float:
	var huesos: Array = HUESOS_FRENTE[especie]
	var adelante := _hueso(huesos[0]) - _hueso(huesos[1])
	# Un nodo con giro "a" mira hacia (-sen a, -cos a): se deshace ese giro.
	return -atan2(-adelante.x, -adelante.z)


## Caja que ocupa el animal, medida con los huesos (las mallas con piel
## informan mal su tamaño).
func _caja() -> AABB:
	var puntos := PackedVector3Array()
	for i in _esqueleto.get_bone_count():
		puntos.append(_esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin)
	var caja := AABB(puntos[0], Vector3.ZERO)
	for punto in puntos:
		caja = caja.expand(punto)
	return _pivote.global_transform.affine_inverse() * caja


func _hueso(parte: String) -> Vector3:
	for i in _esqueleto.get_bone_count():
		if _esqueleto.get_bone_name(i).begins_with(parte) or parte in _esqueleto.get_bone_name(i):
			return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin
	push_error("%s: no hay hueso %s" % [especie, parte])
	return Vector3.ZERO


## Ojos que brillan en la oscuridad (y se ponen rojos antes de atacar). Van
## pegados al hueso de la cabeza, así siguen sus movimientos.
func _armar_ojos() -> void:
	_ojos = Fabrica.material(COLOR_OJOS, 4.0)
	var datos: Dictionary = OJOS[especie]
	var radio: float = datos.get("radio", clampf(_caja().size.y * 0.025, 0.015, 0.05))
	var cabeza := _pivote.to_local(_hueso(datos["hueso"]))
	cabeza += Vector3(0.0, datos["arriba"], -datos["adelante"])
	var separacion: float = datos["separacion"]
	var sujecion := BoneAttachment3D.new()
	sujecion.bone_name = _nombre_hueso(datos["hueso"])
	_esqueleto.add_child(sujecion)
	for lado in [-1.0, 1.0]:
		var ojo := Fabrica.esfera(radio, COLOR_OJOS)
		ojo.material_override = _ojos
		sujecion.add_child(ojo)
		ojo.global_transform = Transform3D(
			Basis.IDENTITY, _pivote.to_global(cabeza + Vector3(separacion * lado, 0.0, 0.0))
		)


func _nombre_hueso(parte: String) -> String:
	for i in _esqueleto.get_bone_count():
		if parte in _esqueleto.get_bone_name(i):
			return _esqueleto.get_bone_name(i)
	return _esqueleto.get_bone_name(0)


func _repetir(animaciones: Array) -> void:
	for animacion in animaciones:
		_animaciones.get_animation(animacion).loop_mode = Animation.LOOP_LINEAR


## El tigre pasa a pantera negra: el pelaje se tiñe casi negro (las rayas
## apenas se notan, como las manchas de una pantera de verdad). El material es
## el mismo para todas las panteras, así que se tiñe el original.
func _oscurecer_pelaje() -> void:
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			(malla.get_active_material(superficie) as StandardMaterial3D).albedo_color = COLOR_PANTERA


## Capa blanca encima de todo el modelo para el destello al recibir un golpe.
func _armar_destello() -> void:
	_destello = StandardMaterial3D.new()
	_destello.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destello.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destello.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		malla.material_overlay = _destello


# --- Serpiente ----------------------------------------------------------------


## Para cada hueso de la columna, sus ejes "arriba" y "costado" en su propio
## espacio: así la onda dobla el cuerpo de lado (y el ataque lo levanta).
func _preparar_columna() -> void:
	for i in range(1, 99):
		var hueso := _esqueleto.find_bone("head.%03d" % i)
		if hueso == -1:
			hueso = _buscar_prefijo("head.%03d_" % i)
		if hueso == -1:
			continue
		_columna.append(hueso)
		var base := (_esqueleto.global_transform * _esqueleto.get_bone_global_rest(hueso)).basis
		var inversa := base.orthonormalized().inverse()
		_ejes_arriba.append((inversa * Vector3.UP).normalized())
		_ejes_costado.append((inversa * _pivote.global_basis.x).normalized())


func _buscar_prefijo(prefijo: String) -> int:
	for i in _esqueleto.get_bone_count():
		if _esqueleto.get_bone_name(i).begins_with(prefijo):
			return i
	return -1


## Ondulación lateral: las ondas van de la cabeza a la cola a la misma rapidez
## con la que avanza, así el cuerpo sigue un camino en vez de patinar. La
## cabeza se mueve menos (las serpientes la mantienen apuntando adelante).
func _reptar() -> void:
	_fase += get_process_delta_time() * (1.5 + _rapidez * ONDA_POR_METRO)
	var amplitud := deg_to_rad(2.0 + minf(absf(_rapidez), 1.0) * 4.0)
	for k in _columna.size():
		var hueso := _columna[k]
		var cabeza := clampf(k / 10.0, 0.3, 1.0)
		var onda := sin(k * PASO_ONDA - _fase) * amplitud * cabeza
		var giro := Quaternion(_ejes_arriba[k], onda)
		# Preparándose, levanta la parte de adelante como una "S".
		if _preparando and k < 18:
			giro = Quaternion(_ejes_costado[k], deg_to_rad(-6.0)) * giro
		_esqueleto.set_bone_pose_rotation(hueso, _esqueleto.get_bone_rest(hueso).basis.get_rotation_quaternion() * giro)
