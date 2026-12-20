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

enum Pose { NORMAL, TIRO, AGARRAR, TRONCO, TIRAR, PISOTON, AMENAZA, CARGA, ESTOCADA, MUERTO, FUEGO, ALETAZO, VUELO, RASPAR }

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
## La boca del dragón (el esqueleto de Tripo no traía mandíbula, ver
## _armar_mandibula): el hueso nuevo, su reposo, el eje de la bisagra y cuánto
## está abierta (radianes; la boca llega a "BOCA_MAXIMA").
var _mandibula := -1
var _mandibula_reposo := Quaternion.IDENTITY
var _mandibula_eje := Vector3.BACK
var _boca := 0.0
## Hasta dónde abre la boca, y a qué altura del hocico (de abajo, 0 a 1) está
## la línea de los dientes.
const BOCA_MAXIMA := 0.6
const LINEA_DE_LA_BOCA := 0.4
const COLOR_DE_LA_BOCA := Color(0.3, 0.05, 0.05)
const COLOR_PALADAR := Color(0.45, 0.13, 0.12)
const COLOR_LENGUA := Color(0.6, 0.22, 0.22)
const COLOR_GARGANTA := Color(0.06, 0.008, 0.008)
const COLOR_DIENTES := Color(0.86, 0.8, 0.66)
## Más abierta que esto, los labios (las caras que cruzan la línea de la boca)
## dejan de verse de afuera y se ve el adentro (ver _mover_boca).
const BOCA_SE_VE_ADENTRO := 0.15
var _boca_malla: MeshInstance3D
var _labios_ocultos := false
var _sin_labios: StandardMaterial3D
## El dragón vivo (ver _vida_dragon): adónde mira (lo pone Jefe), si anda
## acechando, a qué altura vuela, cuánto gira el cuello hacia el jugador,
## cuánto se agacha (doblando las patas, con los pies en el piso) y cuánto
## bajó el cuerpo por eso.
var mirar_a := Vector3.INF
var acecha := false
var altura_vuelo := 0.0
var _altura_antes := 0.0
var _giro_cuello := 0.0
var _cuello_arriba: Array[Vector3] = []
var _agacha := 0.0
var _baja := 0.0
var _vivo := 0.0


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
		_armar_mandibula()
		_armar_agachada()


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
			_cuello_arriba.append(_eje_del_hueso(i, (_esqueleto.global_basis.inverse() * Vector3.UP).normalized()))
	var punta := Vector3(0.0, 0.0, INF)
	for p in _puntos_de_la_malla():
		if p.z < punta.z:
			punta = p
	var hueso := _esqueleto.global_transform * _esqueleto.get_bone_global_pose(_hueso_hocico)
	_hocico_en_hueso = hueso.affine_inverse() * _pivote.to_global(punta)


