class_name ModeloElefante
extends Node3D
## El elefante de la sabana: modelo hecho con Tripo desde las vistas de
## arte-concepto/nivel-3/tripo/elefante_*.png, con el esqueleto cuadrúpedo de
## Tripo (38 huesos) y a 3,4 m de alto (ver PLAN_NIVEL_3.md). Mira hacia -Z.
## Como los otros animales de la sabana, se mueve por código: las patas
## balancean al andar, la trompa (seis huesos) se mece, las orejas aletean y
## la cola se mueve. Poses de chorro (trompa arriba), tronco (trompa con un
## tronco sobre la cabeza), pisotón (se para en dos patas) y furia (orejas
## abiertas).
## El rig de Tripo nombra mal algunas cadenas (la trompa termina en
## "0_Right_Limb", la cola en "1_Left_Limb"): las listas de abajo dicen qué
## es cada hueso, comprobado en Blender el 7/12.

const MODELO := "res://assets/modelos/animales/elefante/elefante.glb"
## Alto a la cruz, en metros (la cabeza llega a 3,4).
const ALTO := 3.2
## Metros que avanza en un ciclo de pasos.
const PASO := 2.4
## Patas: del hombro o la cadera al pie. "adelante" dobla la rodilla al revés.
const PATAS := [
	{"huesos": ["0_Left_Limb_0", "0_Left_Limb_1", "0_Left_Limb_2"], "adelante": true, "fase": 0.25},
	{"huesos": ["1_Right_Limb_0", "1_Right_Limb_1", "1_Right_Limb_2"], "adelante": true, "fase": 0.75},
	{"huesos": ["bone_27", "bone_28", "bone_29"], "adelante": false, "fase": 0.0},
	{"huesos": ["bone_30", "bone_31", "bone_32"], "adelante": false, "fase": 0.5},
]
const TROMPA := ["Head_2", "Head_3", "Head_4", "0_Right_Limb_0", "0_Right_Limb_1", "0_Right_Limb_2"]
const OREJAS := [["bone_23", "bone_24"], ["bone_20", "bone_21"]]
const COLA := ["bone_33", "bone_34", "1_Left_Limb_0", "1_Left_Limb_1", "1_Left_Limb_2"]
## La cabeza cabecea con Head_1 (Head_0 sostiene también las patas de
## adelante).
const CABEZA := "Head_1"
## Hacia dónde enrosca la trompa un giro positivo (se comprobó mirándola).
const SIGNO_TROMPA := 1.0
const SIGNO_OREJAS := -1.0

enum Pose { NORMAL, CHORRO, TRONCO, PISOTON, CARGA, MUERTO }

var pose := Pose.NORMAL
var _cadera: Node3D
var _modelo: Node3D
var _esqueleto: Skeleton3D
var _patas: Array[Dictionary] = []
var _trompa: Array[Dictionary] = []
var _orejas: Array[Array] = []
var _cola: Array[Dictionary] = []
var _cabeza := {}
var _tronco_en_la_trompa: Node3D
var _destello: StandardMaterial3D
var _mallas: Array[MeshInstance3D] = []
var _rapidez := 0.0
var _ciclo := 0.0
var _parado := 0.0
var _furia := 0.0
var _levanta := 0.0
var _curva := 0.0
var _muerto := false


func _ready() -> void:
	_destello = StandardMaterial3D.new()
	_destello.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destello.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destello.albedo_color = Color(1, 1, 1, 0)
	# El cuerpo gira sobre las patas de atrás al pararse en dos patas.
	_cadera = Node3D.new()
	_cadera.position = Vector3(0.0, 2.0, 1.3)
	add_child(_cadera)
	var cuerpo := Node3D.new()
	cuerpo.position = -_cadera.position
	_cadera.add_child(cuerpo)
	_modelo = (load(MODELO) as PackedScene).instantiate()
	cuerpo.add_child(_modelo)
	_esqueleto = _modelo.find_children("*", "Skeleton3D", true, false)[0]
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		_mallas.append(malla)
	# Mira hacia -Z: de la raíz a la cabeza. Centrado y con las patas en el piso.
	var adelante := _origen(CABEZA) - _origen("Root")
	_modelo.rotation.y = -atan2(-adelante.x, -adelante.z)
	var caja := _caja_de_la_malla(cuerpo)
	_modelo.position += Vector3(-caja.get_center().x, -caja.position.y, -caja.get_center().z)
	# La cadera queda sobre las patas de atrás.
	var atras := cuerpo.to_local(_origen("bone_27").lerp(_origen("bone_30"), 0.5))
	_cadera.position = Vector3(0.0, atras.y, atras.z)
	cuerpo.position = -_cadera.position
	_preparar_huesos()
	_armar_tronco()


