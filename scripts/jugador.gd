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

## Subirse a un borde alto (sin class_name: no hace falta reimportar).
const Subida := preload("res://scripts/subida.gd")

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
## (1,3: como quien escala, de a pares mano-pie; con 2,2 las manos no daban
## abasto y parecía que nadaba por la roca.) La separación es de la roca que
## se ve (ver _separacion): con 0,5 los pies no llegaban a la pared.
const VELOCIDAD_TREPAR := 1.3
const SEPARACION_AL_TREPAR := 0.3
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
## Cuánto tarda en agarrarse a la roca desde el pie.
const TIEMPO_DE_PASO := 0.35
## La salida por arriba (cuelga, tira, los codos arriba, la rodilla, empuja y
## se para: ver Escalador.salida) y la entrada desde arriba para bajar (lo
## mismo al revés, más rápido).
const TIEMPO_DE_SALIDA := 1.8
const TIEMPO_DE_ENTRADA := 0.9
## Colgado de una roca con los pies a esta altura (o más) sobre el suelo de un
## animal, el animal ya no lo alcanza: en la roca no tiene cómo defenderse.
const ALTURA_FUERA_DE_ALCANCE := 1.0
## Cuánto se inclina y se sube el cuerpo al trepar. Con la animación de nadar
## (la que había antes) hacía falta levantarlo (1,25 rad y 0,9 m); la de
## trepar (AnimacionTrepar) ya está parada, mirando a la roca.
const INCLINACION_AL_TREPAR := 0.0
const ALTURA_DEL_CUERPO_AL_TREPAR := 0.0

## Saltar: se agacha un momento (anticipación), se impulsa hasta esta altura
## (metros: sube escalones y rocas de hasta 1 m) y al caer dobla las rodillas.
## Mientras se prepara y al aterrizar anda más lento (lo que queda de su rapidez).
const ALTURA_SALTO := 1.05
const TIEMPO_ANTICIPACION := 0.15
const TIEMPO_ATERRIZAJE := 0.22
const RAPIDEZ_ANTICIPANDO := 0.4
const RAPIDEZ_ATERRIZANDO := 0.5
## Cayendo sin haber saltado (de un borde), a partir de cuándo se ve en el
## aire: segundos y velocidad hacia abajo (en las lomas se despega un instante).
const CAIDA_SIN_SALTO := Vector2(0.25, 2.5)
## Después de cuánto en el aire pasa de la pose del impulso a la de caer.
const TIEMPO_IMPULSO := 0.55
## A qué rapidez (m/s) las animaciones de trotar y correr no patinan.
const RAPIDEZ_TROTE := 3.6
const RAPIDEZ_SPRINT := 6.8

@export var velocidad_caminar := 4.5
## Corriendo va casi el doble que trotando (antes 8: con la misma animación
## se veía como caminar rápido).
@export var velocidad_correr := 9.0
@export var velocidad_agachado := 2.0

@export_group("Cansancio")
@export var aguante_max := 100.0
## Cuánto aguante gasta por segundo corriendo (100 / 18 = 5,5 s de carrera).
@export var gasto_por_segundo := 18.0
## Cuánto recupera por segundo sin correr.
@export var recuperacion_por_segundo := 20.0
## Al agotarse, no puede volver a correr hasta recuperar este aguante.
@export var aguante_para_volver_a_correr := 40.0

var aguante := 0.0
var cansado := false
var _corriendo := false
var agachado := false
var direccion_mirada := Vector3.FORWARD

