class_name Dificultad
extends RefCounted
## Dificultad elegida en Ajustes (pestaña Juego), para todos los niveles:
##   Fácil:   la mitad de los animales, 50 % más de corazones y de balas, y
##            los jefes con la mitad de la vida (la mitad de los tiros).
##   Media:   los de siempre.
##   Difícil: el doble de animales, 30 % menos de corazones y de balas, y los
##            jefes más agresivos con la misma vida: atacan más seguido,
##            avisan menos y se mueven más rápido.

enum Nivel { FACIL, MEDIA, DIFICIL }
const NOMBRES := ["Fácil", "Media", "Difícil"]
const ANIMALES := [0.5, 1.0, 2.0]
const OBJETOS := [1.5, 1.0, 0.7]
## Vida de los jefes, por dificultad.
const VIDA_JEFE := [0.5, 1.0, 1.0]
## Qué tan rápido pasan las esperas entre ataques de los jefes.
const RITMO_JEFE := [1.0, 1.0, 1.4]
## En Difícil: avisos más cortos y pasos más rápidos (niveles 4 a 8).
const AVISO_JEFE_DIFICIL := 0.8
const VELOCIDAD_JEFE_DIFICIL := 1.15
## Dónde va el doble de cada animal en Difícil: a este costado del original.
const CORRIDA_DOBLE := 2.5


static func actual() -> int:
	return Ajustes.numero("dificultad")


## La vida de un jefe con esta dificultad.
static func vida_jefe(vida: int) -> int:
	return maxi(int(round(vida * VIDA_JEFE[actual()])), 1)


## Cuánto más rápido corren las esperas entre ataques de un jefe (1 = igual).
static func ritmo_jefe() -> float:
	return RITMO_JEFE[actual()]


## Los números de un jefe de los niveles 4 a 8 (ver Jefe.JEFES) con esta
## dificultad: en Difícil, avisos más cortos, más rápido y más cargas.
static func datos_jefe(datos: Dictionary) -> Dictionary:
	if actual() != Nivel.DIFICIL:
		return datos
	var duros := datos.duplicate()
	for clave: String in ["aviso_carga", "aviso_estocada", "aviso_tiro", "aviso_fuego", "aviso_aletazo"]:
		if datos.has(clave):
			duros[clave] = float(datos[clave]) * AVISO_JEFE_DIFICIL
	for clave: String in ["velocidad", "velocidad_carga"]:
		duros[clave] = float(datos[clave]) * VELOCIDAD_JEFE_DIFICIL
	for clave: String in ["prob_carga", "prob_carga_furioso"]:
		duros[clave] = minf(float(datos[clave]) + 0.1, 0.8)
	return duros


## Cuántos corazones o balas de "cuantos" aparecen con esta dificultad.
static func objetos(cuantos: int) -> int:
	return int(round(cuantos * OBJETOS[actual()]))


## Cuántos animales de "cuantos" (en Fácil, si había alguno, queda uno).
static func animales(cuantos: int) -> int:
	if cuantos <= 0:
		return 0
	return maxi(int(round(cuantos * ANIMALES[actual()])), 1)


## Reparte "total" en "pilas" lo más parejo posible (de la primera a la última).
static func por_pila(total: int, pilas: int, indice: int) -> int:
	return int(round(float(total) * (indice + 1) / pilas)) - int(round(float(total) * indice / pilas))


## Después de armar los animales de un nivel (los hijos de "nivel" desde
## "desde"): en Fácil se va uno de cada dos; en Difícil cada uno trae otro
## igual al lado. "altura" (x, z) apoya el doble en el piso.
static func ajustar_animales(nivel: Node3D, desde: int, altura := Callable()) -> void:
	var animales: Array[Enemigo] = []
	for i in range(desde, nivel.get_child_count()):
		var hijo := nivel.get_child(i) as Enemigo
		if hijo != null:
			animales.append(hijo)
	match actual():
		Nivel.FACIL:
			for i in animales.size():
				if i % 2 == 1:
					animales[i].remove_from_group("enemigos")
					nivel.remove_child(animales[i])
					animales[i].queue_free()
		Nivel.DIFICIL:
			for original in animales:
				_doblar(nivel, original, altura)


static func _doblar(nivel: Node3D, original: Enemigo, altura: Callable) -> void:
	var copia: Enemigo = original.get_script().new()
	for propiedad: String in ["especie", "objetivo", "en_terrazas", "casa", "correa", "en_el_agua", "altura_de_vuelo", "puede_pisar"]:
		if propiedad in original:
			copia.set(propiedad, original.get(propiedad))
	for conexion: Dictionary in original.get_signal_connection_list("murio"):
		copia.murio.connect(conexion["callable"])
	nivel.add_child(copia)
	var corrida := original.global_basis.x * CORRIDA_DOBLE
	var lugar := original.global_position + corrida
	var piso := float(altura.call(original.global_position.x, original.global_position.z)) if altura.is_valid() else original.global_position.y
	if original.global_position.y > piso + 1.0 and not (copia is Aguila):
		# Arriba (el mono en su rama): en la misma rama, al lado, no en el
		# piso 4,6 m más abajo.
		# Hacia -X: en +X está el tronco del árbol y lo dejaba metido adentro.
		corrida = Vector3(-0.9, 0.0, 0.0)
		lugar = original.global_position + corrida
	elif altura.is_valid() and not (copia is Aguila):
		# Si el original solo pisa ciertos lugares (las pirañas, el agua honda),
		# la copia va a un costado donde también pueda estar: corrida a ciegas,
		# alguna nacía en el barro seco al borde del sendero.
		var puede: Callable = copia.get("puede_pisar") if "puede_pisar" in copia else Callable()
		if puede.is_valid() and not puede.call(lugar.x, lugar.z):
			for intento: Vector3 in [-original.global_basis.x, original.global_basis.z, -original.global_basis.z]:
				var otra := intento * CORRIDA_DOBLE
				var punto := original.global_position + otra
				if puede.call(punto.x, punto.z):
					corrida = otra
					lugar = punto
					break
			if not puede.call(lugar.x, lugar.z):
				# Ningún costado sirve: encima del original, un poco corrida.
				corrida = original.global_basis.x * 0.6
				lugar = original.global_position + corrida
		lugar.y = float(altura.call(lugar.x, lugar.z)) + 0.1
	copia.global_position = lugar
	copia.rotation.y = original.rotation.y
	if "casa" in copia and copia.get("casa") is Vector3 and copia.get("casa") != Vector3.INF:
		copia.set("casa", original.get("casa") + corrida)
