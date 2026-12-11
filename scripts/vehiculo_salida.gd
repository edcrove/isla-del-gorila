class_name VehiculoSalida
extends Node3D
## El vehículo con que se escapa al final de los niveles 4 a 8 (lo que el
## barco, el helicóptero y el 4x4 en los primeros): el globo del desierto, el
## hidroavión del bosque, el trineo del Ártico, la lancha de la isla volcánica
## y el barco de río del Amazonas. Modelos de Tripo (ver CREDITOS.md).
## Espera quieto; con el tesoro "arrancar" lo prende (el quemador del globo,
## la hélice, el motor o los perros) y subirse termina el nivel: "salir" lo
## lleva lejos y la cámara lo sigue. Sin el tesoro, avisa (falta_oro).
## También sirve para el que trajo al jugador al empezar el nivel, quieto
## (sin "con_subida").

signal abordado(jugador: Jugador)
signal falta_oro

enum Modo { GLOBO, AVION, BARCO, TRINEO, AUTO }

## Por vehículo: el archivo, su largo (la medida más larga, metros), cómo se
## va, dónde va el jugador (en la caja del modelo: 0 abajo, 1 arriba) y el
## tamaño de la zona donde se sube.
const VEHICULOS := {
	"globo":
	{
		"archivo": "res://assets/modelos/vehiculos/globo/globo.glb", "modo": Modo.GLOBO,
		"asiento": Vector3(0.0, 0.25, 0.0), "zona": Vector3(10.0, 16.0, 21.0),
	},
	"hidroavion":
	{
		"archivo": "res://assets/modelos/vehiculos/hidroavion/hidroavion.glb", "modo": Modo.AVION,
		"asiento": Vector3(0.0, 0.62, -0.1), "zona": Vector3(10.0, 16.0, 21.0),
	},
	# El Dornier Wal "Uruguay" de Larre Borges (1927), en tamaño real: 22,5 m de
	# envergadura y dos motores en tándem (una hélice tira y la otra empuja).
	# "helices": centro de cada una (metros, en el modelo) y "radio_helice".
	# Una cabina abierta con dos asientos lado a lado (como en las fotos de
	# 1927, ver arte-concepto/referencias/hidroavion-uruguay/render/cabina_real.py):
	# el jugador va a la izquierda y el otro protagonista de copiloto
	# ("asiento_2"); parados en el fondo, asoman cabeza y hombros como pilotos.
	"hidroavion_uruguay":
	{
		"archivo": "res://assets/modelos/vehiculos/hidroavion_uruguay/hidroavion_uruguay.glb", "modo": Modo.AVION,
		"asiento": Vector3(-0.0147, 0.0877, -0.3347), "asiento_2": Vector3(0.0147, 0.0877, -0.3347),
		"zona": Vector3(10.0, 16.0, 21.0),
		"helices": [Vector3(0.0, 3.85, -4.83), Vector3(0.0, 3.85, 0.35)], "radio_helice": 1.59,
	},
	"trineo":
	{
		"archivo": "res://assets/modelos/vehiculos/trineo/trineo.glb", "modo": Modo.TRINEO,
		"asiento": Vector3(0.0, 0.45, 0.2), "zona": Vector3(10.0, 16.0, 21.0),
	},
	"lancha":
	{
		"archivo": "res://assets/modelos/vehiculos/lancha/lancha.glb", "modo": Modo.BARCO,
		"asiento": Vector3(0.0, 0.55, 0.15), "zona": Vector3(10.0, 16.0, 21.0),
	},
	# El que deja al jugador en la isla volcánica (solo llega: no se sube).
	"barco_pesquero":
	{
		"archivo": "res://assets/modelos/vehiculos/barco_pesquero/barco_pesquero.glb", "modo": Modo.BARCO,
		"asiento": Vector3(0.0, 0.5, 0.1), "zona": Vector3(10.0, 16.0, 21.0),
	},
	"barco_rio":
	{
		"archivo": "res://assets/modelos/vehiculos/barco_rio/barco_rio.glb", "modo": Modo.BARCO,
		"asiento": Vector3(0.0, 0.5, 0.2), "zona": Vector3(10.0, 16.0, 21.0),
	},
}

