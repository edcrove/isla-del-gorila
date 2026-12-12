extends NivelAbierto
## Nivel 6: el Ártico (PLAN_NIVEL_6.md). El hidroavión del bosque amerriza en
## un fiordo. Es de noche, con aurora boreal y luna: la costa de témpanos
## (zorros árticos), la tundra (una manada de bueyes almizcleros), la bahía de
## hielo fino (págalos de a dos; si el jugador se queda quieto, el hielo se
## raja y se rompe), el acantilado de hielo que se trepa (arriba, balas) y la
## bahía de la morsa. Con el tesoro, los perros del trineo se paran y el
## trineo lleva a la isla volcánica (nivel 7).

const BAHIA := Vector3(0.0, 0.0, -56.0)
const RADIO_BAHIA := 23.0
const NIVEL_AGUA := -0.9
## El hielo fino: el tramo y cuánto aguanta quieto (se raja y se rompe).
const TRAMO_HIELO_FINO := 5
const RAJA := 1.5
const ROMPE := 3.2
const ACANTILADO := [6, 0.5, 5.0]
const ALTO_ACANTILADO := 5.0
const TEXTURA_NIEVE := "res://assets/texturas/snow_02/snow_02_%s_4k.jpg"
const TEXTURA_HIELO := "res://assets/texturas/ice004/ice004_%s_2k.jpg"
const BLOQUES_BAHIA := [Vector3(-11.0, 0.0, -48.0), Vector3(12.0, 0.0, -46.0), Vector3(-6.0, 0.0, -66.0), Vector3(9.0, 0.0, -64.0)]

var _hielo: StandardMaterial3D
var _material_roca: StandardMaterial3D
var _quieto := 0.0
var _ultimo_firme := Vector3.ZERO
var _grieta: MeshInstance3D
var _aurora: Node3D
## Con el trineo andando, los perros corren a su ritmo (ver _process).
var _perros_corriendo := false
var _soga: Node3D


