class_name Barco
extends Node3D
## Barco de escape: aparece en la orilla al vencer al gorila.
## Se sube solo si el jugador ya tiene el oro.
## Es una goleta chica de madera, con vela mayor y foque, cabina a popa y
## faroles en postes ("Mini Schooner Pirateship Sailboat" de Savy, CC-BY),
## como la de la referencia `7-playa-barco`. Queda de costado a 1 m de la
## orilla, amarrado con dos cabos a estacas en la arena. Una plancha de
## tablones (con baranda de soga) va de la arena a la borda: el jugador sube
## caminando y, arriba, aborda. Al zarpar se sueltan las amarras y la plancha,
## sin apoyo en la borda, cae al agua (con física). La proa mira hacia +X.
## (Antes fue un bote vikingo y, antes, un velero moderno.)

signal abordado(jugador: Jugador)
signal falta_oro

const MODELO := "res://assets/modelos/barco/goleta.glb"
## El archivo está en metros y el casco mide 5,7 m: a 1,5 queda de 8,6 m (11,7
## con el bauprés) y el mástil de 9,4 m.
const ESCALA := 1.5
## En el archivo: centro del casco donde es más ancho, y línea de flotación
## (la proa mira hacia -X).
const CENTRO_ORIGINAL := Vector3(-2.1, 0.4, 0.0)
## Cubierta (base de los barriles), borda y media manga en el archivo.
const CUBIERTA_ORIGINAL := 0.84
const BORDA_ORIGINAL := 1.0
const MANGA_ORIGINAL := 0.72
## El plano de agua que trae el archivo (sobra: el agua es la del nivel).
const AGUA_DEL_ARCHIVO := "Plane_001_18"
const MATERIAL_VELAS := "Material.002"
const MATERIAL_MADERA := "Material.001"
## Velas de lona gastada y madera oscura, como en la referencia.
const TINTE_VELAS := Color(0.9, 0.76, 0.58)
const TINTE_MADERA := Color(0.62, 0.5, 0.4)

const NIVEL_AGUA := -0.3
## Dónde queda el casco (en la flotación) respecto de este nodo, que está en la
## orilla: de costado, con la borda a 3,5 m del borde de la arena.
const POSICION_MODELO := Vector3(0.0, NIVEL_AGUA, -1.6)
const ALTO_CUBIERTA := (CUBIERTA_ORIGINAL - CENTRO_ORIGINAL.y) * ESCALA + NIVEL_AGUA
const ALTO_BORDA := (BORDA_ORIGINAL - CENTRO_ORIGINAL.y) * ESCALA + NIVEL_AGUA
const MANGA := MANGA_ORIGINAL * ESCALA

## Plancha: el pie apoya en la arena (+Z) y la punta, sobre la borda.
const PASARELA_DESDE := Vector3(0.0, 0.0, 4.9)
const PASARELA_HASTA := Vector3(0.0, ALTO_BORDA, POSICION_MODELO.z + MANGA)
const ANCHO_PLANCHA := 1.3
const GROSOR_PLANCHA := 0.08
## Cuánto pasa la plancha por encima de la borda, hacia la cubierta.
const VUELO_PLANCHA := 0.35
const ALTO_BARANDA := 0.95
## Capa del "lecho" bajo el agua donde termina la plancha al caer (solo la
## plancha lo toca: nadie más camina sobre el mar).
const CAPA_LECHO := 1 << 10
## El barco que zarpa arrastra la plancha (newtons) durante este tiempo (s).
const FUERZA_ARRASTRE := 700.0
const TIEMPO_ARRASTRE := 0.9

## Faroles en postes (respecto del casco): popa, mástil y proa.
const FAROLES := [Vector3(-5.0, 2.3, 0.0), Vector3(0.45, 3.4, 0.0), Vector3(3.7, 2.3, 0.0)]
## Amarras: de la borda (en el casco) a una estaca en la arena (en este nodo).
const AMARRAS := [
	[Vector3(3.2, 1.25, 0.5), Vector3(6.5, 0.0, 5.2)],
	[Vector3(-4.6, 1.3, 0.45), Vector3(-7.5, 0.0, 5.2)],
]

var asiento: Node3D
var pasarela: RigidBody3D
## Ya se fue: la plancha quedó suelta.
var zarpo := false
var _casco: Node3D
var _amarras: Array[Node3D] = []
var _avisado := false
var _tiempo := 0.0
## El límite de la isla que tenía el jugador antes de pisar la plancha.
var _limite_previo := INF
var _jugador_en_plancha: Jugador
## Cuánto falta para que la plancha se suelte del todo del barco que zarpa.
var _arrastre := 0.0