## La mandíbula: un hueso nuevo en la bisagra (abajo del último hueso de la
## cabeza) que se lleva los vértices del hocico que quedan abajo de la línea
## de los dientes. Las caras que cruzan esa línea (los labios) se estiran al
## abrir la boca: van dos veces, con la piel (cerrada) y por dentro de un rojo
## oscuro, que solo se ve desde adentro (abierta, de costado se ve el adentro
## de la boca y del otro lado esas caras hacen de cachete). Adentro van el
## paladar, la lengua y la garganta (_poner_adentro).
func _armar_mandibula() -> void:
	var cabeza := _ultimo_de_la_cabeza()
	if cabeza == -1:
		return
	for mi: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		if mi.skin == null or mi.mesh.get_surface_count() != 1:
			continue
		var piel := mi.skin.duplicate() as Skin
		var bind_cabeza := -1
		var bind_raiz := -1
		var bind_cuello := -1
		for b in piel.get_bind_count():
			var hueso := _esqueleto.find_bone(piel.get_bind_name(b))
			if hueso == cabeza:
				bind_cabeza = b
			elif hueso == _buscar_sufijo("Root"):
				bind_raiz = b
			elif hueso == _buscar_sufijo("Head_0"):
				bind_cuello = b
		if bind_cabeza == -1 or bind_raiz == -1 or bind_cuello == -1:
			continue
		# En el espacio de la malla: la bisagra, para dónde es adelante y el costado.
		var en_cabeza := piel.get_bind_pose(bind_cabeza).affine_inverse().origin
		var adelante := piel.get_bind_pose(bind_cuello).affine_inverse().origin - piel.get_bind_pose(bind_raiz).affine_inverse().origin
		adelante.y = 0.0
		adelante = adelante.normalized()
		var costado := adelante.cross(Vector3.UP)
		var arr := mi.mesh.surface_get_arrays(0)
		var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		# El alto del hocico en franjas de 5 cm, de la bisagra a la punta.
		var desde := en_cabeza.dot(adelante)
		var abajo := {}
		var arriba := {}
		for p in pos:
			var a := p.dot(adelante) - desde
			if a < -0.1 or absf((p - en_cabeza).dot(costado)) > 0.8 or p.y < en_cabeza.y - 0.6:
				continue
			var k := int(a / 0.05)
			abajo[k] = minf(abajo.get(k, INF), p.y)
			arriba[k] = maxf(arriba.get(k, -INF), p.y)
		var linea := {}
		for k: int in abajo:
			linea[k] = lerpf(abajo[k], arriba[k], LINEA_DE_LA_BOCA)
		var es_mandibula := PackedByteArray()
		es_mandibula.resize(pos.size())
		var cuantos := 0
		for v in pos.size():
			var a := pos[v].dot(adelante) - desde
			var k := int(a / 0.05)
			if a > 0.05 and linea.has(k) and pos[v].y < linea[k] and absf((pos[v] - en_cabeza).dot(costado)) <= 0.8:
				es_mandibula[v] = 1
				cuantos += 1
		if cuantos == 0:
			continue
		# El hueso nuevo, en la bisagra: a la altura de la línea, en la primera franja.
		var bisagra := en_cabeza + adelante * 0.05
		bisagra.y = linea.get(1, en_cabeza.y)
		var malla_a_esqueleto := _esqueleto.get_bone_global_rest(cabeza) * piel.get_bind_pose(bind_cabeza)
		var global := Transform3D(Basis(), malla_a_esqueleto * bisagra)
		_mandibula = _esqueleto.get_bone_count()
		_esqueleto.add_bone("mandibula")
		_esqueleto.set_bone_parent(_mandibula, cabeza)
		_esqueleto.set_bone_rest(_mandibula, _esqueleto.get_bone_global_rest(cabeza).affine_inverse() * global)
		_esqueleto.reset_bone_pose(_mandibula)
		_mandibula_reposo = _esqueleto.get_bone_rest(_mandibula).basis.get_rotation_quaternion()
		_mandibula_eje = (malla_a_esqueleto.basis * costado).normalized()
		var bind_nuevo := piel.get_bind_count()
		piel.add_named_bind("mandibula", (malla_a_esqueleto.affine_inverse() * global).affine_inverse())
		# Los pesos: los de la mandíbula, todo al hueso nuevo.
		var huesos: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var por: int = int(huesos.size() / float(pos.size()))
		for v in pos.size():
			if es_mandibula[v] == 1:
				for k in por:
					huesos[v * por + k] = bind_nuevo if k == 0 else 0
					pesos[v * por + k] = 1.0 if k == 0 else 0.0
		arr[Mesh.ARRAY_BONES] = huesos
		arr[Mesh.ARRAY_WEIGHTS] = pesos
		# Las caras: las que cruzan la línea van a la superficie de la boca.
		var indices: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var piel_afuera := PackedInt32Array()
		var labios := PackedInt32Array()
		for t in range(0, indices.size(), 3):
			var n: int = es_mandibula[indices[t]] + es_mandibula[indices[t + 1]] + es_mandibula[indices[t + 2]]
			var destino := labios if n == 1 or n == 2 else piel_afuera
			destino.append(indices[t])
			destino.append(indices[t + 1])
			destino.append(indices[t + 2])
		var formato: int = mi.mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		var material := mi.get_active_material(0)
		var nueva := ArrayMesh.new()
		# 0: la piel; 1: los labios con la piel (de afuera, con la boca
		# cerrada); 2: los mismos labios por dentro.
		for caras: PackedInt32Array in [piel_afuera, labios, labios]:
			arr[Mesh.ARRAY_INDEX] = caras
			nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, formato)
		nueva.surface_set_material(0, material)
		nueva.surface_set_material(1, material)
		var boca := StandardMaterial3D.new()
		boca.albedo_color = COLOR_DE_LA_BOCA
		boca.roughness = 0.6
		boca.cull_mode = BaseMaterial3D.CULL_FRONT
		nueva.surface_set_material(2, boca)
		mi.mesh = nueva
		mi.set_surface_override_material(0, null)
		mi.skin = piel
		_boca_malla = mi
		_sin_labios = StandardMaterial3D.new()
		_sin_labios.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_sin_labios.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		_sin_labios.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_poner_dientes(pos, linea, desde, adelante, costado, en_cabeza, malla_a_esqueleto, cabeza)
		_poner_adentro(pos, linea, abajo, arriba, desde, adelante, costado, en_cabeza, malla_a_esqueleto, cabeza)
		print_verbose("dragón: mandíbula con %d vértices, %d caras de labios" % [cuantos, labios.size() / 3])
		return


