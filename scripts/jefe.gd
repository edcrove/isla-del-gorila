class_name Jefe
extends Enemigo
## Los jefes de los niveles 4 a 8 (rinoceronte, oso, morsa, dragón y jaguar): la pelea del elefante (ver Elefante) con los números y los ataques
## de cada uno en "datos" (ver JEFES), y el cuerpo en ModeloJefe.
## Como el gorila, el yeti y el elefante: duerme hasta que el jugador entra a
## su zona, tiene barra de vida y vuelve a dormirse si el jugador se va lejos.
## Se acomoda a unos metros del jugador y lo rodea; entre pausa y pausa ataca:
##   carga: después de amenazar (sacude la cabeza y pisa fuerte), baja la
##          cabeza y corre derecho. Si "aturde", al chocar contra una roca o
##          un árbol queda aturdido unos segundos: es el momento de pegarle.
##   estocada: de cerca, baja la cabeza y la revolea (cuerno, colmillos,
##          zarpazo o mordida). Saca un corazón.
##   pisotón: muy de cerca se para en las patas de atrás y cae: saca un
##          corazón y empuja.
##   tiro: agarra lo que hay en el piso (una roca, un tronco, hielo) y lo
##          revolea en arco hacia el jugador; un aro marca dónde cae.
##   abanico: clava la cabeza en el suelo y tira varias piedras en abanico.
##          El oso ("raspa"): raspa el suelo con la pata y tira un abanico de
##          tierra y piedras chicas hacia el jugador (ver _tirar_abanico).
## Con menos de la mitad de la vida (fase 2) la pausa baja, carga más seguido
## y, con "cargas_furioso", encadena dos cargas.
## El dragón (nivel 7) tiene los suyos, que elige según dónde está el jugador
## (ver _elegir_ataque_dragon):
##   fuego: toma aire y tira una llamarada de "dura_fuego" segundos que sigue
##          al jugador girando despacio: correrse de costado la esquiva.
##   aletazo: levanta las alas y las baja de golpe: una polvareda que deja al
##          jugador sin ver "ceguera" segundos si está cerca. No saca corazones.
##   coletazo (el pisotón): con el jugador al costado o atrás, curva la cola y
##          la barre de un lado al otro.
##   mordida (la estocada): con el jugador adelante, echa la cabeza atrás y la
##          tira hacia él.
##   vuelo: se agacha, salta batiendo las alas y planea hacia el jugador; un
##          aro marca dónde va a caer y cae encima con todo el peso (pega al
##          que quedó adentro del aro). Al caer ruge.
##   rugido (la amenaza): también al despertarse y al enfurecerse.

signal vida_cambiada(vida: int, maxima: int)
signal desperto
signal se_durmio

enum Estado {
	DORMIDO, ANDANDO, PREPARANDO_CHORRO, CHORRO, PREPARANDO_TRONCO, PREPARANDO_PISOTON,
	AGAZAPADO, CARGANDO, RECUPERANDO, MUERTO, AMENAZA, ESTOCADA, SALTANDO, ALETAZO, VOLANDO
}

