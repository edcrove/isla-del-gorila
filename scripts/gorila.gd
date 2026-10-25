class_name Gorila
extends Enemigo
## Jefe final. Duerme hasta que el jugador entra a su zona.
## De lejos tira cocos; de cerca golpea con los brazos y después retrocede.

signal vida_cambiada(vida: int, maxima: int)
signal desperto

enum Estado { DORMIDO, ACERCANDOSE, PREPARANDO_COCO, PREPARANDO_GOLPE, RETROCEDIENDO, MUERTO }

const TAMANO := Vector3(2.2, 3.2, 1.6)
const VELOCIDAD := 2.8
## Cuánto gira por segundo para mirar al jugador (radianes).
const GIRO := 3.0
const VELOCIDAD_FURIOSO := 3.6
const DISTANCIA_GOLPE := 2.2
const TOLERANCIA_GOLPE := 1.2
const DISTANCIA_MIN_COCOS := 6.0
const PREPARACION_GOLPE := 0.7
const PREPARACION_COCO := 0.8
const ESPERA_COCOS := 2.6
const ESPERA_COCOS_FURIOSO := 1.7
const TIEMPO_RETROCESO := 1.0

var objetivo: Jugador
## Centro y radio de su zona: no sale de ahí.
var centro_zona := Vector3.ZERO
var radio_zona := 18.0

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _espera_coco := 1.0
var _furioso := false
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloAnimal


func _ready() -> void:
	super._ready()
	vida = Reglas.VIDA_GORILA
	vida_max = vida
	_armar_cuerpo()


func centro() -> Vector3:
	return global_position + Vector3.UP * TAMANO.y * 0.5


func radio() -> float:
	return TAMANO.x * 0.5


func despertar() -> void:
	if _estado != Estado.DORMIDO:
		return
	_estado = Estado.ACERCANDOSE
	_espera_coco = 1.5
	Sonido.efecto("rugido")
	desperto.emit()
	_golpearse_el_pecho()


func recibir_danio(cantidad: int, _desde: Vector3) -> void:
	if not esta_vivo():
		return
	despertar()
	vida = maxi(vida - cantidad, 0)
	Sonido.efecto("golpe", -2.0, 0.7)
	Efectos.impacto(get_parent(), centro())
	_modelo.destello()
	vida_cambiada.emit(vida, vida_max)
	if vida == 0:
		_morir()
	elif not _furioso and vida <= vida_max / 2:
		_furioso = true
		Sonido.efecto("rugido", 0.0, 0.85)
		_golpearse_el_pecho()


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or _estado == Estado.DORMIDO or objetivo == null:
		return
	_temporizador -= delta
	_espera_coco -= delta
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	var distancia := al_jugador.length() - radio()
	var hacia := al_jugador.normalized() if al_jugador.length() > 0.01 else Vector3.FORWARD
	var mover := Vector3.ZERO

	match _estado:
		Estado.ACERCANDOSE:
			if not objetivo.vivo:
				pass
			elif distancia <= DISTANCIA_GOLPE:
				_estado = Estado.PREPARANDO_GOLPE
				_temporizador = PREPARACION_GOLPE
				_modelo.preparar(true)
			elif distancia >= DISTANCIA_MIN_COCOS and _espera_coco <= 0.0:
				_estado = Estado.PREPARANDO_COCO
				_temporizador = PREPARACION_COCO
				_modelo.preparar(true)
			else:
				mover = hacia * (VELOCIDAD_FURIOSO if _furioso else VELOCIDAD)
		Estado.PREPARANDO_GOLPE:
			if _temporizador <= 0.0:
				_modelo.atacar()
				Efectos.polvo(get_parent(), global_position - transform.basis.z * radio(), 1.6)
				Efectos.sacudir(self, 0.2, 0.25)
				Sonido.efecto("golpe_suelo", -2.0)
				if objetivo.vivo and distancia <= DISTANCIA_GOLPE + TOLERANCIA_GOLPE:
					objetivo.recibir_danio(1, global_position)
				_estado = Estado.RETROCEDIENDO
				_temporizador = TIEMPO_RETROCESO
		Estado.PREPARANDO_COCO:
			if _temporizador <= 0.0:
				_modelo.atacar()
				_tirar_coco(hacia)
				_espera_coco = ESPERA_COCOS_FURIOSO if _furioso else ESPERA_COCOS
				_estado = Estado.ACERCANDOSE
		Estado.RETROCEDIENDO:
			mover = -hacia * VELOCIDAD
			if _temporizador <= 0.0:
				_estado = Estado.ACERCANDOSE

	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	var rapidez := Vector2(velocity.x, velocity.z).length()
	_modelo.mover(-rapidez if _estado == Estado.RETROCEDIENDO else rapidez)
	_quedarse_en_su_zona()
	# Gira de a poco hacia el jugador (no de golpe).
	if al_jugador.length() > 0.01:
		var falta := wrapf(Fabrica.angulo_hacia(hacia) - rotation.y, -PI, PI)
		rotation.y += clampf(falta, -GIRO * delta, GIRO * delta)


func _tirar_coco(hacia: Vector3) -> void:
	var coco := Coco.new()
	coco.direccion = hacia
	get_parent().add_child(coco)
	coco.global_position = global_position + hacia * (radio() + 0.6) + Vector3.UP * Coco.ALTURA
	Sonido.efecto("tiro_coco", -2.0)


func _quedarse_en_su_zona() -> void:
	var desde_centro := global_position - centro_zona
	desde_centro.y = 0.0
	if desde_centro.length() > radio_zona:
		var limite := centro_zona + desde_centro.normalized() * radio_zona
		global_position.x = limite.x
		global_position.z = limite.z


func _morir() -> void:
	_estado = Estado.MUERTO
	collision_layer = 0
	Sonido.efecto("rugido", 0.0, 0.6)
	_modelo.morir()
	var tween := create_tween()
	tween.tween_interval(0.5)
	tween.tween_callback(Efectos.polvo.bind(get_parent(), global_position, 3.0))
	tween.tween_callback(Efectos.sacudir.bind(self, 0.5, 0.5))
	murio.emit(self)


# --- Apariencia ---------------------------------------------------------------


func _golpearse_el_pecho() -> void:
	Sonido.efecto("pecho", -2.0)
	_modelo.pisoton()


func _armar_cuerpo() -> void:
	add_child(Fabrica.colision_caja(TAMANO, Vector3.UP * TAMANO.y * 0.5))
	_modelo = ModeloAnimal.new()
	add_child(_modelo)
	_modelo.armar("gorila", TAMANO.y)
