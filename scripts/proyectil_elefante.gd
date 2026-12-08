class_name ProyectilElefante
extends Node3D
## Lo que tira el elefante (ver Elefante):
##   AGUA: un chorro recto desde la trompa, a la altura del pecho, que barre de
##         costado. Empuja lejos y deja al jugador en el piso un segundo, sin
##         sacar corazones. Se esquiva agachado, detrás de algo (un tronco, una
##         roca, el baobab) o corriendo en contra del barrido.
##   TRONCO: vuela en arco hasta donde marca su sombra; al caer saca un
##         corazón al que esté debajo y después rueda unos metros: también
##         saca uno al que lo toca sin saltarlo.

enum Tipo { AGUA, TRONCO }

## El chorro: largo, alto sobre el piso del elefante, ancho que pega y
## cuánto empuja (Jugador.recibir_danio "fuerza").
const LARGO_CHORRO := 17.0
const ALTO_CHORRO := 1.25
const ANCHO_CHORRO := 0.8
const EMPUJE_CHORRO := 13.0
## Cuánto queda en el piso (casi sin poder moverse).
const EN_EL_PISO := 1.0
const VUELO_TRONCO := 1.35
const ALTO_ARCO := 5.0
## Al caer pega a esta distancia de donde cae; rodando, a esta del tronco.
const ALCANCE_CAIDA := 2.0
const ALCANCE_RODANDO := 1.0
const LARGO_TRONCO := 2.6
const RODAR := 5.0
const RAPIDEZ_RODAR := 5.0
const EMPUJE_TRONCO := 9.0

var tipo := Tipo.AGUA
var objetivo: Jugador
## AGUA: desde dónde y hacia qué ángulos barre (radianes, como Fabrica.angulo_hacia).
var origen := Vector3.ZERO
var angulo_desde := 0.0
var angulo_hasta := 0.0
var duracion := 1.2
## TRONCO: dónde cae y hacia dónde rueda.
var destino := Vector3.ZERO
var rodar_hacia := Vector3.FORWARD
## Para el bot y las pruebas: hacia dónde apunta el chorro ahora.
var direccion := Vector3.FORWARD
var activo := true

var _t := 0.0
var _pego := false
var _chorro: MeshInstance3D
var _tronco: MeshInstance3D
var _sombra: MeshInstance3D
var _desde := Vector3.ZERO
var _rodado := 0.0
var _cayo := false


func _ready() -> void:
	if tipo == Tipo.AGUA:
		var malla := CylinderMesh.new()
		malla.top_radius = 0.22
		malla.bottom_radius = 0.45
		malla.height = LARGO_CHORRO
		var agua := StandardMaterial3D.new()
		agua.albedo_color = Color(0.75, 0.82, 0.88, 0.55)
		agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		agua.roughness = 0.1
		agua.emission_enabled = true
		agua.emission = Color(0.3, 0.35, 0.4)
		_chorro = MeshInstance3D.new()
		_chorro.mesh = malla
		_chorro.material_override = agua
		_chorro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_chorro)
		Sonido.efecto("golpe_suelo", -8.0, 1.6)
	else:
		_desde = global_position
		var malla := CylinderMesh.new()
		malla.top_radius = 0.26
		malla.bottom_radius = 0.28
		malla.height = LARGO_TRONCO
		_tronco = MeshInstance3D.new()
		_tronco.mesh = malla
		_tronco.material_override = Fabrica.material_textura("corteza", 0.6, Color(0.6, 0.5, 0.42))
		add_child(_tronco)
		var disco := CylinderMesh.new()
		disco.top_radius = ALCANCE_CAIDA
		disco.bottom_radius = ALCANCE_CAIDA
		disco.height = 0.02
		var oscuro := StandardMaterial3D.new()
		oscuro.albedo_color = Color(0.05, 0.03, 0.02, 0.5)
		oscuro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		oscuro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_sombra = MeshInstance3D.new()
		_sombra.mesh = disco
		_sombra.material_override = oscuro
		_sombra.top_level = true
		add_child(_sombra)
		_sombra.global_position = destino + Vector3.UP * 0.05


func _physics_process(delta: float) -> void:
	_t += delta
	if tipo == Tipo.AGUA:
		_barrer()
	else:
		_volar_y_rodar(delta)