## Por jefe. "tamano": caja de choque (ancho, alto, largo). "piedra": lo que
## tira ("roca", "tronco" o "hielo"). "ataques": los que usa, de los de arriba.
const JEFES := {
	"rinoceronte":
	{
		"vida": Reglas.VIDA_RINOCERONTE, "tamano": Vector3(1.4, 1.7, 3.4), "sonido": "hipopotamo",
		"velocidad": 2.6, "distancia_ideal": 10.0, "pausa": 2.4, "pausa_furioso": 1.5,
		"velocidad_carga": 12.5, "aviso_carga": 0.5, "carga_maxima": 2.0, "empuje_carga": 16.0,
		"prob_carga": 0.4, "prob_carga_furioso": 0.6, "cargas_furioso": 2,
		"aturde": 3.0, "aturde_furioso": 2.0,
		"distancia_estocada": 4.2, "alcance_estocada": 3.4, "aviso_estocada": 1.1,
		"distancia_pisoton": 0.0, "alcance_pisoton": 0.0,
		"piedra": "roca", "aviso_tiro": 1.4, "abanico": 5,
		# Como un rinoceronte de verdad: resopla y escarba (amenaza), embiste
		# (y si choca queda aturdido) y, de cerca, cornea. No tira piedras.
		"ataques": ["carga", "estocada", "amenaza"],
	},
	# El oso pardo: carga corta, dos zarpazos seguidos, se para en dos patas
	# para caer encima con todo el peso y, de media distancia, raspa el suelo
	# con la pata y tira tierra y piedras chicas hacia el jugador. (Antes
	# arrancaba troncos y los revoleaba: un oso no hace eso. El 10/12 se
	# decidió que ningún jefe tirara piedras ni troncos; el 20/12 Ed aprobó
	# esta excepción para el oso: la decisión 6 de PLAN_MEJORAS.md.)
	"oso":
	{
		"vida": Reglas.VIDA_OSO, "tamano": Vector3(1.3, 1.5, 2.6), "sonido": "leon",
		# ×1,35, del tamaño de un Kodiak: 3,1 m de largo y 2 m de alto (antes
		# un pardo mediano). Agranda el modelo, la caja y los alcances.
		"escala": 1.35,
		"velocidad": 3.2, "distancia_ideal": 6.0, "golpes_estocada": 2, "pausa": 2.4, "pausa_furioso": 1.4,
		"velocidad_carga": 11.5, "aviso_carga": 0.8, "carga_maxima": 1.9, "empuje_carga": 14.0,
		"prob_carga": 0.35, "prob_carga_furioso": 0.5, "cargas_furioso": 1,
		"aturde": 0.0, "aturde_furioso": 0.0,
		"distancia_estocada": 3.8, "alcance_estocada": 3.2, "aviso_estocada": 1.0,
		"distancia_pisoton": 5.0, "alcance_pisoton": 5.0,
		# El zarpazo al suelo: raspa 0,9 s (el aviso), tira "abanico" piedras
		# (dos más furioso) separadas "paso_abanico" m a la distancia del
		# jugador, que vuelan "vuelo_piedra" s y pegan en un aro de
		# "alcance_piedra" m. Lo elige con "prob_abanico" y solo de "abanico_desde" a
		# "abanico_hasta" m. Apuntan a donde está el jugador al soltarlas: en
		# los 1,3 s de vuelo, correrse unos 3,5 m de costado lo esquiva.
		"piedra": "tierra", "aviso_tiro": 0.9, "abanico": 3, "raspa": true,
		"prob_abanico": 0.45, "abanico_desde": 4.5, "abanico_hasta": 11.0,
		"paso_abanico": 2.2, "vuelo_piedra": 1.3, "alcance_piedra": 1.1,
		"color_piedra": Color(0.36, 0.27, 0.18),
		"ataques": ["carga", "estocada", "pisoton", "abanico", "amenaza"],
	},
	# La morsa gigante: se arrastra de panza (carga), clava los colmillos de
	# cerca y se levanta para dejarse caer con todo el cuerpo: el golpe parte
	# el hielo alrededor. En la fase 2 se arrastra dos veces seguidas. (Antes
	# tiraba bloques de hielo en abanico.)
	"morsa":
	{
		"vida": Reglas.VIDA_MORSA, "tamano": Vector3(1.6, 1.4, 3.2), "sonido": "hipopotamo",
		# Con 2,6 s de pausa y abanicos de 4 el bot de siempre perdía.
		"velocidad": 2.2, "distancia_ideal": 6.0, "parte_hielo": true, "pausa": 3.2, "pausa_furioso": 1.9,
		"velocidad_carga": 11.0, "aviso_carga": 1.0, "carga_maxima": 1.8, "empuje_carga": 14.0,
		"prob_carga": 0.4, "prob_carga_furioso": 0.55, "cargas_furioso": 2,
		"aturde": 2.0, "aturde_furioso": 1.5,
		"distancia_estocada": 3.8, "alcance_estocada": 3.2, "aviso_estocada": 1.0,
		"distancia_pisoton": 4.5, "alcance_pisoton": 5.5,
		"piedra": "hielo", "aviso_tiro": 1.2, "abanico": 3,
		"ataques": ["carga", "estocada", "pisoton", "amenaza"],
	},
	# El dragón de Komodo (PLAN_NIVEL_7.md): mordida venenosa de cerca,
	# embestida corta, coletazo (el pisotón, en arco) y la nube de ceniza que
	# nubla la vista (el abanico).
	"komodo":
	{
		"vida": Reglas.VIDA_KOMODO, "tamano": Vector3(1.0, 0.9, 3.0), "sonido": "cocodrilo",
		"velocidad": 3.0, "distancia_ideal": 8.0, "pausa": 2.8, "pausa_furioso": 1.7,
		"velocidad_carga": 12.0, "aviso_carga": 0.6, "carga_maxima": 0.8, "empuje_carga": 13.0,
		"prob_carga": 0.45, "prob_carga_furioso": 0.6, "cargas_furioso": 2,
		"aturde": 0.0, "aturde_furioso": 0.0,
		"distancia_estocada": 3.4, "alcance_estocada": 2.8, "aviso_estocada": 0.8,
		"distancia_pisoton": 4.0, "alcance_pisoton": 4.0,
		"piedra": "ceniza", "aviso_tiro": 0.8, "abanico": 0, "veneno": 1,
		"ataques": ["carga", "estocada", "pisoton", "abanico", "amenaza"],
		"color_piedra": Color(0.3, 0.27, 0.25),
	},
	# El dragón del nivel 7 (reemplaza al Komodo): 12 m de largo, mordida de
	# cerca, coletazo al costado y atrás, llamarada y aletazo que ciega.
	"dragon":
	{
		"vida": Reglas.VIDA_DRAGON, "tamano": Vector3(3.4, 3.8, 11.0), "sonido": "leon",
		"velocidad": 3.0, "distancia_ideal": 13.0, "pausa": 2.6, "pausa_furioso": 1.7,
		"velocidad_carga": 9.0, "aviso_carga": 0.8, "carga_maxima": 0.8, "empuje_carga": 13.0,
		"prob_carga": 0.0, "prob_carga_furioso": 0.0, "cargas_furioso": 1,
		"aturde": 0.0, "aturde_furioso": 0.0,
		"distancia_estocada": 9.5, "alcance_estocada": 8.6, "aviso_estocada": 0.9, "alcance_mordida": 3.2,
		"distancia_pisoton": 9.5, "alcance_pisoton": 9.5,
		"piedra": "roca", "aviso_tiro": 1.0, "abanico": 0,
		"aviso_fuego": 1.1, "dura_fuego": 1.6, "alcance_fuego": 15.0, "abertura_fuego": 0.3, "giro_fuego": 0.35,
		"aviso_aletazo": 1.0, "radio_aletazo": 17.0, "ceguera": 1.0,
		"alto_vuelo": 5.5, "radio_aterrizaje": 5.0,
		"distancia_bot": 14.0,
		# Para darse vuelta no gira sobre su eje con las patas quietas: anda
		# despacio ("anda", m/s) y dobla en arco ("radio", m), moviendo las patas.
		"gira_en_arco": {"anda": 2.0, "radio": 3.2},
		"ataques": ["estocada", "pisoton", "fuego", "aletazo", "amenaza"],
	},
	# El jaguar (PLAN_NIVEL_8.md, el jefe final): zarpazo y mordida de cerca,
	# carrera en zigzag (cargas seguidas) y el salto: se agazapa y se tira
	# encima desde unos metros (el pisotón, con "salto": vuela de verdad y
	# pega al caer, así que correrse lo esquiva).
	"jaguar":
	{
		"vida": Reglas.VIDA_JAGUAR, "tamano": Vector3(0.8, 1.1, 2.2), "sonido": "pantera",
		# Con 2,2 s de pausa y tres cargas seguidas el bot de siempre perdía.
		"velocidad": 4.0, "distancia_ideal": 7.0, "pausa": 2.8, "pausa_furioso": 1.7, "salto": 6.5,
		"velocidad_carga": 13.5, "aviso_carga": 0.8, "carga_maxima": 1.3, "empuje_carga": 13.0,
		"prob_carga": 0.45, "prob_carga_furioso": 0.6, "cargas_furioso": 2,
		"aturde": 0.0, "aturde_furioso": 0.0,
		"distancia_estocada": 3.4, "alcance_estocada": 2.9, "aviso_estocada": 0.6,
		"distancia_pisoton": 7.0, "alcance_pisoton": 1.6,
		"piedra": "roca", "aviso_tiro": 1.0, "abanico": 0,
		"ataques": ["carga", "estocada", "pisoton", "amenaza"],
	},
}

const GIRO := 2.2
## Grados de la cámara al despertarse el dragón (ver despertar).
const ANGULO_CAMARA_DRAGON := 14.0
const GIRO_PARADO := 0.8
const ANDAR_PARA_GIRAR := 1.0
const ACELERACION := 2.4
const FRENADA := 3.5
const ACELERACION_CARGA := 15.0
const FRENADA_CARGA := 22.0
const RODEO := 1.2
const CAMBIA_LADO := 4.0
const RECUPERARSE := 0.6
const RECUPERARSE_CARGA := 1.3
const DISTANCIA_DORMIR := 30.0
const DURA_AMENAZA := 1.6
const PROBABILIDAD_AMENAZA := 0.15
const ABERTURA_ESTOCADA := 0.8
const PASO_ESTOCADA := 5.0
const EMPUJE_ESTOCADA := 11.0
const EMPUJE_PISOTON := 12.0
const AVISO_PISOTON := 0.9
const AGARRA_TRONCO := 0.5
const REVOLEA_TRONCO := 0.3
const ADELANTO_TRONCO := 0.8
## El abanico: hasta dónde caen las piedras y cuánto se abren (radianes).
const LARGO_ABANICO := 11.0
## El oso raspa el suelo: un raspón cada tanto (segundos) mientras avisa.
const RASPON := 0.45
const ABERTURA_ABANICO := 0.9

var especie := "rinoceronte"
var objetivo: Jugador
var centro_zona := Vector3.ZERO
var radio_zona := 20.0
var datos := {}

