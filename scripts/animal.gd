class_name Animal
extends Enemigo
## Serpiente, pantera o cocodrilo. Ciclo de ataque:
## persigue -> se prepara (ojos rojos) -> ataca -> retrocede unos pasos -> espera -> vuelve.
## Atacan de a uno: mientras uno persigue al jugador, los demás esperan quietos
## aunque lo vean, hasta que ese muera o lo pierda. Si el jugador se le escapa
## (le saca unos metros más allá de donde lo ve), deja de perseguirlo y toma el
## turno el que esté más cerca de los que lo ven.

enum Estado { QUIETO, PERSIGUIENDO, PREPARANDO, RETROCEDIENDO, ESPERANDO, MUERTO }

## Datos de cada especie. "tiempo_preparacion" es el aviso antes del mordiscón:
## si el jugador se aleja en ese tiempo, el ataque falla. "giro" es cuánto puede
## girar el cuerpo (radianes por segundo): avanzan siempre hacia donde miran,
## así que para cambiar de dirección primero giran (no se deslizan de costado).
const ESPECIES := {
	"serpiente":
	{
		"vida": Reglas.VIDA_SERPIENTE,
		"velocidad": 3.6,
		"rango_ataque": 1.4,
		"tiempo_preparacion": 0.4,
		"tamano": Vector3(0.35, 0.3, 1.5),
		"largo_modelo": 2.4,
		"giro": 6.0,
	},
	"pantera":
	{
		"vida": Reglas.VIDA_PANTERA,
		"velocidad": 6.0,
		"rango_ataque": 1.7,
		"tiempo_preparacion": 0.45,
		"tamano": Vector3(0.6, 0.9, 1.6),
		"largo_modelo": 2.0,
		"giro": 8.0,
	},
	"cocodrilo":
	{
		"vida": Reglas.VIDA_COCODRILO,
		"velocidad": 2.2,
		"rango_ataque": 2.1,
		"tiempo_preparacion": 0.6,
		"tamano": Vector3(0.9, 0.5, 2.4),
		"largo_modelo": 3.2,
		"giro": 4.0,
	},
}

const RANGO_DETECCION := 13.0
## Si el jugador se aleja hasta acá, el que lo perseguía se da por vencido.
const RANGO_OLVIDO := RANGO_DETECCION + 5.0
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
## Para cruzar el río por el puente cuando el jugador está del otro lado.
var rio: Rio

var _estado := Estado.QUIETO
var _temporizador := 0.0
var _velocidad := 3.0
var _rango_ataque := 1.5
var _tiempo_preparacion := 0.5
var _giro := 3.0
var _tamano := Vector3.ONE
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _desvio := 0.0
var _lado_desvio := 1.0
var _modelo: ModeloAnimal
## Segundos de más antes de la próxima mordida (por tiros que no lo mataron).
var _atraso := 0.0


func _ready() -> void:
	super._ready()
	var datos: Dictionary = ESPECIES[especie]
	vida = datos["vida"]
	vida_max = vida
	_velocidad = datos["velocidad"]
	_rango_ataque = datos["rango_ataque"]
	_tiempo_preparacion = datos["tiempo_preparacion"]
	_giro = datos["giro"]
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


## Atrasa la próxima mordida: si ya se estaba preparando, tarda más en morder;
## si no, la espera se suma cuando se prepare.
func atrasar_ataque(segundos: float) -> void:
	if not esta_vivo():
		return
	if _estado == Estado.PREPARANDO:
		_temporizador += segundos
	else:
		_atraso += segundos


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


func _distancia_al_objetivo() -> float:
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	return al_jugador.length() - radio()


