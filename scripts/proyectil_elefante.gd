class_name ProyectilElefante
extends Node3D
## Lo que tira el elefante (ver Elefante):
##   AGUA: un chorro de gotas que salen de la punta de la trompa y vuelan con
##         gravedad y rozamiento del aire: hacen un arco, caen y salpican en
##         el piso. El elefante apunta al pecho del jugador y barre de
##         costado. La gota que lo toca lo deja aturdido 1 s (ver
##         Jugador.aturdir), sin sacar corazones. Se esquiva agachado (el
##         arco pasa por arriba), detrás de algo (las gotas chocan con las
##         rocas, los troncos y el baobab), o acercándose o alejándose (el
##         arco pasa alto o cae antes).
##   TRONCO: un tronco de verdad (corteza y anillos en el corte) que vuela en
##         tiro parabólico girando, hasta donde lo marca el aro del piso; al
##         caer saca un corazón al que esté debajo y después rueda unos
##         metros: también saca uno al que lo toca sin saltarlo.

enum Tipo { AGUA, TRONCO }

const TRONCO := "res://assets/modelos/sabana/tronco/tronco.glb"

## El chorro. Hasta dónde llega como mucho (para el bot) y a qué altura sobre
## los pies del jugador apunta.
const LARGO_CHORRO := 17.0
const ALTO_CHORRO := 1.35
## Rapidez con que sale el agua de la trompa (m/s) y rozamiento del aire (1/s).
const RAPIDEZ_AGUA := 15.0
const ROZAMIENTO := 0.45
## Paquetes de gotas por segundo; cada uno es una gota grande (la que pega),
## dos chicas que se abren y una nube de rocío, más lenta y transparente.
const GOTAS_POR_SEGUNDO := 110.0
const POR_PAQUETE := 4
const VIDA_GOTA := 2.5
## Radio del cuerpo del jugador para el chorro.
const ANCHO_CHORRO := 0.45
const ATURDIDO := 1.0
## Un empujoncito del agua (m/s), mucho menos que un golpe.
const EMPUJE_CHORRO := 4.0
## El tronco: cuánto tarda en llegar, cuánto gira por segundo en el aire.
const VUELO_TRONCO := 1.5
const GIRO_TRONCO := 7.0
## Al caer pega a esta distancia de donde cae; rodando, a esta del tronco.
const ALCANCE_CAIDA := 2.0
const ALCANCE_RODANDO := 1.0
const LARGO_TRONCO := 2.75
const RADIO_TRONCO := 0.21
const RODAR := 5.0
const RAPIDEZ_RODAR := 5.0
const EMPUJE_TRONCO := 9.0

var tipo := Tipo.AGUA
var objetivo: Jugador
## Lo que tiran los jefes: al morir el jefe, lo que todavía vuela deja de
## lastimar (si no, se podía perder el último corazón después de ganar).
const GRUPO := "proyectiles_jefe"
## AGUA: de dónde sale (si hay modelo, la punta de su trompa) y hacia qué
## ángulos barre (radianes, como Fabrica.angulo_hacia).
var modelo: ModeloElefante
var origen := Vector3.ZERO
var angulo_desde := 0.0
var angulo_hasta := 0.0
var duracion := 1.2
## TRONCO: dónde cae y hacia dónde rueda.
var destino := Vector3.ZERO
var rodar_hacia := Vector3.FORWARD
## TRONCO: si no es null, lo que vuela en lugar del tronco (las rocas o el
## hielo de los jefes de los niveles 4 a 8, ver Jefe).
var malla_propia: Node3D
## TRONCO: radio del aro (a quién pega al caer) y cuánto vuela. La tierra
## del zarpazo del oso cae antes y en aros más chicos (ver Jefe).
var alcance := ALCANCE_CAIDA
var vuelo := VUELO_TRONCO
## Para el bot y las pruebas: hacia dónde apunta el chorro ahora.
var direccion := Vector3.FORWARD
var activo := true