## Los dientes: conos claros a los dos lados del hocico, sobre la línea de la
## boca; los de arriba van con la cabeza y apuntan abajo, los de abajo van con
## la mandíbula y apuntan arriba. Cerrada la boca quedan cruzados adentro de
## los labios; abierta se ven.
func _poner_dientes(pos: PackedVector3Array, linea: Dictionary, desde: float, adelante: Vector3, costado: Vector3, en_cabeza: Vector3, malla_a_esqueleto: Transform3D, cabeza: int) -> void:
	# El ancho del hocico a la altura de la línea, por franja.
	var ancho := {}
	for p in pos:
		var k := int((p.dot(adelante) - desde) / 0.05)
		if linea.has(k) and absf(p.y - linea[k]) < 0.06:
			ancho[k] = maxf(ancho.get(k, 0.0), absf((p - en_cabeza).dot(costado)))
	var franjas := ancho.keys()
	franjas.sort()
	if franjas.size() < 6:
		return
	var marfil := StandardMaterial3D.new()
	marfil.albedo_color = COLOR_DIENTES
	marfil.roughness = 0.35
	for de_arriba in [true, false]:
		var hueso := cabeza if de_arriba else _mandibula
		var sujeta := BoneAttachment3D.new()
		_esqueleto.add_child(sujeta)
		sujeta.bone_idx = hueso
		var en_hueso := (_esqueleto.get_bone_global_rest(hueso)).affine_inverse() * malla_a_esqueleto
		var cuantos := 10 if de_arriba else 9
		for i in cuantos:
			# De atrás (cerca de la bisagra) a la punta, los de adelante más chicos.
			var parte := (i + 0.5) / cuantos * 0.88 + 0.08
			var k: int = franjas[int(parte * (franjas.size() - 1))]
			var largo := lerpf(0.13, 0.09, parte) * (1.0 if de_arriba else 0.8)
			for lado in [-1.0, 1.0]:
				var punto: Vector3 = en_cabeza + adelante * ((k + 0.5) * 0.05 + desde - en_cabeza.dot(adelante)) + costado * lado * maxf(float(ancho[k]) - 0.05, 0.03)
				punto.y = float(linea[k])
				var cono := CylinderMesh.new()
				cono.top_radius = 0.0
				cono.bottom_radius = largo * 0.28
				cono.height = largo
				cono.radial_segments = 6
				cono.rings = 1
				var diente := MeshInstance3D.new()
				diente.mesh = cono
				diente.material_override = marfil
				diente.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				sujeta.add_child(diente)
				# Arriba: la base metida en el labio de arriba y la punta para abajo.
				var hacia := Vector3.DOWN if de_arriba else Vector3.UP
				var base := punto - hacia * largo * 0.15
				diente.transform = en_hueso * Transform3D(Basis(Vector3.RIGHT, PI) if de_arriba else Basis(), base + hacia * largo * 0.5)


