class_name Yeti
extends Enemigo
## Jefe de la montaña, en la cima. Como el gorila de la isla: duerme hasta que
## el jugador entra a su zona, tiene barra de vida y vuelve a dormirse si el
## jugador se va lejos.
##
## Pelea como un animal que caza, cuerpo a cuerpo: se acerca, lo rodea
## mirándolo, se agazapa (aviso) y carga; si lo alcanza, lo embiste y lo
## tira lejos. Pegado al jugador da zarpazos o golpea el piso con los dos
## brazos, y el golpe levanta una onda de nieve que se abre en círculo. De
## vez en cuando ruge para amenazar. Los tiros (ver ProyectilYeti) quedan
## para cuando el jugador está lejos, colgado de una roca o fuera de su zona,
## y uno suelto cada tanto. Cada golpe que recibe lo enoja (anda y carga
## antes); con menos de la mitad de la vida se enfurece del todo.

signal vida_cambiada(vida: int, maxima: int)
signal desperto
signal se_durmio

enum Estado {
	DORMIDO, ACERCANDOSE, ACECHANDO, AMENAZANDO, AGAZAPADO, CARGANDO,
	PREPARANDO_TIRO, PREPARANDO_GOLPE, RECUPERANDO, MUERTO
}

## La caja que choca: agachado como gorila, mide unos 2,3 m.
const TAMANO := Vector3(1.8, 2.3, 1.4) * ModeloYeti.ESCALA
## Acercándose derecho (lejos) y rodeando al jugador.
const VELOCIDAD := 3.4
const VELOCIDAD_ACECHO := 3.0
const GIRO := 3.5
## Más rápido furioso (menos de la mitad de la vida), y un poco más por cada
## golpe reciente (la ira se va pasando).
const FACTOR_FURIOSO := 1.3
const FACTOR_IRA := 0.07
const IRA_MAXIMA := 5.0
const IRA_SE_PASA := 0.4
## De cerca: a esta distancia (desde el borde de su caja) empieza el golpe, y
## hasta esta más TOLERANCIA_GOLPE pega. Con 1,8 de escala los brazos llegan
## 1,8 veces más lejos del centro; el borde de la caja también se aleja.
const DISTANCIA_GOLPE := 3.0
const TOLERANCIA_GOLPE := 1.0
## Mientras arma el golpe se abalanza un poco hacia el jugador.
const AVANCE_GOLPE := 1.6
## La onda del golpe al piso: hasta dónde llega (desde su centro) y rapidez.
const ALCANCE_ONDA := 7.5
const VELOCIDAD_ONDA := 9.0
## Empujones (Jugador.recibir_danio, "fuerza"): más que los animales.
const EMPUJE_ZARPAZO := 11.0
const EMPUJE_ONDA := 9.0
const EMPUJE_EMBESTIDA := 15.0
## Rodear: a qué distancia del jugador lo rodea, y cuánto lo acecha antes de
## cargar (al azar entre estos, en segundos; furioso, menos).
const RADIO_ACECHO := 7.5
const ACECHO := Vector2(1.4, 2.8)
const ACECHO_FURIOSO := Vector2(0.7, 1.6)
## La carga: desde qué distancias (borde), cuánto se agazapa antes (el aviso),
## la rapidez, cuánto corrige hacia el jugador (rad/s) y hasta cuándo sigue.
const CARGA_DESDE := 4.5
const CARGA_HASTA := 15.0
const AGAZAPARSE := 0.8
const AGAZAPARSE_FURIOSO := 0.55
const VELOCIDAD_CARGA := 10.0
const GIRO_CARGA := 0.4
## De más cerca que esto ya no corrige: se juega a la línea que lleva.
const COMPROMETIDO := 5.0
const CARGA_MAXIMA := 1.8
const PASARSE := 4.0
const ALCANCE_EMBESTIDA := 1.0
## Hasta cuánto al costado de la línea de la carga lo agarra (el pecho y los
## hombros; de refilón no).
const ANCHO_EMBESTIDA := 1.6
## Después de atacar queda quieto un momento (resopla): la ventana para
## pegarle. Si la carga termina contra el borde o una pared, más.
const RECUPERARSE := 0.7
const RECUPERARSE_CHOQUE := 1.4
## Tiros: de lejos (más allá de esta distancia, cada ESPERA_TIROS) o cuando
## no lo alcanza; y uno suelto cada ESPERA_TIRO_SUELTO.
const DISTANCIA_TIROS := 13.0
const DISTANCIA_MIN_TIROS := 6.0
const ESPERA_TIROS := 2.8
const ESPERA_TIROS_FURIOSO := 1.8
const ESPERA_TIRO_SUELTO := 9.0
## Rugir para amenazar, cada tanto (segundos entre uno y otro).
const ESPERA_RUGIDO := Vector2(13.0, 18.0)
const RUGIDO_MAXIMO := 2.2
const DISTANCIA_DORMIR := 30.0
## Hasta qué altura de los pies del que trepa llega (la regla general es 1 m;
## éste es más alto).
const ALCANCE_TREPADA := 1.0 * ModeloYeti.ESCALA
## A qué altura suelta la roca y la bola (las manos, arriba de la cabeza).
const ALTURA_SUELTA := 2.4 * ModeloYeti.ESCALA
## Segundos después de caer en que se hunde en la nieve (el helicóptero tarda
## más en llegar).
const HUNDIRSE_A_LOS := 3.5
## El orden de los tiros (se repite).
const TIROS := [ProyectilYeti.Tipo.ESTACA, ProyectilYeti.Tipo.ROCA, ProyectilYeti.Tipo.BOLA]

