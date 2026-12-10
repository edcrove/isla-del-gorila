class_name Recolectable
extends Area3D
## Bala o corazón tirado en el piso.
## La bala es un cartucho rojo de escopeta acostado en el suelo; el corazón, un
## amuleto rojo que flota bajo y gira. Los dos tienen un resplandor suave para
## verse de noche desde lejos.
## (Antes eran una cápsula amarilla y tres bolas rojas, muy brillantes: parecían
## marcadores de prueba al lado de la selva y los personajes.)

enum Tipo { BALA, CORAZON }

## Un cartucho real mide 7 cm: a ese tamaño no se ve desde la cámara.
const LARGO_CARTUCHO := 0.3
const RADIO_CARTUCHO := 0.055
## Medio ancho del amuleto y a qué altura flota.
const TAMANO_CORAZON := 0.2
const ALTURA_CORAZON := 0.45
const ROJO_CARTUCHO := Color(0.62, 0.07, 0.05)
const BRONCE := Color(0.78, 0.6, 0.28)
const ROJO_CORAZON := Color(0.7, 0.04, 0.07)

## Al arrancar cada nivel quedan en el piso, unos pasos adelante, estas
## balas y un corazón (además de lo que el jugador trae del nivel anterior).
const BALAS_AL_EMPEZAR := 5
const METROS_ADELANTE := 4.0

## Mallas y materiales compartidos por todos (se arman una sola vez).
static var _piezas := {}

var tipo := Tipo.BALA
var _visual: Node3D
var _resplandor: MeshInstance3D
var _tiempo := randf() * TAU


## Deja las balas y el corazón del arranque delante de "inicio", mirando hacia
## "adelante"; "altura" (x, z) los apoya en el suelo (si no, a la altura de
## "inicio"). Las balas, a la derecha del camino; el corazón, a la izquierda.
static func dejar_al_empezar(nivel: Node3D, inicio: Vector3, adelante: Vector3, altura := Callable()) -> void:
	adelante = (adelante * Vector3(1, 0, 1)).normalized()
	var derecha := adelante.cross(Vector3.UP)
	var centro := inicio + adelante * METROS_ADELANTE
	for i in BALAS_AL_EMPEZAR:
		var corrida := Vector3(cos(TAU * i / BALAS_AL_EMPEZAR), 0.0, sin(TAU * i / BALAS_AL_EMPEZAR)) * 0.45
		_dejar(nivel, Tipo.BALA, centro + derecha * 0.9 + corrida, altura, "balas_inicio")
	_dejar(nivel, Tipo.CORAZON, centro - derecha * 0.9, altura, "corazones_inicio")


static func _dejar(nivel: Node3D, cual: Tipo, lugar: Vector3, altura: Callable, grupo: String) -> void:
	var objeto := Recolectable.new()
	objeto.tipo = cual
	objeto.add_to_group(grupo)
	nivel.add_child(objeto)
	if altura.is_valid():
		lugar.y = float(altura.call(lugar.x, lugar.z))
	objeto.global_position = lugar


func _ready() -> void:
	collision_layer = Reglas.CAPA_RECOLECTABLES
	collision_mask = Reglas.CAPA_JUGADOR
	add_child(Fabrica.colision_esfera(0.6, Vector3.UP * 0.5))
	_visual = Node3D.new()
	add_child(_visual)
	if tipo == Tipo.BALA:
		_armar_cartucho()
	else:
		_armar_corazon()


func _physics_process(delta: float) -> void:
	_tiempo += delta
	# El resplandor late despacio; el corazón, además, flota y gira.
	_resplandor.transparency = 0.25 + 0.2 * sin(_tiempo * 2.2)
	if tipo == Tipo.CORAZON:
		_visual.position.y = ALTURA_CORAZON + sin(_tiempo * 2.0) * 0.05
		_visual.rotation.y = _tiempo * 1.2
	# Se revisa cada cuadro (y no solo al entrar) por si el jugador estaba
	# con 15 balas parado arriba y después disparó.
	for cuerpo in get_overlapping_bodies():
		var jugador := cuerpo as Jugador
		if jugador and jugador.vivo and _entregar(jugador):
			var color := Color(1.0, 0.8, 0.3) if tipo == Tipo.BALA else Color(1.0, 0.25, 0.3)
			Efectos.brillo(get_parent(), _visual.global_position + Vector3.UP * 0.2, color)
			queue_free()
			return


## Acostado en el piso, girado al azar y un poco torcido.
func _armar_cartucho() -> void:
	_visual.position.y = RADIO_CARTUCHO
	_visual.rotation = Vector3(PI / 2.0, randf() * TAU, 0.0)
	var largo_culote := LARGO_CARTUCHO * 0.28
	var cuerpo := MeshInstance3D.new()
	cuerpo.mesh = _cilindro("cuerpo", RADIO_CARTUCHO, LARGO_CARTUCHO - largo_culote)
	cuerpo.material_override = _material("cuerpo", ROJO_CARTUCHO, 0.55, 0.0, 0.5)
	cuerpo.position.y = largo_culote * 0.5
	_visual.add_child(cuerpo)
	var culote := MeshInstance3D.new()
	culote.mesh = _cilindro("culote", RADIO_CARTUCHO * 1.08, largo_culote)
	culote.material_override = _material("culote", BRONCE, 0.35, 0.9, 0.25)
	culote.position.y = -(LARGO_CARTUCHO - largo_culote) * 0.5
	_visual.add_child(culote)
	_resplandor = _halo(Color(1.0, 0.55, 0.2), 1.1, Vector3.ZERO)


