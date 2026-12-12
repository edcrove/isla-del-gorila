class_name ModeloJefe
extends ModeloSabana
## El cuerpo de los jefes de los niveles 4 a 8 (ver Jefe): un modelo de Tripo
## de cuatro patas que anda por código como los animales de la sabana
## (ModeloSabana), más las poses de la pelea, que inclinan el cuerpo entero
## (girando sobre las patas de atrás) y mueven la cabeza:
##   carga: cabeza gacha, el cuerpo apenas hacia adelante.
##   estocada: baja la cabeza y la revolea de abajo para arriba.
##   pisotón: el oso se para en las patas de atrás y cae. El Komodo no se
##            para (un lagarto no puede): se enrosca de costado y suelta un
##            coletazo. El jaguar se agazapa y salta.
##   amenaza: sacude la cabeza de lado a lado y pisa fuerte.
##   agarrar, tronco y tirar: baja la cabeza al piso, levanta lo que agarró
##   sobre la cabeza y lo revolea para adelante.
## El dragón (nivel 7) además mueve las alas (ver _mover_alas): las levanta
## y las baja de golpe en el aletazo, y en el coletazo barre con la cola de un
## lado al otro. Su llamarada sale de la punta del hocico (ver punta_de_la_trompa).
## Lo que tira lo lleva sobre la cabeza (ver mostrar_tronco).

## Cada vez que apoya una pata andando (para el ruido y el polvo).
signal pisa(donde: Vector3)

enum Pose { NORMAL, TIRO, AGARRAR, TRONCO, TIRAR, PISOTON, AMENAZA, CARGA, ESTOCADA, MUERTO, FUEGO, ALETAZO }

## En la amenaza, cuándo pisa (segundos desde que empieza la pose).
const PISA_AMENAZA := 1.2
## En la estocada, cuándo revolea la cabeza y cuánto dura el revoleo.
const REVOLEA_ESTOCADA := 0.55
const DURA_REVOLEO := 0.3
## Los de esta estocada (Jefe los acorta si el aviso es corto).
var revolea_en := REVOLEA_ESTOCADA
var dura_revoleo := DURA_REVOLEO
## Metros que avanza entre pisada y pisada que se oye.
const ENTRE_PISADAS := 1.1

var pose := Pose.NORMAL:
	set(nueva):
		# Una estocada seguida de otra (el oso) también empieza de cero.
		if nueva != pose or nueva == Pose.ESTOCADA:
			_en_pose = 0.0
		pose = nueva
var _en_pose := 0.0
var _furia := false
var _inclinacion := 0.0
var _cabeceo_pose := 0.0
var _sacudida := 0.0
var _recorrido := 0.0
var _largo := 2.0
var _alto := 1.0
var _piedra: Node3D
## Komodo: cuánto se enroscó para el coletazo (0 a 1) y para qué lado.
var _enrosca := 0.0
var _lado_coletazo := 1.0
## Jaguar: cuánto se agazapó y cuánto le falta al salto (1 a 0).
var _agazape := 0.0
var _salto := 0.0
## Dragón: hombro y brazo de cada ala (con su reposo, el eje del largo del
## cuerpo visto desde el hueso y de qué lado está), cuánto se abren (0 en
## reposo, más abre hacia afuera y abajo, menos las junta arriba), el hueso
## de la cabeza y dónde queda la punta del hocico respecto de él.
var _alas: Array[Dictionary] = []
var _abre_alas := 0.0
var _hueso_hocico := -1
var _hocico_en_hueso := Vector3.ZERO
## El cuello del dragón (de Head_1 a Head_4): cabecea con todo el cuello, no
## con un solo hueso (con uno, la cabeza apenas se movía al morder).
var _cuello: Array[int] = []
var _cuello_eje: Array[Vector3] = []
var _cuello_reposo: Array[Quaternion] = []
## Cuánto tarda en levantar las alas antes del golpe, o en tomar aire antes
## del fuego (lo pone Jefe).
var sube_alas := 0.7
## El coletazo del dragón: la cola curvada (-1 a 1) y cuánto hace que la soltó.
var _barrido := 0.0
var _soltada := -1.0
## Rojo óxido oscuro como el de la referencia (el de Tripo salía muy vivo).
const TINTE_DRAGON := Color(0.6, 0.4, 0.36)