var _estado := Estado.DORMIDO
var _temporizador := 0.0
var _pausa := 2.0
var _furioso := false
var _agarro := false
var _despues_carga := false
var _cargas_seguidas := 0
var _piso := false
var _estocada_pego := false
var _lado := 1.0
var _cambiar_lado := CAMBIA_LADO
var _carga := Vector3.FORWARD
var _carga_pego := false
var _avance := 0.0
var _gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _modelo: ModeloJefe
var _azar := RandomNumberGenerator.new()
var _tamano := Vector3.ONE
var _abanico := false
var _raspones := 0
## Para el bot: aturdido después de chocar (en RECUPERANDO).
var aturdido := false
## Quiere pegar de cerca pero quedó lejos: se acerca antes de atacar (sin
## esto revoleaba el zarpazo al aire).
var _acercarse := false
var _acercamientos := 0
## Zarpazos que le quedan de la tanda (el oso pega dos seguidos).
var _golpes_restantes := 0
## Cuándo revolea la estocada y cuánto dura: una parte del aviso (con un
## tiempo fijo, en Difícil el aviso terminaba antes y la estocada no pegaba).
var _revolea_en := 0.55
var _dura_revoleo := 0.3
## El salto del jaguar: de dónde, a dónde y cuánto lleva (0 a 1).
var _salto_desde := Vector3.ZERO
var _salto_hasta := Vector3.ZERO
var _salto_t := 0.0
var _salto_pego := false
const DURA_SALTO := 0.45
## Si ya avisó que desde afuera de la zona no le hace nada.
var _aviso_afuera := false
## El dragón: su llamarada, si ya quemó al jugador en esta, y si ya bajó las
## alas en este aletazo.
var _fuego: FuegoDragon
## El vuelo del dragón (ver _seguir_vuelo): cuánto hace que empezó, si ya
## saltó, dónde va a caer (INF: todavía no se sabe) y el aro que lo marca. La
## caja de choque sube con él.
var _choque: CollisionShape3D
var _vuelo_t := 0.0
var _vuelo_salto := false
var _aterriza := Vector3.INF
var _marca_vuelo: Node3D
const VUELO_AGACHA := 0.55
const VUELO_SUBE := 0.75
## La bajada dura 1,3 s y frena al llegar (antes 0,5 s cayendo de golpe: se
## veía como un teletransporte). El aro aparece 0,6 s antes de bajar: el
## jugador sigue teniendo 1,9 s de aviso, y el vuelo entero dura lo mismo.
const VUELO_ARRIBA := 1.6
const VUELO_MARCA := 0.6
const VUELO_BAJA := 1.3
const VUELO_RAPIDEZ := 9.0
var _fuego_pego := false
var _aleteo := false


func _ready() -> void:
	super._ready()
	if datos.is_empty():
		datos = Dificultad.datos_jefe(JEFES[especie])
	vida = Dificultad.vida_jefe(datos["vida"])
	vida_max = vida
	_pausa = 1.5
	_azar.seed = 37
	var escala: float = datos.get("escala", 1.0)
	if escala != 1.0:
		datos = datos.duplicate()
		for clave: String in ["distancia_estocada", "alcance_estocada", "distancia_pisoton", "alcance_pisoton"]:
			datos[clave] = float(datos[clave]) * escala
	_tamano = datos["tamano"] * escala
	_choque = Fabrica.colision_caja(_tamano, Vector3.UP * _tamano.y * 0.5)
	add_child(_choque)
	_modelo = ModeloJefe.new()
	_modelo.escala = escala
	add_child(_modelo)
	_modelo.armar_jefe(especie, _malla_piedra())
	_modelo.pisa.connect(_al_pisar)
	if especie == "dragon":
		_fuego = FuegoDragon.new()
		_fuego.alcance = datos["alcance_fuego"]
		get_parent().add_child.call_deferred(_fuego)


func centro() -> Vector3:
	return global_position + Vector3.UP * _tamano.y * 0.6


func radio() -> float:
	return maxf(_tamano.x, _tamano.z) * 0.4


func furioso() -> bool:
	return _furioso


func estado() -> Estado:
	return _estado


func despertar() -> void:
	if _estado != Estado.DORMIDO or not esta_vivo():
		return
	_estado = Estado.ANDANDO
	_pausa = 1.5
	Sonido.efecto(datos["sonido"], -2.0, 0.9)
	# El dragón es tan alto que con la cámara de siempre (30° desde arriba) la
	# cabeza y el fuego quedaban fuera de la pantalla: la baja (después el
	# jugador la mueve como quiera).
	var camara := get_viewport().get_camera_3d() if is_inside_tree() else null
	if especie == "dragon" and camara is CamaraSeguimiento:
		(camara as CamaraSeguimiento).angulo_grados = minf((camara as CamaraSeguimiento).angulo_grados, ANGULO_CAMARA_DRAGON)
	desperto.emit()
	# El dragón se despierta rugiendo.
	if especie == "dragon":
		_amenazar(false)


func recibir_danio(cantidad: int, _desde: Vector3) -> void:
	if not esta_vivo():
		return
	# Desde afuera de su zona no le hace nada: si no, se lo podía tirotear
	# desde el sendero sin que pudiera atacar nunca.
	if objetivo and _plano(objetivo.global_position - centro_zona).length() > radio_zona + 1.5:
		if not _aviso_afuera:
			_aviso_afuera = true
			objetivo.aviso.emit("Desde afuera no le hacés nada: entrá a su zona")
		Efectos.polvo(get_parent(), centro(), 0.4)
		return
	# Aturdido después de chocar: los golpes pegan doble (es el momento).
	if aturdido:
		cantidad *= 2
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
		Sonido.efecto(datos["sonido"], 0.0, 0.8)
		Efectos.polvo(get_parent(), global_position, 1.6)
		if especie == "dragon" and _estado in [Estado.ANDANDO, Estado.RECUPERANDO]:
			_amenazar(false)