var corazones := Reglas.CORAZONES_MAX
var balas := Reglas.BALAS_INICIALES
var arma := Arma.ESCOPETA
## La ropa del personaje: ninguna en especial en la isla, "abrigo" en la
## montaña (lo dice su escena). Elige el modelo: ver ModeloHumano.crear.
@export var ropa := ""
## El arma de golpe (Arma.MACHETE): "machete" en la isla, "pico" (de nieve) en
## la montaña, que la pone. Mismos golpe, daño y alcance.
var secundaria := "machete":
	set(nombre):
		secundaria = nombre
		if _modelo:
			_mostrar_arma()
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
## Segundos que le quedan aturdido (el chorro del elefante): no se mueve ni ataca.
var _aturdido := 0.0
var _estrellas: Node3D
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
## Cuánto dura la pasada de ahora y si es por el borde de arriba (la salida o
## la entrada para bajar) o desde el pie.
var _paso_dura := TIEMPO_DE_PASO
var _paso_por_arriba := false
## Dónde estaban los pies al empezar la pasada por arriba (en la roca).
var _paso_altura := 0.0
var _escalador := Escalador.new()
var _separacion_actual := NAN
## Colgado: la cadera abajo y hacia la roca (ver EscaladaIK.cadera).
const CADERA_AL_TREPAR := Vector2(0.14, 0.08)
## El cuerpo acompaña a manos y pies (ver Escalador.estiramiento y los demás):
## cuánto se corre la cadera hacia el pie que empuja, cuánto baja estirada y
## sube encogida (metros), y cuánto se dobla el torso (radianes).
const CADERA_AL_LADO := 0.09
const CADERA_ESTIRADA := 0.06
const CADERA_ENCOGIDA := Vector2(0.07, 0.06)
const TORSO_ESTIRADO := Vector3(-0.1, 0.16, 0.14)
const TORSO_ENCOGIDO := 0.22
## Respira: el pecho sube y baja un poco (radianes, veces por segundo).
const RESPIRA := Vector2(0.025, 2.2)
var _respira := 0.0
## Cuánto se atrasa el cuerpo de donde está en la roca (ver _trepar), como mucho.
const RETRASO_MAXIMO := 0.22
var _retraso := 0.0
var _paso_a_colgado := false
## El salto: "" (en el piso), "prepara", "aire" o "aterriza", y cuánto le
## queda a esa parte (o, en el aire, cuánto lleva).
var salto := ""
var _salto_t := 0.0
## Si saltó él (no si cayó de un borde o de un empujón): solo entonces se
## frena al aterrizar. (Frenado después de la embestida del yeti, el bot no
## llegaba a esquivar el golpe siguiente.)
var _salto_propio := false
## Desde qué altura saltó (los pies al despegar).
var _piso_del_salto := 0.0
## Subiéndose a un borde alto (ver Subida): nada si no.
var subida: Subida
var _subida_t := 0.0
var _sin_piso := 0.0
## Se agarró desde arriba caminando hacia el borde: mientras no suelte
## "adelante", sigue bajando (si no, la misma tecla lo volvería a subir).
var _sigue_bajando := false

@onready var _colision: CollisionShape3D = $Colision
@onready var _cuerpo: Node3D = $Cuerpo


func _ready() -> void:
	add_to_group("jugador")
	# Los límites que son solo para él (ver Reglas.CAPA_BARRERA).
	collision_mask |= Reglas.CAPA_BARRERA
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
	if subida != null:
		_subir(delta)
		return

	var direccion := Vector3.ZERO
	var corriendo := false
	_aturdido = maxf(_aturdido - delta, 0.0)
	if _estrellas and _aturdido == 0.0:
		_estrellas.queue_free()
		_estrellas = null
	if controlable and _aturdido == 0.0:
		_actualizar_agachado(Input.is_action_pressed("agacharse"))
		var entrada := Input.get_vector("izquierda", "derecha", "adelante", "atras")
		direccion = Vector3(entrada.x, 0.0, entrada.y)
		var camara := get_viewport().get_camera_3d() as CamaraSeguimiento
		if camara:
			direccion = direccion.rotated(Vector3.UP, camara.giro)
		var quiere_correr := Input.is_action_pressed("correr") and direccion != Vector3.ZERO
		corriendo = quiere_correr and not cansado and not agachado
		if Input.is_action_just_pressed("saltar"):
			_saltar()
		if Input.is_action_just_pressed("cambiar_arma"):
			_cambiar_arma()
		_sin_disparar = maxf(_sin_disparar - delta, 0.0)
		if Input.is_action_just_pressed("disparar") and _espera_ataque == 0.0 and _sin_disparar == 0.0:
			_atacar()
	_actualizar_aguante(corriendo, delta)
	_corriendo = corriendo

	var velocidad := velocidad_caminar
	if agachado:
		velocidad = velocidad_agachado
	elif corriendo:
		velocidad = velocidad_correr

	_frenado = maxf(_frenado - delta, 0.0)
	if _frenado > 0.0:
		velocidad *= _freno
	velocidad *= _actualizar_salto(delta)
	velocidad *= _en_el_agua(delta, corriendo)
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
		if salto == "aire" and _salto_propio and trepando == null:
			_agarrarse_de_un_borde(direccion.normalized())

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
	Controles.vibrar(0.45, 0.6, 0.3)
	_modelo.golpeado()
	Efectos.sacudir(self, 0.35, 0.3)
	herido.emit()
	estado_cambiado.emit()
	if corazones == 0:
		_morir()


