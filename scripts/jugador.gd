class_name Jugador
extends CharacterBody3D
## Personaje: camina, corre con cansancio, se agacha y pelea con escopeta o machete.
## Mira hacia el mouse si se está usando; si no, hacia donde camina.

signal estado_cambiado
signal aviso(texto: String)
signal murio
## Recibió un golpe (para el destello rojo de la pantalla).
signal herido

enum Arma { ESCOPETA, MACHETE }

## Segundos que el mouse sigue mandando la puntería después de moverlo.
const TIEMPO_PUNTERIA_MOUSE := 2.0
const ALTURA_PARADO := 1.8
const ALTURA_AGACHADO := 1.0

const ALCANCE_ESCOPETA := 22.0
## Ayuda para apuntar: le pega al enemigo más alineado dentro de este ángulo.
const ANGULO_AUTOAPUNTADO := 18.0
const ESPERA_ESCOPETA := 0.55
const ALCANCE_MACHETE := 2.3
const ANGULO_MACHETE := 70.0
const ESPERA_MACHETE := 0.4
const TIEMPO_INVULNERABLE := 1.3
const FUERZA_EMPUJE := 7.0

@export var velocidad_caminar := 4.5
@export var velocidad_correr := 8.0
@export var velocidad_agachado := 2.0

@export_group("Cansancio")
@export var aguante_max := 100.0
## Cuánto aguante gasta por segundo corriendo (100 / 25 = 4 s de carrera).
@export var gasto_por_segundo := 25.0
## Cuánto recupera por segundo sin correr.
@export var recuperacion_por_segundo := 20.0
## Al agotarse, no puede volver a correr hasta recuperar este aguante.
@export var aguante_para_volver_a_correr := 40.0

var aguante := 0.0
var cansado := false
var agachado := false
var direccion_mirada := Vector3.FORWARD

var corazones := Reglas.CORAZONES_MAX
var balas := Reglas.BALAS_INICIALES
var arma := Arma.ESCOPETA
var tiene_oro := false
var vivo := true
var controlable := true
## Distancia máxima al centro de la isla (la pone la isla).
var limite_radio := INF

var _tiempo_desde_mouse := INF
var _espera_ataque := 0.0
var _invulnerable := 0.0
var _empuje := Vector3.ZERO
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _machete: Node3D
var _escopeta: Node3D

@onready var _colision: CollisionShape3D = $Colision
@onready var _cuerpo: Node3D = $Cuerpo


func _ready() -> void:
	add_to_group("jugador")
	aguante = aguante_max
	_armar_apariencia()
	_mostrar_arma()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_tiempo_desde_mouse = 0.0


func _physics_process(delta: float) -> void:
	_tiempo_desde_mouse += delta
	_espera_ataque = maxf(_espera_ataque - delta, 0.0)
	_actualizar_invulnerable(delta)

	var direccion := Vector3.ZERO
	var corriendo := false
	if controlable:
		_actualizar_agachado(Input.is_action_pressed("agacharse"))
		var entrada := Input.get_vector("izquierda", "derecha", "adelante", "atras")
		direccion = Vector3(entrada.x, 0.0, entrada.y)
		var quiere_correr := Input.is_action_pressed("correr") and direccion != Vector3.ZERO
		corriendo = quiere_correr and not cansado and not agachado
		if Input.is_action_just_pressed("cambiar_arma"):
			_cambiar_arma()
		if Input.is_action_just_pressed("disparar") and _espera_ataque == 0.0:
			_atacar()
	_actualizar_aguante(corriendo, delta)

	var velocidad := velocidad_caminar
	if agachado:
		velocidad = velocidad_agachado
	elif corriendo:
		velocidad = velocidad_correr

	_empuje = _empuje.move_toward(Vector3.ZERO, FUERZA_EMPUJE * 3.0 * delta)
	velocity.x = direccion.x * velocidad + _empuje.x
	velocity.z = direccion.z * velocidad + _empuje.z
	if not is_on_floor():
		velocity.y -= _gravedad * delta
	move_and_slide()
	_mantener_en_la_isla()

	if controlable:
		_actualizar_mirada(direccion)


# --- Vida y objetos ---------------------------------------------------------


func recibir_danio(cantidad: int, desde: Vector3) -> void:
	if not vivo or _invulnerable > 0.0:
		return
	corazones = maxi(corazones - cantidad, 0)
	_invulnerable = TIEMPO_INVULNERABLE
	var alejarse := global_position - desde
	alejarse.y = 0.0
	if alejarse.length() > 0.01:
		_empuje = alejarse.normalized() * FUERZA_EMPUJE
	Sonido.efecto("dano")
	Efectos.sacudir(self, 0.35, 0.3)
	herido.emit()
	estado_cambiado.emit()
	if corazones == 0:
		_morir()


func recoger_balas(cantidad: int) -> bool:
	if balas >= Reglas.BALAS_MAX:
		return false
	balas = mini(balas + cantidad, Reglas.BALAS_MAX)
	Sonido.efecto("bala", -4.0)
	estado_cambiado.emit()
	return true


