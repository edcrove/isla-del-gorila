class_name Efectos
extends RefCounted
## Efectos visuales cortos: partículas de impacto, polvo, humo y sacudida de cámara.
## Se crean, se reproducen una vez y se borran solos.

const IMPACTO := Color(1.0, 0.85, 0.5)
const POLVO := Color(0.45, 0.38, 0.28)
const HUMO := Color(0.78, 0.78, 0.76, 0.45)
const ASTILLAS := Color(0.35, 0.24, 0.14)
const TIERRA_ROJA := Color(0.5, 0.26, 0.15, 0.7)
const AGUA := Color(0.82, 0.9, 0.95, 0.8)
const NIEVE := Color(0.92, 0.95, 1.0, 0.35)


## Chispazo donde pega un tiro o un machetazo.
static func impacto(padre: Node, punto: Vector3, color := IMPACTO, cantidad := 14) -> void:
	var p := _particulas(cantidad, 0.35, color, 0.06)
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -9.0, 0)
	_lanzar(padre, p, punto)


## Nube de tierra: animales que caen, cocos que revientan, golpes del gorila.
static func polvo(padre: Node, punto: Vector3, tamano := 1.0) -> void:
	var p := _particulas(int(18 * tamano), 0.9, POLVO, 0.5 * tamano, false, true)
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 0.6 * tamano
	p.initial_velocity_max = 2.0 * tamano
	p.gravity = Vector3(0, 0.3, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	_lanzar(padre, p, punto)


## Polvareda roja que levantan las ruedas de un vehículo: nubes grandes que
## se agrandan, quedan flotando atrás ("empuje": hacia dónde las tira la
## rueda) y tardan en asentarse.
static func polvareda(padre: Node, punto: Vector3, empuje: Vector3, tamano := 1.0, color := TIERRA_ROJA) -> void:
	var p := _particulas(int(10 * tamano) + 4, 2.6, color, 1.5 * tamano, false, true)
	p.explosiveness = 0.6
	p.direction = (empuje + Vector3.UP * 0.6).normalized()
	p.spread = 35.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.5 + empuje.length() * 0.3
	p.gravity = Vector3(0, 0.15, 0)
	p.damping_min = 1.5
	p.damping_max = 2.5
	var crece := Curve.new()
	crece.add_point(Vector2(0.0, 0.5))
	crece.add_point(Vector2(1.0, 2.6))
	p.scale_amount_curve = crece
	_lanzar(padre, p, punto)


## El golpe de alas del dragón: una nube baja que sale en anillo desde "punto"
## (de "radio" metros) hacia afuera, se agranda y tarda en asentarse.
static func soplido(padre: Node, punto: Vector3, radio: float, color := Color(0.4, 0.35, 0.3, 0.55)) -> void:
	var p := _particulas(70, 2.4, color, 2.6, false, true)
	p.explosiveness = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = radio
	p.emission_ring_inner_radius = radio * 0.6
	p.emission_ring_height = 0.6
	p.direction = Vector3.UP
	p.spread = 25.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.5
	p.radial_accel_min = 9.0
	p.radial_accel_max = 14.0
	p.gravity = Vector3(0, 0.2, 0)
	p.damping_min = 3.0
	p.damping_max = 4.0
	var crece := Curve.new()
	crece.max_value = 4.0
	crece.add_point(Vector2(0.0, 0.6))
	crece.add_point(Vector2(1.0, 3.2))
	p.scale_amount_curve = crece
	_lanzar(padre, p, punto + Vector3.UP * 0.8)


## Agua que salta: la estela de un barco o los pasos en el agua. Gotas que
## caen y un anillo de espuma que se abre sobre el agua ("alto": la altura del
## agua; "empuje": hacia dónde salen las gotas).
static func salpicadura(padre: Node, punto: Vector3, empuje: Vector3, tamano := 1.0) -> void:
	# Gotas redondas y suaves (cuadradas y de borde duro se veían como
	# cuadraditos blancos).
	var gotas := _particulas(int(14 * tamano) + 4, 0.7, AGUA, 0.16 * tamano, false, true)
	gotas.direction = (empuje + Vector3.UP * 1.5).normalized()
	gotas.spread = 30.0
	gotas.initial_velocity_min = 1.5 * tamano
	gotas.initial_velocity_max = 3.0 * tamano + empuje.length() * 0.2
	gotas.gravity = Vector3(0, -9.0, 0)
	_lanzar(padre, gotas, punto)
	onda(padre, punto, tamano)


## Un anillo de agua que se abre y se apaga, plano sobre el agua.
static func onda(padre: Node, punto: Vector3, tamano := 1.0) -> void:
	if padre == null or not padre.is_inside_tree():
		return
	var anillo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE
	anillo.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = _textura_anillo()
	mat.albedo_color = Color(0.85, 0.92, 0.95, 0.35)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	anillo.material_override = mat
	anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(anillo)
	anillo.global_position = punto + Vector3.UP * 0.03
	anillo.scale = Vector3.ONE * 0.3 * tamano
	var tween := anillo.create_tween().set_parallel()
	tween.tween_property(anillo, "scale", Vector3.ONE * 2.2 * tamano, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(mat, "albedo_color:a", 0.0, 1.1).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(anillo.queue_free)


static var _anillo: GradientTexture2D


static func _textura_anillo() -> GradientTexture2D:
	if _anillo == null:
		var degradado := Gradient.new()
		degradado.offsets = PackedFloat32Array([0.0, 0.62, 0.8, 0.92, 1.0])
		degradado.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)])
		_anillo = GradientTexture2D.new()
		_anillo.gradient = degradado
		_anillo.fill = GradientTexture2D.FILL_RADIAL
		_anillo.fill_from = Vector2(0.5, 0.5)
		_anillo.fill_to = Vector2(1.0, 0.5)
		_anillo.width = 128
		_anillo.height = 128
	return _anillo


