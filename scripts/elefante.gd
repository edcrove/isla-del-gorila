class_name Elefante
extends Enemigo
## Jefe de la sabana, en la arena del baobab (ver PLAN_NIVEL_3.md). Como el
## gorila y el yeti: duerme hasta que el jugador entra a la arena, tiene barra
## de vida y vuelve a dormirse si el jugador se va lejos.
##
## No se queda quieto: se acomoda a unos 11 m del jugador y lo rodea de a
## poco, cambiando de lado. Entre pausa y pausa amenaza o ataca:
##   amenaza: abre las orejas, levanta la trompa barritando, sacude la cabeza
##           y pisa fuerte con una pata (polvo y temblor). A veces sola; antes
##           de cada embestida, siempre.
##   chorro: levanta la trompa (1 s, con ruido) y tira un chorro de agua que
##           vuela en arco y barre de costado (ver ProyectilElefante). Deja
##           aturdido 1 s, sin sacar corazones.
##   tronco: baja la cabeza, agarra un tronco del piso con la trompa, lo
##           levanta sobre la cabeza y lo revolea en arco hacia donde va el
##           jugador; un aro en el piso marca dónde cae. Saca un corazón.
##   embestida: después de amenazar, baja la cabeza con los colmillos
##           adelante y carga derecho cruzando la arena. Saca un corazón.
##   estocada: de cerca, echa la cabeza atrás y la revolea de abajo para
##           arriba con los colmillos, dando un paso adelante. Saca un corazón.
##   pisotón: muy de cerca, se para en dos patas (0,9 s) y golpea el suelo:
##           saca un corazón y empuja.
## Con menos de la mitad de la vida (fase 2) barrita, embiste más seguido,
## el chorro barre más ancho, tira dos troncos seguidos y la pausa baja a la
## mitad.

signal vida_cambiada(vida: int, maxima: int)
signal desperto
signal se_durmio

enum Estado {
	DORMIDO, ANDANDO, PREPARANDO_CHORRO, CHORRO, PREPARANDO_TRONCO, PREPARANDO_PISOTON,
	AGAZAPADO, CARGANDO, RECUPERANDO, MUERTO, AMENAZA, ESTOCADA
}