func empujar(_direccion: Vector3, _metros: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if _estado == Estado.MUERTO or objetivo == null:
		return
	_seguir_veneno(delta)
	_temporizador -= delta
	var al_jugador := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var distancia := al_jugador.length()
	var hacia := al_jugador.normalized() if distancia > 0.01 else -global_basis.z
	var rumbo := hacia
	var rapidez := 0.0
	var velocidad: float = datos["velocidad"]
	if especie == "dragon":
		_modelo.mirar_a = objetivo.global_position + Vector3.UP
		_modelo.acecha = _estado == Estado.ANDANDO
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
			var ideal: float = float(datos["distancia_estocada"]) - 1.0 if _acercarse else float(datos["distancia_ideal"])
			if distancia > ideal + 2.0:
				rapidez = velocidad
			elif distancia < ideal - 4.0 and distancia > 3.0:
				rapidez = -velocidad * 0.6
			else:
				rumbo = hacia.rotated(Vector3.UP, RODEO * _lado)
				rapidez = velocidad * 0.7
			if _pausa <= 0.0:
				_elegir_ataque(distancia)
		Estado.PREPARANDO_TRONCO:
			_preparar_tiro()
		Estado.AMENAZA:
			if not _piso and DURA_AMENAZA - _temporizador >= ModeloJefe.PISA_AMENAZA:
				_piso = true
				_pisar_fuerte()
			if _temporizador <= 0.0:
				if _despues_carga:
					_despues_carga = false
					_empezar(Estado.AGAZAPADO, datos["aviso_carga"], ModeloJefe.Pose.CARGA)
				else:
					_recuperarse(0.2)
		Estado.ESTOCADA:
			var revolea: float = _aviso_estocada - _temporizador - _revolea_en
			rumbo = -global_basis.z
			if revolea >= 0.0 and revolea < _dura_revoleo:
				rapidez = PASO_ESTOCADA
				if not _estocada_pego and _alcanza(al_jugador):
					_estocada_pego = true
					objetivo.recibir_danio(1, global_position, EMPUJE_ESTOCADA)
					Sonido.efecto("golpe", -2.0, 0.7)
					if datos.has("veneno"):
						_envenenar()
			if _temporizador <= 0.0:
				if _golpes_restantes > 0:
					_golpes_restantes -= 1
					_estocar(float(datos["aviso_estocada"]) * 0.6)
				else:
					_recuperarse(RECUPERARSE + 0.2)
		Estado.PREPARANDO_PISOTON:
			# El jaguar, agazapado, sigue apuntando al jugador hasta soltarse.
			rumbo = hacia if datos.has("salto") else -global_basis.z
			if _temporizador <= 0.0:
				if datos.has("salto"):
					_saltar()
				else:
					_pisar()
		Estado.SALTANDO:
			_seguir_salto(delta)
			rapidez = 0.0
			rumbo = -global_basis.z
		Estado.VOLANDO:
			_seguir_vuelo(delta)
		# El dragón toma aire mirando al jugador y después tira el fuego.
		Estado.PREPARANDO_CHORRO:
			rumbo = hacia
			_apuntar_fuego()
			if _temporizador <= 0.0:
				_estado = Estado.CHORRO
				_temporizador = datos["dura_fuego"]
				_fuego_pego = false
				_fuego.encender()
				Sonido.efecto("chorro", 2.0, 0.55)
				Sonido.efecto(datos["sonido"], 0.0, 0.7)
		Estado.CHORRO:
			rumbo = hacia
			_quemar()
			if _temporizador <= 0.0:
				_fuego.apagar()
				_recuperarse(RECUPERARSE + 0.4)
		Estado.ALETAZO:
			rumbo = -global_basis.z
			if not _aleteo and float(datos["aviso_aletazo"]) + 0.6 - _temporizador >= _modelo.sube_alas + 0.12:
				_aleteo = true
				_soplar()
			if _temporizador <= 0.0:
				_recuperarse(RECUPERARSE + 0.2)
		Estado.AGAZAPADO:
			if _temporizador <= 0.0:
				_estado = Estado.CARGANDO
				Sonido.efecto(datos["sonido"], -1.0, 1.0)
				_temporizador = datos["carga_maxima"]
				_carga = -global_basis.z
				_carga_pego = false
			else:
				# Mientras escarba, apunta al jugador.
				rumbo = hacia
		Estado.CARGANDO:
			rumbo = _carga
			rapidez = datos["velocidad_carga"]
			if not _carga_pego and _topa(al_jugador):
				_carga_pego = true
				objetivo.recibir_danio(1, global_position, datos["empuje_carga"])
			if _temporizador <= 0.0 or _al_borde(_carga):
				_terminar_carga(false)
				rapidez = 0.0
		Estado.RECUPERANDO:
			rumbo = -global_basis.z
			if _temporizador <= 0.0:
				aturdido = false
				_estado = Estado.ANDANDO
				_pausa = datos["pausa_furioso"] if _furioso else datos["pausa"]
				_modelo.pose = ModeloJefe.Pose.NORMAL
	if _estado != Estado.SALTANDO and _estado != Estado.VOLANDO:
		_moverse(rumbo, rapidez, delta)
	if especie == "dragon":
		_no_aplastar_al_jugador()
	# La carga que da contra una roca o un árbol lo deja aturdido.
	if _estado == Estado.CARGANDO and is_on_wall() and absf(_avance) > 4.0:
		_terminar_carga(true)


## El veneno (la mordida del Komodo): un corazón más cada 4 s, "veneno"
## veces, salvo que el jugador agarre un corazón (se cura).
var _veneno := 0
var _espera_veneno := 0.0
var _corazones_veneno := 0


func _envenenar() -> void:
	_veneno = int(datos["veneno"])
	_espera_veneno = 4.0
	_corazones_veneno = objetivo.corazones
	objetivo.aviso.emit("¡Veneno! Agarrá un corazón para curarte")


func _seguir_veneno(delta: float) -> void:
	if _veneno <= 0 or not objetivo.vivo:
		return
	# Se curó: agarró un corazón.
	if objetivo.corazones > _corazones_veneno:
		_veneno = 0
		return
	_espera_veneno -= delta
	if _espera_veneno <= 0.0:
		_veneno -= 1
		_espera_veneno = 4.0
		objetivo._invulnerable = 0.0
		objetivo.recibir_danio(1, objetivo.global_position)
		_corazones_veneno = objetivo.corazones
		Efectos.impacto(get_parent(), objetivo.global_position + Vector3.UP, Color(0.4, 0.8, 0.2), 12)


func _terminar_carga(choco: bool) -> void:
	var aturde: float = datos.get("aturde_furioso" if _furioso else "aturde", 0.0)
	if choco and aturde > 0.0:
		_avance = 0.0
		aturdido = true
		_cargas_seguidas = 0
		Sonido.efecto("golpe_suelo", 2.0, 0.6)
		Efectos.polvo(get_parent(), global_position - global_basis.z * _tamano.z * 0.5, 1.5)
		Efectos.sacudir(objetivo, 0.2, 0.3)
		_recuperarse(aturde)
		_modelo.pose = ModeloJefe.Pose.AGARRAR
		return
	# Fase 2: vuelve a cargar enseguida (sin amenazar), hasta "cargas_furioso".
	_cargas_seguidas += 1
	if _furioso and _cargas_seguidas < int(datos.get("cargas_furioso", 1)):
		_empezar(Estado.AGAZAPADO, datos["aviso_carga"] * 1.2, ModeloJefe.Pose.CARGA)
		return
	_cargas_seguidas = 0
	_recuperarse(RECUPERARSE_CARGA)


## Anda siempre para donde mira, girando en arco (ver Elefante._moverse).
func _moverse(rumbo: Vector3, rapidez: float, delta: float) -> void:
	var embiste := _estado in [Estado.CARGANDO, Estado.ESTOCADA]
	var falta := wrapf(Fabrica.angulo_hacia(rumbo) - rotation.y, -PI, PI)
	var quiere := rapidez
	var velocidad: float = datos["velocidad"]
	if not embiste and rapidez > 0.0 and absf(falta) > 0.4:
		quiere = maxf(rapidez * 0.55, ANDAR_PARA_GIRAR)
	var arco: Dictionary = datos.get("gira_en_arco", {})
	if not arco.is_empty() and not embiste and _estado != Estado.AGAZAPADO and absf(falta) > 0.25:
		quiere = maxf(quiere, float(arco["anda"]))
	if _estado == Estado.ESTOCADA:
		_avance = quiere
	elif embiste:
		_avance = move_toward(_avance, quiere, ACELERACION_CARGA * delta)
	else:
		var frena := absf(quiere) < absf(_avance) or quiere * _avance < 0.0
		var cuanto := ACELERACION
		if _avance > velocidad + 0.5:
			cuanto = FRENADA_CARGA
		elif frena:
			cuanto = FRENADA
		_avance = move_toward(_avance, quiere, cuanto * delta)
	var giro_max := GIRO * 0.25
	var patas_atras := _tamano.z * 0.35
	if not embiste:
		var anda := clampf(absf(_avance) / ANDAR_PARA_GIRAR, 0.0, 1.0)
		giro_max = absf(_avance) / (_tamano.z * 0.7) + GIRO_PARADO * (1.0 - anda)
		if not arco.is_empty():
			giro_max = absf(_avance) / float(arco["radio"])
	if _estado == Estado.AGAZAPADO:
		giro_max = GIRO
	# Echando fuego gira despacio: corriendo de costado se le escapa.
	if _estado in [Estado.CHORRO, Estado.PREPARANDO_CHORRO]:
		giro_max = minf(giro_max, float(datos["giro_fuego"]))
	var giro := clampf(falta, -giro_max * delta, giro_max * delta)
	var antes := -global_basis.z
	rotation.y += giro
	var adelante := -global_basis.z
	var mover := adelante * _avance + (adelante - antes) * patas_atras / delta
	velocity.x = mover.x
	velocity.z = mover.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravedad * delta
	move_and_slide()
	_quedarse_en_su_zona()
	_modelo.mover(_avance)


func _al_pisar(donde: Vector3) -> void:
	if objetivo == null or _estado == Estado.DORMIDO:
		return
	var lejos := _plano(objetivo.global_position - global_position).length()
	var fuerte := clampf(absf(_avance) / float(datos["velocidad_carga"]), 0.0, 1.0)
	if lejos < 24.0:
		Sonido.efecto("golpe_suelo", -14.0 - lejos * 0.4 + fuerte * 8.0, 0.6 + _azar.randf() * 0.08)
	Efectos.polvo(get_parent(), Vector3(donde.x, global_position.y + 0.05, donde.z), 0.25 + fuerte * 0.5)
	if lejos < 6.0 + fuerte * 6.0:
		Efectos.sacudir(objetivo, 0.03 + fuerte * 0.1, 0.12)


func _elegir_ataque(distancia: float) -> void:
	if especie == "dragon":
		_elegir_ataque_dragon(distancia)
		return
	var ataques: Array = datos["ataques"]
	var tirada := _azar.randf()
	var carga: float = datos["prob_carga_furioso"] if _furioso else datos["prob_carga"]
	# El salto del jaguar: de a ratos y desde unos metros (no pegado).
	var salta := datos.has("salto")
	if "pisoton" in ataques and distancia < float(datos["distancia_pisoton"]) and tirada < (0.3 if salta else 0.5) and (not salta or distancia > 3.5):
		_empezar(Estado.PREPARANDO_PISOTON, AVISO_PISOTON, ModeloJefe.Pose.PISOTON)
	elif "estocada" in ataques and distancia < float(datos["distancia_estocada"]):
		_estocar()
	elif "carga" in ataques and distancia > 6.0 and tirada < carga:
		_amenazar(true)
	elif "amenaza" in ataques and tirada > 1.0 - PROBABILIDAD_AMENAZA:
		_amenazar(false)
	elif "abanico" in ataques and _quiere_abanico(distancia) and (_azar.randf() < 0.5 or not "tiro" in ataques):
		_agarrar(true)
	elif "tiro" in ataques:
		_agarrar(false)
	elif "carga" in ataques and distancia > 6.0:
		_amenazar(true)
	elif distancia < float(datos["distancia_estocada"]) + 1.5 or _acercamientos >= 3:
		# Cerca pero sin llegar (algo en el medio): la estocada da un paso
		# adelante. Si ya probó acercarse tres veces, ataca igual: si no, con el
		# jugador atrás de un tronco quedaba esperando para siempre.
		_estocar()
	else:
		# Lejos para pegar y sin ganas de cargar: se acerca y vuelve a elegir.
		_acercamientos += 1
		_acercarse = true
		_pausa = 0.5
		return
	_acercarse = false
	_acercamientos = 0


## El abanico, si tiene límites ("prob_abanico", el oso): de a ratos y a
## media distancia. Sin ellos, siempre (y sin tirar el dado: los otros jefes
## eligen igual que antes).
func _quiere_abanico(distancia: float) -> bool:
	if not datos.has("prob_abanico"):
		return true
	if distancia < float(datos["abanico_desde"]) or distancia > float(datos["abanico_hasta"]):
		return false
	return _azar.randf() < float(datos["prob_abanico"])


## El dragón elige según dónde está el jugador: adelante y cerca muerde; al
## costado o atrás, coletazo; más lejos, fuego o aletazo (y a veces ruge).
## Lejos del alcance del fuego, se acerca.
var _ultimo_ataque := ""


func _elegir_ataque_dragon(distancia: float) -> void:
	var al_jugador := _plano(objetivo.global_position - global_position)
	var angulo := (-global_basis.z).angle_to(al_jugador)
	var tirada := _azar.randf()
	var ataque := ""
	if distancia < float(datos["distancia_pisoton"]) and angulo > 1.1:
		ataque = "coletazo"
	elif distancia < float(datos["distancia_estocada"]) and angulo < 0.6:
		ataque = "mordida"
	elif distancia < float(datos["radio_aletazo"]) - 2.0 and tirada < 0.3 and _ultimo_ataque != "aletazo":
		ataque = "aletazo"
	elif distancia > 9.0 and tirada < 0.55 and _ultimo_ataque != "vuelo":
		ataque = "vuelo"
	elif tirada > 0.88 and _ultimo_ataque != "amenaza":
		ataque = "amenaza"
	elif distancia < float(datos["alcance_fuego"]) + 3.0 and angulo < 0.9:
		ataque = "fuego"
	elif tirada > 1.0 - PROBABILIDAD_AMENAZA:
		ataque = "amenaza"
	if ataque == "":
		_acercamientos += 1
		_acercarse = distancia > float(datos["alcance_fuego"])
		_pausa = 0.5
		return
	_acercarse = false
	_acercamientos = 0
	_ultimo_ataque = ataque
	match ataque:
		"coletazo":
			_empezar(Estado.PREPARANDO_PISOTON, AVISO_PISOTON, ModeloJefe.Pose.PISOTON)
			Sonido.efecto(datos["sonido"], -4.0, 0.8)
		"mordida":
			_estocar()
		"aletazo":
			_aletear()
		"vuelo":
			_despegar()
		"fuego":
			_tomar_aire()
		"amenaza":
			_amenazar(false)


## El vuelo: agachado, el salto con un golpe de alas, arriba planeando hacia
## el jugador y, al final, la caída donde marca el aro.
func _despegar() -> void:
	_vuelo_t = 0.0
	_vuelo_salto = false
	_aterriza = Vector3.INF
	_empezar(Estado.VOLANDO, VUELO_AGACHA + VUELO_SUBE + VUELO_ARRIBA + VUELO_BAJA, ModeloJefe.Pose.VUELO)
	Sonido.efecto(datos["sonido"], -2.0, 0.6)


## Dónde va a caer, si ya lo marcó (si no, INF). Lo usa el bot para correrse.
func aterriza_en() -> Vector3:
	return _aterriza if _estado == Estado.VOLANDO else Vector3.INF


func _seguir_vuelo(delta: float) -> void:
	_vuelo_t += delta
	var alto: float = datos["alto_vuelo"]
	var t := _vuelo_t
	var altura := 0.0
	var al_jugador := _plano(objetivo.global_position - global_position)
	if t < VUELO_AGACHA:
		altura = 0.0
	elif t < VUELO_AGACHA + VUELO_SUBE:
		if not _vuelo_salto:
			_vuelo_salto = true
			Sonido.efecto("golpe_suelo", 1.0, 0.6)
			Sonido.efecto("chorro", -3.0, 0.35)
			Efectos.soplido(get_parent(), global_position, 5.0)
		var s := (t - VUELO_AGACHA) / VUELO_SUBE
		altura = alto * (1.0 - (1.0 - s) * (1.0 - s))
	elif t < VUELO_AGACHA + VUELO_SUBE + VUELO_ARRIBA:
		var s := t - VUELO_AGACHA - VUELO_SUBE
		altura = alto + 0.35 * sin(s * 7.5)
		if VUELO_ARRIBA - s <= VUELO_MARCA and _aterriza == Vector3.INF:
			_aterriza = _dentro_de_la_zona(objetivo.global_position)
			_marcar_aterrizaje(_aterriza)
			Sonido.efecto(datos["sonido"], 0.0, 0.75)
		# Planea hacia el jugador (después, hacia el aro), mirándolo.
		var destino := _aterriza if _aterriza != Vector3.INF else _dentro_de_la_zona(objetivo.global_position)
		global_position += _plano(destino - global_position).limit_length(VUELO_RAPIDEZ * delta)
		if al_jugador.length() > 0.5:
			rotation.y = lerp_angle(rotation.y, Fabrica.angulo_hacia(al_jugador), 1.0 - exp(-delta * 3.0))
	elif t < VUELO_AGACHA + VUELO_SUBE + VUELO_ARRIBA + VUELO_BAJA:
		var s := (t - VUELO_AGACHA - VUELO_SUBE - VUELO_ARRIBA) / VUELO_BAJA
		# Baja despacio al principio y al final (frena con las alas).
		altura = alto * (1.0 - smoothstep(0.0, 1.0, s))
		# Lo que falte hasta el aro, parejo en lo que queda de bajada.
		var queda := VUELO_AGACHA + VUELO_SUBE + VUELO_ARRIBA + VUELO_BAJA - t
		var falta := _plano(_aterriza - global_position)
		global_position += falta.limit_length(falta.length() * delta / maxf(queda, delta))
	else:
		_aterrizar()
		return
	# Sigue el piso de abajo (la caja de choque va arriba, con el cuerpo).
	var rayo := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 4.0, global_position + Vector3.DOWN * 6.0, Reglas.CAPA_MUNDO, [get_rid()])
	var piso := get_world_3d().direct_space_state.intersect_ray(rayo)
	if piso:
		global_position.y = piso.position.y
	_poner_altura(altura)
	# Que la cámara del juego no lo pierda por arriba (con las alas, que al
	# batir y con la nariz arriba suben unos 3 m más que quieto).
	var camara := get_viewport().get_camera_3d() as CamaraSeguimiento
	if camara:
		camara.encuadrar(global_position + Vector3.UP * (altura + _modelo._alto + 3.0))


