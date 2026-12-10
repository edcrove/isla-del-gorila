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
	# 0 fácil, 1 media, 2 difícil (ver Dificultad).
	"dificultad": {"defecto": 1, "minimo": 0, "maximo": 2},
	"atacan_a_la_vez": {"defecto": 1, "minimo": 1, "maximo": 5},
	"corazones_camino": {"defecto": 4, "minimo": 0, "maximo": 8},
	# Calidad gráfica: 0 baja, 1 media, 2 alta (ver Calidad).
	"calidad": {"defecto": 2, "minimo": 0, "maximo": 2, "seccion": "graficos"},
	# 1 = pantalla completa, 0 = ventana grande. Se recuerda entre partidas.
	"pantalla_completa": {"defecto": 0, "minimo": 0, "maximo": 1, "seccion": "graficos"},
	# Volúmenes de 0 a 10, y si quedó todo apagado con la M.
	"volumen_musica": {"defecto": 8, "minimo": 0, "maximo": 10, "seccion": "sonido"},
	"volumen_efectos": {"defecto": 10, "minimo": 0, "maximo": 10, "seccion": "sonido"},
	"silencio": {"defecto": 0, "minimo": 0, "maximo": 1, "seccion": "sonido"},
	# Sensibilidad del mouse de 1 a 10 (5 = la de siempre) e invertir el eje
	# vertical (0 no, 1 sí).
	"sensibilidad": {"defecto": 5, "minimo": 1, "maximo": 10, "seccion": "controles"},
	"invertir_vertical": {"defecto": 0, "minimo": 0, "maximo": 1, "seccion": "controles"},
}
## Los que están en la pestaña Juego (los que "Restaurar" vuelve a su valor).
const NUMEROS_DE_JUEGO := ["dificultad", "atacan_a_la_vez", "corazones_camino"]

## Las pruebas usan otro archivo para no tocar los ajustes de verdad.
static var ruta := "user://ajustes.cfg"


## Cuántos de cada especie hay en la isla: los de siempre, por la
## dificultad (ya no se eligen uno por uno).
static func animales() -> Dictionary:
	var cantidades := {}
	for especie: String in ANIMALES_POR_DEFECTO:
		cantidades[especie] = clampi(Dificultad.animales(ANIMALES_POR_DEFECTO[especie]), 0, MAXIMO_POR_ESPECIE * 2)
	return cantidades


static func guardar_animales(cantidades: Dictionary) -> void:
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	for especie: String in ANIMALES_POR_DEFECTO:
		archivo.set_value("animales", especie, clampi(int(cantidades[especie]), 0, MAXIMO_POR_ESPECIE))
	archivo.save(ruta)
	_leidos.clear()


static func restaurar_animales() -> void:
	guardar_animales(ANIMALES_POR_DEFECTO)


## Lo leído del archivo, por ruta y clave: los jefes y la cámara lo piden en
## cada cuadro y antes se leía el disco cada vez. Se vacía al guardar.
static var _leidos := {}


static func numero(clave: String) -> int:
	var llave := ruta + "|" + clave
	if _leidos.has(llave):
		return _leidos[llave]
	var dato: Dictionary = NUMEROS[clave]
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	var valor := clampi(int(archivo.get_value(_seccion(clave), clave, dato["defecto"])), dato["minimo"], dato["maximo"])
	_leidos[llave] = valor
	return valor


static func _seccion(clave: String) -> String:
	return NUMEROS[clave].get("seccion", "juego")


## El último nombre que se escribió en la selección de personaje.
static func nombre() -> String:
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	return str(archivo.get_value("juego", "nombre", ""))


static func guardar_nombre(valor: String) -> void:
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	archivo.set_value("juego", "nombre", valor)
	archivo.save(ruta)
	_leidos.clear()


static func guardar_numero(clave: String, valor: int) -> void:
	var dato: Dictionary = NUMEROS[clave]
	var archivo := ConfigFile.new()
	archivo.load(ruta)
	archivo.set_value(_seccion(clave), clave, clampi(valor, dato["minimo"], dato["maximo"]))
	archivo.save(ruta)
	_leidos.clear()


## Todo lo de la pestaña Juego vuelve a los valores de siempre.
static func restaurar_juego() -> void:
	restaurar_animales()
	for clave: String in NUMEROS_DE_JUEGO:
		guardar_numero(clave, NUMEROS[clave]["defecto"])


static func borrar() -> void:
	_leidos.clear()
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ruta)