@export var nombre := "globo"
## Si se puede subir (el del final) o es solo el que trajo al jugador.
@export var con_subida := true
## Por dónde se va (puntos en x, z; la altura no cuenta): sigue la línea
## girando de a poco. Vacía: derecho hacia adelante. Los barcos se quedan a la
## altura del agua; el trineo y el auto siguen el piso y se inclinan con él.
var ruta: Array[Vector3] = []
## Dónde se sube, si no es junto al vehículo (en el mundo; NAN: junto a él).
## Para el barco que espera en el río, al pie del muelle dentro de la arena.
var lugar_subida := Vector3(NAN, NAN, NAN)
var asiento: Node3D
## El del copiloto, en los vehículos que lo tienen (si no, null).
var asiento_2: Node3D
var prendido := false
var _datos := {}
var _modelo: Node3D
var _caja := AABB()
var _subida: Area3D
var _avisado := false
var _llama: OmniLight3D
var _fuego: MeshInstance3D
var _helices: Array[MeshInstance3D] = []
var _tiempo := 0.0
var _inicio := Vector3.ZERO
var _hacia := Vector3.FORWARD
var _altura := Callable()
var _polvo := Callable()
var _polvo_espera := 0.0
var _rapidez := 0.0
var _antes := Vector3.ZERO
var _andando := false
var _espera_ladrido := 0.0


func _ready() -> void:
	_datos = VEHICULOS[nombre]
	_armar_modelo()
	# Espera justo afuera del borde de la zona del jefe (la pared invisible lo
	# separa): la zona de subida entra unos metros y adentro no estorba la
	# pelea. Solo el que trajo al jugador (sin subida) choca.
	if not con_subida:
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = Reglas.CAPA_MUNDO
		var choque := _caja.size * Vector3(0.8, 0.6, 0.8)
		if _datos["modo"] == Modo.GLOBO:
			choque = Vector3(_caja.size.x * 0.28, 1.2, _caja.size.z * 0.28)
		cuerpo.add_child(Fabrica.colision_caja(choque, Vector3(_caja.get_center().x, choque.y * 0.5, _caja.get_center().z)))
		add_child(cuerpo)
	asiento = Node3D.new()
	var lugar: Vector3 = _datos["asiento"]
	asiento.position = Vector3(lugar.x * _caja.size.x, lugar.y * (_caja.size.y if _datos["modo"] != Modo.GLOBO else 1.0), lugar.z * _caja.size.z)
	add_child(asiento)
	if _datos.has("asiento_2"):
		var lugar_2: Vector3 = _datos["asiento_2"]
		asiento_2 = Node3D.new()
		asiento_2.position = lugar_2 * _caja.size
		add_child(asiento_2)
	_armar_extras()
	if not con_subida:
		return
	var zona: Vector3 = _datos["zona"]
	_subida = Area3D.new()
	_subida.collision_layer = Reglas.CAPA_RECOLECTABLES
	_subida.collision_mask = Reglas.CAPA_JUGADOR
	# Alta: el vehículo puede quedar más abajo que el claro (en el agua).
	_subida.add_child(Fabrica.colision_caja(zona, Vector3.UP * (zona.y * 0.5 - 3.0)))
	_subida.body_entered.connect(_al_entrar)
	_subida.body_exited.connect(func(_c: Node3D) -> void: _avisado = false)
	add_child(_subida)
	if not is_nan(lugar_subida.x):
		_subida.top_level = true
		_subida.global_transform = Transform3D(Basis(), lugar_subida)
		(_subida.get_child(0) as CollisionShape3D).shape.size = Vector3(8.0, zona.y, 8.0)