## Como los animales (las pruebas y el radar los distinguen por esto).
var especie := "yeti"
var objetivo: Jugador
var centro_zona := Vector3.ZERO
var radio_zona := 17.0

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _espera_tiro := 1.0
var _espera_tiro_suelto := ESPERA_TIRO_SUELTO
var _espera_rugido := ESPERA_RUGIDO.x
var _acecho := 0.0
var _lado := 1.0
var _cambiar_lado := 3.0
var _proximo_tiro := 0
var _zarpazo := false
var _furioso := false
var _ira := 0.0
var _en_el_borde := false
var _empuje := Vector3.ZERO
## La carga: hacia dónde, desde dónde, cuánto puede correr y si ya pegó.
var _carga := Vector3.FORWARD
var _carga_desde := Vector3.ZERO
var _carga_largo := 0.0
var _carga_pego := false
var _polvo_carga := 0.0
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloYeti
## Con semilla fija: el bot y las pruebas se repiten igual.
var _azar := RandomNumberGenerator.new()


func _ready() -> void:
	super._ready()
	vida = Dificultad.vida_jefe(Reglas.VIDA_YETI)
	vida_max = vida
	_azar.seed = 1207
	add_child(Fabrica.colision_caja(TAMANO, Vector3.UP * TAMANO.y * 0.5))
	_modelo = ModeloYeti.new()
	add_child(_modelo)


func centro() -> Vector3:
	return global_position + Vector3.UP * TAMANO.y * 0.5


func radio() -> float:
	return TAMANO.x * 0.5


## El tiro que viene (para las pruebas).
func proximo_tiro() -> ProyectilYeti.Tipo:
	return TIROS[_proximo_tiro]


## Si está por cargar o cargando (el bot se corre de costado).
func cargando() -> bool:
	return _estado == Estado.AGAZAPADO or _estado == Estado.CARGANDO


func despertar() -> void:
	if _estado != Estado.DORMIDO:
		return
	# Primero ruge y se golpea el pecho: después caza.
	_amenazar()
	_espera_tiro = 2.9
	_espera_tiro_suelto = ESPERA_TIRO_SUELTO
	_acecho = _azar.randf_range(ACECHO.x, ACECHO.y)
	desperto.emit()


