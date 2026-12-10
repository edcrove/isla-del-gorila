class_name LandRover
extends Node3D
## El 4x4 de safari del final de la sabana: "Land Rover Series III" de
## m8mazay (Sketchfab, CC-BY 4.0, ver CREDITOS.md), verde, con la parrilla
## del techo cargada; se le esconden la chapa con la marca y la patente. Si el
## archivo no está, se arma por código (cuadrado, verde oliva, techo abierto
## con barra antivuelco, rueda de auxilio en el capó, bidones y una lona
## enrollada). Mira hacia -Z.
## Espera apagado en el camino de salida; con el tesoro prende las luces y el
## motor (arrancar: arranque, sacudón, humo y queda en ralentí, temblando).
## Subirse con el tesoro termina la partida: se va por el camino (salir),
## acelerando de a poco: las ruedas giran según lo que avanza, la carrocería
## se sienta atrás al arrancar, rebota en los pozos y se ladea, y las ruedas
## de atrás levantan polvo. Sonidos: diésel de verdad (ver CREDITOS.md).

signal abordado(jugador: Jugador)
signal falta_oro

const MODELO_SKETCHFAB := "res://assets/modelos/vehiculos/land_rover/land_rover.glb"
## El de Tripo (cerrado, techo blanco, parrilla cargada), si está: una sola
## malla con las ruedas pegadas, que se separan por geometría.
const MODELO_TRIPO := "res://assets/modelos/vehiculos/land_rover_tripo/land_rover_tripo.glb"
var MODELO := MODELO_TRIPO if ResourceLoader.exists(MODELO_TRIPO) else MODELO_SKETCHFAB
## Largo real del Series III de batalla larga (el archivo mide 3,98 m).
const LARGO_MODELO := 4.4
## Piezas del archivo que no se muestran: la chapa con la marca y la patente.
const SIN_MARCA := ["land_rover_low", "back_number_low"]
const OLIVA := Color(0.36, 0.38, 0.22)
const LARGO := 4.2
const ANCHO := 1.9
## Dónde va parado el jugador (en la caja de atrás).
const ASIENTO := Vector3(0.0, 1.05, 0.9)
const ZONA := Vector3(4.0, 2.0, 6.0)

var asiento: Node3D
var prendido := false
var _ruedas: Array[Node3D] = []
var _luces: Array[SpotLight3D] = []
var _faros: StandardMaterial3D
var _subida: Area3D
var _avisado := false
var _andando := 0.0
## Lo que se mueve sobre la suspensión (todo menos las ruedas) y su lugar.
var _carroceria: Node3D
var _base := Vector3.ZERO
var _radio_rueda := 0.4
var _tiempo := 0.0
## Saliendo: metros hechos, desde dónde, hacia dónde, con qué piso.
var _recorrido := 0.0
var _recorrido_antes := 0.0
var _rapidez := 0.0
var _inicio := Vector3.ZERO
var _hacia := Vector3.FORWARD
var _altura := Callable()
var _polvo := Callable()
var _polvo_espera := 0.0
## Suspensión: cabeceo y rolido (radianes) con su velocidad; sacudón al arrancar.
var _cabeceo := 0.0
var _cabeceo_v := 0.0
var _rolido := 0.0
var _rolido_v := 0.0
var _sacudon := 0.0
var _ralenti: AudioStreamPlayer3D


