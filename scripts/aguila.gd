class_name Aguila
extends Enemigo
## Águila real de la montaña. Vuela en círculos altos sobre su lugar ("casa").
## Cuando el jugador entra en su zona baja a acecharlo: da vueltas alrededor de
## él a unos 3 m del suelo, a la altura de la vista, donde se la ve y se le
## puede disparar. Al rato chilla, se queda aleteando de cara a él y se le tira
## en rasante hacia donde estaba en ese momento: se la esquiva moviéndose.
## Pegue o no, vuelve a acecharlo y repite; si él se va, sube a su círculo. Al que está trepando
## con los pies a 1 m o más del pie de la roca no lo ataca: ahí no tiene
## defensa (ver Jugador.fuera_de_alcance). Un tiro (o un machetazo, si llega) la baja.
## Vuela por código; el modelo solo aporta el aleteo. Cada paso se prueba
## con una esfera contra el mundo (rocas, paredes, ladera): si choca, se
## desliza por la roca y sube, y una picada que da contra la roca se corta.
## Si queda lejos de su lugar, metida en la roca o fuera del nivel, vuelve.

enum Estado { PLANEANDO, ACERCANDOSE, ACECHANDO, AVISANDO, PICANDO, SUBIENDO, MUERTA }

const ARCHIVO := "res://assets/modelos/animales/aguila/aguila.glb"
## El cuerpo generado con Tripo, pegado al esqueleto de ARCHIVO.
const MALLA := "res://assets/modelos/animales/aguila/aguila_malla.glb"
## Metros de la cabeza a la punta de la cola, medidos en los huesos: los de un
## águila real (de 66 a 100 cm). Con 0,6 se veía chica y no se la encontraba.
const LARGO := 0.85
## Las otras aves de los niveles 4 a 8: el mismo vuelo y el mismo aleteo, con
## su cuerpo de Tripo pegado al esqueleto del águila (como MALLA), su largo y su
## grito. Si falta la malla, la del águila.
const OTRAS := {
	"buitre": {"malla": "res://assets/modelos/animales/buitre/buitre_malla.glb", "largo": 0.95, "vida": Reglas.VIDA_BUITRE, "grito": "aguila", "tono": 0.7},
	"pagalo": {"malla": "res://assets/modelos/animales/pagalo/pagalo_malla.glb", "largo": 0.6, "vida": Reglas.VIDA_PAGALO, "grito": "aguila", "tono": 1.4},
	"zorro_volador": {"malla": "res://assets/modelos/animales/zorro_volador/zorro_volador_malla.glb", "largo": 0.55, "vida": Reglas.VIDA_ZORRO_VOLADOR, "grito": "aguila", "tono": 1.8},
	"buho": {"malla": "res://assets/modelos/animales/buho/buho_malla.glb", "largo": 0.6, "vida": Reglas.VIDA_BUHO, "grito": "aguila", "tono": 0.5},
}
const HUESO_CABEZA := "Bip01 Head"
const HUESO_COLA := "Bip01 TailNub"
const HUESO_CENTRO := "Bip01 Pelvis"
const ANIMACION := "motion4"
## En qué segundo de la animación tiene las alas arriba, en V: así baja en picada.
const ALAS_ARRIBA := 0.0
## En qué segundo tiene las alas extendidas, casi planas (para planear), y
## cuánto dura un aletazo (medidos en .medir/andares/alas_cap.gd).
const ALAS_PLANEO := 0.22
const PERIODO_ALETEO := 0.675
## Cómo vuela cada una mientras da vueltas o se acerca (ver _aletear): cuántos
## segundos planea entre rachas (de, a), cuántos aletazos da en cada racha y a
## qué ritmo (1 = el del archivo). Las grandes planean (el águila real y el
## buitre aprovechan las térmicas y casi no aletean), el búho alterna unos
## aletazos y un planeo, el págalo aletea seguido y el zorro volador (un
## murciélago) no planea nunca.
const VUELO := {
	"aguila": {"planeo": [3.0, 6.0], "aletazos": 3, "ritmo": 1.0},
	"buitre": {"planeo": [6.0, 10.0], "aletazos": 2, "ritmo": 0.8},
	"buho": {"planeo": [0.8, 1.5], "aletazos": 4, "ritmo": 0.85},
	"pagalo": {"planeo": [0.3, 0.7], "aletazos": 6, "ritmo": 1.3},
	"zorro_volador": {"planeo": [0.0, 0.0], "aletazos": 4, "ritmo": 1.15},
}
## Cuánto baja la cabeza mientras cae muerta (radianes).
const CABEZA_ABAJO := -0.9
## Segundo del aleteo con las alas planas y las puntas un poco caídas: la pose
## de muerta (con ALAS_PLANEO quedaban en V, como por levantar vuelo).
const ALAS_MUERTA := 0.2
const RADIO_DE_VUELO := 8.0
const VELOCIDAD_PLANEO := 6.0
## Hasta esta distancia de su casa (en el mapa) el jugador está en su zona.
const RANGO := 14.0
const TIEMPO_AVISO := 1.0
const VELOCIDAD_PICADA := 12.0
const VELOCIDAD_SUBIDA := 8.0
## Al acechar: a cuántos metros de los pies del jugador vuela, en qué radio
## alrededor de él, con qué rapidez y cuánto tarda en tirarse.
const ALTURA_ACECHO := 3.0
const RADIO_ACECHO := 5.5
const VELOCIDAD_ACECHO := 5.0
const TIEMPO_ACECHO := 2.6
## Al avisar baja hasta esta altura sobre los pies del jugador (la de la vista).
const ALTURA_AVISO := 2.2
## Nunca vuela más cerca que esto de una roca o del suelo, al acechar.
const MARGEN_ROCA := 1.5
## A esta distancia del pecho del jugador (o menos) lo alcanza con las garras.
const ALCANCE_GARRAS := 1.0
const ALTURA_DEL_PECHO := 1.0
## Cuánto planea, ya de vuelta en su círculo, antes de volver a atacar.
const TIEMPO_ENTRE_PICADAS := 2.0
## Cuánto se inclina de costado al girar en el círculo.
const INCLINACION := 0.4
## El cuerpo, para chocar con la roca al volar (alas plegadas al rozar).
const RADIO_CHOQUE := 0.4
## Si queda más lejos que esto de su lugar (en el mapa), o tanto más abajo o
## más arriba, vuelve; mucho más lejos, o metida en la roca sin salir, aparece
## de nuevo en su círculo.
const LEJOS_DE_CASA := 26.0
const ABAJO_DE_CASA := 20.0
const ARRIBA_DE_CASA := 40.0
const PERDIDA := 70.0
## Si en este tiempo volviendo no se acercó a su círculo, aparece en él.
const TRABADA := 4.0
## Cuánto sube su círculo por segundo cuando el círculo pasa por la roca.
const SUBIR_CIRCULO := 3.0

