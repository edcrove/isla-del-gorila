class_name ProyectilYeti
extends Area3D
## Lo que tira el yeti (la base es Coco, el coco del gorila). Tres tipos:
## - ESTACA de hielo: recta y rápida, a la altura del pecho. Se esquiva
##   agachándose, como los cocos. Si pega, saca un corazón.
## - ROCA: en arco hacia donde estaba el jugador; una sombra marca dónde cae.
##   Al caer rebota y rueda unos metros. Se esquiva corriéndose de costado. Si
##   pega, saca un corazón y empuja.
## - BOLA de nieve: en arco, lenta y grande. Al caer deja una mancha de nieve
##   que frena al que la pisa (no saca corazones). Se esquiva saliendo de ahí.

enum Tipo { ESTACA, ROCA, BOLA }

## La estaca vuela a esta altura sobre el piso del que tira: agachado, el
## jugador queda más bajo y le pasa por arriba (como el coco).
const ALTURA_ESTACA := 1.45
const VELOCIDAD_ESTACA := 15.0
## Lo rápido que baja la estaca desde la mano a su altura de vuelo (m/s).
const BAJADA_ESTACA := 14.0
## El bote de la roca al caer: alto y duración.
const ALTO_BOTE := 0.7
const TIEMPO_BOTE := 0.35
const ROCA_COLOR := "res://assets/texturas/rock_face_03/rock_face_03_diff_2k.jpg"
const ROCA_RELIEVE := "res://assets/texturas/rock_face_03/rock_face_03_nor_gl_2k.jpg"
const NIEVE_COLOR := "res://assets/texturas/snow_02/snow_02_diff_2k.jpg"
const NIEVE_RELIEVE := "res://assets/texturas/snow_02/snow_02_nor_gl_2k.jpg"
const HIELO := Color(0.72, 0.88, 1.0)
## Cuánto tardan en caer la roca y la bola (segundos de vuelo).
const VUELO_ROCA := 1.2
const VUELO_BOLA := 1.8
const RADIO_ROCA := 0.45
const RADIO_BOLA := 0.7
## Al caer, la roca pega a quien esté a esta distancia; después rueda.
const ALCANCE_CAIDA := 1.3
const RUEDA_METROS := 5.0
const RUEDA_VELOCIDAD := 6.0
const EMPUJE_ROCA := 6.0
## La mancha de nieve: radio, cuánto dura y cuánto frena (y por cuánto tiempo
## sigue frenado después de salir).
const RADIO_MANCHA := 2.2
const DURA_MANCHA := 5.0
const FRENO := 0.45
const SIGUE_FRENADO := 1.0
const DURACION := 4.0

var tipo := Tipo.ESTACA
var direccion := Vector3.FORWARD
## Para la roca y la bola: dónde cae.
var destino := Vector3.ZERO
## La altura del piso donde cae (la cima es plana).
var piso := 0.0

var _vida := DURACION
var _desde := Vector3.ZERO
var _tiempo := 0.0
var _rodando := 0.0
var _sombra: MeshInstance3D
var _cuerpo: Node3D
var _estela: CPUParticles3D
## La roca, al caer, da un bote antes de rodar.
var _bote := 0.0


func _ready() -> void:
	add_to_group("proyectiles_yeti")
	collision_layer = 0
	collision_mask = Reglas.CAPA_JUGADOR | (Reglas.CAPA_MUNDO if tipo == Tipo.ESTACA else 0)
	_desde = global_position
	add_child(Fabrica.colision_esfera(0.22 if tipo == Tipo.ESTACA else (RADIO_ROCA if tipo == Tipo.ROCA else RADIO_BOLA)))
	_cuerpo = cuerpo(tipo)
	add_child(_cuerpo)
	if tipo == Tipo.ESTACA:
		# La punta hacia donde vuela.
		_cuerpo.look_at(_cuerpo.global_position + direccion, Vector3.UP)
	_estela = _crear_estela()
	add_child(_estela)
	_sombra = _disco(0.3 if tipo == Tipo.ESTACA else (RADIO_BOLA if tipo == Tipo.BOLA else RADIO_ROCA) * 1.4, Color(0, 0, 0, 0.6))
	add_child(_sombra)
	body_entered.connect(_al_chocar)