func _configurar() -> void:
	nombre_nivel = "artico"
	nivel_siguiente = "volcan"
	sendero = [
		Vector3(0.0, 0.0, 250.0),  # 0: el muelle del fiordo
		Vector3(0.0, 0.0, 228.0),  # 1: empiezan los témpanos
		Vector3(10.0, 0.0, 196.0),
		Vector3(-6.0, 0.0, 164.0),  # 3: la tundra
		Vector3(4.0, 0.0, 124.0),
		Vector3(-2.0, 0.0, 88.0),  # 5: la bahía de hielo fino
		Vector3(2.0, 0.0, 50.0),  # 6: el acantilado de hielo
		Vector3(0.0, 0.0, 14.0),  # 7: arriba
		Vector3(0.0, 0.0, -33.0),  # 8: entrada a la bahía de la morsa
	]
	anchos = [24.0, 16.0, 14.0, 22.0, 22.0, 16.0, 10.0, 14.0, 12.0]
	arena = BAHIA
	radio_arena = RADIO_BAHIA
	# Al norte, hasta donde termina la salida del trineo (antes, los últimos
	# metros iban sobre el vacío).
	terreno_desde = Vector2(-90.0, -180.0)
	terreno_hasta = Vector2(90.0, 280.0)
	semilla = 66
	relieve_camino = 0.2
	relieve_afuera = 2.0
	suelo = {
		"fondo": {"textura": TEXTURA_NIEVE, "tinte": Color(0.92, 0.95, 1.05), "tinte_2": Color(0.8, 0.85, 0.95), "metros": 5.0},
		"camino": {"textura": TEXTURA_NIEVE, "tinte": Color(0.78, 0.8, 0.86), "metros": 3.0},
		"extra": {"textura": TEXTURA_HIELO, "tinte": Color(0.55, 0.78, 0.95), "metros": 4.0},
		"grietas": 0.5,
		"rugosidad_extra": 0.15,
	}
	# Noche despejada: luna azul, aurora verde y violeta (ver _crear_aurora).
	cielo = {
		"arriba": Color(0.02, 0.04, 0.1), "horizonte": Color(0.08, 0.16, 0.22),
		"suelo_horizonte": Color(0.1, 0.14, 0.2), "suelo_abajo": Color(0.03, 0.04, 0.07),
		"sol": Color(0.65, 0.75, 1.0), "energia_sol": 0.55, "giro_sol": Vector3(-35.0, 140.0, 0.0),
		"ambiente": 0.75, "niebla": Color(0.15, 0.25, 0.32), "densidad_niebla": 0.003,
		"niebla_volumetrica": 0.002, "exposicion": 1.35, "sol_tamano": 2.0,
	}
	# 19 animales: 6 zorros (4 en los témpanos, 2 arriba del acantilado), 6
	# bueyes en la tundra y 6 págalos de a dos; uno más al entrar a la bahía.
	animales = [
		["zorro", 1, 0.5, 6.0], ["zorro", 1, 0.8, -6.0], ["zorro", 2, 0.4, 5.0], ["zorro", 2, 0.75, -5.0],
		["buey", 3, 0.55, 9.0, 6, 3.0],
		["zorro", 7, 0.4, 4.0], ["zorro", 7, 0.7, -4.0],
	]
	aves = [
		["pagalo", 5, 0.3, 8.0], ["pagalo", 5, 0.35, 9.0], ["pagalo", 5, 0.7, 8.0], ["pagalo", 5, 0.75, 9.0],
		["pagalo", 6, 0.6, 10.0], ["pagalo", 6, 0.65, 11.0],
	]
	# Tiros (6 + 18 + 6 = 30) / balas (18 + 3 arriba = 21) = 1,43, meta 1,4 a 1,6.
	# 10 pilas (30 balas, lo que piden los animales del camino; antes 18).
	pilas_de_balas = [[0, 0.5], [1, 0.2], [1, 0.7], [2, 0.9], [3, 0.2], [3, 0.7], [4, 0.6], [5, 0.9], [6, 0.3], [7, 0.2]]
	lugares_de_corazones = [[0, 0.6], [3, 0.1], [5, 0.1], [7, 0.6]]
	especie_jefe = "morsa"
	nombre_jefe = "Morsa gigante"
	lugar_jefe = BAHIA + Vector3(0.0, 0.0, -8.0)
	vehiculo = "trineo"
	lugar_vehiculo = BAHIA + Vector3(-5.0, 0.0, -RADIO_BAHIA - 2.5)
	ruta_vehiculo = [Vector3(-8.0, 0.0, -100.0), Vector3(-22.0, 0.0, -128.0), Vector3(-34.0, 0.0, -170.0)]
	aviso_inicio = "Llegaste al Ártico. No te quedes quieto sobre el hielo fino"
	aviso_jefe = "¡La morsa! Correte cuando se arrastra; si se levanta, alejate: cae y parte el hielo"
	aviso_vencido = "¡Venciste a la morsa! Agarrá el tesoro del hielo"
	aviso_cofre = "¡Tenés el tesoro! Los perros del trineo se pararon: subite"
	aviso_falta_oro = "Primero vencé a la morsa y agarrá el tesoro"
	arma_secundaria = "arpon"
	# En la pelea se reponen balas y corazones (con menos, el bot de siempre
	# llegaba sin balas a la mitad de la pelea).
	espera_reponer_corazon = 26.0
	espera_reponer_balas = 3.0
	balas_por_reposicion = 5
	balas_arena_minimo = 9
	segundos_salida = 7.0


func _relieve(x: float, z: float, afuera: float, h: float) -> float:
	# Los acantilados del fiordo, altos a los costados de la llegada.
	if z > 200.0:
		h += smoothstep(3.0, 20.0, afuera) * 14.0
	# Arriba del acantilado de hielo el terreno sube.
	h += smoothstep(sendero[6].z + 6.0, sendero[7].z - 6.0, z) * ALTO_ACANTILADO
	# Fuera de la tundra y de la bahía, colinas de nieve.
	h += smoothstep(5.0, 30.0, afuera) * 4.0 * (0.5 + 0.5 * _ruido.get_noise_2d(x * 0.15, z * 0.15))
	# Los témpanos: agua negra entre placas, fuera del paso.
	if _en_tempanos(z) and afuera > 0.5:
		var placa := _ruido.get_noise_2d(x * 0.12, z * 0.12)
		h = lerpf(h, NIVEL_AGUA - 0.4, smoothstep(0.05, -0.1, placa))
	return h


func _en_tempanos(z: float) -> bool:
	return z < sendero[1].z + 6.0 and z > sendero[3].z