var _t := 0.0
var _pego := false
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
# Agua.
var _gotas: Array[Dictionary] = []
var _por_soltar := 0.0
var _elevacion := 0.0
var _azar := RandomNumberGenerator.new()
var _dibujo: MultiMeshInstance3D
# Tronco.
var _tronco: Node3D
var _marca: Node3D
var _aro: MeshInstance3D
var _sombra: MeshInstance3D
var _velocidad := Vector3.ZERO
var _eje_giro := Vector3.RIGHT
var _rodado := 0.0
var _cayo := false


func _ready() -> void:
	add_to_group(GRUPO)
	if tipo == Tipo.AGUA:
		_armar_agua()
	else:
		_armar_tronco()


func _physics_process(delta: float) -> void:
	_t += delta
	if tipo == Tipo.AGUA:
		_mover_agua(delta)
	else:
		_volar_y_rodar(delta)


# --- Agua -------------------------------------------------------------------


func _armar_agua() -> void:
	_azar.seed = 7
	_dibujo = MultiMeshInstance3D.new()
	_dibujo.top_level = true
	_dibujo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gota := SphereMesh.new()
	gota.radius = 0.5
	gota.height = 1.0
	gota.radial_segments = 8
	gota.rings = 4
	var agua := StandardMaterial3D.new()
	agua.albedo_color = Color(0.82, 0.9, 0.97, 1.0)
	agua.vertex_color_use_as_albedo = true
	agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua.roughness = 0.15
	agua.metallic_specular = 0.8
	agua.emission_enabled = true
	agua.emission = Color(0.42, 0.48, 0.55)
	gota.material = agua
	var varias := MultiMesh.new()
	varias.transform_format = MultiMesh.TRANSFORM_3D
	varias.use_colors = true
	varias.mesh = gota
	varias.instance_count = int(GOTAS_POR_SEGUNDO * (POR_PAQUETE + 1) * (duracion + VIDA_GOTA)) + 300
	varias.visible_instance_count = 0
	_dibujo.multimesh = varias
	add_child(_dibujo)
	_dibujo.global_transform = Transform3D.IDENTITY
	_elevacion = _apuntar()
	Sonido.efecto("chorro", -2.0)


func _boca() -> Vector3:
	if not (modelo and is_instance_valid(modelo)):
		return origen + Vector3.UP * 3.0
	# La punta de la trompa colgando puede rozar el piso (o meterse un poco
	# al mecerse): el agua sale siempre por arriba del piso.
	var punta := modelo.punta_de_la_trompa()
	if is_inside_tree():
		var consulta := PhysicsRayQueryParameters3D.create(punta + Vector3.UP * 2.0, punta + Vector3.DOWN * 1.0, Reglas.CAPA_MUNDO)
		var choque := get_world_3d().direct_space_state.intersect_ray(consulta)
		if not choque.is_empty():
			punta.y = maxf(punta.y, choque["position"].y + 0.25)
	return punta


## El ángulo hacia arriba con que tiene que salir el agua para pasar a la
## altura del pecho del jugador (sin agacharse) donde está ahora. Se busca
## tirando gotas de prueba con la misma física.
func _apuntar() -> float:
	var boca := _boca()
	var hasta := 6.0
	var alto := ALTO_CHORRO
	if objetivo:
		hasta = clampf(_plano(objetivo.global_position - boca).length(), 4.0, LARGO_CHORRO - 1.0)
		alto += objetivo.global_position.y - boca.y
	else:
		alto += origen.y - boca.y
	var bajo := deg_to_rad(-35.0)
	var arriba := deg_to_rad(40.0)
	for i in 20:
		var medio := (bajo + arriba) * 0.5
		if _altura_a(medio, hasta) < alto:
			bajo = medio
		else:
			arriba = medio
	return (bajo + arriba) * 0.5


## A qué altura (respecto de la boca) pasa una gota que sale con "elevacion"
## cuando avanzó "hasta" metros de costado.
func _altura_a(elevacion: float, hasta: float) -> float:
	var pos := Vector2.ZERO
	var vel := Vector2(cos(elevacion), sin(elevacion)) * RAPIDEZ_AGUA
	var paso := 1.0 / 120.0
	for i in 600:
		vel += (Vector2(0.0, -_gravedad) - vel * ROZAMIENTO) * paso
		pos += vel * paso
		if pos.x >= hasta:
			return pos.y
		if vel.x < 0.5:
			break
	return -100.0