## Borde claro, como luz de luna que le pega por detrás: de noche, marrón
## oscura contra la roca, no se la veía aunque estuviera en la imagen.
const BORDE := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
uniform vec4 color : source_color = vec4(0.75, 0.85, 1.0, 1.0);
uniform float fuerza = 0.55;
void fragment() {
	float borde = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = color.rgb * borde * fuerza;
}
"""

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
## Si el último paso chocó con la roca, y cuánto subió el círculo por eso.
var choco := false
var _altura_extra := 0.0
## Para notar que se trabó volviendo: la mejor distancia a su círculo y desde
## cuándo no la mejora.
var _mejor_distancia := INF
var _sin_mejorar := 0.0
var _esfera := SphereShape3D.new()
var _consulta := PhysicsShapeQueryParameters3D.new()
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
## Si está planeando con las alas quietas y cuánto le falta a esa parte.
var _planea := false
## La caída (ver _morir): ángulos del cuerpo, para qué lado gira, en qué
## ángulo termina la vuelta y si ya quedó en el piso.
var _angulos := Vector3.ZERO
var _lado := 1.0
var _vuelta := 0.0
var _tirada := false
var _resto_vuelo := 0.0


func _ready() -> void:
	super._ready()
	vida = OTRAS[especie]["vida"] if OTRAS.has(especie) else Reglas.VIDA_AGUILA
	vida_max = vida
	# En el aire no choca ni frena a nadie.
	collision_layer = 0
	collision_mask = 0
	add_child(Fabrica.colision_caja(Vector3(0.6, 0.3, 0.6), Vector3.ZERO))
	_esfera.radius = RADIO_CHOQUE
	_consulta.shape = _esfera
	_consulta.collision_mask = Reglas.CAPA_MUNDO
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
	if _estado != Estado.MUERTA:
		_no_perderse()
	_aletear(delta)
	match _estado:
		Estado.PLANEANDO:
			_angulo += VELOCIDAD_PLANEO / RADIO_DE_VUELO * delta
			var antes := global_position
			_volar(_punto_del_circulo() - global_position)
			# El círculo pasa por la roca: lo sube hasta que quede libre.
			if choco:
				_altura_extra = minf(_altura_extra + SUBIR_CIRCULO * delta, ARRIBA_DE_CASA - altura_de_vuelo)
			_orientar(global_position - antes, INCLINACION, delta)
			if _temporizador <= 0.0 and _jugador_en_su_zona():
				_bajar()
		Estado.ACERCANDOSE:
			# Va hacia el punto del acecho más cercano; al llegar, lo acecha.
			if not _jugador_en_su_zona():
				_volver_a_su_circulo()
			else:
				var falta := _punto_de_acecho() - global_position
				var paso := VELOCIDAD_SUBIDA * delta
				if falta.length() <= paso:
					_volar(falta)
					_acechar()
				else:
					_volar(falta.normalized() * paso)
					_orientar(falta, 0.0, delta)
		Estado.ACECHANDO:
			if not _jugador_en_su_zona():
				_volver_a_su_circulo()
			else:
				_angulo += VELOCIDAD_ACECHO / RADIO_ACECHO * delta
				var antes := global_position
				var hacia := _punto_de_acecho()
				_volar((hacia - global_position) * minf(6.0 * delta, 1.0))
				_orientar(global_position - antes, INCLINACION, delta)
				if _temporizador <= 0.0:
					_avisar()
		Estado.AVISANDO:
			# Aletea en el lugar, de cara a él, bajando a la altura de la vista.
			var bajar := lerpf(global_position.y, objetivo.global_position.y + ALTURA_AVISO, minf(3.0 * delta, 1.0)) - global_position.y
			_volar(Vector3.UP * bajar)
			_orientar(_pecho() - global_position, 0.0, delta)
			if not _jugador_en_su_zona():
				_volver_a_su_circulo()
			elif _temporizador <= 0.0:
				_picar()
		Estado.PICANDO:
			var falta := _blanco - global_position
			var paso := VELOCIDAD_PICADA * delta
			if objetivo.vivo and global_position.distance_to(_pecho()) <= ALCANCE_GARRAS and not objetivo.fuera_de_alcance():
				objetivo.recibir_danio(1, global_position)
				_subir()
			elif falta.length() <= paso:
				_volar(falta)
				_subir()
			else:
				_volar(falta.normalized() * paso)
				_orientar(falta, 0.0, delta)
				# Dio contra la roca: corta la picada.
				if choco:
					_subir()
		Estado.SUBIENDO:
			# El jugador se fue (o trepó fuera de su alcance): vuelve arriba.
			var falta := _punto_del_circulo() - global_position
			var paso := VELOCIDAD_SUBIDA * delta
			if falta.length() <= paso:
				_volar(falta)
				_estado = Estado.PLANEANDO
				_temporizador = TIEMPO_ENTRE_PICADAS
				_animaciones.play(ANIMACION, 0.3, 0.6)
			else:
				_volar(falta.normalized() * paso)
				_orientar(falta, 0.0, delta)
				_vigilar_que_vuelve(falta.length(), delta)
		Estado.MUERTA:
			_caer(delta)


func _jugador_en_su_zona() -> bool:
	if objetivo == null or not objetivo.vivo or objetivo.fuera_de_alcance():
		return false
	var al_jugador := objetivo.global_position - casa
	al_jugador.y = 0.0
	return al_jugador.length() <= RANGO


func _pecho() -> Vector3:
	return objetivo.global_position + Vector3.UP * ALTURA_DEL_PECHO


func _punto_del_circulo() -> Vector3:
	return casa + Vector3(sin(_angulo) * RADIO_DE_VUELO, altura_de_vuelo + _altura_extra, cos(_angulo) * RADIO_DE_VUELO)


## Se mueve "movimiento" sin meterse en la roca: avanza hasta tocarla y el
## resto lo usa para deslizarse por la cara de la roca y subir (así la rodea
## o pasa por encima). Deja "choco" en true si tocó.
func _volar(movimiento: Vector3) -> void:
	choco = false
	if movimiento.length() < 0.0001:
		return
	if not is_inside_tree():
		global_position += movimiento
		return
	var libre := _cuanto_libre(movimiento)
	if libre < 0.0:
		# Ya está metida en la roca (la pusieron ahí o el nivel cambió):
		# sale para arriba.
		global_position += Vector3.UP * maxf(movimiento.length(), 0.05)
		choco = true
		return
	if libre >= 1.0:
		global_position += movimiento
		return
	choco = true
	global_position += movimiento * libre
	var resto := movimiento * (1.0 - libre)
	var normal := _normal_de_la_roca(movimiento)
	var desvio := resto.slide(normal)
	desvio = (desvio + Vector3.UP * resto.length()).normalized() * resto.length()
	var libre_desvio := _cuanto_libre(desvio)
	if libre_desvio > 0.0:
		global_position += desvio * libre_desvio


## Qué parte de "movimiento" puede hacer sin tocar la roca (1: todo; -1: ya
## está adentro).
func _cuanto_libre(movimiento: Vector3) -> float:
	_consulta.transform = Transform3D(Basis.IDENTITY, global_position)
	_consulta.motion = movimiento
	var espacio := get_world_3d().direct_space_state
	var partes := espacio.cast_motion(_consulta)
	if partes[0] == 0.0 and partes[1] == 0.0:
		_consulta.motion = Vector3.ZERO
		if not espacio.intersect_shape(_consulta, 1).is_empty():
			return -1.0
		return 0.0
	# Un poco antes del punto seguro, para no quedar rozando.
	return maxf(partes[0] - 0.02 / movimiento.length(), 0.0) if partes[0] < 1.0 else 1.0


## Hacia dónde mira la cara de la roca que tiene adelante.
func _normal_de_la_roca(movimiento: Vector3) -> Vector3:
	_consulta.transform = Transform3D(Basis.IDENTITY, global_position + movimiento.normalized() * 0.05)
	_consulta.motion = Vector3.ZERO
	var info := get_world_3d().direct_space_state.get_rest_info(_consulta)
	if info.has("normal") and (info["normal"] as Vector3).length() > 0.5:
		return info["normal"]
	return -movimiento.normalized()


## Si se fue lejos de su lugar, muy abajo o muy arriba, vuelve a su círculo;
## si está perdida del todo (muy lejos o el número se rompió), aparece en él.
func _no_perderse() -> void:
	var desde_casa := global_position - casa
	var en_el_mapa := Vector2(desde_casa.x, desde_casa.z).length()
	if not global_position.is_finite() or en_el_mapa > PERDIDA or desde_casa.y < -ABAJO_DE_CASA * 2.0:
		_aparecer_en_su_circulo()
		return
	var lejos := en_el_mapa > LEJOS_DE_CASA or desde_casa.y < -ABAJO_DE_CASA or desde_casa.y > ARRIBA_DE_CASA + altura_de_vuelo
	if lejos and _estado != Estado.SUBIENDO and _estado != Estado.PLANEANDO:
		_volver_a_su_circulo()


func _vigilar_que_vuelve(distancia: float, delta: float) -> void:
	if distancia < _mejor_distancia - 0.5:
		_mejor_distancia = distancia
		_sin_mejorar = 0.0
	else:
		_sin_mejorar += delta
		if _sin_mejorar >= TRABADA:
			_aparecer_en_su_circulo()


func _aparecer_en_su_circulo() -> void:
	global_position = _punto_del_circulo()
	_estado = Estado.PLANEANDO
	_temporizador = TIEMPO_ENTRE_PICADAS
	_mejor_distancia = INF
	_sin_mejorar = 0.0
	_animaciones.play(ANIMACION, 0.3, 0.6)


## El punto de la vuelta de acecho alrededor del jugador, a la altura de la
## vista. Si una roca o la ladera se mete entre los dos, vuela más cerca de él
## (no atraviesa la montaña para dar la vuelta).
func _punto_de_acecho() -> Vector3:
	var centro := objetivo.global_position + Vector3.UP * ALTURA_ACECHO
	var punto := centro + Vector3(sin(_angulo), 0.0, cos(_angulo)) * RADIO_ACECHO
	if not is_inside_tree():
		return punto
	var consulta := PhysicsRayQueryParameters3D.create(centro, punto, Reglas.CAPA_MUNDO)
	var choque := get_world_3d().direct_space_state.intersect_ray(consulta)
	if choque:
		var hasta: float = maxf(centro.distance_to(choque.position) - MARGEN_ROCA, 2.0)
		punto = centro + (punto - centro).normalized() * hasta
	return punto


## Baja de su círculo a acechar al jugador, entrando por el lado que le queda cerca.
func _bajar() -> void:
	_estado = Estado.ACERCANDOSE
	var desde_el := global_position - objetivo.global_position
	_angulo = atan2(desde_el.x, desde_el.z)
	_animaciones.play(ANIMACION, 0.3, 1.0)


func _acechar() -> void:
	_estado = Estado.ACECHANDO
	_temporizador = TIEMPO_ACECHO
	_animaciones.play(ANIMACION, 0.3, 0.8)


## Sube a su círculo alto por el punto que le queda más cerca.
func _volver_a_su_circulo() -> void:
	_estado = Estado.SUBIENDO
	_mejor_distancia = INF
	_sin_mejorar = 0.0
	var desde_casa := global_position - casa
	_angulo = atan2(desde_casa.x, desde_casa.z)
	_animaciones.play(ANIMACION, 0.15, 1.5)


## El aviso: chilla y se queda aleteando en el lugar, de cara al jugador.
func _avisar() -> void:
	_estado = Estado.AVISANDO
	_temporizador = TIEMPO_AVISO
	_animaciones.play(ANIMACION, 0.1, 1.8)
	var grito: Dictionary = OTRAS.get(especie, {})
	Sonido.efecto(grito.get("grito", "aguila"), -2.0, randf_range(0.95, 1.05) * float(grito.get("tono", 1.0)))


## Se tira derecho hacia donde está el jugador ahora, con las alas en V.
func _picar() -> void:
	_estado = Estado.PICANDO
	_blanco = _pecho()
	_animaciones.play(ANIMACION, 0.15, 0.0)
	_animaciones.seek(ALAS_ARRIBA, true)


## Después de la picada vuelve a acecharlo (o sube, si él ya no está en su zona).
func _subir() -> void:
	if not _jugador_en_su_zona():
		_volver_a_su_circulo()
		return
	_estado = Estado.ACERCANDOSE
	var desde_el := global_position - objetivo.global_position
	_angulo = atan2(desde_el.x, desde_el.z)
	_animaciones.play(ANIMACION, 0.15, 1.5)


## Dando vueltas, acercándose o acechando, vuela como su especie (VUELO):
## rachas de aletazos y, entre racha y racha, planea con las alas quietas y
## extendidas. Para planear espera a que el aleteo pase por las alas planas,
## así no saltan de golpe. En los otros estados manda cada uno.
func _aletear(delta: float) -> void:
	if _animaciones == null:
		return
	if not _estado in [Estado.PLANEANDO, Estado.ACERCANDOSE, Estado.ACECHANDO]:
		_planea = false
		_resto_vuelo = 0.0
		return
	var vuelo: Dictionary = VUELO.get(especie, VUELO["aguila"])
	var ritmo: float = vuelo["ritmo"]
	_resto_vuelo -= delta
	if _planea:
		# Si un cambio de maniobra la puso a aletear (bajar, acechar), cuenta
		# como una racha.
		if _animaciones.is_playing():
			_planea = false
			_resto_vuelo = int(vuelo["aletazos"]) * PERIODO_ALETEO / ritmo
		elif _resto_vuelo <= 0.0:
			_planea = false
			_resto_vuelo = int(vuelo["aletazos"]) * PERIODO_ALETEO / ritmo
			_animaciones.play(ANIMACION, -1.0, ritmo)
		return
	if not _animaciones.is_playing() or absf(_animaciones.get_playing_speed() - ritmo) > 0.01:
		_animaciones.play(ANIMACION, -1.0, ritmo)
	if _resto_vuelo <= 0.0 and vuelo["planeo"][1] > 0.0:
		var fase := fposmod(_animaciones.current_animation_position - ALAS_PLANEO, PERIODO_ALETEO)
		if fase < delta * ritmo * 1.5:
			_animaciones.seek(_animaciones.current_animation_position - fase, true)
			_animaciones.pause()
			_planea = true
			_resto_vuelo = randf_range(vuelo["planeo"][0], vuelo["planeo"][1])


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


## Cae floja: las alas quedan abiertas, la cabeza se va para abajo y da una
## vuelta entera que se frena; en el piso queda tirada de panza,
## apoyada en lo más bajo y sin moverse. Al rato desaparece. (Antes caía
## girando como un taladro y quedaba parada sobre la punta de un ala, con medio
## metro de ala enterrado.)
func _morir() -> void:
	_estado = Estado.MUERTA
	collision_mask = Reglas.CAPA_MUNDO
	var adelante := -global_basis.z
	adelante.y = 0.0
	velocity = adelante.normalized() * 3.0 if adelante.length() > 0.01 else Vector3.ZERO
	_angulos = global_basis.orthonormalized().get_euler()
	_lado = 1.0 if randf() < 0.5 else -1.0
	_vuelta = roundf(_angulos.z / TAU) * TAU + _lado * TAU
	_animaciones.play(ANIMACION, 0.0, 1.0)
	_animaciones.seek(ALAS_MUERTA, true)
	_animaciones.pause()
	Efectos.polvo(get_parent(), global_position, 0.6)
	Sonido.efecto("muerte", -6.0, randf_range(1.2, 1.4))
	var tween := create_tween()
	tween.tween_interval(4.5)
	tween.tween_property(self, "scale", Vector3.ONE * 0.01, 0.4)
	tween.tween_callback(queue_free)
	murio.emit(self)


## En el aire: frena de a poco, baja la cabeza y la vuelta se apaga.
func _caer(delta: float) -> void:
	if _tirada:
		return
	velocity.y -= _gravedad * delta
	var frena := exp(-0.8 * delta)
	velocity.x *= frena
	velocity.z *= frena
	_angulos.x = lerpf(_angulos.x, CABEZA_ABAJO, 1.0 - exp(-2.5 * delta))
	_angulos.z = lerpf(_angulos.z, _vuelta, 1.0 - exp(-3.0 * delta))
	global_basis = Basis.from_euler(_angulos)
	move_and_slide()
	if is_on_floor():
		_quedar_tirada()


## Toca el piso: se acomoda de panza, un poco ladeada, con lo más bajo de la malla apoyado en el piso, y rebota
## una vez.
func _quedar_tirada() -> void:
	_tirada = true
	velocity = Vector3.ZERO
	collision_mask = 0
	var vuelta := roundf(_angulos.z / TAU) * TAU + _lado * 0.15
	var final := Basis.from_euler(Vector3(-0.12, _angulos.y, vuelta))
	var desde := global_position + Vector3.UP * 1.5
	var rayo := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 4.0, Reglas.CAPA_MUNDO)
	rayo.exclude = [get_rid()]
	var toca := get_world_3d().direct_space_state.intersect_ray(rayo)
	var piso: float = toca.position.y if toca else global_position.y - 0.15
	var abajo := INF
	for p in Efectos._puntos_locales(self):
		abajo = minf(abajo, (final * p).y)
	if abajo == INF:
		abajo = -0.1
	var y := piso - abajo + 0.01
	var tween := create_tween()
	tween.tween_property(self, "quaternion", final.get_rotation_quaternion(), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "global_position:y", y, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "global_position:y", y + 0.06, 0.1).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position:y", y, 0.12).set_ease(Tween.EASE_IN)
	Efectos.polvo(get_parent(), Vector3(global_position.x, piso, global_position.z), 0.5)
	Sonido.efecto("golpe_suelo", -12.0, 1.4)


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
	_cambiar_malla(esqueleto)
	var cabeza := _hueso(esqueleto, HUESO_CABEZA)
	var cola := _hueso(esqueleto, HUESO_COLA)
	var adelante := cabeza - cola
	_modelo.rotation.y = -atan2(-adelante.x, -adelante.z)
	var largo: float = OTRAS[especie]["largo"] if OTRAS.has(especie) else LARGO
	_modelo.scale *= largo / maxf(adelante.length(), 0.0001)
	_modelo.position -= to_local(_hueso(esqueleto, HUESO_CENTRO))
	_ponerle_borde()


## Del archivo original quedan el esqueleto y el aleteo; el cuerpo es el de
## Tripo, ya pesado a esos huesos (MALLA).
func _cambiar_malla(esqueleto: Skeleton3D) -> void:
	for vieja: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		vieja.get_parent().remove_child(vieja)
		vieja.queue_free()
	var ruta := MALLA
	if OTRAS.has(especie) and ResourceLoader.exists(OTRAS[especie]["malla"]):
		ruta = OTRAS[especie]["malla"]
	var archivo: Node = load(ruta).instantiate()
	var malla: MeshInstance3D = archivo.find_children("*", "MeshInstance3D", true, false)[0]
	malla.get_parent().remove_child(malla)
	archivo.free()
	esqueleto.add_child(malla)
	malla.transform = Transform3D.IDENTITY
	malla.skeleton = NodePath("..")


func _ponerle_borde() -> void:
	var sombreador := Shader.new()
	sombreador.code = BORDE
	var borde := ShaderMaterial.new()
	borde.shader = sombreador
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			var material := malla.get_active_material(i)
			if material == null:
				continue
			material = material.duplicate()
			material.next_pass = borde
			malla.set_surface_override_material(i, material)


## Dónde está un hueso, en el mundo (el nombre puede traer un sufijo del archivo).
func _hueso(esqueleto: Skeleton3D, parte: String) -> Vector3:
	for i in esqueleto.get_bone_count():
		if esqueleto.get_bone_name(i).begins_with(parte):
			return esqueleto.global_transform * esqueleto.get_bone_global_pose(i).origin
	push_error("águila: no hay hueso %s" % parte)
	return Vector3.ZERO