func recibir_danio(cantidad: int, _desde: Vector3) -> void:
	if not esta_vivo():
		return
	despertar()
	vida = maxi(vida - cantidad, 0)
	Sonido.efecto("golpe", -2.0, 0.7)
	Efectos.impacto(get_parent(), centro())
	_modelo.destello()
	_modelo.retroceso()
	vida_cambiada.emit(vida, vida_max)
	if vida == 0:
		_morir()
		return
	# Cada golpe lo enoja: acecha menos y anda más rápido un rato.
	_ira = minf(_ira + 1.0, IRA_MAXIMA)
	if _estado == Estado.ACECHANDO:
		_acecho -= 0.5
	if not _furioso and vida <= vida_max / 2:
		_furioso = true
		if _estado in [Estado.ACERCANDOSE, Estado.ACECHANDO, Estado.RECUPERANDO]:
			_amenazar()
		else:
			Sonido.efecto("rugido", 0.0, 0.7)
	elif _estado == Estado.RECUPERANDO and _ira >= 3.0:
		# Herido mientras resopla: se da vuelta enseguida.
		_temporizador = minf(_temporizador, 0.2)


func empujar(direccion: Vector3, metros: float) -> void:
	direccion.y = 0.0
	if esta_vivo() and metros > 0.0 and direccion.length() > 0.01 and _estado != Estado.CARGANDO:
		_empuje = direccion.normalized() * metros


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or _estado == Estado.DORMIDO or objetivo == null:
		return
	_temporizador -= delta
	# En Difícil las esperas entre ataques pasan más rápido.
	var ritmo := Dificultad.ritmo_jefe()
	_espera_tiro -= delta * ritmo
	_espera_tiro_suelto -= delta * ritmo
	# El rugido es una pausa sin ataque: en Difícil no se acelera.
	_espera_rugido -= delta
	_ira = maxf(_ira - IRA_SE_PASA * delta, 0.0)
	var al_jugador := objetivo.global_position - global_position
	al_jugador.y = 0.0
	var distancia := al_jugador.length() - radio()
	var hacia := al_jugador.normalized() if al_jugador.length() > 0.01 else Vector3.FORWARD
	var jugador_del_centro := (objetivo.global_position - centro_zona) * Vector3(1, 0, 1)
	if jugador_del_centro.length() > radio_zona + DISTANCIA_DORMIR:
		_dormirse()
		return
	var alcanzable := objetivo.vivo and _alcanza() and jugador_del_centro.length() <= radio_zona + 2.0
	var rapido := _rapidez()
	var mover := Vector3.ZERO
	var mirar := hacia
	# Inclinación encima del clip: hacia el jugador al acecharlo, más al cargar.
	var inclinar := 0.0
	var agachar := 0.0

	match _estado:
		Estado.ACERCANDOSE, Estado.ACECHANDO:
			if not objetivo.vivo:
				pass
			elif distancia <= DISTANCIA_GOLPE and alcanzable:
				_empezar_golpe(distancia)
			elif _quiere_tirar(distancia, alcanzable):
				_empezar_tiro()
			elif _estado == Estado.ACECHANDO and _espera_rugido <= 0.0 and distancia > 7.0:
				_amenazar()
			elif _estado == Estado.ACECHANDO and _acecho <= 0.0 and alcanzable and distancia >= CARGA_DESDE and distancia <= CARGA_HASTA:
				_estado = Estado.AGAZAPADO
				_temporizador = AGAZAPARSE_FURIOSO if _furioso else AGAZAPARSE
				Sonido.efecto("rugido", -8.0, 1.35)
			elif _estado == Estado.ACERCANDOSE:
				mover = hacia * VELOCIDAD * rapido
				inclinar = 8.0
				if distancia <= CARGA_HASTA:
					_estado = Estado.ACECHANDO
			else:
				_acecho -= delta
				mover = _rodear(hacia, distancia, delta) * VELOCIDAD_ACECHO * rapido
				# Mira a donde va, torcido hacia el jugador.
				mirar = (mover.normalized() + hacia * 1.2).normalized()
				inclinar = 10.0
				if distancia > CARGA_HASTA + 3.0:
					_estado = Estado.ACERCANDOSE
		Estado.AMENAZANDO:
			# Si se le acerca mientras ruge, corta el rugido y pega.
			if objetivo.vivo and distancia <= DISTANCIA_GOLPE * 0.8 and alcanzable:
				_empezar_golpe(distancia)
			elif _temporizador <= 0.0:
				_estado = Estado.ACECHANDO
		Estado.AGAZAPADO:
			# El aviso: bajo, echado hacia adelante y temblando.
			inclinar = 20.0
			agachar = 1.0
			if _temporizador <= 0.0:
				_empezar_carga(hacia, distancia)
		Estado.CARGANDO:
			_cargar(hacia, distancia, delta)
			mover = _carga * VELOCIDAD_CARGA * (1.12 if _furioso else 1.0)
			mirar = _carga
			inclinar = 24.0
		Estado.PREPARANDO_GOLPE:
			# Se abalanza mientras arma el golpe, sin pasarse.
			if distancia > 0.6:
				mover = hacia * AVANCE_GOLPE * rapido
			inclinar = 6.0
			if _temporizador <= 0.0:
				_golpear(hacia, distancia)
		Estado.PREPARANDO_TIRO:
			if _temporizador <= 0.0:
				_tirar(hacia)
				_espera_tiro = ESPERA_TIROS_FURIOSO if _furioso else ESPERA_TIROS
				_espera_tiro_suelto = ESPERA_TIRO_SUELTO * (0.7 if _furioso else 1.0)
				_estado = Estado.ACECHANDO
		Estado.RECUPERANDO:
			inclinar = -4.0
			if _temporizador <= 0.0:
				_estado = Estado.ACECHANDO
				var rango := ACECHO_FURIOSO if _furioso else ACECHO
				_acecho = _azar.randf_range(rango.x, rango.y) - _ira * 0.15

	var empujado := _empuje != Vector3.ZERO
	if empujado:
		var paso := minf(Animal.VELOCIDAD_EMPUJE * delta, _empuje.length())
		mover = _empuje.normalized() * (paso / delta)
		_empuje = _empuje.move_toward(Vector3.ZERO, paso)
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	var rapidez := Vector2(velocity.x, velocity.z).length()
	var hacia_adelante := Vector3.FORWARD.rotated(Vector3.UP, rotation.y)
	var para_atras := empujado or (rapidez > 0.3 and Vector3(velocity.x, 0, velocity.z).dot(hacia_adelante) < -0.3 * rapidez)
	_modelo.mover(-rapidez if para_atras else rapidez)
	_modelo.postura(inclinar, agachar)
	_quedarse_en_su_zona()
	if mirar.length() > 0.01:
		var giro := GIRO * (2.0 if _estado == Estado.PREPARANDO_GOLPE else 1.0)
		var falta := wrapf(Fabrica.angulo_hacia(mirar) - rotation.y, -PI, PI)
		rotation.y += clampf(falta, -giro * delta, giro * delta)