func _ready() -> void:
	var pintura := Fabrica.material(OLIVA)
	pintura.roughness = 0.6
	var negro := Fabrica.material(Color(0.06, 0.06, 0.06))
	var lona := Fabrica.material(Color(0.62, 0.56, 0.4))
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	add_child(cuerpo)
	var frente_y := 1.22
	var frente_z := -2.12
	if ResourceLoader.exists(MODELO):
		var caja := _armar_modelo()
		frente_y = caja.position.y + caja.size.y * 0.42
		frente_z = caja.position.z
		cuerpo.add_child(Fabrica.colision_caja(caja.size * Vector3(1, 0.75, 1), caja.get_center() * Vector3(1, 0, 1) + Vector3.UP * caja.size.y * 0.4))
	else:
		_armar_por_codigo(pintura, negro, lona)
		cuerpo.add_child(Fabrica.colision_caja(Vector3(ANCHO, 1.4, LARGO), Vector3(0.0, 0.9, 0.0)))
	# Faros: apagados hasta arrancar.
	_faros = Fabrica.material(Color(0.9, 0.85, 0.6))
	for x in [-0.6, 0.6]:
		var faro := Fabrica.esfera(0.09, _faros.albedo_color, Vector3(x, frente_y, frente_z + 0.05))
		faro.material_override = _faros
		add_child(faro)
		var luz := SpotLight3D.new()
		luz.position = Vector3(x, frente_y, frente_z - 0.1)
		luz.light_color = Color(1.0, 0.92, 0.7)
		luz.light_energy = 4.0
		luz.spot_range = 25.0
		luz.spot_angle = 30.0
		luz.visible = false
		add_child(luz)
		_luces.append(luz)
	asiento = Node3D.new()
	asiento.position = ASIENTO
	add_child(asiento)
	_subida = Area3D.new()
	_subida.collision_layer = Reglas.CAPA_RECOLECTABLES
	_subida.collision_mask = Reglas.CAPA_JUGADOR
	_subida.add_child(Fabrica.colision_caja(ZONA, Vector3.UP * ZONA.y * 0.5))
	_subida.body_entered.connect(_al_entrar)
	_subida.body_exited.connect(func(_c: Node3D) -> void: _avisado = false)
	add_child(_subida)
	# Todo lo que se ve, menos las ruedas, va sobre la suspensión (gira
	# alrededor de la altura de los ejes).
	_carroceria = Node3D.new()
	_carroceria.name = "Carroceria"
	_base = Vector3(0.0, _radio_rueda, 0.0)
	_carroceria.position = _base
	add_child(_carroceria)
	for hijo in get_children():
		if hijo == _carroceria or hijo == cuerpo or hijo == _subida or hijo in _ruedas:
			continue
		hijo.reparent(_carroceria, true)
	# El motor en ralentí se oye desde el capó.
	_ralenti = AudioStreamPlayer3D.new()
	_ralenti.stream = load(Sonido.CARPETA + "motor_4x4_ralenti.wav")
	_ralenti.bus = Sonido.BUS_EFECTOS
	_ralenti.unit_size = 10.0
	_ralenti.volume_db = -6.0
	_ralenti.position = Vector3(0.0, 0.9, -1.5)
	_carroceria.add_child(_ralenti)


## Carga el modelo, lo gira para que mire hacia -Z (el capó adelante), lo
## lleva a su largo real y lo apoya en el piso. Devuelve la caja que ocupa.
func _armar_modelo() -> AABB:
	var modelo: Node3D = load(MODELO).instantiate()
	add_child(modelo)
	for nombre: String in SIN_MARCA:
		var pieza := modelo.find_child(nombre, true, false) as Node3D
		if pieza:
			pieza.visible = false
	var caja := _caja_de(modelo)
	# El largo va a lo largo de Z o de X; el capó marca el frente.
	if caja.size.x > caja.size.z:
		modelo.rotation.y = PI / 2.0
	var capo := modelo.find_child("bonnet_low", true, false) as Node3D
	caja = _caja_de(modelo)
	if capo:
		var punto := to_local(capo.global_position) if capo.get_child_count() == 0 else to_local(_caja_de(capo).get_center() + global_position)
		if punto.z > caja.get_center().z:
			modelo.rotation.y += PI
	modelo.scale *= LARGO_MODELO / maxf(caja.size.z, caja.size.x)
	caja = _caja_de(modelo)
	modelo.position -= Vector3(caja.get_center().x, caja.position.y, caja.get_center().z)
	_separar_ruedas(modelo)
	return _caja_de(modelo)


