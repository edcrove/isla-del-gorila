class_name Ajustes
extends RefCounted
## Ajustes que elige el jugador, guardados en la compu (user://ajustes.cfg).
## Juego: cuántos animales de cada especie hay en la isla, cuántos atacan a la
## vez y cuántos corazones hay en el camino.

## Los valores de siempre: 10 serpientes en el sendero; 6 panteras en el
## sendero y 2 en las ruinas; 5 cocodrilos en el sendero y 2 en el río.
const ANIMALES_POR_DEFECTO := {"serpiente": 10, "pantera": 8, "cocodrilo": 7}
const MAXIMO_POR_ESPECIE := 30
## Ajustes de un solo número: valor de siempre, mínimo y máximo.
## "atacan_a_la_vez": cuántos animales persiguen al jugador al mismo tiempo.
## "corazones_camino": corazones a lo largo del sendero (los requisitos
## originales pedían 0; con 4 es más llevadero para los chicos).
const NUMEROS := {
	"atacan_a_la_vez": {"defecto": 1, "minimo": 1, "maximo": 5},
	"corazones_camino": {"defecto": 4, "minimo": 0, "maximo": 8},
	# Calidad gráfica: 0 baja, 1 media, 2 alta (ver Calidad).
	"calidad": {"defecto": 2, "minimo": 0, "maximo": 2},
}
## Los que están en la pestaña Juego (los que "Restaurar" vuelve a su valor).
const NUMEROS_DE_JUEGO := ["atacan_a_la_vez", "corazones_camino"]

## Las pruebas usan otro archivo para no tocar los ajustes de verdad.
static var ruta := "user://ajustes.cfg"


static func animales() -> Dictionary:
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	var cantidades := {}
	for especie: String in ANIMALES_POR_DEFECTO:
		var valor = archivo.get_value("animales", especie, ANIMALES_POR_DEFECTO[especie])
		cantidades[especie] = clampi(int(valor), 0, MAXIMO_POR_ESPECIE)
	return cantidades


static func guardar_animales(cantidades: Dictionary) -> void:
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	for especie: String in ANIMALES_POR_DEFECTO:
		archivo.set_value("animales", especie, clampi(int(cantidades[especie]), 0, MAXIMO_POR_ESPECIE))
	archivo.save(ruta)


static func restaurar_animales() -> void:
	guardar_animales(ANIMALES_POR_DEFECTO)


static func numero(clave: String) -> int:
	var dato: Dictionary = NUMEROS[clave]
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	return clampi(int(archivo.get_value(_seccion(clave), clave, dato["defecto"])), dato["minimo"], dato["maximo"])


static func _seccion(clave: String) -> String:
	return "juego" if clave in NUMEROS_DE_JUEGO else "graficos"


static func guardar_numero(clave: String, valor: int) -> void:
	var dato: Dictionary = NUMEROS[clave]
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	archivo.set_value(_seccion(clave), clave, clampi(valor, dato["minimo"], dato["maximo"]))
	archivo.save(ruta)


## Todo lo de la pestaña Juego vuelve a los valores de siempre.
static func restaurar_juego() -> void:
	restaurar_animales()
	for clave: String in NUMEROS_DE_JUEGO:
		guardar_numero(clave, NUMEROS[clave]["defecto"])


static func borrar() -> void:
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ruta)