## El adentro de la boca: el paladar (con la cabeza), el piso y la lengua (con
## la mandíbula) y la garganta al fondo. Van por franja del hocico, un poco
## adentro de los labios: con la boca cerrada quedan tapados por la piel.
func _poner_adentro(pos: PackedVector3Array, linea: Dictionary, abajo: Dictionary, arriba: Dictionary, desde: float, adelante: Vector3, costado: Vector3, en_cabeza: Vector3, malla_a_esqueleto: Transform3D, cabeza: int) -> void:
	var ancho := {}
	for p in pos:
		var k := int((p.dot(adelante) - desde) / 0.05)
		if linea.has(k) and absf(p.y - linea[k]) < 0.06:
			ancho[k] = maxf(ancho.get(k, 0.0), absf((p - en_cabeza).dot(costado)))
	var franjas := ancho.keys()
	franjas.sort()
	if franjas.size() < 6:
		return
	const LADOS := 8
	# Dónde está, en la malla, el punto "u" (-1 a 1, de un costado al otro) de
	# la franja k, a la altura "y".
	var punto := func(k: int, u: float, y: float) -> Vector3:
		var centro := en_cabeza + adelante * ((k + 0.5) * 0.05 + desde - en_cabeza.dot(adelante))
		var p := centro + costado * u * maxf(float(ancho[k]) - 0.06, 0.03)
		p.y = y
		return p
	# Paladar: arqueado hacia arriba; piso: hundido hacia abajo.
	var paladar := func(k: int, u: float) -> float:
		return float(linea[k]) + 0.015 + 0.35 * (float(arriba[k]) - float(linea[k])) * (1.0 - u * u)
	var piso := func(k: int, u: float) -> float:
		return float(linea[k]) - 0.015 - 0.35 * (float(linea[k]) - float(abajo[k])) * (1.0 - u * u)
	var lengua := func(k: int, u: float) -> float:
		var v := u / 0.5
		return float(piso.call(k, u)) + 0.03 + 0.05 * (1.0 - v * v)
	var hasta_lengua := int(franjas.size() * 0.75)
	for pieza in ["paladar", "piso", "lengua", "garganta"]:
		var hueso := cabeza if pieza in ["paladar", "garganta"] else _mandibula
		var en_hueso := _esqueleto.get_bone_global_rest(hueso).affine_inverse() * malla_a_esqueleto
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tira := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
			for q: Vector3 in [a, b, c, c, b, d]:
				st.add_vertex(en_hueso * q)
		match pieza:
			"paladar", "piso":
				var alto: Callable = paladar if pieza == "paladar" else piso
				for f in franjas.size() - 1:
					var k: int = franjas[f]
					var k2: int = franjas[f + 1]
					for s in LADOS:
						var u := -1.0 + 2.0 * s / LADOS
						var u2 := -1.0 + 2.0 * (s + 1) / LADOS
						tira.call(punto.call(k, u, alto.call(k, u)), punto.call(k, u2, alto.call(k, u2)), punto.call(k2, u, alto.call(k2, u)), punto.call(k2, u2, alto.call(k2, u2)))
			"lengua":
				for f in hasta_lengua:
					var k: int = franjas[f]
					var k2: int = franjas[f + 1]
					# La punta, redondeada: se angosta en el último cuarto.
					var angosta := clampf((hasta_lengua - f) / (hasta_lengua * 0.25), 0.2, 1.0)
					var angosta2 := clampf((hasta_lengua - f - 1) / (hasta_lengua * 0.25), 0.2, 1.0)
					for s in LADOS:
						var u := (-1.0 + 2.0 * s / LADOS) * 0.5
						var u2 := (-1.0 + 2.0 * (s + 1) / LADOS) * 0.5
						tira.call(punto.call(k, u * angosta, lengua.call(k, u)), punto.call(k, u2 * angosta, lengua.call(k, u2)), punto.call(k2, u * angosta2, lengua.call(k2, u)), punto.call(k2, u2 * angosta2, lengua.call(k2, u2)))
			"garganta":
				# Del paladar hasta apenas abajo del piso, en la segunda franja y
				# más angosta (más ancha o más abajo asomaba debajo del mentón).
				var k: int = franjas[1]
				var fondo := float(linea[k]) - 0.4 * (float(linea[k]) - float(abajo[k]))
				for s in LADOS:
					var u := (-1.0 + 2.0 * s / LADOS) * 0.7
					var u2 := (-1.0 + 2.0 * (s + 1) / LADOS) * 0.7
					tira.call(punto.call(k, u, paladar.call(k, u)), punto.call(k, u2, paladar.call(k, u2)), punto.call(k, u, fondo), punto.call(k, u2, fondo))
		st.generate_normals()
		var color: Color = {"paladar": COLOR_PALADAR, "piso": COLOR_DE_LA_BOCA, "lengua": COLOR_LENGUA, "garganta": COLOR_GARGANTA}[pieza]
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.45 if pieza == "lengua" else 0.6
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		var malla := MeshInstance3D.new()
		malla.mesh = st.commit()
		malla.material_override = material
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sujeta := BoneAttachment3D.new()
		_esqueleto.add_child(sujeta)
		sujeta.bone_idx = hueso
		sujeta.add_child(malla)