## Carga el modelo (ya en metros, apoyado en el piso y mirando a -Z, ver
## tools/objeto_glb.py). Sin el archivo, una caja.
func _armar_modelo() -> void:
	var ruta: String = _datos["archivo"]
	if ResourceLoader.exists(ruta):
		_modelo = (load(ruta) as PackedScene).instantiate()
	else:
		_modelo = Fabrica.caja(Vector3(2.0, 1.5, 4.0), Color(0.6, 0.5, 0.4), Vector3.UP * 0.75)
	_modelo.name = "Modelo"
	add_child(_modelo)
	var primera := true
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var suya := malla.transform * malla.get_aabb()
		var nodo := malla.get_parent()
		while nodo != _modelo and nodo is Node3D:
			suya = (nodo as Node3D).transform * suya
			nodo = nodo.get_parent()
		_caja = suya if primera else _caja.merge(suya)
		primera = false
	if _modelo is MeshInstance3D:
		_caja = (_modelo as MeshInstance3D).get_aabb()
		_caja.position += _modelo.position


## El quemador del globo (llama y luz), la hélice del avión.
func _armar_extras() -> void:
	match _datos["modo"]:
		Modo.GLOBO:
			# El quemador va arriba de la canasta, debajo de la boca de la tela.
			var alto := minf(_caja.size.y * 0.3, 4.0)
			_fuego = MeshInstance3D.new()
			var cono := CylinderMesh.new()
			cono.top_radius = 0.0
			cono.bottom_radius = 0.22
			cono.height = 0.9
			_fuego.mesh = cono
			var llama := StandardMaterial3D.new()
			llama.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			llama.albedo_color = Color(1.0, 0.55, 0.15)
			llama.emission_enabled = true
			llama.emission = Color(1.0, 0.6, 0.2)
			llama.emission_energy_multiplier = 3.0
			_fuego.material_override = llama
			_fuego.position = Vector3(0.0, alto + 0.4, 0.0)
			_fuego.visible = false
			add_child(_fuego)
			_llama = OmniLight3D.new()
			_llama.light_color = Color(1.0, 0.6, 0.3)
			_llama.light_energy = 0.0
			_llama.omni_range = 8.0
			_llama.position = _fuego.position
			add_child(_llama)
		Modo.AVION:
			# Las hélices: un disco borroso que gira en cada una (sin datos, una
			# delante de la nariz).
			var lugares: Array = _datos.get("helices", [Vector3(0.0, _caja.get_center().y + _caja.size.y * 0.12, _caja.position.z - 0.05)])
			var radio: float = _datos.get("radio_helice", 1.0)
			for lugar: Vector3 in lugares:
				var helice := MeshInstance3D.new()
				var disco := CylinderMesh.new()
				disco.top_radius = radio
				disco.bottom_radius = radio
				disco.height = 0.02
				helice.mesh = disco
				var borroso := StandardMaterial3D.new()
				borroso.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				borroso.albedo_color = Color(0.15, 0.15, 0.15, 0.0)
				borroso.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				helice.material_override = borroso
				helice.rotation.x = PI / 2.0
				helice.position = lugar
				add_child(helice)
				_helices.append(helice)


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo:
		return
	if prendido:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()


