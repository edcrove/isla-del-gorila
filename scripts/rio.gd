class_name Rio
extends Node3D
## Río que cruza la isla de oeste a este, con un puente donde pasa el sendero.
## No se puede cruzar el agua: tiene paredes bajas invisibles, que frenan a
## personas y animales pero no a los tiros (pasan por arriba). Para el jugador,
## que salta, son altas (y las barandas del puente también): otra colisión en
## Reglas.CAPA_BARRERA, que no frena a los tiros.

const ANCHO := 8.0
const ALTO_PARED := 0.6
const ANCHO_PUENTE := 3.5
const LARGO_PUENTE := 12.0
const ALTO_BARANDA := 1.0
## Alto de las paredes y barandas para el jugador (salta poco más de 1 m).
const ALTO_BARRERA := 3.0
## Altura del piso que se pisa (arriba de las tablas).
const ALTO_TABLAS := 0.13
## Cada cuánto van las vigas de abajo (las uniones de las tablas caen ahí).
const PASO_VIGAS := 1.5
## Cuántos metros de largo ocupa la textura de tablas (para que no se estire).
const METROS_TEXTURA := 2.25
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
		var barrera := StaticBody3D.new()
		barrera.collision_layer = Reglas.CAPA_BARRERA
		barrera.add_child(Fabrica.colision_caja(Vector3(a.distance_to(b) + 0.1, ALTO_BARRERA, ANCHO)))
		add_child(barrera)
		barrera.position = (a + b) * 0.5 + Vector3.UP * ALTO_BARRERA * 0.5
		barrera.rotation.y = pared.rotation.y
		x = fin


## Puente de tablones rústico, como la referencia (4-rio-puente-cocodrilo):
## tablas sueltas y gastadas a lo largo, con separaciones y uniones salteadas,
## postes de tronco un poco torcidos con musgo abajo, pasamanos y travesaño,
## riostras en las entradas y pilotes en el agua. Todo se arma en dos mallas
## (madera y troncos); la colisión es la misma de siempre: piso con rampas y
## dos barandas que no dejan caerse al agua.
func _puente(_madera: Material) -> void:
	var puente := Node3D.new()
	puente.position = Vector3(x_puente, 0.0, z_puente)
	add_child(puente)
	puente.add_child(_piso_que_se_pisa())
	var largo_baranda := ANCHO + 2.0
	for lado: float in [-1.0, 1.0]:
		var baranda := StaticBody3D.new()
		baranda.collision_layer = Reglas.CAPA_MUNDO
		baranda.position = Vector3(lado * (ANCHO_PUENTE * 0.5 + 0.1), 0.0, 0.0)
		baranda.add_child(
			Fabrica.colision_caja(Vector3(0.2, ALTO_BARANDA, largo_baranda), Vector3.UP * ALTO_BARANDA * 0.5)
		)
		puente.add_child(baranda)
		var barrera := StaticBody3D.new()
		barrera.collision_layer = Reglas.CAPA_BARRERA
		barrera.position = baranda.position
		barrera.add_child(
			Fabrica.colision_caja(Vector3(0.2, ALTO_BARRERA, largo_baranda), Vector3.UP * ALTO_BARRERA * 0.5)
		)
		puente.add_child(barrera)

	var azar := RandomNumberGenerator.new()
	azar.seed = 1207
	var tablas := SurfaceTool.new()
	tablas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var troncos := SurfaceTool.new()
	troncos.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tablero(tablas, azar)
	_debajo(tablas, troncos, azar)
	_barandas(tablas, troncos, azar, largo_baranda)
	_entradas(tablas, azar)
	for parte in [[tablas, _material_tablas()], [troncos, _material_troncos()]]:
		var st: SurfaceTool = parte[0]
		st.generate_tangents()
		var malla := MeshInstance3D.new()
		malla.mesh = st.commit()
		malla.material_override = parte[1]
		puente.add_child(malla)


func _material_tablas() -> StandardMaterial3D:
	var ruta: String = Fabrica.TEXTURAS["tablas"]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(ruta % "diff")
	mat.vertex_color_use_as_albedo = true
	mat.normal_enabled = true
	mat.normal_texture = load(ruta % "nor_gl")
	mat.normal_scale = 1.4
	mat.roughness_texture = load(ruta % "rough")
	mat.roughness = 0.8
	return mat


func _material_troncos() -> StandardMaterial3D:
	var mat := Fabrica.material_textura("corteza", 1.2)
	mat.vertex_color_use_as_albedo = true
	return mat