## Ed, 9/12: un 20 % más grande que un macho promedio (3,8 m a la cruz, como
## los más grandes de verdad). Las medidas del cuerpo y los alcances crecen igual.
const ESCALA := ModeloElefante.ESCALA
const TAMANO := Vector3(2.4, 3.2, 4.6) * ESCALA
const VELOCIDAD := 2.0
## Cómo gira: nunca sobre su eje. Las patas de atrás hacen de eje (como las
## ruedas de atrás de un auto): andando dobla en un arco, y para girar parado
## da pasitos con las de adelante, despacio.
const GIRO := 1.8
const RADIO_GIRO := 3.2 * ESCALA
const GIRO_PARADO := 0.6
## Si tiene que doblar mucho afloja, pero sigue andando a esta velocidad.
const ANDAR_PARA_GIRAR := 0.9
## Metros del centro a las patas de atrás.
const PATAS_ATRAS := 1.7 * ESCALA
## Pesado: arranca y frena de a poco (m/s²); la carga arranca fuerte y
## patina un poco al frenar.
const ACELERACION := 1.6
const FRENADA := 2.6
const ACELERACION_CARGA := 13.0
const FRENADA_CARGA := 20.0
## A qué distancia del jugador se acomoda.
const DISTANCIA_IDEAL := 11.0 * ESCALA
## Pausa entre ataques. (Con 3 y 1,5 s el bot perdía menos corazones que con
## el yeti: el nivel 3 tiene que ser más difícil.)
const PAUSA := 2.6
const PAUSA_FURIOSO := 1.3
const AVISO_CHORRO := 1.0
const DURA_CHORRO := 1.3
## Cuánto barre el chorro a cada lado de donde está el jugador (radianes).
const BARRIDO := 0.5
const BARRIDO_FURIOSO := 0.8
## El tronco: cuánto tarda desde que baja la cabeza hasta que lo suelta, en
## qué momento lo agarra del piso y cuándo empieza a revolearlo (antes de
## soltarlo). El segundo de la fase 2 va más rápido.
const AVISO_TRONCO := 1.8
const AVISO_SEGUNDO_TRONCO := 1.35
const AGARRA_TRONCO := 0.6
const REVOLEA_TRONCO := 0.3
## Adelanta el tiro: dónde va a estar el jugador en este tiempo.
const ADELANTO_TRONCO := 0.8
const AVISO_PISOTON := 0.9
## La estocada entera: echa la cabeza atrás, revolea y se vuelve a parar.
const AVISO_ESTOCADA := 1.25
## Si el jugador está a menos de esto (desde el centro), pisa; y pega hasta acá.
const DISTANCIA_PISOTON := 5.5 * ESCALA
const ALCANCE_PISOTON := 6.0 * ESCALA
const EMPUJE_PISOTON := 12.0
## Agazapado antes de cargar (ya amenazó antes).
const AVISO_CARGA := 0.55
const VELOCIDAD_CARGA := 11.0
const CARGA_MAXIMA := 2.2
const ANCHO_CARGA := 1.8 * ESCALA
const EMPUJE_CARGA := 16.0
## Probabilidad de embestir cuando le toca atacar de lejos (fase 1 y fase 2).
const PROBABILIDAD_CARGA := 0.3
const PROBABILIDAD_CARGA_FURIOSO := 0.5
## Probabilidad de amenazar sin atacar, cuando le toca.
const PROBABILIDAD_AMENAZA := 0.2
const DURA_AMENAZA := 1.8
## La estocada con los colmillos: hasta dónde llega desde el centro del
## elefante, qué tan abierto (radianes a cada lado) y el paso que da.
const DISTANCIA_ESTOCADA := 7.0 * ESCALA
const ALCANCE_ESTOCADA := 5.0 * ESCALA
const ABERTURA_ESTOCADA := 0.8
const PASO_ESTOCADA := 6.0
const EMPUJE_ESTOCADA := 12.0
## Rodeando al jugador: cuánto se abre del camino derecho y cada cuánto
## cambia de lado.
const RODEO := 1.2
const CAMBIA_LADO := 4.0
const RECUPERARSE := 0.6
const RECUPERARSE_CARGA := 1.4
const DISTANCIA_DORMIR := 30.0

var especie := "elefante"
var objetivo: Jugador
var centro_zona := Vector3.ZERO
var radio_zona := 20.0
var _aviso_afuera := false

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _pausa := PAUSA
var _furioso := false
var _proximo_tronco := false
var _segundo_tronco := false
var _agarro := false
var _tronco_del_piso: Node3D
var _despues_carga := false
var _piso := false
var _estocada_pego := false
var _lado := 1.0
var _cambiar_lado := CAMBIA_LADO
var _carga := Vector3.FORWARD
var _carga_pego := false
var _avance := 0.0
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloElefante
var _azar := RandomNumberGenerator.new()


func _ready() -> void:
	super._ready()
	vida = Dificultad.vida_jefe(Reglas.VIDA_ELEFANTE)
	vida_max = vida
	_azar.seed = 31
	add_child(Fabrica.colision_caja(TAMANO, Vector3.UP * TAMANO.y * 0.5))
	_modelo = ModeloElefante.new()
	add_child(_modelo)
	_modelo.pisa.connect(_al_pisar)


func centro() -> Vector3:
	return global_position + Vector3.UP * 2.0 * ESCALA