func _mover_agua(delta: float) -> void:
	var parte := clampf(_t / duracion, 0.0, 1.0)
	var angulo := lerp_angle(angulo_desde, angulo_hasta, parte)
	direccion = Vector3(-sin(angulo), 0.0, -cos(angulo))
	var boca := _boca()
	global_position = boca
	if _t <= duracion:
		_por_soltar += GOTAS_POR_SEGUNDO * delta
		while _por_soltar >= 1.0:
			_por_soltar -= 1.0
			_soltar_paquete(boca)
	var espacio := get_world_3d().direct_space_state
	var vivas: Array[Dictionary] = []
	for gota in _gotas:
		gota["vida"] -= delta
		var antes: Vector3 = gota["pos"]
		var vel: Vector3 = gota["vel"]
		vel += (Vector3.DOWN * _gravedad - vel * ROZAMIENTO) * delta
		var ahora := antes + vel * delta
		gota["vel"] = vel
		if gota["vida"] <= 0.0:
			continue
		if gota["salpica"]:
			gota["pos"] = ahora
			if ahora.y > gota["piso"]:
				vivas.append(gota)
			continue
		if gota["grande"] and not _pego and _toca_al_jugador(ahora):
			_pegar(vel)
		var consulta := PhysicsRayQueryParameters3D.create(antes, ahora, Reglas.CAPA_MUNDO)
		var choque := espacio.intersect_ray(consulta)
		if not choque.is_empty():
			_salpicar(choque["position"], choque["normal"], gota["grande"], vivas)
			continue
		gota["pos"] = ahora
		vivas.append(gota)
	_gotas = vivas
	_dibujar()
	if _t > duracion and _gotas.is_empty():
		activo = false
		queue_free()


func _soltar_paquete(boca: Vector3) -> void:
	var costado := direccion.cross(Vector3.UP).normalized()
	for k in POR_PAQUETE:
		var rocio := k == POR_PAQUETE - 1
		var abre := 0.0 if k == 0 else _azar.randf_range(-0.06, 0.06) * (2.0 if rocio else 1.0)
		var sube := _elevacion + (0.0 if k == 0 else _azar.randf_range(-0.05, 0.045))
		var rapidez := RAPIDEZ_AGUA * (1.0 if k == 0 else _azar.randf_range(0.86, 1.03))
		if rocio:
			rapidez *= 0.8
		var hacia := (direccion + costado * abre).normalized()
		var vel := (hacia * cos(sube) + Vector3.UP * sin(sube)) * rapidez
		var tamano := 0.15
		var alfa := 0.7
		if rocio:
			tamano = _azar.randf_range(0.22, 0.36)
			alfa = 0.14
		elif k > 0:
			tamano = _azar.randf_range(0.05, 0.1)
			alfa = 0.6
		_gotas.append({
			"pos": boca + costado * _azar.randf_range(-0.08, 0.08), "vel": vel, "vida": VIDA_GOTA,
			"grande": k == 0, "salpica": false, "piso": 0.0, "tamano": tamano, "alfa": alfa,
		})


## Al chocar con el piso (o con una roca) la gota se abre en gotitas que saltan
## un poco para arriba y caen enseguida.
func _salpicar(punto: Vector3, normal: Vector3, grande: bool, vivas: Array[Dictionary]) -> void:
	var cuantas := 5 if grande else 1
	for i in cuantas:
		var al_costado := Vector3(_azar.randf_range(-1.0, 1.0), 0.0, _azar.randf_range(-1.0, 1.0))
		var vel := (normal * _azar.randf_range(1.5, 3.4) + al_costado * _azar.randf_range(0.6, 2.0))
		vivas.append({
			"pos": punto + normal * 0.05, "vel": vel, "vida": 0.5, "grande": false, "salpica": true,
			"piso": punto.y - 0.05, "tamano": _azar.randf_range(0.04, 0.08), "alfa": 0.6,
		})
	# Donde cae mucha agua, el piso queda mojado un rato.
	if grande and _azar.randf() < 0.25:
		var mancha := MeshInstance3D.new()
		var disco := CylinderMesh.new()
		disco.top_radius = _azar.randf_range(0.35, 0.6)
		disco.bottom_radius = disco.top_radius
		disco.height = 0.01
		disco.radial_segments = 12
		var mojado := StandardMaterial3D.new()
		mojado.albedo_color = Color(0.12, 0.06, 0.03, 0.35)
		mojado.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mojado.roughness = 0.15
		disco.material = mojado
		mancha.mesh = disco
		mancha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		get_parent().add_child(mancha)
		mancha.global_position = punto + Vector3.UP * 0.02
		var seca := mancha.create_tween()
		seca.tween_interval(1.5)
		seca.tween_property(mojado, "albedo_color:a", 0.0, 2.0)
		seca.tween_callback(mancha.queue_free)


