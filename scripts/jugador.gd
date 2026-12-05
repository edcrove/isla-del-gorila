class_name Jugador
extends CharacterBody3D
## Personaje: camina, corre con cansancio, se agacha y pelea con escopeta o machete.
## Camina relativo a la cámara (que se gira con el mouse) y apunta siempre hacia
## donde mira la cámara: las piernas van hacia donde camina y el torso gira
## hacia la mira (hacia atrás camina de espaldas). Sin mouse capturado
## (pruebas), apunta hacia el mouse en el piso o hacia donde camina.

signal estado_cambiado
signal aviso(texto: String)
signal murio
## Recibió un golpe (para el destello rojo de la pantalla).
signal herido

enum Arma { ESCOPETA, MACHETE }

## Segundos que el mouse sigue mandando la puntería después de moverlo.
const TIEMPO_PUNTERIA_MOUSE := 2.0
## Cuánto puede girar el torso respecto de las piernas (radianes, unos 45°): con
## 100°, de costado la columna se retorcía y el cuerpo parecía partido en dos.
const GIRO_MAXIMO_TORSO := 0.8
## Margen para pasar a caminar de espaldas (radianes): de costado no cambia a cada rato.
const MARGEN_ESPALDAS := 0.35
## Qué tan rápido acomoda el cuerpo hacia donde camina.
const RAPIDEZ_GIRO_CUERPO := 12.0
const ALTURA_PARADO := 1.8
const ALTURA_AGACHADO := 1.0

const ALCANCE_ESCOPETA := 22.0
## Ayuda para apuntar: le pega al enemigo más alineado dentro de este ángulo.
const ANGULO_AUTOAPUNTADO := 18.0
const ESPERA_ESCOPETA := 0.55
const ALCANCE_MACHETE := 2.3
const ANGULO_MACHETE := 70.0
const ESPERA_MACHETE := 0.4
## La animación del machetazo dura 1,5 s: se acelera para que entre en la espera.
const VELOCIDAD_ANIMACION_MACHETE := 3.0
const TIEMPO_INVULNERABLE := 1.3
const FUERZA_EMPUJE := 7.0
## Trepar una roca: metros por segundo, cuánto queda despegado de la cara y
## hasta dónde llega a los costados (del borde de la parte trepable).
const VELOCIDAD_TREPAR := 2.2
const SEPARACION_AL_TREPAR := 0.5
const MARGEN_AL_TREPAR := 0.5
## Desde qué distancia de la cara (al pie) o del borde (arriba) se agarra.
const ALCANCE_AL_PIE := 1.0
const ALCANCE_ARRIBA := 1.3
## Al agarrarse desde arriba queda con los pies a esta distancia del borde.
const BAJADA_INICIAL := 1.4
## Colgado, con los pies a esta distancia del borde de arriba (la cabeza ya
## asoma), se sube a la roca. Menor que BAJADA_INICIAL: si no, al agarrarse
## desde arriba volvería a subirse.
const ALTURA_PARA_SUBIRSE := 1.0
## Cuánto tarda en pasar de colgado a parado arriba, o al revés.
const TIEMPO_DE_PASO := 0.35
## La animación de trepar es la de nadar, con el cuerpo levantado contra la
## roca (hasta tener una de trepar): cuánto se lo levanta, en radianes, y
## cuánto se lo sube. La de nadar tiene la cadera en el origen; medido con
## .medir/trepar_medir.tscn, así quedan los pies a la altura de la cápsula, la
## cabeza a 1,45 m y las manos tocando la roca.
const INCLINACION_AL_TREPAR := 1.25
const ALTURA_DEL_CUERPO_AL_TREPAR := 0.9

@export var velocidad_caminar := 4.5
@export var velocidad_correr := 8.0
@export var velocidad_agachado := 2.0

@export_group("Cansancio")
@export var aguante_max := 100.0
## Cuánto aguante gasta por segundo corriendo (100 / 25 = 4 s de carrera).
@export var gasto_por_segundo := 25.0
## Cuánto recupera por segundo sin correr.
@export var recuperacion_por_segundo := 20.0
## Al agotarse, no puede volver a correr hasta recuperar este aguante.
@export var aguante_para_volver_a_correr := 40.0