## Si está colgado de una roca con los pies a ALTURA_FUERA_DE_ALCANCE o más
## sobre "suelo" (la altura de los pies del animal). Sin "suelo" (el águila,
## que vuela) cuenta el pie de la roca.
func fuera_de_alcance(suelo := NAN) -> bool:
	if trepando == null:
		return false
	if is_nan(suelo):
		suelo = trepando.punto_de_la_cara(0.0, 0.0, 0.0).y
	return global_position.y - suelo >= ALTURA_FUERA_DE_ALCANCE


## Lo frena: anda a "factor" de su rapidez por "segundos" (la nieve que deja
## la bola del yeti lo llama mientras la pisa).
## Dónde está el agua: (x, z) -> la altura del agua ahí, o -INF si no hay.
## Lo pone cada nivel.
var agua := Callable()
var _espera_onda := 0.0


## Metido en el agua camina más despacio (más cuanto más hondo) y deja ondas;
## corriendo, salpica. Devuelve por cuánto se multiplica la velocidad.
func _en_el_agua(delta: float, corriendo: bool) -> float:
	if not agua.is_valid() or not vivo:
		return 1.0
	# En el aire sigue el freno con que saltó (saltando seguido se cruzaba el
	# agua casi a la velocidad de tierra).
	if not is_on_floor():
		return _freno_agua
	var nivel: float = agua.call(global_position.x, global_position.z)
	var hondo := nivel - global_position.y
	if hondo < 0.06:
		_freno_agua = 1.0
		return 1.0
	_espera_onda -= delta
	var rapidez := Vector2(velocity.x, velocity.z).length()
	var donde := Vector3(global_position.x, nivel, global_position.z)
	if rapidez > 0.5 and _espera_onda <= 0.0:
		_espera_onda = 0.16 if corriendo else 0.32
		if corriendo:
			Efectos.salpicadura(get_parent(), donde, -Vector3(velocity.x, 0.0, velocity.z) * 0.15, 0.6)
			# El sonido, uno cada medio segundo como mucho: cada 0,16 s ocupaba
			# 8 de los 12 canales y se perdían el disparo o el daño.
			if Time.get_ticks_msec() - _ultimo_salpicon > 500:
				_ultimo_salpicon = Time.get_ticks_msec()
				Sonido.efecto("salpicon", -16.0, randf_range(1.1, 1.4))
		else:
			Efectos.onda(get_parent(), donde, 0.7)
	elif rapidez <= 0.5 and _espera_onda <= -1.0:
		# Quieto, de vez en cuando una onda chica.
		_espera_onda = 0.0
		Efectos.onda(get_parent(), donde, 0.4)
	_freno_agua = lerpf(0.75, 0.5, clampf(hondo / 0.9, 0.0, 1.0))
	return _freno_agua


var _freno_agua := 1.0
var _ultimo_salpicon := -1000


## Si en este cuadro va corriendo (para la cámara).
func corriendo_ahora() -> bool:
	return _corriendo


func frenar(factor: float, segundos: float) -> void:
	_freno = factor
	_frenado = maxf(_frenado, segundos)


## Si está frenado ahora (para las pruebas y el HUD).
func esta_frenado() -> bool:
	return _frenado > 0.0