func _physics_process(delta: float) -> void:
	_vida -= delta
	if _vida <= 0.0:
		queue_free()
		return
	match tipo:
		Tipo.ESTACA:
			global_position += direccion * VELOCIDAD_ESTACA * delta
			# Sale de la mano (más arriba) y baja enseguida a la altura del pecho.
			global_position.y = move_toward(global_position.y, piso + ALTURA_ESTACA, BAJADA_ESTACA * delta)
			_sombra.global_position = Vector3(global_position.x, piso + 0.03, global_position.z)
		Tipo.ROCA, Tipo.BOLA:
			if _rodando > 0.0:
				_rodar(delta)
				return
			_tiempo += delta
			var vuelo := VUELO_ROCA if tipo == Tipo.ROCA else VUELO_BOLA
			var t := minf(_tiempo / vuelo, 1.0)
			var plano := _desde.lerp(destino, t)
			# Parábola: sube y baja (más alta la bola, que es lenta).
			plano.y = lerpf(_desde.y, piso + (RADIO_ROCA if tipo == Tipo.ROCA else RADIO_BOLA), t) + sin(t * PI) * (3.0 if tipo == Tipo.ROCA else 4.5)
			global_position = plano
			_cuerpo.rotate_x(-6.0 * delta)
			# La sombra, en el lugar donde va a caer, crece mientras baja.
			_sombra.global_position = Vector3(destino.x, piso + 0.03, destino.z)
			_sombra.scale = Vector3.ONE * lerpf(0.5, 1.2, t)
			if t >= 1.0:
				_caer()


func _al_chocar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if tipo == Tipo.ESTACA:
		if jugador:
			jugador.recibir_danio(1, global_position - direccion)
		Sonido.efecto("coco", -4.0, 1.4)
		_trozos(global_position, 10, 0.12, _material_hielo(), 5.0)
		Efectos.impacto(get_parent(), global_position, HIELO, 12)
		queue_free()
	elif tipo == Tipo.ROCA and _rodando > 0.0 and jugador:
		jugador.recibir_danio(1, global_position, EMPUJE_ROCA)


func _caer() -> void:
	_estela.emitting = false
	var jugador := get_tree().get_first_node_in_group("jugador") as Jugador
	if tipo == Tipo.BOLA:
		Sonido.efecto("golpe", -6.0, 0.6)
		_polvo_de_nieve(Vector3(destino.x, piso + 0.3, destino.z), 2.2)
		_trozos(Vector3(destino.x, piso + 0.4, destino.z), 8, 0.22, _material_nieve(), 3.5)
		var mancha := ManchaDeNieve.new()
		get_parent().add_child(mancha)
		mancha.global_position = Vector3(destino.x, piso, destino.z)
		queue_free()
		return
	Sonido.efecto("golpe_suelo", -6.0, 1.3)
	_polvo_de_nieve(Vector3(destino.x, piso + 0.2, destino.z), 1.4)
	_bote = TIEMPO_BOTE
	if jugador and jugador.vivo and (jugador.global_position - global_position).length() <= ALCANCE_CAIDA + RADIO_ROCA:
		# Lo empuja hacia donde venía la roca (cae casi de arriba).
		jugador.recibir_danio(1, global_position - direccion, EMPUJE_ROCA)
	_sombra.visible = false
	_rodando = RUEDA_METROS
	direccion = ((destino - _desde) * Vector3(1, 0, 1)).normalized()


func _rodar(delta: float) -> void:
	var paso := minf(RUEDA_VELOCIDAD * delta, _rodando)
	_rodando -= paso
	global_position += direccion * paso
	# El bote: sube y vuelve a caer antes de seguir rodando.
	if _bote > 0.0:
		_bote = maxf(_bote - delta, 0.0)
		var t := 1.0 - _bote / TIEMPO_BOTE
		global_position.y = piso + RADIO_ROCA + sin(t * PI) * ALTO_BOTE
		if _bote == 0.0:
			_polvo_de_nieve(global_position - Vector3.UP * RADIO_ROCA, 0.8)
	_cuerpo.rotate_object_local(Vector3.RIGHT, paso / RADIO_ROCA)
	if _rodando <= 0.0:
		# Se parte en pedazos.
		Sonido.efecto("golpe", -8.0, 1.5)
		_trozos(global_position, 7, 0.16, _material_roca(), 3.0)
		Efectos.polvo(get_parent(), global_position - Vector3.UP * RADIO_ROCA, 0.8)
		queue_free()