func radio() -> float:
	return 1.6 * ESCALA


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
	# Desde afuera de su zona no le hace nada (ver Jefe.recibir_danio).
	if objetivo and _plano(objetivo.global_position - centro_zona).length() > radio_zona + 1.5:
		if not _aviso_afuera:
			_aviso_afuera = true
			objetivo.aviso.emit("Desde afuera no le hacés nada: entrá a su zona")
		# Un polvito donde pegó, como en los jefes 4 a 8: el tiro llegó pero no hizo nada.
		Efectos.polvo(get_parent(), global_position + Vector3.UP * 1.5, 0.4)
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
			_pausa -= delta * Dificultad.ritmo_jefe()
			_cambiar_lado -= delta
			if _cambiar_lado <= 0.0 or _al_borde(hacia.rotated(Vector3.UP, RODEO * _lado)):
				_lado = -_lado
				_cambiar_lado = CAMBIA_LADO + _azar.randf_range(-1.0, 1.5)
			if distancia > DISTANCIA_IDEAL + 2.0:
				rapidez = VELOCIDAD
			elif distancia < DISTANCIA_IDEAL - 4.0 and distancia > DISTANCIA_PISOTON:
				rumbo = hacia
				rapidez = -VELOCIDAD * 0.6
			else:
				# Lo rodea despacio, de costado, sin perderlo de vista.
				rumbo = hacia.rotated(Vector3.UP, RODEO * _lado)
				rapidez = VELOCIDAD * 0.7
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
			_preparar_tronco()
		Estado.AMENAZA:
			if not _piso and DURA_AMENAZA - _temporizador >= ModeloElefante.PISA_AMENAZA:
				_piso = true
				_pisar_fuerte()
			if _temporizador <= 0.0:
				if _despues_carga:
					_despues_carga = false
					_empezar(Estado.AGAZAPADO, AVISO_CARGA, ModeloElefante.Pose.CARGA)
				else:
					_recuperarse(0.2)
		Estado.ESTOCADA:
			var revolea := AVISO_ESTOCADA - _temporizador - ModeloElefante.REVOLEA_ESTOCADA
			if revolea < 0.0:
				pass
			elif revolea < ModeloElefante.DURA_REVOLEO:
				rumbo = -global_basis.z
				rapidez = PASO_ESTOCADA
				if not _estocada_pego and _alcanza_con_los_colmillos(al_jugador):
					_estocada_pego = true
					objetivo.recibir_danio(1, global_position, EMPUJE_ESTOCADA)
					Sonido.efecto("golpe", -2.0, 0.7)
			else:
				rumbo = -global_basis.z
			if _temporizador <= 0.0:
				_recuperarse(RECUPERARSE + 0.2)
		Estado.PREPARANDO_PISOTON:
			rumbo = -global_basis.z
			if _temporizador <= 0.0:
				_pisar()
		Estado.AGAZAPADO:
			if _temporizador <= 0.0:
				_estado = Estado.CARGANDO
				Sonido.efecto("barrito", -1.0, 1.05)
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
	_moverse(rumbo, rapidez, delta)


## Anda siempre para donde mira (no camina de costado ni gira sobre su eje):
## si tiene que doblar mucho afloja pero sigue andando y dobla en un arco;
## el cuerpo gira alrededor de las patas de atrás.
func _moverse(rumbo: Vector3, rapidez: float, delta: float) -> void:
	var embiste := _estado in [Estado.CARGANDO, Estado.ESTOCADA]
	var falta := wrapf(Fabrica.angulo_hacia(rumbo) - rotation.y, -PI, PI)
	var quiere := rapidez
	if not embiste and rapidez > 0.0 and absf(falta) > 0.4:
		quiere = maxf(rapidez * 0.55, ANDAR_PARA_GIRAR)
	if _estado == Estado.ESTOCADA:
		_avance = quiere
	elif embiste:
		_avance = move_toward(_avance, quiere, ACELERACION_CARGA * delta)
	else:
		var frena := absf(quiere) < absf(_avance) or quiere * _avance < 0.0
		var cuanto := ACELERACION
		if _avance > VELOCIDAD + 0.5:
			cuanto = FRENADA_CARGA
		elif frena:
			cuanto = FRENADA
		_avance = move_toward(_avance, quiere, cuanto * delta)
	var giro_max := GIRO * 0.3
	if not embiste:
		var anda := clampf(absf(_avance) / ANDAR_PARA_GIRAR, 0.0, 1.0)
		giro_max = absf(_avance) / RADIO_GIRO + GIRO_PARADO * (1.0 - anda)
	var giro := clampf(falta, -giro_max * delta, giro_max * delta)
	var antes := -global_basis.z
	rotation.y += giro
	var adelante := -global_basis.z
	var mover := adelante * _avance + (adelante - antes) * PATAS_ATRAS / delta
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	_quedarse_en_su_zona()
	_modelo.mover(_avance, giro / delta)