func _poner_altura(altura: float) -> void:
	_modelo.altura_vuelo = altura
	_choque.position.y = _tamano.y * 0.5 + altura


func _marcar_aterrizaje(lugar: Vector3) -> void:
	_marca_vuelo = Node3D.new()
	get_parent().add_child(_marca_vuelo)
	# Sobre el piso de ese lugar (el centro de la zona está a 0 y el piso del
	# cráter, unos 7 m más arriba: el aro quedaba bajo tierra).
	_marca_vuelo.global_position = _piso_en(lugar) + Vector3.UP * 0.08
	var radio_aro: float = datos["radio_aterrizaje"]
	var aro := TorusMesh.new()
	aro.inner_radius = radio_aro - 0.25
	aro.outer_radius = radio_aro
	aro.rings = 48
	aro.ring_segments = 6
	var rojo := StandardMaterial3D.new()
	rojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rojo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo.albedo_color = Color(1.0, 0.3, 0.1, 0.85)
	var malla := MeshInstance3D.new()
	malla.mesh = aro
	malla.material_override = rojo
	malla.scale = Vector3(1.0, 0.15, 1.0)
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marca_vuelo.add_child(malla)
	# Late, cada vez más rápido.
	var late := malla.create_tween().set_loops(8)
	late.tween_property(rojo, "albedo_color:a", 0.35, 0.09)
	late.tween_property(rojo, "albedo_color:a", 0.9, 0.09)