## Abre la boca (0 cerrada, 1 del todo). Abierta, los labios de afuera no se
## ven (ver _armar_mandibula).
func _mover_boca(delta: float, quiere: float, rapidez: float) -> void:
	if _mandibula == -1:
		return
	_boca = lerpf(_boca, clampf(quiere, 0.0, 1.0), 1.0 - exp(-delta * rapidez))
	_esqueleto.set_bone_pose_rotation(_mandibula, _mandibula_reposo * Quaternion(_mandibula_eje, -_boca * BOCA_MAXIMA))
	var ocultos := _boca > BOCA_SE_VE_ADENTRO
	if ocultos != _labios_ocultos and is_instance_valid(_boca_malla):
		_labios_ocultos = ocultos
		_boca_malla.set_surface_override_material(1, _sin_labios if ocultos else null)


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
	ojos_rojos(false)


## Avisando: el contorno rojo que late; enfurecido (fase 2), uno suave y quieto.
func ojos_rojos(si: bool) -> void:
	super.ojos_rojos(si)
	if not si and _furia:
		aviso_rojo(true, true)


func morir() -> void:
	pose = Pose.MUERTO
	# La pose del momento (el salto del jaguar, parado en dos patas, agazapado)
	# vuelve a cero: si no, al dejar de actualizarse quedaba congelada y el
	# cuerpo caía en el aire, flotando o inclinado.
	transform = Transform3D()
	_salto = 0.0
	_agazape = 0.0
	_inclinacion = 0.0
	altura_vuelo = 0.0
	_baja = 0.0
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
		# El oso raspa el suelo con la pata (ver _raspar): la cabeza baja,
		# mirando al jugador, y el cuerpo se mece con cada raspón.
		Pose.RASPAR:
			inclinar = -0.06 + 0.03 * sin(_en_pose * TAU / Jefe.RASPON)
			cabeza = -0.35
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
	if especie == "dragon" and not _lejos_de_la_camara():
		_vivo += delta
		var vida := _vida_dragon(delta, inclinar, cabeza)
		inclinar = vida[0]
		cabeza = vida[1]
		sacudir = vida[2]
		# Suave, sin arranques ni frenadas de golpe.
		_inclinacion = lerpf(_inclinacion, inclinar, 1.0 - exp(-delta * 5.0))
	else:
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
	if pose == Pose.RASPAR:
		_raspar()
	if especie == "dragon":
		_cabeceo_pose = lerpf(_cabeceo_pose, cabeza, 1.0 - exp(-delta * (12.0 if pose == Pose.ESTOCADA else 5.0)))
	else:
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
		Vector3(0.0, atras * sin(absf(inclinacion)) * (1.0 if inclinacion > 0.0 else 0.0) - _alto * 0.18 * _agazape + alto_salto - _baja + altura_vuelo, atras - atras * cos(inclinacion))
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
			var giro := Quaternion.IDENTITY
			if k < _cuello_arriba.size():
				giro = Quaternion(_cuello_arriba[k], (_giro_cuello + _sacudida) / _cuello.size())
			_esqueleto.set_bone_pose_rotation(_cuello[k], base * Quaternion(_cuello_eje[k], _cabeceo_pose * 0.4) * giro)
	elif _cabeza != -1 and (absf(_cabeceo_pose) > 0.01 or absf(_sacudida) > 0.01):
		_esqueleto.set_bone_pose_rotation(
			_cabeza,
			_cabeza_reposo * Quaternion(_cabeza_costado, _cabeceo_pose) * Quaternion(_cabeza_arriba, _sacudida)
		)