## El hielo azul de la bahía de hielo fino y de la bahía de la morsa.
func _marca_extra(x: float, z: float) -> float:
	var al_bahia := Vector2(x - BAHIA.x, z - BAHIA.z).length()
	var fino := 1.0 - smoothstep(6.0, 16.0, absf(z - sendero[5].lerp(sendero[6], 0.5).z))
	return maxf(1.0 - smoothstep(RADIO_BAHIA - 2.0, RADIO_BAHIA + 4.0, al_bahia), fino)


## El hielo fino: quieto más de RAJA segundos se raja (aparece la grieta) y a
## los ROMPE se rompe: un corazón y vuelve al último lugar firme.
func _cada_cuadro(delta: float, lugar: Vector3) -> void:
	_aurora.position = Vector3(lugar.x * 0.5, 0.0, lugar.z)
	var en_sendero := _sobre_el_sendero(lugar.x, lugar.z)
	# Muerto no cuenta (antes, quieto en el hielo, a los 3,2 s el cuerpo saltaba
	# a tierra firme con el cartel de derrota en pantalla).
	var sobre_fino: bool = en_sendero["tramo"] == TRAMO_HIELO_FINO and not _jugador.trepando and _jugador.vivo
	if not sobre_fino:
		_quieto = 0.0
		_grieta.visible = false
		if _jugador.is_on_floor():
			_ultimo_firme = lugar
		return
	if Vector2(_jugador.velocity.x, _jugador.velocity.z).length() > 0.5:
		_quieto = 0.0
		_grieta.visible = false
		return
	_quieto += delta
	if _quieto > RAJA and not _grieta.visible:
		_grieta.visible = true
		_grieta.global_position = Vector3(lugar.x, altura(lugar.x, lugar.z) + 0.03, lugar.z)
		Sonido.efecto("golpe_suelo", -6.0, 1.8)
	if _quieto > ROMPE:
		_quieto = 0.0
		_grieta.visible = false
		Efectos.impacto(self, lugar, Color(0.7, 0.85, 1.0), 24)
		Sonido.efecto("chorro", -2.0, 0.8)
		_jugador.recibir_danio(1, lugar)
		var vuelve := _ultimo_firme if _ultimo_firme != Vector3.ZERO else sendero[TRAMO_HIELO_FINO]
		vuelve.y = altura(vuelve.x, vuelve.z)
		_jugador.global_position = vuelve + Vector3.UP * 0.5
		_jugador.velocity = Vector3.ZERO


func _al_crear_animal(animal: Animal, _datos: Array) -> void:
	if animal.especie == "buey":
		animal.casa = animal.global_position
		animal.correa = 18.0


func _crear_paisaje() -> void:
	_hielo = _material_textura("ice004", 3.0, Color(0.7, 0.88, 1.0))
	_hielo.roughness = 0.12
	_material_roca = _material_textura("rock_face_03", 4.0, Color(0.45, 0.47, 0.52))
	_crear_agua()
	_crear_aurora()
	_crear_fiordo()
	_crear_tempanos()
	_crear_tundra()
	_crear_hielo_fino()
	_crear_acantilado()
	_crear_bahia()
	_crear_perros()


func _crear_agua() -> void:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.05
	var textura := NoiseTexture2D.new()
	textura.noise = ruido
	textura.seamless = true
	var relieve := NoiseTexture2D.new()
	relieve.noise = ruido
	relieve.seamless = true
	relieve.as_normal_map = true
	var agua := ShaderMaterial.new()
	agua.shader = load("res://shaders/agua.gdshader")
	agua.set_shader_parameter("es_rio", true)
	agua.set_shader_parameter("color_hondo", Color(0.0, 0.02, 0.04))
	agua.set_shader_parameter("color_orilla", Color(0.02, 0.06, 0.1))
	agua.set_shader_parameter("color_destello", Color(0.3, 0.5, 0.6))
	agua.set_shader_parameter("ruido", textura)
	agua.set_shader_parameter("ruido_relieve", relieve)
	var plano := PlaneMesh.new()
	plano.size = Vector2(terreno_hasta.x - terreno_desde.x, terreno_hasta.y - terreno_desde.y)
	var mar := MeshInstance3D.new()
	mar.name = "Mar"
	mar.mesh = plano
	mar.material_override = agua
	mar.position = Vector3((terreno_desde.x + terreno_hasta.x) * 0.5, NIVEL_AGUA, (terreno_desde.y + terreno_hasta.y) * 0.5)
	add_child(mar)


