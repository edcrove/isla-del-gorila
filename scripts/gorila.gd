class_name Gorila
extends Enemigo
## Jefe final. Duerme hasta que el jugador entra a su zona.
## De lejos tira cocos; de cerca golpea con los brazos y después retrocede.

signal vida_cambiada(vida: int, maxima: int)
signal desperto

enum Estado { DORMIDO, ACERCANDOSE, PREPARANDO_COCO, PREPARANDO_GOLPE, RETROCEDIENDO, MUERTO }

const TAMANO := Vector3(2.2, 3.2, 1.6)
const VELOCIDAD := 2.8
const VELOCIDAD_FURIOSO := 3.6
const DISTANCIA_GOLPE := 2.2
const TOLERANCIA_GOLPE := 1.2
const DISTANCIA_MIN_COCOS := 6.0
const PREPARACION_GOLPE := 0.7
const PREPARACION_COCO := 0.8
const ESPERA_COCOS := 2.6
const ESPERA_COCOS_FURIOSO := 1.7
const TIEMPO_RETROCESO := 1.0
const COLOR := Color(0.12, 0.11, 0.1)

var objetivo: Jugador
## Centro y radio de su zona: no sale de ahí.
var centro_zona := Vector3.ZERO
var radio_zona := 18.0

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _espera_coco := 1.0
var _furioso := false
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _cuerpo: Node3D
var _brazo_izq: Node3D
var _brazo_der: Node3D
var _material: StandardMaterial3D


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
	_material.albedo_color = Color(0.6, 0.6, 0.6)
	create_tween().tween_property(_material, "albedo_color", COLOR, 0.2)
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
				_levantar_brazos(true)
			elif distancia >= DISTANCIA_MIN_COCOS and _espera_coco <= 0.0:
				_estado = Estado.PREPARANDO_COCO
				_temporizador = PREPARACION_COCO
				_levantar_brazos(false)
			else:
				mover = hacia * (VELOCIDAD_FURIOSO if _furioso else VELOCIDAD)
		Estado.PREPARANDO_GOLPE:
			if _temporizador <= 0.0:
				_bajar_brazos()
				Efectos.polvo(get_parent(), global_position - transform.basis.z * radio(), 1.6)
				Efectos.sacudir(self, 0.2, 0.25)
				Sonido.efecto("golpe_suelo", -2.0)
				if objetivo.vivo and distancia <= DISTANCIA_GOLPE + TOLERANCIA_GOLPE:
					objetivo.recibir_danio(1, global_position)
				_estado = Estado.RETROCEDIENDO
				_temporizador = TIEMPO_RETROCESO
		Estado.PREPARANDO_COCO:
			if _temporizador <= 0.0:
				_bajar_brazos()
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
	_quedarse_en_su_zona()
	if al_jugador.length() > 0.01:
		rotation.y = Fabrica.angulo_hacia(hacia)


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
	var tween := create_tween()
	tween.tween_property(_cuerpo, "rotation:x", PI / 2.0, 1.2).set_trans(Tween.TRANS_BOUNCE)
	tween.parallel().tween_property(_cuerpo, "position:y", -0.6, 1.2)
	tween.tween_callback(Efectos.polvo.bind(get_parent(), global_position, 3.0))
	tween.tween_callback(Efectos.sacudir.bind(self, 0.5, 0.5))
	murio.emit(self)


# --- Animaciones de caja gris ----------------------------------------------


func _levantar_brazos(para_golpear: bool) -> void:
	var angulo := deg_to_rad(150.0 if para_golpear else 170.0)
	var tween := create_tween().set_parallel()
	tween.tween_property(_brazo_izq, "rotation:x", angulo, 0.3)
	tween.tween_property(_brazo_der, "rotation:x", angulo, 0.3)


func _bajar_brazos() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_brazo_izq, "rotation:x", 0.0, 0.12)
	tween.tween_property(_brazo_der, "rotation:x", 0.0, 0.12)


func _golpearse_el_pecho() -> void:
	Sonido.efecto("pecho", -2.0)
	var tween := create_tween()
	for i in 3:
		tween.tween_property(_brazo_izq, "rotation:x", deg_to_rad(60.0), 0.12)
		tween.parallel().tween_property(_brazo_der, "rotation:x", deg_to_rad(20.0), 0.12)
		tween.tween_property(_brazo_izq, "rotation:x", deg_to_rad(20.0), 0.12)
		tween.parallel().tween_property(_brazo_der, "rotation:x", deg_to_rad(60.0), 0.12)
	tween.tween_callback(_bajar_brazos)


func _armar_cuerpo() -> void:
	add_child(Fabrica.colision_caja(TAMANO, Vector3.UP * TAMANO.y * 0.5))
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	var torso := Fabrica.caja(TAMANO * Vector3(1.0, 0.75, 1.0), COLOR, Vector3.UP * 1.5)
	_material = torso.material_override
	_cuerpo.add_child(torso)
	var cabeza := Fabrica.caja(Vector3(1.0, 0.9, 0.9), COLOR, Vector3(0.0, 2.9, -0.3))
	cabeza.material_override = _material
	_cuerpo.add_child(cabeza)
	var cara := Fabrica.caja(
		Vector3(0.7, 0.5, 0.1), Color(0.25, 0.2, 0.18), Vector3(0.0, 2.8, -0.8)
	)
	_cuerpo.add_child(cara)
	for x in [-0.2, 0.2]:
		_cuerpo.add_child(
			Fabrica.caja(
				Vector3(0.12, 0.08, 0.05), Color(1.0, 0.3, 0.1), Vector3(x, 3.0, -0.86), 5.0
			)
		)
	_brazo_izq = _brazo(-1.4)
	_brazo_der = _brazo(1.4)


## Brazo que gira desde el hombro.
func _brazo(x: float) -> Node3D:
	var hombro := Node3D.new()
	hombro.position = Vector3(x, 2.6, 0.0)
	var brazo := Fabrica.caja(Vector3(0.6, 2.4, 0.6), COLOR, Vector3(0.0, -1.1, 0.0))
	brazo.material_override = _material
	hombro.add_child(brazo)
	_cuerpo.add_child(hombro)
	return hombro