var aguante := 0.0
var cansado := false
var agachado := false
var direccion_mirada := Vector3.FORWARD

var corazones := Reglas.CORAZONES_MAX
var balas := Reglas.BALAS_INICIALES
var arma := Arma.ESCOPETA
var tiene_oro := false
var puntos := 0
var vivo := true
var controlable := true
## La roca que está trepando (nada si camina). Mientras trepa no dispara.
var trepando: RocaTrepable
## Distancia máxima al centro de la isla (la pone la isla).
var limite_radio := INF

var _tiempo_desde_mouse := INF
var _hacia_atras := false
var _espera_ataque := 0.0
var _invulnerable := 0.0
## Frenado (la nieve de la bola del yeti): cuánto de su rapidez le queda y
## por cuántos segundos más.
var _freno := 1.0
var _frenado := 0.0
var _empuje := Vector3.ZERO
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloHumano
## Dónde está en la cara de la roca que trepa: al costado del medio y altura.
var _costado_en_la_roca := 0.0
var _altura_en_la_roca := 0.0
var _aviso_de_trepar_dado := false
## La pasada entre colgado y parado arriba: de dónde sale, cuánto falta y si
## termina colgado (se agarró desde arriba) o parado (llegó arriba).
var _paso_desde := Vector3.ZERO
var _paso_falta := 0.0
var _paso_a_colgado := false
## Se agarró desde arriba caminando hacia el borde: mientras no suelte
## "adelante", sigue bajando (si no, la misma tecla lo volvería a subir).
var _sigue_bajando := false

@onready var _colision: CollisionShape3D = $Colision
@onready var _cuerpo: Node3D = $Cuerpo


func _ready() -> void:
	add_to_group("jugador")
	aguante = aguante_max
	# La cápsula es un recurso de la escena, compartido entre partidas: si moría
	# agachado, la partida siguiente arrancaba con la cápsula de 1 m.
	_colision.shape = _colision.shape.duplicate()
	(_colision.shape as CapsuleShape3D).height = ALTURA_PARADO
	_colision.position.y = ALTURA_PARADO / 2.0
	_armar_apariencia()
	_mostrar_arma()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_tiempo_desde_mouse = 0.0


func _physics_process(delta: float) -> void:
	_tiempo_desde_mouse += delta
	_espera_ataque = maxf(_espera_ataque - delta, 0.0)
	_actualizar_invulnerable(delta)
	if trepando != null:
		_trepar(delta)
		return

	var direccion := Vector3.ZERO
	var corriendo := false
	if controlable:
		_actualizar_agachado(Input.is_action_pressed("agacharse"))
		var entrada := Input.get_vector("izquierda", "derecha", "adelante", "atras")
		direccion = Vector3(entrada.x, 0.0, entrada.y)
		var camara := get_viewport().get_camera_3d() as CamaraSeguimiento
		if camara:
			direccion = direccion.rotated(Vector3.UP, camara.giro)
		var quiere_correr := Input.is_action_pressed("correr") and direccion != Vector3.ZERO
		corriendo = quiere_correr and not cansado and not agachado
		if Input.is_action_just_pressed("cambiar_arma"):
			_cambiar_arma()
		if Input.is_action_just_pressed("disparar") and _espera_ataque == 0.0:
			_atacar()
	_actualizar_aguante(corriendo, delta)

	var velocidad := velocidad_caminar
	if agachado:
		velocidad = velocidad_agachado
	elif corriendo:
		velocidad = velocidad_correr

	_frenado = maxf(_frenado - delta, 0.0)
	if _frenado > 0.0:
		velocidad *= _freno
	_empuje = _empuje.move_toward(Vector3.ZERO, FUERZA_EMPUJE * 3.0 * delta)
	velocity.x = direccion.x * velocidad + _empuje.x
	velocity.z = direccion.z * velocidad + _empuje.z
	if not is_on_floor():
		velocity.y -= _gravedad * delta
	move_and_slide()
	_animar(direccion != Vector3.ZERO, corriendo)
	_mantener_en_la_isla()
	if controlable and direccion != Vector3.ZERO:
		_agarrarse_a_una_roca(direccion.normalized())

	if controlable:
		_actualizar_mirada(direccion, delta)