## Tablas a lo largo, de anchos distintos, con luz entre una y otra; cada fila
## se corta en dos o tres tramos que se unen sobre una viga. Falta un pedazo de
## la tabla de un borde (se ve la estructura de abajo).
func _tablero(st: SurfaceTool, azar: RandomNumberGenerator) -> void:
	var medio := LARGO_PUENTE * 0.5
	var x := -ANCHO_PUENTE * 0.5 + 0.01
	var fila := 0
	while x < ANCHO_PUENTE * 0.5 - 0.12:
		var ancho := minf(azar.randf_range(0.2, 0.3), ANCHO_PUENTE * 0.5 - 0.01 - x)
		var cortes: Array[float] = [-medio]
		var z := -medio + 0.5
		while true:
			z += PASO_VIGAS * azar.randi_range(1, 4)
			if z >= medio - 0.5:
				break
			cortes.append(z)
		cortes.append(medio)
		for i in cortes.size() - 1:
			var desde := cortes[i] + 0.008
			var hasta := cortes[i + 1] - 0.008
			var largo := hasta - desde
			var xf := Transform3D(
				Basis.from_euler(Vector3(azar.randf_range(-0.004, 0.004), azar.randf_range(-0.006, 0.006), azar.randf_range(-0.02, 0.02))),
				Vector3(x + ancho * 0.5, ALTO_TABLAS - 0.025 + azar.randf_range(-0.012, 0.006), (desde + hasta) * 0.5)
			)
			if fila == 1 and i == 1:
				# Una tabla rota: le falta la última viga de este tramo.
				hasta -= PASO_VIGAS
				largo = hasta - desde
				xf.origin.z -= PASO_VIGAS * 0.5
			if largo > 0.5:
				_tabla(st, xf, Vector3(ancho - azar.randf_range(0.006, 0.02), 0.05, largo), azar, _tono(azar, 0.12))
		x += ancho
		fila += 1


## Debajo: dos largueros, vigas que asoman por los costados y pilotes de tronco
## clavados en el agua (por debajo de las tablas).
func _debajo(st: SurfaceTool, troncos: SurfaceTool, azar: RandomNumberGenerator) -> void:
	var medio := LARGO_PUENTE * 0.5
	for lado: float in [-1.0, 1.0]:
		var xf := Transform3D(Basis(), Vector3(lado * (ANCHO_PUENTE * 0.5 - 0.06), 0.02, 0.0))
		_tabla(st, xf, Vector3(0.12, 0.18, LARGO_PUENTE + 0.3), azar, _tono(azar, 0.0) * 0.8)
	var z := -medio + 0.5
	while z < medio:
		var xf := Transform3D(
			Basis.from_euler(Vector3(0.0, PI * 0.5 + azar.randf_range(-0.05, 0.05), azar.randf_range(-0.02, 0.02))),
			Vector3(azar.randf_range(-0.08, 0.08), 0.04, z)
		)
		_tabla(st, xf, Vector3(0.2, 0.13, ANCHO_PUENTE + azar.randf_range(0.4, 0.7)), azar, _tono(azar, 0.25) * 0.85)
		z += PASO_VIGAS
	for lado: float in [-1.0, 1.0]:
		for zp: float in [-4.0, 0.5, 3.5]:
			var base := Vector3(lado * (ANCHO_PUENTE * 0.5 + 0.02), -0.6, zp + azar.randf_range(-0.1, 0.1))
			_tronco(troncos, base, base + Vector3(azar.randf_range(-0.03, 0.03), 0.62, 0.0), 0.11, 0.1, azar, 0.6, 0.7)


## Postes de tronco (más o menos cada 2 m, ninguno igual), pasamanos y un
## travesaño a media altura, todo de tablones gastados.
func _barandas(st: SurfaceTool, troncos: SurfaceTool, azar: RandomNumberGenerator, largo: float) -> void:
	for lado: float in [-1.0, 1.0]:
		var x: float = lado * (ANCHO_PUENTE * 0.5 + 0.12)
		var postes: Array[Vector3] = []
		var z := -largo * 0.5
		while z <= largo * 0.5 + 0.01:
			var dz := 0.0 if absf(z) > largo * 0.5 - 0.1 else azar.randf_range(-0.25, 0.25)
			var alto := ALTO_BARANDA + azar.randf_range(0.08, 0.2)
			var base := Vector3(x, -0.45, z + dz)
			var tope := Vector3(x + lado * azar.randf_range(-0.02, 0.05), alto, z + dz + azar.randf_range(-0.05, 0.05))
			_tronco(troncos, base, tope, 0.1, azar.randf_range(0.075, 0.09), azar, 0.9)
			postes.append(tope)
			z += 2.0
		for i in postes.size() - 1:
			var a := postes[i]
			var b := postes[i + 1]
			for alto: float in [ALTO_BARANDA - 0.06, 0.52]:
				var ya := alto + azar.randf_range(-0.03, 0.03)
				var yb := alto + azar.randf_range(-0.03, 0.03)
				var pa := Vector3(x - lado * 0.13, ya, a.z - 0.12)
				var pb := Vector3(x - lado * 0.13, yb, b.z + 0.12)
				if i > 0:
					pa.z = a.z - 0.06
				if i < postes.size() - 2:
					pb.z = b.z + 0.06
				var grueso := Vector3(0.07, 0.13, 0.0) if alto > 0.7 else Vector3(0.05, 0.1, 0.0)
				_viga(st, pa, pb, grueso, azar, _tono(azar, 0.2) * 0.9)


