class_name Escalador
extends RefCounted
## Dónde apoya cada mano y cada pie el que trepa, y cuándo los cambia.
## Las presas son puntos de la roca que se ve (RocaTrepable.presa_cerca): el
## borde de un bloque o de una repisa cerca de donde llegaría cómodo.
## Se mueven de a pares cruzados, como en la escalada: mano derecha con pie
## izquierdo, después mano izquierda con pie derecho (el pie sale un poco
## después que la mano). Con el cuerpo quieto, manos y pies quedan donde están.
## Al llegar arriba, salida(): mano arriba, la otra, tira, sube un pie al borde
## (la rodilla arriba), se para y camina.
## Todo en el espacio de la roca: x a la derecha del que trepa, y desde el pie
## de la roca, z hacia afuera de la cara.

const MANO_AL_COSTADO := 0.27
const PIE_AL_COSTADO := 0.17
## Alturas cómodas respecto de los pies del cuerpo (su origen) y adónde va cada
## uno cuando hay que moverlo, subiendo o bajando.
## Los pies van altos (rodillas dobladas, afuera): el peso queda en las piernas.
## (Con la mano a 1,95 m de los pies el brazo no llegaba: alcanza unos 1,75.)
const MANO_COMODA := Vector2(1.05, 1.8)
const PIE_COMODO := Vector2(0.05, 0.75)
const MANO_SUBIENDO := 1.7
const MANO_BAJANDO := 1.15
const PIE_SUBIENDO := 0.68
const PIE_BAJANDO := 0.15
## A lo ancho: cuánto se puede alejar del lugar cómodo y cuánto adelanta la
## nueva presa hacia donde se mueve.
const COSTADO_COMODO := 0.35
const ADELANTA_COSTADO := 0.25
## Segundos que tarda una mano o un pie en ir de una presa a la otra, cuánto
## se despega de la roca en el camino y cuánto después de la mano sale el pie.
const TIEMPO_MOVIDA := 0.24
const DESPEGUE := 0.12
const DEMORA_PIE := 0.06
## El otro par sale cuando este va por acá (0 a 1).
const SALE_EL_OTRO := 0.6
## A partir de cuánto (metros) un miembro apoyado está estirado de más.
const ESTIRADO := 0.06
const PARES := [["mano_d", "pie_i"], ["mano_i", "pie_d"]]

## El cuerpo acompaña: mientras una mano sube a buscar la presa el cuerpo se
## estira (casi no sube) y la cadera va hacia el pie que empuja; con la mano
## agarrada tira y se encoge (sube rápido); a veces se queda un momento,
## respirando, antes de la próxima. Ni las movidas ni las pausas duran siempre
## lo mismo.
## Cuánto se mueve el cuerpo (de la rapidez de trepar) en cada parte. El que
## trepa (Jugador._trepar) acota cuánto se puede atrasar.
const EMPUJE_ESTIRADO := 0.35
const EMPUJE_TIRON := 1.8
const EMPUJE_RESPIRO := 0.05
## Cuánto dura el tirón después de agarrar, y las pausas para respirar (de
## cuánto a cuánto, y qué tan seguido hay una).
const TIEMPO_TIRON := 0.38
const RESPIRO := Vector2(0.12, 0.45)
const CHANCE_RESPIRO := 0.45
## Cuánto varía lo que tarda cada movida (de cuánto a cuánto de TIEMPO_MOVIDA).
const VARIA_MOVIDA := Vector2(0.85, 1.35)

## Por miembro: desde, hasta (en la roca) y avance (1: apoyado).
var miembros := {}
## Cómo está el cuerpo (de 0 a 1): estiramiento buscando una presa, encogido
## tirando; la cadera corrida hacia un lado (-1 izquierda, 1 derecha) y del
## lado de qué mano es la que sube.
var estiramiento := 0.0
var encogido := 0.0
var ladeo := 0.0
var lado := 1.0
## Adónde mira (en la roca): la presa que busca o la que sigue.
var mirada := Vector3(NAN, NAN, NAN)
var _tiron := 0.0
var _respiro := 0.0
var _trabado := false
var _rng := RandomNumberGenerator.new()
var _ultimo_par := 1
## Cuántas veces se movió cada miembro (para las pruebas).
var movidas := {"mano_i": 0, "mano_d": 0, "pie_i": 0, "pie_d": 0}