# --- Vida y objetos ---------------------------------------------------------


## "fuerza" es con cuánto lo corre el golpe (el topetazo de la cabra, más).
func recibir_danio(cantidad: int, desde: Vector3, fuerza := FUERZA_EMPUJE) -> void:
	if not vivo or _invulnerable > 0.0:
		return
	corazones = maxi(corazones - cantidad, 0)
	_invulnerable = TIEMPO_INVULNERABLE
	var alejarse := global_position - desde
	alejarse.y = 0.0
	if alejarse.length() > 0.01:
		_empuje = alejarse.normalized() * fuerza
	Sonido.efecto("dano")
	_modelo.golpeado()
	Efectos.sacudir(self, 0.35, 0.3)
	herido.emit()
	estado_cambiado.emit()
	if corazones == 0:
		_morir()


## Lo frena: anda a "factor" de su rapidez por "segundos" (la nieve que deja
## la bola del yeti lo llama mientras la pisa).
func frenar(factor: float, segundos: float) -> void:
	_freno = factor
	_frenado = maxf(_frenado, segundos)


## Si está frenado ahora (para las pruebas y el HUD).
func esta_frenado() -> bool:
	return _frenado > 0.0


func recoger_balas(cantidad: int) -> bool:
	if balas >= Reglas.BALAS_MAX:
		return false
	balas = mini(balas + cantidad, Reglas.BALAS_MAX)
	Sonido.efecto("bala", -4.0)
	estado_cambiado.emit()
	return true


## Con los 3 corazones no lo agarra: queda en el piso para después, como las
## balas. (Antes se gastaba igual.)
func recoger_corazon() -> bool:
	if corazones >= Reglas.CORAZONES_MAX:
		return false
	corazones += 1
	Sonido.efecto("corazon")
	estado_cambiado.emit()
	return true


func sumar_puntos(cantidad: int) -> void:
	puntos += cantidad
	estado_cambiado.emit()


func recoger_oro() -> void:
	tiene_oro = true
	estado_cambiado.emit()


## Para la escena de victoria: queda parado arriba del barco, sin control.
func subir_al_barco(asiento: Node3D) -> void:
	controlable = false
	_invulnerable = INF
	_actualizar_agachado(false)
	set_physics_process(false)
	_colision.disabled = true
	_cuerpo.visible = true
	_modelo.mover("quieto")
	reparent(asiento, false)
	position = Vector3.ZERO
	rotation = Vector3.ZERO


func _morir() -> void:
	_soltar_la_roca()
	vivo = false
	controlable = false
	_cuerpo.visible = true
	_modelo.mover("muerto")
	murio.emit()


func _actualizar_invulnerable(delta: float) -> void:
	if _invulnerable <= 0.0:
		return
	_invulnerable -= delta
	# Parpadea mientras no le pueden pegar.
	_cuerpo.visible = _invulnerable <= 0.0 or not vivo or int(_invulnerable * 10.0) % 2 == 0


# --- Armas ------------------------------------------------------------------


func _cambiar_arma() -> void:
	arma = Arma.MACHETE if arma == Arma.ESCOPETA else Arma.ESCOPETA
	_mostrar_arma()
	estado_cambiado.emit()


func _mostrar_arma() -> void:
	_modelo.mostrar_arma("escopeta" if arma == Arma.ESCOPETA else "machete")


func _atacar() -> void:
	if arma == Arma.ESCOPETA:
		_disparar()
	else:
		_machetazo()