## Un animal que cae muerto con su peso: primero se le doblan las patas y el
## cuerpo baja (más despacio cuanto más pesa), después se vence de costado
## acelerando, como cae algo pesado, golpea el piso (polvo y ruido sordo, y
## la cámara tiembla con los grandes) y rebota apenas antes de quedar quieto.
## "cuerpo" gira sobre su origen, a la altura del piso bajo el animal; "peso"
## va de 0 (un zorro) a 1 (un elefante). Antes caían de costado de golpe, en
## medio segundo y rebotando como un juguete.
static func desplomar(cuerpo: Node3D, peso: float, padre: Node, alzar := 0.0, en_el_agua := false) -> Tween:
	var caja := _caja_local(cuerpo)
	var alto := maxf(caja.end.y, 0.2)
	# Rueda sobre su eje largo (en algunos modelos es X, no Z).
	var largo_en_x := caja.size.x > caja.size.z * 1.15
	var rueda := "rotation:x" if largo_en_x else "rotation:z"
	var cabecea := "rotation:z" if largo_en_x else "rotation:x"
	var ancho := maxf(caja.size.z if largo_en_x else caja.size.x, 0.15)
	var giro_rueda: float = cuerpo.rotation.x if largo_en_x else cuerpo.rotation.z
	var giro_cabeceo: float = cuerpo.rotation.z if largo_en_x else cuerpo.rotation.x
	peso = clampf(peso, 0.0, 1.0)
	var lado := 1.0 if randf() < 0.5 else -1.0
	var dobla := lerpf(0.18, 0.55, peso)
	var cae := lerpf(0.3, 0.7, peso)
	var tumbado := giro_rueda + lado * deg_to_rad(lerpf(84.0, 78.0, peso))
	var tween := cuerpo.create_tween()
	# 1. Se le aflojan las patas: baja y cabecea hacia adelante.
	tween.tween_property(cuerpo, "position:y", cuerpo.position.y - alto * lerpf(0.12, 0.28, peso), dobla).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(cuerpo, cabecea, giro_cabeceo - 0.14, dobla).set_trans(Tween.TRANS_SINE)
	# 2. Se vence de costado, cada vez más rápido; de costado apoya el lomo,
	# así que el centro queda a medio ancho del piso.
	tween.tween_property(cuerpo, rueda, tumbado, cae).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(cuerpo, "position:y", cuerpo.position.y + ancho * 0.42 - alto * 0.12 + alzar, cae).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(cuerpo, cabecea, giro_cabeceo, cae)
	# 3. El golpe contra el piso y un rebote chico.
	tween.tween_callback(func() -> void:
		if not is_instance_valid(cuerpo) or not cuerpo.is_inside_tree():
			return
		if en_el_agua:
			salpicadura(padre, cuerpo.global_position, Vector3.ZERO, lerpf(0.8, 2.0, peso))
			Sonido.efecto("salpicon", lerpf(-8.0, 0.0, peso), lerpf(1.2, 0.8, peso))
		else:
			polvo(padre, cuerpo.global_position, lerpf(0.6, 2.2, peso))
			Sonido.efecto("golpe_suelo", lerpf(-10.0, 0.0, peso), lerpf(1.3, 0.6, peso))
		if peso > 0.5:
			sacudir(cuerpo, peso * 0.25, 0.3)
	)
	tween.tween_property(cuerpo, rueda, tumbado - lado * lerpf(0.12, 0.05, peso), lerpf(0.1, 0.16, peso)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(cuerpo, rueda, tumbado, lerpf(0.15, 0.3, peso)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tween


## La caja de las mallas debajo de "nodo", en su espacio.
static func _caja_local(nodo: Node3D) -> AABB:
	var caja := AABB()
	var primera := true
	var al_nodo := nodo.global_transform.affine_inverse()
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		var suya := al_nodo * malla.global_transform * malla.get_aabb()
		caja = suya if primera else caja.merge(suya)
		primera = false
	return caja


## Humo que sale del caño de la escopeta: bocanadas redondas y suaves que se
## agrandan, suben despacio y se desvanecen.
static func humo(padre: Node, punto: Vector3, direccion: Vector3) -> void:
	var p := _particulas(26, 1.6, HUMO, 0.3, false, true)
	p.explosiveness = 0.85
	p.direction = direccion
	p.spread = 14.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 3.2
	p.gravity = Vector3(0, 0.45, 0)
	p.damping_min = 2.5
	p.damping_max = 3.5
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.angular_velocity_min = -40.0
	p.angular_velocity_max = 40.0
	var crecer := Curve.new()
	crecer.max_value = 3.0
	crecer.add_point(Vector2(0.0, 0.35))
	crecer.add_point(Vector2(0.4, 1.4))
	crecer.add_point(Vector2(1.0, 2.6))
	p.scale_amount_curve = crecer
	_lanzar(padre, p, punto)


## Brillo al juntar una bala o un corazón.
static func brillo(padre: Node, punto: Vector3, color: Color) -> void:
	var p := _particulas(16, 0.5, color, 0.05, true)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.5
	p.gravity = Vector3(0, 1.5, 0)
	_lanzar(padre, p, punto)


## Sacude la cámara activa (si es la de seguimiento).
static func sacudir(nodo: Node, fuerza: float, segundos := 0.25) -> void:
	var camara := nodo.get_viewport().get_camera_3d()
	if camara is CamaraSeguimiento:
		(camara as CamaraSeguimiento).sacudir(fuerza, segundos)


## Mancha redonda que se esfuma hacia el borde (para que el humo y el polvo
## no se vean como cuadrados).
static func _textura_bocanada() -> GradientTexture2D:
	var degradado := Gradient.new()
	degradado.set_color(0, Color(1, 1, 1, 1))
	degradado.set_color(1, Color(1, 1, 1, 0))
	degradado.add_point(0.45, Color(1, 1, 1, 0.55))
	var bocanada := GradientTexture2D.new()
	bocanada.gradient = degradado
	bocanada.fill = GradientTexture2D.FILL_RADIAL
	bocanada.fill_from = Vector2(0.5, 0.5)
	bocanada.fill_to = Vector2(0.5, 0.0)
	bocanada.width = 64
	bocanada.height = 64
	return bocanada


static func _particulas(
	cantidad: int, vida: float, color: Color, tamano: float, brilla := false, suave := false
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = maxi(cantidad, 1)
	p.lifetime = vida
	var malla := QuadMesh.new()
	malla.size = Vector2.ONE * tamano
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	# Sin esto el tamaño al azar y el crecimiento de cada partícula no se ven.
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	if suave:
		mat.albedo_texture = _textura_bocanada()
	if brilla:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 3.0
	malla.material = mat
	p.mesh = malla
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	var degradado := Gradient.new()
	degradado.set_color(0, color)
	degradado.set_color(1, Color(color, 0.0))
	p.color_ramp = degradado
	return p


static func _lanzar(padre: Node, p: CPUParticles3D, punto: Vector3) -> void:
	if padre == null or not padre.is_inside_tree():
		return
	padre.add_child(p)
	p.global_position = punto
	p.emitting = true
	p.get_tree().create_timer(p.lifetime + 0.2, false).timeout.connect(p.queue_free)