## Raspa con la pata de adelante derecha: la estira adelante levantando el
## pie y la arrastra hacia atrás por el piso, un raspón cada Jefe.RASPON s.
## Pisa encima de lo que puso el andar en este cuadro.
func _raspar() -> void:
	# Como un paso de andar exagerado en una sola pata: el pie se levanta y va
	# adelante, baja y se arrastra hacia atrás. Adelante el primer hueso es el
	# hombro (corto); el brazo y el codo son los dos siguientes.
	for pata in _patas:
		if not pata["adelante"] or not "R" in String(pata["nombre"]):
			continue
		var angulo := _en_pose * TAU / Jefe.RASPON
		var levanta := maxf(cos(angulo), 0.0)
		var giros := [0.35 * sin(angulo), 0.75 * sin(angulo) - 0.9 * levanta, 0.6 * levanta]
		var huesos: Array = pata["huesos"]
		for k in mini(huesos.size(), 3):
			_esqueleto.set_bone_pose_rotation(huesos[k], pata["reposo"][k] * Quaternion(pata["ejes"][k], giros[k]))
		return


## El dragón vivo: lo que hace con el cuerpo, la cabeza y la boca en cada
## pose (antes se quedaba quieto entre ataque y ataque). Devuelve cuánto se
## inclina, cuánto cabecea y cuánto sacude la cabeza.
##   quieto: respira (las patas se doblan apenas), mece el cuello y la cabeza,
##           sigue al jugador con la mirada y abre un poco la boca.
##   acechando (andando alrededor): agachado, la cabeza baja y adelantada, las
##           alas entreabiertas y, cada tanto, un gruñido con los dientes.
##   mordida: se agacha y abre la boca; en el revoleo la cierra de golpe.
##   coletazo: agachado, gruñendo.
##   rugido (amenaza): se junta, se para alto con las alas abiertas y la boca
##           del todo abierta, y después tira la cabeza hacia el jugador.
##   fuego: toma aire con la boca entreabierta y la abre del todo al tirar.
##   aletazo: ruge mientras sube las alas y se agacha con el golpe.
##   vuelo: se agacha antes de saltar; en el aire, las patas recogidas y la
##          nariz arriba al subir y abajo al bajar.
func _vida_dragon(delta: float, inclinar: float, cabeza: float) -> Array:
	var t := _vivo
	var agacha := 0.0
	var boca := 0.06 + 0.05 * sin(t * 1.6)
	var rapidez_boca := 8.0
	var sacudir := 0.0
	match pose:
		Pose.NORMAL, Pose.CARGA:
			agacha = (0.5 if acecha else 0.2) + 0.07 * sin(t * 1.6)
			cabeza = (-0.18 if acecha else 0.04) + 0.09 * sin(t * 0.9)
			if acecha and sin(t * 0.45) > 0.8:
				boca = 0.45
		Pose.ESTOCADA:
			if _en_pose < revolea_en:
				agacha = 0.9
				boca = 1.0
			elif _en_pose < revolea_en + dura_revoleo:
				agacha = 0.15
				boca = 0.0
				rapidez_boca = 30.0
			else:
				agacha = 0.3
		Pose.PISOTON:
			agacha = 0.75
			boca = 0.55
			cabeza = -0.25
		Pose.AMENAZA:
			if _en_pose < 0.3:
				agacha = 0.65
				cabeza = -0.3
				boca = 0.2
			elif _en_pose < PISA_AMENAZA:
				inclinar = 0.2
				cabeza = 0.45
				boca = 1.0
				sacudir = 0.05 * sin(t * 26.0)
			else:
				inclinar = -0.04
				agacha = 0.4
				cabeza = -0.35
				boca = 0.8
		Pose.FUEGO:
			if _en_pose < sube_alas:
				boca = 0.3
			else:
				agacha = 0.25
				boca = 1.0
		Pose.ALETAZO:
			if _en_pose < sube_alas:
				boca = 0.75
			else:
				agacha = 0.6
				boca = 0.4
		Pose.VUELO:
			boca = 0.35
			if altura_vuelo < 0.05 and _en_pose < 1.0:
				agacha = 1.0
			else:
				var sube := (altura_vuelo - _altura_antes) / maxf(delta, 0.001)
				inclinar = clampf(sube * 0.03, -0.3, 0.22)
				cabeza = 0.1
	_altura_antes = altura_vuelo
	_mover_boca(delta, boca, rapidez_boca)
	_agacha = lerpf(_agacha, agacha, 1.0 - exp(-delta * 6.0))
	_doblar_patas(_agacha, altura_vuelo > 0.3)
	# Sigue al jugador con el cuello (hasta unos 60° para cada lado).
	var quiere_girar := 0.0
	if mirar_a != Vector3.INF:
		var local := to_local(mirar_a)
		quiere_girar = clampf(atan2(-local.x, -local.z), -1.0, 1.0)
	_giro_cuello = lerpf(_giro_cuello, quiere_girar, 1.0 - exp(-delta * 3.0))
	return [inclinar, cabeza, sacudir]