func _ready() -> void:
	_casco = Node3D.new()
	_casco.position = POSICION_MODELO
	add_child(_casco)
	# Si la isla ya lo cargó de fondo (al empezar la pelea), esto no espera.
	var recurso: PackedScene = (
		ResourceLoader.load_threaded_get(MODELO)
		if ResourceLoader.load_threaded_get_status(MODELO) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		else load(MODELO)
	)
	var modelo: Node3D = recurso.instantiate()
	modelo.scale = Vector3.ONE * ESCALA
	modelo.position = -CENTRO_ORIGINAL * ESCALA
	_preparar_modelo(modelo)
	# Media vuelta: la proa del archivo (-X) pasa a mirar hacia +X.
	var giro := Node3D.new()
	giro.rotation.y = PI
	giro.add_child(modelo)
	_casco.add_child(giro)

	for lugar in FAROLES:
		_farol(lugar)
	for amarra in AMARRAS:
		_amarra(amarra[0], amarra[1])
	_pasarela()

	asiento = Node3D.new()
	asiento.position = Vector3(-1.6, ALTO_CUBIERTA - NIVEL_AGUA, 0.0)
	_casco.add_child(asiento)

	# Arriba de la plancha y sobre la cubierta: ahí se aborda.
	var abordaje := Area3D.new()
	abordaje.name = "Abordaje"
	abordaje.collision_layer = Reglas.CAPA_RECOLECTABLES
	abordaje.collision_mask = Reglas.CAPA_JUGADOR
	abordaje.add_child(Fabrica.colision_caja(Vector3(2.0, 2.6, 2.4), Vector3(0.0, 1.2, 0.2)))
	abordaje.body_entered.connect(_al_abordar)
	add_child(abordaje)

	# La plancha (angosta: solo entre las barandas) y su pie en la arena.
	var subida := Area3D.new()
	subida.name = "Subida"
	subida.collision_layer = Reglas.CAPA_RECOLECTABLES
	subida.collision_mask = Reglas.CAPA_JUGADOR
	subida.add_child(Fabrica.colision_caja(Vector3(0.8, 3.0, 4.8), Vector3(0.0, 1.2, 3.3)))
	subida.body_entered.connect(_al_pisar_plancha)
	subida.body_exited.connect(_al_bajar_de_plancha)
	add_child(subida)


## Se mece un poco sobre las olas (con el jugador arriba, si ya subió). La
## plancha acompaña a la borda mientras el barco está amarrado.
func _physics_process(delta: float) -> void:
	_tiempo += delta
	_casco.rotation.x = sin(_tiempo * 0.9) * deg_to_rad(1.8)
	_casco.rotation.z = sin(_tiempo * 0.6 + 1.0) * deg_to_rad(0.8)
	_casco.position.y = POSICION_MODELO.y + sin(_tiempo * 1.1) * 0.06
	if not zarpo:
		_apoyar_plancha()
	elif _arrastre > 0.0:
		# Enganchada a la borda, el barco la arrastra hacia el agua hasta que
		# el pie pasa el borde de la arena y cae entera.
		_arrastre -= delta
		pasarela.apply_central_force(global_basis * Vector3(0.0, 0.0, -FUERZA_ARRASTRE))


## Zarpa: suelta las amarras y se aleja girando hacia mar abierto. La plancha
## se queda sin apoyo y cae.
func zarpar(segundos: float) -> Tween:
	zarpo = true
	for amarra in _amarras:
		amarra.queue_free()
	_amarras.clear()
	_soltar_plancha()
	var tween := create_tween()
	tween.tween_property(self, "global_position", global_position + Vector3(40.0, 0.0, -30.0), segundos)
	tween.parallel().tween_property(self, "rotation:y", rotation.y + deg_to_rad(35.0), segundos * 0.6)
	return tween


## Saca el agua del archivo y tiñe velas y madera.
func _preparar_modelo(modelo: Node3D) -> void:
	var agua := modelo.find_child(AGUA_DEL_ARCHIVO, true, false)
	if agua:
		agua.free()
	for malla: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			var original := malla.mesh.surface_get_material(i) as StandardMaterial3D
			if original == null:
				continue
			var tinte := Color.WHITE
			var entera := false
			if original.resource_name == MATERIAL_VELAS:
				tinte = TINTE_VELAS
				entera = true
			elif original.resource_name == MATERIAL_MADERA:
				tinte = TINTE_MADERA
			else:
				continue
			var material := original.duplicate() as StandardMaterial3D
			material.albedo_color = original.albedo_color * tinte
			if entera:
				# Las velas del archivo vienen agujereadas (rotas); las de la
				# referencia están gastadas pero enteras.
				material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			malla.set_surface_override_material(i, material)