## Lo deja quieto y sin atacar "segundos" (no saca corazones), con estrellitas
## girando sobre la cabeza.
func aturdir(segundos: float) -> void:
	if not vivo:
		return
	_aturdido = maxf(_aturdido, segundos)
	_modelo.golpeado()
	if _estrellas == null:
		_estrellas = Node3D.new()
		_estrellas.position.y = ALTURA_PARADO + 0.25
		var brillo := StandardMaterial3D.new()
		brillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		brillo.albedo_color = Color(1.0, 0.86, 0.25)
		var forma := PrismMesh.new()
		forma.size = Vector3(0.14, 0.14, 0.04)
		for k in 3:
			var estrella := MeshInstance3D.new()
			estrella.mesh = forma
			estrella.material_override = brillo
			estrella.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			estrella.position = Vector3(cos(TAU * k / 3.0), 0.0, sin(TAU * k / 3.0)) * 0.32
			_estrellas.add_child(estrella)
		add_child(_estrellas)
		var giro := _estrellas.create_tween().set_loops()
		giro.tween_property(_estrellas, "rotation:y", TAU, 0.6).from(0.0)


func esta_aturdido() -> bool:
	return _aturdido > 0.0


## La vista se nubla "segundos" (la escupida de la cobra, la ceniza del
## Komodo): un velo verdoso sobre la pantalla que se va de a poco.
var nublado := 0.0
var _velo: ColorRect


func nublar(segundos: float, color := Color(0.55, 0.62, 0.35)) -> void:
	if not vivo:
		return
	nublado = segundos
	if _velo == null:
		var capa := CanvasLayer.new()
		capa.layer = 5
		add_child(capa)
		_velo = ColorRect.new()
		_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		capa.add_child(_velo)
	_velo.color = Color(color, 0.82)
	# Corta el anterior: con dos seguidos, el primero apagaba el velo antes.
	if _tween_velo:
		_tween_velo.kill()
	_tween_velo = _velo.create_tween()
	_tween_velo.tween_interval(segundos * 0.6)
	_tween_velo.tween_property(_velo, "color:a", 0.0, segundos * 0.4)
	_tween_velo.tween_callback(func() -> void: nublado = 0.0)


var _tween_velo: Tween
var _sin_disparar := 0.0


## Un rato sin disparar (el clic que vuelve a atrapar el mouse no es un tiro).
func no_disparar(segundos: float) -> void:
	_sin_disparar = segundos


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
	_terminar_subida()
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
	_modelo.mostrar_arma("escopeta" if arma == Arma.ESCOPETA else secundaria)


func _atacar() -> void:
	if arma == Arma.ESCOPETA:
		_disparar()
	else:
		_machetazo()


func _disparar() -> void:
	if balas <= 0:
		_espera_ataque = 0.3
		Sonido.efecto("sin_balas")
		aviso.emit("¡Sin balas! Juntá más o cambiá al %s con %s" % [secundaria, Controles.nombre("cambiar_arma")])
		return
	balas -= 1
	_espera_ataque = ESPERA_ESCOPETA
	Sonido.efecto("disparo", 0.0, randf_range(0.95, 1.05))
	Controles.vibrar(0.25, 0.35, 0.12)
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


# --- Saltar -----------------------------------------------------------------


## Apretó saltar: en el piso (y sin estar ya saltando ni agachado a propósito)
## empieza a prepararse; el impulso sale al terminar la anticipación.
func _saltar() -> void:
	if salto in ["prepara", "aire"] or not is_on_floor() or Input.is_action_pressed("agacharse"):
		return
	_actualizar_agachado(false)
	salto = "prepara"
	_salto_t = TIEMPO_ANTICIPACION
	_salto_propio = true


