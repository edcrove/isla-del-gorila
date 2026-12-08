class_name Elefante
extends Enemigo
## Jefe de la sabana, en la arena del baobab (ver PLAN_NIVEL_3.md). Como el
## gorila y el yeti: duerme hasta que el jugador entra a la arena, tiene barra
## de vida y vuelve a dormirse si el jugador se va lejos.
##
## Se mueve poco: se acomoda a unos 11 m del jugador, mirándolo, y entre
## pausa y pausa ataca:
##   chorro: levanta la trompa (1 s, con ruido) y lanza un chorro de agua que
##           barre de costado (ver ProyectilElefante). Empuja y tira al piso,
##           sin sacar corazones.
##   tronco: levanta un tronco sobre la cabeza (0,8 s) y lo tira en arco hacia
##           donde va el jugador; la sombra marca dónde cae. Saca un corazón.
##   pisotón: si el jugador está cerca, se para en dos patas (0,9 s) y golpea
##           el suelo: saca un corazón y empuja.
## Con menos de la mitad de la vida (fase 2) barrita, abre las orejas y suma
## la embestida: se agazapa y carga derecho cruzando la arena. El chorro barre
## más ancho, los troncos vienen de a tres y la pausa baja a la mitad.

signal vida_cambiada(vida: int, maxima: int)
signal desperto
signal se_durmio

enum Estado {
	DORMIDO, ANDANDO, PREPARANDO_CHORRO, CHORRO, PREPARANDO_TRONCO, PREPARANDO_PISOTON,
	AGAZAPADO, CARGANDO, RECUPERANDO, MUERTO
}

const TAMANO := Vector3(2.4, 3.2, 4.6)
const VELOCIDAD := 2.2
const GIRO := 1.8
## A qué distancia del jugador se acomoda.
const DISTANCIA_IDEAL := 11.0
## Pausa entre ataques. (Con 3 y 1,5 s el bot perdía menos corazones que con
## el yeti: el nivel 3 tiene que ser más difícil.)
const PAUSA := 2.6
const PAUSA_FURIOSO := 1.3
const AVISO_CHORRO := 1.0
const DURA_CHORRO := 1.3
## Cuánto barre el chorro a cada lado de donde está el jugador (radianes).
const BARRIDO := 0.5
const BARRIDO_FURIOSO := 0.8
const AVISO_TRONCO := 0.8
## A qué distancia al costado cae el segundo tronco (fase 2).
const SEPARACION_TRONCOS := 3.2
## Adelanta el tiro: dónde va a estar el jugador en este tiempo.
const ADELANTO_TRONCO := 0.8
const AVISO_PISOTON := 0.9
## Si el jugador está a menos de esto (desde el centro), pisa; y pega hasta acá.
const DISTANCIA_PISOTON := 5.5
const ALCANCE_PISOTON := 6.0
const EMPUJE_PISOTON := 12.0
const AVISO_CARGA := 0.9
const VELOCIDAD_CARGA := 11.0
const CARGA_MAXIMA := 2.2
const ANCHO_CARGA := 1.8
const EMPUJE_CARGA := 16.0
## Probabilidad de embestir en la fase 2, cuando le toca atacar de lejos.
const PROBABILIDAD_CARGA := 0.35
const RECUPERARSE := 0.6
const RECUPERARSE_CARGA := 1.4
const DISTANCIA_DORMIR := 30.0

var especie := "elefante"
var objetivo: Jugador
var centro_zona := Vector3.ZERO
var radio_zona := 20.0

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _pausa := PAUSA
var _furioso := false
var _proximo_tronco := false
var _carga := Vector3.FORWARD
var _carga_pego := false
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloElefante
var _azar := RandomNumberGenerator.new()


func _ready() -> void:
	super._ready()
	vida = Reglas.VIDA_ELEFANTE
	vida_max = vida
	_azar.seed = 31
	add_child(Fabrica.colision_caja(TAMANO, Vector3.UP * TAMANO.y * 0.5))
	_modelo = ModeloElefante.new()
	add_child(_modelo)


func centro() -> Vector3:
	return global_position + Vector3.UP * 2.0


func radio() -> float:
	return 1.6


func furioso() -> bool:
	return _furioso


func estado() -> Estado:
	return _estado


func despertar() -> void:
	if _estado != Estado.DORMIDO or not esta_vivo():
		return
	_estado = Estado.ANDANDO
	_pausa = 1.5
	Sonido.efecto("barrito", -2.0, 1.0)
	desperto.emit()