## Si la caja de choque del dragón queda encima del jugador (al aterrizar
## sobre él, o porque se le metió abajo), la física lo sacaba por abajo: quedaba
## bajo el piso y caía. Antes de que pase, lo corre de costado hasta afuera de
## la caja, parado en el piso.
const RADIO_JUGADOR := 0.6


func _no_aplastar_al_jugador() -> void:
	if not objetivo.vivo or objetivo.trepando != null:
		return
	var local := global_basis.inverse() * (objetivo.global_position - global_position)
	var medio := Vector2(_tamano.x * 0.5 + RADIO_JUGADOR, _tamano.z * 0.5 + RADIO_JUGADOR)
	var abajo := _choque.position.y - _tamano.y * 0.5
	if absf(local.x) >= medio.x or absf(local.z) >= medio.y or abajo > 1.9 or abajo + _tamano.y < 0.0:
		return
	# Por el lado más cercano: casi siempre de costado (la caja es larga).
	var salida := local
	if medio.x - absf(local.x) <= medio.y - absf(local.z):
		salida.x = signf(local.x if local.x != 0.0 else 1.0) * (medio.x + 0.1)
	else:
		salida.z = signf(local.z if local.z != 0.0 else 1.0) * (medio.y + 0.1)
	var lugar := global_position + global_basis * salida
	var rayo := PhysicsRayQueryParameters3D.create(lugar + Vector3.UP * 4.0, lugar + Vector3.DOWN * 6.0, Reglas.CAPA_MUNDO)
	var piso := get_world_3d().direct_space_state.intersect_ray(rayo)
	lugar.y = (piso.position as Vector3).y + 0.05 if piso else objetivo.global_position.y
	objetivo.global_position = lugar
	objetivo.velocity.y = maxf(objetivo.velocity.y, 0.0)


## El piso (de la capa del mundo) debajo de un lugar, sea cual sea su altura.
func _piso_en(lugar: Vector3) -> Vector3:
	var rayo := PhysicsRayQueryParameters3D.create(lugar + Vector3.UP * 60.0, lugar + Vector3.DOWN * 60.0, Reglas.CAPA_MUNDO, [get_rid()])
	var piso := get_world_3d().direct_space_state.intersect_ray(rayo)
	return piso.position if piso else lugar


func _sacar_marca_vuelo() -> void:
	if is_instance_valid(_marca_vuelo):
		_marca_vuelo.queue_free()
	_marca_vuelo = null


## Cae con todo el peso: polvareda, la cámara tiembla y pega al que quedó
## adentro del aro. Después ruge.
func _aterrizar() -> void:
	_poner_altura(0.0)
	_sacar_marca_vuelo()
	velocity = Vector3.ZERO
	Sonido.efecto("golpe_suelo", 4.0, 0.5)
	Efectos.soplido(get_parent(), global_position, 6.0)
	Efectos.polvo(get_parent(), global_position, 2.2)
	if objetivo.vivo:
		var lejos := _plano(objetivo.global_position - global_position).length()
		if lejos < 25.0:
			Efectos.sacudir(objetivo, 0.45, 0.5)
		if lejos < float(datos["radio_aterrizaje"]) and not objetivo.fuera_de_alcance(global_position.y):
			objetivo.recibir_danio(1, global_position, EMPUJE_PISOTON)
	_aterriza = Vector3.INF
	_amenazar(false)


func _tomar_aire() -> void:
	_modelo.sube_alas = float(datos["aviso_fuego"])
	_empezar(Estado.PREPARANDO_CHORRO, datos["aviso_fuego"], ModeloJefe.Pose.FUEGO)
	Sonido.efecto(datos["sonido"], -3.0, 0.65)


## La llamarada: sale de la punta del hocico hacia adelante y abajo, hasta el
## piso a la distancia del jugador (sin pasar el alcance). Quema una vez por
## llamarada si el jugador queda en el chorro.
## Pone el chorro en la punta del hocico, apuntando al piso adelante (cerca
## del jugador). Se llama también mientras toma aire, con el fuego apagado:
## si no, al prenderse el chorro salía de donde había quedado el anterior y
## dejaba un reguero de llamas desde ahí hasta la boca.
func _apuntar_fuego() -> Vector3:
	var boca := _modelo.punta_de_la_trompa()
	var adelante := -global_basis.z
	var lejos := clampf(_plano(objetivo.global_position - boca).dot(adelante), 5.0, float(datos["alcance_fuego"]))
	var piso := global_position + _plano(boca - global_position) + adelante * lejos + Vector3.UP * 0.6
	var direccion := (piso - boca).normalized()
	_fuego.apuntar(boca, direccion)
	return direccion


func _quemar() -> void:
	var boca := _modelo.punta_de_la_trompa()
	var direccion := _apuntar_fuego()
	if _fuego_pego or not objetivo.vivo or objetivo.fuera_de_alcance(global_position.y):
		return
	var al_jugador := objetivo.global_position + Vector3.UP * 0.9 - boca
	if al_jugador.length() < float(datos["alcance_fuego"]) + 1.0 and direccion.angle_to(al_jugador) < float(datos["abertura_fuego"]):
		_fuego_pego = true
		objetivo.recibir_danio(1, global_position, 6.0)
		Efectos.impacto(get_parent(), objetivo.global_position + Vector3.UP, Color(1.0, 0.5, 0.1), 20)


func _aletear() -> void:
	_aleteo = false
	_modelo.sube_alas = float(datos["aviso_aletazo"]) * 0.7
	_empezar(Estado.ALETAZO, float(datos["aviso_aletazo"]) + 0.6, ModeloJefe.Pose.ALETAZO)
	Sonido.efecto(datos["sonido"], -2.0, 0.75)