## Modelo de una sola malla (Tripo): cada rueda es lo que cae dentro de un
## cilindro (eje a lo ancho) en la esquina de abajo de su lado; esos
## triángulos pasan a una malla aparte que gira. La carrocería queda con el
## hueco del guardabarros, que tapa la misma rueda.
func _separar_ruedas_pegadas(modelo: Node3D) -> void:
	var mallas := modelo.find_children("*", "MeshInstance3D", true, false)
	if mallas.size() != 1:
		return
	var original: MeshInstance3D = mallas[0]
	var a_mio := global_transform.affine_inverse() * original.global_transform
	var caja := a_mio * original.get_aabb()
	# Las ruedas: lo de abajo (hasta el 32 % del alto), por esquina.
	var bajo := caja.position.y + caja.size.y * 0.32
	var esquinas: Array[AABB] = [AABB(), AABB(), AABB(), AABB()]
	var vistas := [false, false, false, false]
	var centro := caja.get_center()
	for s in original.mesh.get_surface_count():
		for punto: Vector3 in original.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			var p := a_mio * punto
			if p.y > bajo or absf(p.x - centro.x) < caja.size.x * 0.25:
				continue
			var q := (1 if p.x > centro.x else 0) + (2 if p.z > centro.z else 0)
			esquinas[q] = esquinas[q].expand(p) if vistas[q] else AABB(p, Vector3.ZERO)
			vistas[q] = true
	if vistas.has(false):
		return
	# Dónde pisa cada goma: los puntos más bajos (el 4 % de abajo) de cada
	# esquina; el centro de la rueda está encima de ese apoyo.
	var piso := caja.position.y + caja.size.y * 0.04
	var apoyos: Array[AABB] = [AABB(), AABB(), AABB(), AABB()]
	var con_apoyo := [false, false, false, false]
	for s in original.mesh.get_surface_count():
		for punto: Vector3 in original.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			var p := a_mio * punto
			if p.y > piso or absf(p.x - centro.x) < caja.size.x * 0.25:
				continue
			var q := (1 if p.x > centro.x else 0) + (2 if p.z > centro.z else 0)
			apoyos[q] = apoyos[q].expand(p) if con_apoyo[q] else AABB(p, Vector3.ZERO)
			con_apoyo[q] = true
	if con_apoyo.has(false):
		return
	var ruedas: Array[Dictionary] = []
	for q in 4:
		# El radio: lo que mide de alto la goma a la altura del apoyo; el
		# centro, a esa altura, encima del medio del apoyo.
		var z := apoyos[q].get_center().z
		var alto := 0.0
		for s in original.mesh.get_surface_count():
			for punto: Vector3 in original.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p := a_mio * punto
				if absf(p.z - z) < 0.04 and p.x >= esquinas[q].position.x and p.x <= esquinas[q].end.x and p.y < bajo:
					alto = maxf(alto, p.y - caja.position.y)
		var radio := alto * 0.5
		var x0 := esquinas[q].position.x
		var x1 := esquinas[q].end.x
		ruedas.append({"centro": Vector3((x0 + x1) * 0.5, caja.position.y + radio, z), "radio": radio, "x0": x0, "x1": x1})
	var cuerpo := ArrayMesh.new()
	var partes: Array[ArrayMesh] = [ArrayMesh.new(), ArrayMesh.new(), ArrayMesh.new(), ArrayMesh.new()]
	for s in original.mesh.get_surface_count():
		var arreglos := original.mesh.surface_get_arrays(s)
		var puntos: PackedVector3Array = arreglos[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arreglos[Mesh.ARRAY_INDEX] if arreglos[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(puntos.size()))
		var por_parte: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
		for t in range(0, indices.size() - 2, 3):
			var medio := a_mio * ((puntos[indices[t]] + puntos[indices[t + 1]] + puntos[indices[t + 2]]) / 3.0)
			var cual := 4
			for q in 4:
				var r: Dictionary = ruedas[q]
				var c: Vector3 = r["centro"]
				if medio.x >= r["x0"] - 0.02 and medio.x <= r["x1"] + 0.02 and Vector2(medio.y - c.y, medio.z - c.z).length() <= r["radio"] * 1.03:
					cual = q
					break
			por_parte[cual].append_array([indices[t], indices[t + 1], indices[t + 2]])
		for k in 5:
			if por_parte[k].is_empty():
				continue
			var copia := arreglos.duplicate()
			copia[Mesh.ARRAY_INDEX] = por_parte[k]
			var destino: ArrayMesh = cuerpo if k == 4 else partes[k]
			destino.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, copia)
			destino.surface_set_material(destino.get_surface_count() - 1, original.get_active_material(s))
	original.mesh = cuerpo
	for q in 4:
		var eje := Node3D.new()
		eje.name = "Rueda%d" % q
		eje.position = ruedas[q]["centro"]
		add_child(eje)
		var rueda := MeshInstance3D.new()
		rueda.mesh = partes[q]
		rueda.transform = eje.transform.affine_inverse() * a_mio
		eje.add_child(rueda)
		_ruedas.append(eje)
		_radio_rueda = ruedas[q]["radio"]