func _disparar() -> void:
	if balas <= 0:
		_espera_ataque = 0.3
		Sonido.efecto("sin_balas")
		aviso.emit("¡Sin balas! Juntá más o cambiá al machete con Q")
		return
	balas -= 1
	_espera_ataque = ESPERA_ESCOPETA
	Sonido.efecto("disparo", 0.0, randf_range(0.95, 1.05))
	_modelo.atacar("Pistol_Shoot")
	var origen := global_position + Vector3.UP * (0.7 if agachado else 1.2)
	var fin := origen + direccion_mirada * ALCANCE_ESCOPETA
	var objetivo := _enemigo_en_la_mira()
	if objetivo:
		fin = objetivo.centro()
		objetivo.recibir_danio(Reglas.DANIO_TIRO, global_position)
		_empujar(objetivo, 1.0)
		Efectos.impacto(get_parent(), fin)
	else:
		var choque := _rayo(origen, fin, Reglas.CAPA_MUNDO)
		if choque:
			fin = choque.position
			Efectos.impacto(get_parent(), fin, Efectos.ASTILLAS, 10)
	_fogonazo(origen, fin)
	Efectos.humo(get_parent(), origen + direccion_mirada * 0.8, direccion_mirada)
	Efectos.sacudir(self, 0.06, 0.1)
	estado_cambiado.emit()


func _machetazo() -> void:
	_espera_ataque = ESPERA_MACHETE
	Sonido.efecto("machete", 0.0, randf_range(0.9, 1.1))
	_modelo.atacar("Sword_Attack", VELOCIDAD_ANIMACION_MACHETE)
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var enemigo := nodo as Enemigo
		if enemigo == null or not enemigo.esta_vivo():
			continue
		var hacia := enemigo.global_position - global_position
		hacia.y = 0.0
		var distancia := hacia.length() - enemigo.radio()
		if distancia > ALCANCE_MACHETE:
			continue
		if distancia > 0.3 and rad_to_deg(direccion_mirada.angle_to(hacia)) > ANGULO_MACHETE:
			continue
		enemigo.recibir_danio(Reglas.DANIO_MACHETE, global_position)
		_empujar(enemigo, Reglas.EMPUJE_MACHETE)
		Efectos.impacto(get_parent(), enemigo.centro(), Efectos.IMPACTO, 8)


## El golpe que le pegó corre al enemigo en la dirección del golpe.
func _empujar(enemigo: Enemigo, factor: float) -> void:
	var especie: String = (enemigo as Animal).especie if enemigo is Animal else "gorila"
	enemigo.empujar(enemigo.global_position - global_position, Reglas.EMPUJE_TIRO[especie] * factor)


## Adónde va el tiro: el enemigo que tomaría la ayuda para apuntar (si hay)
## o lo primero que toca en línea recta, hasta el alcance de la escopeta.
func punto_de_mira() -> Dictionary:
	var origen := global_position + Vector3.UP * (0.7 if agachado else 1.2)
	var enemigo := _enemigo_en_la_mira() if arma == Arma.ESCOPETA else null
	if enemigo:
		return {"punto": enemigo.centro(), "enemigo": true}
	var alcance := ALCANCE_ESCOPETA if arma == Arma.ESCOPETA else ALCANCE_MACHETE
	var fin := origen + direccion_mirada * alcance
	var choque := _rayo(origen, fin, Reglas.CAPA_MUNDO)
	return {"punto": choque.position if choque else fin, "enemigo": false}


## El enemigo vivo más alineado con la mira, a la vista y en alcance.
func _enemigo_en_la_mira() -> Enemigo:
	var mejor: Enemigo = null
	var mejor_angulo := ANGULO_AUTOAPUNTADO
	var origen := global_position + Vector3.UP
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var enemigo := nodo as Enemigo
		if enemigo == null or not enemigo.esta_vivo():
			continue
		var hacia := enemigo.global_position - global_position
		hacia.y = 0.0
		if hacia.length() > ALCANCE_ESCOPETA + enemigo.radio():
			continue
		var angulo := rad_to_deg(direccion_mirada.angle_to(hacia))
		# Los grandes y cercanos ocupan más ángulo de la vista.
		var margen := rad_to_deg(atan2(enemigo.radio(), maxf(hacia.length(), 0.1)))
		angulo = maxf(angulo - margen, 0.0)
		if angulo >= mejor_angulo:
			continue
		if _rayo(origen, enemigo.centro(), Reglas.CAPA_MUNDO):
			continue
		mejor = enemigo
		mejor_angulo = angulo
	return mejor


