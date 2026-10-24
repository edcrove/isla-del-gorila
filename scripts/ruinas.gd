class_name Ruinas
extends Node3D
## Ruinas de piedra escondidas a un costado del sendero: un círculo de columnas
## (algunas rotas o caídas), pedazos de muro y un altar con balas de premio.
## La entrada mira hacia el sendero.

const RADIO := 9.0
const RADIO_COLUMNAS := 7.5
const COLUMNAS := 12
## Hacia dónde queda la entrada (sin columnas), en radianes desde +X.
var angulo_entrada := 0.0


func armar(azar: RandomNumberGenerator, piedra: Material) -> void:
	var piso := Fabrica.cilindro(RADIO + 0.5, 0.04, Color.WHITE, Vector3.UP * 0.03)
	piso.material_override = piedra
	piso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piso)
	for i in COLUMNAS:
		var angulo := angulo_entrada + TAU * (i + 0.5) / COLUMNAS
		# Hueco de la entrada.
		if absf(wrapf(angulo - angulo_entrada, -PI, PI)) < 0.45:
			continue
		var punto := Vector3(cos(angulo), 0.0, sin(angulo)) * RADIO_COLUMNAS
		var tirada := azar.randf()
		if tirada < 0.2:
			_columna_caida(punto, angulo, azar, piedra)
		else:
			var alto := 3.6 if tirada > 0.6 else azar.randf_range(1.0, 2.6)
			_columna(punto, alto, piedra)
	# Pedazos de muro entre algunas columnas, del lado opuesto a la entrada.
	for desvio in [-0.9, 0.0, 0.9]:
		var angulo: float = angulo_entrada + PI + desvio
		var punto := Vector3(cos(angulo), 0.0, sin(angulo)) * (RADIO_COLUMNAS + 0.9)
		_muro(punto, angulo, azar.randf_range(0.8, 1.8), piedra)
	# Altar en el centro.
	_bloque(Vector3(1.8, 0.9, 1.2), Vector3.ZERO, 0.0, piedra)


## Lugares alrededor del altar para dejar las balas de premio.
func lugares_premio(cantidad: int) -> Array[Vector3]:
	var lugares: Array[Vector3] = []
	for i in cantidad:
		var angulo := TAU * i / cantidad
		lugares.append(global_position + Vector3(cos(angulo) * 1.8, 0.0, sin(angulo) * 1.5))
	return lugares


func _columna(punto: Vector3, alto: float, piedra: Material) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	cuerpo.position = punto
	var forma := CylinderShape3D.new()
	forma.radius = 0.5
	forma.height = alto
	var colision := CollisionShape3D.new()
	colision.shape = forma
	colision.position.y = alto * 0.5
	cuerpo.add_child(colision)
	var fuste := Fabrica.cilindro(0.42, alto, Color.WHITE, Vector3.UP * alto * 0.5)
	fuste.material_override = piedra
	cuerpo.add_child(fuste)
	var base := Fabrica.caja(Vector3(1.1, 0.35, 1.1), Color.WHITE, Vector3.UP * 0.17)
	base.material_override = piedra
	cuerpo.add_child(base)
	if alto > 3.0:
		var capitel := Fabrica.caja(Vector3(1.1, 0.3, 1.1), Color.WHITE, Vector3.UP * (alto + 0.1))
		capitel.material_override = piedra
		cuerpo.add_child(capitel)
	add_child(cuerpo)


func _columna_caida(punto: Vector3, angulo: float, azar: RandomNumberGenerator, piedra: Material) -> void:
	var largo := azar.randf_range(2.5, 3.5)
	var giro := angulo + azar.randf_range(0.8, 2.3)
	var centro := punto + Vector3(cos(giro), 0.0, sin(giro)) * largo * 0.5 + Vector3.UP * 0.42
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	cuerpo.position = centro
	cuerpo.rotation.y = -giro
	cuerpo.add_child(Fabrica.colision_caja(Vector3(largo, 0.84, 0.84)))
	var fuste := Fabrica.cilindro(0.42, largo, Color.WHITE)
	fuste.material_override = piedra
	fuste.rotation.z = PI / 2.0
	cuerpo.add_child(fuste)
	add_child(cuerpo)
	_bloque(Vector3(1.1, 0.35, 1.1), punto, 0.0, piedra)


func _muro(punto: Vector3, angulo: float, alto: float, piedra: Material) -> void:
	_bloque(Vector3(0.6, alto, 3.2), punto, angulo, piedra)


func _bloque(tamano: Vector3, punto: Vector3, angulo: float, piedra: Material) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	cuerpo.position = punto
	cuerpo.rotation.y = -angulo
	cuerpo.add_child(Fabrica.colision_caja(tamano, Vector3.UP * tamano.y * 0.5))
	var bloque := Fabrica.caja(tamano, Color.WHITE, Vector3.UP * tamano.y * 0.5)
	bloque.material_override = piedra
	cuerpo.add_child(bloque)
	add_child(cuerpo)
