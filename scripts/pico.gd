class_name Pico
## El pico de nieve (piolet) de la montaña, armado con piezas simples, como en
## la hoja de referencia arte-concepto/referencia-personajes-montana.png: mango
## recto de metal con punta abajo, empuñadura de goma, cabeza con pico curvo de
## un lado y pala del otro, y la correa de la muñeca.
## Mide 67 cm. Está en los mismos ejes que el machete (assets/modelos/armas/
## machete.glb, escalado 1,15) para tomarse igual: el mango a lo largo de Y, la
## empuñadura (donde va la mano) centrada 22 cm por debajo del origen, la
## cabeza arriba, y el pico hacia +Z (hacia donde el machete tiene el filo).

## Dónde va cada parte, en metros sobre el eje Y.
const PUNTA_ABAJO := -0.37
const EMPUNADURA := Vector2(-0.30, -0.14)
const CABEZA := 0.27
const RADIO_MANGO := 0.013
const RADIO_EMPUNADURA := 0.018
## El pico: largo y cuánto baja la punta (curvo, como el de la referencia).
const LARGO_PICO := 0.17
const CAIDA_PICO := 0.07
const LARGO_PALA := 0.09
const METAL := Color(0.24, 0.25, 0.27)
const GOMA := Color(0.035, 0.035, 0.04)


static func crear() -> Node3D:
	var pico := Node3D.new()
	pico.name = "Pico"
	var metal := _material(METAL, 0.8, 0.45)
	var goma := _material(GOMA, 0.0, 0.9)
	# El mango, de la punta de abajo a la cabeza.
	var desde_abajo := EMPUNADURA.x
	_cilindro(pico, RADIO_MANGO, RADIO_MANGO, CABEZA - desde_abajo, (desde_abajo + CABEZA) * 0.5, metal)
	# La punta de abajo: un cono.
	_cilindro(pico, RADIO_MANGO, 0.002, desde_abajo - PUNTA_ABAJO, (desde_abajo + PUNTA_ABAJO) * 0.5, metal)
	_cilindro(pico, RADIO_EMPUNADURA, RADIO_EMPUNADURA, EMPUNADURA.y - EMPUNADURA.x, (EMPUNADURA.x + EMPUNADURA.y) * 0.5, goma)
	# La correa: un aro chato que cuelga del extremo de la empuñadura, por
	# debajo de la mano (más arriba se metía 2 cm en el antebrazo de él).
	var correa := MeshInstance3D.new()
	var aro := TorusMesh.new()
	aro.inner_radius = 0.03
	aro.outer_radius = 0.036
	correa.mesh = aro
	correa.material_override = goma
	correa.position = Vector3(0.0, PUNTA_ABAJO + 0.005, 0.0)
	correa.rotation = Vector3(PI * 0.5, 0.0, 0.35)
	correa.scale = Vector3(1.0, 1.0, 0.25)
	pico.add_child(correa)
	return _cabeza(pico, metal)


static func _cabeza(pico: Node3D, metal: Material) -> Node3D:
	# La cabeza: el centro, el pico curvo hacia +Z (en tramos que bajan y se
	# afinan) y la pala hacia -Z.
	_caja(pico, Vector3(0.02, 0.04, 0.04), Vector3(0.0, CABEZA, 0.0), 0.0, metal)
	var tramos := 5
	for i in tramos:
		var a := float(i) / tramos
		var b := float(i + 1) / tramos
		var inicio := Vector3(0.0, CABEZA - CAIDA_PICO * a * a, 0.02 + LARGO_PICO * a)
		var fin := Vector3(0.0, CABEZA - CAIDA_PICO * b * b, 0.02 + LARGO_PICO * b)
		var alto := lerpf(0.032, 0.008, b)
		var inclinacion := atan2(-(fin.y - inicio.y), fin.z - inicio.z)
		_caja(pico, Vector3(0.012, alto, inicio.distance_to(fin) + 0.004), (inicio + fin) * 0.5, inclinacion, metal)
	# La pala, angosta y apenas caída (ancha se veía como una bandera).
	_caja(pico, Vector3(0.026, 0.012, LARGO_PALA), Vector3(0.0, CABEZA - 0.004, -0.02 - LARGO_PALA * 0.5), -0.25, metal)
	return pico


static func _cilindro(padre: Node3D, arriba: float, abajo: float, alto: float, y: float, material: Material) -> void:
	var malla := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = arriba
	cilindro.bottom_radius = abajo
	cilindro.height = alto
	cilindro.radial_segments = 12
	cilindro.rings = 1
	malla.mesh = cilindro
	malla.material_override = material
	malla.position.y = y
	padre.add_child(malla)


## Una caja girada "inclinacion" radianes sobre X (positivo: la punta +Z baja).
static func _caja(padre: Node3D, tamano: Vector3, lugar: Vector3, inclinacion: float, material: Material) -> void:
	var malla := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = tamano
	malla.mesh = caja
	malla.material_override = material
	malla.position = lugar
	malla.rotation.x = inclinacion
	padre.add_child(malla)


static func _material(color: Color, metalico: float, rugosidad: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metalico
	material.roughness = rugosidad
	return material
