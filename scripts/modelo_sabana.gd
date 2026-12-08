class_name ModeloSabana
extends ModeloAnimal
## Hiena, leona, león e hipopótamo de la sabana: modelos hechos con Tripo
## desde las vistas de arte-concepto/nivel-3/tripo/, con el esqueleto
## cuadrúpedo de Tripo y escalados a su alto real (ver PLAN_NIVEL_3.md).
## No traen animaciones (las de Tripo para cuatro patas no sirven: ver la
## nota del gorila): andan por código. Cada pata balancea su primer hueso
## hacia adelante y atrás y dobla el siguiente al levantar el pie; caminando
## van de a una (atrás izquierda, adelante izquierda, atrás derecha, adelante
## derecha) y corriendo al trote (en diagonal). La cabeza cabecea con el paso
## y la cola se mece. Avisar, atacar, el destello y la caída al morir son los
## de ModeloAnimal.

const ARCHIVOS_SABANA := {
	"hiena": "res://assets/modelos/animales/hiena/hiena.glb",
	"leona": "res://assets/modelos/animales/leona/leona.glb",
	"leon": "res://assets/modelos/animales/leon/leon.glb",
	"hipopotamo": "res://assets/modelos/animales/hipopotamo/hipopotamo.glb",
}
## Por especie: metros que avanza en un ciclo de pasos caminando y corriendo,
## desde qué rapidez trota, cuánto balancea las patas (radianes), cuánto
## dobla la rodilla, cuánto cabecea y cuánto mece la cola. "ojos": a cuántos
## metros detrás de la punta del hocico están, a qué fracción del alto de la
## cabeza (desde abajo) y el radio.
const ANDAR_CODIGO := {
	"hiena":
	{
		"paso": 1.1, "paso_correr": 2.2, "trote": 3.0, "patas": 0.42, "rodilla": 0.7,
		"cabeza": 0.07, "cola": 0.35, "ojos": [0.13, 0.72, 0.016],
	},
	"leona":
	{
		"paso": 1.3, "paso_correr": 2.8, "trote": 3.5, "patas": 0.4, "rodilla": 0.7,
		"cabeza": 0.05, "cola": 0.3, "ojos": [0.14, 0.7, 0.018],
	},
	"leon":
	{
		"paso": 1.4, "paso_correr": 3.0, "trote": 3.5, "patas": 0.38, "rodilla": 0.65,
		"cabeza": 0.05, "cola": 0.3, "ojos": [0.16, 0.66, 0.02],
	},
	"hipopotamo":
	{
		"paso": 1.0, "paso_correr": 1.8, "trote": 3.0, "patas": 0.32, "rodilla": 0.45,
		"cabeza": 0.04, "cola": 0.5, "ojos": [0.45, 0.93, 0.035],
	},
}
## En qué parte del ciclo pisa cada pata, caminando y trotando.
const FASES_CAMINAR := {"1_Left": 0.0, "0_Left": 0.25, "1_Right": 0.5, "0_Right": 0.75}
const FASES_TROTE := {"0_Left": 0.0, "1_Right": 0.0, "0_Right": 0.5, "1_Left": 0.5}

## Las cuatro patas: nombre ("0_Left"...), huesos (del hombro o la cadera al
## pie), su giro en reposo y el eje de costado en el espacio de cada uno.
var _patas: Array[Dictionary] = []
var _cabeza := -1
var _cabeza_reposo := Quaternion.IDENTITY
var _cabeza_costado := Vector3.RIGHT
var _cola: Array[int] = []
var _cola_reposo: Array[Quaternion] = []
var _cola_arriba: Array[Vector3] = []
var _datos := {}
var _ciclo := 0.0
var _trotando := 0.0
var _agachado := 0.0


func armar(nombre: String, largo: float) -> void:
	especie = nombre
	_datos = ANDAR_CODIGO[nombre]
	_pivote = Node3D.new()
	add_child(_pivote)
	_modelo = load(ARCHIVOS_SABANA[nombre]).instantiate()
	_pivote.add_child(_modelo)
	_esqueleto = _modelo.find_children("*", "Skeleton3D", true, false)[0]
	# Mira hacia -Z: de la raíz a la cabeza.
	var adelante := _hueso_terminado("Head_0") - _hueso_terminado("Root")
	_modelo.rotation.y = -atan2(-adelante.x, -adelante.z)
	# Ya viene del alto real; "largo" (si no es 0) lo lleva a ese largo.
	var caja := _caja_de_la_malla()
	if largo > 0.0:
		_modelo.scale *= largo / caja.size.z
		caja = _caja_de_la_malla()
	_escala = _modelo.scale.x
	_modelo.position += Vector3(-caja.get_center().x, -caja.position.y, -caja.get_center().z)
	_armar_ojos()
	_armar_destello()
	_preparar_andar()