## Un farol de vidrio con marco, colgado de un poste corto.
func _farol(lugar: Vector3) -> void:
	var madera := Color(0.25, 0.17, 0.1)
	var poste := Fabrica.caja(Vector3(0.07, 1.0, 0.07), madera, lugar + Vector3(0.0, -0.55, 0.0))
	_casco.add_child(poste)
	var brazo := Fabrica.caja(Vector3(0.3, 0.05, 0.05), madera, lugar + Vector3(0.12, -0.05, 0.0))
	_casco.add_child(brazo)
	var vidrio := Fabrica.caja(Vector3(0.16, 0.22, 0.16), Color(1.0, 0.7, 0.3), lugar + Vector3(0.24, -0.22, 0.0), 4.0)
	_casco.add_child(vidrio)
	var tapa := Fabrica.caja(Vector3(0.2, 0.04, 0.2), Color(0.12, 0.1, 0.08), lugar + Vector3(0.24, -0.09, 0.0))
	_casco.add_child(tapa)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.72, 0.4)
	luz.light_energy = 2.5
	luz.omni_range = 9.0
	luz.position = lugar + Vector3(0.24, -0.1, 0.0)
	_casco.add_child(luz)


## Un cabo de la borda a una estaca clavada en la arena.
func _amarra(en_el_casco: Vector3, en_la_arena: Vector3) -> void:
	var desde := POSICION_MODELO + en_el_casco
	var hasta := en_la_arena + Vector3(0.0, 0.35, 0.0)
	var cabo := Node3D.new()
	add_child(cabo)
	var estaca := Fabrica.caja(Vector3(0.1, 0.5, 0.1), Color(0.3, 0.2, 0.12), en_la_arena + Vector3(0.0, 0.2, 0.0))
	estaca.rotation.x = -0.25
	add_child(estaca)
	var largo := desde.distance_to(hasta)
	var soga := Fabrica.cilindro(0.025, largo, Color(0.55, 0.45, 0.3))
	cabo.add_child(soga)
	cabo.position = (desde + hasta) * 0.5
	cabo.look_at_from_position(cabo.position, hasta, Vector3.UP if absf((hasta - desde).normalized().y) < 0.9 else Vector3.RIGHT)
	soga.rotation.x = PI / 2.0
	_amarras.append(cabo)


## La plancha: tres tablones a lo largo sobre dos largueros, listones
## atravesados para no resbalar y baranda de soga en postes. El cuerpo gira en
## el pie (en la arena); mientras está amarrado lo mueve el código y, al zarpar,
## cae con física.
func _pasarela() -> void:
	var largo := _hasta_la_borda().length() + VUELO_PLANCHA
	pasarela = RigidBody3D.new()
	pasarela.name = "Pasarela"
	pasarela.collision_layer = Reglas.CAPA_MUNDO
	pasarela.collision_mask = Reglas.CAPA_MUNDO | CAPA_LECHO
	pasarela.mass = 60.0
	# Al caer resbala por el borde de la arena y queda flotando, frenada por el agua.
	pasarela.physics_material_override = PhysicsMaterial.new()
	pasarela.physics_material_override.friction = 0.25
	pasarela.linear_damp = 0.6
	pasarela.angular_damp = 1.5
	pasarela.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	pasarela.freeze = true
	pasarela.position = PASARELA_DESDE
	add_child(pasarela)

	var tablas := Fabrica.material_textura("tablas", 0.6)
	# Se mueve: la textura va pegada a la tabla, no al mundo.
	tablas.uv1_world_triplanar = false
	var oscura := Color(0.28, 0.19, 0.11)
	# La cara de arriba queda 2 cm sobre el pie: no hay escalón al subir.
	var arriba := 0.02
	var ancho_tablon := (ANCHO_PLANCHA - 0.04) / 3.0
	for i in 3:
		var x := (i - 1) * (ancho_tablon + 0.02)
		var tablon := Fabrica.caja(Vector3(ancho_tablon, 0.05, largo), Color.WHITE, Vector3(x, arriba - 0.025, -largo * 0.5))
		tablon.material_override = tablas
		pasarela.add_child(tablon)
	for lado in [-1.0, 1.0]:
		var larguero := Fabrica.caja(Vector3(0.08, 0.12, largo), oscura, Vector3(lado * (ANCHO_PLANCHA * 0.5 - 0.06), arriba - 0.11, -largo * 0.5))
		pasarela.add_child(larguero)
	for i in int((largo - 0.4) / 0.4):
		var liston := Fabrica.caja(Vector3(ANCHO_PLANCHA, 0.035, 0.06), oscura, Vector3(0.0, arriba + 0.017, -0.3 - i * 0.4))
		pasarela.add_child(liston)
	# Tope abajo de la punta: calza contra la borda, del lado de adentro.
	pasarela.add_child(Fabrica.caja(Vector3(ANCHO_PLANCHA, 0.1, 0.08), oscura, Vector3(0.0, arriba - 0.15, -largo + VUELO_PLANCHA * 0.5)))
	# Baranda: postes cada 1,2 m y una soga arriba, de los dos lados.
	var postes := maxi(2, int(largo / 1.2) + 1)
	for lado in [-1.0, 1.0]:
		var x: float = lado * (ANCHO_PLANCHA * 0.5 - 0.03)
		for i in postes:
			var z := -0.15 - (largo - VUELO_PLANCHA - 0.3) * i / (postes - 1)
			pasarela.add_child(Fabrica.caja(Vector3(0.05, ALTO_BARANDA, 0.05), oscura, Vector3(x, arriba + ALTO_BARANDA * 0.5, z)))
		var soga := Fabrica.cilindro(0.02, largo - VUELO_PLANCHA - 0.3, Color(0.55, 0.45, 0.3), Vector3(x, arriba + ALTO_BARANDA - 0.03, -0.15 - (largo - VUELO_PLANCHA - 0.3) * 0.5))
		soga.rotation.x = PI / 2.0
		pasarela.add_child(soga)

	# Colisión: el piso de la plancha y una pared invisible en cada baranda
	# (desde la plancha nadie se cae al mar).
	pasarela.add_child(Fabrica.colision_caja(Vector3(ANCHO_PLANCHA, GROSOR_PLANCHA, largo), Vector3(0.0, arriba - GROSOR_PLANCHA * 0.5, -largo * 0.5)))
	for lado in [-1.0, 1.0]:
		pasarela.add_child(Fabrica.colision_caja(Vector3(0.08, 1.2, largo), Vector3(lado * (ANCHO_PLANCHA * 0.5 + 0.04), arriba + 0.6, -largo * 0.5)))
	_apoyar_plancha()


