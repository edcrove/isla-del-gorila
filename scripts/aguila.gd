class_name Aguila
extends Enemigo
## Águila real de la montaña. Vuela en círculos sobre su lugar ("casa"). Cuando
## el jugador entra en su zona chilla, se queda aleteando mientras le apunta y
## baja en picada hacia donde estaba él en ese momento: se la esquiva
## moviéndose. Pegue o no, vuelve a subir y al rato repite. Ataca también al
## que está trepando. Un tiro (o un machetazo, si llega) la baja.
## Vuela por código, sin chocar con nada: el modelo solo aporta el aleteo.

enum Estado { PLANEANDO, AVISANDO, PICANDO, SUBIENDO, MUERTA }

const ARCHIVO := "res://assets/modelos/animales/aguila/aguila.glb"
## Metros de la cabeza a la punta de la cola, medidos en los huesos: con eso
## las alas abiertas miden unos 2 m de punta a punta.
const LARGO := 0.6
const HUESO_CABEZA := "Bip01 Head"
const HUESO_COLA := "Bip01 TailNub"
const HUESO_CENTRO := "Bip01 Pelvis"
const ANIMACION := "motion4"
## En qué segundo de la animación tiene las alas arriba, en V: así baja en picada.
const ALAS_ARRIBA := 0.0
const RADIO_DE_VUELO := 8.0
const VELOCIDAD_PLANEO := 6.0
## Hasta esta distancia de su casa (en el mapa) el jugador está en su zona.
const RANGO := 14.0
const TIEMPO_AVISO := 0.8
const VELOCIDAD_PICADA := 15.0
const VELOCIDAD_SUBIDA := 8.0
## A esta distancia del pecho del jugador (o menos) lo alcanza con las garras.
const ALCANCE_GARRAS := 1.0
const ALTURA_DEL_PECHO := 1.0
## Cuánto planea, ya de vuelta en su círculo, antes de volver a atacar.
const TIEMPO_ENTRE_PICADAS := 2.0
## Cuánto se inclina de costado al girar en el círculo.
const INCLINACION := 0.4

var especie := "aguila"
var objetivo: Jugador
## El punto del sendero sobre el que vuela y a qué altura de él.
var casa := Vector3.ZERO
var altura_de_vuelo := 12.0

var _estado := Estado.PLANEANDO
var _temporizador := 0.0
## Dónde va en el círculo (radianes) y adónde apunta la picada.
var _angulo := 0.0
var _blanco := Vector3.ZERO
var _modelo: Node3D
var _animaciones: AnimationPlayer
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	super._ready()
	vida = Reglas.VIDA_AGUILA
	vida_max = vida
	# En el aire no choca ni frena a nadie.
	collision_layer = 0
	collision_mask = 0
	add_child(Fabrica.colision_caja(Vector3(0.6, 0.3, 0.6), Vector3.ZERO))
	_armar_modelo()
	global_position = _punto_del_circulo()


func centro() -> Vector3:
	return global_position


func radio() -> float:
	return 0.9


func recibir_danio(cantidad: int, _desde: Vector3) -> void:
	if not esta_vivo():
		return
	vida -= cantidad
	Sonido.efecto("golpe", -3.0)
	if vida <= 0:
		_morir()


func _physics_process(delta: float) -> void:
	_temporizador -= delta
	match _estado:
		Estado.PLANEANDO:
			_angulo += VELOCIDAD_PLANEO / RADIO_DE_VUELO * delta
			var antes := global_position
			global_position = _punto_del_circulo()
			_orientar(global_position - antes, INCLINACION, delta)
			if _temporizador <= 0.0 and _jugador_en_su_zona():
				_avisar()
		Estado.AVISANDO:
			_orientar(_pecho() - global_position, 0.0, delta)
			if _temporizador <= 0.0:
				_picar()
		Estado.PICANDO:
			var falta := _blanco - global_position
			var paso := VELOCIDAD_PICADA * delta
			if objetivo.vivo and global_position.distance_to(_pecho()) <= ALCANCE_GARRAS:
				objetivo.recibir_danio(1, global_position)
				_subir()
			elif falta.length() <= paso:
				global_position = _blanco
				_subir()
			else:
				global_position += falta.normalized() * paso
				_orientar(falta, 0.0, delta)
		Estado.SUBIENDO:
			var falta := _punto_del_circulo() - global_position
			var paso := VELOCIDAD_SUBIDA * delta
			if falta.length() <= paso:
				_estado = Estado.PLANEANDO
				_temporizador = TIEMPO_ENTRE_PICADAS
				_animaciones.play(ANIMACION, 0.3, 0.6)
			else:
				global_position += falta.normalized() * paso
				_orientar(falta, 0.0, delta)
		Estado.MUERTA:
			if not is_on_floor():
				velocity.y -= _gravedad * delta
				_modelo.rotate_object_local(Vector3.FORWARD, 7.0 * delta)
				move_and_slide()


