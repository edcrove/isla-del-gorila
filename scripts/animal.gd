class_name Animal
extends Enemigo
## Serpiente, pantera o cocodrilo. Ciclo de ataque:
## persigue -> se prepara (ojos rojos) -> ataca -> retrocede unos pasos -> espera -> vuelve.
## Atacan de a uno: mientras uno persigue al jugador, los demás esperan quietos
## aunque lo vean, hasta que ese muera o lo pierda.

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
		"largo_modelo": 2.4,
	},
	"pantera":
	{
		"vida": Reglas.VIDA_PANTERA,
		"velocidad": 6.0,
		"rango_ataque": 1.7,
		"tiempo_preparacion": 0.45,
		"tamano": Vector3(0.6, 0.9, 1.6),
		"largo_modelo": 2.0,
	},
	"cocodrilo":
	{
		"vida": Reglas.VIDA_COCODRILO,
		"velocidad": 3.2,
		"rango_ataque": 2.1,
		"tiempo_preparacion": 0.6,
		"tamano": Vector3(0.9, 0.5, 2.4),
		"largo_modelo": 3.2,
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

## El animal que está persiguiendo al jugador ahora (uno solo a la vez).
static var _cazando: Animal = null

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
var _modelo: ModeloAnimal


func _ready() -> void:
	super._ready()
	var datos: Dictionary = ESPECIES[especie]
	vida = datos["vida"]
	vida_max = vida
	_velocidad = datos["velocidad"]
	_rango_ataque = datos["rango_ataque"]
	_tiempo_preparacion = datos["tiempo_preparacion"]
	_tamano = datos["tamano"]
	_armar_cuerpo(datos["largo_modelo"])


func centro() -> Vector3:
	return global_position + Vector3.UP * _tamano.y * 0.5


func radio() -> float:
	return maxf(_tamano.x, _tamano.z) * 0.5


func recibir_danio(cantidad: int, desde: Vector3) -> void:
	if not esta_vivo():
		return
	vida -= cantidad
	Sonido.efecto("golpe", -3.0)
	_modelo.destello()
	var empuje := global_position - desde
	empuje.y = 0.0
	if empuje.length() > 0.01:
		global_position += empuje.normalized() * 0.3
	if vida <= 0:
		_morir()
	elif _estado == Estado.QUIETO:
		alertar()


func alertar() -> void:
	if _estado != Estado.QUIETO or not esta_vivo() or not _es_mi_turno():
		return
	_cazando = self
	_estado = Estado.PERSIGUIENDO
	Sonido.efecto(especie, -6.0, randf_range(0.9, 1.1))


func _es_mi_turno() -> bool:
	return _cazando == null or _cazando == self or not is_instance_valid(_cazando)


func _soltar_turno() -> void:
	if _cazando == self:
		_cazando = null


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
				_soltar_turno()
			elif distancia <= _rango_ataque:
				_estado = Estado.PREPARANDO
				_temporizador = _tiempo_preparacion
				_modelo.preparar(true)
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
	var rapidez := Vector2(velocity.x, velocity.z).length()
	if _estado == Estado.RETROCEDIENDO:
		rapidez = -rapidez
	_modelo.mover(rapidez)
	_mantener_en_la_isla()
	if _estado != Estado.RETROCEDIENDO and al_jugador.length() > 0.01:
		rotation.y = Fabrica.angulo_hacia(hacia)


func _morder(distancia: float) -> void:
	_modelo.atacar()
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
	_soltar_turno()
	collision_layer = 0
	collision_mask = Reglas.CAPA_MUNDO
	_modelo.morir()
	Efectos.polvo(get_parent(), global_position)
	Sonido.efecto("muerte", -6.0, randf_range(0.9, 1.1))
	var tween := create_tween()
	tween.tween_interval(3.4)
	tween.tween_property(self, "scale", Vector3(1.0, 0.01, 1.0), 0.5)
	tween.tween_callback(queue_free)
	murio.emit(self)


func _armar_cuerpo(largo_modelo: float) -> void:
	add_child(Fabrica.colision_caja(_tamano, Vector3.UP * _tamano.y * 0.5))
	_modelo = ModeloAnimal.new()
	add_child(_modelo)
	_modelo.armar(especie, largo_modelo)
