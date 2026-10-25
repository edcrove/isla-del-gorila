class_name Records
extends RefCounted
## Los 10 mejores puntajes, guardados en la compu (user://records.json).
## Cada récord: nombre, puntos, si ganó y la fecha.

const MAXIMO := 10

## Las pruebas y el bot usan otro archivo para no ensuciar los récords de verdad.
static var ruta := "user://records.json"


static func lista() -> Array:
	if not FileAccess.file_exists(ruta):
		return []
	var datos = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return datos if datos is Array else []


## Guarda la partida si entra en el top 10. Devuelve el puesto (0 = primero)
## o -1 si no entró.
static func agregar(nombre: String, puntos: int, gano: bool) -> int:
	var records := lista()
	var nuevo := {
		"nombre": nombre, "puntos": puntos, "gano": gano,
		"fecha": Time.get_date_string_from_system(),
	}
	var puesto := records.size()
	for i in records.size():
		if puntos > int(records[i]["puntos"]):
			puesto = i
			break
	if puesto >= MAXIMO:
		return -1
	records.insert(puesto, nuevo)
	records.resize(mini(records.size(), MAXIMO))
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(records, "\t"))
	return puesto


static func borrar() -> void:
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
