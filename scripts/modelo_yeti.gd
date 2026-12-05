class_name ModeloYeti
extends Node3D
## El cuerpo del yeti: el modelo de Tripo (2,60 m parado, esqueleto de Mixamo
## importado como humanoide de Godot, mira a +Z) con animaciones propias de
## gorila armadas por código (ver PosesEsqueleto): anda apoyando los nudillos,
## golpea el piso con los dos brazos, da zarpazos, tira cosas por encima de la
## cabeza y ruge. (Con las animaciones humanas caminaba como una persona, en el
## golpe de puño se metía el brazo en la cara y al correr se le estiraba la
## cadera.)

const ARCHIVO := "res://assets/modelos/animales/yeti/yeti.glb"
## Con las animaciones humanas la suela quedaba 2,3 a 2,9 cm bajo el piso.
## Con las de acá (que apoyan el pie más bajo, ver PosesEsqueleto) queda
## entre -1 y +2 cm en todos los movimientos (medido con la piel en CPU): no
## hace falta subirlo.
const SUBIR := 0.0
## El tamaño: el modelo mide 2,60 m parado. En la referencia de la cima
## (arte-concepto/referencia-situaciones-montana/5-cima-yeti.png), medido
## contra las antorchas, agachado mide unas 2,7 veces al jugador; a 1,0 la
## cabeza agachado quedaba a 2,04 m (1,44 veces la del jugador, 1,42 m). A 1,8
## queda de 4,7 m parado y 3,7 m agachado (2,6 veces).
const ESCALA := 1.8
## A qué rapidez (m/s) la animación de andar se ve a su paso, sin patinar:
## medido (.medir/yeti/paso.tscn), los pies se corren 0,80 a 0,83 m en medio
## ciclo de 0,6 s. A la rapidez del yeti (2,6 m/s) la animación va 1,9 veces
## más rápida.
const RAPIDEZ_DE_ANDAR := 1.36

## Las animaciones: las generadas con Tripo a partir de texto (injertadas en
## yeti_tripo.glb con .medir/yeti/herramientas/injertar_animaciones.py) o las
## armadas por código acá abajo (ANIMACIONES). Para comparar, las de código se
## eligen al abrir el juego con `-- yeti-codigo` al final del comando.
static var con_tripo := not OS.get_cmdline_user_args().has("yeti-codigo")
## Para comparar versiones en las capturas: otro archivo de Tripo y sin las
## correcciones de postura.
static var archivo_tripo := ""
static var corregir_postura := true
const ARCHIVO_TRIPO := "res://assets/modelos/animales/yeti/yeti_tripo.glb"
## Con las de Tripo la suela quedaba 3 a 7 cm bajo el piso (a escala 1,0).
const SUBIR_TRIPO := 0.07 * ESCALA
## La de andar de Tripo avanza sola 2,4 m en 2,97 s (a escala 1,0): ese avance
## se saca (lo pone el juego) y a esta rapidez no patina.
const RAPIDEZ_DE_ANDAR_TRIPO := 2.4 / 2.97 * ESCALA
## Cuándo pega o suelta en cada una (segundos), medido con la mano más
## rápida (.medir/yeti/tripo_medir.tscn).
## Cuánto se encorva cada clip de Tripo (ver _encorvar), y qué parte va en
## cada hueso de la columna. El golpe al piso se encorva al pegar: así los
## puños llegan al suelo.
const ENCORVAR := {"andar": [50.0], "quieto": [45.0], "golpe_piso": [55.0, 0.4, 0.62, 1.3]}
const HUESOS_ENCORVAR := {"Spine": 0.55, "Chest": 0.45}
const EJE_ENCORVAR := Vector3.RIGHT
## Qué parte del encorvado se les devuelve a los brazos (1: cuelgan como
## antes de encorvar; menos: quedan algo adelante, como apoyándose).
const BRAZOS_COLGANDO := 1.5
## La de andar no se acelera más que esto (al cargar resbala un poco, pero
## a 7 veces se veía ridícula).
const RITMO_MAXIMO := 3.2
## Cuánto se echa para atrás al recibir un tiro.
const RETROCESO_GRADOS := 9.0
const MOMENTOS_TRIPO := {"golpe_piso": 0.65, "zarpazo": 1.04, "lanzar": 1.07, "rugir": 0.5, "caer": 0.0, "quieto": 0.0, "andar": 0.0}