## Apenas se agarra: cada mano y cada pie a la presa más cercana a su lugar cómodo.
func empezar(roca: RocaTrepable, costado: float, altura: float) -> void:
	miembros.clear()
	for miembro: String in movidas:
		var presa := _presa(roca, miembro, costado, altura, 0.0, Vector2.ZERO)
		miembros[miembro] = {"desde": presa, "hasta": presa, "avance": 1.0, "espera": 0.0, "dura": TIEMPO_MOVIDA}
	estiramiento = 0.0
	encogido = 0.0
	ladeo = 0.0
	_tiron = 0.0
	_respiro = 0.0
	mirada = Vector3(NAN, NAN, NAN)


## Cada cuadro, colgado: "movida" es cuánto se movió el cuerpo (x a la
## derecha, y para arriba).
func paso(roca: RocaTrepable, costado: float, altura: float, movida: Vector2, delta: float, errores := {}) -> void:
	if miembros.is_empty():
		empezar(roca, costado, altura)
	for miembro: String in miembros:
		var m: Dictionary = miembros[miembro]
		if m["espera"] > 0.0:
			m["espera"] = maxf(m["espera"] - delta, 0.0)
		elif m["avance"] < 1.0:
			m["avance"] = minf(m["avance"] + delta / m["dura"], 1.0)
			# La mano agarró la presa de arriba: tira (y después, a veces, respira).
			if m["avance"] == 1.0 and miembro.begins_with("mano") and m["hasta"].y > m["desde"].y + 0.05:
				_tiron = TIEMPO_TIRON * _rng.randf_range(0.8, 1.25)
	# Con una mano o un pie apoyado estirado de más el cuerpo no sigue subiendo
	# hasta acomodarlo (ver empuje).
	_trabado = estirado(errores)
	if _tiron > 0.0:
		_tiron = maxf(_tiron - delta, 0.0)
		if _tiron == 0.0 and _rng.randf() < CHANCE_RESPIRO:
			_respiro = _rng.randf_range(RESPIRO.x, RESPIRO.y)
	elif _respiro > 0.0:
		_respiro = maxf(_respiro - delta, 0.0)
	# Un par sale cuando alguno de los suyos quedó incómodo y el otro par ya
	# está casi apoyado.
	for vuelta in 2:
		var par: Array = PARES[(_ultimo_par + 1 + vuelta) % 2]
		var otro: Array = PARES[(_ultimo_par + vuelta) % 2]
		if _moviendose(otro, SALE_EL_OTRO) or _moviendose(par, 1.0):
			continue
		var cambia := false
		for miembro: String in par:
			cambia = cambia or _incomodo(miembro, costado, altura) or errores.get(miembro, 0.0) > ESTIRADO
		if not cambia:
			continue
		var demora := 0.0
		for miembro: String in par:
			var m: Dictionary = miembros[miembro]
			m["desde"] = _donde(m)
			m["hasta"] = _presa(roca, miembro, costado, altura, signf(movida.y), Vector2(signf(movida.x), 0.0))
			m["avance"] = 0.0
			m["espera"] = demora
			m["dura"] = TIEMPO_MOVIDA * _rng.randf_range(VARIA_MOVIDA.x, VARIA_MOVIDA.y)
			movidas[miembro] += 1
			demora = DEMORA_PIE
		_ultimo_par = PARES.find(par)
		lado = 1.0 if par[0] == "mano_d" else -1.0
		_tiron = 0.0
		_respiro = 0.0
		break
	_acompanar(movida, delta)