func _rayo(desde: Vector3, hasta: Vector3, mascara: int) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(desde, hasta, mascara, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(consulta)


func _fogonazo(desde: Vector3, hasta: Vector3) -> void:
	var largo := desde.distance_to(hasta)
	if largo < 0.1:
		return
	var traza := Fabrica.caja(Vector3(0.05, 0.05, largo), Color(1.0, 0.85, 0.4), Vector3.ZERO, 6.0)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.8, 0.4)
	luz.light_energy = 4.0
	luz.omni_range = 6.0
	var efecto := Node3D.new()
	efecto.add_child(traza)
	efecto.add_child(luz)
	get_parent().add_child(efecto)
	efecto.global_position = desde
	efecto.look_at(hasta)
	traza.position.z = -largo / 2.0
	get_tree().create_timer(0.07).timeout.connect(efecto.queue_free)


# --- Movimiento -------------------------------------------------------------


func _actualizar_aguante(corriendo: bool, delta: float) -> void:
	if corriendo:
		aguante = maxf(aguante - gasto_por_segundo * delta, 0.0)
		if aguante == 0.0:
			cansado = true
	else:
		aguante = minf(aguante + recuperacion_por_segundo * delta, aguante_max)
		if cansado and aguante >= aguante_para_volver_a_correr:
			cansado = false


func _actualizar_agachado(quiere: bool) -> void:
	if quiere == agachado:
		return
	agachado = quiere
	var altura := ALTURA_AGACHADO if agachado else ALTURA_PARADO
	var capsula := _colision.shape as CapsuleShape3D
	capsula.height = altura
	_colision.position.y = altura / 2.0


# --- Trepar -----------------------------------------------------------------


## Si camina contra la cara de una roca trepable (al pie), o hacia el borde
## estando arriba, se agarra y empieza a trepar.
func _agarrarse_a_una_roca(direccion: Vector3) -> void:
	for nodo in get_tree().get_nodes_in_group("trepables"):
		var roca := nodo as RocaTrepable
		var lugar := roca.to_local(global_position)
		var limite := roca.medio_ancho_trepable - MARGEN_AL_TREPAR
		if absf(lugar.x) > roca.medio_ancho_trepable + 0.6:
			continue
		var hacia_la_cara := -direccion.dot(roca.frente())
		var al_pie := lugar.z > 0.0 and lugar.z < ALCANCE_AL_PIE and lugar.y > -0.5 and lugar.y < roca.alto - 1.0
		var arriba := lugar.y > roca.alto - 0.5 and lugar.z < 0.3 and lugar.z > -ALCANCE_ARRIBA
		if al_pie and hacia_la_cara > 0.5:
			_empezar_a_trepar(roca, clampf(lugar.x, -limite, limite), maxf(lugar.y, 0.0), false)
			return
		if arriba and hacia_la_cara < -0.2 and roca.alto > BAJADA_INICIAL:
			_empezar_a_trepar(roca, clampf(lugar.x, -limite, limite), roca.alto - BAJADA_INICIAL, true)
			return


func _empezar_a_trepar(roca: RocaTrepable, costado: float, altura: float, desde_arriba: bool) -> void:
	trepando = roca
	_costado_en_la_roca = costado
	_altura_en_la_roca = altura
	_paso_desde = global_position
	_paso_falta = TIEMPO_DE_PASO
	_paso_a_colgado = true
	_sigue_bajando = desde_arriba and Input.is_action_pressed("adelante")
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	_actualizar_agachado(false)
	_hacia_atras = false
	_modelo.girar_torso(0.0)
	_modelo.mostrar_arma("")
	_modelo.mover("trepar")
	if not _aviso_de_trepar_dado:
		_aviso_de_trepar_dado = true
		aviso.emit("Trepando: adelante sube y atrás baja. Colgado no podés disparar")