func _armar_corazon() -> void:
	_visual.position.y = ALTURA_CORAZON
	var amuleto := MeshInstance3D.new()
	amuleto.mesh = _malla_corazon()
	amuleto.material_override = _material("corazon", ROJO_CORAZON, 0.22, 0.2, 0.9)
	_visual.add_child(amuleto)
	# La argolla de la que cuelga.
	var argolla := MeshInstance3D.new()
	if not _piezas.has("argolla"):
		var aro := TorusMesh.new()
		aro.inner_radius = TAMANO_CORAZON * 0.16
		aro.outer_radius = TAMANO_CORAZON * 0.26
		aro.rings = 12
		aro.ring_segments = 6
		_piezas["argolla"] = aro
	argolla.mesh = _piezas["argolla"]
	argolla.material_override = _material("culote", BRONCE, 0.35, 0.9, 0.25)
	argolla.rotation.x = PI / 2.0
	argolla.position.y = TAMANO_CORAZON * 0.82
	_visual.add_child(argolla)
	_resplandor = _halo(Color(1.0, 0.15, 0.2), 1.5, Vector3.ZERO)


static func _cilindro(clave: String, radio: float, alto: float) -> CylinderMesh:
	if not _piezas.has(clave):
		var malla := CylinderMesh.new()
		malla.top_radius = radio
		malla.bottom_radius = radio
		malla.height = alto
		malla.radial_segments = 10
		malla.rings = 1
		_piezas[clave] = malla
	return _piezas[clave]


static func _material(clave: String, color: Color, rugosidad: float, metal: float, brillo: float) -> StandardMaterial3D:
	var nombre := "material_" + clave
	if not _piezas.has(nombre):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = rugosidad
		mat.metallic = metal
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = brillo
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_piezas[nombre] = mat
	return _piezas[nombre]


## Charco de luz en el piso, debajo del objeto (más barato que una luz por
## objeto). Acostado y no mirando a la cámara: parado, el piso lo cortaba y
## se veía una cúpula con el borde duro.
func _halo(color: Color, tamano: float, posicion: Vector3) -> MeshInstance3D:
	if not _piezas.has("halo"):
		var degrade := Gradient.new()
		degrade.set_color(0, Color(1, 1, 1, 0.4))
		degrade.set_color(1, Color(1, 1, 1, 0.0))
		var textura := GradientTexture2D.new()
		textura.gradient = degrade
		textura.fill = GradientTexture2D.FILL_RADIAL
		textura.fill_from = Vector2(0.5, 0.5)
		textura.fill_to = Vector2(1.0, 0.5)
		textura.width = 64
		textura.height = 64
		_piezas["halo"] = textura
		var cuadro := QuadMesh.new()
		cuadro.size = Vector2.ONE
		_piezas["cuadro"] = cuadro
	var nombre := "material_halo_%s" % color.to_html()
	if not _piezas.has(nombre):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_texture = _piezas["halo"]
		mat.albedo_color = color
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_piezas[nombre] = mat
	var halo := MeshInstance3D.new()
	halo.mesh = _piezas["cuadro"]
	halo.material_override = _piezas[nombre]
	halo.scale = Vector3.ONE * tamano
	halo.rotation.x = -PI / 2.0
	halo.position = Vector3(posicion.x, 0.09, posicion.z)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(halo)
	return halo


## Corazón abombado: el contorno de un corazón, con un anillo intermedio y un
## punto al frente y otro atrás.
static func _malla_corazon() -> ArrayMesh:
	if _piezas.has("corazon"):
		return _piezas["corazon"]
	var puntos := 40
	var contorno: Array[Vector2] = []
	for i in puntos:
		var t := TAU * i / puntos
		var x := 16.0 * pow(sin(t), 3.0)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		contorno.append(Vector2(x, y) / 16.0 * TAMANO_CORAZON)
	var centro := Vector2(0.0, -0.1 * TAMANO_CORAZON)
	var grosor := TAMANO_CORAZON * 0.42
	var armador := SurfaceTool.new()
	armador.begin(Mesh.PRIMITIVE_TRIANGLES)
	armador.set_smooth_group(0)
	for lado in [1.0, -1.0]:
		for i in puntos:
			var a := contorno[i]
			var b := contorno[(i + 1) % puntos]
			var a_medio := centro + (a - centro) * 0.68
			var b_medio := centro + (b - centro) * 0.68
			var borde_a := Vector3(a.x, a.y, 0.0)
			var borde_b := Vector3(b.x, b.y, 0.0)
			var medio_a := Vector3(a_medio.x, a_medio.y, lado * grosor * 0.72)
			var medio_b := Vector3(b_medio.x, b_medio.y, lado * grosor * 0.72)
			var punta := Vector3(centro.x, centro.y, lado * grosor)
			var caras := [[borde_a, borde_b, medio_b], [borde_a, medio_b, medio_a], [medio_a, medio_b, punta]]
			for cara: Array in caras:
				if lado < 0.0:
					cara.reverse()
				for vertice: Vector3 in cara:
					armador.add_vertex(vertice)
	armador.index()
	armador.generate_normals()
	_piezas["corazon"] = armador.commit()
	return _piezas["corazon"]


func _entregar(jugador: Jugador) -> bool:
	if tipo == Tipo.BALA:
		return jugador.recoger_balas(1)
	return jugador.recoger_corazon()