## Con el tesoro: prende el quemador, la hélice, el motor o los perros.
func arrancar() -> void:
	prendido = true
	match _datos["modo"]:
		Modo.GLOBO:
			_fuego.visible = true
			_llama.light_energy = 3.0
			Sonido.efecto("motor_4x4_arranque", -8.0, 0.6)
		Modo.TRINEO:
			# Los perros no tienen motor: aúllan, contentos de salir.
			Sonido.efecto("perro_aullido", -2.0, 1.0)
		Modo.AVION:
			Sonido.efecto("motor_4x4_arranque", -2.0, 1.3)
			for helice in _helices:
				(helice.material_override as StandardMaterial3D).albedo_color.a = 0.35
			Efectos.humo(get_parent(), to_global(Vector3(0.0, _caja.get_center().y, _caja.position.z + 0.5)), global_basis.z)
		_:
			Sonido.efecto("motor_4x4_arranque", -2.0, 0.9)
			Efectos.humo(get_parent(), to_global(Vector3(0.0, _caja.size.y * 0.5, _caja.end.z)), global_basis.z + Vector3.UP * 0.3)
	if _subida:
		for cuerpo in _subida.get_overlapping_bodies():
			_al_entrar(cuerpo)


## Se va: el globo sube despacio y se deja llevar; el avión carretea por el
## agua y despega; el barco, la lancha y el trineo se alejan derecho. "polvo"
## recibe dónde, hacia dónde y el tamaño de lo que levanta (agua, nieve o
## polvo); con "altura" (x, z) el trineo sigue el piso (los barcos no: flotan).
func salir(segundos: float, polvo: Callable, altura := Callable()) -> Tween:
	_andando = true
	_polvo = polvo
	_altura = altura if _datos["modo"] in [Modo.TRINEO, Modo.AUTO] else Callable()
	_inicio = global_position
	if not ruta.is_empty():
		_preparar_ruta()
	_antes = global_position
	_hacia = (-global_basis.z * Vector3(1, 0, 1)).normalized()
	var tween := create_tween()
	match _datos["modo"]:
		Modo.GLOBO:
			Sonido.efecto("motor_4x4_acelera", -10.0, 0.5)
			tween.tween_method(_subir_globo, 0.0, 1.0, segundos).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		Modo.TRINEO:
			Sonido.efecto("perro_aullido", 0.0, 1.08)
			tween.tween_method(_avanzar, 0.0, 70.0, segundos).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		Modo.AVION:
			Sonido.efecto("motor_4x4_acelera", 0.0, 1.4)
			tween.tween_method(_despegar, 0.0, 1.0, segundos).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_:
			Sonido.efecto("motor_4x4_acelera", 0.0, 0.8)
			tween.tween_method(_avanzar, 0.0, 70.0, segundos).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return tween


## Metros por segundo a los que va saliendo (0 si está quieto).
func rapidez() -> float:
	return _rapidez if _andando else 0.0


func _subir_globo(parte: float) -> void:
	global_position = _inicio + Vector3.UP * parte * 38.0 + _hacia * parte * parte * 14.0
	rotation.z = sin(parte * 6.0) * 0.02


func _despegar(parte: float) -> void:
	var metros := parte * 160.0
	# Carretea 35 m por el agua y sube (empezaba a los 70 m y atravesaba la
	# orilla del lago chico del bosque).
	var sube := maxf(metros - 35.0, 0.0)
	global_position = _inicio + _hacia * metros + Vector3.UP * sube * 0.4
	rotation.x = minf(sube * 0.012, 0.2)


func _avanzar(metros: float) -> void:
	var lugar := _inicio + _hacia * metros
	var adelante := _hacia
	if not _ruta.is_empty():
		lugar = _en_la_ruta(metros)
		# El rumbo mira unos metros adelante: gira en arco, no de golpe.
		adelante = (_en_la_ruta(metros + 4.0) - _en_la_ruta(maxf(metros - 1.0, 0.0))) * Vector3(1, 0, 1)
		if adelante.length() > 0.01:
			rotation.y = Fabrica.angulo_hacia(adelante)
		lugar.y = _inicio.y
	if _altura.is_valid():
		lugar.y = _altura.call(lugar.x, lugar.z)
		_inclinar_con_el_piso(lugar)
	elif _datos["modo"] == Modo.BARCO:
		# Se mece un poco en el agua.
		lugar.y += sin(_tiempo * 1.7) * 0.06
		rotation.z = sin(_tiempo * 1.3) * 0.025
	global_position = lugar


