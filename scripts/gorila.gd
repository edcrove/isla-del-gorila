class_name Gorila
extends Enemigo
## Jefe final. Duerme echado hasta que el jugador entra a su zona; se levanta,
## se golpea el pecho y pelea. El cuerpo lo mueve ModeloGorila (CuerpoGorila):
## acá se decide qué hace y cuándo pega, sincronizado con cada movimiento.
##   De lejos: tira cocos (se para y los lanza por encima de la cabeza) y,
##             cada tanto, se golpea el pecho y carga galopando.
##   A media distancia: embestida (se agazapa y salta con los brazos por delante).
##   De cerca: manotazo o golpe al piso con los dos puños.
## Cada ataque tiene anticipación (los ojos se ponen rojos), golpe y
## recuperación. Los tiros lo sacuden; si le pegan seguido, ruge enojado.

signal vida_cambiada(vida: int, maxima: int)
signal desperto
## El jugador se fue lejos y volvió a dormirse (conserva la vida que tenía).
signal se_durmio

enum Estado { DORMIDO, ACERCANDOSE, ATACANDO, CARGANDO, RETROCEDIENDO, MUERTO }

const TAMANO := Vector3(2.2, 3.2, 1.6)
const VELOCIDAD := 2.8
## Cuánto gira por segundo para mirar al jugador (radianes).
const GIRO := 3.0
const VELOCIDAD_FURIOSO := 3.6
const DISTANCIA_GOLPE := 2.2
const TOLERANCIA_GOLPE := 1.2
const DISTANCIA_MIN_COCOS := 6.0
## Si el jugador se aleja esto del borde de la zona, vuelve a dormirse. Queda
## más allá del alcance de la escopeta: no se lo puede dormir y seguir tirando.
const DISTANCIA_DORMIR := 30.0
const ESPERA_COCOS := 2.6
const ESPERA_COCOS_FURIOSO := 1.7
const TIEMPO_RETROCESO := 1.0
## Golpe al piso: a cuánto de los puños llega la onda (m).
const RADIO_GOLPE_PISO := 3.2
## Embestida: desde qué distancia la hace, cuánto salta como mucho y cada
## cuánto puede repetirla (s).
const EMBESTIDA_HASTA := 4.5
const SALTO_EMBESTIDA := 3.5
const ESPERA_EMBESTIDA := 4.0
## Carga: entre qué distancias, a qué rapidez, cuánto dura como mucho, cuánto
## corrige el rumbo (radianes por segundo) y cada cuánto (s).
const CARGA_DESDE := 7.0
const CARGA_HASTA := 16.0
const VELOCIDAD_CARGA := 8.0
const CARGA_MAXIMA := 2.0
const GIRO_CARGA := 0.5
const ESPERA_CARGA := 10.0
const ESPERA_CARGA_FURIOSO := 7.0
## A qué distancia de su frente la carga atropella (m).
const ALCANCE_CARGA := 2.4
## Cuántos tiros seguidos (en ESPERA_ENOJO s) lo hacen rugir de bronca.
const TIROS_ENOJO := 3
const ESPERA_ENOJO := 6.0

var objetivo: Jugador
## Centro y radio de su zona: no sale de ahí.
var centro_zona := Vector3.ZERO
var radio_zona := 18.0

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _espera_coco := 1.0
var _espera_carga := 6.0
var _espera_embestida := 2.0
var _furioso := false
## Llegó al borde de su zona y no puede acercarse más al jugador.
var _en_el_borde := false
var _empuje := Vector3.ZERO
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloGorila
## El ataque que está haciendo (una acción de CuerpoGorila), cuánto lleva y si
## ya pegó.
var _ataque := ""
var _ataque_t := 0.0
var _pego := false
var _solto := false
## Carga: hacia dónde va y cuánto lleva corriendo.
var _rumbo := Vector3.FORWARD
var _carga_t := 0.0
## Se golpea el pecho para cargar después.
var _carga_pendiente := false
## Tiros recientes (para enojarse) y cuándo fue el último rugido.
var _tiros_recientes := 0
var _desde_tiro := 99.0
var _espera_enojo := 0.0


func _ready() -> void:
	super._ready()
	vida = Dificultad.vida_jefe(Reglas.VIDA_GORILA)
	vida_max = vida
	_armar_cuerpo()


func centro() -> Vector3:
	return global_position + Vector3.UP * TAMANO.y * 0.5


func radio() -> float:
	return TAMANO.x * 0.5


## Si está por cargar o cargando (el jugador tiene que correrse de costado).
func cargando() -> bool:
	return _estado == Estado.CARGANDO or (_estado == Estado.ATACANDO and _ataque == "pecho" and _carga_pendiente)



