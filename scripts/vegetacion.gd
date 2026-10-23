class_name Vegetacion
extends RefCounted
## Plantas decorativas (Poly Haven, CC0). Cada archivo trae varias versiones
## de la misma planta; se reparten con MultiMesh para dibujar miles sin costo.

const PLANTAS := {
	"helecho": "res://assets/modelos/plantas/fern_02/fern_02_1k.gltf",
	"anturio": "res://assets/modelos/plantas/anthurium_botany_01/anthurium_botany_01_1k.gltf",
	"calathea": "res://assets/modelos/plantas/calathea_orbifolia_01/calathea_orbifolia_01_1k.gltf",
	"pachira": "res://assets/modelos/plantas/pachira_aquatica_01/pachira_aquatica_01_1k.gltf",
	"rocas": "res://assets/modelos/plantas/rock_moss_set_01/rock_moss_set_01_1k.gltf",
}

static var _cache := {}


## Mallas sueltas del archivo, sin la posición que traen (vienen en fila).
## Las que comparten sufijo (_a, _b...) son partes de la misma versión.
static func versiones(planta: String) -> Array:
	if _cache.has(planta):
		return _cache[planta]
	var escena: Node = (load(PLANTAS[planta]) as PackedScene).instantiate()
	var grupos := {}
	for nodo in escena.find_children("*", "MeshInstance3D", true, false):
		var malla := nodo as MeshInstance3D
		var sufijo := malla.name.get_slice("_", malla.name.get_slice_count("_") - 1)
		if not grupos.has(sufijo):
			grupos[sufijo] = {"origen": malla.position, "partes": []}
		var base := Transform3D(malla.basis, malla.position - grupos[sufijo]["origen"])
		grupos[sufijo]["partes"].append({"malla": malla.mesh, "base": base})
	escena.free()
	var lista := grupos.values()
	_cache[planta] = lista
	return lista


## Siembra la planta en los lugares dados. Cada lugar usa una versión al azar.
static func sembrar(
	padre: Node3D, planta: String, lugares: Array[Transform3D], azar: RandomNumberGenerator,
	sombras := false
) -> void:
	var lista := versiones(planta)
	var por_version := []
	for i in lista.size():
		por_version.append([])
	for lugar in lugares:
		por_version[azar.randi() % lista.size()].append(lugar)
	for i in lista.size():
		if por_version[i].is_empty():
			continue
		for parte in lista[i]["partes"]:
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = parte["malla"]
			multi.instance_count = por_version[i].size()
			for j in por_version[i].size():
				multi.set_instance_transform(j, por_version[i][j] * parte["base"])
			var instancia := MultiMeshInstance3D.new()
			instancia.multimesh = multi
			if not sombras:
				instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			padre.add_child(instancia)