## El golpe de las alas: una polvareda grande alrededor y hacia adelante. Si
## el jugador está cerca, queda sin ver un momento.
func _soplar() -> void:
	var adelante := -global_basis.z
	Sonido.efecto("golpe_suelo", 3.0, 0.5)
	Sonido.efecto("chorro", -2.0, 0.4)
	Efectos.soplido(get_parent(), global_position + adelante * 1.5, 4.5)
	Efectos.soplido(get_parent(), global_position + adelante * 4.0, 2.5, Color(0.38, 0.33, 0.28, 0.5))
	if objetivo.vivo:
		var lejos := _plano(objetivo.global_position - global_position).length()
		if lejos < 22.0:
			Efectos.sacudir(objetivo, 0.25, 0.4)
		if lejos < float(datos["radio_aletazo"]):
			objetivo.nublar(float(datos["ceguera"]), Color(0.42, 0.36, 0.3))
			Efectos.soplido(get_parent(), objetivo.global_position, 1.5, Color(0.38, 0.33, 0.28, 0.6))


func _amenazar(y_cargar: bool) -> void:
	_despues_carga = y_cargar
	_piso = false
	_empezar(Estado.AMENAZA, DURA_AMENAZA, ModeloJefe.Pose.AMENAZA)
	Sonido.efecto(datos["sonido"], 0.0, 1.0 if y_cargar else 1.1)


func _pisar_fuerte() -> void:
	var pata := global_position - global_basis.z * _tamano.z * 0.4
	Sonido.efecto("golpe_suelo", -1.0, 0.8)
	Efectos.polvo(get_parent(), pata, 1.0)
	if objetivo.vivo and _plano(objetivo.global_position - global_position).length() < 12.0:
		Efectos.sacudir(objetivo, 0.2, 0.3)


var _aviso_estocada := 1.0


func _estocar(aviso := -1.0) -> void:
	if aviso < 0.0:
		aviso = float(datos["aviso_estocada"])
		_golpes_restantes = int(datos.get("golpes_estocada", 1)) - 1
	_aviso_estocada = aviso
	_revolea_en = minf(ModeloJefe.REVOLEA_ESTOCADA, aviso * 0.55)
	_dura_revoleo = minf(ModeloJefe.DURA_REVOLEO, aviso - _revolea_en)
	_modelo.revolea_en = _revolea_en
	_modelo.dura_revoleo = _dura_revoleo
	_estocada_pego = false
	_empezar(Estado.ESTOCADA, aviso, ModeloJefe.Pose.ESTOCADA)
	Sonido.efecto(datos["sonido"], -4.0, 1.15)


func _alcanza(al_jugador: Vector3) -> bool:
	if not objetivo.vivo or objetivo.fuera_de_alcance(global_position.y):
		return false
	# El dragón muerde con la punta del hocico (12 m de largo: desde el centro
	# también "alcanzaba" al que estaba al lado de los hombros).
	if datos.has("alcance_mordida"):
		return _plano(objetivo.global_position - _modelo.punta_de_la_trompa()).length() < float(datos["alcance_mordida"])
	var adelante := -global_basis.z
	return al_jugador.length() < float(datos["alcance_estocada"]) and adelante.angle_to(al_jugador) < ABERTURA_ESTOCADA


func _empezar(estado_nuevo: Estado, aviso: float, pose: ModeloJefe.Pose) -> void:
	_estado = estado_nuevo
	_temporizador = aviso
	_modelo.pose = pose


func _recuperarse(segundos: float) -> void:
	if _fuego:
		_fuego.apagar()
	_estado = Estado.RECUPERANDO
	_temporizador = segundos
	_modelo.pose = ModeloJefe.Pose.NORMAL


## Baja la cabeza al piso: con "abanico", la clava y tira piedras en abanico;
## si no, agarra una y la revolea.
func _agarrar(abanico: bool) -> void:
	_agarro = false
	_abanico = abanico
	var pose := ModeloJefe.Pose.TIRO if abanico else ModeloJefe.Pose.AGARRAR
	if abanico and datos.has("raspa"):
		pose = ModeloJefe.Pose.RASPAR
		_raspones = 0
	_empezar(Estado.PREPARANDO_TRONCO, datos["aviso_tiro"], pose)
	Sonido.efecto("golpe_suelo", -10.0, 0.6)


func _preparar_tiro() -> void:
	var aviso: float = datos["aviso_tiro"]
	var pasado := aviso - _temporizador
	if not _abanico and not _agarro and pasado >= AGARRA_TRONCO:
		_agarro = true
		_modelo.mostrar_tronco(true)
		_modelo.pose = ModeloJefe.Pose.TRONCO
	# El oso raspa: un poco de polvo en la pata de adelante en cada raspón.
	if _modelo.pose == ModeloJefe.Pose.RASPAR and pasado >= RASPON * (_raspones + 0.5):
		_raspones += 1
		Efectos.polvo(get_parent(), _pata_que_raspa(), 0.5)
		Sonido.efecto("golpe_suelo", -14.0, 1.3)
	if _temporizador <= REVOLEA_TRONCO:
		_modelo.pose = ModeloJefe.Pose.TIRAR
	if _temporizador <= 0.0:
		if _abanico:
			_tirar_abanico()
		else:
			_tirar(objetivo.global_position + objetivo.velocity * Vector3(1, 0, 1) * ADELANTO_TRONCO, _modelo.tronco_en_la_trompa())
			_modelo.mostrar_tronco(false)
		Sonido.efecto(datos["sonido"], -6.0, 1.2)
		_recuperarse(RECUPERARSE)


func _tirar_abanico() -> void:
	var hacia := _plano(objetivo.global_position - global_position)
	if datos.has("raspa"):
		_tirar_tierra(hacia)
		return
	# La ceniza (el Komodo): una nube hacia el jugador que nubla la vista.
	if datos.get("piedra", "") == "ceniza":
		Efectos.polvareda(get_parent(), _modelo.punta_de_la_trompa(), hacia.normalized() * 8.0, 2.5)
		if hacia.length() < 12.0 and (-global_basis.z).angle_to(hacia) < 0.8:
			objetivo.nublar(1.0, Color(0.35, 0.33, 0.32))
		return
	var base := Fabrica.angulo_hacia(hacia)
	var cuantas: int = datos.get("abanico", 5) + (2 if _furioso else 0)
	var boca := _modelo.punta_de_la_trompa()
	Efectos.polvo(get_parent(), boca, 1.4)
	for i in cuantas:
		var angulo := base + lerpf(-ABERTURA_ABANICO, ABERTURA_ABANICO, float(i) / maxf(cuantas - 1, 1))
		var lejos := minf(hacia.length() + _azar.randf_range(-1.5, 2.0), LARGO_ABANICO)
		var destino := global_position + Vector3(sin(angulo), 0.0, cos(angulo)) * maxf(lejos, 4.0)
		_tirar(destino, Transform3D(Basis(), boca))


## El zarpazo del oso: una nube de tierra hacia el jugador y "abanico" piedras
## chicas a su distancia, una en su lugar y las otras a los costados, cada
## "paso_abanico" m. Ninguna va adelantada: correrse de costado la esquiva.
func _tirar_tierra(hacia: Vector3) -> void:
	var pata := _pata_que_raspa()
	Efectos.tierra(get_parent(), pata, hacia, datos["color_piedra"])
	var cuantas: int = int(datos["abanico"]) + (2 if _furioso else 0)
	var lejos := clampf(hacia.length(), 4.0, LARGO_ABANICO)
	var base := Fabrica.angulo_hacia(hacia)
	var paso: float = float(datos["paso_abanico"]) / lejos
	for i in cuantas:
		var angulo := base + paso * (i - (cuantas - 1) * 0.5)
		# (angulo_hacia da el giro para mirar hacia ahí: la dirección es -Z girado.)
		var destino := global_position + Vector3(-sin(angulo), 0.0, -cos(angulo)) * lejos
		_tirar(destino, Transform3D(Basis(), pata + Vector3.UP * 0.3), float(datos["alcance_piedra"]), float(datos["vuelo_piedra"]))