## Del pie de la plancha al punto de la borda donde apoya (en este nodo), con
## el barco como está ahora (se mece).
func _hasta_la_borda() -> Vector3:
	var borda := Vector3(0.0, ALTO_BORDA - NIVEL_AGUA + GROSOR_PLANCHA, MANGA)
	if _casco:
		borda = to_local(_casco.global_transform * borda)
	else:
		borda += POSICION_MODELO
	return borda - PASARELA_DESDE


## Inclina la plancha para que su punta quede sobre la borda.
func _apoyar_plancha() -> void:
	if pasarela == null:
		return
	var hacia := _hasta_la_borda()
	pasarela.rotation = Vector3(atan2(hacia.y, -hacia.z), 0.0, 0.0)


## Sin el barco abajo, la plancha cae: la punta se va al agua y, arrastrada
## por el barco, resbala por el borde de la arena y queda flotando (sobre un
## lecho invisible apenas bajo la superficie).
func _soltar_plancha() -> void:
	_jugador_en_plancha = null
	var nivel := get_parent()
	var lecho := StaticBody3D.new()
	lecho.name = "LechoPlancha"
	lecho.collision_layer = CAPA_LECHO
	lecho.collision_mask = 0
	lecho.add_child(Fabrica.colision_caja(Vector3(30.0, 0.4, 30.0), Vector3(0.0, -0.2, -8.0)))
	nivel.add_child(lecho)
	lecho.global_transform = global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, NIVEL_AGUA - 0.03, 0.0))
	pasarela.reparent(nivel)
	# Amarrada, el pie está apenas enterrado (sin escalón al subir): se suelta
	# apoyado sobre la arena.
	pasarela.global_position += pasarela.global_transform.basis.y * 0.07
	pasarela.freeze = false
	_arrastre = TIEMPO_ARRASTRE
	# El barco, al irse, la arrastra un poco por la punta.
	var punta := pasarela.global_transform * Vector3(0.0, 0.0, -_hasta_la_borda().length())
	pasarela.apply_impulse(global_transform.basis * Vector3(0.0, -20.0, -25.0), punta - pasarela.global_position)


func _al_pisar_plancha(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable or zarpo:
		return
	if jugador.tiene_oro:
		# La plancha pasa el borde de la isla: arriba de ella no hay límite.
		if _jugador_en_plancha == null:
			_limite_previo = jugador.limite_radio
			jugador.limite_radio = INF
			_jugador_en_plancha = jugador
	elif not _avisado:
		_avisado = true
		falta_oro.emit()


func _al_bajar_de_plancha(cuerpo: Node3D) -> void:
	_avisado = false
	if cuerpo == _jugador_en_plancha:
		_jugador_en_plancha = null
		if (cuerpo as Jugador).controlable:
			(cuerpo as Jugador).limite_radio = _limite_previo


func _al_abordar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable or zarpo:
		return
	if jugador.tiene_oro:
		abordado.emit(jugador)