var esqueleto: Skeleton3D
var _animaciones: AnimationPlayer
var _cuerpo: Node3D
var _destello: StandardMaterial3D
## Las mallas que se tiñen al recibir un golpe: la capa se pone solo durante
## el destello (puesta siempre, cada malla se dibujaba dos veces).
var _mallas_destello: Array[MeshInstance3D] = []
var _tween_destello: Tween
var _quieto_o_andando := "quieto"
## La mano derecha (para tener lo que va a tirar) y lo que tiene en ella.
var _mano: BoneAttachment3D
var _sostenido: Node3D
var _ocupado := 0.0
## Lo que se le suma encima del clip (ver postura, retroceso y sacudon):
## inclinación hacia adelante (grados), agazapado (0 a 1), el golpe hacia
## atrás al recibir un tiro y el envión hacia adelante al pegar.
var _inclinar := 0.0
var _inclinar_quiere := 0.0
var _agachar := 0.0
var _agachar_quiere := 0.0
var _retroceso := 0.0
var _sacudon := 0.0
var _muerto := false


func _ready() -> void:
	var archivo := (archivo_tripo if archivo_tripo != "" else ARCHIVO_TRIPO) if con_tripo else ARCHIVO
	_cuerpo = (load(archivo) as PackedScene).instantiate()
	_cuerpo.position.y = SUBIR_TRIPO if con_tripo else SUBIR
	_cuerpo.scale = Vector3.ONE * ESCALA
	# El modelo mira hacia su +Z y en el juego adelante es -Z (Fabrica.angulo_hacia),
	# como los personajes: sin el giro caminaba, golpeaba y tiraba de espaldas.
	_cuerpo.rotation.y = PI
	add_child(_cuerpo)
	esqueleto = _cuerpo.find_child("GeneralSkeleton", true, false)
	_mano = BoneAttachment3D.new()
	_mano.bone_name = "RightHand"
	esqueleto.add_child(_mano)
	_destello = StandardMaterial3D.new()
	_destello.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destello.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destello.albedo_color = Color(1.0, 0.35, 0.3, 0.0)
	for malla: MeshInstance3D in _cuerpo.find_children("*", "MeshInstance3D", true, false):
		_mallas_destello.append(malla)
	if con_tripo:
		_animaciones = _cuerpo.find_child("AnimationPlayer", true, false)
		_preparar_las_de_tripo()
	else:
		_animaciones = AnimationPlayer.new()
		_cuerpo.add_child(_animaciones)
		var biblioteca := AnimationLibrary.new()
		for nombre: String in ANIMACIONES:
			var datos: Dictionary = ANIMACIONES[nombre]
			biblioteca.add_animation(nombre, PosesEsqueleto.animacion(esqueleto, datos["cuadros"], datos["largo"], datos["bucle"]))
		_animaciones.add_animation_library("", biblioteca)
	_animaciones.play("quieto")


## Las de Tripo: andar y quieto en bucle, y sin el avance propio de la cadera
## (salvo al caer): el que mueve al yeti es el juego.
func _preparar_las_de_tripo() -> void:
	var biblioteca := _animaciones.get_animation_library("").duplicate(true) as AnimationLibrary
	for nombre in biblioteca.get_animation_list():
		var animacion := biblioteca.get_animation(nombre)
		if nombre in ["andar", "quieto"]:
			animacion.loop_mode = Animation.LOOP_LINEAR
		if nombre == "caer":
			continue
		if ENCORVAR.has(nombre) and corregir_postura:
			_encorvar(animacion, ENCORVAR[nombre])
		var pista := animacion.find_track(NodePath("%GeneralSkeleton:Hips"), Animation.TYPE_POSITION_3D)
		if pista < 0:
			continue
		var primera: Vector3 = animacion.track_get_key_value(pista, 0)
		for k in animacion.track_get_key_count(pista):
			var valor: Vector3 = animacion.track_get_key_value(pista, k)
			animacion.track_set_key_value(pista, k, Vector3(primera.x, valor.y, primera.z))
	_animaciones.remove_animation_library("")
	_animaciones.add_animation_library("", biblioteca)