## Cuando nadie persigue al jugador, el turno es del que está más cerca de los
## que lo ven (si no, lo agarraba cualquiera, según el orden en que se procesan).
func _soy_el_mas_cercano(distancia: float) -> bool:
	for otro in get_tree().get_nodes_in_group("enemigos"):
		if (
			otro != self
			and otro is Animal
			and otro._estado == Estado.QUIETO
			and otro.objetivo == objetivo
			and otro._distancia_al_objetivo() < distancia
		):
			return false
	return true


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or objetivo == null:
		return
	_temporizador -= delta
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	var distancia := _distancia_al_objetivo()
	var hacia := al_jugador.normalized() if al_jugador.length() > 0.01 else Vector3.FORWARD
	# Hacia dónde quiere ir y qué tan rápido (0 = quieto); el cuerpo gira hacia
	# ahí y avanza en la dirección en la que mira.
	var rumbo := hacia if _estado != Estado.QUIETO else -transform.basis.z
	var rapidez := 0.0

	match _estado:
		Estado.QUIETO:
			if (
				objetivo.vivo
				and distancia < RANGO_DETECCION
				and _es_mi_turno()
				and _soy_el_mas_cercano(distancia)
			):
				alertar()
		Estado.PERSIGUIENDO:
			if not objetivo.vivo or distancia > RANGO_OLVIDO:
				_estado = Estado.QUIETO
				_atraso = 0.0
				_soltar_turno()
			elif distancia <= _rango_ataque and _a_la_vista():
				_estado = Estado.PREPARANDO
				_temporizador = _tiempo_preparacion + _atraso
				_atraso = 0.0
				_modelo.preparar(true)
			else:
				var camino := _por_donde_ir() - global_position
				camino.y = 0.0
				rumbo = _esquivar_obstaculos(camino.normalized() if camino.length() > 0.01 else hacia, delta)
				rapidez = _velocidad
		Estado.PREPARANDO:
			if _temporizador <= 0.0:
				_morder(distancia)
		Estado.RETROCEDIENDO:
			# Unos pasos para atrás, sin darse vuelta.
			rumbo = -transform.basis.z
			rapidez = -VELOCIDAD_RETROCESO
			if _temporizador <= 0.0:
				_estado = Estado.ESPERANDO
				_temporizador = TIEMPO_ENTRE_ATAQUES
		Estado.ESPERANDO:
			if _temporizador <= 0.0:
				_estado = Estado.PERSIGUIENDO

	var mover := _girar_hacia(rumbo, delta) * rapidez
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	var real := Vector2(velocity.x, velocity.z).length()
	_modelo.mover(-real if rapidez < 0.0 else real)
	_mantener_en_la_isla()


## Gira el cuerpo hacia "rumbo" sin pasarse de su rapidez de giro y devuelve
## hacia dónde puede avanzar: hacia adelante, a toda velocidad si le falta
## poco por girar y más despacio si le falta mucho (de costado o atrás, gira en
## el lugar).
func _girar_hacia(rumbo: Vector3, delta: float) -> Vector3:
	var falta := wrapf(Fabrica.angulo_hacia(rumbo) - rotation.y, -PI, PI)
	rotation.y += clampf(falta, -_giro * delta, _giro * delta)
	return -transform.basis.z * clampf(cos(falta) * 2.0, 0.0, 1.0)


func _morder(distancia: float) -> void:
	_modelo.atacar()
	if objetivo.vivo and distancia <= _rango_ataque + TOLERANCIA_ATAQUE and _a_la_vista():
		objetivo.recibir_danio(1, global_position)
	_estado = Estado.RETROCEDIENDO
	_temporizador = TIEMPO_RETROCESO


## Que no haya nada en el medio (una baranda, la pared del río): sin esto
## mordían a través del puente.
func _a_la_vista() -> bool:
	var desde := global_position + Vector3.UP * 0.4
	var hasta := objetivo.global_position + Vector3.UP * 0.4
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, Reglas.CAPA_MUNDO, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(consulta).is_empty()


## Adónde ir para llegar al jugador: derecho, o si el río está en el medio,
## primero a la entrada del puente de este lado y, ya arriba, hasta la salida
## del otro (en la mitad del puente ya está "del lado" del jugador, pero si
## encara derecho choca contra la baranda).
func _por_donde_ir() -> Vector3:
	var destino := objetivo.global_position
	if rio == null:
		return destino
	var punta := Rio.LARGO_PUENTE * 0.5 + 1.0
	var al_puente := global_position - Vector3(rio.x_puente, 0.0, rio.z_puente)
	var yo_arriba := absf(al_puente.x) < Rio.ANCHO_PUENTE * 0.5 - radio() and absf(al_puente.z) < punta + 0.5
	var el_arriba := absf(destino.x - rio.x_puente) < Rio.ANCHO_PUENTE * 0.5 and absf(destino.z - rio.z_puente) < punta
	var su_lado := signf(destino.z - rio.z_en(destino.x))
	if yo_arriba:
		if el_arriba or signf(al_puente.z) == su_lado and absf(al_puente.z) > punta - 0.5:
			return destino
		return Vector3(rio.x_puente, global_position.y, rio.z_puente + su_lado * punta)
	var mi_lado := signf(global_position.z - rio.z_en(global_position.x))
	if mi_lado == su_lado and not el_arriba:
		return destino
	return Vector3(rio.x_puente, global_position.y, rio.z_puente + mi_lado * punta)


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
