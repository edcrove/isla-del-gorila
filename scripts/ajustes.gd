class_name Ajustes
extends RefCounted
## Ajustes que elige el jugador, guardados en la compu (user://ajustes.cfg).
## Por ahora: cuántos animales de cada especie hay en la isla.

## Los valores de siempre: 10 serpientes en el sendero; 6 panteras en el
## sendero y 2 en las ruinas; 5 cocodrilos en el sendero y 2 en el río.
const ANIMALES_POR_DEFECTO := {"serpiente": 10, "pantera": 8, "cocodrilo": 7}
const MAXIMO_POR_ESPECIE := 30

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


static func borrar() -> void:
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ruta)
