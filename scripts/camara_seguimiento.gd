class_name CamaraSeguimiento
extends Camera3D
## Cámara detrás del jugador, mirándolo desde arriba (~30 grados).
## El mouse la gira alrededor del jugador (y sube o baja el ángulo); el
## movimiento del jugador es relativo a hacia dónde mira la cámara.
## Sin mouse: Z y X (o coma y punto) la giran, y si el mouse lleva un rato
## quieto, caminar de costado la va girando hacia ese lado. Con joystick, la
## palanca derecha la gira y la sube o baja.
## Para mirar al cielo (el águila) se sube el mouse o la palanca derecha. La cámara baja hasta el piso, detrás del
## jugador, y de ahí en más se inclina hacia arriba sin dejar de verlo.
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
## Grados por segundo que sube o baja con la palanca del joystick.
const GIRO_VERTICAL_PALANCA := 70.0
## Radianes por segundo que gira con la palanca derecha a fondo (con la
## sensibilidad en 5; la de Ajustes la escala igual que al mouse).
const GIRO_PALANCA := 2.6
## Lo más bajo que da la vuelta alrededor del jugador (en grados; negativo,
## por debajo de su pecho, mirándolo de abajo). Más abajo que esto ya no baja:
## se inclina hacia arriba, hasta angulo_minimo.
const ORBITA_MINIMA := -8.0
## Por debajo de este ángulo la cámara no se mete en el suelo ni en las rocas:
## se acerca al jugador. Por encima queda como siempre (con los árboles, que
## se vuelven transparentes, se acercaría a cada rato).
const ANGULO_SIN_CHOQUE := 12.0
## A cuánto del suelo o de la roca se queda, como mínimo.
const MARGEN_SUELO := 0.3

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
## Negativo: mira hacia el cielo (con -28, el centro de la imagen queda unos
## 20 grados por encima del horizonte y el jugador, abajo, a la vista).
@export var angulo_minimo := -28.0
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
## Grados que se abre la cámara corriendo.
const FOV_CORRIENDO := 9.0
## Encuadrar algo alto (el dragón volando, ver encuadrar): cuánto se aleja (de
## más, por la distancia de siempre), cuánto margen deja arriba de lo que
## encuadra y cuánto abajo del jugador (en grados).
const ALEJA_ENCUADRE := 1.8
const MARGEN_ENCUADRE := 7.0
const MARGEN_JUGADOR := 13.0
var _encuadre := 0.0
var _encuadre_punto := Vector3.ZERO
var _encuadre_cuadro := -10


## Mientras se llame cada cuadro de física, se aleja un poco y, si "punto"
## queda por encima de la imagen, levanta la vista lo justo para verlo sin
## perder al jugador (que queda más abajo). No gira hacia los costados: si el
## punto queda atrás, no cambia nada.
func encuadrar(punto: Vector3) -> void:
	_encuadre_punto = punto
	_encuadre_cuadro = Engine.get_physics_frames()


func _levantar_para_encuadrar() -> void:
	var local := global_transform.affine_inverse() * _encuadre_punto
	if local.z > -1.0:
		return
	var falta := rad_to_deg(atan2(local.y, -local.z)) - (fov * 0.5 - MARGEN_ENCUADRE)
	if falta <= 0.0:
		return
	falta = minf(falta, fov * 0.5 - MARGEN_JUGADOR)
	rotate_object_local(Vector3.RIGHT, deg_to_rad(falta * _encuadre))


func _ready() -> void:
	add_to_group("camara_de_juego")
	aplicar_ajustes()
	if objetivo:
		global_position = _posicion_deseada()
		look_at(objetivo.global_position + Vector3.UP * altura_mira)


