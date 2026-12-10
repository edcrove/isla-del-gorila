class_name Dificultad
extends RefCounted
## Dificultad elegida en Ajustes (pestaña Juego), para los tres niveles:
##   Fácil:   la mitad de los animales, 50 % más de corazones y de balas.
##   Media:   los de siempre.
##   Difícil: el doble de animales, 30 % menos de corazones y de balas.

enum Nivel { FACIL, MEDIA, DIFICIL }
const NOMBRES := ["Fácil", "Media", "Difícil"]
const ANIMALES := [0.5, 1.0, 2.0]
const OBJETOS := [1.5, 1.0, 0.7]
## Dónde va el doble de cada animal en Difícil: a este costado del original.
const CORRIDA_DOBLE := 2.5


static func actual() -> int:
	return Ajustes.numero("dificultad")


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
	for propiedad: String in ["especie", "objetivo", "en_terrazas", "casa", "correa", "en_el_agua", "altura_de_vuelo"]:
		if propiedad in original:
			copia.set(propiedad, original.get(propiedad))
	for conexion: Dictionary in original.get_signal_connection_list("murio"):
		copia.murio.connect(conexion["callable"])
	nivel.add_child(copia)
	var lugar := original.global_position + original.global_basis.x * CORRIDA_DOBLE
	if altura.is_valid() and not (copia is Aguila):
		lugar.y = float(altura.call(lugar.x, lugar.z)) + 0.1
	copia.global_position = lugar
	copia.rotation.y = original.rotation.y
	if "casa" in copia and copia.get("casa") is Vector3 and copia.get("casa") != Vector3.INF:
		copia.set("casa", original.get("casa") + original.global_basis.x * CORRIDA_DOBLE)