## Cada pisada de adelante andando: un golpe sordo y un poco de tierra (y,
## si el jugador está cerca, el piso tiembla apenas).
func _al_pisar(donde: Vector3) -> void:
	if objetivo == null or _estado == Estado.DORMIDO:
		return
	var lejos := _plano(objetivo.global_position - global_position).length()
	var fuerte := clampf(absf(_avance) / VELOCIDAD_CARGA, 0.0, 1.0)
	if lejos < 26.0:
		Sonido.efecto("golpe_suelo", -12.0 - lejos * 0.4 + fuerte * 8.0, 0.5 + _azar.randf() * 0.08)
	Efectos.polvo(get_parent(), Vector3(donde.x, global_position.y + 0.05, donde.z), 0.35 + fuerte * 0.5)
	if lejos < 8.0 + fuerte * 6.0:
		Efectos.sacudir(objetivo, 0.04 + fuerte * 0.12, 0.15)


func _elegir_ataque(distancia: float) -> void:
	var tirada := _azar.randf()
	var carga := PROBABILIDAD_CARGA_FURIOSO if _furioso else PROBABILIDAD_CARGA
	if distancia < DISTANCIA_PISOTON:
		if tirada < 0.5:
			_empezar(Estado.PREPARANDO_PISOTON, AVISO_PISOTON, ModeloElefante.Pose.PISOTON)
		else:
			_estocar()
	elif distancia < DISTANCIA_ESTOCADA and tirada < 0.45:
		_estocar()
	elif distancia > 7.0 and tirada < carga:
		_amenazar(true)
	elif tirada > 1.0 - PROBABILIDAD_AMENAZA:
		_amenazar(false)
	elif _proximo_tronco:
		_agarrar_tronco(AVISO_TRONCO)
	else:
		_empezar(Estado.PREPARANDO_CHORRO, AVISO_CHORRO, ModeloElefante.Pose.CHORRO)
		Sonido.efecto("golpe_suelo", -10.0, 0.5)


func _amenazar(y_cargar: bool) -> void:
	_despues_carga = y_cargar
	_piso = false
	_empezar(Estado.AMENAZA, DURA_AMENAZA, ModeloElefante.Pose.AMENAZA)
	Sonido.efecto("barrito", 0.0, 1.0 if y_cargar else 1.1)


func _pisar_fuerte() -> void:
	var pata := global_position - global_basis.z * 2.2 - global_basis.x * 0.6
	Sonido.efecto("golpe_suelo", -1.0, 0.8)
	Efectos.polvo(get_parent(), pata, 1.2)
	if objetivo.vivo and _plano(objetivo.global_position - global_position).length() < 14.0:
		Efectos.sacudir(objetivo, 0.25, 0.3)


func _estocar() -> void:
	_estocada_pego = false
	_empezar(Estado.ESTOCADA, AVISO_ESTOCADA, ModeloElefante.Pose.ESTOCADA)
	Sonido.efecto("barrito", -4.0, 1.15)


