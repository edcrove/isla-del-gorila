extends CharacterBody3D
## Personaje: camina, corre con cansancio y se agacha.
## Mira hacia el mouse si se está usando; si no, hacia donde camina.

## Segundos que el mouse sigue mandando la puntería después de moverlo.
const TIEMPO_PUNTERIA_MOUSE := 2.0
const ALTURA_PARADO := 1.8
const ALTURA_AGACHADO := 1.0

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

var _tiempo_desde_mouse := INF
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var _colision: CollisionShape3D = $Colision
@onready var _cuerpo: Node3D = $Cuerpo


func _ready() -> void:
	aguante = aguante_max


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_tiempo_desde_mouse = 0.0


func _physics_process(delta: float) -> void:
	_tiempo_desde_mouse += delta
	_actualizar_agachado(Input.is_action_pressed("agacharse"))

	var entrada := Input.get_vector("izquierda", "derecha", "adelante", "atras")
	var direccion := Vector3(entrada.x, 0.0, entrada.y)
	var quiere_correr := Input.is_action_pressed("correr") and direccion != Vector3.ZERO
	var corriendo := quiere_correr and not cansado and not agachado
	_actualizar_aguante(corriendo, delta)

	var velocidad := velocidad_caminar
	if agachado:
		velocidad = velocidad_agachado
	elif corriendo:
		velocidad = velocidad_correr

	velocity.x = direccion.x * velocidad
	velocity.z = direccion.z * velocidad
	if not is_on_floor():
		velocity.y -= _gravedad * delta
	move_and_slide()

	_actualizar_mirada(direccion)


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
	rotation.y = atan2(-direccion_mirada.x, -direccion_mirada.z)


func _punto_del_mouse_en_el_suelo():
	var camara := get_viewport().get_camera_3d()
	if camara == null:
		return null
	var mouse := get_viewport().get_mouse_position()
	var suelo := Plane(Vector3.UP, global_position.y)
	return suelo.intersects_ray(camara.project_ray_origin(mouse), camara.project_ray_normal(mouse))