## Encorva el torso encima del clip de Tripo (que sale con postura de
## persona): gira la columna y el pecho hacia adelante, sin tocar las
## piernas, así queda agachado como gorila sin perder la fluidez del clip.
## "curva" es [grados] (fijo) o [grados, desde, lleno, hasta] (segundos: sube
## de 0 a los grados entre desde y lleno, se mantiene, y baja en 0,3 s).
func _encorvar(animacion: Animation, curva: Array) -> void:
	var grados: float = curva[0]
	for hueso: String in HUESOS_ENCORVAR:
		var pista := animacion.find_track(NodePath("%GeneralSkeleton:" + hueso), Animation.TYPE_ROTATION_3D)
		if pista < 0:
			continue
		for k in animacion.track_get_key_count(pista):
			var t := animacion.track_get_key_time(pista, k)
			var cuanto := 1.0
			if curva.size() == 4:
				cuanto = smoothstep(curva[1], curva[2], t) * (1.0 - smoothstep(curva[3], curva[3] + 0.3, t))
			var giro := Quaternion(EJE_ENCORVAR, deg_to_rad(grados * HUESOS_ENCORVAR[hueso] * cuanto))
			var antes: Quaternion = animacion.track_get_key_value(pista, k)
			animacion.track_set_key_value(pista, k, antes * giro)
	# Los brazos: el pecho los inclinó con él (quedaban apuntando adelante, con
	# las manos arriba). Se los gira para atrás lo mismo, en los ejes de su
	# padre, así siguen colgando hacia el piso y las manos bajan.
	var pecho := esqueleto.find_bone("Chest")
	for lado in ["Left", "Right"]:
		var brazo := esqueleto.find_bone(lado + "UpperArm")
		var pista := animacion.find_track(NodePath("%GeneralSkeleton:" + lado + "UpperArm"), Animation.TYPE_ROTATION_3D)
		if brazo < 0 or pecho < 0 or pista < 0:
			continue
		# El eje del encorvado, pasado a los ejes del padre del brazo.
		var padre := esqueleto.get_bone_parent(brazo)
		var a_padre := (esqueleto.get_bone_global_rest(padre).basis.inverse() * esqueleto.get_bone_global_rest(pecho).basis).orthonormalized()
		var eje := (a_padre * EJE_ENCORVAR).normalized()
		for k in animacion.track_get_key_count(pista):
			var t := animacion.track_get_key_time(pista, k)
			var cuanto := 1.0
			if curva.size() == 4:
				cuanto = smoothstep(curva[1], curva[2], t) * (1.0 - smoothstep(curva[3], curva[3] + 0.3, t))
			var antes: Quaternion = animacion.track_get_key_value(pista, k)
			animacion.track_set_key_value(pista, k, Quaternion(eje, -deg_to_rad(grados * cuanto * BRAZOS_COLGANDO)) * antes)


func _process(delta: float) -> void:
	_ocupado -= delta
	_capa_de_postura(delta)
	if _ocupado <= 0.0 and _animaciones.current_animation != _quieto_o_andando and _animaciones.current_animation != "caer":
		_animaciones.play(_quieto_o_andando, 0.25)


## Rapidez en m/s (negativa: para atrás). Anda en cuatro patas o se queda quieto.
func mover(rapidez: float) -> void:
	_quieto_o_andando = "andar" if absf(rapidez) > 0.3 else "quieto"
	if _ocupado <= 0.0:
		var ritmo := clampf(absf(rapidez) / (RAPIDEZ_DE_ANDAR_TRIPO if con_tripo else RAPIDEZ_DE_ANDAR), 0.5, RITMO_MAXIMO)
		_animaciones.play(_quieto_o_andando, 0.25, signf(rapidez) * ritmo if _quieto_o_andando == "andar" else 1.0)