## Alto, ancho y largo de la malla en reposo (en el espacio del pivote).
func medida() -> Vector3:
	return _caja_de_la_malla().size


func _caja_de_la_malla() -> AABB:
	var caja := AABB()
	var primera := true
	var al_pivote := _pivote.global_transform.affine_inverse()
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var suya := al_pivote * malla.global_transform * malla.get_aabb()
		caja = suya if primera else caja.merge(suya)
		primera = false
	return caja


func _hueso_terminado(sufijo: String) -> Vector3:
	var i := _buscar_sufijo(sufijo)
	if i == -1:
		push_error("%s: no hay hueso %s" % [especie, sufijo])
		return Vector3.ZERO
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin


## Ojos que brillan (y se ponen rojos antes de atacar), sobre la malla: a
## unos centímetros detrás de la punta del hocico, a los dos costados de la
## cabeza, pegados al último hueso de la cabeza.
func _armar_ojos() -> void:
	_ojos = Fabrica.material(COLOR_OJOS, 4.0)
	var atras: float = _datos["ojos"][0]
	var altura: float = _datos["ojos"][1]
	var radio: float = _datos["ojos"][2]
	var puntos := _puntos_de_la_malla()
	var punta := INF
	for p in puntos:
		punta = minf(punta, p.z)
	# Corte de la cabeza a esa distancia de la punta: ancho y alto ahí.
	var z := punta + atras
	var arriba := -INF
	var abajo := INF
	var costado := 0.0
	for p in puntos:
		if absf(p.z - z) < 0.025:
			arriba = maxf(arriba, p.y)
			abajo = minf(abajo, p.y)
			costado = maxf(costado, absf(p.x))
	if arriba == -INF:
		arriba = 0.5
		abajo = 0.4
		costado = 0.05
	var y := lerpf(abajo, arriba, altura)
	var sujecion := BoneAttachment3D.new()
	sujecion.bone_name = _esqueleto.get_bone_name(_ultimo_de_la_cabeza())
	_esqueleto.add_child(sujecion)
	for lado in [-1.0, 1.0]:
		var ojo := Fabrica.esfera(radio, COLOR_OJOS)
		ojo.material_override = _ojos
		sujecion.add_child(ojo)
		ojo.global_position = _pivote.to_global(Vector3(lado * costado * 0.72, y, z))


## Vértices de la malla en reposo, en el espacio del pivote (uno de cada
## cuatro alcanza).
func _puntos_de_la_malla() -> PackedVector3Array:
	var puntos := PackedVector3Array()
	var al_pivote := _pivote.global_transform.affine_inverse()
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var a_pivote := al_pivote * malla.global_transform
		for superficie in malla.mesh.get_surface_count():
			var vertices: PackedVector3Array = malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
			for k in range(0, vertices.size(), 4):
				puntos.append(a_pivote * vertices[k])
	return puntos


## El último hueso de la cadena de la cabeza (Head_2 o Head_3).
func _ultimo_de_la_cabeza() -> int:
	var mejor := -1
	for n in range(0, 6):
		var i := _buscar_sufijo("Head_%d" % n)
		if i != -1:
			mejor = i
	return mejor