func _hueso(nombre: String) -> int:
	for i in _esqueleto.get_bone_count():
		var suyo := _esqueleto.get_bone_name(i)
		# Godot cambia el "::" de "tripo::Root" por "_".
		if suyo == nombre or suyo.ends_with(":" + nombre) or suyo.ends_with("_" + nombre):
			return i
	push_error("elefante: no hay hueso %s" % nombre)
	return -1


## Dónde está un hueso en reposo, en el mundo.
func _origen(nombre: String) -> Vector3:
	return _esqueleto.global_transform * _esqueleto.get_bone_global_rest(_hueso(nombre)).origin


func _caja_de_la_malla(espacio: Node3D) -> AABB:
	var caja := AABB()
	var primera := true
	var a_espacio := espacio.global_transform.affine_inverse()
	for malla in _mallas:
		var suya := a_espacio * malla.global_transform * malla.get_aabb()
		caja = suya if primera else caja.merge(suya)
		primera = false
	return caja


## Un hueso listo para girar: su índice, su giro en reposo y los ejes del
## modelo (de costado y hacia arriba) vistos desde él.
func _preparado(nombre: String) -> Dictionary:
	var i := _hueso(nombre)
	var a_esqueleto := _esqueleto.global_basis.inverse()
	var al_hueso := _esqueleto.get_bone_global_rest(i).basis.orthonormalized().inverse()
	return {
		"i": i,
		"reposo": _esqueleto.get_bone_rest(i).basis.get_rotation_quaternion(),
		"costado": (al_hueso * (a_esqueleto * _modelo.get_parent().global_basis.x)).normalized(),
		"arriba": (al_hueso * (a_esqueleto * _modelo.get_parent().global_basis.y)).normalized(),
	}


func _preparar_huesos() -> void:
	for pata: Dictionary in PATAS:
		var huesos: Array[Dictionary] = []
		for nombre: String in pata["huesos"]:
			huesos.append(_preparado(nombre))
		_patas.append({"huesos": huesos, "adelante": pata["adelante"], "fase": pata["fase"]})
	for nombre: String in TROMPA:
		_trompa.append(_preparado(nombre))
	for oreja: Array in OREJAS:
		var huesos: Array[Dictionary] = []
		for nombre: String in oreja:
			huesos.append(_preparado(nombre))
		_orejas.append(huesos)
	for nombre: String in COLA:
		_cola.append(_preparado(nombre))
	_cabeza = _preparado(CABEZA)


func _girar(hueso: Dictionary, eje: String, angulo: float) -> void:
	_esqueleto.set_bone_pose_rotation(hueso["i"], hueso["reposo"] * Quaternion(hueso[eje], angulo))


## El tronco que levanta: cuelga de la punta de la trompa y se mantiene
## acostado de costado.
func _armar_tronco() -> void:
	var sujecion := BoneAttachment3D.new()
	sujecion.bone_name = _esqueleto.get_bone_name(_trompa[-1]["i"])
	_esqueleto.add_child(sujecion)
	_tronco_en_la_trompa = Node3D.new()
	sujecion.add_child(_tronco_en_la_trompa)
	var tronco := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 0.26
	cilindro.bottom_radius = 0.26
	cilindro.height = 2.6
	tronco.mesh = cilindro
	tronco.material_override = Fabrica.material_textura("corteza", 0.6, Color(0.6, 0.5, 0.42))
	tronco.rotation.z = PI / 2.0
	_tronco_en_la_trompa.add_child(tronco)
	_tronco_en_la_trompa.visible = false


## Rapidez en m/s, para el paso.
func mover(rapidez: float) -> void:
	_rapidez = rapidez


## Dónde está la punta de la trompa (de ahí sale el chorro o el tronco).
func punta_de_la_trompa() -> Vector3:
	var ultimo: int = _trompa[-1]["i"]
	var pose_global := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(ultimo)
	return pose_global.origin + pose_global.basis.y.normalized() * 0.3