## La aurora boreal: cortinas de luz verde y violeta que ondulan, lejos.
func _crear_aurora() -> void:
	var sombreador := Shader.new()
	sombreador.code = """shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
uniform vec3 verde : source_color = vec3(0.15, 1.0, 0.45);
uniform vec3 violeta : source_color = vec3(0.6, 0.25, 1.0);
void fragment() {
	float x = UV.x * 9.0 + TIME * 0.05;
	float ondas = 0.5 + 0.5 * sin(x * 3.1 + sin(x * 1.7 + TIME * 0.2) * 2.0);
	float rayos = 0.6 + 0.4 * sin(UV.x * 140.0 + sin(UV.x * 20.0 + TIME * 0.4) * 3.0);
	float alto = smoothstep(0.0, 0.25, UV.y) * (1.0 - smoothstep(0.35, 1.0, UV.y));
	vec3 color = mix(verde, violeta, smoothstep(0.45, 0.95, UV.y));
	ALBEDO = color * ondas * rayos * alto * 0.9;
}"""
	var material := ShaderMaterial.new()
	material.shader = sombreador
	# Las cortinas siguen al jugador de lejos (siempre adelante, al norte).
	_aurora = Node3D.new()
	add_child(_aurora)
	for i in 3:
		var cortina := MeshInstance3D.new()
		var lamina := QuadMesh.new()
		lamina.size = Vector2(420.0, 90.0)
		lamina.subdivide_width = 40
		cortina.mesh = lamina
		cortina.material_override = material
		cortina.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cortina.position = Vector3(-40.0 + i * 50.0, 60.0 + i * 12.0, -150.0 - i * 30.0)
		cortina.rotation = Vector3(-0.35, 0.25 * (i - 1), 0.0)
		_aurora.add_child(cortina)


## El fiordo: el muelle de madera con faroles (de noche sí) y el hidroavión
## del bosque amarrado.
func _crear_fiordo() -> void:
	var tablas := _material_textura("weathered_planks", 1.2)
	var muelle := StaticBody3D.new()
	muelle.collision_layer = Reglas.CAPA_MUNDO
	add_child(muelle)
	muelle.global_position = Vector3(-6.0, altura(-6.0, 254.0) + 0.1, 254.0)
	var piso := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(2.4, 0.15, 14.0)
	piso.mesh = caja
	piso.material_override = tablas
	muelle.add_child(piso)
	muelle.add_child(Fabrica.colision_caja(Vector3(2.4, 0.3, 14.0)))
	for z in [-6.0, 0.0, 6.0]:
		_farol(muelle.global_position + Vector3(1.4, 0.0, z))
	var avion := VehiculoSalida.new()
	avion.name = "HidroavionLlegada"
	avion.nombre = "hidroavion"
	avion.con_subida = false
	add_child(avion)
	avion.global_position = Vector3(-14.0, NIVEL_AGUA - 0.15, 256.0)
	avion.rotation.y = 0.9
	# Rocas oscuras con nieve en los acantilados.
	for i in 14:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var lugar := Vector3(lado * _azar.randf_range(14.0, 22.0), 0.0, _azar.randf_range(205.0, 262.0))
		lugar.y = altura(lugar.x, lugar.z) + 1.0
		_roca(lugar, Vector3(5.0, 6.0, 5.0) * _azar.randf_range(0.7, 1.3), _material_roca)


## Un farol de aceite en un poste, con luz cálida (de noche).
func _farol(lugar: Vector3) -> void:
	add_child(Fabrica.cilindro(0.05, 1.8, Color(0.3, 0.22, 0.15), lugar + Vector3.UP * 0.9))
	var vidrio := Fabrica.esfera(0.13, Color(1.0, 0.75, 0.35), lugar + Vector3.UP * 1.85, 3.0)
	add_child(vidrio)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.7, 0.35)
	luz.light_energy = 1.6
	luz.omni_range = 9.0
	luz.position = lugar + Vector3.UP * 1.9
	add_child(luz)