## Cuánto más rápido anda ahora (furia e ira).
func _rapidez() -> float:
	return (FACTOR_FURIOSO if _furioso else 1.0) * (1.0 + _ira * FACTOR_IRA)


## Si llega con las manos a donde está el jugador (colgado alto de una roca, no).
func _alcanza() -> bool:
	return not objetivo.fuera_de_alcance(global_position.y + ALCANCE_TREPADA - Jugador.ALTURA_FUERA_DE_ALCANCE)


## Tira cuando está lejos, cuando no lo alcanza (colgado o fuera de su zona) o,
## de vez en cuando, uno suelto mientras lo acecha.
func _quiere_tirar(distancia: float, alcanzable: bool) -> bool:
	if _espera_tiro > 0.0:
		return false
	if not alcanzable and distancia >= 1.0:
		return true
	if distancia >= DISTANCIA_TIROS:
		return true
	return _estado == Estado.ACECHANDO and distancia >= DISTANCIA_MIN_TIROS and _espera_tiro_suelto <= 0.0


## La dirección para rodear al jugador: de costado, acercándose o alejándose
## hasta quedar a RADIO_ACECHO. Cambia de lado cada tanto o en el borde.
func _rodear(hacia: Vector3, distancia: float, delta: float) -> Vector3:
	_cambiar_lado -= delta
	if _cambiar_lado <= 0.0 or (_en_el_borde and _azar.randf() < delta * 2.0):
		_lado = -_lado
		_cambiar_lado = _azar.randf_range(2.0, 4.0)
	var costado := hacia.cross(Vector3.UP) * _lado
	var acercarse := clampf((distancia - RADIO_ACECHO) / 3.0, -0.6, 1.0)
	return (costado + hacia * acercarse).normalized()