func mostrar_tronco(si: bool) -> void:
	_tronco_en_la_trompa.visible = si


func destello() -> void:
	_destello.albedo_color.a = 0.55
	for malla in _mallas:
		malla.material_overlay = _destello
	var tween := create_tween()
	tween.tween_property(_destello, "albedo_color:a", 0.0, 0.25)
	tween.tween_callback(func() -> void:
		for malla in _mallas:
			if is_instance_valid(malla):
				malla.material_overlay = null
	)


func enfurecer() -> void:
	_furia = 1.0


func morir() -> void:
	_muerto = true
	pose = Pose.MUERTO
	mostrar_tronco(false)
	var tween := create_tween()
	tween.tween_property(self, "rotation:z", PI / 2.0, 1.2).set_trans(Tween.TRANS_BOUNCE)
	tween.parallel().tween_property(self, "position:y", 1.2, 1.2)


func _process(delta: float) -> void:
	if _muerto or _esqueleto == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	_ciclo = fposmod(_ciclo + _rapidez * delta / PASO, 1.0)
	var fuerza := clampf(_rapidez / 1.5, 0.0, 1.0)
	_parado = move_toward(_parado, 1.0 if pose == Pose.PISOTON else 0.0, delta * 2.5)
	_cadera.rotation.x = deg_to_rad(28.0) * _parado
	for pata in _patas:
		var angulo := TAU * (_ciclo + float(pata["fase"]))
		var balanceo := 0.3 * fuerza * sin(angulo)
		var levanta := 0.45 * fuerza * maxf(cos(angulo), 0.0)
		var huesos: Array = pata["huesos"]
		var adelante: bool = pata["adelante"]
		if adelante:
			# Paradas en dos patas, las de adelante se levantan y doblan.
			balanceo += -0.5 * _parado
			levanta += 0.7 * _parado
		_girar(huesos[0], "costado", balanceo)
		_girar(huesos[1], "costado", -levanta if adelante else levanta * 0.6)
		_girar(huesos[2], "costado", levanta * 0.5 if adelante else -levanta)
	# La trompa: colgando y meciéndose; arriba para el chorro y el tronco;
	# hacia adelante en la carga.
	var levanta_trompa := 0.0
	var curva := 0.0
	match pose:
		Pose.CHORRO:
			levanta_trompa = 0.32
		Pose.TRONCO:
			levanta_trompa = 0.62
			curva = 0.4
		Pose.CARGA:
			levanta_trompa = 0.12
		Pose.PISOTON:
			levanta_trompa = 0.4
	_levanta = lerpf(_levanta, levanta_trompa, minf(delta * 5.0, 1.0))
	_curva = lerpf(_curva, curva, minf(delta * 5.0, 1.0))
	for k in _trompa.size():
		var meneo := sin(t * 1.3 - k * 0.45) * 0.06 * maxf(1.0 - _levanta * 2.0, 0.2)
		var doblez := SIGNO_TROMPA * (_levanta + _curva * float(k) / _trompa.size())
		var hueso: Dictionary = _trompa[k]
		_esqueleto.set_bone_pose_rotation(
			hueso["i"], hueso["reposo"] * Quaternion(hueso["costado"], doblez) * Quaternion(hueso["arriba"], meneo)
		)
	# Orejas: se abren con la furia y aletean despacio.
	_furia = move_toward(_furia, 1.0 if pose in [Pose.CARGA, Pose.PISOTON] else 0.0, delta * 2.0)
	for k in _orejas.size():
		var lado := 1.0 if k == 0 else -1.0
		var abre := SIGNO_OREJAS * lado * (0.1 + 0.6 * _furia + 0.08 * sin(t * 2.0 + k))
		_girar(_orejas[k][0], "arriba", abre)
		_girar(_orejas[k][1], "arriba", abre * 0.4)
	for k in _cola.size():
		_girar(_cola[k], "costado", sin(t * 2.4 - k * 0.5) * 0.12)
	_girar(_cabeza, "costado", -0.12 * _parado + 0.03 * sin(TAU * _ciclo * 2.0) * fuerza)
	# El tronco va acostado de costado, sobre la cabeza.
	if _tronco_en_la_trompa.visible:
		_tronco_en_la_trompa.global_basis = global_basis