## Los témpanos: placas de hielo planas que asoman del agua a los costados
## del camino (el camino va por las más firmes).
func _crear_tempanos() -> void:
	for i in 28:
		var tramo := 1 + i % 2
		var lado := 1.0 if i % 2 == 0 else -1.0
		var lugar := _al_costado(tramo, _azar.randf(), lado * _azar.randf_range(9.0, 22.0))
		var placa := MeshInstance3D.new()
		placa.mesh = _malla_de_roca(i % 6)
		placa.material_override = _hielo
		placa.scale = Vector3(_azar.randf_range(3.0, 6.0), 0.5, _azar.randf_range(3.0, 6.0))
		placa.position = Vector3(lugar.x, NIVEL_AGUA + 0.1, lugar.z)
		placa.rotation.y = _azar.randf() * TAU
		add_child(placa)
	# Bloques de hielo sueltos junto al camino (donde se esconden los zorros).
	for i in 10:
		var lugar := _al_costado(1 + i % 2, _azar.randf(), (1.0 if i % 2 == 0 else -1.0) * _azar.randf_range(4.0, 7.0))
		lugar.y = altura(lugar.x, lugar.z) + 0.5
		_roca(lugar, Vector3(1.6, 1.4, 1.4), _hielo)


## La tundra: rocas bajas con musgo y nieve.
func _crear_tundra() -> void:
	var musgo := _material_textura("mossy_stone_wall", 1.5, Color(0.6, 0.66, 0.62))
	for i in 22:
		var lugar := _al_costado(3 + i % 2, _azar.randf(), (1.0 if i % 2 == 0 else -1.0) * _azar.randf_range(6.0, 18.0))
		lugar.y = altura(lugar.x, lugar.z) + 0.3
		_roca(lugar, Vector3(1.4, 0.8, 1.2) * _azar.randf_range(0.7, 1.6), musgo)


## Las grietas que aparecen cuando el hielo fino se raja, y unos agujeros de
## agua negra a los costados.
func _crear_hielo_fino() -> void:
	_grieta = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 1.3
	disco.bottom_radius = 1.3
	disco.height = 0.01
	_grieta.mesh = disco
	var blanco := StandardMaterial3D.new()
	blanco.albedo_color = Color(0.95, 0.97, 1.0, 0.85)
	blanco.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blanco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_grieta.material_override = blanco
	_grieta.visible = false
	add_child(_grieta)
	var negro := Fabrica.material(Color(0.0, 0.02, 0.04))
	negro.roughness = 0.05
	for i in 8:
		var lugar := _al_costado(TRAMO_HIELO_FINO, _azar.randf_range(0.1, 0.9), (1.0 if i % 2 == 0 else -1.0) * _azar.randf_range(4.0, 7.0))
		var agujero := MeshInstance3D.new()
		var tapa := CylinderMesh.new()
		tapa.top_radius = _azar.randf_range(0.8, 1.6)
		tapa.bottom_radius = tapa.top_radius
		tapa.height = 0.01
		agujero.mesh = tapa
		agujero.material_override = negro
		agujero.position = Vector3(lugar.x, altura(lugar.x, lugar.z) + 0.02, lugar.z)
		add_child(agujero)


## El acantilado de hielo azul que se trepa, con tres cartuchos arriba.
func _crear_acantilado() -> void:
	var tramo: int = ACANTILADO[0]
	var pie := _al_costado(tramo, ACANTILADO[1], ACANTILADO[2])
	var afuera := (pie - sendero[tramo].lerp(sendero[tramo + 1], ACANTILADO[1])) * Vector3(1, 0, 1)
	afuera = afuera.normalized()
	pie.y = altura(pie.x, pie.z)
	var roca := RocaTrepable.new()
	roca.name = "AcantiladoHielo"
	add_child(roca)
	roca.look_at_from_position(pie, pie + afuera, Vector3.UP)
	roca.armar(9.0, 6.0, ALTO_ACANTILADO, 5.0, _hielo)
	_obstaculos.append(Vector4(pie.x + afuera.x * 2.5, pie.z + afuera.z * 2.5, 4.5, 0.0))
	var arriba := pie + afuera * 2.5 + Vector3.UP * ALTO_ACANTILADO
	for j in balas_por_pila:
		var objeto := Recolectable.new()
		objeto.tipo = Recolectable.Tipo.BALA
		objeto.add_to_group("balas_nivel")
		add_child(objeto)
		objeto.global_position = arriba + Vector3(cos(TAU * j / balas_por_pila), 0.0, sin(TAU * j / balas_por_pila)) * 0.45
	# Paredes de hielo a los costados del camino que sube.
	for i in 10:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var lugar := _al_costado(6, (i / 2 + 0.5) / 5.0, lado * _azar.randf_range(7.0, 10.0))
		lugar.y = altura(lugar.x, lugar.z) + 2.5
		_roca(lugar, Vector3(4.0, 7.0, 4.0), _hielo)