## Siempre se agarra; si ya tiene 3 corazones queda en 3.
func recoger_corazon() -> bool:
	corazones = mini(corazones + 1, Reglas.CORAZONES_MAX)
	Sonido.efecto("corazon")
	estado_cambiado.emit()
	return true


func recoger_oro() -> void:
	tiene_oro = true
	estado_cambiado.emit()


## Para la escena de victoria: queda parado arriba del barco, sin control.
func subir_al_barco(asiento: Node3D) -> void:
	controlable = false
	_invulnerable = INF
	_actualizar_agachado(false)
	set_physics_process(false)
	_colision.disabled = true
	_cuerpo.visible = true
	reparent(asiento, false)
	position = Vector3.ZERO
	rotation = Vector3.ZERO


func _morir() -> void:
	vivo = false
	controlable = false
	_cuerpo.visible = true
	var tween := create_tween()
	tween.tween_property(_cuerpo, "rotation:x", -PI / 2.0, 0.5)
	tween.parallel().tween_property(_cuerpo, "position:y", 0.3, 0.5)
	murio.emit()


func _actualizar_invulnerable(delta: float) -> void:
	if _invulnerable <= 0.0:
		return
	_invulnerable -= delta
	# Parpadea mientras no le pueden pegar.
	_cuerpo.visible = _invulnerable <= 0.0 or not vivo or int(_invulnerable * 10.0) % 2 == 0


# --- Armas ------------------------------------------------------------------


func _cambiar_arma() -> void:
	arma = Arma.MACHETE if arma == Arma.ESCOPETA else Arma.ESCOPETA
	_mostrar_arma()
	estado_cambiado.emit()


func _mostrar_arma() -> void:
	_escopeta.visible = arma == Arma.ESCOPETA
	_machete.visible = arma == Arma.MACHETE


func _atacar() -> void:
	if arma == Arma.ESCOPETA:
		_disparar()
	else:
		_machetazo()


func _disparar() -> void:
	if balas <= 0:
		_espera_ataque = 0.3
		Sonido.efecto("sin_balas")
		aviso.emit("¡Sin balas! Juntá más o cambiá al machete con Q")
		return
	balas -= 1
	_espera_ataque = ESPERA_ESCOPETA
	Sonido.efecto("disparo", 0.0, randf_range(0.95, 1.05))
	var origen := global_position + Vector3.UP * (0.7 if agachado else 1.2)
	var fin := origen + direccion_mirada * ALCANCE_ESCOPETA
	var objetivo := _enemigo_en_la_mira()
	if objetivo:
		fin = objetivo.centro()
		objetivo.recibir_danio(Reglas.DANIO_TIRO, global_position)
		Efectos.impacto(get_parent(), fin)
	else:
		var choque := _rayo(origen, fin, Reglas.CAPA_MUNDO)
		if choque:
			fin = choque.position
			Efectos.impacto(get_parent(), fin, Efectos.ASTILLAS, 10)
	_fogonazo(origen, fin)
	Efectos.humo(get_parent(), origen + direccion_mirada * 0.8, direccion_mirada)
	Efectos.sacudir(self, 0.06, 0.1)
	estado_cambiado.emit()


func _machetazo() -> void:
	_espera_ataque = ESPERA_MACHETE
	Sonido.efecto("machete", 0.0, randf_range(0.9, 1.1))
	var tween := create_tween()
	_machete.rotation.y = deg_to_rad(70.0)
	tween.tween_property(_machete, "rotation:y", deg_to_rad(-70.0), 0.15)
	tween.tween_property(_machete, "rotation:y", 0.0, 0.1)
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var enemigo := nodo as Enemigo
		if enemigo == null or not enemigo.esta_vivo():
			continue
		var hacia := enemigo.global_position - global_position
		hacia.y = 0.0
		var distancia := hacia.length() - enemigo.radio()
		if distancia > ALCANCE_MACHETE:
			continue
		if distancia > 0.3 and rad_to_deg(direccion_mirada.angle_to(hacia)) > ANGULO_MACHETE:
			continue
		enemigo.recibir_danio(Reglas.DANIO_MACHETE, global_position)
		Efectos.impacto(get_parent(), enemigo.centro(), Efectos.IMPACTO, 8)


## El enemigo vivo más alineado con la mira, a la vista y en alcance.
func _enemigo_en_la_mira() -> Enemigo:
	var mejor: Enemigo = null
	var mejor_angulo := ANGULO_AUTOAPUNTADO
	var origen := global_position + Vector3.UP
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var enemigo := nodo as Enemigo
		if enemigo == null or not enemigo.esta_vivo():
			continue
		var hacia := enemigo.global_position - global_position
		hacia.y = 0.0
		if hacia.length() > ALCANCE_ESCOPETA + enemigo.radio():
			continue
		var angulo := rad_to_deg(direccion_mirada.angle_to(hacia))
		# Los grandes y cercanos ocupan más ángulo de la vista.
		var margen := rad_to_deg(atan2(enemigo.radio(), maxf(hacia.length(), 0.1)))
		angulo = maxf(angulo - margen, 0.0)
		if angulo >= mejor_angulo:
			continue
		if _rayo(origen, enemigo.centro(), Reglas.CAPA_MUNDO):
			continue
		mejor = enemigo
		mejor_angulo = angulo
	return mejor