## Se pone de golpe detrás del jugador, mirando hacia donde mira él: al
## cargar un nivel, después de que el nivel lo acomodó (si no, cruzaba
## volando hasta 300 m desde donde estaba al armarse).
func colocar() -> void:
	if not is_instance_valid(objetivo):
		return
	giro = objetivo.rotation.y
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
	var encuadra := 1.0 if Engine.get_physics_frames() - _encuadre_cuadro <= 2 else 0.0
	_encuadre = move_toward(_encuadre, encuadra, delta * 1.5)
	if seguir_posicion:
		var paso := minf(suavizado * delta, 1.0)
		global_position = global_position.lerp(_posicion_deseada(), paso)
		if angulo_grados < ANGULO_SIN_CHOQUE:
			_no_meterse_en_el_suelo()
	look_at(objetivo.global_position + Vector3.UP * altura_mira)
	# Más abajo de la órbita mínima ya no baja: levanta la vista.
	var hacia_el_cielo := ORBITA_MINIMA - angulo_grados
	if hacia_el_cielo > 0.0:
		rotate_object_local(Vector3.RIGHT, deg_to_rad(hacia_el_cielo))
	if _encuadre > 0.001:
		_levantar_para_encuadrar()
	_aplicar_sacudida(delta)
	_abrir_al_correr(delta)
	_aclarar_arboles_que_tapan()


## Corriendo, la cámara abre un poco el ángulo: se siente la velocidad.
var _fov_base := 0.0


func _abrir_al_correr(delta: float) -> void:
	if _fov_base == 0.0:
		_fov_base = fov
	var jugador := objetivo as Jugador
	var corre := jugador != null and jugador.corriendo_ahora() and Vector2(jugador.velocity.x, jugador.velocity.z).length() > 6.0
	fov = move_toward(fov, _fov_base + (FOV_CORRIENDO if corre else 0.0), delta * (14.0 if corre else 9.0))


## Solo jugando (con el mouse atrapado): en los menús y en las pruebas, que
## aprietan las mismas acciones, la cámara no se mueve sola.
func _girar_con_el_teclado(delta: float) -> void:
	_mouse_quieto += delta
	var jugador := objetivo as Jugador
	if not seguir_posicion or jugador == null or not jugador.controlable:
		return
	# Con el control no hace falta el mouse atrapado (si se soltó al cambiar
	# de ventana, la palanca derecha sigue girando la cámara).
	var con_control := Controles.usando_joystick
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not girar_sin_mouse_atrapado and not con_control:
		return
	var teclas := Controles.curva(Input.get_axis("camara_izquierda", "camara_derecha"))
	if teclas != 0.0:
		var rapidez := GIRO_PALANCA * Ajustes.numero("sensibilidad") / 5.0 if con_control else GIRO_TECLAS
		giro -= teclas * rapidez * delta
	elif _mouse_quieto > ESPERA_ACOMPANAR:
		giro -= Input.get_axis("izquierda", "derecha") * GIRO_ACOMPANAR * delta
	# Palanca hacia arriba: mira al cielo (como subir el mouse).
	var vertical := Controles.curva(Input.get_axis("camara_arriba", "camara_abajo"))
	if vertical != 0.0:
		angulo_grados = clampf(
			angulo_grados + vertical * GIRO_VERTICAL_PALANCA * delta * _sentido_vertical,
			angulo_minimo, angulo_maximo
		)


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


## Si entre el pecho del jugador y la cámara hay suelo o roca, la acerca hasta
## quedar de este lado (mirando de abajo, la órbita roza el piso).
func _no_meterse_en_el_suelo() -> void:
	var mira := objetivo.global_position + Vector3.UP * altura_mira
	var consulta := PhysicsRayQueryParameters3D.create(mira, global_position, Reglas.CAPA_MUNDO)
	if objetivo is CollisionObject3D:
		consulta.exclude = [(objetivo as CollisionObject3D).get_rid()]
	var choque := get_world_3d().direct_space_state.intersect_ray(consulta)
	if choque:
		var hacia_la_mira := (mira - global_position).normalized()
		global_position = (choque.position as Vector3) + hacia_la_mira * MARGEN_SUELO


func _posicion_deseada() -> Vector3:
	var angulo := deg_to_rad(maxf(angulo_grados, ORBITA_MINIMA))
	var desfase := Vector3(0.0, sin(angulo), cos(angulo)).rotated(Vector3.UP, giro) * distancia * (1.0 + ALEJA_ENCUADRE * _encuadre)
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