## Las cuatro ruedas vienen en una sola malla: se parte en cuatro (por el
## lado y el eje de cada triángulo) y cada una cuelga de un eje en su centro,
## para que gire sola.
func _separar_ruedas(modelo: Node3D) -> void:
	var original: MeshInstance3D = null
	for malla: MeshInstance3D in modelo.find_children("wheels_low*", "MeshInstance3D", true, false):
		original = malla
	if original == null:
		_separar_ruedas_pegadas(modelo)
		return
	if original.mesh == null:
		return
	var a_mio := global_transform.affine_inverse() * original.global_transform
	var centro := (a_mio * original.get_aabb()).get_center()
	var mallas: Array[ArrayMesh] = [ArrayMesh.new(), ArrayMesh.new(), ArrayMesh.new(), ArrayMesh.new()]
	var cajas: Array[AABB] = [AABB(), AABB(), AABB(), AABB()]
	var vacias := [true, true, true, true]
	for s in original.mesh.get_surface_count():
		var arreglos := original.mesh.surface_get_arrays(s)
		var puntos: PackedVector3Array = arreglos[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arreglos[Mesh.ARRAY_INDEX] if arreglos[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(puntos.size()))
		var por_rueda: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
		for t in range(0, indices.size() - 2, 3):
			var a := a_mio * puntos[indices[t]]
			var b := a_mio * puntos[indices[t + 1]]
			var c := a_mio * puntos[indices[t + 2]]
			var medio := (a + b + c) / 3.0
			var q := (1 if medio.x > centro.x else 0) + (2 if medio.z > centro.z else 0)
			por_rueda[q].append_array([indices[t], indices[t + 1], indices[t + 2]])
			for punto in [a, b, c]:
				if vacias[q]:
					cajas[q] = AABB(punto, Vector3.ZERO)
					vacias[q] = false
				else:
					cajas[q] = cajas[q].expand(punto)
		for q in 4:
			if por_rueda[q].is_empty():
				continue
			var copia := arreglos.duplicate()
			copia[Mesh.ARRAY_INDEX] = por_rueda[q]
			mallas[q].add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, copia)
			mallas[q].surface_set_material(mallas[q].get_surface_count() - 1, original.get_active_material(s))
	for q in 4:
		if vacias[q]:
			continue
		var eje := Node3D.new()
		eje.name = "Rueda%d" % q
		eje.position = cajas[q].get_center()
		add_child(eje)
		var rueda := MeshInstance3D.new()
		rueda.mesh = mallas[q]
		rueda.transform = eje.transform.affine_inverse() * a_mio
		eje.add_child(rueda)
		_ruedas.append(eje)
		_radio_rueda = cajas[q].size.y * 0.5
	original.visible = false


## Lo que ocupan las mallas de un nodo, en el espacio del 4x4.
func _caja_de(nodo: Node3D) -> AABB:
	var caja := AABB()
	var primera := true
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		if not malla.is_visible_in_tree():
			continue
		var suya := global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		caja = suya if primera else caja.merge(suya)
		primera = false
	return caja


