class_name LandRover
extends Node3D
## El 4x4 de safari del final de la sabana: "Land Rover Series III" de
## m8mazay (Sketchfab, CC-BY 4.0, ver CREDITOS.md), verde, con la parrilla
## del techo cargada; se le esconden la chapa con la marca y la patente. Si el
## archivo no está, se arma por código (cuadrado, verde oliva, techo abierto
## con barra antivuelco, rueda de auxilio en el capó, bidones y una lona
## enrollada). Mira hacia -Z.
## Espera apagado en el camino de salida; con el tesoro prende las luces y el
## motor (arrancar). Subirse con el tesoro termina la partida: se va por el
## camino levantando polvo (salir).

signal abordado(jugador: Jugador)
signal falta_oro

const MODELO := "res://assets/modelos/vehiculos/land_rover/land_rover.glb"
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
	return _caja_de(modelo)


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
	Sonido.efecto("motor_4x4", -4.0)
	for cuerpo in _subida.get_overlapping_bodies():
		_al_entrar(cuerpo)


## Se va derecho por el camino, levantando polvo.
func salir(segundos: float, polvo: Callable) -> Tween:
	_andando = 1.0
	Sonido.efecto("motor_4x4", 0.0, 1.25)
	var tween := create_tween()
	var destino := global_position - global_basis.z * 70.0
	tween.tween_property(self, "global_position", destino, segundos).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in int(segundos * 3.0):
		get_tree().create_timer(i / 3.0).timeout.connect(func() -> void:
			if is_instance_valid(self):
				polvo.call(global_position + global_basis.z * 2.3)
		)
	return tween


func _process(delta: float) -> void:
	if _andando > 0.0:
		for rueda in _ruedas:
			rueda.rotation.x -= delta * 14.0


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable:
		return
	if jugador.tiene_oro and prendido:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()
