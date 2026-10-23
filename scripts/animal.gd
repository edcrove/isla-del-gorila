class_name Animal
extends Enemigo
## Serpiente, pantera o cocodrilo. Ciclo de ataque:
## persigue -> se prepara (ojos rojos) -> ataca -> retrocede unos pasos -> espera -> vuelve.

enum Estado { QUIETO, PERSIGUIENDO, PREPARANDO, RETROCEDIENDO, ESPERANDO, MUERTO }

## Datos de cada especie. "tiempo_preparacion" es el aviso antes del mordiscón:
## si el jugador se aleja en ese tiempo, el ataque falla.
const ESPECIES := {
	"serpiente":
	{
		"vida": Reglas.VIDA_SERPIENTE,
		"velocidad": 3.6,
		"rango_ataque": 1.4,
		"tiempo_preparacion": 0.4,
		"tamano": Vector3(0.35, 0.3, 1.5),
		"color": Color(0.22, 0.38, 0.1),
	},
	"pantera":
	{
		"vida": Reglas.VIDA_PANTERA,
		"velocidad": 6.0,
		"rango_ataque": 1.7,
		"tiempo_preparacion": 0.45,
		"tamano": Vector3(0.6, 0.9, 1.6),
		"color": Color(0.06, 0.06, 0.07),
	},
	"cocodrilo":
	{
		"vida": Reglas.VIDA_COCODRILO,
		"velocidad": 3.2,
		"rango_ataque": 2.1,
		"tiempo_preparacion": 0.6,
		"tamano": Vector3(0.9, 0.5, 2.4),
		"color": Color(0.16, 0.24, 0.1),
	},
}

const RANGO_DETECCION := 13.0
const RANGO_OLVIDO := 26.0
const VELOCIDAD_RETROCESO := 3.0
## Pasos hacia atrás después de atacar.
const TIEMPO_RETROCESO := 0.6
## Pausa después de retroceder, antes de volver a atacar. Ajustar probando.
const TIEMPO_ENTRE_ATAQUES := 0.9
## Distancia a la que todavía sirve el ataque si el jugador se alejó un poco.
const TOLERANCIA_ATAQUE := 0.5

@export var especie := "serpiente"

## Otros animales del mismo grupo: cuando uno ve al jugador, avisa a los demás.
var manada: Array[Animal] = []
var objetivo: Jugador
var limite_radio := INF

var _estado := Estado.QUIETO
var _temporizador := 0.0
var _velocidad := 3.0
var _rango_ataque := 1.5
var _tiempo_preparacion := 0.5
var _tamano := Vector3.ONE
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _desvio := 0.0
var _lado_desvio := 1.0
var _cuerpo: Node3D
var _material_ojos: StandardMaterial3D
var _material_cuerpo: StandardMaterial3D
var _color: Color


func _ready() -> void:
	super._ready()
	var datos: Dictionary = ESPECIES[especie]
	vida = datos["vida"]
	vida_max = vida
	_velocidad = datos["velocidad"]
	_rango_ataque = datos["rango_ataque"]
	_tiempo_preparacion = datos["tiempo_preparacion"]
	_tamano = datos["tamano"]
	_color = datos["color"]
	_armar_cuerpo()


func centro() -> Vector3:
	return global_position + Vector3.UP * _tamano.y * 0.5


func radio() -> float:
	return maxf(_tamano.x, _tamano.z) * 0.5


func recibir_danio(cantidad: int, desde: Vector3) -> void:
	if not esta_vivo():
		return
	vida -= cantidad
	Sonido.efecto("golpe", -3.0)
	_destello()
	var empuje := global_position - desde
	empuje.y = 0.0
	if empuje.length() > 0.01:
		global_position += empuje.normalized() * 0.3
	if vida <= 0:
		_morir()
	elif _estado == Estado.QUIETO:
		alertar()


func alertar() -> void:
	if _estado != Estado.QUIETO or not esta_vivo():
		return
	_estado = Estado.PERSIGUIENDO
	Sonido.efecto(especie, -6.0, randf_range(0.9, 1.1))
	for companero in manada:
		if is_instance_valid(companero):
			companero.alertar()


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or objetivo == null:
		return
	_temporizador -= delta
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	var distancia := al_jugador.length() - radio()
	var hacia := al_jugador.normalized() if al_jugador.length() > 0.01 else Vector3.FORWARD
	var mover := Vector3.ZERO

	match _estado:
		Estado.QUIETO:
			if objetivo.vivo and distancia < RANGO_DETECCION:
				alertar()
		Estado.PERSIGUIENDO:
			if not objetivo.vivo or distancia > RANGO_OLVIDO:
				_estado = Estado.QUIETO
			elif distancia <= _rango_ataque:
				_estado = Estado.PREPARANDO
				_temporizador = _tiempo_preparacion
				_material_ojos.emission = Color(1.0, 0.1, 0.05)
			else:
				mover = _esquivar_obstaculos(hacia, delta) * _velocidad
		Estado.PREPARANDO:
			if _temporizador <= 0.0:
				_morder(distancia)
		Estado.RETROCEDIENDO:
			mover = -hacia * VELOCIDAD_RETROCESO
			if _temporizador <= 0.0:
				_estado = Estado.ESPERANDO
				_temporizador = TIEMPO_ENTRE_ATAQUES
		Estado.ESPERANDO:
			if _temporizador <= 0.0:
				_estado = Estado.PERSIGUIENDO

	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	_mantener_en_la_isla()
	if _estado != Estado.RETROCEDIENDO and al_jugador.length() > 0.01:
		rotation.y = Fabrica.angulo_hacia(hacia)