func _jugador_en_su_zona() -> bool:
	if objetivo == null or not objetivo.vivo:
		return false
	var al_jugador := objetivo.global_position - casa
	al_jugador.y = 0.0
	return al_jugador.length() <= RANGO


func _pecho() -> Vector3:
	return objetivo.global_position + Vector3.UP * ALTURA_DEL_PECHO


func _punto_del_circulo() -> Vector3:
	return casa + Vector3(sin(_angulo) * RADIO_DE_VUELO, altura_de_vuelo, cos(_angulo) * RADIO_DE_VUELO)


## El aviso: chilla y se queda aleteando en el lugar, de cara al jugador.
func _avisar() -> void:
	_estado = Estado.AVISANDO
	_temporizador = TIEMPO_AVISO
	_animaciones.play(ANIMACION, 0.1, 1.8)
	Sonido.efecto("aguila", -2.0, randf_range(0.95, 1.05))


## Baja derecho hacia donde está el jugador ahora, con las alas en V.
func _picar() -> void:
	_estado = Estado.PICANDO
	_blanco = _pecho()
	_animaciones.play(ANIMACION, 0.15, 0.0)
	_animaciones.seek(ALAS_ARRIBA, true)


## Vuelve al círculo por el punto que le queda más cerca.
func _subir() -> void:
	_estado = Estado.SUBIENDO
	var desde_casa := global_position - casa
	_angulo = atan2(desde_casa.x, desde_casa.z)
	_animaciones.play(ANIMACION, 0.15, 1.5)


## Gira de a poco hasta mirar hacia "direccion", inclinada de costado "ladeo".
func _orientar(direccion: Vector3, ladeo: float, delta: float) -> void:
	if direccion.length() < 0.001:
		return
	direccion = direccion.normalized()
	# Casi vertical no hay un "arriba" claro para girar: se queda como está.
	if absf(direccion.y) > 0.98:
		return
	var hacia := Basis.looking_at(direccion, Vector3.UP).rotated(direccion, -ladeo)
	global_basis = global_basis.orthonormalized().slerp(hacia, minf(8.0 * delta, 1.0))


## Cae dando vueltas hasta el suelo y al rato desaparece.
func _morir() -> void:
	_estado = Estado.MUERTA
	collision_mask = Reglas.CAPA_MUNDO
	velocity = -global_basis.z * 3.0
	_animaciones.pause()
	Efectos.polvo(get_parent(), global_position, 0.6)
	Sonido.efecto("muerte", -6.0, randf_range(1.2, 1.4))
	var tween := create_tween()
	tween.tween_interval(4.5)
	tween.tween_property(self, "scale", Vector3.ONE * 0.01, 0.4)
	tween.tween_callback(queue_free)
	murio.emit(self)


## El archivo viene en otra escala y mirando para otro lado: queda de frente a
## -Z, del largo pedido y con el cuerpo centrado en este nodo.
func _armar_modelo() -> void:
	_modelo = load(ARCHIVO).instantiate()
	add_child(_modelo)
	_animaciones = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_animaciones.get_animation(ANIMACION).loop_mode = Animation.LOOP_LINEAR
	_animaciones.play(ANIMACION, -1.0, 0.6)
	_animaciones.advance(0.0)
	var esqueleto: Skeleton3D = _modelo.find_children("*", "Skeleton3D", true, false)[0]
	var cabeza := _hueso(esqueleto, HUESO_CABEZA)
	var cola := _hueso(esqueleto, HUESO_COLA)
	var adelante := cabeza - cola
	_modelo.rotation.y = -atan2(-adelante.x, -adelante.z)
	_modelo.scale *= LARGO / maxf(adelante.length(), 0.0001)
	_modelo.position -= to_local(_hueso(esqueleto, HUESO_CENTRO))


## Dónde está un hueso, en el mundo (el nombre puede traer un sufijo del archivo).
func _hueso(esqueleto: Skeleton3D, parte: String) -> Vector3:
	for i in esqueleto.get_bone_count():
		if esqueleto.get_bone_name(i).begins_with(parte):
			return esqueleto.global_transform * esqueleto.get_bone_global_pose(i).origin
	push_error("águila: no hay hueso %s" % parte)
	return Vector3.ZERO