func _armar_por_codigo(pintura: Material, negro: Material, lona: StandardMaterial3D) -> void:
	# Chasis, capó, cabina abierta y caja de atrás.
	_caja(Vector3(ANCHO, 0.55, LARGO), Vector3(0.0, 0.85, 0.0), pintura)
	_caja(Vector3(ANCHO - 0.1, 0.35, 1.3), Vector3(0.0, 1.27, -1.4), pintura)
	_caja(Vector3(ANCHO, 0.5, 0.08), Vector3(0.0, 1.37, 0.75), pintura)
	_caja(Vector3(0.08, 0.5, 2.0), Vector3(ANCHO * 0.5 - 0.04, 1.37, 0.95), pintura)
	_caja(Vector3(0.08, 0.5, 2.0), Vector3(-ANCHO * 0.5 + 0.04, 1.37, 0.95), pintura)
	_caja(Vector3(ANCHO, 0.5, 0.08), Vector3(0.0, 1.37, 1.95), pintura)
	# Parabrisas rebatible y parrilla.
	_caja(Vector3(ANCHO - 0.15, 0.55, 0.05), Vector3(0.0, 1.72, -0.72), Fabrica.material(Color(0.6, 0.7, 0.75, 1.0)))
	_caja(Vector3(ANCHO - 0.2, 0.4, 0.06), Vector3(0.0, 1.1, -2.12), negro)
	# Barra antivuelco.
	for x in [-0.85, 0.85]:
		_caja(Vector3(0.08, 1.0, 0.08), Vector3(x, 1.9, 0.2), negro)
		_caja(Vector3(0.08, 1.0, 0.08), Vector3(x, 1.9, 1.8), negro)
		_caja(Vector3(0.08, 0.08, 1.6), Vector3(x, 2.4, 1.0), negro)
	_caja(Vector3(1.78, 0.08, 0.08), Vector3(0.0, 2.4, 0.2), negro)
	_caja(Vector3(1.78, 0.08, 0.08), Vector3(0.0, 2.4, 1.8), negro)
	# Lona enrollada sobre la barra, bidones y rueda de auxilio en el capó.
	var rollo := Fabrica.cilindro(0.14, 1.7, lona.albedo_color, Vector3(0.0, 2.52, 1.8))
	rollo.rotation.z = PI / 2.0
	add_child(rollo)
	for x in [-0.55, 0.55]:
		add_child(Fabrica.caja(Vector3(0.22, 0.45, 0.32), Color(0.25, 0.3, 0.16), Vector3(x, 1.35, 1.7)))
	var auxilio := Fabrica.cilindro(0.36, 0.25, Color(0.08, 0.08, 0.08), Vector3(0.0, 1.55, -1.45))
	add_child(auxilio)
	# Ruedas.
	for x in [-ANCHO * 0.5, ANCHO * 0.5]:
		for z in [-1.35, 1.35]:
			var eje := Node3D.new()
			eje.position = Vector3(x, 0.4, z)
			add_child(eje)
			var rueda := Fabrica.cilindro(0.4, 0.3, Color(0.07, 0.07, 0.07))
			rueda.rotation.z = PI / 2.0
			eje.add_child(rueda)
			var llanta := Fabrica.cilindro(0.2, 0.32, Color(0.55, 0.55, 0.5))
			llanta.rotation.z = PI / 2.0
			eje.add_child(llanta)
			_ruedas.append(eje)


func _caja(tamano: Vector3, lugar: Vector3, material: Material) -> void:
	var caja := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = tamano
	caja.mesh = malla
	caja.material_override = material
	caja.position = lugar
	add_child(caja)


## Prende las luces y el motor; desde ahí se puede subir.
func arrancar() -> void:
	prendido = true
	_faros.emission_enabled = true
	_faros.emission = Color(1.0, 0.9, 0.6)
	_faros.emission_energy_multiplier = 4.0
	for luz in _luces:
		luz.visible = true
	# Burro de arranque, el motor agarra con un sacudón y una bocanada de
	# humo, y queda en ralentí.
	Sonido.efecto("motor_4x4_arranque", -2.0)
	get_tree().create_timer(0.9, false).timeout.connect(func() -> void:
		if not is_instance_valid(self):
			return
		_sacudon = 1.0
		Efectos.humo(get_parent(), to_global(Vector3(-0.55, 0.45, 2.3)), global_basis.z + Vector3.UP * 0.3)
	)
	get_tree().create_timer(2.6, false).timeout.connect(func() -> void:
		if is_instance_valid(self) and _ralenti.is_inside_tree():
			_ralenti.play()
	)
	for cuerpo in _subida.get_overlapping_bodies():
		_al_entrar(cuerpo)


