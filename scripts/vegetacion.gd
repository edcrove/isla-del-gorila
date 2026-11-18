class_name Vegetacion
extends RefCounted
## Plantas y árboles (Poly Haven y 3TD Tropical Pack, CC0).
## Las plantas chicas se reparten con MultiMesh para dibujar miles sin costo.

const PLANTAS := {
	"helecho": "res://assets/modelos/plantas/fern_02/fern_02_4k.gltf",
	"anturio": "res://assets/modelos/plantas/anthurium_botany_01/anthurium_botany_01_4k.gltf",
	"calathea": "res://assets/modelos/plantas/calathea_orbifolia_01/calathea_orbifolia_01_4k.gltf",
	"pachira": "res://assets/modelos/plantas/pachira_aquatica_01/pachira_aquatica_01_4k.gltf",
	"rocas": "res://assets/modelos/plantas/rock_moss_set_01/rock_moss_set_01_4k.gltf",
	"oreja_elefante": "res://assets/modelos/selva/oreja_elefante/oreja_elefante.obj",
	"filodendro": "res://assets/modelos/selva/filodendro/filodendro.obj",
	"helecho_tropical": "res://assets/modelos/selva/helecho_tropical/helecho_tropical.obj",
	"nido_de_ave": "res://assets/modelos/selva/nido_de_ave/nido_de_ave.obj",
}

## Árboles: modelo y alto con el que se ven en el juego (en metros).
const ARBOLES := {
	"ceiba": {"alto": Vector2(7.0, 10.0)},
	"cecropia": {"alto": Vector2(7.0, 10.0)},
	"copal": {"alto": Vector2(7.0, 10.0)},
	"palmera_1": {"alto": Vector2(6.0, 9.0)},
	"palmera_2": {"alto": Vector2(6.0, 9.0)},
	"palmera_3": {"alto": Vector2(6.0, 9.0)},
	"palmera_reina": {"alto": Vector2(5.0, 7.0)},
	"palmera_playa": {"alto": Vector2(3.5, 5.0)},
	"banano_1": {"alto": Vector2(3.5, 5.0)},
	"banano_2": {"alto": Vector2(3.0, 4.0)},
	"bambu": {"alto": Vector2(6.0, 8.0)},
}
const CARPETA_SELVA := "res://assets/modelos/selva/%s/%s.obj"

static var _cache := {}


## Mallas sueltas del archivo, sin la posición que traen (vienen en fila).
## Las que comparten sufijo (_a, _b...) son partes de la misma versión.
static func versiones(planta: String) -> Array:
	if _cache.has(planta):
		return _cache[planta]
	var recurso := load(PLANTAS[planta])
	if recurso is Mesh:
		_preparar_hojas(recurso)
		_cache[planta] = [{"partes": [{"malla": recurso, "base": Transform3D.IDENTITY}]}]
		return _cache[planta]
	var escena: Node = (recurso as PackedScene).instantiate()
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


## Malla de un árbol, con las hojas preparadas (se carga una sola vez).
static func arbol(nombre: String) -> Mesh:
	var clave := "arbol_" + nombre
	if not _cache.has(clave):
		var malla: Mesh = load(CARPETA_SELVA % [nombre, nombre])
		_preparar_hojas(malla)
		_cache[clave] = malla
	return _cache[clave]


## Las hojas son imágenes con partes transparentes y se ven de los dos lados.
static func _preparar_hojas(malla: Mesh) -> void:
	for i in malla.get_surface_count():
		var mat := malla.surface_get_material(i) as StandardMaterial3D
		if mat == null:
			continue
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.4
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = 0.9
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


## Lado de las celdas en que se reparte cada planta, y desde qué distancia a
## la cámara deja de dibujarse una celda (la niebla ya la tapa). Con un solo
## MultiMesh para toda la isla, la cámara quedaba siempre adentro y se
## dibujaban todas las plantas en cada cuadro, estuvieran donde estuvieran.
const LADO_CELDA := 20.0
const DISTANCIA_MAXIMA := 55.0


## Siembra la planta en los lugares dados. Cada lugar usa una versión al azar.
## Con "fraccion" menor que 1 saltea lugares en forma pareja (calidad gráfica
## más baja), gastando el mismo azar: lo que se arma después no cambia de lugar.
static func sembrar(
	padre: Node3D, planta: String, lugares: Array[Transform3D], azar: RandomNumberGenerator,
	sombras := false, fraccion := 1.0, distancia := DISTANCIA_MAXIMA
) -> void:
	var lista := versiones(planta)
	var por_version := []
	for i in lista.size():
		por_version.append({})
	for n in lugares.size():
		var lugar := lugares[n]
		var version := azar.randi() % lista.size()
		if floori((n + 1) * fraccion) == floori(n * fraccion):
			continue
		var celdas: Dictionary = por_version[version]
		var celda := Vector2i(
			floori(lugar.origin.x / LADO_CELDA), floori(lugar.origin.z / LADO_CELDA)
		)
		if not celdas.has(celda):
			celdas[celda] = []
		celdas[celda].append(lugar)
	for i in lista.size():
		for celda: Vector2i in por_version[i]:
			var en_celda: Array = por_version[i][celda]
			# Cada celda se ubica en su centro: la distancia de dibujo y el
			# recorte fuera de cámara se calculan por celda.
			var centro := Vector3((celda.x + 0.5) * LADO_CELDA, 0.0, (celda.y + 0.5) * LADO_CELDA)
			for parte in lista[i]["partes"]:
				var multi := MultiMesh.new()
				multi.transform_format = MultiMesh.TRANSFORM_3D
				multi.mesh = parte["malla"]
				multi.instance_count = en_celda.size()
				for j in en_celda.size():
					var lugar: Transform3D = en_celda[j] * parte["base"]
					lugar.origin -= centro
					multi.set_instance_transform(j, lugar)
				var instancia := MultiMeshInstance3D.new()
				instancia.multimesh = multi
				instancia.position = centro
				instancia.visibility_range_end = distancia
				instancia.add_to_group("plantas")
				if not sombras:
					instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				padre.add_child(instancia)
