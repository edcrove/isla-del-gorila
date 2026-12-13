class_name ModeloAnimal
extends Node3D
## Modelo 3D de cada animal (Sketchfab, ver CREDITOS.md) y cómo se mueve.
## Cada archivo viene distinto (tamaño, hacia dónde mira, animaciones), así que acá
## se ordena todo: queda mirando hacia -Z, apoyado en el piso y del largo pedido.
##   gorila y cocodrilo: animaciones propias (quieto, correr, pisotón, ataque),
##              del mismo autor y con los mismos nombres.
##   pantera:   pantera negra hecha con Tripo en la pose de reposo del leopardo
##              anterior, con su esqueleto, sus pesos y sus animaciones
##              (quieta, caminar, correr, zarpazo; ver .medir/pantera_tripo).
##              Ya es negra: no se tiñe.
##   serpiente: anaconda hecha con Tripo (sin animaciones que sirvan). Repta
##              por código: su cadena de 17 huesos sigue el camino por donde
##              pasó la cabeza, que va zigzagueando; al avisar levanta la parte
##              de adelante y al morir queda panza arriba.
##   lobo:      animaciones propias (quieto, caminar, correr, acechar; Godot
##              les saca el "cycle" del nombre al importar). No trae mordida:
##              ataca con un salto hecho por código.
##   cabra:     animaciones propias (quieta, pastar, caminar, correr, topetazo,
##              golpe y muerte). Embiste corriendo (ver Animal) y al llegar
##              da el topetazo.