func _dibujar() -> void:
	var varias := _dibujo.multimesh
	var n := mini(_gotas.size(), varias.instance_count)
	for i in n:
		var gota := _gotas[i]
		var vel: Vector3 = gota["vel"]
		var tamano: float = gota["tamano"]
		# Estirada a lo largo de hacia dónde va, como una gota que cae.
		var largo := tamano * clampf(1.0 + vel.length() * 0.09, 1.0, 2.6)
		var y := vel.normalized() if vel.length() > 0.01 else Vector3.UP
		var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
		var z := x.cross(y)
		varias.set_instance_transform(i, Transform3D(Basis(x * tamano, y * largo, z * tamano), gota["pos"]))
		varias.set_instance_color(i, Color(1, 1, 1, gota["alfa"]))
	varias.visible_instance_count = n


## La toca si la gota grande pasa por su cuerpo (agachado es más bajo).
func _toca_al_jugador(punto: Vector3) -> bool:
	if objetivo == null or not objetivo.vivo:
		return false
	var pies := objetivo.global_position
	if _plano(punto - pies).length() > ANCHO_CHORRO:
		return false
	var cabeza := pies.y + (Jugador.ALTURA_AGACHADO if objetivo.agachado else Jugador.ALTURA_PARADO)
	return punto.y > pies.y and punto.y < cabeza


func _pegar(vel: Vector3) -> void:
	_pego = true
	var empuje := _plano(vel)
	if empuje.length() > 0.01:
		objetivo._empuje = empuje.normalized() * EMPUJE_CHORRO
	objetivo.aturdir(ATURDIDO)
	Sonido.efecto("salpicon", -2.0)
	Efectos.sacudir(objetivo, 0.2, 0.25)


# --- Tronco -----------------------------------------------------------------


func _armar_tronco() -> void:
	_tronco = malla_propia if malla_propia != null else ProyectilElefante.malla_tronco()
	_tronco.visible = true
	add_child(_tronco)
	# Dónde cae: un aro que late y una sombra que crece mientras baja.
	_marca = Node3D.new()
	_marca.top_level = true
	add_child(_marca)
	_marca.global_position = destino + Vector3.UP * 0.06
	var aro := TorusMesh.new()
	aro.inner_radius = alcance - 0.14
	aro.outer_radius = alcance
	aro.rings = 40
	aro.ring_segments = 6
	var rojo := StandardMaterial3D.new()
	rojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rojo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo.albedo_color = Color(1.0, 0.35, 0.15, 0.85)
	_aro = MeshInstance3D.new()
	_aro.mesh = aro
	_aro.material_override = rojo
	_aro.scale = Vector3(1.0, 0.15, 1.0)
	_aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marca.add_child(_aro)
	var disco := CylinderMesh.new()
	disco.top_radius = alcance * 0.5
	disco.bottom_radius = alcance * 0.5
	disco.height = 0.02
	var oscuro := StandardMaterial3D.new()
	oscuro.albedo_color = Color(0.05, 0.03, 0.02, 0.45)
	oscuro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	oscuro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sombra = MeshInstance3D.new()
	_sombra.mesh = disco
	_sombra.material_override = oscuro
	_sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marca.add_child(_sombra)