## Arma el modelo de "nombre" (ver ModeloSabana) y lo que va a tirar
## ("piedra": una roca, un tronco o un bloque de hielo, que va sobre la
## cabeza mientras lo levanta).
func armar_jefe(nombre: String, piedra: Node3D) -> void:
	armar(nombre, 0.0)
	var caja := medida()
	_largo = caja.z
	_alto = caja.y
	_piedra = piedra
	_piedra.visible = false
	add_child(_piedra)
	_piedra.position = Vector3(0.0, _alto * 1.08, -_largo * 0.3)
	if nombre == "dragon":
		_armar_alas()
		_armar_hocico()
		_tenir(TINTE_DRAGON)


func _armar_alas() -> void:
	var a_esqueleto := _esqueleto.global_basis.inverse()
	var adelante := (a_esqueleto * -_pivote.global_basis.z).normalized()
	for lado in ["L", "R"]:
		var hombro := _buscar_sufijo("ala_%s_00" % lado)
		var brazo := _buscar_sufijo("ala_%s_01" % lado)
		if hombro == -1 or brazo == -1:
			continue
		_alas.append({
			"hombro": hombro, "brazo": brazo, "signo": signf(_en_el_pivote(brazo).x),
			"reposo_hombro": _esqueleto.get_bone_rest(hombro).basis.get_rotation_quaternion(),
			"reposo_brazo": _esqueleto.get_bone_rest(brazo).basis.get_rotation_quaternion(),
			"eje_hombro": _eje_del_hueso(hombro, adelante), "eje_brazo": _eje_del_hueso(brazo, adelante),
		})


## La punta del hocico: el punto de la malla más adelante, atado al último
## hueso de la cabeza (así la sigue cuando la cabeza se mueve).
func _armar_hocico() -> void:
	_hueso_hocico = _ultimo_de_la_cabeza()
	if _hueso_hocico == -1:
		return
	var costado := (_esqueleto.global_basis.inverse() * _pivote.global_basis.x).normalized()
	for n in range(1, 5):
		var i := _buscar_sufijo("Head_%d" % n)
		if i != -1:
			_cuello.append(i)
			_cuello_eje.append(_eje_del_hueso(i, costado))
			_cuello_reposo.append(_esqueleto.get_bone_rest(i).basis.get_rotation_quaternion())
	var punta := Vector3(0.0, 0.0, INF)
	for p in _puntos_de_la_malla():
		if p.z < punta.z:
			punta = p
	var hueso := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_hueso_hocico)
	_hocico_en_hueso = hueso.affine_inverse() * _pivote.to_global(punta)


func mostrar_tronco(si: bool) -> void:
	if _piedra:
		_piedra.visible = si


func tronco_en_la_trompa() -> Transform3D:
	return _piedra.global_transform if _piedra else global_transform


## La punta del hocico (o del cuerno), en el mundo.
func punta_de_la_trompa() -> Vector3:
	if _hueso_hocico != -1:
		return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_hueso_hocico) * _hocico_en_hueso
	return to_global(Vector3(0.0, _alto * 0.6, -_largo * 0.52))


func enfurecer() -> void:
	_furia = true
	ojos_rojos(true)


func ojos_rojos(si: bool) -> void:
	super.ojos_rojos(si or _furia)


func morir() -> void:
	pose = Pose.MUERTO
	# La pose del momento (el salto del jaguar, parado en dos patas, agazapado)
	# vuelve a cero: si no, al dejar de actualizarse quedaba congelada y el
	# cuerpo caía en el aire, flotando o inclinado.
	transform = Transform3D()
	_salto = 0.0
	_agazape = 0.0
	_inclinacion = 0.0
	super.morir()