func _morder(distancia: float) -> void:
	_material_ojos.emission = Color(1.0, 0.85, 0.2)
	var tween := create_tween()
	tween.tween_property(_cuerpo, "position:z", -0.6, 0.08)
	tween.tween_property(_cuerpo, "position:z", 0.0, 0.15)
	if objetivo.vivo and distancia <= _rango_ataque + TOLERANCIA_ATAQUE:
		objetivo.recibir_danio(1, global_position)
	_estado = Estado.RETROCEDIENDO
	_temporizador = TIEMPO_RETROCESO


## Si choca contra un árbol, rodea un rato hacia un costado.
func _esquivar_obstaculos(direccion: Vector3, delta: float) -> Vector3:
	if is_on_wall() and _desvio <= 0.0:
		_desvio = 0.6
		_lado_desvio = 1.0 if randf() < 0.5 else -1.0
	if _desvio > 0.0:
		_desvio -= delta
		return direccion.rotated(Vector3.UP, _lado_desvio * deg_to_rad(70.0))
	return direccion


func _mantener_en_la_isla() -> void:
	var plano := Vector2(global_position.x, global_position.z)
	if plano.length() > limite_radio:
		plano = plano.normalized() * limite_radio
		global_position.x = plano.x
		global_position.z = plano.y


func _morir() -> void:
	_estado = Estado.MUERTO
	collision_layer = 0
	collision_mask = Reglas.CAPA_MUNDO
	_material_ojos.emission_enabled = false
	Efectos.polvo(get_parent(), global_position)
	Sonido.efecto("muerte", -6.0, randf_range(0.9, 1.1))
	var tween := create_tween()
	tween.tween_property(_cuerpo, "rotation:z", PI / 2.0, 0.4)
	tween.tween_interval(3.0)
	tween.tween_property(self, "scale", Vector3(1.0, 0.01, 1.0), 0.5)
	tween.tween_callback(queue_free)
	murio.emit(self)


func _destello() -> void:
	_material_cuerpo.albedo_color = Color(0.9, 0.9, 0.9)
	var tween := create_tween()
	tween.tween_property(_material_cuerpo, "albedo_color", _color, 0.2)


func _armar_cuerpo() -> void:
	add_child(Fabrica.colision_caja(_tamano, Vector3.UP * _tamano.y * 0.5))
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	var torso := Fabrica.caja(_tamano, _color, Vector3.UP * _tamano.y * 0.5)
	_material_cuerpo = torso.material_override
	_cuerpo.add_child(torso)

	# Ojos que brillan en la oscuridad.
	var ojo_izq := Fabrica.caja(Vector3.ONE * 0.08, Color(1.0, 0.85, 0.2), Vector3.ZERO, 4.0)
	_material_ojos = ojo_izq.material_override
	var ojo_der := MeshInstance3D.new()
	ojo_der.mesh = ojo_izq.mesh
	ojo_der.material_override = _material_ojos
	var alto_ojos := _tamano.y * 0.8
	var frente := -_tamano.z * 0.5 - 0.01
	ojo_izq.position = Vector3(-_tamano.x * 0.25, alto_ojos, frente)
	ojo_der.position = Vector3(_tamano.x * 0.25, alto_ojos, frente)
	_cuerpo.add_child(ojo_izq)
	_cuerpo.add_child(ojo_der)

	match especie:
		"pantera":
			_cuerpo.add_child(
				Fabrica.caja(
					Vector3(0.12, 0.12, 0.9), _color, Vector3(0.0, 0.7, _tamano.z * 0.5 + 0.4)
				)
			)
		"cocodrilo":
			# Hocico largo y cola.
			_cuerpo.add_child(
				Fabrica.caja(
					Vector3(0.5, 0.25, 0.9), _color, Vector3(0.0, 0.15, -_tamano.z * 0.5 - 0.4)
				)
			)
			_cuerpo.add_child(
				Fabrica.caja(
					Vector3(0.35, 0.3, 1.4), _color, Vector3(0.0, 0.15, _tamano.z * 0.5 + 0.7)
				)
			)