## Encima del clip: "inclinar" grados hacia adelante (negativo, atrás) y
## "agachar" de 0 a 1 (aplastado, temblando: a punto de cargar). Se llega de a
## poco.
func postura(inclinar: float, agachar: float) -> void:
	_inclinar_quiere = inclinar
	_agachar_quiere = agachar


## Le pegaron: se echa para atrás de golpe y vuelve.
func retroceso() -> void:
	_retroceso = 1.0


## Pegó: un envión hacia adelante y la animación se traba un instante.
func sacudon() -> void:
	_sacudon = 1.0
	_animaciones.speed_scale = 0.15
	get_tree().create_timer(0.09, false).timeout.connect(_animaciones.set.bind("speed_scale", 1.0))


## Cuánto dura una animación (segundos).
func largo(nombre: String) -> float:
	return _animaciones.get_animation(nombre).length


func _capa_de_postura(delta: float) -> void:
	if _muerto:
		return
	_inclinar = move_toward(_inclinar, _inclinar_quiere, 60.0 * delta)
	_agachar = move_toward(_agachar, _agachar_quiere, 4.0 * delta)
	_retroceso = move_toward(_retroceso, 0.0, 4.0 * delta)
	_sacudon = move_toward(_sacudon, 0.0, 5.0 * delta)
	var golpe := sin(_retroceso * PI * 0.5)
	var envion := sin(_sacudon * PI)
	# Adelante es -Z: inclinar hacia adelante es girar en X para el lado negativo.
	rotation.x = -deg_to_rad(_inclinar + envion * 8.0 - golpe * RETROCESO_GRADOS)
	position.z = -envion * 0.35 + golpe * 0.25
	# Agazapado: más bajo y ancho, con un temblor de tensión.
	var temblor := sin(Time.get_ticks_msec() * 0.06) * 0.012 * _agachar
	scale = Vector3(1.0 + 0.06 * _agachar, 1.0 - 0.12 * _agachar + temblor, 1.0 + 0.06 * _agachar)
	rotation.z = temblor * 1.5


## Uno de los movimientos de una sola vez (golpe_piso, zarpazo, lanzar,
## rugir); después vuelve solo a andar o a quedarse quieto.
func hacer(nombre: String) -> void:
	_animaciones.play(nombre, 0.12)
	_ocupado = _animaciones.get_animation(nombre).length


## Segundos desde que empieza un movimiento hasta el momento en que pega o
## suelta lo que tira (para que el daño coincida con la animación).
func momento(nombre: String) -> float:
	return MOMENTOS_TRIPO[nombre] if con_tripo else ANIMACIONES[nombre]["momento"]


func destello() -> void:
	_destello.albedo_color.a = 0.55
	_capa_destello(_destello)
	if _tween_destello:
		_tween_destello.kill()
	_tween_destello = create_tween()
	_tween_destello.tween_property(_destello, "albedo_color:a", 0.0, 0.25)
	_tween_destello.tween_callback(_capa_destello.bind(null))


func _capa_destello(capa: Material) -> void:
	for malla in _mallas_destello:
		malla.material_overlay = capa


## Tiene en la mano derecha lo que va a tirar (lo ve el jugador mientras
## se prepara). Va a su tamaño de verdad: la mano está dentro del modelo
## escalado.
func sostener(tiro: Node3D) -> void:
	soltar()
	_sostenido = tiro
	tiro.scale = Vector3.ONE / ESCALA
	tiro.position = Vector3(0.0, 0.12, 0.05)
	_mano.add_child(tiro)


## Suelta lo que tenía (al tirarlo, al caer o si lo interrumpen).
func soltar() -> void:
	if is_instance_valid(_sostenido):
		_sostenido.queue_free()
	_sostenido = null