func despertar() -> void:
	if _estado != Estado.DORMIDO:
		return
	_estado = Estado.ACERCANDOSE
	_espera_coco = 2.0
	_espera_carga = 6.0
	_modelo.dormir(false)
	Sonido.efecto("rugido")
	desperto.emit()
	_golpearse_el_pecho()


func recibir_danio(cantidad: int, desde: Vector3) -> void:
	if not esta_vivo():
		return
	despertar()
	vida = maxi(vida - cantidad, 0)
	Sonido.efecto("golpe", -2.0, 0.7)
	Efectos.impacto(get_parent(), centro())
	_modelo.destello()
	_modelo.reaccionar(desde)
	vida_cambiada.emit(vida, vida_max)
	if vida == 0:
		_morir()
		return
	_tiros_recientes = _tiros_recientes + 1 if _desde_tiro < 2.0 else 1
	_desde_tiro = 0.0
	if not _furioso and vida <= vida_max / 2:
		_furioso = true
		Sonido.efecto("rugido", 0.0, 0.85)
		_golpearse_el_pecho()
	elif _tiros_recientes >= TIROS_ENOJO and _espera_enojo <= 0.0 and _estado == Estado.ACERCANDOSE:
		# Le pegaron seguido: se para y ruge de bronca.
		_espera_enojo = ESPERA_ENOJO
		_tiros_recientes = 0
		Sonido.efecto("rugido", -1.0, 0.95)
		_empezar_ataque("rugir")


## El golpe lo hace retroceder un poco.
func empujar(direccion: Vector3, metros: float) -> void:
	direccion.y = 0.0
	if esta_vivo() and metros > 0.0 and direccion.length() > 0.01:
		_empuje = direccion.normalized() * metros


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or _estado == Estado.DORMIDO or objetivo == null:
		return
	_temporizador -= delta
	# En Difícil las esperas entre ataques pasan más rápido.
	var ritmo := Dificultad.ritmo_jefe()
	_espera_coco -= delta * ritmo
	_espera_carga -= delta * ritmo
	_espera_embestida -= delta * ritmo
	# El rugido es una pausa sin ataque: en Difícil no se acelera (si no, se
	# frenaba más seguido, al revés de lo buscado).
	_espera_enojo -= delta
	_desde_tiro += delta
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	var distancia := al_jugador.length() - radio()
	var hacia := al_jugador.normalized() if al_jugador.length() > 0.01 else Vector3.FORWARD
	var mover := Vector3.ZERO
	var girar := true
	var jugador_del_centro := (objetivo.global_position - centro_zona) * Vector3(1, 0, 1)
	if jugador_del_centro.length() > radio_zona + DISTANCIA_DORMIR:
		_dormirse()
		return
	_modelo.mirar(objetivo.global_position + Vector3.UP * 1.2)
	# De cerca golpea y no tira cocos, salvo que el jugador esté fuera de la
	# zona y él ya no pueda acercarse: ahí tira igual. (Sin esto, parado justo
	# afuera de las antorchas no podía ni golpear ni tirar.)
	var acorralado := _en_el_borde and jugador_del_centro.length() > radio_zona

	match _estado:
		Estado.ACERCANDOSE:
			if not objetivo.vivo:
				pass
			elif distancia <= DISTANCIA_GOLPE:
				_empezar_ataque("golpe_piso" if randf() < (0.5 if _furioso else 0.35) else "manotazo")
			elif distancia <= EMBESTIDA_HASTA and _espera_embestida <= 0.0 and not acorralado:
				_espera_embestida = ESPERA_EMBESTIDA
				_empezar_ataque("embestida")
			elif (
				distancia >= CARGA_DESDE and distancia <= CARGA_HASTA and _espera_carga <= 0.0
				and not acorralado and not _en_el_borde
			):
				_espera_carga = ESPERA_CARGA_FURIOSO if _furioso else ESPERA_CARGA
				_carga_pendiente = true
				_golpearse_el_pecho()
			elif (distancia >= DISTANCIA_MIN_COCOS or acorralado) and _espera_coco <= 0.0:
				_empezar_ataque("tirar")
			else:
				mover = hacia * (VELOCIDAD_FURIOSO if _furioso else VELOCIDAD)
		Estado.ATACANDO:
			# Mira al jugador mientras se prepara; después del golpe, no.
			girar = _ataque in ["pecho", "rugir"] or _ataque_t < _momento_golpe(_ataque)
			mover = _seguir_ataque(delta, distancia, hacia)
		Estado.CARGANDO:
			mover = _seguir_carga(delta, hacia)
			girar = false
		Estado.RETROCEDIENDO:
			mover = -hacia * VELOCIDAD
			if _temporizador <= 0.0:
				_estado = Estado.ACERCANDOSE

	var empujado := _empuje != Vector3.ZERO
	if empujado:
		var paso := minf(Animal.VELOCIDAD_EMPUJE * delta, _empuje.length())
		mover = _empuje.normalized() * (paso / delta)
		_empuje = _empuje.move_toward(Vector3.ZERO, paso)
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	_quedarse_en_su_zona()
	# Gira de a poco hacia el jugador (no de golpe); al cargar, hacia donde corre.
	var mirar_hacia := _rumbo if _estado == Estado.CARGANDO else hacia
	if girar or _estado == Estado.CARGANDO:
		var giro := GIRO if _estado != Estado.CARGANDO else GIRO * 2.0
		var falta := wrapf(Fabrica.angulo_hacia(mirar_hacia) - rotation.y, -PI, PI)
		rotation.y += clampf(falta, -giro * delta, giro * delta)