## Tiro parabólico desde donde está ahora: la velocidad que lo lleva a
## "destino" en VUELO_TRONCO segundos. Lo llama el elefante al soltarlo, con
## el tronco ya donde lo tenía en la trompa.
func lanzar(desde: Transform3D) -> void:
	global_transform = desde
	_velocidad = (destino + Vector3.UP * RADIO_TRONCO - desde.origin) / vuelo
	_velocidad += Vector3.UP * 0.5 * _gravedad * vuelo
	# Gira de punta a punta, alrededor del eje de costado al tiro.
	var hacia := _plano(_velocidad).normalized()
	_eje_giro = hacia.cross(Vector3.UP).normalized() if hacia.length() > 0.1 else Vector3.RIGHT


## El tronco solo, mirando su largo a lo largo de X (el que el elefante tiene
## en la trompa y el que tira).
## El jefe murió: lo que ya tiró sigue cayendo, pero no lastima.
func desarmar() -> void:
	objetivo = null


static func malla_tronco() -> Node3D:
	var tronco: Node3D = (load(TRONCO) as PackedScene).instantiate()
	return tronco


func _volar_y_rodar(delta: float) -> void:
	if not _cayo:
		var parte := clampf(_t / vuelo, 0.0, 1.0)
		_velocidad += Vector3.DOWN * _gravedad * delta
		global_position += _velocidad * delta
		global_basis = Basis(_eje_giro, -GIRO_TRONCO * delta) * global_basis
		_sombra.scale = Vector3(1.0, 1.0, 1.0) * (0.3 + 1.2 * parte)
		_aro.scale = Vector3(1.0, 0.15, 1.0) * (1.0 + 0.06 * sin(_t * 18.0))
		(_aro.material_override as StandardMaterial3D).albedo_color.a = 0.55 + 0.4 * absf(sin(_t * 9.0))
		if parte >= 1.0:
			_caer()
		return
	if _rodado < RODAR:
		var paso := RAPIDEZ_RODAR * delta * (1.0 - _rodado / RODAR * 0.6)
		_rodado += paso
		global_position += rodar_hacia * paso
		global_basis = Basis(rodar_hacia.cross(Vector3.UP).normalized(), -paso / RADIO_TRONCO) * global_basis
		if not _pego and objetivo and objetivo.vivo and _rodando_toca():
			_pego = true
			objetivo.recibir_danio(1, global_position - rodar_hacia, EMPUJE_TRONCO)
	elif _t > vuelo + 3.5:
		activo = false
		queue_free()


func _caer() -> void:
	_cayo = true
	# Sin hacia dónde rodar (las rocas, el hielo, los frutos): queda donde cae.
	if rodar_hacia.length() < 0.1:
		_rodado = RODAR
	_marca.visible = false
	global_position = destino + Vector3.UP * RADIO_TRONCO
	Sonido.efecto("golpe_suelo", -2.0)
	Efectos.polvo(get_parent(), destino, 1.3)
	# Queda acostado cruzado a donde rueda (el largo, de costado). Sin hacia
	# dónde rodar, apoyado derecho con el giro que traía (con un costado nulo
	# la base quedaba con escala 0 y la piedra desaparecía).
	var costado := rodar_hacia.cross(Vector3.UP).normalized()
	if costado.length() < 0.5:
		var frente := (global_basis.z * Vector3(1, 0, 1)).normalized()
		costado = frente.cross(Vector3.UP).normalized() if frente.length() > 0.5 else Vector3.RIGHT
	global_basis = Basis(costado, Vector3.UP, costado.cross(Vector3.UP))
	if objetivo and objetivo.vivo and not objetivo.fuera_de_alcance(destino.y):
		var al_jugador := _plano(objetivo.global_position - destino)
		if al_jugador.length() < alcance:
			_pego = true
			objetivo.recibir_danio(1, destino, EMPUJE_TRONCO)


## Rodando lo toca si está a la altura del piso (no saltando) y pegado al
## tronco, a lo largo de él.
func _rodando_toca() -> bool:
	var al_jugador := _plano(objetivo.global_position - global_position)
	var de_frente := absf(al_jugador.dot(rodar_hacia))
	var a_lo_largo := absf(al_jugador.dot(rodar_hacia.cross(Vector3.UP)))
	return de_frente < ALCANCE_RODANDO and a_lo_largo < LARGO_TRONCO * 0.5 + 0.3 and objetivo.global_position.y < destino.y + 0.45


static func _plano(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