## Se va derecho por el camino, acelerando de a poco y levantando polvo
## ("polvo" recibe dónde, hacia dónde lo tira la rueda y el tamaño); con
## "altura" (x, z) sigue el piso.
func salir(segundos: float, polvo: Callable, altura := Callable()) -> Tween:
	_andando = 1.0
	_polvo = polvo
	_altura = altura
	_inicio = global_position
	_hacia = -global_basis.z
	_hacia.y = 0.0
	_hacia = _hacia.normalized()
	Sonido.efecto("motor_4x4_acelera", 0.0)
	if not _ralenti.playing:
		_ralenti.play()
	var tween := create_tween()
	tween.tween_method(_avanzar, 0.0, 70.0, segundos).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return tween


func _avanzar(metros: float) -> void:
	_recorrido = metros
	var lugar := _inicio + _hacia * metros
	if _altura.is_valid():
		lugar.y = _altura.call(lugar.x, lugar.z)
		# Cabecea con la pendiente, entre el eje de adelante y el de atrás.
		var adelante := lugar + _hacia * 1.35
		var atras := lugar - _hacia * 1.35
		rotation.x = atan2(float(_altura.call(adelante.x, adelante.z)) - float(_altura.call(atras.x, atras.z)), 2.7)
	global_position = lugar


func _process(delta: float) -> void:
	_tiempo += delta
	var aceleracion := 0.0
	if _andando > 0.0 and delta > 0.0:
		var rapidez := (_recorrido - _recorrido_antes) / delta
		_recorrido_antes = _recorrido
		aceleracion = clampf((rapidez - _rapidez) / delta, -10.0, 10.0)
		_rapidez = rapidez
		for rueda in _ruedas:
			rueda.rotation.x -= rapidez * delta / _radio_rueda
		# Polvo de las ruedas de atrás, más seguido cuanto más rápido.
		_polvo_espera -= delta
		if _polvo.is_valid() and rapidez > 1.0 and _polvo_espera <= 0.0:
			_polvo_espera = clampf(0.6 / rapidez, 0.05, 0.2)
			for x in [-0.75, 0.75]:
				_polvo.call(to_global(Vector3(x, 0.15, 1.6)), -_hacia * minf(rapidez, 12.0) * 0.5, clampf(rapidez / 8.0, 0.6, 1.6))
	# Suspensión: se sienta atrás al acelerar, rebota en los pozos y se ladea
	# (resorte con amortiguador).
	var pozos := clampf(_rapidez / 8.0, 0.0, 1.0)
	var bache := (sin(_recorrido * 2.3) * 0.6 + sin(_recorrido * 5.3 + 1.0) * 0.4) * pozos
	var lado := sin(_recorrido * 1.6 + 0.5) * pozos
	var quiere_cabeceo := clampf(aceleracion * 0.006, -0.04, 0.04) + bache * 0.012
	var quiere_rolido := lado * 0.018
	_cabeceo_v += ((quiere_cabeceo - _cabeceo) * 70.0 - _cabeceo_v * 7.0) * delta
	_cabeceo += _cabeceo_v * delta
	_rolido_v += ((quiere_rolido - _rolido) * 60.0 - _rolido_v * 6.0) * delta
	_rolido += _rolido_v * delta
	# Prendido, el diésel hace temblar todo; al arrancar, un sacudón.
	_sacudon = move_toward(_sacudon, 0.0, delta * 1.6)
	var tiembla := (0.0025 * (1.0 - 0.5 * pozos) if prendido else 0.0) + 0.018 * _sacudon * _sacudon
	_carroceria.position = _base + Vector3(0.0, sin(_tiempo * 71.0) * tiembla + bache * 0.025, 0.0)
	_carroceria.rotation = Vector3(_cabeceo + sin(_tiempo * 29.0) * tiembla * 0.5, 0.0, _rolido + sin(_tiempo * 43.0) * tiembla * 0.8)
	if _ralenti.playing:
		_ralenti.pitch_scale = 1.0 + clampf(_rapidez / 14.0, 0.0, 1.0) * 0.9
		_ralenti.volume_db = -6.0 + clampf(_rapidez / 6.0, 0.0, 1.0) * 6.0


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable:
		return
	if jugador.tiene_oro and prendido:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()
