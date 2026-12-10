class_name ModeloElefante
extends Node3D
## El elefante de la sabana: modelo hecho con Tripo desde las vistas de
## arte-concepto/nivel-3/tripo/elefante_*.png, con el esqueleto cuadrúpedo de
## Tripo (38 huesos) y a 3,4 m de alto, agrandado un 20 % (ver ESCALA). Mira hacia -Z.
## Como los otros animales de la sabana, se mueve por código: las patas
## balancean al andar, la trompa (seis huesos) se mece, las orejas aletean, la
## cola se mueve y parado cambia el peso de pata. Poses (ver Pose): chorro
## (trompa apuntando), agarrar (baja la cabeza y enrosca la punta de la trompa
## en un tronco del piso), tronco (lo levanta sobre la cabeza), tirar
## (revolea la cabeza para adelante y lo suelta), pisotón (se para en dos
## patas), amenaza (orejas abiertas, trompa arriba barritando, sacude la
## cabeza y pisa fuerte con una pata), carga (cabeza baja, colmillos
## adelante, orejas pegadas) y estocada (echa la cabeza atrás y la revolea
## de abajo para arriba con los colmillos).
## El rig de Tripo nombra mal algunas cadenas (la trompa termina en
## "0_Right_Limb", la cola en "1_Left_Limb"): las listas de abajo dicen qué
## es cada hueso, comprobado en Blender el 7/12.

const MODELO := "res://assets/modelos/animales/elefante/elefante.glb"
## Alto a la cruz, en metros (la cabeza llega a 3,4), del modelo sin agrandar.
const ALTO := 3.2
## Cuánto se agranda (Ed, 9/12): queda a 3,84 m a la cruz. Las medidas de
## abajo (paso, largos de las patas) son del modelo sin agrandar; la rapidez
## que recibe se divide por esto, así el pie sigue clavado.
const ESCALA := 1.2
## Metros que avanza en un ciclo de pasos (las cuatro patas dan un paso),
## andando y corriendo: corriendo el paso se alarga y las patas van más
## rápido, pero no tanto (Hutchinson y otros 2006, 2400 zancadas filmadas).
const PASO := 2.7
const PASO_CORRIENDO := 5.2
## Andar pesado: cada pata pasa el 68 % del ciclo apoyada (los elefantes
## nunca tienen menos de dos patas en el piso) y la levanta rápido y poco.
## Corriendo baja a 42 % adelante y 39 % atrás: las de atrás quedan un
## momento las dos en el aire, pero nunca las cuatro.
const APOYO := 0.68
const APOYO_CORRIENDO_ADELANTE := 0.42
const APOYO_CORRIENDO_ATRAS := 0.39
## Desde qué rapidez (m/s) empieza a correr y a cuál corre del todo.
const EMPIEZA_A_CORRER := 2.2
const CORRE := 8.0
## Orden de las pisadas, siempre igual (secuencia lateral): atrás izquierda,
## adelante izquierda, atrás derecha, adelante derecha. La de adelante pisa
## 18 % del ciclo después de la de atrás de su lado andando y 25 % corriendo
## (las cuatro pisadas parejas).
const DESFASE := 0.18
const DESFASE_CORRIENDO := 0.25
## Cuánto baja el cuerpo por las patas abiertas: la mitad de lo que daría
## una pata rígida (la otra mitad la absorbe el pie, que rueda sobre la punta).
const VAIVEN := 0.5
## Cuánto más se hunde en cada pisada corriendo y cuánto se mece de lado
## (grados).
const HUNDE := 0.06
## Metros de la cadera al hombro (del esqueleto).
const DE_CADERA_A_HOMBRO := 2.16
const MECE := 2.4
## Alto de la cadera y del hombro sobre el piso (del esqueleto, medido el
## 8/12): con eso el ángulo de la pata deja el pie clavado mientras apoya.
const LARGO_ADELANTE := 1.99
const LARGO_ATRAS := 2.36