func _process(delta: float) -> void:
	super._process(delta)
	if _muerto or _esqueleto == null:
		return
	_en_pose += delta
	# Las pisadas: cada tanto, mientras anda.
	_recorrido += absf(_rapidez) * delta
	if _recorrido > ENTRE_PISADAS:
		_recorrido = 0.0
		pisa.emit(to_global(Vector3(0.0, 0.0, -_largo * 0.3)))
	var inclinar := 0.0
	var cabeza := 0.0
	var sacudir := 0.0
	match pose:
		Pose.CARGA:
			inclinar = -0.06
			cabeza = -0.45
		Pose.ESTOCADA:
			# El dragón muerde: echa la cabeza atrás y la tira adelante y abajo.
			if especie == "dragon":
				if _en_pose < revolea_en:
					inclinar = 0.06
					cabeza = 0.4
				elif _en_pose < revolea_en + dura_revoleo:
					inclinar = -0.1
					cabeza = -0.5
			elif _en_pose < revolea_en:
				inclinar = -0.08
				cabeza = -0.55
			elif _en_pose < revolea_en + dura_revoleo:
				inclinar = 0.12
				cabeza = 0.6
		Pose.PISOTON:
			if especie == "komodo" or especie == "jaguar" or especie == "dragon":
				inclinar = -0.04
				cabeza = -0.2
			else:
				inclinar = 0.5
				cabeza = 0.2
		Pose.AMENAZA:
			cabeza = -0.15
			sacudir = 0.35 * sin(_en_pose * 14.0)
			if absf(_en_pose - PISA_AMENAZA) < 0.15:
				inclinar = 0.12
		Pose.AGARRAR, Pose.TIRO:
			inclinar = -0.1
			cabeza = -0.6
		Pose.TRONCO:
			inclinar = 0.08
			cabeza = 0.35
		Pose.TIRAR:
			inclinar = -0.08
			cabeza = -0.4
		# El dragón toma aire (la cabeza atrás y arriba) y después tira el
		# fuego con la cabeza estirada hacia adelante.
		Pose.FUEGO:
			if _en_pose < sube_alas:
				inclinar = 0.06
				cabeza = 0.35
			else:
				inclinar = -0.03
				cabeza = -0.15
		# Se levanta un poco mientras sube las alas y cae con el golpe.
		Pose.ALETAZO:
			inclinar = 0.12 if _en_pose < sube_alas else -0.04
			cabeza = 0.15
	_inclinacion = move_toward(_inclinacion, inclinar, delta * (3.5 if pose == Pose.PISOTON else 2.5))
	# Komodo: se enrosca despacio y el coletazo sale de golpe al soltarse.
	if especie == "komodo":
		if pose == Pose.PISOTON:
			if _enrosca == 0.0:
				_lado_coletazo = 1.0 if randf() < 0.5 else -1.0
			_enrosca = move_toward(_enrosca, 1.0, delta * 1.6)
		else:
			_enrosca = move_toward(_enrosca, 0.0, delta * 7.0)
	# Jaguar: agazapado mientras se prepara; al soltarse, el salto.
	if especie == "jaguar":
		if pose == Pose.PISOTON:
			_agazape = move_toward(_agazape, 1.0, delta * 3.0)
		elif _agazape > 0.5:
			_agazape = 0.0
			_salto = 1.0
		else:
			_agazape = move_toward(_agazape, 0.0, delta * 4.0)
		_salto = move_toward(_salto, 0.0, delta / 0.45)
	if especie == "dragon":
		_barrer_cola(delta)
		_mover_alas(delta)
	_cabeceo_pose = move_toward(_cabeceo_pose, cabeza, delta * (6.0 if pose == Pose.ESTOCADA else 4.0))
	_sacudida = move_toward(_sacudida, sacudir, delta * 8.0)
	# Gira sobre las patas de atrás (+Z): sin hundirlas en el piso.
	var atras := _largo * 0.4
	# El salto: sube y baja en arco, con el pecho primero arriba y después abajo.
	var s := 1.0 - _salto if _salto > 0.0 else 0.0
	var alto_salto := _alto * 0.7 * 4.0 * s * (1.0 - s) if _salto > 0.0 else 0.0
	var inclinacion := _inclinacion + (0.35 * cos(PI * s) if _salto > 0.0 else 0.0)
	transform = Transform3D(
		Basis(Vector3.RIGHT, inclinacion),
		Vector3(0.0, atras * sin(absf(inclinacion)) * (1.0 if inclinacion > 0.0 else 0.0) - _alto * 0.18 * _agazape + alto_salto, atras - atras * cos(inclinacion))
	)
	# El coletazo: la columna y la cola se curvan hacia un lado y vuelven de golpe.
	if _enrosca > 0.001:
		for k in _espina.size():
			_esqueleto.set_bone_pose_rotation(_espina[k], _esqueleto.get_bone_pose_rotation(_espina[k]) * Quaternion(_espina_eje[k], 0.22 * _enrosca * _lado_coletazo))
		for k in _cola.size():
			_esqueleto.set_bone_pose_rotation(_cola[k], _esqueleto.get_bone_pose_rotation(_cola[k]) * Quaternion(_cola_arriba[k], 0.3 * _enrosca * _lado_coletazo))
	if not _cuello.is_empty():
		# El primero (Head_1) ya lo puso ModeloSabana este cuadro (el cabeceo al
		# andar); los otros parten del reposo (si no, el giro se acumulaba).
		for k in _cuello.size():
			var base := _esqueleto.get_bone_pose_rotation(_cuello[k]) if _cuello[k] == _cabeza else _cuello_reposo[k]
			_esqueleto.set_bone_pose_rotation(_cuello[k], base * Quaternion(_cuello_eje[k], _cabeceo_pose * 0.4))
	elif _cabeza != -1 and (absf(_cabeceo_pose) > 0.01 or absf(_sacudida) > 0.01):
		_esqueleto.set_bone_pose_rotation(
			_cabeza,
			_cabeza_reposo * Quaternion(_cabeza_costado, _cabeceo_pose) * Quaternion(_cabeza_arriba, _sacudida)
		)