## Cada cuadro: avanza el salto (o nota que cae de un borde) y devuelve cuánto
## de su rapidez puede usar al caminar.
func _actualizar_salto(delta: float) -> float:
	_sin_piso = 0.0 if is_on_floor() else _sin_piso + delta
	match salto:
		"prepara":
			_salto_t -= delta
			if _salto_t <= 0.0:
				salto = "aire"
				_salto_t = 0.0
				_piso_del_salto = global_position.y
				velocity.y = sqrt(2.0 * _gravedad * ALTURA_SALTO)
			return RAPIDEZ_ANTICIPANDO
		"aire":
			_salto_t += delta
			if is_on_floor() and velocity.y <= 0.0 and _salto_t > 0.05:
				_aterrizar()
				return RAPIDEZ_ATERRIZANDO if _salto_propio else 1.0
			return 1.0
		"aterriza":
			_salto_t -= delta
			if _salto_t <= 0.0:
				salto = ""
			return RAPIDEZ_ATERRIZANDO if _salto_propio else 1.0
	# Cayendo de un borde sin haber saltado.
	if _sin_piso > CAIDA_SIN_SALTO.x and velocity.y < -CAIDA_SIN_SALTO.y:
		salto = "aire"
		_salto_t = TIEMPO_IMPULSO
		_salto_propio = false
	return 1.0


func _aterrizar() -> void:
	var fuerte := clampf(_salto_t / 1.2, 0.2, 1.0)
	salto = "aterriza"
	_salto_t = TIEMPO_ATERRIZAJE
	Controles.vibrar(0.15 * fuerte, 0.3 * fuerte, 0.1)