# --- Ataques --------------------------------------------------------------------


func _empezar_ataque(nombre: String) -> void:
	_estado = Estado.ATACANDO
	_ataque = nombre
	_ataque_t = 0.0
	_pego = false
	_solto = false
	_modelo.accion(nombre)
	if nombre in ["manotazo", "embestida", "golpe_piso", "tirar"]:
		_modelo.preparar(true)


## Avanza el ataque: el golpe cae justo en su momento de la animación.
## Devuelve cuánto se mueve (la embestida salta hacia adelante).
func _seguir_ataque(delta: float, distancia: float, hacia: Vector3) -> Vector3:
	_ataque_t += delta
	var golpe := CuerpoGorila.momento(_ataque, "golpe")
	var mover := Vector3.ZERO
	match _ataque:
		"manotazo":
			if not _pego and _ataque_t >= golpe:
				_pego = true
				_modelo.preparar(false)
				Sonido.efecto("golpe", -1.0, 0.8)
				if objetivo.vivo and distancia <= DISTANCIA_GOLPE + TOLERANCIA_GOLPE and _de_frente(hacia):
					objetivo.recibir_danio(1, global_position)
		"golpe_piso":
			if not _pego and _ataque_t >= golpe:
				_pego = true
				_modelo.preparar(false)
				var puños := global_position - transform.basis.z * (radio() + 1.4)
				Efectos.polvo(get_parent(), puños, 2.2)
				Efectos.sacudir(self, 0.3, 0.35)
				Sonido.efecto("golpe_suelo", -1.0)
				var al_punto := objetivo.global_position - puños
				al_punto.y = 0.0
				if objetivo.vivo and al_punto.length() <= RADIO_GOLPE_PISO:
					objetivo.recibir_danio(1, puños)
		"embestida":
			var salto := CuerpoGorila.momento("embestida", "salto")
			if _ataque_t >= salto and _ataque_t < golpe + 0.12:
				# Salta hacia el jugador, sin pasarse de él.
				var falta := maxf(distancia - 1.2, 0.0)
				var rapidez := minf(SALTO_EMBESTIDA / (golpe + 0.12 - salto), falta / maxf(delta, 0.001))
				mover = -transform.basis.z * rapidez
			if not _pego and _ataque_t >= golpe:
				_pego = true
				_modelo.preparar(false)
				Efectos.polvo(get_parent(), global_position - transform.basis.z * (radio() + 1.0), 1.4)
				Sonido.efecto("golpe_suelo", -3.0, 1.1)
				if objetivo.vivo and distancia <= DISTANCIA_GOLPE + TOLERANCIA_GOLPE and _de_frente(hacia):
					objetivo.recibir_danio(1, global_position)
		"tirar":
			if not _solto and _ataque_t >= CuerpoGorila.momento("tirar", "soltar"):
				_solto = true
				_modelo.preparar(false)
				_tirar_coco(hacia)
				_espera_coco = ESPERA_COCOS_FURIOSO if _furioso else ESPERA_COCOS
	if _ataque_t >= CuerpoGorila.largo(_ataque) - 0.15:
		_terminar_ataque()
	return mover


func _terminar_ataque() -> void:
	var era := _ataque
	_ataque = ""
	_modelo.preparar(false)
	if era == "pecho" and _carga_pendiente:
		_carga_pendiente = false
		_empezar_carga()
	elif era in ["manotazo", "golpe_piso", "embestida"]:
		_estado = Estado.RETROCEDIENDO
		_temporizador = TIEMPO_RETROCESO
	else:
		_estado = Estado.ACERCANDOSE