## La forma de cada tiro (también la usa el yeti para tenerlo en la mano
## antes de soltarlo). La estaca apunta hacia -Z.
static func cuerpo(tipo_tiro: Tipo) -> Node3D:
	var nodo := Node3D.new()
	match tipo_tiro:
		Tipo.ESTACA:
			# Un cristal de seis caras, largo y en punta, con un alma más clara.
			for capa in 2:
				var cristal := MeshInstance3D.new()
				var prisma := CylinderMesh.new()
				prisma.radial_segments = 6
				prisma.rings = 1
				prisma.top_radius = 0.0
				# Grande, para que se lea al lado del yeti (choca igual: la
				# esfera de 0,22 m de la punta).
				prisma.bottom_radius = 0.2 if capa == 0 else 0.09
				prisma.height = 1.6 if capa == 0 else 1.15
				cristal.mesh = prisma
				cristal.material_override = _material_hielo(capa == 1)
				cristal.rotation.x = -PI * 0.5
				cristal.position.z = 0.1 if capa == 1 else 0.0
				nodo.add_child(cristal)
		Tipo.ROCA:
			var piedra := MeshInstance3D.new()
			piedra.mesh = _malla_abollada(RADIO_ROCA, 0.35, 7)
			piedra.material_override = _material_roca()
			piedra.scale = Vector3(1.0, 0.82, 1.1) * 1.3
			nodo.add_child(piedra)
		Tipo.BOLA:
			var bola := MeshInstance3D.new()
			bola.mesh = _malla_abollada(RADIO_BOLA, 0.12, 11)
			bola.material_override = _material_nieve()
			nodo.add_child(bola)
	return nodo


## Una esfera con el radio corrido por ruido (roca con caras, o bola de nieve
## apretada a mano).
static func _malla_abollada(radio: float, cuanto: float, semilla: int) -> ArrayMesh:
	var esfera := SphereMesh.new()
	esfera.radius = radio
	esfera.height = radio * 2.0
	esfera.radial_segments = 14
	esfera.rings = 8
	var ruido := FastNoiseLite.new()
	ruido.seed = semilla
	ruido.frequency = 2.2 / radio
	var datos := MeshDataTool.new()
	var plano := SurfaceTool.new()
	plano.create_from(esfera, 0)
	if cuanto > 0.2:
		plano.deindex()
	datos.create_from_surface(plano.commit(), 0)
	for i in datos.get_vertex_count():
		var v := datos.get_vertex(i)
		datos.set_vertex(i, v * (1.0 + ruido.get_noise_3dv(v) * cuanto))
	var forma := ArrayMesh.new()
	datos.commit_to_surface(forma)
	var caras := SurfaceTool.new()
	caras.create_from(forma, 0)
	caras.generate_normals()
	return caras.commit()


static func _material_hielo(alma := false) -> StandardMaterial3D:
	var hielo := StandardMaterial3D.new()
	hielo.albedo_color = Color(HIELO, 0.95 if alma else 0.5)
	hielo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hielo.roughness = 0.05
	hielo.metallic_specular = 1.0
	hielo.rim_enabled = true
	hielo.rim = 0.8
	hielo.emission_enabled = true
	hielo.emission = Color(0.35, 0.65, 1.0) if alma else Color(0.2, 0.45, 0.8)
	hielo.emission_energy_multiplier = 2.6 if alma else 1.3
	return hielo


static func _material_roca() -> StandardMaterial3D:
	var roca := StandardMaterial3D.new()
	roca.albedo_texture = load(ROCA_COLOR)
	roca.albedo_color = Color(0.75, 0.75, 0.8)
	roca.normal_enabled = true
	roca.normal_texture = load(ROCA_RELIEVE)
	roca.uv1_triplanar = true
	roca.uv1_scale = Vector3.ONE * 1.5
	roca.roughness = 0.9
	return roca


static func _material_nieve() -> StandardMaterial3D:
	var nieve := StandardMaterial3D.new()
	nieve.albedo_texture = load(NIEVE_COLOR)
	nieve.albedo_color = Color(1.05, 1.08, 1.15)
	nieve.normal_enabled = true
	nieve.normal_texture = load(NIEVE_RELIEVE)
	nieve.uv1_triplanar = true
	nieve.uv1_scale = Vector3.ONE * 2.0
	nieve.roughness = 0.85
	nieve.rim_enabled = true
	nieve.rim = 0.3
	return nieve


## La estela: brillitos de hielo, polvo de roca o copos que quedan atrás.
func _crear_estela() -> CPUParticles3D:
	var estela := CPUParticles3D.new()
	estela.local_coords = false
	estela.amount = 40 if tipo == Tipo.ESTACA else 24
	estela.lifetime = 0.35 if tipo == Tipo.ESTACA else 0.6
	estela.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	estela.emission_sphere_radius = 0.08 if tipo == Tipo.ESTACA else 0.3
	estela.initial_velocity_max = 0.3
	estela.gravity = Vector3(0, -0.5, 0)
	var malla := QuadMesh.new()
	malla.size = Vector2.ONE * (0.07 if tipo == Tipo.ESTACA else 0.16)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = Efectos._textura_bocanada()
	if tipo == Tipo.ESTACA:
		material.emission_enabled = true
		material.emission = Color(0.5, 0.8, 1.0)
		material.emission_energy_multiplier = 2.0
	malla.material = material
	estela.mesh = malla
	var color := Color(0.75, 0.9, 1.0) if tipo == Tipo.ESTACA else (Color(0.5, 0.48, 0.46) if tipo == Tipo.ROCA else Color(0.95, 0.97, 1.0))
	var degradado := Gradient.new()
	degradado.set_color(0, Color(color, 0.8))
	degradado.set_color(1, Color(color, 0.0))
	estela.color_ramp = degradado
	return estela


