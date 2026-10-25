class_name Rio
extends Node3D
## Río que cruza la isla de oeste a este, con un puente donde pasa el sendero.
## No se puede cruzar el agua: tiene paredes bajas invisibles, que frenan a
## personas y animales pero no a los tiros (pasan por arriba).

const ANCHO := 8.0
const ALTO_PARED := 0.6
const ANCHO_PUENTE := 3.5
const LARGO_PUENTE := 12.0
const ALTO_BARANDA := 1.0
const ANCHO_ORILLA := 1.6
## Largo de cada tramo con el que se dibuja (el río serpentea un poco).
const PASO := 3.0

## Dónde cruza el sendero (el puente) y hasta dónde llega el río.
var x_puente := 0.0
var z_puente := 0.0
var radio := 90.0


## Altura (en z) del centro del río en cada x. Junto al puente es casi recto.
func z_en(x: float) -> float:
	return z_puente + 2.5 * sin(0.05 * (x - x_puente))


## Distancia desde un punto hasta el borde del agua (negativa si está adentro).
func distancia(punto: Vector3) -> float:
	return absf(punto.z - z_en(punto.x)) - ANCHO * 0.5


func armar(agua: Material, orilla: Material, madera: Material) -> void:
	var x := -radio
	while x < radio:
		var a := Vector3(x, 0.0, z_en(x))
		var b := Vector3(x + PASO, 0.0, z_en(x + PASO))
		if a.length() < radio + 2.0 or b.length() < radio + 2.0:
			_tramo(a, b, ANCHO, 0.07, agua)
			var costado := Vector3(0.0, 0.0, ANCHO * 0.5 + ANCHO_ORILLA * 0.4)
			_tramo(a + costado, b + costado, ANCHO_ORILLA, 0.05, orilla)
			_tramo(a - costado, b - costado, ANCHO_ORILLA, 0.05, orilla)
		x += PASO
	# Paredes a los dos lados del puente (el hueco es justo el ancho del puente).
	_paredes(-radio, x_puente - ANCHO_PUENTE * 0.5)
	_paredes(x_puente + ANCHO_PUENTE * 0.5, radio)
	_puente(madera)


## Un tramo plano (agua u orilla) entre dos puntos.
func _tramo(a: Vector3, b: Vector3, ancho: float, alto: float, material: Material) -> void:
	var tramo := Fabrica.caja(Vector3(a.distance_to(b) + 0.4, 0.02, ancho), Color.WHITE)
	tramo.material_override = material
	tramo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(tramo)
	tramo.position = (a + b) * 0.5 + Vector3.UP * alto
	tramo.rotation.y = -atan2(b.z - a.z, b.x - a.x)


func _paredes(desde: float, hasta: float) -> void:
	var x := desde
	while x < hasta:
		var fin := minf(x + PASO, hasta)
		var a := Vector3(x, 0.0, z_en(x))
		var b := Vector3(fin, 0.0, z_en(fin))
		var pared := StaticBody3D.new()
		pared.collision_layer = Reglas.CAPA_MUNDO
		pared.add_child(Fabrica.colision_caja(Vector3(a.distance_to(b) + 0.1, ALTO_PARED, ANCHO)))
		add_child(pared)
		pared.position = (a + b) * 0.5 + Vector3.UP * ALTO_PARED * 0.5
		pared.rotation.y = -atan2(b.z - a.z, b.x - a.x)
		x = fin


## Puente de tablas con barandas (que no dejan caerse al agua).
func _puente(madera: Material) -> void:
	var puente := Node3D.new()
	puente.position = Vector3(x_puente, 0.0, z_puente)
	add_child(puente)
	var piso := Fabrica.caja(Vector3(ANCHO_PUENTE, 0.06, LARGO_PUENTE), Color.WHITE, Vector3.UP * 0.1)
	piso.material_override = madera
	puente.add_child(piso)
	puente.add_child(_piso_que_se_pisa())
	# Vigas que asoman por los costados.
	var z := -LARGO_PUENTE * 0.5 + 0.5
	while z < LARGO_PUENTE * 0.5:
		var viga := Fabrica.caja(Vector3(ANCHO_PUENTE + 0.5, 0.12, 0.22), Color.WHITE, Vector3(0, 0.05, z))
		viga.material_override = madera
		puente.add_child(viga)
		z += 1.5
	var largo_baranda := ANCHO + 2.0
	for lado in [-1.0, 1.0]:
		var x: float = lado * (ANCHO_PUENTE * 0.5 + 0.1)
		var baranda := StaticBody3D.new()
		baranda.collision_layer = Reglas.CAPA_MUNDO
		baranda.position = Vector3(x, 0.0, 0.0)
		baranda.add_child(
			Fabrica.colision_caja(Vector3(0.2, ALTO_BARANDA, largo_baranda), Vector3.UP * ALTO_BARANDA * 0.5)
		)
		var pasamanos := Fabrica.caja(Vector3(0.12, 0.12, largo_baranda), Color.WHITE, Vector3.UP * ALTO_BARANDA)
		pasamanos.material_override = madera
		baranda.add_child(pasamanos)
		var poste_z := -largo_baranda * 0.5
		while poste_z <= largo_baranda * 0.5 + 0.01:
			var poste := Fabrica.caja(Vector3(0.16, ALTO_BARANDA, 0.16), Color.WHITE, Vector3(0, ALTO_BARANDA * 0.5, poste_z))
			poste.material_override = madera
			baranda.add_child(poste)
			poste_z += 2.0
		puente.add_child(baranda)


## Las tablas se pisan: sin esto todos caminaban a la altura del suelo y la
## serpiente, que va pegada al piso, pasaba por debajo de las tablas. En las
## puntas tiene rampas cortas para subir sin tropezar.
func _piso_que_se_pisa() -> StaticBody3D:
	var alto := 0.13
	var medio := LARGO_PUENTE * 0.5
	var rampa := 0.8
	var puntos := PackedVector3Array()
	for x in [-ANCHO_PUENTE * 0.5, ANCHO_PUENTE * 0.5]:
		for z in [-1.0, 1.0]:
			puntos.append(Vector3(x, 0.0, z * (medio + rampa)))
			puntos.append(Vector3(x, alto, z * medio))
	var forma := ConvexPolygonShape3D.new()
	forma.points = puntos
	var colision := CollisionShape3D.new()
	colision.shape = forma
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Reglas.CAPA_MUNDO
	cuerpo.add_child(colision)
	return cuerpo
