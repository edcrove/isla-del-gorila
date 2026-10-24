class_name ModeloAnimal
extends Node3D
## Modelo 3D de cada animal (Sketchfab, ver CREDITOS.md) y cómo se mueve.
## Cada archivo viene distinto (tamaño, hacia dónde mira, animaciones), así que acá
## se ordena todo: queda mirando hacia -Z, apoyado en el piso y del largo pedido.
##   gorila:    animaciones propias (quieto, correr, pisotón, ataque).
##   pantera:   una sola animación larga; se usan tramos (quieta, acechando, agazapada).
##   serpiente: repta por código: una onda recorre su cadena de 98 huesos.
##   cocodrilo: no tiene esqueleto; se balancea y se lanza por código.

const CARPETA := "res://assets/modelos/animales/%s/scene.gltf"
## Tramos de la animación de la pantera (en segundos).
const PANTERA_QUIETA := Vector2(0.0, 5.5)
const PANTERA_ACECHANDO := Vector2(5.5, 9.0)
const PANTERA_AGAZAPADA := Vector2(9.5, 10.5)
## El cocodrilo mira hacia -X en su archivo.
const GIRO_COCODRILO := -PI / 2.0
## La serpiente real es finita: más gruesa se ve mejor desde la cámara alta.
const GROSOR_SERPIENTE := 1.8
const COLOR_OJOS := Color(1.0, 0.85, 0.2)
const COLOR_OJOS_ENOJADO := Color(1.0, 0.1, 0.05)
## Hueso de la cabeza y dónde quedan los ojos respecto de él (adelante, arriba,
## separación entre ojos), en metros ya escalado. El cocodrilo no tiene huesos.
const OJOS := {
	"gorila": {"hueso": "Head", "adelante": 0.16, "arriba": 0.06, "separacion": 0.07},
	"pantera": {"hueso": "Head", "adelante": 0.12, "arriba": 0.04, "separacion": 0.05},
	"serpiente": {"hueso": "head_1", "adelante": 0.04, "arriba": 0.03, "separacion": 0.025},
}

var especie := ""
var _pivote: Node3D
var _modelo: Node3D
var _esqueleto: Skeleton3D
var _animaciones: AnimationPlayer
var _ojos: StandardMaterial3D
var _destello: StandardMaterial3D
var _tramo := Vector2.ZERO
var _rapidez := 0.0
var _tiempo := 0.0
var _muerto := false
var _preparando := false
var _altura_modelo := 0.0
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
		var primera := _animaciones.get_animation_list()[0]
		_animaciones.play("gorillaidle" if nombre == "gorila" else primera)
		_animaciones.advance(0.0)
	_ordenar(largo)
	_armar_ojos()
	_armar_destello()
	match especie:
		"pantera":
			_tocar_tramo(PANTERA_QUIETA)
		"serpiente":
			_animaciones.stop()
			_preparar_columna()
			_pivote.scale = Vector3(GROSOR_SERPIENTE, GROSOR_SERPIENTE, 1.0)


## Rapidez actual en metros por segundo (0 = quieto).
func mover(rapidez: float) -> void:
	_rapidez = rapidez
	if _muerto or _animaciones == null:
		return
	match especie:
		"gorila":
			if _animaciones.current_animation in ["gorillaattack", "gorillastomp"]:
				return
			if rapidez > 0.3:
				_animaciones.play("gorillarun", 0.2, rapidez / 3.0)
			else:
				_animaciones.play("gorillaidle", 0.3)
		"pantera":
			if _preparando:
				return
			if rapidez > 0.3:
				_tocar_tramo(PANTERA_ACECHANDO, clampf(rapidez / 2.0, 1.0, 3.0))
			else:
				_tocar_tramo(PANTERA_QUIETA)


## Aviso antes de atacar: ojos rojos y una pose de "me preparo".
func preparar(si: bool) -> void:
	_preparando = si
	_ojos.emission = COLOR_OJOS_ENOJADO if si else COLOR_OJOS
	if not si or _muerto:
		return
	match especie:
		"gorila":
			_animaciones.play("gorillastomp", 0.1)
		"pantera":
			_tocar_tramo(PANTERA_AGAZAPADA, 2.0)
		"cocodrilo", "serpiente":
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
	var tween := create_tween()
	tween.tween_property(_pivote, "position:z", -0.7, 0.08)
	tween.parallel().tween_property(_pivote, "rotation:x", deg_to_rad(-4.0), 0.08)
	tween.tween_property(_pivote, "position:z", 0.0, 0.2)
	tween.parallel().tween_property(_pivote, "rotation:x", 0.0, 0.2)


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