func _preparar_andar() -> void:
	var a_esqueleto := _esqueleto.global_basis.inverse()
	var costado := (a_esqueleto * _pivote.global_basis.x).normalized()
	var arriba := (a_esqueleto * _pivote.global_basis.y).normalized()
	for pata: String in FASES_CAMINAR:
		var huesos: Array[int] = []
		for n in range(0, 6):
			var i := _buscar_sufijo("%s_Limb_%d" % [pata, n])
			if i != -1:
				huesos.append(i)
		if huesos.is_empty():
			continue
		var reposo: Array[Quaternion] = []
		var ejes: Array[Vector3] = []
		for i in huesos:
			reposo.append(_esqueleto.get_bone_rest(i).basis.get_rotation_quaternion())
			ejes.append(_eje_del_hueso(i, costado))
		_patas.append({"nombre": pata, "huesos": huesos, "reposo": reposo, "ejes": ejes})
	# La cabeza cabecea con el segundo hueso (en el león el primero sostiene
	# también las patas de adelante).
	_cabeza = _buscar_sufijo("Head_1")
	if _cabeza != -1:
		_cabeza_reposo = _esqueleto.get_bone_rest(_cabeza).basis.get_rotation_quaternion()
		_cabeza_costado = _eje_del_hueso(_cabeza, costado)
	# La cola: la cadena que sale de la raíz y no es una pata ni la columna.
	var raiz := _buscar_sufijo("Root")
	for i in _esqueleto.get_bone_count():
		var nombre := _esqueleto.get_bone_name(i)
		if _esqueleto.get_bone_parent(i) == raiz and not ("Limb" in nombre or "Spine" in nombre):
			var hueso := i
			while hueso != -1:
				_cola.append(hueso)
				_cola_reposo.append(_esqueleto.get_bone_rest(hueso).basis.get_rotation_quaternion())
				_cola_arriba.append(_eje_del_hueso(hueso, arriba))
				var hijos := _esqueleto.get_bone_children(hueso)
				hueso = hijos[0] if hijos.size() > 0 else -1
			break


## Un eje del espacio del esqueleto, visto desde el hueso en reposo.
func _eje_del_hueso(hueso: int, eje: Vector3) -> Vector3:
	return (_esqueleto.get_bone_global_rest(hueso).basis.orthonormalized().inverse() * eje).normalized()


func preparar(si: bool, tiempo := 0.5) -> void:
	super.preparar(si, tiempo)


func morir() -> void:
	super.morir()


func _process(delta: float) -> void:
	if _muerto or _esqueleto == null:
		return
	var camara := get_viewport().get_camera_3d()
	if camara and camara.global_position.distance_to(global_position) > DISTANCIA_ANIMAR * 1.5:
		return
	var rapidez := absf(_rapidez)
	var corriendo: bool = rapidez > _datos["trote"]
	_trotando = move_toward(_trotando, 1.0 if corriendo else 0.0, delta * 3.0)
	var paso: float = lerpf(_datos["paso"], _datos["paso_correr"], _trotando)
	_ciclo = fposmod(_ciclo + signf(_rapidez) * rapidez * delta / paso, 1.0)
	var fuerza := clampf(rapidez / 1.2, 0.0, 1.0)
	_agachado = move_toward(_agachado, 1.0 if _preparando else 0.0, delta * 4.0)
	for pata in _patas:
		var nombre: String = pata["nombre"]
		var fase: float = lerpf(FASES_CAMINAR[nombre], FASES_TROTE[nombre], _trotando)
		var angulo := TAU * (_ciclo + fase)
		var balanceo: float = _datos["patas"] * (1.0 + _trotando * 0.3) * fuerza * sin(angulo)
		# El pie se levanta mientras la pata va hacia adelante.
		var levanta: float = _datos["rodilla"] * fuerza * maxf(cos(angulo), 0.0)
		var huesos: Array = pata["huesos"]
		var adelante := nombre.begins_with("0")
		for k in huesos.size():
			var giro := 0.0
			if k == 0:
				giro = balanceo
			elif k == 1:
				giro = -levanta if adelante else levanta * 0.6
			elif k == 2:
				giro = levanta * 0.5 if adelante else -levanta
			_esqueleto.set_bone_pose_rotation(huesos[k], pata["reposo"][k] * Quaternion(pata["ejes"][k], giro))
	var t := Time.get_ticks_msec() / 1000.0
	if _cabeza != -1:
		var cabeceo: float = _datos["cabeza"] * fuerza * sin(TAU * _ciclo * 2.0) - 0.35 * _agachado
		_esqueleto.set_bone_pose_rotation(_cabeza, _cabeza_reposo * Quaternion(_cabeza_costado, cabeceo))
	for k in _cola.size():
		var meneo: float = _datos["cola"] * (0.4 + fuerza * 0.6) * sin(t * 2.2 + TAU * _ciclo - k * 0.6) * (0.4 + 0.25 * k)
		_esqueleto.set_bone_pose_rotation(_cola[k], _cola_reposo[k] * Quaternion(_cola_arriba[k], meneo / maxf(_cola.size(), 1.0) * 2.0))
	# Agazapado: el cuerpo baja un poco.
	_pivote.position.y = -0.1 * _agachado