## Saltando contra algo de entre Subida.ALTO_MINIMO y Subida.ALTO_MAXIMO (desde
## donde saltó) con lugar arriba para pararse, y sin haberlo pasado con el
## salto: se agarra del borde y se sube.
func _agarrarse_de_un_borde(direccion: Vector3) -> void:
	# Subiendo todavía rápido, el salto puede pasarlo solo (un escalón de 0,9 m
	# se sube saltando, sin colgarse).
	if velocity.y > 0.8:
		return
	var pies := global_position
	# La pared: a la altura de la cintura del piso de donde saltó.
	var desde := Vector3(pies.x, _piso_del_salto + 0.6, pies.z)
	var pared := _rayo(desde, desde + direccion * 0.75, Reglas.CAPA_MUNDO)
	if pared.is_empty() or absf((pared["normal"] as Vector3).y) > 0.3:
		return
	var afuera := (pared["normal"] as Vector3) * Vector3(1.0, 0.0, 1.0)
	afuera = afuera.normalized()
	if afuera.dot(-direccion) < 0.5:
		return
	# Arriba: piso plano un poco adentro del canto, y lugar para pararse.
	var adentro: Vector3 = pared["position"] - afuera * 0.3
	var techo := _piso_del_salto + Subida.ALTO_MAXIMO + 0.1
	var tope := _rayo(Vector3(adentro.x, techo, adentro.z), Vector3(adentro.x, _piso_del_salto + 0.3, adentro.z), Reglas.CAPA_MUNDO)
	if tope.is_empty() or (tope["normal"] as Vector3).y < 0.8:
		return
	var alto: float = tope["position"].y - _piso_del_salto
	if alto < Subida.ALTO_MINIMO or alto > Subida.ALTO_MAXIMO or pies.y > tope["position"].y - 0.15:
		return
	var parado: Vector3 = pared["position"] - afuera * Subida.ADENTRO
	parado.y = tope["position"].y
	var debajo := _rayo(parado + Vector3.UP * 0.3, parado + Vector3.DOWN * 0.3, Reglas.CAPA_MUNDO)
	if debajo.is_empty() or absf(debajo["position"].y - parado.y) > 0.15:
		return
	var lugar := PhysicsShapeQueryParameters3D.new()
	lugar.shape = _colision.shape
	lugar.transform = Transform3D(Basis(), parado + Vector3.UP * (ALTURA_PARADO * 0.5 + 0.05))
	lugar.collision_mask = Reglas.CAPA_MUNDO | Reglas.CAPA_BARRERA
	lugar.exclude = [get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(lugar, 1).is_empty():
		return
	var canto: Vector3 = pared["position"]
	canto.y = tope["position"].y
	subida = Subida.new()
	subida.armar(canto, afuera, alto, pies)
	_subida_t = 0.0
	salto = ""
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	_actualizar_agachado(false)
	_hacia_atras = false
	_modelo.girar_torso(0.0)
	_modelo.mostrar_arma("")
	_modelo.escalada.frente = subida.frente()
	_modelo.escalada.active = true
	_modelo.escalada.peso = 1.0
	_modelo.escalada.cadera = Vector3.ZERO
	_modelo.mover("trepar")
	Controles.vibrar(0.2, 0.25, 0.1)


## Subiéndose al borde: el cuerpo y manos y pies siguen la pose de Subida.
func _subir(delta: float) -> void:
	_subida_t = minf(_subida_t + delta / subida.dura, 1.0)
	var pose := subida.pose(_subida_t)
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	direccion_mirada = -subida.frente()
	rotation.y = Fabrica.angulo_hacia(direccion_mirada)
	global_position = pose["cuerpo"]
	_cuerpo.rotation.x = pose["inclinacion"]
	_modelo.escalada.torso = pose["torso"]
	_modelo.escalada.mirar = pose["mirar"]
	_modelo.escalada.mirar_peso = 0.85 * (1.0 - smoothstep(0.85, 1.0, _subida_t))
	_apoyar(pose["objetivos"], pose["pesos"])
	# Ya parándose, la animación de parado debajo: los brazos bajan al costado.
	_modelo.mover("quieto" if _subida_t > 0.72 else "trepar")
	if _subida_t >= 1.0:
		var arriba := subida.arriba()
		_terminar_subida()
		global_position = arriba


func _terminar_subida() -> void:
	if subida == null:
		return
	subida = null
	_modelo.escalada.active = false
	_modelo.escalada.torso = Vector3.ZERO
	_modelo.escalada.mirar_peso = 0.0
	_cuerpo.rotation.x = 0.0
	velocity = Vector3.ZERO
	_mostrar_arma()


## Si está en el aire (saltando o cayendo).
func en_el_aire() -> bool:
	return salto == "aire"


func _movimiento_de_salto() -> String:
	match salto:
		"prepara":
			return "salto_prepara"
		"aire":
			return "salto" if _salto_t < TIEMPO_IMPULSO else "en_el_aire"
	return "aterriza"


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
	_retraso = 0.0
	_paso_desde = global_position
	_paso_a_colgado = true
	_paso_por_arriba = desde_arriba
	_paso_dura = TIEMPO_DE_ENTRADA if desde_arriba else TIEMPO_DE_PASO
	_paso_falta = _paso_dura
	_paso_altura = altura
	_sigue_bajando = desde_arriba and Input.is_action_pressed("adelante")
	_escalador.empezar(roca, costado, altura)
	_separacion_actual = NAN
	_modelo.escalada.frente = roca.frente()
	_modelo.escalada.active = true
	_modelo.escalada.torso = Vector3.ZERO
	_modelo.escalada.mirar_peso = 0.0
	salto = ""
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
	var rapidez := VELOCIDAD_TREPAR
	var antes_visto := Vector2(_costado_en_la_roca, _altura_vista())
	_costado_en_la_roca = clampf(_costado_en_la_roca + entrada.x * rapidez * delta, -limite, limite)
	_altura_en_la_roca -= entrada.y * rapidez * delta
	if _altura_en_la_roca >= roca.alto - ALTURA_PARA_SUBIRSE:
		_paso_desde = global_position
		_paso_a_colgado = false
		_paso_por_arriba = true
		_paso_dura = TIEMPO_DE_SALIDA
		_paso_falta = _paso_dura
		_paso_altura = _altura_vista()
		_retraso = 0.0
		return
	if _altura_en_la_roca <= 0.0:
		_altura_en_la_roca = 0.0
		# Llegó al pie: con "atrás" se suelta. Si venía bajando con "adelante"
		# espera colgado a que la suelte (si no, volvería a subir).
		if entrada.y > 0.0 and not _sigue_bajando:
			_soltar_la_roca()
			global_position = roca.punto_de_la_cara(_costado_en_la_roca, 0.05, SEPARACION_AL_TREPAR + 0.3)
			return
	# El cuerpo sube a tirones (Escalador.empuje): mientras busca la presa o
	# respira se atrasa y al tirar recupera. El atraso tiene un tope, así que
	# en promedio sube a VELOCIDAD_TREPAR.
	if entrada.y < 0.0:
		var atrasa := -entrada.y * rapidez * (1.0 - _escalador.empuje()) * delta
		_retraso = clampf(_retraso + atrasa, 0.0, RETRASO_MAXIMO)
	else:
		_retraso = move_toward(_retraso, 0.0, rapidez * delta)
	global_position = roca.punto_de_la_cara(_costado_en_la_roca, _altura_vista(), _separacion_suave(roca, delta))
	_escalador.paso(roca, _costado_en_la_roca, _altura_vista(), Vector2(_costado_en_la_roca, _altura_vista()) - antes_visto, delta, _modelo.escalada.errores)
	_acompanar_con_el_cuerpo(roca, delta)
	_apoyar(_escalador.objetivos(roca))


## Colgado, el cuerpo sigue a manos y pies: la cadera sobre el pie que empuja,
## el torso se estira y gira hacia la mano que busca la presa y se encoge al
## tirar, la cabeza mira la próxima presa y el pecho respira.
func _acompanar_con_el_cuerpo(roca: RocaTrepable, delta: float) -> void:
	var e := _escalador
	var derecha := roca.global_basis.x.normalized()
	_modelo.escalada.cadera = (
		Vector3.DOWN * (CADERA_AL_TREPAR.x + CADERA_ESTIRADA * e.estiramiento - CADERA_ENCOGIDA.x * e.encogido)
		- roca.frente() * (CADERA_AL_TREPAR.y + CADERA_ENCOGIDA.y * e.encogido)
		+ derecha * CADERA_AL_LADO * e.ladeo
	)
	_respira = fmod(_respira + delta * RESPIRA.y * TAU, TAU)
	_modelo.escalada.torso = Vector3(
		TORSO_ESTIRADO.x * e.estiramiento + TORSO_ENCOGIDO * e.encogido + sin(_respira) * RESPIRA.x,
		TORSO_ESTIRADO.y * e.estiramiento * e.lado,
		TORSO_ESTIRADO.z * e.estiramiento * e.lado + 0.05 * e.ladeo,
	)
	if e.mirada.is_finite():
		_modelo.escalada.mirar = roca.to_global(e.mirada)
		_modelo.escalada.mirar_peso = 0.85


## Manos y pies a sus presas (con "pesos", cuánto manda cada uno).
func _apoyar(objetivos: Dictionary, pesos := {}) -> void:
	_modelo.escalada.objetivos = objetivos
	_modelo.escalada.pesos = pesos


## Cuánto queda despegado de la caja: sigue la forma de la roca (sale y se
## mete), así el cuerpo queda pegado a la piedra y no adentro.
func _separacion(roca: RocaTrepable) -> float:
	return SEPARACION_AL_TREPAR + roca.relieve_del_cuerpo(_costado_en_la_roca, _altura_vista())


## La altura del cuerpo en la roca, con el atraso de los tirones.
func _altura_vista() -> float:
	return maxf(_altura_en_la_roca - _retraso, 0.0)


## La separación de ahora, que va de a poco hacia _separacion (si no, el
## cuerpo saltaba al pasar de un bloque al otro).
func _separacion_suave(roca: RocaTrepable, delta: float) -> float:
	var hacia := _separacion(roca)
	if is_nan(_separacion_actual):
		_separacion_actual = hacia
	# Nunca adentro de la roca: si sale, se aparta enseguida.
	_separacion_actual = maxf(move_toward(_separacion_actual, hacia, 0.6 * delta), hacia - 0.12)
	return _separacion_actual


## La pasada entre colgado y parado arriba de la roca (o al revés): el cuerpo
## va de un lugar al otro y se endereza o se inclina, sin saltos.
func _pasar(roca: RocaTrepable, delta: float) -> void:
	_paso_falta = maxf(_paso_falta - delta, 0.0)
	if _paso_por_arriba:
		_pasar_por_arriba(roca)
		return
	var avance := smoothstep(0.0, 1.0, 1.0 - _paso_falta / _paso_dura)
	var colgado := avance if _paso_a_colgado else 1.0 - avance
	_modelo.escalada.peso = colgado
	_modelo.escalada.cadera = Vector3.DOWN * CADERA_AL_TREPAR.x - roca.frente() * CADERA_AL_TREPAR.y
	_apoyar(_escalador.objetivos(roca))
	var hasta := roca.punto_de_arriba(_costado_en_la_roca)
	if _paso_a_colgado:
		hasta = roca.punto_de_la_cara(_costado_en_la_roca, _altura_en_la_roca, _separacion(roca))
	global_position = _paso_desde.lerp(hasta, avance)
	_cuerpo.rotation.x = INCLINACION_AL_TREPAR * colgado
	_cuerpo.position.y = ALTURA_DEL_CUERPO_AL_TREPAR * colgado
	if _paso_falta == 0.0 and not _paso_a_colgado:
		_soltar_la_roca()


## Por el borde de arriba: la salida (mano, la otra, tira con el pecho sobre el
## borde, sube la rodilla, se para) o, al revés, la entrada para bajar.
func _pasar_por_arriba(roca: RocaTrepable) -> void:
	var t := 1.0 - _paso_falta / _paso_dura
	if _paso_a_colgado:
		t = 1.0 - t
	var pose := _escalador.salida(roca, _costado_en_la_roca, _paso_altura, t)
	global_position = pose["cuerpo"]
	_modelo.escalada.cadera = (Vector3.DOWN * CADERA_AL_TREPAR.x - roca.frente() * CADERA_AL_TREPAR.y) * (1.0 - smoothstep(0.55, 0.9, t))
	_cuerpo.rotation.x = pose["inclinacion"]
	_modelo.escalada.peso = 1.0
	_modelo.escalada.torso = pose["torso"]
	_modelo.escalada.mirar = pose["mirar"]
	_modelo.escalada.mirar_peso = 0.85 * (1.0 - smoothstep(0.85, 1.0, t))
	_apoyar(pose["objetivos"], pose["pesos"])
	# Ya parándose, debajo de las manos que sueltan va la animación de parado:
	# los brazos bajan al costado (con la de trepar quedaban abiertos).
	# (Al bajar desde arriba es al revés: parado primero, después colgado.)
	_modelo.mover("quieto" if t > 0.72 else "trepar")
	if _paso_falta > 0.0:
		return
	if _paso_a_colgado:
		# Ya colgado, desde arriba: sigue trepando (para abajo) desde ahí.
		_paso_por_arriba = false
		_altura_en_la_roca = _paso_altura
		_separacion_actual = NAN
		_escalador.empezar(roca, _costado_en_la_roca, _altura_en_la_roca)
	else:
		_soltar_la_roca()
		global_position = roca.punto_de_arriba(_costado_en_la_roca)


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
	_paso_por_arriba = false
	_modelo.escalada.active = false
	_modelo.escalada.torso = Vector3.ZERO
	_modelo.escalada.mirar_peso = 0.0
	_retraso = 0.0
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
	if camara and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Controles.usando_joystick):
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
	_modelo = ModeloHumano.crear("nena" if Partida.personaje == Partida.Personaje.NENA else "varon", ropa)
	_cuerpo.add_child(_modelo)


## Las piernas siguen al movimiento; quieto, muestra cómo tiene el arma.
func _animar(moviendose: bool, corriendo: bool) -> void:
	if not vivo or not controlable:
		return
	if salto != "":
		_modelo.mover(_movimiento_de_salto())
	elif agachado:
		_modelo.mover("agachado_mov" if moviendose else "agachado")
	elif moviendose:
		# Las piernas van al ritmo de lo que avanza: si no, los pies patinan y
		# correr parece caminar rápido.
		var rapidez := Vector2(velocity.x, velocity.z).length()
		var ritmo := clampf(rapidez / RAPIDEZ_SPRINT, 0.9, 1.45) if corriendo else clampf(rapidez / RAPIDEZ_TROTE, 0.7, 1.35)
		_modelo.mover("correr" if corriendo else "trotar", _hacia_atras, ritmo)
	else:
		_modelo.mover("escopeta" if arma == Arma.ESCOPETA else "machete")