## Cuándo pega (o suelta el coco) ese ataque.
func _momento_golpe(nombre: String) -> float:
	if not CuerpoGorila.ACCIONES.has(nombre):
		return 0.0
	var momentos: Dictionary = CuerpoGorila.ACCIONES[nombre]["momentos"]
	return float(momentos.get("golpe", momentos.get("soltar", 0.0)))


## Si el jugador está más o menos delante (el manotazo no pega atrás).
func _de_frente(hacia: Vector3) -> bool:
	return (-transform.basis.z).dot(hacia) > 0.3


func _empezar_carga() -> void:
	_estado = Estado.CARGANDO
	_carga_t = 0.0
	_pego = false
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	_rumbo = al_jugador.normalized() if al_jugador.length() > 0.01 else -transform.basis.z
	_modelo.preparar(true)
	Sonido.efecto("rugido", -2.0, 1.1)


## Galopa derecho (corrige un poco el rumbo); atropella al jugador si lo
## alcanza y frena al pasar, al llegar al borde o al cansarse.
func _seguir_carga(delta: float, hacia: Vector3) -> Vector3:
	_carga_t += delta
	var giro := clampf(_rumbo.signed_angle_to(hacia, Vector3.UP), -GIRO_CARGA * delta, GIRO_CARGA * delta)
	_rumbo = _rumbo.rotated(Vector3.UP, giro)
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var delante := al_jugador.dot(_rumbo)
	var costado := (al_jugador - _rumbo * delante).length()
	if not _pego and objetivo.vivo and delante > -0.5 and delante < radio() + ALCANCE_CARGA and costado < radio() + 0.6:
		_pego = true
		objetivo.recibir_danio(1, global_position)
		Sonido.efecto("golpe", -1.0, 0.75)
		Efectos.sacudir(self, 0.25, 0.3)
	# Se pasó del jugador, llegó al borde o se le acabó el envión: frena.
	if _carga_t >= CARGA_MAXIMA or _en_el_borde or (delante < -1.5 and _carga_t > 0.4):
		_frenar()
		return Vector3.ZERO
	return _rumbo * VELOCIDAD_CARGA


func _frenar() -> void:
	_modelo.preparar(false)
	_modelo.accion("frenar")
	_modelo.cansar(0.6)
	Efectos.polvo(get_parent(), global_position - transform.basis.z * radio(), 1.2)
	_estado = Estado.RETROCEDIENDO
	_temporizador = 0.6


func _tirar_coco(hacia: Vector3) -> void:
	var coco := Coco.new()
	coco.direccion = hacia
	get_parent().add_child(coco)
	coco.global_position = global_position + hacia * (radio() + 0.6) + Vector3.UP * Coco.ALTURA
	Sonido.efecto("tiro_coco", -2.0)


func _quedarse_en_su_zona() -> void:
	var desde_centro := global_position - centro_zona
	desde_centro.y = 0.0
	_en_el_borde = desde_centro.length() >= radio_zona - 0.05
	if desde_centro.length() > radio_zona:
		var limite := centro_zona + desde_centro.normalized() * radio_zona
		global_position.x = limite.x
		global_position.z = limite.z


func _dormirse() -> void:
	_estado = Estado.DORMIDO
	_ataque = ""
	_carga_pendiente = false
	_empuje = Vector3.ZERO
	velocity = Vector3.ZERO
	_modelo.preparar(false)
	_modelo.mirar(Vector3(NAN, NAN, NAN))
	_modelo.dormir(true)
	se_durmio.emit()


func _morir() -> void:
	_estado = Estado.MUERTO
	get_tree().call_group(ProyectilElefante.GRUPO, "desarmar")
	collision_layer = 0
	Sonido.efecto("rugido", 0.0, 0.6)
	_modelo.morir()
	var tween := create_tween()
	tween.tween_interval(0.8)
	tween.tween_callback(Efectos.polvo.bind(get_parent(), global_position, 3.0))
	tween.tween_callback(Efectos.sacudir.bind(self, 0.5, 0.5))
	murio.emit(self)


# --- Apariencia ---------------------------------------------------------------


## Se para y se golpea el pecho (al despertar, al enfurecerse y antes de cargar).
func _golpearse_el_pecho() -> void:
	_empezar_ataque("pecho")
	var tween := create_tween()
	tween.tween_interval(CuerpoGorila.momento("pecho", "pecho"))
	tween.tween_callback(Sonido.efecto.bind("pecho", -2.0))


func _armar_cuerpo() -> void:
	add_child(Fabrica.colision_caja(TAMANO, Vector3.UP * TAMANO.y * 0.5))
	_modelo = ModeloGorila.new()
	add_child(_modelo)
	_modelo.armar("gorila", TAMANO.y)
	_modelo.dormir(true)