func _amenazar() -> void:
	_estado = Estado.AMENAZANDO
	_modelo.hacer("rugir")
	_temporizador = minf(_modelo.largo("rugir"), RUGIDO_MAXIMO)
	_espera_rugido = _azar.randf_range(ESPERA_RUGIDO.x, ESPERA_RUGIDO.y)
	Sonido.efecto("rugido", 0.0, 0.8)
	Efectos.sacudir(self, 0.12, 0.6)


func _empezar_golpe(distancia: float, zarpazo := false) -> void:
	_estado = Estado.PREPARANDO_GOLPE
	# Pegado al jugador, zarpazo; un poco más lejos, el golpe al piso (la onda
	# llega). Si no, se alternan.
	if distancia < 1.0 or zarpazo:
		_zarpazo = true
	elif distancia > DISTANCIA_GOLPE * 0.75:
		_zarpazo = false
	else:
		_zarpazo = not _zarpazo
	var golpe := "zarpazo" if _zarpazo else "golpe_piso"
	_modelo.hacer(golpe)
	_temporizador = _modelo.momento(golpe) * (0.85 if _furioso else 1.0)


func _empezar_tiro() -> void:
	_estado = Estado.PREPARANDO_TIRO
	_modelo.hacer("lanzar")
	_modelo.sostener(ProyectilYeti.cuerpo(TIROS[_proximo_tiro]))
	_temporizador = _modelo.momento("lanzar")


func _golpear(hacia: Vector3, distancia: float) -> void:
	_estado = Estado.RECUPERANDO
	_temporizador = RECUPERARSE
	_modelo.sacudon()
	if not _zarpazo:
		Efectos.polvo(get_parent(), global_position + hacia * (radio() + 0.6), 2.2)
		Efectos.sacudir(self, 0.4, 0.4)
		Sonido.efecto("golpe_suelo", 0.0, 0.8)
		var onda := OndaYeti.new()
		onda.yeti = self
		get_parent().add_child(onda)
		onda.global_position = global_position
		return
	Sonido.efecto("machete", -2.0, 0.6)
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var adelante := Vector3.FORWARD.rotated(Vector3.UP, rotation.y)
	var de_frente := al_jugador.normalized().dot(adelante) > -0.2
	if objetivo.vivo and de_frente and distancia <= DISTANCIA_GOLPE + TOLERANCIA_GOLPE and _alcanza():
		_pegar(EMPUJE_ZARPAZO, 0.5)