## Cuánto de la rapidez de trepar usa el cuerpo ahora (ver EMPUJE_*).
func empuje() -> float:
	if _respiro > 0.0 or _trabado:
		return EMPUJE_RESPIRO
	if _tiron > 0.0:
		return EMPUJE_TIRON
	return lerpf(1.0, EMPUJE_ESTIRADO, estiramiento)


## Estirado, encogido, la cadera y la mirada, de a poco hacia lo que hace el
## par que se mueve.
func _acompanar(movida: Vector2, delta: float) -> void:
	var par: Array = PARES[_ultimo_par]
	var mano: Dictionary = miembros[par[0]]
	var buscando: bool = mano["avance"] < 1.0 or mano["espera"] > 0.0
	var sube: bool = mano["hasta"].y > mano["desde"].y + 0.05
	estiramiento = move_toward(estiramiento, 1.0 if buscando and sube else 0.0, delta * 4.0)
	encogido = move_toward(encogido, 1.0 if _tiron > 0.0 else 0.0, delta * (6.0 if _tiron > 0.0 else 2.5))
	# La cadera sobre el pie que empuja (el del lado de la mano que sube: el
	# otro pie es el que se mueve con ella).
	ladeo = move_toward(ladeo, lado, delta * 6.0)
	var hacia: Vector3
	if buscando:
		hacia = mano["hasta"]
	elif movida.y < -0.0001:
		hacia = miembros[PARES[(_ultimo_par + 1) % 2][1]]["hasta"] + Vector3(0.0, -0.3, 0.0)
	else:
		hacia = miembros[PARES[(_ultimo_par + 1) % 2][0]]["hasta"] + Vector3(0.0, 0.45, 0.0)
	if not mirada.is_finite():
		mirada = hacia
	mirada = mirada.lerp(hacia, 1.0 - exp(-5.0 * delta))


## Dónde va cada mano y cada pie ahora, en el mundo.
func objetivos(roca: RocaTrepable) -> Dictionary:
	var lugares := {}
	for miembro: String in miembros:
		lugares[miembro] = roca.to_global(_donde(miembros[miembro]))
	return lugares


