class_name Calidad
extends RefCounted
## Calidad gráfica (pestaña Gráficos de los ajustes): baja, media o alta.
## Alta es como se hizo el juego, para la Mac M2 Pro. Media y baja son para
## computadoras con menos placa de video (una notebook con GTX 1050 Ti, una
## MacBook más chica): menos resolución 3D, menos sombras y menos plantas.

const NOMBRES := ["Baja", "Media", "Alta"]
const ALTA := 2
## "escala": fracción de la resolución a la que se dibuja el 3D.
## "plantas": fracción de las plantas del suelo que se siembran (vale para la
## próxima partida); "distancia_plantas" y "distancia_arboles": metros desde la
## cámara hasta donde se dibujan.
const NIVELES := [
	{
		"escala": 0.5, "sombras_luna": true, "sombras_linterna": false, "niebla_volumetrica": false,
		"glow": false, "plantas": 0.5, "distancia_plantas": 35.0, "distancia_arboles": 50.0,
	},
	{
		"escala": 0.59, "sombras_luna": true, "sombras_linterna": false, "niebla_volumetrica": true,
		"glow": true, "plantas": 0.75, "distancia_plantas": 45.0, "distancia_arboles": 60.0,
	},
	{
		"escala": 0.67, "sombras_luna": true, "sombras_linterna": true, "niebla_volumetrica": true,
		"glow": true, "plantas": 1.0, "distancia_plantas": 55.0, "distancia_arboles": 70.0,
	},
]


static func nivel() -> int:
	return Ajustes.numero("calidad")


static func actual() -> Dictionary:
	return NIVELES[nivel()]


## Aplica lo que se puede cambiar en el momento: resolución, sombras, niebla
## y hasta dónde se dibuja la vegetación. La cantidad de plantas cambia al
## empezar otra partida.
static func aplicar(arbol: SceneTree) -> void:
	var datos := actual()
	arbol.root.scaling_3d_scale = datos["escala"]
	for nodo in arbol.get_nodes_in_group("ambiente"):
		var ambiente: Environment = (nodo as WorldEnvironment).environment
		ambiente.volumetric_fog_enabled = datos["niebla_volumetrica"]
		ambiente.glow_enabled = datos["glow"]
	for luz in arbol.get_nodes_in_group("luna"):
		(luz as Light3D).shadow_enabled = datos["sombras_luna"]
	for luz in arbol.get_nodes_in_group("linterna"):
		(luz as Light3D).shadow_enabled = datos["sombras_linterna"]
	for nodo in arbol.get_nodes_in_group("plantas"):
		(nodo as GeometryInstance3D).visibility_range_end = datos["distancia_plantas"]
	for nodo in arbol.get_nodes_in_group("arboles"):
		(nodo as GeometryInstance3D).visibility_range_end = datos["distancia_arboles"]