## En cada entrada, una riostra en diagonal del primer poste al piso y unas
## tablas cruzadas sobre las rampas (siguen la colisión: suben 13 cm en 80 cm).
func _entradas(st: SurfaceTool, azar: RandomNumberGenerator) -> void:
	var medio := LARGO_PUENTE * 0.5
	var largo_baranda := ANCHO + 2.0
	for punta: float in [-1.0, 1.0]:
		for lado: float in [-1.0, 1.0]:
			var x: float = lado * (ANCHO_PUENTE * 0.5 + 0.25)
			var arriba := Vector3(x, ALTO_BARANDA * 0.8, punta * (largo_baranda * 0.5 - 0.08))
			var abajo := Vector3(x + lado * 0.1, 0.0, punta * (medio + 0.4))
			_viga(st, arriba, abajo, Vector3(0.07, 0.11, 0.0), azar, _tono(azar, 0.3) * 0.85)
		var rampa := 0.8
		var pendiente := atan2(ALTO_TABLAS, rampa)
		for t: float in [0.18, 0.5, 0.82]:
			var z: float = punta * (medio + rampa * t)
			var y := ALTO_TABLAS * (1.0 - t) - 0.03
			var giro := Basis(Vector3.RIGHT, punta * pendiente) * Basis(Vector3.UP, PI * 0.5 + azar.randf_range(-0.04, 0.04))
			var xf := Transform3D(giro, Vector3(azar.randf_range(-0.06, 0.06), y, z))
			_tabla(st, xf, Vector3(0.24, 0.05, ANCHO_PUENTE - azar.randf_range(0.0, 0.3)), azar, _tono(azar, 0.2))


## Tono de cada pieza: gris gastado, marrón mojado o más clara; algunas con
## verde de musgo.
func _tono(azar: RandomNumberGenerator, musgo: float) -> Color:
	var tonos := [Color(0.86, 0.84, 0.8), Color(0.7, 0.66, 0.6), Color(0.95, 0.88, 0.78), Color(0.78, 0.78, 0.76)]
	var c: Color = tonos[azar.randi() % tonos.size()]
	c = c * azar.randf_range(0.85, 1.1)
	if azar.randf() < musgo:
		c = c.lerp(Color(0.55, 0.68, 0.42), azar.randf_range(0.25, 0.5))
	c.a = 1.0
	return c


## Un tablón entre dos puntos (grueso.x de ancho, grueso.y de alto).
func _viga(st: SurfaceTool, a: Vector3, b: Vector3, grueso: Vector3, azar: RandomNumberGenerator, color: Color) -> void:
	var largo := a.distance_to(b)
	var adelante := (b - a) / largo
	var arriba := Vector3.UP if absf(adelante.y) < 0.9 else Vector3.RIGHT
	var costado := arriba.cross(adelante).normalized()
	arriba = adelante.cross(costado).normalized()
	var base := Basis(costado, arriba, adelante) * Basis(Vector3.BACK, azar.randf_range(-0.05, 0.05))
	_tabla(st, Transform3D(base, (a + b) * 0.5), Vector3(grueso.x, grueso.y, largo), azar, color)