## La salida por arriba (o, al revés, la entrada desde arriba para bajar), con
## "t" de 0 (colgado, los pies en "altura") a 1 (parado arriba):
## - hasta 0,15 las dos manos al borde y cuelga de los brazos (el cuerpo baja
##   un poco y se separa);
## - hasta 0,4 tira: el pecho llega al borde, los pies caminan por la pared;
## - hasta 0,55 apoya los antebrazos arriba (los codos sobre el borde);
## - hasta 0,72 sube la rodilla derecha y apoya ese pie arriba;
## - hasta 0,9 empuja con las manos y con esa pierna y se levanta;
## - al final trae el otro pie y queda parado, los brazos abajo.
## Devuelve dónde va el cuerpo y cuánto se inclina (negativo: hacia la roca,
## como rotation.x del cuerpo del jugador), las presas y el peso de cada
## miembro, cómo dobla el torso (EscaladaIK.torso) y adónde mira.
func salida(roca: RocaTrepable, costado: float, altura: float, t: float) -> Dictionary:
	var a := roca.alto
	var adentro := -minf(0.9, roca.fondo * 0.5)
	var sep := Jugador.SEPARACION_AL_TREPAR + roca.relieve_del_cuerpo(costado, altura)
	# El cuerpo: (altura, separación, inclinación) en cada momento.
	var claves := [
		[0.0, Vector3(altura, sep, 0.0)],
		[0.15, Vector3(altura - 0.12, sep + 0.06, 0.06)],
		[0.4, Vector3(a - 0.8, sep - 0.02, -0.22)],
		[0.55, Vector3(a - 0.5, 0.2, -0.5)],
		[0.72, Vector3(a - 0.25, 0.08, -0.55)],
		[0.9, Vector3(a + 0.03, -0.3, -0.18)],
		[1.0, Vector3(a + 0.05, adentro, 0.0)],
	]
	var cuerpo := _entre(claves, t)
	var empiezo: Dictionary = miembros if not miembros.is_empty() else {}
	var presa := func(miembro: String) -> Vector3:
		if empiezo.has(miembro):
			return empiezo[miembro]["hasta"]
		return _presa(roca, miembro, costado, altura, 0.0, Vector2.ZERO)
	# Las manos: al borde, después los antebrazos arriba y empujan.
	var lugares := {}
	for lado_mano: float in [1.0, -1.0]:
		var miembro := "mano_d" if lado_mano > 0.0 else "mano_i"
		var demora := 0.0 if lado_mano > 0.0 else 0.05
		var mano := _mover(presa.call(miembro), Vector3(costado + 0.3 * lado_mano, a + 0.03, -0.12), t, demora, 0.12 + demora)
		mano = _mover(mano, Vector3(costado + 0.27 * lado_mano, a + 0.03, -0.38), t, 0.42 + demora, 0.55)
		mano = _mover(mano, Vector3(costado + 0.22 * lado_mano, a + 0.03, -0.3), t, 0.72, 0.85)
		lugares[miembro] = mano
	# Los pies caminan por la pared mientras tira, el derecho sube al borde
	# (la rodilla arriba) y el izquierdo llega al final, ya parado.
	var pie_i_pared := roca.presa_cerca(costado - PIE_AL_COSTADO, a - 0.6, true)
	var pie_d_pared := roca.presa_cerca(costado + PIE_AL_COSTADO, a - 0.85, true)
	# Colgando, las piernas casi estiradas: los pies bajan a presas cerca de la
	# altura del cuerpo (si no, con el cuerpo más abajo, la rodilla quedaba
	# contra el pecho).
	var pie_d_colgado := roca.presa_cerca(costado + PIE_AL_COSTADO, altura - 0.1, true)
	var pie_i_colgado := roca.presa_cerca(costado - PIE_AL_COSTADO, altura + 0.12, true)
	var pie_d := _mover(presa.call("pie_d"), pie_d_colgado, t, 0.02, 0.16)
	pie_d = _mover(pie_d, pie_d_pared, t, 0.2, 0.4)
	pie_d = _mover(pie_d, Vector3(costado + 0.15, a + 0.03, -0.14), t, 0.56, 0.72)
	pie_d = _mover(pie_d, Vector3(costado + 0.12, a + 0.03, adentro), t, 0.88, 1.0)
	var pie_i := _mover(presa.call("pie_i"), pie_i_colgado, t, 0.05, 0.18)
	pie_i = _mover(pie_i, pie_i_pared, t, 0.26, 0.48)
	pie_i = _mover(pie_i, Vector3(costado - 0.12, a + 0.03, adentro + 0.05), t, 0.8, 0.97)
	lugares["pie_d"] = pie_d
	lugares["pie_i"] = pie_i
	var mundo := {}
	for miembro: String in lugares:
		mundo[miembro] = roca.to_global(lugares[miembro])
	var suelta_manos := 1.0 - smoothstep(0.84, 0.95, t)
	var suelta_pies := 1.0 - smoothstep(0.9, 1.0, t)
	# El torso: colgado, derecho; tirando se encorva hacia la roca; con los
	# codos arriba, más; al pararse se endereza. Gira un poco hacia la rodilla
	# que sube.
	var torso := _entre([
		[0.0, Vector3.ZERO],
		[0.15, Vector3(-0.05, 0.0, 0.0)],
		[0.4, Vector3(0.22, 0.0, 0.0)],
		[0.55, Vector3(0.32, 0.0, 0.0)],
		[0.72, Vector3(0.28, -0.12, 0.06)],
		[0.9, Vector3(0.12, -0.05, 0.0)],
		[1.0, Vector3.ZERO],
	], t)
	# Mira el borde, después adonde apoya y al final adelante.
	var mira := _entre([
		[0.0, Vector3(costado, a + 0.1, -0.1)],
		[0.5, Vector3(costado, a, -0.6)],
		[0.75, Vector3(costado + 0.1, a, -0.5)],
		[1.0, Vector3(costado, a + 1.6, adentro - 4.0)],
	], t)
	return {
		"cuerpo": roca.to_global(Vector3(costado, cuerpo.x, cuerpo.y)),
		"inclinacion": cuerpo.z,
		"objetivos": mundo,
		"pesos": {"mano_d": suelta_manos, "mano_i": suelta_manos, "pie_d": suelta_pies, "pie_i": suelta_pies},
		"torso": torso,
		"mirar": roca.to_global(mira),
	}