## El coletazo del dragón: mientras se prepara curva la cola hacia un lado y
## al soltarla la barre hasta el otro en 0,3 s; después vuelve despacio.
func _barrer_cola(delta: float) -> void:
	if pose == Pose.PISOTON:
		if _soltada < 0.0 and _barrido == 0.0:
			_lado_coletazo = 1.0 if randf() < 0.5 else -1.0
		_soltada = 0.0
		_barrido = move_toward(_barrido, 1.0, delta * 1.5)
	elif _soltada >= 0.0:
		_soltada += delta
		if _soltada < 0.3:
			_barrido = lerpf(1.0, -1.1, _soltada / 0.3)
		else:
			_barrido = move_toward(_barrido, 0.0, delta * 1.8)
			if _barrido == 0.0:
				_soltada = -1.0
	if absf(_barrido) < 0.001:
		return
	var por_hueso := 2.4 / maxf(_cola.size(), 1.0)
	for k in _cola.size():
		_esqueleto.set_bone_pose_rotation(_cola[k], _esqueleto.get_bone_pose_rotation(_cola[k]) * Quaternion(_cola_arriba[k], por_hueso * _barrido * _lado_coletazo))
	for k in _espina.size():
		_esqueleto.set_bone_pose_rotation(_espina[k], _esqueleto.get_bone_pose_rotation(_espina[k]) * Quaternion(_espina_eje[k], -0.08 * _barrido * _lado_coletazo))


## Las alas del dragón. Quieto respira con ellas; en el aletazo las junta
## arriba ("sube_alas" segundos) y las baja abiertas de golpe; en la llamarada
## las abre un poco.
func _mover_alas(delta: float) -> void:
	if _alas.is_empty():
		return
	var quiere := 0.04 * sin(Time.get_ticks_msec() / 1000.0 * 1.3)
	var rapidez := 1.5
	match pose:
		Pose.ALETAZO:
			if _en_pose < sube_alas:
				quiere = -0.3
				rapidez = 1.2
			elif _en_pose < sube_alas + 0.35:
				quiere = 1.3
				rapidez = 9.0
		Pose.FUEGO:
			quiere = 0.3
			rapidez = 1.0
	_abre_alas = move_toward(_abre_alas, quiere, delta * rapidez)
	for ala in _alas:
		var signo: float = ala["signo"]
		_esqueleto.set_bone_pose_rotation(ala["hombro"], ala["reposo_hombro"] * Quaternion(ala["eje_hombro"], signo * _abre_alas))
		_esqueleto.set_bone_pose_rotation(ala["brazo"], ala["reposo_brazo"] * Quaternion(ala["eje_brazo"], signo * _abre_alas * 0.35))