func _process(delta: float) -> void:
	_tiempo += delta
	if _tramo != Vector2.ZERO and _animaciones.current_animation_position >= _tramo.y:
		if _preparando:
			_animaciones.pause()
		else:
			_animaciones.seek(_tramo.x, true)
	if _muerto:
		return
	match especie:
		"serpiente":
			_reptar()
		"cocodrilo":
			# Camina balanceando el cuerpo de un lado a otro.
			var balanceo := sin(_tiempo * (2.0 + _rapidez * 2.5)) * deg_to_rad(4.0 + _rapidez * 2.0)
			_modelo.rotation.y = GIRO_COCODRILO + balanceo
		"pantera":
			# Al correr, el cuerpo sube y baja con cada salto.
			var salto := absf(sin(_tiempo * 9.0)) * 0.08 * clampf(_rapidez / 6.0, 0.0, 1.0)
			_modelo.position.y = _altura_modelo + salto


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
	_altura_modelo = -caja.position.y
	_modelo.position += Vector3(-caja.get_center().x, -caja.position.y, -caja.get_center().z)


## Cuánto hay que girar el archivo original para que mire hacia -Z.
## "Adelante" es de la pelvis (o la mitad del cuerpo) hacia la cabeza.
func _giro_hacia_adelante() -> float:
	if especie == "cocodrilo":
		return GIRO_COCODRILO
	var adelante := Vector3.ZERO
	if especie == "serpiente":
		adelante = _hueso("head_1") - _hueso("head.050")
	else:
		adelante = _hueso("Head") - _hueso("Pelvis")
	# Un nodo con giro "a" mira hacia (-sen a, -cos a): se deshace ese giro.
	return -atan2(-adelante.x, -adelante.z)


## Caja que ocupa el animal: con los huesos si tiene esqueleto (las mallas con
## piel informan mal su tamaño), con los vértices si no.
func _caja() -> AABB:
	var puntos := PackedVector3Array()
	if _esqueleto:
		for i in _esqueleto.get_bone_count():
			puntos.append(_esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin)
	else:
		for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
			for superficie in malla.mesh.get_surface_count():
				for vertice in malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]:
					puntos.append(malla.global_transform * vertice)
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
	var caja := _caja()
	var radio := clampf(caja.size.y * 0.025, 0.015, 0.05)
	var padre: Node3D = _pivote
	var cabeza: Vector3
	var separacion: float
	if OJOS.has(especie):
		var datos: Dictionary = OJOS[especie]
		cabeza = _pivote.to_local(_hueso(datos["hueso"]))
		cabeza += Vector3(0.0, datos["arriba"], -datos["adelante"])
		separacion = datos["separacion"]
		var sujecion := BoneAttachment3D.new()
		sujecion.bone_name = _nombre_hueso(datos["hueso"])
		_esqueleto.add_child(sujecion)
		padre = sujecion
	else:
		cabeza = Vector3(0.0, caja.end.y * 0.95, caja.position.z + caja.size.z * 0.2)
		separacion = caja.size.x * 0.15
	for lado in [-1.0, 1.0]:
		var ojo := Fabrica.esfera(radio, COLOR_OJOS)
		ojo.material_override = _ojos
		padre.add_child(ojo)
		ojo.global_transform = Transform3D(
			Basis.IDENTITY, _pivote.to_global(cabeza + Vector3(separacion * lado, 0.0, 0.0))
		)


func _nombre_hueso(parte: String) -> String:
	for i in _esqueleto.get_bone_count():
		if parte in _esqueleto.get_bone_name(i):
			return _esqueleto.get_bone_name(i)
	return _esqueleto.get_bone_name(0)


## Capa blanca encima de todo el modelo para el destello al recibir un golpe.
func _armar_destello() -> void:
	_destello = StandardMaterial3D.new()
	_destello.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destello.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destello.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		malla.material_overlay = _destello


func _tocar_tramo(tramo: Vector2, velocidad := 1.0) -> void:
	if _tramo == tramo:
		_animaciones.speed_scale = velocidad
		return
	_tramo = tramo
	_animaciones.speed_scale = velocidad
	_animaciones.play(_animaciones.get_animation_list()[0])
	_animaciones.seek(tramo.x, true)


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


func _reptar() -> void:
	var velocidad := 2.0 + _rapidez * 3.0
	var amplitud := deg_to_rad(3.0 + minf(_rapidez, 4.0) * 1.5)
	for k in _columna.size():
		var hueso := _columna[k]
		var onda := sin(k * 0.25 - _tiempo * velocidad) * amplitud
		var giro := Quaternion(_ejes_arriba[k], onda)
		# Preparándose, levanta la parte de adelante como una "S".
		if _preparando and k < 18:
			giro = Quaternion(_ejes_costado[k], deg_to_rad(-6.0)) * giro
		_esqueleto.set_bone_pose_rotation(hueso, _esqueleto.get_bone_rest(hueso).basis.get_rotation_quaternion() * giro)