func recibir_danio(cantidad: int, _desde: Vector3) -> void:
	if not esta_vivo():
		return
	vida -= cantidad
	Sonido.efecto("golpe", -3.0, 0.8)
	_modelo.destello()
	vida_cambiada.emit(vida, vida_max)
	if vida <= 0:
		_morir()
		return
	if _estado == Estado.DORMIDO:
		despertar()
	if not _furioso and vida <= vida_max / 2:
		_furioso = true
		_modelo.enfurecer()
		Sonido.efecto("barrito", 0.0, 0.9)


func empujar(_direccion: Vector3, _metros: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or objetivo == null:
		return
	_temporizador -= delta
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var distancia := al_jugador.length()
	var hacia := al_jugador.normalized() if distancia > 0.01 else -global_basis.z
	var rumbo := hacia
	var rapidez := 0.0
	if _estado != Estado.DORMIDO and (not objetivo.vivo or _plano(objetivo.global_position - centro_zona).length() > radio_zona + DISTANCIA_DORMIR * 0.3):
		_dormirse()
	match _estado:
		Estado.DORMIDO:
			rumbo = -global_basis.z
		Estado.ANDANDO:
			_pausa -= delta
			if distancia > DISTANCIA_IDEAL + 2.0:
				rapidez = VELOCIDAD
			elif distancia < DISTANCIA_IDEAL - 4.0 and distancia > DISTANCIA_PISOTON:
				rumbo = hacia
				rapidez = -VELOCIDAD * 0.6
			if _pausa <= 0.0:
				_elegir_ataque(distancia)
			elif distancia < DISTANCIA_PISOTON - 1.0 and _pausa < (PAUSA_FURIOSO if _furioso else PAUSA) * 0.5:
				_empezar(Estado.PREPARANDO_PISOTON, AVISO_PISOTON, ModeloElefante.Pose.PISOTON)
		Estado.PREPARANDO_CHORRO:
			if _temporizador <= 0.0:
				_lanzar_chorro(hacia)
		Estado.CHORRO:
			rumbo = -global_basis.z
			if _temporizador <= 0.0:
				_recuperarse(RECUPERARSE)
		Estado.PREPARANDO_TRONCO:
			if _temporizador <= 0.0:
				_tirar_troncos()
		Estado.PREPARANDO_PISOTON:
			rumbo = -global_basis.z
			if _temporizador <= 0.0:
				_pisar()
		Estado.AGAZAPADO:
			if _temporizador <= 0.0:
				_estado = Estado.CARGANDO
				_temporizador = CARGA_MAXIMA
				_carga = -global_basis.z
				_carga_pego = false
		Estado.CARGANDO:
			rumbo = _carga
			rapidez = VELOCIDAD_CARGA
			if not _carga_pego and _topa(al_jugador):
				_carga_pego = true
				objetivo.recibir_danio(1, global_position, EMPUJE_CARGA)
			if _temporizador <= 0.0 or _al_borde(_carga):
				_recuperarse(RECUPERARSE_CARGA)
				rapidez = 0.0
		Estado.RECUPERANDO:
			rumbo = -global_basis.z
			if _temporizador <= 0.0:
				_estado = Estado.ANDANDO
				_pausa = PAUSA_FURIOSO if _furioso else PAUSA
				_modelo.pose = ModeloElefante.Pose.NORMAL
	var giro := GIRO * (0.3 if _estado == Estado.CARGANDO else 1.0)
	var falta := wrapf(Fabrica.angulo_hacia(rumbo) - rotation.y, -PI, PI)
	rotation.y += clampf(falta, -giro * delta, giro * delta)
	var mover := -global_basis.z * rapidez if _estado == Estado.CARGANDO else rumbo * rapidez
	if _estado != Estado.CARGANDO and absf(falta) > 0.6:
		mover *= 0.3
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	_quedarse_en_su_zona()
	_modelo.mover(Vector2(velocity.x, velocity.z).length())


func _elegir_ataque(distancia: float) -> void:
	if distancia < DISTANCIA_PISOTON:
		_empezar(Estado.PREPARANDO_PISOTON, AVISO_PISOTON, ModeloElefante.Pose.PISOTON)
	elif _furioso and distancia > 7.0 and _azar.randf() < PROBABILIDAD_CARGA:
		_empezar(Estado.AGAZAPADO, AVISO_CARGA, ModeloElefante.Pose.CARGA)
		Sonido.efecto("barrito", -2.0, 1.05)
	elif _proximo_tronco:
		_empezar(Estado.PREPARANDO_TRONCO, AVISO_TRONCO, ModeloElefante.Pose.TRONCO)
		_modelo.mostrar_tronco(true)
	else:
		_empezar(Estado.PREPARANDO_CHORRO, AVISO_CHORRO, ModeloElefante.Pose.CHORRO)
		Sonido.efecto("golpe_suelo", -10.0, 0.5)


func _empezar(estado_nuevo: Estado, aviso: float, pose: ModeloElefante.Pose) -> void:
	_estado = estado_nuevo
	_temporizador = aviso
	_modelo.pose = pose


func _recuperarse(segundos: float) -> void:
	_estado = Estado.RECUPERANDO
	_temporizador = segundos
	_modelo.pose = ModeloElefante.Pose.NORMAL


func _lanzar_chorro(hacia: Vector3) -> void:
	_proximo_tronco = true
	var barrido := BARRIDO_FURIOSO if _furioso else BARRIDO
	var lado := 1.0 if _azar.randf() < 0.5 else -1.0
	var base := Fabrica.angulo_hacia(hacia)
	var chorro := ProyectilElefante.new()
	chorro.tipo = ProyectilElefante.Tipo.AGUA
	chorro.objetivo = objetivo
	chorro.origen = global_position - global_basis.z * 2.6
	chorro.angulo_desde = base - barrido * lado
	chorro.angulo_hasta = base + barrido * lado
	chorro.duracion = DURA_CHORRO
	get_parent().add_child(chorro)
	_estado = Estado.CHORRO
	_temporizador = DURA_CHORRO


func _tirar_troncos() -> void:
	_proximo_tronco = false
	_modelo.mostrar_tronco(false)
	var destino := objetivo.global_position + objetivo.velocity * Vector3(1, 0, 1) * ADELANTO_TRONCO
	destino = _dentro_de_la_zona(destino)
	var lugares := [destino]
	if _furioso:
		var costado := ((destino - global_position) * Vector3(1, 0, 1)).normalized().cross(Vector3.UP)
		# Fase 2: tres troncos en fila cruzada (el del medio, donde va el
		# jugador): hay que correrse más.
		for lado in [-1.0, 1.0]:
			lugares.append(_dentro_de_la_zona(destino + costado * lado * SEPARACION_TRONCOS))
	for lugar: Vector3 in lugares:
		var tronco := ProyectilElefante.new()
		tronco.tipo = ProyectilElefante.Tipo.TRONCO
		tronco.objetivo = objetivo
		lugar.y = objetivo.global_position.y
		tronco.destino = lugar
		tronco.rodar_hacia = ((lugar - global_position) * Vector3(1, 0, 1)).normalized()
		get_parent().add_child(tronco)
		tronco.global_position = _modelo.punta_de_la_trompa()
	_recuperarse(RECUPERARSE)


func _pisar() -> void:
	Sonido.efecto("golpe_suelo", 2.0, 0.7)
	Efectos.polvo(get_parent(), global_position - global_basis.z * 2.0)
	var al_jugador := _plano(objetivo.global_position - global_position)
	if objetivo.vivo and al_jugador.length() < ALCANCE_PISOTON and not objetivo.fuera_de_alcance(global_position.y):
		objetivo.recibir_danio(1, global_position, EMPUJE_PISOTON)
	_recuperarse(RECUPERARSE + 0.3)


func _topa(al_jugador: Vector3) -> bool:
	var adelante := al_jugador.dot(_carga)
	var de_costado := (al_jugador - _carga * adelante).length()
	return objetivo.vivo and adelante > 0.0 and adelante < TAMANO.z * 0.5 + 1.0 and de_costado < ANCHO_CARGA


func _al_borde(direccion: Vector3) -> bool:
	return _plano(global_position + direccion * 2.5 - centro_zona).length() > radio_zona - 1.0


func _dentro_de_la_zona(lugar: Vector3) -> Vector3:
	var desde := _plano(lugar - centro_zona)
	if desde.length() > radio_zona - 2.0:
		desde = desde.normalized() * (radio_zona - 2.0)
	return centro_zona + desde


func _quedarse_en_su_zona() -> void:
	var desde := _plano(global_position - centro_zona)
	if desde.length() > radio_zona - 2.0:
		desde = desde.normalized() * (radio_zona - 2.0)
		global_position.x = centro_zona.x + desde.x
		global_position.z = centro_zona.z + desde.z


func _dormirse() -> void:
	_estado = Estado.DORMIDO
	_modelo.pose = ModeloElefante.Pose.NORMAL
	_modelo.mostrar_tronco(false)
	se_durmio.emit()


func _morir() -> void:
	_estado = Estado.MUERTO
	collision_layer = 0
	collision_mask = Reglas.CAPA_MUNDO
	_modelo.morir()
	Efectos.polvo(get_parent(), global_position)
	Sonido.efecto("barrito", 0.0, 0.8)
	murio.emit(self)


static func _plano(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