func _alcanza_con_los_colmillos(al_jugador: Vector3) -> bool:
	if not objetivo.vivo or objetivo.fuera_de_alcance(global_position.y):
		return false
	var adelante := -global_basis.z
	return al_jugador.length() < ALCANCE_ESTOCADA and adelante.angle_to(al_jugador) < ABERTURA_ESTOCADA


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
	chorro.modelo = _modelo
	chorro.origen = global_position - global_basis.z * 2.6
	chorro.angulo_desde = base - barrido * lado
	chorro.angulo_hasta = base + barrido * lado
	chorro.duracion = DURA_CHORRO
	get_parent().add_child(chorro)
	_estado = Estado.CHORRO
	_temporizador = DURA_CHORRO


func _agarrar_tronco(aviso: float) -> void:
	_agarro = false
	_empezar(Estado.PREPARANDO_TRONCO, aviso, ModeloElefante.Pose.AGARRAR)
	# El tronco está en el pasto, delante de las patas, donde llega la trompa.
	_tronco_del_piso = ProyectilElefante.malla_tronco()
	get_parent().add_child(_tronco_del_piso)
	var costado := global_basis.x
	# Donde va a llegar la punta de la trompa: un poco más adelante de donde
	# cuelga ahora.
	var punta := _modelo.punta_de_la_trompa() - global_basis.z * 0.25
	_tronco_del_piso.global_transform = Transform3D(
		Basis(costado, Vector3.UP, costado.cross(Vector3.UP)),
		Vector3(punta.x, global_position.y + ProyectilElefante.RADIO_TRONCO, punta.z)
	)


func _preparar_tronco() -> void:
	var aviso := AVISO_SEGUNDO_TRONCO if _segundo_tronco else AVISO_TRONCO
	var pasado := aviso - _temporizador
	if not _agarro and pasado >= AGARRA_TRONCO * aviso / AVISO_TRONCO:
		_agarro = true
		if is_instance_valid(_tronco_del_piso):
			_tronco_del_piso.queue_free()
		_modelo.mostrar_tronco(true)
		_modelo.pose = ModeloElefante.Pose.TRONCO
		Sonido.efecto("golpe_suelo", -12.0, 1.3)
	if _agarro and _temporizador <= REVOLEA_TRONCO:
		_modelo.pose = ModeloElefante.Pose.TIRAR
	if _temporizador <= 0.0:
		_tirar_tronco()


func _tirar_tronco() -> void:
	_modelo.mostrar_tronco(false)
	var destino := objetivo.global_position + objetivo.velocity * Vector3(1, 0, 1) * ADELANTO_TRONCO
	destino = _dentro_de_la_zona(destino)
	destino.y = objetivo.global_position.y
	var tronco := ProyectilElefante.new()
	tronco.tipo = ProyectilElefante.Tipo.TRONCO
	tronco.objetivo = objetivo
	tronco.destino = destino
	tronco.rodar_hacia = _plano(destino - global_position).normalized()
	get_parent().add_child(tronco)
	tronco.lanzar(_modelo.tronco_en_la_trompa())
	Sonido.efecto("barrito", -6.0, 1.2)
	# Fase 2: agarra otro enseguida.
	if _furioso and not _segundo_tronco:
		_segundo_tronco = true
		_agarrar_tronco(AVISO_SEGUNDO_TRONCO)
		return
	_segundo_tronco = false
	_proximo_tronco = false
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
	_soltar_tronco_del_piso()
	se_durmio.emit()


func _soltar_tronco_del_piso() -> void:
	if is_instance_valid(_tronco_del_piso):
		_tronco_del_piso.queue_free()
	_segundo_tronco = false


func _morir() -> void:
	_soltar_tronco_del_piso()
	_estado = Estado.MUERTO
	get_tree().call_group(ProyectilElefante.GRUPO, "desarmar")
	collision_layer = 0
	collision_mask = Reglas.CAPA_MUNDO
	_modelo.morir()
	Efectos.polvo(get_parent(), global_position)
	Sonido.efecto("barrito", 0.0, 0.8)
	murio.emit(self)


static func _plano(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