## Le pega al jugador: un corazón, lo tira lejos y se siente (cámara, mando,
## un instante de pausa).
func _pegar(empuje: float, fuerza: float) -> void:
	var antes := objetivo.corazones
	objetivo.recibir_danio(1, global_position, empuje)
	if objetivo.corazones == antes:
		return
	Efectos.sacudir(self, fuerza, 0.45)
	Controles.vibrar(0.7, 1.0, 0.4)
	Sonido.efecto("golpe", 0.0, 0.55)
	# Pausa de golpe: el mundo casi se frena unos cuadros.
	Engine.time_scale = 0.12
	get_tree().create_timer(0.08, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


func _empezar_carga(hacia: Vector3, distancia: float) -> void:
	_estado = Estado.CARGANDO
	_carga = hacia
	_carga_desde = global_position
	_carga_largo = distancia + radio() + PASARSE
	_carga_pego = false
	_temporizador = CARGA_MAXIMA
	_polvo_carga = 0.0
	Sonido.efecto("rugido", -2.0, 1.1)


## Corre derecho, corrigiendo apenas hacia el jugador. Si lo alcanza lo
## embiste; se frena al pasarse, contra el borde o una pared.
func _cargar(hacia: Vector3, distancia: float, delta: float) -> void:
	if not _carga_pego and distancia > COMPROMETIDO:
		var falta := _carga.signed_angle_to(hacia, Vector3.UP)
		if absf(falta) < PI * 0.5:
			_carga = _carga.rotated(Vector3.UP, clampf(falta, -GIRO_CARGA * delta, GIRO_CARGA * delta))
	_polvo_carga -= delta
	if _polvo_carga <= 0.0:
		_polvo_carga = 0.18
		Efectos.polvo(get_parent(), global_position + _carga * radio(), 0.9)
		var cerca := global_position.distance_to(objetivo.global_position)
		Efectos.sacudir(self, clampf(0.25 - cerca * 0.015, 0.03, 0.2), 0.2)
	# Lo embiste si queda delante del pecho: en la línea de la carga (no de
	# refilón con el costado) y a menos de ALCANCE_EMBESTIDA.
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var adelante := al_jugador.dot(_carga)
	var de_costado := absf(al_jugador.dot(_carga.cross(Vector3.UP)))
	var en_la_linea := adelante > 0.0 and adelante <= radio() + ALCANCE_EMBESTIDA and de_costado <= ANCHO_EMBESTIDA
	if not _carga_pego and objetivo.vivo and en_la_linea and _alcanza():
		_carga_pego = true
		_pegar(EMPUJE_EMBESTIDA, 0.7)
		_modelo.sacudon()
		_carga_largo = minf(_carga_largo, (global_position - _carga_desde).length() + 1.5)
	# Si se le escapó de costado y quedó cerca, frena y se da vuelta con un
	# zarpazo: si no sigue alejándose, lo agarra.
	if not _carga_pego and objetivo.vivo and adelante < radio() and distancia <= DISTANCIA_GOLPE + 0.5 and _alcanza():
		_empezar_golpe(distancia, true)
		return
	var recorrido := ((global_position - _carga_desde) * Vector3(1, 0, 1)).length()
	var choco := _en_el_borde or is_on_wall()
	if recorrido >= _carga_largo or _temporizador <= 0.0 or choco:
		_estado = Estado.RECUPERANDO
		_temporizador = RECUPERARSE_CHOQUE if choco and not _carga_pego else RECUPERARSE
		if choco:
			Efectos.polvo(get_parent(), global_position + _carga * radio(), 1.6)
			Efectos.sacudir(self, 0.3, 0.3)
			Sonido.efecto("golpe_suelo", -4.0, 0.7)
			_modelo.retroceso()


## Tira el que sigue: la estaca derecho hacia el jugador; la roca y la bola,
## en arco hacia donde está ahora (si se corre, no le pega).
func _tirar(hacia: Vector3) -> void:
	var tiro := ProyectilYeti.new()
	tiro.tipo = TIROS[_proximo_tiro]
	_proximo_tiro = (_proximo_tiro + 1) % TIROS.size()
	tiro.direccion = hacia
	# A la altura del piso donde está el jugador: sobre la plataforma del
	# helicóptero (35 cm más alta) la estaca le pegaba agachado.
	tiro.piso = objetivo.global_position.y if objetivo.is_on_floor() else global_position.y
	tiro.destino = objetivo.global_position
	get_parent().add_child(tiro)
	# Sale de la mano, si la mano está adelante (al soltar, en la animación de
	# tirar); si no, de delante del pecho.
	var mano := _modelo.mano_derecha()
	_modelo.soltar()
	var arriba := ALTURA_SUELTA if tiro.tipo != ProyectilYeti.Tipo.ESTACA else ProyectilYeti.ALTURA_ESTACA
	var salida := global_position + hacia * (radio() + 0.6) + Vector3.UP * arriba
	if (mano - global_position).dot(hacia) > radio() * 0.5:
		salida = mano + hacia * 0.5
	tiro.global_position = salida
	tiro._desde = tiro.global_position
	Sonido.efecto("tiro_coco", -2.0, 0.8)


func _quedarse_en_su_zona() -> void:
	var desde_centro := global_position - centro_zona
	desde_centro.y = 0.0
	_en_el_borde = desde_centro.length() >= radio_zona - 0.05
	if desde_centro.length() > radio_zona:
		var limite := centro_zona + desde_centro.normalized() * radio_zona
		global_position.x = limite.x
		global_position.z = limite.z


func _dormirse() -> void:
	_modelo.soltar()
	_estado = Estado.DORMIDO
	_empuje = Vector3.ZERO
	_ira = 0.0
	velocity = Vector3.ZERO
	_modelo.mover(0.0)
	_modelo.postura(0.0, 0.0)
	se_durmio.emit()


func _morir() -> void:
	_estado = Estado.MUERTO
	collision_layer = 0
	Engine.time_scale = 1.0
	# Lo que venía volando desaparece: si no, una estaca en el aire podía
	# sacarle el último corazón después de ganar. La onda también.
	get_tree().call_group("proyectiles_yeti", "queue_free")
	Sonido.efecto("rugido", 0.0, 0.55)
	_modelo.morir()
	var tween := create_tween()
	tween.tween_interval(1.1)
	tween.tween_callback(Efectos.polvo.bind(get_parent(), global_position, 3.0))
	tween.tween_callback(Efectos.sacudir.bind(self, 0.5, 0.5))
	# Después se hunde en la nieve y se va: si cayó sobre la plataforma, el
	# helicóptero se posaba encima del cuerpo.
	tween.tween_interval(HUNDIRSE_A_LOS - 1.1)
	tween.tween_property(self, "global_position:y", global_position.y - 3.0 * ModeloYeti.ESCALA, 2.0).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)
	murio.emit(self)