## Colgado de la roca: se mueve libre por la cara, mirando hacia ella. Llegar
## arriba lo deja parado en la roca; bajar hasta el pie y seguir, en el piso.
func _trepar(delta: float) -> void:
	_actualizar_aguante(false, delta)
	var roca := trepando
	velocity = Vector3.ZERO
	# Un golpe recibido colgado (el águila) no lo corre: sin esto el empujón
	# quedaba guardado y lo tiraba recién al soltarse, ya arriba.
	_empuje = Vector3.ZERO
	direccion_mirada = -roca.frente()
	rotation.y = Fabrica.angulo_hacia(direccion_mirada)
	_acomodar_la_camara(roca, delta)
	if _paso_falta > 0.0:
		_pasar(roca, delta)
		return
	var entrada := Vector2.ZERO
	if controlable:
		entrada = Input.get_vector("izquierda", "derecha", "adelante", "atras")
	if _sigue_bajando:
		if Input.is_action_pressed("adelante"):
			entrada.y = 1.0
		else:
			_sigue_bajando = false
	var limite := roca.medio_ancho_trepable - MARGEN_AL_TREPAR
	_costado_en_la_roca = clampf(_costado_en_la_roca + entrada.x * VELOCIDAD_TREPAR * delta, -limite, limite)
	_altura_en_la_roca -= entrada.y * VELOCIDAD_TREPAR * delta
	if _altura_en_la_roca >= roca.alto - ALTURA_PARA_SUBIRSE:
		_paso_desde = global_position
		_paso_falta = TIEMPO_DE_PASO
		_paso_a_colgado = false
		return
	if _altura_en_la_roca <= 0.0:
		_altura_en_la_roca = 0.0
		# Llegó al pie: con "atrás" se suelta. Si venía bajando con "adelante"
		# espera colgado a que la suelte (si no, volvería a subir).
		if entrada.y > 0.0 and not _sigue_bajando:
			_soltar_la_roca()
			global_position = roca.punto_de_la_cara(_costado_en_la_roca, 0.05, SEPARACION_AL_TREPAR + 0.3)
			return
	global_position = roca.punto_de_la_cara(_costado_en_la_roca, _altura_en_la_roca, SEPARACION_AL_TREPAR)


## La pasada entre colgado y parado arriba de la roca (o al revés): el cuerpo
## va de un lugar al otro y se endereza o se inclina, sin saltos.
func _pasar(roca: RocaTrepable, delta: float) -> void:
	_paso_falta = maxf(_paso_falta - delta, 0.0)
	var avance := smoothstep(0.0, 1.0, 1.0 - _paso_falta / TIEMPO_DE_PASO)
	var colgado := avance if _paso_a_colgado else 1.0 - avance
	var hasta := roca.punto_de_arriba(_costado_en_la_roca)
	if _paso_a_colgado:
		hasta = roca.punto_de_la_cara(_costado_en_la_roca, _altura_en_la_roca, SEPARACION_AL_TREPAR)
	global_position = _paso_desde.lerp(hasta, avance)
	_cuerpo.rotation.x = INCLINACION_AL_TREPAR * colgado
	_cuerpo.position.y = ALTURA_DEL_CUERPO_AL_TREPAR * colgado
	if _paso_falta == 0.0 and not _paso_a_colgado:
		_soltar_la_roca()


func _acomodar_la_camara(roca: RocaTrepable, delta: float) -> void:
	# La cámara se acomoda detrás, mirando la roca.
	var camara := get_viewport().get_camera_3d() as CamaraSeguimiento
	if camara:
		var detras := atan2(roca.frente().x, roca.frente().z)
		camara.giro = lerp_angle(camara.giro, detras, minf(4.0 * delta, 1.0))


func _soltar_la_roca() -> void:
	if trepando == null:
		return
	trepando = null
	_paso_falta = 0.0
	_sigue_bajando = false
	velocity = Vector3.ZERO
	_cuerpo.rotation.x = 0.0
	_cuerpo.position.y = 0.0
	_mostrar_arma()