## Como ModeloSabana: lejos de la cámara no anima (y no hay que sumarle giros
## a huesos que este cuadro nadie volvió a poner).
func _lejos_de_la_camara() -> bool:
	var camara := get_viewport().get_camera_3d()
	return camara != null and camara.global_position.distance_to(global_position) > DISTANCIA_ANIMAR * 1.5


## Agacharse (ver _armar_agachada): por pata, para cada doblez de la rodilla
## (DOBLECES), cuánto sube el pie y cuánto hay que girar la cadera para que
## quede debajo del cuerpo. Agachado del todo baja "BAJA_MAXIMA" metros, o lo
## que dé la pata que menos sube el pie ("_baja_maxima").
const DOBLECES := 36
const PASO_DOBLEZ := 0.05
const BAJA_MAXIMA := 0.75
var _agachada: Array[Dictionary] = []
var _baja_maxima := BAJA_MAXIMA


## Arma la tabla de cada pata, en reposo: el signo que sube el pie al doblar
## la rodilla y, para cada doblez, el giro de cadera que lo deja donde estaba
## (adelante-atrás) y cuánto subió.
func _armar_agachada() -> void:
	var a_pivote := _pivote.global_transform.affine_inverse() * _esqueleto.global_transform
	for pata in _patas:
		var huesos: Array = pata["huesos"]
		if huesos.size() < 4:
			continue
		# Atrás: cadera y rodilla. Adelante el primero es un hueso corto del
		# hombro: el brazo y el codo son los dos siguientes.
		var primero := 1 if pata["adelante"] else 0
		var cadera: int = huesos[primero]
		var rodilla: int = huesos[primero + 1]
		var pie: int = huesos[huesos.size() - 1]
		var eje_cadera: Vector3 = pata["ejes"][primero]
		var eje_rodilla: Vector3 = pata["ejes"][primero + 1]
		var reposo_cadera := _esqueleto.get_bone_rest(cadera).basis.get_rotation_quaternion()
		var reposo_rodilla := _esqueleto.get_bone_rest(rodilla).basis.get_rotation_quaternion()
		var donde := func(c: float, r: float) -> Vector3:
			_esqueleto.set_bone_pose_rotation(cadera, reposo_cadera * Quaternion(eje_cadera, c))
			_esqueleto.set_bone_pose_rotation(rodilla, reposo_rodilla * Quaternion(eje_rodilla, r))
			_esqueleto.force_update_all_bone_transforms()
			return a_pivote * _esqueleto.get_bone_global_pose(pie).origin
		var quieto: Vector3 = donde.call(0.0, 0.0)
		var signo := 1.0 if donde.call(0.0, 0.3).y > quieto.y else -1.0
		var sube: Array[float] = [0.0]
		var giros: Array[float] = [0.0]
		var giro := 0.0
		for k in range(1, DOBLECES + 1):
			var r := signo * k * PASO_DOBLEZ
			# La cadera: el giro (cerca del anterior) que deja el pie donde estaba.
			var mejor := giro
			var lejos := INF
			for prueba in range(-6, 7):
				var c := giro + prueba * 0.02
				var p: Vector3 = donde.call(c, r)
				var d := Vector2(p.x - quieto.x, p.z - quieto.z).length()
				if d < lejos:
					lejos = d
					mejor = c
			giro = mejor
			giros.append(giro)
			sube.append(maxf(float(donde.call(giro, r).y) - quieto.y, sube[sube.size() - 1]))
		donde.call(0.0, 0.0)
		_baja_maxima = minf(_baja_maxima, sube[sube.size() - 1] * 0.95)
		_agachada.append({"cadera": cadera, "rodilla": rodilla, "eje_cadera": eje_cadera, "eje_rodilla": eje_rodilla, "signo": signo, "sube": sube, "giros": giros})


