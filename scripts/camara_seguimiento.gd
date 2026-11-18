class_name CamaraSeguimiento
extends Camera3D
## Cámara detrás del jugador, mirándolo desde arriba (~30 grados).
## El mouse la gira alrededor del jugador (y sube o baja el ángulo); el
## movimiento del jugador es relativo a hacia dónde mira la cámara.
## Sin mouse: Z y X (o coma y punto) la giran, y si el mouse lleva un rato
## quieto, caminar de costado la va girando hacia ese lado.
## Los árboles que tapan al jugador se vuelven transparentes.

const ALFA_ARBOL_TRANSPARENTE := 0.25
const MAX_OBSTACULOS := 64
const ANCHO_PASILLO := 7.0
const ALTO_PASILLO := 7.0
## Radianes por segundo que gira con las teclas.
const GIRO_TECLAS := 2.2
const SENSIBILIDAD_BASE := 0.004
## Radianes por segundo que acompaña al caminar de costado, y segundos que el
## mouse tiene que llevar quieto para que lo haga (si no, le pelearía la
## puntería a quien juega con mouse).
const GIRO_ACOMPANAR := 1.1
const ESPERA_ACOMPANAR := 2.5

@export var objetivo: Node3D
@export_range(10.0, 80.0) var angulo_grados := 30.0
@export var distancia := 14.0
@export var suavizado := 6.0
## Punto del personaje al que apunta la cámara (más o menos el pecho).
@export var altura_mira := 1.2
## Si es falso, la cámara se queda quieta y solo gira para mirar al objetivo.
@export var seguir_posicion := true
## Radianes que gira por cada píxel que se mueve el mouse.
@export var sensibilidad := 0.004
@export var angulo_minimo := 12.0
@export var angulo_maximo := 60.0

## Giro alrededor del jugador (0 = detrás, mirando hacia -Z).
var giro := 0.0
## Las pruebas corren sin mouse atrapado: con esto giran igual.
var girar_sin_mouse_atrapado := false

var _mouse_quieto := INF
var _sentido_vertical := 1.0

var _transparentes := {}
var _sacudida := 0.0
var _fuerza_sacudida := 0.0
var _pasillo := BoxShape3D.new()


func _ready() -> void:
	add_to_group("camara_de_juego")
	aplicar_ajustes()
	if objetivo:
		global_position = _posicion_deseada()
		look_at(objetivo.global_position + Vector3.UP * altura_mira)


func _unhandled_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseMotion
	if mouse and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and seguir_posicion:
		_mouse_quieto = 0.0
		giro -= mouse.relative.x * sensibilidad
		angulo_grados = clampf(
			angulo_grados + rad_to_deg(mouse.relative.y * sensibilidad) * _sentido_vertical,
			angulo_minimo, angulo_maximo
		)


## Sensibilidad del mouse (1 a 10; con 5, la de siempre) e inversión del eje
## vertical, de la pestaña Controles de Ajustes.
func aplicar_ajustes() -> void:
	sensibilidad = SENSIBILIDAD_BASE * Ajustes.numero("sensibilidad") / 5.0
	_sentido_vertical = -1.0 if Ajustes.numero("invertir_vertical") == 1 else 1.0


## Hacia dónde mira la cámara, en el piso (para moverse y apuntar).
func adelante() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, giro)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(objetivo):
		return
	_girar_con_el_teclado(delta)
	if seguir_posicion:
		var paso := minf(suavizado * delta, 1.0)
		global_position = global_position.lerp(_posicion_deseada(), paso)
	look_at(objetivo.global_position + Vector3.UP * altura_mira)
	_aplicar_sacudida(delta)
	_aclarar_arboles_que_tapan()


## Solo jugando (con el mouse atrapado): en los menús y en las pruebas, que
## aprietan las mismas acciones, la cámara no se mueve sola.
func _girar_con_el_teclado(delta: float) -> void:
	_mouse_quieto += delta
	var jugador := objetivo as Jugador
	if not seguir_posicion or jugador == null or not jugador.controlable:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not girar_sin_mouse_atrapado:
		return
	var teclas := Input.get_axis("camara_izquierda", "camara_derecha")
	if teclas != 0.0:
		giro -= teclas * GIRO_TECLAS * delta
	elif _mouse_quieto > ESPERA_ACOMPANAR:
		giro -= Input.get_axis("izquierda", "derecha") * GIRO_ACOMPANAR * delta


## Golpes, disparos y el gorila sacuden la imagen un instante.
func sacudir(fuerza: float, segundos: float) -> void:
	if fuerza >= _fuerza_sacudida * _sacudida:
		_fuerza_sacudida = fuerza
		_sacudida = maxf(segundos, 0.01)


func _aplicar_sacudida(delta: float) -> void:
	_sacudida = maxf(_sacudida - delta, 0.0)
	var fuerza := _fuerza_sacudida * minf(_sacudida * 4.0, 1.0)
	h_offset = randf_range(-fuerza, fuerza)
	v_offset = randf_range(-fuerza, fuerza)


func _posicion_deseada() -> Vector3:
	var angulo := deg_to_rad(angulo_grados)
	var desfase := Vector3(0.0, sin(angulo), cos(angulo)).rotated(Vector3.UP, giro) * distancia
	return objetivo.global_position + Vector3.UP * altura_mira + desfase


## Aclara los árboles en un "pasillo" ancho entre la cámara y el jugador,
## para que no tapen ni al jugador ni lo que tiene adelante.
func _aclarar_arboles_que_tapan() -> void:
	var hasta := objetivo.global_position + Vector3.UP
	var largo := global_position.distance_to(hasta)
	if largo < 0.5:
		return
	_pasillo.size = Vector3(ANCHO_PASILLO, ALTO_PASILLO, largo)
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = _pasillo
	consulta.collision_mask = Reglas.CAPA_MUNDO | Reglas.CAPA_FOLLAJE
	var centro := (global_position + hasta) / 2.0
	consulta.transform = Transform3D(Basis.looking_at(hasta - global_position), centro)
	var tapan := {}
	for choque in get_world_3d().direct_space_state.intersect_shape(consulta, MAX_OBSTACULOS):
		var cuerpo := choque["collider"] as Node
		if cuerpo and cuerpo.has_meta("arbol"):
			tapan[cuerpo.get_meta("arbol")] = true
	for arbol in _transparentes:
		if not tapan.has(arbol) and is_instance_valid(arbol):
			_transparente(arbol, false)
	for arbol in tapan:
		if not _transparentes.has(arbol):
			_transparente(arbol, true)
	_transparentes = tapan


func _transparente(arbol: Node, si: bool) -> void:
	for visual: GeometryInstance3D in arbol.get_meta("visuales"):
		visual.transparency = 1.0 - ALFA_ARBOL_TRANSPARENTE if si else 0.0