func _mantener_en_la_isla() -> void:
	var plano := Vector2(global_position.x, global_position.z)
	if plano.length() > limite_radio:
		plano = plano.normalized() * limite_radio
		global_position.x = plano.x
		global_position.z = plano.y


func _actualizar_mirada(direccion: Vector3, delta: float) -> void:
	var camara := get_viewport().get_camera_3d() as CamaraSeguimiento
	if camara and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apuntar_con_la_camara(camara.adelante(), direccion, delta)
		return
	_hacia_atras = false
	_modelo.girar_torso(0.0)
	if _tiempo_desde_mouse < TIEMPO_PUNTERIA_MOUSE:
		var punto = _punto_del_mouse_en_el_suelo()
		if punto != null:
			var hacia: Vector3 = punto - global_position
			hacia.y = 0.0
			if hacia.length() > 0.1:
				direccion_mirada = hacia.normalized()
	elif direccion != Vector3.ZERO:
		direccion_mirada = direccion.normalized()
	rotation.y = Fabrica.angulo_hacia(direccion_mirada)


## Apunta hacia donde mira la cámara. Quieto, todo el cuerpo mira hacia ahí;
## caminando, las piernas van hacia donde camina (o de espaldas, si va hacia
## atrás) y el torso gira lo que falta para apuntar. No hay animaciones de paso
## lateral: de costado las piernas se abren a lo sumo GIRO_MAXIMO_TORSO de la
## mira y avanza en diagonal.
func _apuntar_con_la_camara(mira: Vector3, direccion: Vector3, delta: float) -> void:
	direccion_mirada = mira
	var cuerpo := mira
	if direccion == Vector3.ZERO:
		_hacia_atras = false
	else:
		var hacia := direccion.normalized()
		var umbral := PI / 2.0 + (-MARGEN_ESPALDAS if _hacia_atras else MARGEN_ESPALDAS)
		_hacia_atras = absf(hacia.signed_angle_to(mira, Vector3.UP)) > umbral
		if _hacia_atras:
			hacia = -hacia
		var desvio := mira.signed_angle_to(hacia, Vector3.UP)
		cuerpo = mira.rotated(Vector3.UP, clampf(desvio, -GIRO_MAXIMO_TORSO, GIRO_MAXIMO_TORSO))
	var objetivo := Fabrica.angulo_hacia(cuerpo)
	rotation.y = lerp_angle(rotation.y, objetivo, minf(RAPIDEZ_GIRO_CUERPO * delta, 1.0))
	# El torso gira justo lo que falta entre las piernas y la mira.
	var falta := wrapf(Fabrica.angulo_hacia(mira) - rotation.y, -PI, PI)
	_modelo.girar_torso(clampf(falta, -GIRO_MAXIMO_TORSO, GIRO_MAXIMO_TORSO))


func _punto_del_mouse_en_el_suelo():
	var camara := get_viewport().get_camera_3d()
	if camara == null:
		return null
	var mouse := get_viewport().get_mouse_position()
	var suelo := Plane(Vector3.UP, global_position.y)
	return suelo.intersects_ray(camara.project_ray_origin(mouse), camara.project_ray_normal(mouse))


# --- Apariencia -------------------------------------------------------------


func _armar_apariencia() -> void:
	_modelo = ModeloHumano.crear("nena" if Partida.personaje == Partida.Personaje.NENA else "varon")
	_cuerpo.add_child(_modelo)


## Las piernas siguen al movimiento; quieto, muestra cómo tiene el arma.
func _animar(moviendose: bool, corriendo: bool) -> void:
	if not vivo or not controlable:
		return
	if agachado:
		_modelo.mover("agachado_mov" if moviendose else "agachado")
	elif moviendose:
		_modelo.mover("correr" if corriendo else "trotar", _hacia_atras)
	else:
		_modelo.mover("escopeta" if arma == Arma.ESCOPETA else "machete")