const CARPETA := "res://assets/modelos/animales/%s/scene.gltf"
## Los que no vienen como scene.gltf.
const ARCHIVOS := {
	"lobo": "res://assets/modelos/animales/lobo/lobo.glb",
	"cabra": "res://assets/modelos/animales/cabra/cabra.glb",
	"serpiente": "res://assets/modelos/animales/serpiente/anaconda.glb",
}
## Mallas hechas con Tripo y pegadas en Blender al esqueleto del archivo
## original (.medir/pantera_tripo/herramientas/esqueleto_leopardo.py): se carga
## el original, por su esqueleto y sus animaciones, y se le cambia la malla.
const MALLA_NUEVA := {
	"pantera": "res://assets/modelos/animales/pantera/pantera_malla.glb",
	"cocodrilo": "res://assets/modelos/animales/cocodrilo/cocodrilo_malla.glb",
	"lobo": "res://assets/modelos/animales/lobo/lobo_malla.glb",
	"cabra": "res://assets/modelos/animales/cabra/cabra_malla.glb",
}
## Huesos de la mandíbula que no se animan: la boca de la malla de Tripo viene
## cerrada y soldada, y al abrirla se estiraba una membrana entre los dientes.
const MANDIBULA_QUIETA := {"cocodrilo": ["Bone01", "Bone02"]}
## Huesos para saber hacia dónde mira cada archivo: de la pelvis (o la mitad
## del cuerpo) a la cabeza.
const HUESOS_FRENTE := {
	"gorila": ["Head", "Pelvis"],
	"pantera": ["Bip01_Head", "Bip01_Pelvis"],
	"cocodrilo": ["Bip01 Head", "Bip01 Pelvis"],
	"serpiente": ["Tail_0", "Tail_8"],
	"lobo": ["Kopf_Wolf", "Becken_Wolf"],
	"cabra": ["Head_020", "Pelvis_01"],
}
## Pantera, lobo y cabra: sus animaciones de quieto, caminar, correr y atacar
## ("" si no trae), y las que solo tienen algunos: acechar, pastar (quieto
## cuando nadie lo molesta), avisar (antes de atacar), golpe y morir.
const ANDAR := {
	"pantera": {"quieto": "Idle", "caminar": "Walk", "correr": "Run", "atacar": "Attack"},
	"lobo":
	{
		"quieto": "Wolf_Idle_", "caminar": "Wolf_Walk_", "correr": "Wolf_Run_", "atacar": "",
		"acechar": "Wolf_creep",
	},
	"cabra":
	{
		"quieto": "idle", "caminar": "walk", "correr": "run", "atacar": "attack",
		"pastar": "Idle02", "avisar": "Attack01", "golpe": "hit", "morir": "Death",
	},
}
## Pantera: rapidez a la que sus animaciones de caminar y correr avanzan sin
## patinar, en unidades del archivo por segundo (medidas con
## .medir/pantera_paso.gd sobre el leopardo, que tiene el mismo esqueleto); se
## multiplican por la escala del modelo. La de atacar dura 2,7 s: se acelera a 0,8 s.
const PANTERA_PASO_CAMINAR := 0.45
const PANTERA_PASO_CORRER := 2.98
const PANTERA_VELOCIDAD_ATAQUE := 3.3
## Lobo: el archivo trae, además del cuerpo, láminas de pelo suelto en el
## cuello y la panza, con este material. En el juego se veían como jirones
## rotos (son semitransparentes sobre un color casi negro): no se muestran.
const PELO_SUELTO_DEL_LOBO := "Wolf_Fur"
## Lobo: lo mismo, medido con .medir/lobo_medir.tscn.
const LOBO_PASO_CAMINAR := 0.42
const LOBO_PASO_CORRER := 2.6
## El salto del ataque: cuánto avanza y cuánto se levanta (metros).
const LOBO_SALTO := Vector2(1.0, 0.3)
## Cabra: lo mismo, medido con .medir/cabra_medir.tscn. El topetazo dura
## 1,13 s y el golpe 0,83: se aceleran. El aviso (sacude la cabeza) se ajusta a
## lo que dure la preparación.
const CABRA_PASO_CAMINAR := 0.0102
const CABRA_PASO_CORRER := 0.051
## Al embestir va tres veces más rápido que su galope: las patas no lo siguen
## (se verían frenéticas), aceleran hasta acá y el resto lo patina.
const CABRA_TOPE_AL_CORRER := 2.2
const CABRA_VELOCIDAD_TOPETAZO := 2.5
const CABRA_VELOCIDAD_GOLPE := 2.0
## Gorila y cocodrilo: prefijo de sus animaciones ("gorillarun", "crocodileidle"...)
## y rapidez (m/s) a la que la de correr avanza sin patinar.
const PREFIJO := {"gorila": "gorilla", "cocodrilo": "crocodile"}
## (El cocodrilo daría pasos de 0,9 m/s: se lo apura un poco y patina menos
## que si fuera a su rapidez real, que se vería frenético.)
const PASO_CORRER := {"gorila": 3.0, "cocodrilo": 1.3}
## La anaconda de Tripo ya viene del grosor y el color de la referencia (4 m
## de largo, 25 cm de ancho): no se engruesa ni se tiñe. (La anterior era una
## culebra finita que se engrosaba 5 veces y se teñía de oliva.)
const GROSOR_SERPIENTE := 1.0
## Cuánto se levanta la cabeza al reptar, además de lo que ya la trae levantada
## el modelo, y cuánto al avisar (se para como para atacar), en metros; y en
## cuántos huesos baja hasta el piso.
const CABEZA_LEVANTADA := 0.03
const CABEZA_AVISANDO := 0.35
const HUESOS_DEL_CUELLO := 5
## Serpiente: zigzag de la cabeza (de lado a lado, en metros) y cada cuántos
## metros recorridos hace una "S" completa. El cuerpo copia ese camino.
const ZIGZAG := 0.3
## Más lejos que esto de la cámara, la serpiente no anima el cuerpo.
const DISTANCIA_ANIMAR := 45.0
const LARGO_ZIGZAG := 1.3
## Cada cuánto se anota un punto del camino de la cabeza (metros).
const PASO_CAMINO := 0.03
const COLOR_OJOS := Color(1.0, 0.85, 0.2)
## Las esferas de los ojos (ver _armar_ojos): apagadas.
const PONER_OJOS := false
## El aviso antes de atacar: un brillo rojo que late en el contorno del cuerpo.
## Con "furia" (los jefes en la segunda mitad), un brillo suave y quieto.
const SOMBREADOR_AVISO := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
uniform float fuerza = 1.0;
uniform float late = 1.0;
void fragment() {
	float borde = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float pulso = mix(1.0, 0.6 + 0.4 * sin(TIME * 14.0), late);
	ALBEDO = vec3(1.0, 0.1, 0.03) * borde * fuerza * pulso * 1.2;
}
"""
static var _sombreador_aviso: Shader
var _aviso: ShaderMaterial
var _con_aviso := false
const COLOR_OJOS_ENOJADO := Color(1.0, 0.1, 0.05)
## Hueso de la cabeza y dónde quedan los ojos respecto de él (adelante, arriba,
## separación entre ojos), en metros ya escalado.
## La serpiente: sobre los ojos pintados de la anaconda, a los costados de la
## cabeza (el hueso Tail_0 queda en la nuca).
const OJOS := {
	"gorila": {"hueso": "Head", "adelante": 0.16, "arriba": 0.06, "separacion": 0.07},
	"pantera": {
		"hueso": "Bip01_Head", "adelante": 0.02, "arriba": 0.0, "separacion": 0.05, "radio": 0.016,
		"huesos_ojos": ["BN_Eye_L", "BN_Eye_R"],
	},
	"cocodrilo":
	{"hueso": "Bip01 Head", "adelante": 0.27, "arriba": 0.065, "separacion": 0.09, "radio": 0.02},
	"serpiente":
	{"hueso": "Tail_0", "adelante": 0.15, "arriba": 0.03, "separacion": 0.072, "radio": 0.013},
	# Sobre los ojos pintados de la malla de Tripo (más ancha que la anterior:
	# con los valores viejos quedaban adentro de la cabeza).
	"lobo": {"hueso": "Kopf_Wolf", "adelante": 0.155, "arriba": 0.03, "separacion": 0.042, "radio": 0.013},
	# Sobre los ojos pintados del modelo, a los costados de la cabeza.
	"cabra": {"hueso": "Head_020", "adelante": 0.134, "arriba": 0.013, "separacion": 0.1, "radio": 0.022},
}

var especie := ""
## Nadie lo molesta: la cabra pasta en vez de quedarse parada (lo dice Animal).
var tranquilo := false
## Escala que se le aplicó al archivo original.
var _escala := 1.0
var _pivote: Node3D
var _modelo: Node3D
var _esqueleto: Skeleton3D
var _animaciones: AnimationPlayer
var _ojos: StandardMaterial3D
var _destello: StandardMaterial3D
## Las mallas que se tiñen al recibir un golpe: la capa se pone solo durante
## el destello (puesta siempre, cada malla se dibujaba dos veces).
var _mallas_destello: Array[MeshInstance3D] = []
var _tween_destello: Tween
var _rapidez := 0.0
var _fase := 0.0
## Serpiente: cuánto lleva levantada la cabeza ahora (va hacia la de reptar o
## la de avisar de a poco) y alto del cuerpo (metros).
var _levantada := 0.0
var _alto_cuerpo := 0.0
var _muerto := false
var _tween_ataque: Tween
## Lo pone Animal al morir: en el agua, la caída salpica en vez de levantar polvo.
var cae_en_el_agua := false
var _preparando := false
## Serpiente: huesos de la columna (de la cabeza a la cola), su pose inicial,
## la distancia de cada uno a la cabeza y el camino de la cabeza (en el mundo,
## del punto más nuevo al más viejo).
var _columna: Array[int] = []
var _reposo: Array[Transform3D] = []
var _distancias: PackedFloat32Array = []
var _camino: PackedVector3Array = []


## "largo" es el largo del animal en metros (en el gorila, el alto).
func armar(nombre: String, largo: float) -> void:
	especie = nombre
	_pivote = Node3D.new()
	add_child(_pivote)
	_modelo = load(ARCHIVOS.get(nombre, CARPETA % nombre)).instantiate()
	_pivote.add_child(_modelo)
	var esqueletos := _modelo.find_children("*", "Skeleton3D", true, false)
	_esqueleto = esqueletos[0] if not esqueletos.is_empty() else null
	if MALLA_NUEVA.has(nombre):
		_cambiar_malla(MALLA_NUEVA[nombre])
	_animaciones = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _animaciones:
		var quieto: String = ANDAR[nombre]["quieto"] if ANDAR.has(nombre) else PREFIJO.get(nombre, "") + "idle"
		if not _animaciones.has_animation(quieto):
			quieto = _animaciones.get_animation_list()[0]
		_animaciones.play(quieto)
		_animaciones.advance(0.0)
	_ordenar(largo)
	_armar_ojos()
	_armar_destello()
	match especie:
		"pantera":
			_repetir(["Idle", "Walk", "Run"])
		"cocodrilo":
			_repetir(["crocodileidle", "crocodilerun"])
			_sin_pistas(MANDIBULA_QUIETA["cocodrilo"])
		"lobo":
			_repetir(["Wolf_Idle_", "Wolf_Walk_", "Wolf_Run_", "Wolf_creep"])
			_ocultar_material(PELO_SUELTO_DEL_LOBO)
		"cabra":
			_repetir(["idle", "walk", "run", "Idle02"])
		"serpiente":
			# _ordenar la apoya por el hueso más bajo (en el medio del cuerpo):
			# se sube hasta que la panza toque el suelo.
			_modelo.position.y -= _piso_de_la_malla()
			_preparar_columna()


## Saca de todas las animaciones las pistas de esos huesos (las animaciones
## son del archivo y se comparten: basta una vez).
func _sin_pistas(huesos: Array) -> void:
	for nombre in _animaciones.get_animation_list():
		var animacion := _animaciones.get_animation(nombre)
		for pista in range(animacion.get_track_count() - 1, -1, -1):
			var hueso := str(animacion.track_get_path(pista)).get_slice(":", 1)
			for h: String in huesos:
				if hueso.begins_with(h):
					animacion.remove_track(pista)
					break


## Saca las mallas del archivo original y pone la nueva en el mismo
## esqueleto, con su piel (que trae los huesos por nombre).
func _cambiar_malla(ruta: String) -> void:
	for vieja: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		vieja.get_parent().remove_child(vieja)
		vieja.queue_free()
	var archivo: Node = load(ruta).instantiate()
	var malla: MeshInstance3D = archivo.find_children("*", "MeshInstance3D", true, false)[0]
	malla.get_parent().remove_child(malla)
	archivo.free()
	_esqueleto.add_child(malla)
	malla.transform = Transform3D.IDENTITY
	malla.skeleton = NodePath("..")


## Rapidez actual en metros por segundo (0 = quieto, negativa = para atrás).
func mover(rapidez: float) -> void:
	_rapidez = rapidez
	if _muerto or _animaciones == null:
		return
	match especie:
		"gorila", "cocodrilo":
			var prefijo: String = PREFIJO[especie]
			if _animaciones.current_animation in [prefijo + "attack", prefijo + "stomp"]:
				return
			if absf(rapidez) > 0.3:
				_animaciones.play(prefijo + "run", 0.2, rapidez / PASO_CORRER[especie])
			else:
				_animaciones.play(prefijo + "idle", 0.3)
		"pantera":
			_andar(rapidez, PANTERA_PASO_CAMINAR * _escala, PANTERA_PASO_CORRER * _escala)
		"lobo":
			_andar(rapidez, LOBO_PASO_CAMINAR * _escala, LOBO_PASO_CORRER * _escala)
		"cabra":
			_andar(rapidez, CABRA_PASO_CAMINAR * _escala, CABRA_PASO_CORRER * _escala, CABRA_TOPE_AL_CORRER)


## Pantera, lobo y cabra: camina o corre según la rapidez, y ajusta el paso para no
## patinar. "caminar" y "correr" son los metros por segundo a los que avanza
## cada animación; "tope", cuánto se puede acelerar la de correr.
func _andar(rapidez: float, caminar: float, correr: float, tope := INF) -> void:
	var nombres: Dictionary = ANDAR[especie]
	# No corta el aviso, ni el ataque o el golpe que se están viendo.
	if _preparando or (_animaciones.current_animation != "" and _animaciones.current_animation in [nombres["atacar"], nombres.get("golpe", "")]):
		return
	if rapidez > caminar * 2.0:
		_animaciones.play(nombres["correr"], 0.2, minf(rapidez / correr, tope))
	elif rapidez > 0.3:
		_animaciones.play(nombres["caminar"], 0.2, rapidez / caminar)
	elif rapidez < -0.3:
		# Retrocede caminando para atrás (sin pasarse de rápido).
		_animaciones.play(nombres["caminar"], 0.2, maxf(rapidez / caminar, -6.0))
	else:
		_animaciones.play(nombres["pastar"] if tranquilo and nombres.has("pastar") else nombres["quieto"], 0.3)


## Aviso antes de atacar: ojos rojos y una pose de "me preparo". "tiempo" es
## lo que dura el aviso (segundos), para los que tienen una animación de aviso.
func preparar(si: bool, tiempo := 0.5) -> void:
	_preparando = si
	ojos_rojos(si)
	if _muerto:
		return
	if not si:
		# La pantera que se agazapó vuelve a su lugar (si la empujaban mientras
		# se preparaba, quedaba hundida y corrida hasta el próximo ataque).
		if especie == "pantera" and (_pivote.position.y != 0.0 or _pivote.position.z != 0.0):
			var vuelve := create_tween()
			vuelve.tween_property(_pivote, "position", Vector3.ZERO, 0.15)
		return
	match especie:
		"gorila", "cocodrilo":
			_animaciones.play(PREFIJO[especie] + "stomp", 0.1)
		"pantera":
			# Se agazapa: baja la cabeza y echa el cuerpo para atrás.
			_animaciones.play("Idle", 0.15)
			if _tween_ataque:
				_tween_ataque.kill()
			var tween := create_tween()
			_tween_ataque = tween
			tween.tween_property(_pivote, "position:y", -0.12, 0.2)
			tween.parallel().tween_property(_pivote, "position:z", 0.2, 0.2)
		"lobo":
			# Se agazapa, como cuando acecha.
			_animaciones.play(ANDAR["lobo"]["acechar"], 0.15, 0.6)
		"cabra":
			# Sacude la cabeza, una vez, en lo que dura el aviso.
			var aviso: String = ANDAR["cabra"]["avisar"]
			_animaciones.play(aviso, 0.1, _animaciones.get_animation(aviso).length / maxf(tiempo, 0.1))
		# La serpiente levanta la parte de adelante al reptar (inclinar todo el
		# modelo le hundía la cola en la tierra).


## Los ojos se quedan rojos mientras la cabra embiste, aunque ya no avise.
func ojos_rojos(si: bool) -> void:
	_ojos.emission = COLOR_OJOS_ENOJADO if si else COLOR_OJOS
	_ojos.albedo_color = _ojos.emission
	aviso_rojo(si)


## El contorno rojo (ver SOMBREADOR_AVISO): "furia" lo deja suave y sin latir.
func aviso_rojo(si: bool, furia := false) -> void:
	if _aviso == null:
		if _sombreador_aviso == null:
			_sombreador_aviso = Shader.new()
			_sombreador_aviso.code = SOMBREADOR_AVISO
		_aviso = ShaderMaterial.new()
		_aviso.shader = _sombreador_aviso
	_aviso.set_shader_parameter("fuerza", 1.0 if not furia else 0.35)
	_aviso.set_shader_parameter("late", 1.0 if not furia else 0.0)
	_con_aviso = si and not _muerto
	_capa_destello(null)


## Mordida, zarpazo, topetazo o golpe: se lanza hacia adelante y vuelve.
func atacar() -> void:
	preparar(false)
	if _muerto:
		return
	if especie == "gorila":
		_animaciones.play("gorillaattack", 0.05, 0.6)
		_animaciones.queue("gorillaidle")
		return
	if especie == "cocodrilo":
		_animaciones.play("crocodileattack", 0.05)
		_animaciones.queue("crocodileidle")
	if especie == "pantera":
		_animaciones.play("Attack", 0.05, PANTERA_VELOCIDAD_ATAQUE)
		_animaciones.queue("Idle")
	if especie == "cabra":
		_animaciones.play(ANDAR["cabra"]["atacar"], 0.05, CABRA_VELOCIDAD_TOPETAZO)
		_animaciones.queue(ANDAR["cabra"]["quieto"])
	var inclinacion := 0.0 if especie == "serpiente" else deg_to_rad(-4.0)
	if _tween_ataque:
		_tween_ataque.kill()
	var tween := create_tween()
	_tween_ataque = tween
	if especie == "lobo":
		# Sin animación de mordida: salta sobre el jugador con las patas estiradas.
		_animaciones.play(ANDAR["lobo"]["correr"], 0.05, 1.5)
		_animaciones.queue(ANDAR["lobo"]["quieto"])
		tween.tween_property(_pivote, "position:z", -LOBO_SALTO.x, 0.12)
		tween.parallel().tween_property(_pivote, "position:y", LOBO_SALTO.y, 0.12)
		tween.parallel().tween_property(_pivote, "rotation:x", deg_to_rad(12.0), 0.12)
	else:
		tween.tween_property(_pivote, "position:z", -0.7, 0.08)
		tween.parallel().tween_property(_pivote, "rotation:x", inclinacion, 0.08)
	tween.tween_property(_pivote, "position:z", 0.0, 0.2)
	tween.parallel().tween_property(_pivote, "rotation:x", 0.0, 0.2)
	tween.parallel().tween_property(_pivote, "position:y", 0.0, 0.2)


## El gorila golpea el piso (se usa al despertar y al enfurecerse).
func pisoton() -> void:
	if especie == "gorila" and not _muerto:
		_animaciones.play("gorillastomp", 0.1)
		_animaciones.queue("gorillastomp")
		_animaciones.queue("gorillaidle")


func destello() -> void:
	_destello.albedo_color.a = 0.6
	_capa_destello(_destello)
	if _tween_destello:
		_tween_destello.kill()
	_tween_destello = create_tween()
	_tween_destello.tween_property(_destello, "albedo_color:a", 0.0, 0.25)
	_tween_destello.tween_callback(_capa_destello.bind(null))
	# La cabra acusa el golpe (si no está avisando: no se le corta el aviso).
	if especie == "cabra" and not _muerto and not _preparando:
		_animaciones.play(ANDAR["cabra"]["golpe"], 0.05, CABRA_VELOCIDAD_GOLPE)
		_animaciones.queue(ANDAR["cabra"]["quieto"])


## Cae de costado (el cocodrilo y la serpiente quedan panza arriba). La cabra
## trae su propia caída.
func morir() -> void:
	if especie == "serpiente" and not _columna.is_empty():
		# Baja la cabeza antes de quedar quieta: si murió avisando, quedaba
		# con el cuello levantado y dado vuelta.
		_preparando = false
		_levantada = 0.0
		_reptar()
	_muerto = true
	_ojos.emission_enabled = false
	aviso_rojo(false)
	if ANDAR.get(especie, {}).has("morir"):
		_animaciones.clear_queue()
		_animaciones.play(ANDAR[especie]["morir"], 0.1)
		return
	if _animaciones and especie != "serpiente":
		# Las patas vuelven a la pose de parado antes de caer (pausada en el
		# medio de un paso, quedaban duras en el aire).
		var quieto: String = ANDAR.get(especie, {}).get("quieto", "")
		if quieto != "" and _animaciones.has_animation(quieto):
			_animaciones.play(quieto, 0.2)
			_animaciones.seek(0.0, true)
			get_tree().create_timer(0.22).timeout.connect(func() -> void:
				if is_instance_valid(_animaciones):
					_animaciones.pause())
		else:
			_animaciones.pause()
	# El ataque que estaba en el aire se corta: si no, un lobo que moría en
	# medio del salto quedaba flotando a 30 cm.
	# Lo mismo con el agazape de la pantera: muerta agazapada quedaba 12 cm
	# hundida.
	if _tween_ataque:
		_tween_ataque.kill()
	if especie != "serpiente":
		_pivote.position = Vector3.ZERO
		_pivote.rotation.x = 0.0
	# Los de cuatro patas caen con su peso (ver Efectos.desplomar); el peso
	# sale del alto: un zorro casi nada, un alce o un hipopótamo mucho.
	if not especie in ["cocodrilo", "serpiente", "pirana", "pez", "escorpion"]:
		var alto := Efectos._caja_local(_pivote).end.y
		Efectos.desplomar(_pivote, clampf((alto - 0.4) / 2.6, 0.0, 1.0), get_parent().get_parent() if get_parent() else self, 0.0, cae_en_el_agua)
		return
	var giro := PI if especie in ["cocodrilo", "serpiente", "escorpion"] else PI / 2.0
	var tween := create_tween()
	tween.tween_property(_pivote, "rotation:z", giro, 0.5).set_trans(Tween.TRANS_BOUNCE)
	# Panza arriba (el escorpión, chato, de costado quedaba parado de canto
	# como un plato) o de costado: girando sobre el piso quedaba enterrado.
	# Sube lo justo para apoyarse en lo más bajo de la malla, en la pose del
	# momento (con la caja en reposo, el cocodrilo quedaba enterrado).
	var final := Transform3D(Basis.from_euler(Vector3(_pivote.rotation.x, _pivote.rotation.y, giro)), _pivote.position)
	var sube := _pivote.position.y + Efectos.cuanto_subir(_pivote, final)
	tween.parallel().tween_property(_pivote, "position:y", sube, 0.5)


func _process(_delta: float) -> void:
	if especie == "serpiente" and not _muerto and _cerca_de_la_camara():
		_reptar()


## La serpiente mueve 17 huesos por código en cada cuadro: lejos de la cámara
## no se nota y son diez (o hasta treinta) haciéndolo a la vez.
func _cerca_de_la_camara() -> bool:
	var camara := get_viewport().get_camera_3d()
	return camara == null or camara.global_position.distance_to(global_position) < DISTANCIA_ANIMAR


# --- Armado -------------------------------------------------------------------


## Gira el modelo para que mire hacia -Z, lo escala al largo pedido y lo
## apoya en el piso, centrado.
func _ordenar(largo: float) -> void:
	_modelo.rotation.y = _giro_hacia_adelante()
	var caja := _caja()
	var medida := caja.size.y if especie == "gorila" else caja.size.z
	var escala := largo / maxf(medida, 0.0001)
	_modelo.scale *= escala
	_escala = _modelo.scale.x
	caja = _caja()
	var centro_x := caja.get_center().x
	# La pantera se centra por la columna (la cola larga corre el centro).
	if especie == "pantera":
		centro_x = _pivote.to_local(_hueso("Bip01_Pelvis")).x
	_modelo.position += Vector3(-centro_x, -caja.position.y, -caja.get_center().z)


## Cuánto hay que girar el archivo original para que mire hacia -Z.
## "Adelante" es de la pelvis (o la mitad del cuerpo) hacia la cabeza.
func _giro_hacia_adelante() -> float:
	var huesos: Array = HUESOS_FRENTE[especie]
	var adelante := _hueso(huesos[0]) - _hueso(huesos[1])
	# Un nodo con giro "a" mira hacia (-sen a, -cos a): se deshace ese giro.
	return -atan2(-adelante.x, -adelante.z)


## Caja que ocupa el animal, medida con los huesos (las mallas con piel
## informan mal su tamaño).
func _caja() -> AABB:
	var puntos := PackedVector3Array()
	for i in _esqueleto.get_bone_count():
		puntos.append(_esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin)
	var caja := AABB(puntos[0], Vector3.ZERO)
	for punto in puntos:
		caja = caja.expand(punto)
	return _pivote.global_transform.affine_inverse() * caja


func _hueso(parte: String) -> Vector3:
	for i in _esqueleto.get_bone_count():
		if _esqueleto.get_bone_name(i).begins_with(parte) or parte in _esqueleto.get_bone_name(i):
			return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin
	push_error("%s: no hay hueso %s" % [especie, parte])
	return Vector3.ZERO


## Ojos que brillan en la oscuridad (y se ponen rojos antes de atacar). Van
## pegados al hueso de la cabeza, así siguen sus movimientos.
func _armar_ojos() -> void:
	_ojos = Fabrica.material(COLOR_OJOS, 4.0)
	# Sin ojos agregados: los modelos ya traen los suyos pintados, y las esferas
	# amarillas que brillaban se veían como luces pegadas afuera de la cabeza (y
	# en varios, corridas). El aviso de ataque ahora es el brillo rojo del
	# contorno (ver ojos_rojos).
	if not PONER_OJOS:
		return
	var datos: Dictionary = OJOS[especie]
	var radio: float = datos.get("radio", clampf(_caja().size.y * 0.025, 0.015, 0.05))
	var cabeza := _pivote.to_local(_hueso(datos["hueso"]))
	cabeza += Vector3(0.0, datos["arriba"], -datos["adelante"])
	var separacion: float = datos["separacion"]
	var sujecion := BoneAttachment3D.new()
	sujecion.bone_name = _nombre_hueso(datos["hueso"])
	_esqueleto.add_child(sujecion)
	for lado in [-1.0, 1.0]:
		var ojo := Fabrica.esfera(radio, COLOR_OJOS)
		ojo.material_override = _ojos
		sujecion.add_child(ojo)
		var lugar := _pivote.to_global(cabeza + Vector3(separacion * lado, 0.0, 0.0))
		# Si el archivo trae un hueso para cada ojo, van ahí (un poco hacia
		# adelante, para que asomen de la cabeza).
		if datos.has("huesos_ojos"):
			lugar = _hueso(datos["huesos_ojos"][0 if lado < 0.0 else 1]) - _pivote.global_basis.z * datos["adelante"]
		ojo.global_transform = Transform3D(Basis.IDENTITY, lugar)


func _nombre_hueso(parte: String) -> String:
	for i in _esqueleto.get_bone_count():
		if parte in _esqueleto.get_bone_name(i):
			return _esqueleto.get_bone_name(i)
	return _esqueleto.get_bone_name(0)


func _repetir(animaciones: Array) -> void:
	for animacion in animaciones:
		_animaciones.get_animation(animacion).loop_mode = Animation.LOOP_LINEAR


## Tiñe la piel o el pelaje (el material es el mismo para todos los de la
## especie, así que se tiñe el original).
func _tenir(color: Color) -> void:
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var material := malla.get_active_material(superficie) as StandardMaterial3D
			if material:
				material.albedo_color = color


## Esconde las mallas que usan ese material.
func _ocultar_material(nombre: String) -> void:
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var material := malla.mesh.surface_get_material(0) if malla.mesh.get_surface_count() > 0 else null
		if material and material.resource_name == nombre:
			malla.visible = false


## Capa blanca encima de todo el modelo para el destello al recibir un golpe.
func _armar_destello() -> void:
	_destello = StandardMaterial3D.new()
	_destello.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_destello.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destello.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		_mallas_destello.append(malla)


func _capa_destello(capa: Material) -> void:
	# Sin destello, queda el aviso rojo si está avisando.
	if capa == null and _con_aviso:
		capa = _aviso
	for malla in _mallas_destello:
		if is_instance_valid(malla):
			malla.material_overlay = capa


# --- Serpiente ----------------------------------------------------------------


## Huesos de la columna en orden, de la cabeza a la cola (Tail_0 a Tail_16 en
## el rig de Tripo; cada uno es hijo del anterior), y cuánto camino hay desde
## la cabeza hasta cada uno, medido en reposo.
func _preparar_columna() -> void:
	var i := 0
	while true:
		var hueso := _buscar_sufijo("Tail_%d" % i)
		if hueso == -1:
			break
		_columna.append(hueso)
		_reposo.append(_esqueleto.get_bone_global_pose(hueso))
		i += 1
	var total := 0.0
	for k in _columna.size():
		if k > 0:
			total += _reposo[k].origin.distance_to(_reposo[k - 1].origin)
		_distancias.append(total)


func _buscar_sufijo(sufijo: String) -> int:
	for i in _esqueleto.get_bone_count():
		if _esqueleto.get_bone_name(i).ends_with(sufijo):
			return i
	return -1


## Cuánto hay que bajar el modelo para que la malla toque el piso (y anota el
## alto del cuerpo, sin la cabeza levantada, para la caída al morir).
func _piso_de_la_malla() -> float:
	var abajo := INF
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var caja := _pivote.global_transform.affine_inverse() * malla.global_transform * malla.get_aabb()
		abajo = minf(abajo, caja.position.y)
	var cuerpo := _pivote.to_local(_hueso("Tail_8")).y
	_alto_cuerpo = 2.0 * (cuerpo - abajo)
	return abajo


## Reptar: la cabeza avanza zigzagueando y cada hueso se ubica sobre el camino
## que ella dejó, a su distancia de la cabeza, mirando hacia el hueso de
## adelante. Así el cuerpo pasa siempre por donde pasó la cabeza, sin patinar.
## Las cuentas se hacen en el espacio del esqueleto. Cada hueso queda a la
## altura que tiene en reposo (el cuerpo apoyado en el piso), y los del cuello,
## más arriba.
func _reptar() -> void:
	# Un tirón (un cuadro largo) no debe hacer saltar el zigzag: dejaría una esquina.
	var delta := minf(get_process_delta_time(), 1.0 / 30.0)
	_fase += absf(_rapidez) * delta * TAU / LARGO_ZIGZAG + delta * 0.6
	var amplitud := ZIGZAG * clampf(absf(_rapidez), 0.15, 1.0)
	_pivote.position.x = sin(_fase) * amplitud
	var a_esqueleto := _esqueleto.global_transform.affine_inverse()
	# Metros del mundo, en unidades del esqueleto.
	var metro := a_esqueleto.basis.get_scale().y
	var cabeza := _esqueleto.global_transform * _reposo[0].origin
	if _camino.is_empty():
		for k in _columna.size():
			_camino.append(_esqueleto.global_transform * _reposo[k].origin)
	_anotar_cabeza(cabeza)
	# Todo el cuerpo va apoyado en el piso, a la altura de la cabeza.
	var camino := PackedVector3Array()
	for punto in _camino:
		camino.append(a_esqueleto * Vector3(punto.x, cabeza.y, punto.z))
	# (La altura de cada punto del camino no se usa: va la de cada hueso.)
	# Un solo recorrido del camino para todos los huesos (van de la cabeza a la cola).
	var tramo_actual := 1
	var recorrido := 0.0
	var levantada := CABEZA_AVISANDO if _preparando else CABEZA_LEVANTADA
	_levantada = lerpf(_levantada, levantada, minf(delta * 8.0, 1.0))
	var anterior := _reposo[0].origin + Vector3.UP * _levantada * metro
	_esqueleto.set_bone_global_pose(
		_columna[0],
		Transform3D(_engrosar(_reposo[0].origin - _reposo[1].origin) * _reposo[0].basis, anterior)
	)
	for k in range(1, _columna.size()):
		var distancia := _distancias[k]
		while tramo_actual < camino.size() and recorrido + camino[tramo_actual].distance_to(camino[tramo_actual - 1]) < distancia:
			recorrido += camino[tramo_actual].distance_to(camino[tramo_actual - 1])
			tramo_actual += 1
		var punto: Vector3
		if tramo_actual < camino.size():
			var desde := camino[tramo_actual - 1]
			var hasta := camino[tramo_actual]
			punto = desde.lerp(hasta, (distancia - recorrido) / maxf(desde.distance_to(hasta), 0.0001))
		else:
			# El camino no alcanza: sigue derecho desde el último punto.
			var ultimo := camino[camino.size() - 1]
			var direccion := (ultimo - camino[maxi(camino.size() - 2, 0)]).normalized()
			punto = ultimo + direccion * (distancia - recorrido)
		# Lleva la cabeza un poco levantada, y más cuando se prepara para morder.
		punto.y = _reposo[k].origin.y
		if k < HUESOS_DEL_CUELLO:
			punto.y += _levantada * metro * pow(1.0 - float(k) / HUESOS_DEL_CUELLO, 2.0)
		var base := _reposo[k].basis
		var hacia := anterior - punto
		if hacia.length() > 0.0001:
			# Giro de la dirección inicial del hueso a la nueva, con "arriba" de
			# referencia (el giro más corto se da vuelta si casi se oponen).
			var reposo_hacia := _reposo[k - 1].origin - _reposo[k].origin
			base = _engrosar(hacia) * _marco(hacia) * _marco(reposo_hacia).inverse() * base
		_esqueleto.set_bone_global_pose(_columna[k], Transform3D(base, punto))
		anterior = punto


## Agranda lo que rodea a cada hueso, parejo en todas las direcciones. A lo
## largo no se nota: los huesos están cada 3 cm y lo que uno estira lo
## compensa el vecino. (Escalando el modelo entero de costado, en las curvas el
## cuerpo se aplastaba como una cinta; escalando cada hueso solo de costado,
## Godot no puede descomponer la pose y la malla explotaba.)
func _engrosar(_a_lo_largo: Vector3) -> Basis:
	return Basis.IDENTITY.scaled(Vector3.ONE * GROSOR_SERPIENTE)


## Base que mira hacia "adelante" con el "arriba" lo más vertical posible: así
## el giro de cada hueso es de costado o de cabeceo (el cuello que se levanta),
## sin retorcerse.
func _marco(adelante: Vector3) -> Basis:
	var z := adelante.normalized()
	var x := Vector3.UP.cross(z)
	if x.length() < 0.001:
		x = Vector3.RIGHT
	x = x.normalized()
	return Basis(x, z.cross(x), z)


## Agrega la posición de la cabeza al camino. Si retrocede, se borra el
## pedazo de camino que pisa de vuelta.
func _anotar_cabeza(cabeza: Vector3) -> void:
	while (
		_rapidez < 0.0 and _camino.size() > 2
		and cabeza.distance_to(_camino[1]) < _camino[0].distance_to(_camino[1])
	):
		_camino.remove_at(0)
	if cabeza.distance_to(_camino[0]) >= PASO_CAMINO:
		_camino.insert(0, cabeza)
	else:
		_camino[0] = cabeza
	# Se guarda un poco más que el largo del cuerpo.
	var largo := 0.0
	for i in range(1, _camino.size()):
		largo += _camino[i].distance_to(_camino[i - 1])
		if largo > 4.0 and i < _camino.size() - 1:
			_camino.resize(i + 1)
			break