func _rayo(desde: Vector3, hasta: Vector3, mascara: int) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, mascara, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(consulta)


func _fogonazo(desde: Vector3, hasta: Vector3) -> void:
	var largo := desde.distance_to(hasta)
	if largo < 0.1:
		return
	var traza := Fabrica.caja(Vector3(0.05, 0.05, largo), Color(1.0, 0.85, 0.4), Vector3.ZERO, 6.0)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.8, 0.4)
	luz.light_energy = 4.0
	luz.omni_range = 6.0
	var efecto := Node3D.new()
	efecto.add_child(traza)
	efecto.add_child(luz)
	get_parent().add_child(efecto)
	efecto.global_position = desde
	efecto.look_at(hasta)
	traza.position.z = -largo / 2.0
	get_tree().create_timer(0.07).timeout.connect(efecto.queue_free)


# --- Movimiento -------------------------------------------------------------


func _actualizar_aguante(corriendo: bool, delta: float) -> void:
	if corriendo:
		aguante = maxf(aguante - gasto_por_segundo * delta, 0.0)
		if aguante == 0.0:
			cansado = true
	else:
		aguante = minf(aguante + recuperacion_por_segundo * delta, aguante_max)
		if cansado and aguante >= aguante_para_volver_a_correr:
			cansado = false


func _actualizar_agachado(quiere: bool) -> void:
	if quiere == agachado:
		return
	agachado = quiere
	var altura := ALTURA_AGACHADO if agachado else ALTURA_PARADO
	var capsula := _colision.shape as CapsuleShape3D
	capsula.height = altura
	_colision.position.y = altura / 2.0
	_cuerpo.scale.y = altura / ALTURA_PARADO


func _mantener_en_la_isla() -> void:
	var plano := Vector2(global_position.x, global_position.z)
	if plano.length() > limite_radio:
		plano = plano.normalized() * limite_radio
		global_position.x = plano.x
		global_position.z = plano.y


func _actualizar_mirada(direccion: Vector3) -> void:
	if _tiempo_desde_mouse < TIEMPO_PUNTERIA_MOUSE:
		var punto = _punto_del_mouse_en_el_suelo()
		if punto != null:
			var hacia: Vector3 = punto - global_position
			hacia.y = 0.0
			if hacia.length() > 0.1:
				direccion_mirada = hacia.normalized()
	elif direccion != Vector3.ZERO:
		direccion_mirada = direccion.normalized()
	rotation.y = Fabrica.angulo_hacia(direccion_mirada)


func _punto_del_mouse_en_el_suelo():
	var camara := get_viewport().get_camera_3d()
	if camara == null:
		return null
	var mouse := get_viewport().get_mouse_position()
	var suelo := Plane(Vector3.UP, global_position.y)
	return suelo.intersects_ray(camara.project_ray_origin(mouse), camara.project_ray_normal(mouse))


# --- Apariencia (caja gris) -------------------------------------------------


func _armar_apariencia() -> void:
	var es_nena := Partida.personaje == Partida.Personaje.NENA
	var ropa := Color(0.75, 0.35, 0.15) if es_nena else Color(0.15, 0.35, 0.6)
	var malla: MeshInstance3D = $Cuerpo/Malla
	malla.material_override = Fabrica.material(ropa)
	var piel := Color(0.85, 0.65, 0.5)
	_cuerpo.add_child(Fabrica.esfera(0.28, piel, Vector3(0.0, 1.55, 0.0)))
	if es_nena:
		# Pelo con cola de caballo.
		_cuerpo.add_child(Fabrica.esfera(0.3, Color(0.25, 0.12, 0.05), Vector3(0.0, 1.62, 0.05)))
		_cuerpo.add_child(
			Fabrica.caja(
				Vector3(0.14, 0.4, 0.14), Color(0.25, 0.12, 0.05), Vector3(0.0, 1.45, 0.32)
			)
		)
	else:
		# Gorra con visera.
		_cuerpo.add_child(
			Fabrica.cilindro(0.3, 0.14, Color(0.1, 0.4, 0.15), Vector3(0.0, 1.76, 0.0))
		)
		_cuerpo.add_child(
			Fabrica.caja(Vector3(0.36, 0.04, 0.28), Color(0.1, 0.4, 0.15), Vector3(0.0, 1.72, -0.3))
		)

	_escopeta = Node3D.new()
	_escopeta.position = Vector3(0.3, 1.1, -0.2)
	_escopeta.add_child(
		Fabrica.caja(Vector3(0.1, 0.12, 0.9), Color(0.15, 0.1, 0.07), Vector3(0.0, 0.0, -0.3))
	)
	_cuerpo.add_child(_escopeta)

	_machete = Node3D.new()
	_machete.position = Vector3(0.35, 1.05, 0.0)
	_machete.add_child(
		Fabrica.caja(Vector3(0.06, 0.04, 0.7), Color(0.7, 0.72, 0.75), Vector3(0.0, 0.0, -0.45))
	)
	_cuerpo.add_child(_machete)