func _barrer() -> void:
	var parte := clampf(_t / duracion, 0.0, 1.0)
	var angulo := lerp_angle(angulo_desde, angulo_hasta, parte)
	direccion = Vector3(-sin(angulo), 0.0, -cos(angulo))
	var alto := origen + Vector3.UP * ALTO_CHORRO
	global_position = alto
	# El cilindro va a lo largo de su eje Y: se lo acuesta en la dirección del chorro.
	var costado := direccion.cross(Vector3.UP).normalized()
	_chorro.global_transform = Transform3D(
		Basis(costado, direccion, costado.cross(direccion)), alto + direccion * LARGO_CHORRO * 0.5
	)
	if not _pego and objetivo and objetivo.vivo and _toca_al_jugador(alto):
		_pego = true
		objetivo._empuje = (objetivo.global_position - origen) * Vector3(1, 0, 1)
		objetivo._empuje = objetivo._empuje.normalized() * EMPUJE_CHORRO
		objetivo.frenar(0.1, EN_EL_PISO)
		Sonido.efecto("dano", -4.0, 1.3)
		Efectos.sacudir(objetivo, 0.3, 0.3)
	if parte >= 1.0:
		activo = false
		queue_free()


## Lo toca si está a lo largo del chorro, cerca de su línea, parado (agachado
## pasa por debajo) y sin nada sólido en el medio.
func _toca_al_jugador(alto: Vector3) -> bool:
	var al_jugador := (objetivo.global_position - origen) * Vector3(1, 0, 1)
	var adelante := al_jugador.dot(direccion)
	if adelante < 0.0 or adelante > LARGO_CHORRO:
		return false
	if (al_jugador - direccion * adelante).length() > ANCHO_CHORRO:
		return false
	var cabeza := objetivo.global_position.y + (Jugador.ALTURA_AGACHADO if objetivo.agachado else Jugador.ALTURA_PARADO)
	if cabeza < alto.y - 0.1 or objetivo.global_position.y > alto.y + 0.3:
		return false
	var hasta := objetivo.global_position + Vector3.UP * minf(ALTO_CHORRO, cabeza - objetivo.global_position.y - 0.1)
	var consulta := PhysicsRayQueryParameters3D.create(alto, hasta, Reglas.CAPA_MUNDO)
	return get_world_3d().direct_space_state.intersect_ray(consulta).is_empty()


func _volar_y_rodar(delta: float) -> void:
	if not _cayo:
		var parte := clampf(_t / VUELO_TRONCO, 0.0, 1.0)
		var punto := _desde.lerp(destino, parte)
		punto.y = lerpf(_desde.y, destino.y + 0.28, parte) + ALTO_ARCO * 4.0 * parte * (1.0 - parte)
		global_position = punto
		_tronco.rotation = Vector3(_t * 5.0, 0.0, PI / 2.0)
		_sombra.scale = Vector3.ONE * (0.4 + 0.6 * parte)
		if parte >= 1.0:
			_caer()
		return
	if _rodado < RODAR:
		var paso := RAPIDEZ_RODAR * delta
		_rodado += paso
		global_position += rodar_hacia * paso
		_tronco.rotation.x += paso / 0.28
		if not _pego and objetivo and objetivo.vivo and _rodando_toca():
			_pego = true
			objetivo.recibir_danio(1, global_position - rodar_hacia, EMPUJE_TRONCO)
	elif _t > VUELO_TRONCO + 3.5:
		activo = false
		queue_free()


func _caer() -> void:
	_cayo = true
	_sombra.visible = false
	Sonido.efecto("golpe_suelo", -2.0)
	Efectos.polvo(get_parent(), destino)
	# Rueda de costado: el largo del tronco queda cruzado a donde va.
	basis = Basis.looking_at(rodar_hacia)
	_tronco.rotation = Vector3(0.0, 0.0, PI / 2.0)
	if objetivo and objetivo.vivo and not objetivo.fuera_de_alcance(destino.y):
		var al_jugador := (objetivo.global_position - destino) * Vector3(1, 0, 1)
		if al_jugador.length() < ALCANCE_CAIDA:
			_pego = true
			objetivo.recibir_danio(1, destino, EMPUJE_TRONCO)


## Rodando lo toca si está a la altura del piso (no saltando) y pegado al
## tronco, a lo largo de él.
func _rodando_toca() -> bool:
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var de_frente := absf(al_jugador.dot(rodar_hacia))
	var a_lo_largo := absf(al_jugador.dot(rodar_hacia.cross(Vector3.UP)))
	return de_frente < ALCANCE_RODANDO and a_lo_largo < LARGO_TRONCO * 0.5 + 0.3 and objetivo.global_position.y < destino.y + 0.45