## Cada vez que apoya una pata de adelante andando (para el ruido y el
## polvo): el punto del pie en el mundo.
signal pisa(donde: Vector3)
## Patas: del hombro o la cadera al pie. "adelante" dobla la rodilla al revés.
## El lado se comprobó en el esqueleto el 9/12 (la izquierda queda en -X).
const PATAS := [
	{"huesos": ["0_Left_Limb_0", "0_Left_Limb_1", "0_Left_Limb_2"], "adelante": true, "izquierda": true},
	{"huesos": ["1_Right_Limb_0", "1_Right_Limb_1", "1_Right_Limb_2"], "adelante": true, "izquierda": false},
	{"huesos": ["bone_27", "bone_28", "bone_29"], "adelante": false, "izquierda": true},
	{"huesos": ["bone_30", "bone_31", "bone_32"], "adelante": false, "izquierda": false},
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
const SIGNO_COLA := 1.0

enum Pose { NORMAL, CHORRO, AGARRAR, TRONCO, TIRAR, PISOTON, AMENAZA, CARGA, ESTOCADA, MUERTO }

## En la amenaza: cuándo levanta la pata y cuándo pisa (segundos desde que
## empieza la pose; Elefante hace el polvo y el ruido en PISA_AMENAZA).
const LEVANTA_AMENAZA := 1.05
const PISA_AMENAZA := 1.45
## En la estocada, cuándo revolea la cabeza (y cuánto dura el revoleo).
const REVOLEA_ESTOCADA := 0.55
const DURA_REVOLEO := 0.3

var pose := Pose.NORMAL:
	set(nueva):
		if nueva != pose:
			_en_pose = 0.0
		pose = nueva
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
var _giro := 0.0
## De 0 (parado, patas juntas) a 1 (andando con el paso entero).
var _andar := 0.0
## De 0 (andando) a 1 (corriendo del todo).
var _corre := 0.0
## Cuándo pisa la de adelante izquierda en el ciclo (la de atrás izquierda
## pisa en 0).
var _desfase := DESFASE
var _fases_antes: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _cadera_base := Vector3.ZERO
var _caida_adelante := 0.0
var _caida_atras := 0.0
var _parado := 0.0
var _furia := 0.0
var _levanta := 0.0
var _curva := 0.0
var _muerto := false
var _en_pose := 0.0
var _cabeceo := 0.0
var _orejas_abren := 0.0


func _ready() -> void:
	scale = Vector3.ONE * ESCALA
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
	_cadera_base = _cadera.position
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
		_patas.append({"huesos": huesos, "adelante": pata["adelante"], "izquierda": pata["izquierda"]})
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
	_tronco_en_la_trompa.add_child(ProyectilElefante.malla_tronco())
	# Del mismo tamaño que el que tira.
	_tronco_en_la_trompa.scale = Vector3.ONE / ESCALA
	_tronco_en_la_trompa.visible = false


## Rapidez en m/s, para el paso.
## avance: metros por segundo para donde mira (negativo, para atrás); giro:
## radianes por segundo (gira dando pasos, nunca sobre su eje).
func mover(avance: float, giro := 0.0) -> void:
	_rapidez = avance / ESCALA
	_giro = giro


## Dónde está la punta de la trompa (de ahí sale el chorro o el tronco).
func punta_de_la_trompa() -> Vector3:
	var ultimo: int = _trompa[-1]["i"]
	var pose_global := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(ultimo)
	return pose_global.origin + pose_global.basis.y.normalized() * 0.3


func mostrar_tronco(si: bool) -> void:
	_tronco_en_la_trompa.visible = si


## Dónde está el tronco que tiene en la trompa (para soltarlo de ahí).
func tronco_en_la_trompa() -> Transform3D:
	return _tronco_en_la_trompa.global_transform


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
	_en_pose += delta
	# Para girar parado da pasitos con las de adelante: el ciclo corre igual.
	var pasos := _rapidez
	if absf(pasos) < absf(_giro) * 1.6:
		pasos = absf(_giro) * 1.6 * (1.0 if pasos >= 0.0 else -1.0)
	_corre = smoothstep(EMPIEZA_A_CORRER, CORRE, absf(pasos))
	_desfase = lerpf(DESFASE, DESFASE_CORRIENDO, _corre)
	var paso := lerpf(PASO, PASO_CORRIENDO, smoothstep(EMPIEZA_A_CORRER, 11.0, absf(pasos)))
	_ciclo = fposmod(_ciclo + pasos * delta / paso, 1.0)
	var anda := absf(pasos) > 0.15
	# Arranca y se acomoda de a poco: parado, junta las patas.
	_andar = move_toward(_andar, clampf(absf(pasos) / 1.2, 0.0, 1.0) if anda else 0.0, delta * 1.4)
	var fuerza := _andar
	var quieto := 1.0 - fuerza
	_parado = move_toward(_parado, 1.0 if pose == Pose.PISOTON else 0.0, delta * 2.5)
	_patas_(delta, fuerza, t)
	# Pesado: el cuerpo pasa por arriba de las patas apoyadas (con las patas
	# derechas va más alto; con las patas abiertas, más bajo), atrás y
	# adelante por separado, así que se hunde y cabecea con las pisadas.
	# Corriendo, además, se hunde con cada pisada porque las patas se doblan.
	# Se mece hacia el lado que apoya. Parado, igual pasa el peso de un lado
	# al otro.
	var hunde := fuerza * (
		VAIVEN * _caida_atras
		+ HUNDE * _corre * (0.5 + 0.5 * cos(TAU * 4.0 * (_ciclo - 0.04)))
	)
	_cadera.position = _cadera_base - Vector3.UP * hunde
	_cadera.rotation.x = (
		deg_to_rad(28.0) * _parado
		- atan2(VAIVEN * fuerza * (_caida_adelante - _caida_atras), DE_CADERA_A_HOMBRO)
	)
	# Mitad del apoyo de las patas izquierdas: ahí se carga sobre ese lado.
	var izquierda := (_apoyo(false) + 2.0 * _desfase + _apoyo(true)) * 0.25
	_cadera.rotation.z = (
		-deg_to_rad(MECE) * fuerza * (1.0 - 0.55 * _corre) * sin(TAU * (_ciclo - izquierda - 0.25))
		+ deg_to_rad(1.6) * sin(t * 0.9) * quieto
	)
	_cadera.rotation.y = deg_to_rad(0.8) * fuerza * sin(TAU * (_ciclo - izquierda))
	_trompa_(delta, t)
	_orejas_(delta, t)
	# Corriendo levanta la cola tiesa.
	for k in _cola.size():
		var cola_arriba := SIGNO_COLA * 0.35 * _corre * fuerza if k < 2 else 0.0
		_girar(_cola[k], "costado", sin(t * 2.4 - k * 0.5) * (0.12 + 0.1 * _furia) * (1.0 - 0.6 * _corre) + 0.08 * fuerza * sin(TAU * _ciclo - k * 0.6) + cola_arriba)
	_cabeza_(delta, t, fuerza)
	# El tronco va acostado de costado, sobre la cabeza.
	if _tronco_en_la_trompa.visible:
		_tronco_en_la_trompa.global_basis = global_basis


func _patas_(delta: float, fuerza: float, t: float) -> void:
	# La pata de adelante izquierda en la amenaza: se levanta y pisa fuerte.
	var pisa_amenaza := 0.0
	if pose == Pose.AMENAZA:
		if _en_pose > LEVANTA_AMENAZA and _en_pose < PISA_AMENAZA:
			pisa_amenaza = smoothstep(LEVANTA_AMENAZA, PISA_AMENAZA - 0.1, _en_pose)
		elif _en_pose >= PISA_AMENAZA:
			pisa_amenaza = maxf(0.0, 1.0 - (_en_pose - PISA_AMENAZA) / 0.08)
	var paso := lerpf(PASO, PASO_CORRIENDO, smoothstep(EMPIEZA_A_CORRER, 11.0, absf(_rapidez)))
	# Cuánto baja la cadera (o el hombro) por la pata apoyada más derecha.
	var caida := [INF, INF]
	for k in _patas.size():
		var pata: Dictionary = _patas[k]
		var huesos: Array = pata["huesos"]
		var adelante: bool = pata["adelante"]
		var apoyo := _apoyo(adelante)
		var largo_paso := paso * apoyo
		# Cuándo pisa en el ciclo: atrás izquierda, adelante izquierda, atrás
		# derecha, adelante derecha.
		var pisa_en := (_desfase if adelante else 0.0) + (0.0 if pata["izquierda"] else 0.5)
		var fase := fposmod(_ciclo - pisa_en, 1.0)
		# Apoyada, el pie va de adelante para atrás a la misma velocidad que
		# avanza el cuerpo (queda clavado en el piso); en el aire vuelve
		# adelante rápido, levantándolo poco andando y más corriendo.
		# Corriendo, además, la pata apoyada se dobla un poco (amortigua), más
		# la de atrás.
		var x: float
		var alza := 0.0
		var amortigua := 0.0
		if fase < apoyo:
			x = largo_paso * (0.5 - fase / apoyo)
			amortigua = sin(PI * fase / apoyo) * _corre * (0.1 if adelante else 0.18)
		else:
			var s := (fase - apoyo) / (1.0 - apoyo)
			x = largo_paso * (-0.5 + s * s * (3.0 - 2.0 * s))
			alza = sin(PI * s)
		# Avisa cuando apoya una de adelante (el ciclo pasó por su cero).
		if adelante and fuerza > 0.5 and absf(_rapidez) > 0.4 and fase < 0.2 and _fases_antes[k] > 0.8:
			pisa.emit((_esqueleto.global_transform * _esqueleto.get_bone_global_pose(huesos[2]["i"])).origin)
		_fases_antes[k] = fase
		var largo := LARGO_ADELANTE if adelante else LARGO_ATRAS
		var balanceo := asin(clampf(x * fuerza / largo, -0.9, 0.9))
		if fase < apoyo:
			var par := 0 if adelante else 1
			caida[par] = minf(caida[par], largo * (1.0 - cos(balanceo)))
		# Doblar la rodilla corre el tobillo (medido el 9/12): la pata gira un
		# poco para dejarlo clavado igual.
		balanceo += amortigua * fuerza * (0.44 if adelante else -0.27)
		var levanta := ((0.55 if adelante else 0.42) + 0.4 * _corre) * fuerza * alza + amortigua * fuerza
		if adelante:
			# Paradas en dos patas, las de adelante se levantan y doblan.
			balanceo += -0.5 * _parado
			levanta += 0.7 * _parado
			if k == 0:
				balanceo += -0.35 * pisa_amenaza
				levanta += 0.9 * pisa_amenaza
		# Parado, apoya un poco más una pata y descansa otra.
		balanceo += 0.03 * sin(t * 0.9 + k * 1.7) * (1.0 - fuerza)
		_girar(huesos[0], "costado", balanceo)
		_girar(huesos[1], "costado", -levanta if adelante else levanta * 0.6)
		_girar(huesos[2], "costado", levanta * 0.5 if adelante else -levanta)
	# Si las dos de un par van en el aire (corriendo) sigue a la misma altura.
	var suave := minf(delta * 20.0, 1.0)
	if caida[0] < INF:
		_caida_adelante = lerpf(_caida_adelante, caida[0], suave)
	if caida[1] < INF:
		_caida_atras = lerpf(_caida_atras, caida[1], suave)


## Qué parte del ciclo pasa apoyada cada pata, según cuánto corre.
func _apoyo(adelante: bool) -> float:
	return lerpf(APOYO, APOYO_CORRIENDO_ADELANTE if adelante else APOYO_CORRIENDO_ATRAS, _corre)


func _trompa_(delta: float, t: float) -> void:
	# Cuánto la levanta (dobla toda la trompa para adelante y arriba) y cuánto
	# enrosca la punta; "rapido" es cuán rápido llega.
	var levanta_trompa := 0.0
	var curva := 0.0
	var rapido := 5.0
	match pose:
		Pose.CHORRO:
			levanta_trompa = 0.32
		Pose.AGARRAR:
			levanta_trompa = 0.05
			curva = 0.15 if _en_pose < 0.35 else 0.9
		Pose.TRONCO:
			levanta_trompa = 0.62
			curva = 0.4
			rapido = 3.0
		Pose.TIRAR:
			# Echa la trompa atrás y la revolea para adelante y arriba.
			levanta_trompa = 0.85 if _en_pose < 0.12 else 0.42
			curva = 0.5 if _en_pose < 0.12 else 0.0
			rapido = 14.0
		Pose.CARGA:
			levanta_trompa = -0.05
			curva = 0.85
		Pose.PISOTON:
			levanta_trompa = 0.4
		Pose.AMENAZA:
			levanta_trompa = 0.78
			curva = 0.25 + 0.1 * sin(t * 7.0)
			rapido = 6.0
		Pose.ESTOCADA:
			levanta_trompa = -0.02
			curva = 0.8
	_levanta = lerpf(_levanta, levanta_trompa, minf(delta * rapido, 1.0))
	_curva = lerpf(_curva, curva, minf(delta * rapido, 1.0))
	for k in _trompa.size():
		var suelta := maxf(1.0 - absf(_levanta) * 2.0, 0.2)
		# Andando, la trompa cuelga y se balancea con los pasos, con retraso.
		var meneo := (sin(t * 1.3 - k * 0.45) * 0.06 * (1.0 - _andar) + sin(TAU * _ciclo - 0.5 - k * 0.35) * 0.09 * _andar * (1.0 - 0.6 * _corre)) * suelta
		var rebote := 0.035 * _andar * cos(TAU * 2.0 * (_ciclo - _desfase + 0.1) - k * 0.4) * suelta
		var doblez := SIGNO_TROMPA * (_levanta + _curva * float(k) / _trompa.size() + rebote)
		var hueso: Dictionary = _trompa[k]
		_esqueleto.set_bone_pose_rotation(
			hueso["i"], hueso["reposo"] * Quaternion(hueso["costado"], doblez) * Quaternion(hueso["arriba"], meneo)
		)


func _orejas_(delta: float, t: float) -> void:
	# Bien abiertas para amenazar (y en el pisotón); pegadas al cuello cuando
	# carga de verdad o revolea los colmillos; si no, medio abiertas y
	# aleteando para refrescarse.
	var abren := 0.1
	match pose:
		Pose.AMENAZA, Pose.PISOTON:
			abren = 0.75
		Pose.CARGA, Pose.ESTOCADA:
			abren = 0.0
		Pose.TRONCO, Pose.TIRAR:
			abren = 0.35
	_orejas_abren = move_toward(_orejas_abren, abren, delta * 2.5)
	_furia = move_toward(_furia, 1.0 if pose in [Pose.AMENAZA, Pose.PISOTON, Pose.CARGA] else 0.0, delta * 2.0)
	var aleteo := (
		0.08 * sin(t * 2.0) * (1.0 - 0.5 * _andar)
		+ 0.05 * _andar * (1.0 - 0.6 * _corre) * cos(TAU * 2.0 * (_ciclo - _desfase - 0.08))
		+ (0.12 * sin(t * 9.0) if pose == Pose.AMENAZA else 0.0)
	)
	for k in _orejas.size():
		var lado := 1.0 if k == 0 else -1.0
		var abre := SIGNO_OREJAS * lado * (_orejas_abren + aleteo)
		_girar(_orejas[k][0], "arriba", abre)
		_girar(_orejas[k][1], "arriba", abre * 0.4)


## Cabeza: cabeceo ("costado", positivo baja la cabeza) y sacudida de lado a
## lado ("arriba").
func _cabeza_(delta: float, t: float, fuerza: float) -> void:
	# Cabecea con cada pisada de adelante, un poco después de apoyar.
	var baja := 0.05 * cos(TAU * 2.0 * (_ciclo - _desfase - 0.05)) * fuerza
	var sacude := 0.0
	var rapido := 5.0
	match pose:
		Pose.AGARRAR:
			baja += 0.22
		Pose.TRONCO:
			baja += -0.1
		Pose.TIRAR:
			baja += -0.25 if _en_pose < 0.12 else 0.05
			rapido = 14.0
		Pose.AMENAZA:
			baja += -0.22
			if _en_pose > 0.45 and _en_pose < LEVANTA_AMENAZA:
				sacude = 0.2 * sin((_en_pose - 0.45) * 22.0)
		Pose.CARGA:
			baja += 0.28
		Pose.ESTOCADA:
			# Atrás, y después de abajo para arriba con los colmillos.
			var r := (_en_pose - REVOLEA_ESTOCADA) / DURA_REVOLEO
			if r < 0.0:
				baja += -0.3
			elif r < 0.45:
				baja += lerpf(-0.3, 0.5, r / 0.45)
				rapido = 25.0
			else:
				baja += lerpf(0.5, -0.32, minf((r - 0.45) / 0.55, 1.0))
				rapido = 25.0
	baja += -0.12 * _parado
	_cabeceo = lerpf(_cabeceo, baja, minf(delta * rapido, 1.0))
	_esqueleto.set_bone_pose_rotation(
		_cabeza["i"],
		_cabeza["reposo"] * Quaternion(_cabeza["costado"], _cabeceo) * Quaternion(_cabeza["arriba"], sacude + 0.04 * sin(t * 0.7))
	)