## Dónde está la mano derecha ahora (de ahí sale el tiro).
func mano_derecha() -> Vector3:
	return _mano.global_position


## Ruge con los brazos abiertos y cae de espaldas.
func morir() -> void:
	soltar()
	_muerto = true
	scale = Vector3.ONE
	rotation = Vector3.ZERO
	position = Vector3.ZERO
	_animaciones.speed_scale = 1.0
	_animaciones.play("caer", 0.15)
	_ocupado = INF
	if con_tripo:
		# La de Tripo ya cae de espaldas sola.
		return
	var caida := create_tween()
	caida.tween_interval(0.5)
	# De espaldas: la cabeza va hacia +Z (atrás del yeti, lejos del jugador).
	caida.tween_property(self, "rotation:x", PI * 0.47, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	caida.parallel().tween_property(self, "position:y", 0.35 * ESCALA, 0.8)


# --- Las poses ---------------------------------------------------------------
# Direcciones en ejes del personaje (+X su izquierda, +Y arriba, +Z adelante);
# los brazos y las piernas se dan como del lado izquierdo (x hacia afuera) y
# PosesEsqueleto.lados los espeja para el derecho.

## Agachado como gorila: el torso hacia adelante y los brazos colgando.
const TORSO_GORILA := {"_inclinar": 28.0, "_cadera": Vector3(0, -0.12, 0), "Spine": Vector3(0, 0.7, 0.7), "Chest": Vector3(0, 0.72, 0.7), "Neck": Vector3(0, 0.85, 0.5)}
const BRAZO_COLGANDO := {"UpperArm": Vector3(0.35, -0.85, 0.4), "LowerArm": Vector3(0.12, -0.9, 0.4)}
const PIERNA_FLEXIONADA := {"UpperLeg": Vector3(0.2, -0.9, 0.3), "LowerLeg": Vector3(0.06, -0.95, -0.22), "Foot": Vector3(0.05, -0.3, 1.0)}
## Andar con los nudillos: el torso más bajo; brazo adelante o atrás, apoyado.
const TORSO_ANDAR := {"_inclinar": 72.0, "Spine": Vector3(0, 0.05, 1.0), "Chest": Vector3(0, 0.1, 0.99), "Neck": Vector3(0, 0.75, 0.66)}
const BRAZO_ADELANTE := {"UpperArm": Vector3(0.22, -0.82, 0.5), "LowerArm": Vector3(0.06, -0.95, 0.3), "Hand": Vector3(0.0, -1.0, 0.25)}
const BRAZO_ATRAS := {"UpperArm": Vector3(0.22, -0.95, -0.2), "LowerArm": Vector3(0.06, -0.98, -0.12), "Hand": Vector3(0.0, -1.0, 0.25)}
const PIERNA_ADELANTE := {"UpperLeg": Vector3(0.25, -0.35, 0.9), "LowerLeg": Vector3(0.05, -0.95, -0.3), "Foot": Vector3(0.05, -0.3, 1.0)}
const PIERNA_ATRAS := {"UpperLeg": Vector3(0.25, -0.8, 0.3), "LowerLeg": Vector3(0.05, -0.7, -0.7), "Foot": Vector3(0.05, -0.6, 0.8)}
## Rugir: se para, se golpea el pecho con los puños (de a uno) y ruge con
## la cabeza atrás y los brazos abiertos.
const TORSO_ERGUIDO := {"_inclinar": 2.0, "Spine": Vector3(0, 1, 0.08), "Chest": Vector3(0, 1, 0.02), "Neck": Vector3(0, 0.95, 0.3)}
const BRAZO_AL_PECHO := {"UpperArm": Vector3(0.55, -0.3, 0.78), "LowerArm": Vector3(-0.78, 0.3, 0.55)}
const BRAZO_CARGADO := {"UpperArm": Vector3(0.88, -0.05, 0.45), "LowerArm": Vector3(0.1, 0.7, 0.7)}
const TORSO_RUGIR := {"_inclinar": -5.0, "Spine": Vector3(0, 0.96, -0.25), "Chest": Vector3(0, 0.94, -0.3), "Neck": Vector3(0, 0.7, -0.7)}
const BRAZO_ABIERTO := {"UpperArm": Vector3(0.9, 0.4, 0.15), "LowerArm": Vector3(0.65, 0.75, 0.1)}
const PIERNA_ABIERTA := {"UpperLeg": Vector3(0.35, -0.75, 0.55), "LowerLeg": Vector3(0.08, -0.97, -0.2), "Foot": Vector3(0.1, -0.3, 1.0)}
## Golpe al piso: se agacha (anticipación), salta con los brazos arriba, cae
## con todo el peso y los puños en el piso, y se levanta.
const TORSO_CARGA := {"_inclinar": 35.0, "Spine": Vector3(0, 0.6, 0.8), "Chest": Vector3(0, 0.62, 0.78), "Neck": Vector3(0, 0.75, 0.66)}
const BRAZO_CARGA := {"UpperArm": Vector3(0.3, -0.75, -0.6), "LowerArm": Vector3(0.12, -0.8, -0.58)}
const PIERNA_CARGA := {"UpperLeg": Vector3(0.28, -0.45, 0.85), "LowerLeg": Vector3(0.06, -0.92, -0.38), "Foot": Vector3(0.08, -0.3, 1.0)}
const TORSO_SALTO := {"_inclinar": -5.0, "_apoyar": false, "_cadera": Vector3(0, 0.75, 0.25), "Spine": Vector3(0, 0.97, -0.15), "Chest": Vector3(0, 0.95, -0.25), "Neck": Vector3(0, 0.9, 0.4)}
const BRAZO_SALTO := {"UpperArm": Vector3(0.25, 0.95, 0.05), "LowerArm": Vector3(0.1, 0.95, 0.25)}
const PIERNA_SALTO := {"UpperLeg": Vector3(0.2, -0.7, 0.68), "LowerLeg": Vector3(0.05, -0.75, -0.65), "Foot": Vector3(0.05, -0.8, 0.6)}
const TORSO_GOLPE := {"_inclinar": 62.0, "Spine": Vector3(0, 0.3, 0.95), "Chest": Vector3(0, 0.25, 0.97), "Neck": Vector3(0, 0.55, 0.83)}
const BRAZO_GOLPE := {"UpperArm": Vector3(0.22, -0.55, 0.8), "LowerArm": Vector3(0.05, -0.98, 0.2)}
const PIERNA_GOLPE := {"UpperLeg": Vector3(0.4, -0.5, 0.75), "LowerLeg": Vector3(0.08, -0.96, -0.25), "Foot": Vector3(0.12, -0.3, 1.0)}
## Tirar con la derecha (dada como izquierda, espejada): se lleva lo que
## tira atrás y arriba, el torso girado y el peso atrás, con la otra mano
## apuntando; suelta adelante y sigue hasta cruzar por delante.
const TORSO_ARMAR := {"_inclinar": -4.0, "_torcer": -40.0, "_cadera": Vector3(0, 0, -0.1), "Spine": Vector3(0, 0.97, -0.2), "Chest": Vector3(0, 0.96, -0.25), "Neck": Vector3(0, 0.9, 0.4)}
const BRAZO_ARMADO := {"UpperArm": Vector3(0.45, 0.55, -0.7), "LowerArm": Vector3(0.1, 0.9, -0.4)}
const BRAZO_APUNTA := {"UpperArm": Vector3(0.3, 0.1, 0.95), "LowerArm": Vector3(0.1, 0.1, 1.0)}
const TORSO_SUELTA := {"_inclinar": 32.0, "_torcer": 35.0, "_cadera": Vector3(0, 0, 0.15), "Spine": Vector3(0, 0.6, 0.8), "Chest": Vector3(0, 0.55, 0.83), "Neck": Vector3(0, 0.75, 0.66)}
const BRAZO_SUELTA := {"UpperArm": Vector3(-0.1, 0.25, 0.97), "LowerArm": Vector3(-0.2, 0.0, 1.0)}
const BRAZO_SIGUE := {"UpperArm": Vector3(-0.4, -0.55, 0.73), "LowerArm": Vector3(-0.35, -0.85, 0.4)}
const PIERNA_ATRAS_APOYO := {"UpperLeg": Vector3(0.22, -0.9, -0.35), "LowerLeg": Vector3(0.06, -0.9, -0.42), "Foot": Vector3(0.05, -0.5, 0.85)}
const PIERNA_PASO := {"UpperLeg": Vector3(0.22, -0.7, 0.68), "LowerLeg": Vector3(0.06, -0.98, 0.0), "Foot": Vector3(0.05, -0.3, 1.0)}
## Zarpazo de costado con la derecha (dada como izquierda): el brazo afuera y
## atrás a la altura del hombro, el torso girado; barre de lado a lado por
## delante y sigue de largo.
const TORSO_ZARPA_ARMA := {"_inclinar": 20.0, "_torcer": -50.0, "Spine": Vector3(0, 0.8, 0.6), "Chest": Vector3(0, 0.8, 0.6), "Neck": Vector3(0, 0.8, 0.6)}
const BRAZO_ZARPA_ARMA := {"UpperArm": Vector3(0.92, 0.15, -0.35), "LowerArm": Vector3(0.88, 0.1, -0.45)}
const TORSO_ZARPA := {"_inclinar": 25.0, "_torcer": 45.0, "Spine": Vector3(0, 0.75, 0.66), "Chest": Vector3(0, 0.75, 0.66), "Neck": Vector3(0, 0.8, 0.6)}
const BRAZO_ZARPA := {"UpperArm": Vector3(-0.45, 0.05, 0.9), "LowerArm": Vector3(-0.85, -0.05, 0.52)}
const BRAZO_ZARPA_SIGUE := {"UpperArm": Vector3(-0.8, -0.2, 0.55), "LowerArm": Vector3(-0.85, -0.4, 0.2)}

static var ANIMACIONES := {
	"quieto": {"largo": 2.4, "bucle": true, "momento": 0.0, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
		[1.2, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA.merged({"Chest": Vector3(0, 0.78, 0.62), "_cadera": Vector3(0, -0.1, 0)}, true))],
		[2.4, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
	]},
	# En diagonal, como los gorilas: brazo izquierdo con pierna derecha.
	"andar": {"largo": 1.2, "bucle": true, "momento": 0.0, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_ADELANTE.merged(PIERNA_ATRAS), BRAZO_ATRAS.merged(PIERNA_ADELANTE), TORSO_ANDAR)],
		[0.3, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_ANDAR.merged({"_cadera": Vector3(0, -0.17, 0)}, true))],
		[0.6, PosesEsqueleto.lados(BRAZO_ATRAS.merged(PIERNA_ADELANTE), BRAZO_ADELANTE.merged(PIERNA_ATRAS), TORSO_ANDAR)],
		[0.9, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_ANDAR.merged({"_cadera": Vector3(0, -0.17, 0)}, true))],
		[1.2, PosesEsqueleto.lados(BRAZO_ADELANTE.merged(PIERNA_ATRAS), BRAZO_ATRAS.merged(PIERNA_ADELANTE), TORSO_ANDAR)],
	]},
	# Se agacha, salta, cae con todo el peso y pega al tocar el piso (0,78 s).
	"golpe_piso": {"largo": 1.6, "bucle": false, "momento": 0.78, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
		[0.35, PosesEsqueleto.lados(BRAZO_CARGA.merged(PIERNA_CARGA), BRAZO_CARGA.merged(PIERNA_CARGA), TORSO_CARGA)],
		[0.6, PosesEsqueleto.lados(BRAZO_SALTO.merged(PIERNA_SALTO), BRAZO_SALTO.merged(PIERNA_SALTO), TORSO_SALTO)],
		[0.78, PosesEsqueleto.lados(BRAZO_GOLPE.merged(PIERNA_GOLPE), BRAZO_GOLPE.merged(PIERNA_GOLPE), TORSO_GOLPE)],
		[0.9, PosesEsqueleto.lados(BRAZO_GOLPE.merged(PIERNA_GOLPE), BRAZO_GOLPE.merged(PIERNA_GOLPE), TORSO_GOLPE.merged({"_inclinar": 66.0}, true))],
		[1.6, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
	]},
	# Zarpazo de costado con la derecha: pega al barrer (0,52 s).
	"zarpazo": {"largo": 1.15, "bucle": false, "momento": 0.52, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
		[0.38, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_ABIERTA), BRAZO_ZARPA_ARMA.merged(PIERNA_ATRAS_APOYO), TORSO_ZARPA_ARMA)],
		[0.52, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_PASO), BRAZO_ZARPA.merged(PIERNA_ABIERTA), TORSO_ZARPA)],
		[0.7, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_PASO), BRAZO_ZARPA_SIGUE.merged(PIERNA_ABIERTA), TORSO_ZARPA.merged({"_torcer": 60.0}, true))],
		[1.15, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
	]},
	# Arma el tiro atrás (0,55 s) y lo suelta adelante (0,7 s).
	"lanzar": {"largo": 1.35, "bucle": false, "momento": 0.7, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
		[0.55, PosesEsqueleto.lados(BRAZO_APUNTA.merged(PIERNA_PASO), BRAZO_ARMADO.merged(PIERNA_ATRAS_APOYO), TORSO_ARMAR)],
		[0.7, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_PASO), BRAZO_SUELTA.merged(PIERNA_ABIERTA), TORSO_SUELTA)],
		[0.9, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_PASO), BRAZO_SIGUE.merged(PIERNA_ABIERTA), TORSO_SUELTA.merged({"_inclinar": 40.0}, true))],
		[1.35, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
	]},
	# Se para, cuatro golpes al pecho y el rugido.
	"rugir": {"largo": 2.7, "bucle": false, "momento": 1.45, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
		[0.35, PosesEsqueleto.lados(BRAZO_CARGADO.merged(PIERNA_ABIERTA), BRAZO_CARGADO.merged(PIERNA_ABIERTA), TORSO_ERGUIDO)],
		[0.55, PosesEsqueleto.lados(BRAZO_AL_PECHO.merged(PIERNA_ABIERTA), BRAZO_CARGADO.merged(PIERNA_ABIERTA), TORSO_ERGUIDO)],
		[0.75, PosesEsqueleto.lados(BRAZO_CARGADO.merged(PIERNA_ABIERTA), BRAZO_AL_PECHO.merged(PIERNA_ABIERTA), TORSO_ERGUIDO)],
		[0.95, PosesEsqueleto.lados(BRAZO_AL_PECHO.merged(PIERNA_ABIERTA), BRAZO_CARGADO.merged(PIERNA_ABIERTA), TORSO_ERGUIDO)],
		[1.15, PosesEsqueleto.lados(BRAZO_CARGADO.merged(PIERNA_ABIERTA), BRAZO_AL_PECHO.merged(PIERNA_ABIERTA), TORSO_ERGUIDO)],
		[1.45, PosesEsqueleto.lados(BRAZO_ABIERTO.merged(PIERNA_ABIERTA), BRAZO_ABIERTO.merged(PIERNA_ABIERTA), TORSO_RUGIR)],
		[2.2, PosesEsqueleto.lados(BRAZO_ABIERTO.merged(PIERNA_ABIERTA), BRAZO_ABIERTO.merged(PIERNA_ABIERTA), TORSO_RUGIR)],
		[2.7, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
	]},
	"caer": {"largo": 0.5, "bucle": false, "momento": 0.0, "cuadros": [
		[0.0, PosesEsqueleto.lados(BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), BRAZO_COLGANDO.merged(PIERNA_FLEXIONADA), TORSO_GORILA)],
		[0.5, PosesEsqueleto.lados(BRAZO_ABIERTO.merged(PIERNA_ABIERTA), BRAZO_ABIERTO.merged(PIERNA_ABIERTA), TORSO_RUGIR)],
	]},
}