## La ruta con el punto de partida adelante y sus largos acumulados.
var _ruta: Array[Vector3] = []
var _largos: Array[float] = []


func _preparar_ruta() -> void:
	_ruta = [_inicio * Vector3(1, 0, 1)]
	for punto in ruta:
		_ruta.append(punto * Vector3(1, 0, 1))
	_largos = [0.0]
	for i in range(1, _ruta.size()):
		_largos.append(_largos[-1] + _ruta[i].distance_to(_ruta[i - 1]))


## El punto a "metros" del principio de la ruta (pasado el final, sigue derecho).
func _en_la_ruta(metros: float) -> Vector3:
	for i in range(1, _ruta.size()):
		if metros <= _largos[i] or i == _ruta.size() - 1:
			var tramo := _largos[i] - _largos[i - 1]
			var parte := (metros - _largos[i - 1]) / maxf(tramo, 0.01)
			return _ruta[i - 1].lerp(_ruta[i], parte)
	return _ruta[0]


## El trineo y el auto acompañan la pendiente: cabecean y se ladean con el piso.
func _inclinar_con_el_piso(lugar: Vector3) -> void:
	var frente := -global_basis.z * Vector3(1, 0, 1)
	frente = frente.normalized() if frente.length() > 0.01 else _hacia
	var costado := frente.cross(Vector3.UP)
	var largo := maxf(_caja.size.z * 0.5, 1.0)
	var ancho := maxf(_caja.size.x * 0.5, 0.6)
	var delante: float = _altura.call(lugar.x + frente.x * largo, lugar.z + frente.z * largo)
	var detras: float = _altura.call(lugar.x - frente.x * largo, lugar.z - frente.z * largo)
	var derecha: float = _altura.call(lugar.x + costado.x * ancho, lugar.z + costado.z * ancho)
	var izquierda: float = _altura.call(lugar.x - costado.x * ancho, lugar.z - costado.z * ancho)
	rotation.x = lerp_angle(rotation.x, atan2(delante - detras, largo * 2.0), 0.3)
	rotation.z = lerp_angle(rotation.z, atan2(derecha - izquierda, ancho * 2.0), 0.3)


func _process(delta: float) -> void:
	_tiempo += delta
	if _fuego and _fuego.visible:
		var latido := 0.85 + 0.15 * sin(_tiempo * 23.0) + 0.1 * sin(_tiempo * 7.0)
		_fuego.scale = Vector3(1.0, latido, 1.0)
		_llama.light_energy = 2.5 * latido
	if prendido:
		for helice in _helices:
			helice.rotation.y += delta * 40.0
	# Los perros del trineo ladran de a ratos: esperando y corriendo.
	if _datos["modo"] == Modo.TRINEO and prendido:
		_espera_ladrido -= delta
		if _espera_ladrido <= 0.0:
			_espera_ladrido = randf_range(0.5, 1.4) if _andando else randf_range(1.2, 2.6)
			Sonido.efecto("perro_ladrido", -4.0, randf_range(0.9, 1.15))
	if not _andando or delta <= 0.0:
		return
	_rapidez = (global_position - _antes).length() / delta
	_antes = global_position
	_polvo_espera -= delta
	var en_el_piso: bool = _datos["modo"] != Modo.AVION or global_position.y < _inicio.y + 0.5
	if _polvo.is_valid() and _rapidez > 1.0 and _polvo_espera <= 0.0 and _datos["modo"] != Modo.GLOBO and en_el_piso:
		_polvo_espera = clampf(0.6 / _rapidez, 0.05, 0.2)
		for x in [-0.6, 0.6]:
			_polvo.call(to_global(Vector3(x * _caja.size.x * 0.5, 0.1, _caja.end.z)), -_hacia * minf(_rapidez, 12.0) * 0.4, clampf(_rapidez / 8.0, 0.6, 1.6))