## La onda del golpe al piso: un anillo de nieve que se abre desde el yeti.
## Al pasar por donde está el jugador (en el piso, al alcance) le pega una vez.
class OndaYeti extends Node3D:
	var yeti: Yeti
	var _radio := 0.0
	var _pego := false
	## Radio en que levantó la última tanda de nieve.
	var _ultima_nieve := 0.0
	var _anillo: MeshInstance3D
	var _material: StandardMaterial3D

	func _ready() -> void:
		add_to_group("proyectiles_yeti")
		_radio = yeti.radio() + 0.3
		var toro := TorusMesh.new()
		toro.inner_radius = 0.82
		toro.outer_radius = 1.0
		toro.rings = 48
		toro.ring_segments = 6
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material.albedo_color = Color(0.92, 0.96, 1.0, 0.85)
		toro.material = _material
		_anillo = MeshInstance3D.new()
		_anillo.mesh = toro
		_anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_anillo.position.y = 0.15
		add_child(_anillo)
		_actualizar()

	func _physics_process(delta: float) -> void:
		var antes := _radio
		_radio += Yeti.VELOCIDAD_ONDA * delta
		_actualizar()
		# Nieve que salta a lo largo del frente de la onda.
		if _radio - _ultima_nieve >= 1.6:
			_ultima_nieve = _radio
			var cuantas := 8
			for i in cuantas:
				var angulo := TAU * (i + randf()) / cuantas
				Efectos.polvo(get_parent(), global_position + Vector3(cos(angulo), 0.1, sin(angulo)) * _radio, 0.8)
		var jugador := yeti.objetivo if is_instance_valid(yeti) else null
		if jugador and not _pego and jugador.vivo:
			var lejos := ((jugador.global_position - global_position) * Vector3(1, 0, 1)).length()
			var altura := jugador.global_position.y - global_position.y
			if lejos >= antes - 0.6 and lejos <= _radio + 0.4 and altura < 1.0 and not jugador.fuera_de_alcance(global_position.y + Yeti.ALCANCE_TREPADA - Jugador.ALTURA_FUERA_DE_ALCANCE):
				_pego = true
				if yeti.esta_vivo():
					yeti._pegar(Yeti.EMPUJE_ONDA, 0.5)
		if _radio >= Yeti.ALCANCE_ONDA:
			queue_free()

	func _actualizar() -> void:
		var hecho := clampf(_radio / Yeti.ALCANCE_ONDA, 0.0, 1.0)
		_anillo.scale = Vector3(_radio, 0.25 + 0.5 * (1.0 - hecho), _radio)
		_material.albedo_color.a = 0.85 * (1.0 - hecho * hecho)