## Si algún miembro apoyado quedó lejos de su presa (los "errores" de EscaladaIK).
func estirado(errores: Dictionary) -> bool:
	for miembro: String in miembros:
		if miembros[miembro]["avance"] >= 1.0 and errores.get(miembro, 0.0) > ESTIRADO:
			return true
	return false


func _moviendose(par: Array, hasta: float) -> bool:
	for miembro: String in par:
		var m: Dictionary = miembros[miembro]
		if m["avance"] < hasta or m["espera"] > 0.0:
			return true
	return false


func _incomodo(miembro: String, costado: float, altura: float) -> bool:
	var donde: Vector3 = miembros[miembro]["hasta"]
	var comodo := MANO_COMODA if miembro.begins_with("mano") else PIE_COMODO
	var alto := donde.y - altura
	if alto < comodo.x or alto > comodo.y:
		return true
	return absf(donde.x - (costado + _al_costado(miembro))) > COSTADO_COMODO


func _al_costado(miembro: String) -> float:
	var lado := 1.0 if miembro.ends_with("_d") else -1.0
	return lado * (MANO_AL_COSTADO if miembro.begins_with("mano") else PIE_AL_COSTADO)


## La presa nueva para un miembro: cerca de donde llegaría cómodo, según hacia
## dónde va el cuerpo ("subiendo" 1, -1 o 0 si no va ni para arriba ni para abajo).
func _presa(roca: RocaTrepable, miembro: String, costado: float, altura: float, subiendo: float, ladeo: Vector2) -> Vector3:
	var es_mano := miembro.begins_with("mano")
	var alto: float
	if subiendo > 0.0:
		alto = MANO_SUBIENDO if es_mano else PIE_SUBIENDO
	elif subiendo < 0.0:
		alto = MANO_BAJANDO if es_mano else PIE_BAJANDO
	else:
		alto = (MANO_COMODA.x + MANO_COMODA.y) * 0.5 if es_mano else (PIE_COMODO.x + PIE_COMODO.y) * 0.5
	var x := costado + _al_costado(miembro) + ladeo.x * ADELANTA_COSTADO
	return roca.presa_cerca(x, altura + alto, not es_mano)


func _donde(m: Dictionary) -> Vector3:
	if m["espera"] > 0.0:
		return m["desde"]
	var t := smoothstep(0.0, 1.0, m["avance"])
	var punto: Vector3 = (m["desde"] as Vector3).lerp(m["hasta"], t)
	punto.z += sin(t * PI) * DESPEGUE
	return punto


## De "desde" a "hasta" mientras t va de "empieza" a "termina", despegándose
## un poco de la roca en el medio.
func _mover(desde: Vector3, hasta: Vector3, t: float, empieza: float, termina: float) -> Vector3:
	var k := smoothstep(empieza, termina, t)
	var punto := desde.lerp(hasta, k)
	punto.z += sin(k * PI) * DESPEGUE
	return punto


func _entre(claves: Array, t: float) -> Vector3:
	for i in range(1, claves.size()):
		if t <= claves[i][0]:
			var k := smoothstep(claves[i - 1][0], claves[i][0], t)
			return (claves[i - 1][1] as Vector3).lerp(claves[i][1], k)
	return claves[-1][1]