## Dónde raspa: la pata de adelante, al ras del piso.
func _pata_que_raspa() -> Vector3:
	return to_global(Vector3(_tamano.x * 0.25, 0.15, -_tamano.z * 0.45))


func _tirar(destino: Vector3, desde: Transform3D, alcance := ProyectilElefante.ALCANCE_CAIDA, vuelo := ProyectilElefante.VUELO_TRONCO) -> void:
	destino = _dentro_de_la_zona(destino)
	destino.y = objetivo.global_position.y
	var tiro := ProyectilElefante.new()
	tiro.tipo = ProyectilElefante.Tipo.TRONCO
	tiro.malla_propia = _malla_piedra()
	tiro.objetivo = objetivo
	tiro.destino = destino
	tiro.alcance = alcance
	tiro.vuelo = vuelo
	# Lo que tiran queda donde cae (rodando, el tronco del oso pegaba sin
	# aviso y no había cómo esquivarlo).
	tiro.rodar_hacia = Vector3.ZERO
	get_parent().add_child(tiro)
	tiro.lanzar(desde)


## El jaguar se suelta: vuela hasta donde estaba el jugador (hasta "salto"
## metros) y pega al caer, si sigue ahí. Correrse de costado lo esquiva.
func _saltar() -> void:
	_estado = Estado.SALTANDO
	_modelo.pose = ModeloJefe.Pose.NORMAL
	_salto_desde = global_position
	var hasta := _plano(objetivo.global_position - global_position)
	hasta = hasta.limit_length(float(datos["salto"]))
	# Salta para donde mira: si el jugador se corrió de costado, primero gira
	# (antes el cuerpo miraba para un lado y volaba para otro).
	if hasta.length() > 0.1:
		rotation.y = Fabrica.angulo_hacia(hasta)
	_salto_hasta = _dentro_de_la_zona(global_position + hasta)
	_salto_hasta.y = global_position.y
	_salto_t = 0.0
	_salto_pego = false
	Sonido.efecto(datos["sonido"], -2.0, 1.2)


func _seguir_salto(delta: float) -> void:
	_salto_t = minf(_salto_t + delta / DURA_SALTO, 1.0)
	var lugar := _salto_desde.lerp(_salto_hasta, _salto_t)
	# Con choque contra paredes (no termina adentro de una roca, un árbol o el
	# jugador), pero no contra el piso: en cualquier subida el choque con el
	# suelo cortaba el salto en el lugar. Y sigue el piso con un rayo.
	var paso := (lugar - global_position) * Vector3(1, 0, 1)
	var choque := move_and_collide(paso, true)
	if choque != null and choque.get_normal().y < 0.6:
		_salto_hasta = global_position
		_salto_desde = global_position
	else:
		global_position += paso
		var desde_arriba := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 2.0, global_position + Vector3.DOWN * 3.0, Reglas.CAPA_MUNDO, [get_rid()])
		var piso := get_world_3d().direct_space_state.intersect_ray(desde_arriba)
		if piso:
			global_position.y = piso.position.y
	# Pega en la segunda mitad, cuando cae.
	if _salto_t > 0.55 and not _salto_pego and objetivo.vivo and not objetivo.fuera_de_alcance(global_position.y):
		if _plano(objetivo.global_position - global_position).length() < float(datos["alcance_pisoton"]) + _tamano.z * 0.4:
			_salto_pego = true
			objetivo.recibir_danio(1, global_position, EMPUJE_PISOTON)
	if _salto_t >= 1.0:
		# Cae al piso que haya ahí (la gravedad de _moverse lo termina de apoyar).
		velocity = Vector3.ZERO
		Efectos.polvo(get_parent(), global_position, 0.8)
		Sonido.efecto("golpe_suelo", -4.0, 1.1)
		_recuperarse(RECUPERARSE + 0.4)


func _pisar() -> void:
	Sonido.efecto("golpe_suelo", 2.0, 0.7)
	Efectos.polvo(get_parent(), global_position - global_basis.z * _tamano.z * 0.4)
	# La morsa parte el hielo: astillas para todos lados y la cámara tiembla.
	if datos.get("parte_hielo", false):
		var golpe := global_position - global_basis.z * _tamano.z * 0.3
		Efectos.impacto(get_parent(), golpe + Vector3.UP * 0.2, Color(0.8, 0.92, 1.0), 40)
		Efectos.salpicadura(get_parent(), golpe, Vector3.ZERO, 2.2)
		Efectos.sacudir(objetivo, 0.35, 0.4)
	var al_jugador := _plano(objetivo.global_position - global_position)
	# El coletazo del dragón no llega adelante (ahí está la cabeza).
	var adelante := especie == "dragon" and (-global_basis.z).angle_to(al_jugador) < 0.8
	# Afuera de su zona no pega (ahí tampoco le hacen daño los tiros: la regla
	# es la misma para los dos).
	var en_la_zona := _plano(objetivo.global_position - centro_zona).length() <= radio_zona + 1.5
	if objetivo.vivo and en_la_zona and not adelante and al_jugador.length() < float(datos["alcance_pisoton"]) and not objetivo.fuera_de_alcance(global_position.y):
		objetivo.recibir_danio(1, global_position, EMPUJE_PISOTON)
	_recuperarse(RECUPERARSE + 0.3)


func _topa(al_jugador: Vector3) -> bool:
	var adelante := al_jugador.dot(_carga)
	var de_costado := (al_jugador - _carga * adelante).length()
	return objetivo.vivo and adelante > 0.0 and adelante < _tamano.z * 0.5 + 1.0 and de_costado < _tamano.x * 0.9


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
	if _fuego:
		_fuego.apagar()
	if _choque and _estado == Estado.VOLANDO:
		_poner_altura(0.0)
		_sacar_marca_vuelo()
	_estado = Estado.DORMIDO
	aturdido = false
	_modelo.pose = ModeloJefe.Pose.NORMAL
	_modelo.mostrar_tronco(false)
	se_durmio.emit()


func _morir() -> void:
	if _fuego:
		_fuego.apagar()
	if _choque:
		_poner_altura(0.0)
		_sacar_marca_vuelo()
	_estado = Estado.MUERTO
	aturdido = false
	collision_layer = 0
	get_tree().call_group(ProyectilElefante.GRUPO, "desarmar")
	collision_mask = Reglas.CAPA_MUNDO
	_modelo.mostrar_tronco(false)
	_modelo.morir()
	Efectos.polvo(get_parent(), global_position)
	Sonido.efecto(datos["sonido"], 0.0, 0.7)
	murio.emit(self)


## Lo que tira, según "piedra": una roca, un tronco o un bloque de hielo, con
## el largo a lo largo de X (como el tronco del elefante).
func _malla_piedra() -> Node3D:
	match datos.get("piedra", "roca"):
		"tronco":
			return ProyectilElefante.malla_tronco()
		"hielo":
			var hielo := Fabrica.caja(Vector3(0.9, 0.55, 0.6), Color(0.75, 0.88, 0.95))
			(hielo.material_override as StandardMaterial3D).roughness = 0.15
			return hielo
		_:
			# La tierra del oso: piedras chicas.
			var chica: bool = datos.get("piedra", "") == "tierra"
			var roca := MeshInstance3D.new()
			var esfera := SphereMesh.new()
			esfera.radius = 0.16 if chica else 0.35
			esfera.height = 0.24 if chica else 0.55
			esfera.radial_segments = 10
			esfera.rings = 6
			roca.mesh = esfera
			var material := StandardMaterial3D.new()
			material.albedo_color = datos.get("color_piedra", Color(0.6, 0.45, 0.35))
			material.roughness = 0.95
			roca.material_override = material
			return roca


static func _plano(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