## Agachado ("cuanto" de 0 a 1): cada pata dobla lo que hace falta para que
## el pie suba lo mismo que baja el cuerpo, así queda en el piso. Volando las
## recoge sin bajar el cuerpo.
func _doblar_patas(cuanto: float, recogidas: bool) -> void:
	var baja := clampf(cuanto, 0.0, 1.0) * _baja_maxima
	if recogidas:
		baja = _baja_maxima * 0.9
	_baja = 0.0 if recogidas else baja
	if baja < 0.005:
		return
	for pata in _agachada:
		var sube: Array[float] = pata["sube"]
		var k := 1
		while k < sube.size() - 1 and sube[k] < baja:
			k += 1
		var parte := clampf(inverse_lerp(sube[k - 1], sube[k], baja), 0.0, 1.0) if sube[k] > sube[k - 1] else 1.0
		var doblez := lerpf(k - 1, k, parte) * PASO_DOBLEZ * float(pata["signo"])
		var giros: Array[float] = pata["giros"]
		var giro := lerpf(giros[k - 1], giros[k], parte)
		_esqueleto.set_bone_pose_rotation(pata["cadera"], _esqueleto.get_bone_pose_rotation(pata["cadera"]) * Quaternion(pata["eje_cadera"], giro))
		_esqueleto.set_bone_pose_rotation(pata["rodilla"], _esqueleto.get_bone_pose_rotation(pata["rodilla"]) * Quaternion(pata["eje_rodilla"], doblez))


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
	# Quieto o acechando, la cola se mece despacio en ese (no queda dura).
	for k in (_cola.size() if not _lejos_de_la_camara() else 0):
		var meneo := 0.07 * sin(_vivo * 0.8 - k * 0.35) * (1.0 - minf(absf(_barrido), 1.0))
		_esqueleto.set_bone_pose_rotation(_cola[k], _esqueleto.get_bone_pose_rotation(_cola[k]) * Quaternion(_cola_arriba[k], meneo))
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
	var quiere := 0.04 * sin(Time.get_ticks_msec() / 1000.0 * 1.3) + (0.22 if acecha else 0.0)
	var rapidez := 1.5
	match pose:
		# Rugiendo las abre del todo, para parecer más grande.
		Pose.AMENAZA:
			quiere = 1.0 if _en_pose > 0.3 else -0.15
			rapidez = 4.0
		Pose.ESTOCADA:
			quiere = 0.35
			rapidez = 3.0
		Pose.PISOTON:
			quiere = 0.4
			rapidez = 2.0
		# Volando bate las alas: arriba juntas, abajo abiertas.
		Pose.VUELO:
			if altura_vuelo > 0.05:
				quiere = 0.35 + 0.95 * sin(_vivo * 7.5)
				rapidez = 40.0
			else:
				quiere = -0.35
				rapidez = 5.0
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