## Una nube de nieve en polvo (al caer la roca o reventar la bola).
func _polvo_de_nieve(lugar: Vector3, tamano: float) -> void:
	var p := Efectos._particulas(int(26 * tamano), 1.1, Color(0.92, 0.95, 1.0, 0.85), 0.5 * tamano, false, true)
	p.direction = Vector3.UP
	p.spread = 85.0
	p.initial_velocity_min = 0.8 * tamano
	p.initial_velocity_max = 2.6 * tamano
	p.gravity = Vector3(0, -0.6, 0)
	p.damping_min = 1.5
	p.damping_max = 2.5
	Efectos._lanzar(get_parent(), p, lugar)


## Pedazos que saltan y caen (astillas de hielo, trozos de roca o de nieve):
## cajitas con el mismo material, que vuelan en arco y se achican.
func _trozos(lugar: Vector3, cuantos: int, tamano: float, material: Material, fuerza: float) -> void:
	var padre := get_parent()
	if padre == null:
		return
	# Copia local: la roca se borra enseguida y la función de cada trozo la
	# leía después (Godot escribía "slot >= slot_max").
	var suelo := piso
	for i in cuantos:
		var trozo := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3(randf_range(0.5, 1.0), randf_range(0.5, 1.0), randf_range(0.8, 1.6)) * tamano
		trozo.mesh = caja
		trozo.material_override = material
		padre.add_child(trozo)
		trozo.global_position = lugar
		trozo.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
		var hacia := Vector3(randf_range(-1, 1), randf_range(0.4, 1.2), randf_range(-1, 1)).normalized() * fuerza * randf_range(0.5, 1.0)
		var dura := randf_range(0.5, 0.9)
		var tween := trozo.create_tween()
		tween.set_parallel(true)
		# Arco: sube con la velocidad inicial y cae con la gravedad.
		tween.tween_method(func(t: float) -> void:
			if is_instance_valid(trozo):
				trozo.global_position = lugar + hacia * t + Vector3.DOWN * 9.0 * t * t * 0.5
				trozo.global_position.y = maxf(trozo.global_position.y, suelo + 0.03)
		, 0.0, dura, dura)
		tween.tween_property(trozo, "rotation", trozo.rotation + Vector3(6, 4, 5), dura)
		tween.tween_property(trozo, "scale", Vector3.ZERO, 0.3).set_delay(dura)
		tween.chain().tween_callback(trozo.queue_free)


func _disco(radio: float, color: Color) -> MeshInstance3D:
	var disco := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = radio
	cilindro.bottom_radius = radio
	cilindro.height = 0.02
	disco.mesh = cilindro
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disco.material_override = material
	disco.top_level = true
	return disco


## La mancha de nieve que deja la bola: frena al jugador mientras la pisa (y
## un momento después) y se derrite sola.
class ManchaDeNieve:
	extends Area3D

	var _queda := DURA_MANCHA
	var _disco: MeshInstance3D

	func _ready() -> void:
		add_to_group("manchas_de_nieve")
		collision_layer = 0
		collision_mask = Reglas.CAPA_JUGADOR
		var forma := CollisionShape3D.new()
		forma.shape = _cilindro()
		add_child(forma)
		_disco = MeshInstance3D.new()
		var plano := CylinderMesh.new()
		plano.top_radius = RADIO_MANCHA
		plano.bottom_radius = RADIO_MANCHA
		plano.height = 0.06
		_disco.mesh = plano
		var nieve := StandardMaterial3D.new()
		nieve.albedo_color = Color(0.95, 0.97, 1.0, 0.95)
		nieve.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		nieve.roughness = 0.9
		_disco.material_override = nieve
		_disco.position.y = 0.03
		add_child(_disco)

	func _physics_process(delta: float) -> void:
		_queda -= delta
		for cuerpo in get_overlapping_bodies():
			if cuerpo is Jugador:
				(cuerpo as Jugador).frenar(FRENO, SIGUE_FRENADO)
		if _queda < 1.0:
			_disco.scale = Vector3(1.0, 1.0, 1.0) * maxf(_queda, 0.01)
		if _queda <= 0.0:
			queue_free()

	func _cilindro() -> CylinderShape3D:
		var forma := CylinderShape3D.new()
		forma.radius = RADIO_MANCHA
		forma.height = 2.0
		return forma