## Una caja con la textura de una sola tabla (elegida al azar) a lo largo de
## su eje Z, para que cada pieza parezca un tablón suelto y no un pedazo de piso.
func _tabla(st: SurfaceTool, xf: Transform3D, tamano: Vector3, azar: RandomNumberGenerator, color: Color) -> void:
	# En la textura hay unas 9 tablas por ancho, la primera junta en 62/1024
	# y una cada 115 píxeles.
	var u0 := (62.0 + 115.0 * azar.randi_range(0, 7)) / 1024.0 + 0.012
	var du := 115.0 / 1024.0 - 0.024
	var v0 := azar.randf()
	var h := tamano * 0.5
	var por_metro := 1.0 / METROS_TEXTURA
	st.set_color(color)
	# Cada cara: normal y sus cuatro esquinas en (eje u, eje v) de la cara.
	for cara in [
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.DOWN, Vector3.RIGHT, Vector3.BACK],
		[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.BACK],
		[Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP],
	]:
		var n: Vector3 = cara[0]
		var eu: Vector3 = cara[1]
		var ev: Vector3 = cara[2]
		var esquinas: Array[Vector3] = []
		var uvs: Array[Vector2] = []
		for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p := n * h + eu * h * s.x + ev * h * s.y
			esquinas.append(p)
			var pu := (eu * p).length() * signf(s.x)
			var pv := (ev * p).length() * signf(s.y)
			var ancho_u := (eu * h).length() * 2.0
			uvs.append(Vector2(u0 + du * (pu / ancho_u + 0.5), v0 + pv * por_metro))
		var orden := [0, 1, 2, 0, 2, 3]
		if (esquinas[1] - esquinas[0]).cross(esquinas[2] - esquinas[0]).dot(n) > 0.0:
			orden = [0, 2, 1, 0, 3, 2]
		st.set_normal((xf.basis * n).normalized())
		for i in orden:
			st.set_uv(uvs[i])
			st.add_vertex(xf * esquinas[i])


## Un tronco de la base al tope: 9 lados, radio irregular y un poco torcido,
## con musgo verde abajo y la punta cortada más clara.
func _tronco(
	st: SurfaceTool, base: Vector3, tope: Vector3, r0: float, r1: float, azar: RandomNumberGenerator,
	musgo_hasta: float, luz_punta := 1.0
) -> void:
	var lados := 9
	var anillos := 4
	var eje := (tope - base).normalized()
	var a := Vector3.RIGHT if absf(eje.x) < 0.9 else Vector3.BACK
	var c1 := eje.cross(a).normalized()
	var c2 := eje.cross(c1).normalized()
	var irregular: Array[float] = []
	for i in lados:
		irregular.append(azar.randf_range(0.88, 1.12))
	var tuerce := Vector3(azar.randf_range(-0.03, 0.03), 0.0, azar.randf_range(-0.03, 0.03))
	var tono := Color(0.85, 0.8, 0.74) * azar.randf_range(0.85, 1.05)
	var anillo := func(k: int) -> Array:
		var t := float(k) / anillos
		var centro := base.lerp(tope, t) + tuerce * sin(t * PI)
		var r := lerpf(r0, r1, t)
		var verde := clampf(1.0 - (centro.y - 0.05) / maxf(musgo_hasta, 0.01), 0.0, 1.0)
		var col := tono.lerp(Color(0.42, 0.55, 0.3), verde * 0.7)
		col.a = 1.0
		var puntos := []
		for i in lados + 1:
			var ang := TAU * i / lados
			var rr := r * irregular[i % lados]
			var normal := c1 * cos(ang) + c2 * sin(ang)
			puntos.append([centro + normal * rr, normal, Vector2(float(i) / lados, t * 2.0), col])
		return puntos
	var abajo: Array = anillo.call(0)
	for k in range(1, anillos + 1):
		var arriba: Array = anillo.call(k)
		for i in lados:
			var quad := [abajo[i], abajo[i + 1], arriba[i + 1], abajo[i], arriba[i + 1], arriba[i]]
			var n0: Vector3 = quad[0][1]
			if (quad[1][0] - quad[0][0]).cross(quad[2][0] - quad[0][0]).dot(n0) > 0.0:
				quad = [abajo[i], arriba[i + 1], abajo[i + 1], abajo[i], arriba[i], arriba[i + 1]]
			for v in quad:
				st.set_color(v[3])
				st.set_normal(v[1])
				st.set_uv(v[2])
				st.add_vertex(v[0])
		abajo = arriba
	# Punta cortada, más clara.
	var centro_tope: Vector3 = tope + tuerce * 0.0
	var claro := Color(1.15, 1.0, 0.8) * luz_punta
	for i in lados:
		var tri := [centro_tope, abajo[i][0], abajo[i + 1][0]]
		if (tri[1] - tri[0]).cross(tri[2] - tri[0]).dot(eje) > 0.0:
			tri = [centro_tope, abajo[i + 1][0], abajo[i][0]]
		for p in tri:
			st.set_color(claro)
			st.set_normal(eje)
			st.set_uv(Vector2(p.x, p.z))
			st.add_vertex(p)


## Las tablas se pisan: sin esto todos caminaban a la altura del suelo y la
## serpiente, que va pegada al piso, pasaba por debajo de las tablas. En las
## puntas tiene rampas cortas para subir sin tropezar.
func _piso_que_se_pisa() -> StaticBody3D:
	var alto := ALTO_TABLAS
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