## La bahía de la morsa: bloques de hielo altos (la cobertura) y agujeros.
func _crear_bahia() -> void:
	for lugar: Vector3 in BLOQUES_BAHIA:
		var donde := lugar
		donde.y = altura(donde.x, donde.z) + 0.8
		_roca(donde, Vector3(2.6, 2.2, 2.2), _hielo)
	var negro := Fabrica.material(Color(0.0, 0.02, 0.04))
	negro.roughness = 0.05
	for i in 5:
		var angulo := TAU * i / 5.0 + 0.4
		var lugar := BAHIA + Vector3(cos(angulo), 0.0, sin(angulo)) * (RADIO_BAHIA * 0.6)
		var agujero := MeshInstance3D.new()
		var tapa := CylinderMesh.new()
		tapa.top_radius = 1.6
		tapa.bottom_radius = 1.6
		tapa.height = 0.01
		agujero.mesh = tapa
		agujero.material_override = negro
		agujero.position = Vector3(lugar.x, altura(lugar.x, lugar.z) + 0.02, lugar.z)
		add_child(agujero)


## Los seis perros del trineo, en fila delante de él (ver ModeloSabana, "perro").
## Echados hasta que hay tesoro; entonces se paran.
func _crear_perros() -> void:
	var adelante := (lugar_vehiculo - BAHIA) * Vector3(1, 0, 1)
	adelante = adelante.normalized()
	var costado := adelante.cross(Vector3.UP)
	for i in 6:
		var fila := i / 2
		var lado := -1.0 if i % 2 == 0 else 1.0
		var lugar := lugar_vehiculo + adelante * (3.2 + fila * 1.5) + costado * lado * 0.5
		lugar.y = altura(lugar.x, lugar.z)
		var perro := ModeloSabana.new()
		perro.name = "Perro%d" % i
		add_child(perro)
		perro.armar("perro", 0.0)
		perro.global_position = lugar
		perro.rotation.y = Fabrica.angulo_hacia(adelante)
		perro.add_to_group("perros")
	# El tiro: una soga de los perros al trineo.
	var soga := Fabrica.cilindro(0.02, 6.5, Color(0.6, 0.15, 0.1), lugar_vehiculo + adelante * 4.5 + Vector3.UP * (altura(lugar_vehiculo.x, lugar_vehiculo.z) + 0.4))
	soga.rotation.y = Fabrica.angulo_hacia(adelante)
	soga.rotation.x = PI / 2.0
	add_child(soga)
	_soga = soga
	for lado in [-1.0, 1.0]:
		_farol(lugar_vehiculo + costado * lado * 1.6 + Vector3.UP * altura(lugar_vehiculo.x, lugar_vehiculo.z))


## Con el tesoro los perros se paran y ladran; al irse el trineo, corren
## delante de él.
func _al_abrir_cofre() -> void:
	super._al_abrir_cofre()
	for perro in get_tree().get_nodes_in_group("perros"):
		(perro as ModeloSabana).preparar(true, 0.6)


func _victoria(jugador: Jugador) -> void:
	super._victoria(jugador)
	for perro in get_tree().get_nodes_in_group("perros"):
		var nodo := perro as ModeloSabana
		nodo.preparar(false)
		nodo.reparent(_vehiculo, true)
	# La soga se va con el trineo (antes quedaba tirada en la nieve).
	if is_instance_valid(_soga):
		_soga.reparent(_vehiculo, true)
	# Corren a lo que va el trineo: arrancan al paso, trotan y terminan al
	# galope, sin patinar.
	_perros_corriendo = true


func _process(_delta: float) -> void:
	if not _perros_corriendo or not is_instance_valid(_vehiculo):
		return
	for perro in get_tree().get_nodes_in_group("perros"):
		(perro as ModeloSabana).mover(_vehiculo.rapidez())


func _agua_en(_x: float, _z: float) -> float:
	return NIVEL_AGUA
