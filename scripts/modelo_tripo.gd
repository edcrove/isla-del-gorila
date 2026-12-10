class_name ModeloTripo
extends ModeloHumano
## Los protagonistas generados con Tripo: cada uno es una sola malla con la
## ropa, la mochila y los guantes puestos (unos 19.000 triángulos, un
## material), con esqueleto de Mixamo importado como humanoide de Godot
## (mapa_huesos_mixamo.tres). Ella mide 1,65 m y él 1,78 m.
## Las animaciones, las armas, el giro del torso y la escopeta a dos manos son
## los de ModeloHumano; acá va solo lo que cambia por ser otro cuerpo, como
## datos por personaje.
## (El GLB de ella lleva la traslación del nodo "Armature" pasada al hueso de
## la cadera: el importador la descarta al adaptar el esqueleto y el modelo
## quedaba 22 cm bajo el piso. El de él no la necesita: son 0,6 mm.)

## Por personaje:
## - "subir": cuánto se sube el modelo para que la suela apoye en el piso
##   (metros), medido con las animaciones del juego.
## - "corrimiento": las animaciones dejan la cadera 5 cm detrás del origen y
##   centrada; la de estos esqueletos está en otro lugar. El cuerpo se corre
##   esa diferencia (escalada a su altura de cadera) para que quede parado
##   donde lo estaba al importarlo.
## - "armas": corrimiento del arma respecto de ModeloHumano.ARMAS, en los ejes
##   del hueso de la mano (las manos son más largas que las de MPFB y la
##   empuñadura quedaba contra la muñeca).
## - "machete": giro (grados) y posición (metros) en el hueso de la mano, en
##   lugar de los de ModeloHumano, que lo dejaban agarrado al revés: la hoja
##   salía por debajo del puño, del lado del meñique, y el mango cruzaba la
##   muñeca. Acá el mango va dentro del puño, la hoja sale del lado del
##   pulgar, inclinada 30° hacia adelante (a 90° del puño, al trotar rozaba la
##   cabeza), y el filo mira a los nudillos, girado 25° hacia la palma: así
##   el golpe (Sword_Attack) pega de filo.
## - "pico": lo mismo para el pico de nieve de la montaña (Pico, en los ejes
##   del machete): la mano en el extremo del mango y el pico curvo hacia
##   adelante en el golpe.
## - "escopeta_quieta": giro y posición de la escopeta cuando está quieto y la
##   lleva a una mano (la pantalla de selección). Como en el juego, con el
##   caño siguiendo al antebrazo, la culata corría por dentro del antebrazo.
##   Acá va tomada del cuello de la culata, con el caño hacia adelante y 9°
##   hacia abajo, y la culata por detrás de la mano.
## - "dos_manos": escala de las distancias de DosManos, por el largo del brazo.
## - "tinte": color que multiplica la textura (una sola para piel, pelo y
##   ropa), para acercar la piel a la de los modelos de MPFB con la misma luz.
## - "brazos": grados que BrazosAlCostado baja cada brazo estando quieto
##   (negativo: lo abre). Los 13° de los modelos de MPFB, con estos hombros
##   más angostos, metían las manos de 4 a 7 cm en los muslos. El derecho se
##   abre más: lleva las armas y de ese lado está la funda del muslo.
## - "rugosidad": la del material, pareja en todo el cuerpo. (La textura de
##   rugosidad que trae él dejaba la piel brillosa, como mojada: no se usa.)
const DATOS := {
	"nena":
	{
		# Sin subirlo, la suela queda 2 mm por debajo en reposo.
		"subir": 0.002,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		# Mano de 13,4 cm de la muñeca al nudillo contra 10,0.
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		# Brazo y antebrazo miden 47,0 cm contra 53,3: sin achicar, trotaba con
		# el brazo izquierdo estirado (codo a 169°). Con 0,8 los codos quedan
		# como en MPFB: 62° el derecho y 142° el izquierdo al trotar (68° y 136°).
		"dos_manos": 0.8,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		# En el nivel 1 la piel da (166, 125, 108) contra (165, 127, 108).
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.0, -179.0), "posicion": Vector3(0.018, 0.096, 0.021)},
		# Brazo y antebrazo miden 53,3 cm contra 55,8 del modelo de MPFB.
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		# En el nivel 1 la piel daba (159, 128, 107) con (0,9, 0,82, 0,8) contra
		# (159, 120, 99) del modelo de MPFB.
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
	# Los mismos con ropa de montaña (ModeloHumano.crear con ropa "abrigo"),
	# generados de vistas en pose en A. Lo que no se comenta es igual al de selva.
	"nena_abrigo":
	{
		# Las botas tienen más suela: con 0,002 bajaba hasta 3,4 cm al trotar.
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		# Brazo y antebrazo miden 43,9 cm contra 47,0: con 0,8 el codo izquierdo
		# quedaba a 123° al trotar; con 0,85 dan 64° y 136°.
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_abrigo":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		# La mano mide 8,6 cm de la muñeca al nudillo contra 12,0 y sus nudillos
		# están girados unos 20° en el hueso: con los valores de selva el mango
		# quedaba 3 cm fuera del puño. La hoja va inclinada 45° (con 30° rozaba la
		# capucha al trotar) y tomada 5 cm más cerca del pomo.
		"machete": {"giro": Vector3(-55.0, -55.5, -35.0), "posicion": Vector3(0.294, 0.183, 0.034)},
		# El pico tiene 15 cm de mango y punta por debajo de la mano: como el
		# machete se metía 1,7 cm en la manga. Va 4 cm hacia los dedos.
		"pico": {"giro": Vector3(-55.0, -55.5, -35.0), "posicion": Vector3(0.265, 0.197, 0.028)},
		# Vista de afuera queda como la del de selva; más separada de la palma
		# para que la culata no roce la manga (queda a 2,2 cm).
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		# Con 0° la mano izquierda quedaba a 0,2 cm del muslo; así, a 2,1 cm.
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},

	# Con ropa de safari (nivel 3), también de vistas en pose en A: se parten
	# de los valores del abrigo (misma pose y mismas botas).
	"nena_safari":
	{
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_safari":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
	# Niveles 4 a 8: mismas medidas que con la ropa de safari (mismas vistas en
	# pose en A, mismo cuerpo, misma altura de la cadera).
	"nena_desierto":
	{
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_desierto":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
	"nena_bosque":
	{
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_bosque":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
	"nena_artico":
	{
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_artico":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
	"nena_volcan":
	{
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_volcan":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
	"nena_amazonas":
	{
		"subir": 0.015,
		"corrimiento": Vector3(0.0, 0.0, 0.074),
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0)},
		"machete": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"pico": {"giro": Vector3(-48.0, -38.0, -37.0), "posicion": Vector3(0.211, 0.233, -0.014)},
		"escopeta_quieta": {"giro": Vector3(40.0, -82.0, 178.0), "posicion": Vector3(0.019, 0.109, 0.026)},
		"dos_manos": 0.85,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		"tinte": Color(0.82, 0.76, 0.7),
		"rugosidad": 0.85,
	},
	"varon_amazonas":
	{
		"subir": 0.0,
		"corrimiento": Vector3(0.0, 0.0, 0.095),
		"armas": {"escopeta": Vector3.ZERO},
		"machete": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"pico": {"giro": Vector3(-50.0, -40.0, -35.0), "posicion": Vector3(0.217, 0.212, -0.016)},
		"escopeta_quieta": {"giro": Vector3(40.0, -80.5, 170.0), "posicion": Vector3(0.031, 0.060, 0.034)},
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": -3.0, "RightUpperArm": -5.0},
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},}

## La escopeta en la mano como la usa el juego y como la lleva estando quieto.
var _escopeta_juego: Transform3D
var _escopeta_quieta: Transform3D


func armar(quien: String) -> void:
	super(quien)
	var cuerpo := esqueleto.owner as Node3D
	cuerpo.position.y = DATOS[quien]["subir"]
	esqueleto.position = DATOS[quien]["corrimiento"]
	var brazos: Dictionary = DATOS[quien]["brazos"]
	for hueso: String in brazos:
		_brazos.baja[hueso] = deg_to_rad(brazos[hueso])
	_acomodar_escopeta()


func mover(movimiento: String, hacia_atras := false, ritmo := 1.0) -> void:
	super(movimiento, hacia_atras, ritmo)
	_acomodar_escopeta()


func mostrar_arma(nombre: String) -> void:
	super(nombre)
	_acomodar_escopeta()


## Quieto y a una mano (la selección), la escopeta va como "escopeta_quieta".
## Con DosManos (en el juego, también quieto arriba del barco) queda como siempre.
func _acomodar_escopeta() -> void:
	var quieta := _movimiento == "quieto" and not (_dos_manos and _dos_manos.active)
	var destino := _escopeta_quieta if quieta else _escopeta_juego
	var escopeta: Node3D = armas["escopeta"]
	if escopeta.transform != destino:
		escopeta.transform = destino


## Un solo material opaco, con su mapa de normales (el importador le genera
## las tangentes: sin ellas quedaba una costura en la cara).
func _mejorar_materiales() -> void:
	# Los extremos de los dedos y de la cabeza pueden llegar como nodos
	# colgados de huesos: no se usan y se actualizarían en cada cuadro.
	for sobrante: BoneAttachment3D in esqueleto.find_children("*", "BoneAttachment3D", false, false):
		esqueleto.remove_child(sobrante)
		sobrante.free()
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var material := malla.mesh.surface_get_material(superficie).duplicate() as StandardMaterial3D
			material.albedo_color = DATOS[_quien]["tinte"]
			material.roughness = DATOS[_quien]["rugosidad"]
			material.roughness_texture = null
			material.metallic_specular = 0.35
			material.cull_mode = BaseMaterial3D.CULL_BACK
			malla.set_surface_override_material(superficie, material)


func _armar_armas() -> void:
	super()
	var ajustes: Dictionary = DATOS[_quien]["armas"]
	for nombre: String in ajustes:
		(armas[nombre] as Node3D).position += ajustes[nombre]
	var escopeta: Node3D = armas["escopeta"]
	_escopeta_juego = escopeta.transform
	_escopeta_quieta = _en_la_mano(DATOS[_quien]["escopeta_quieta"], escopeta.scale)
	var machete: Node3D = armas["machete"]
	machete.transform = _en_la_mano(DATOS[_quien]["machete"], machete.scale)
	var pico: Node3D = armas["pico"]
	pico.transform = _en_la_mano(DATOS[_quien]["pico"], pico.scale)
	# La panga de la sabana está armada en los ejes del pico: se toma igual
	# (o con "panga" propio si el modelo lo trae).
	# Lo mismo las de los niveles 4 a 8 (ver ArmaDeFilo).
	for nombre in ["panga", "cimitarra", "hacha", "arpon", "parang", "lanza"]:
		if armas.has(nombre):
			var arma: Node3D = armas[nombre]
			arma.transform = _en_la_mano(DATOS[_quien].get(nombre, DATOS[_quien]["pico"]), arma.scale)


## El arma en el hueso de la mano, con el giro (grados) y la posición de "datos".
func _en_la_mano(datos: Dictionary, escala: Vector3) -> Transform3D:
	var giro: Vector3 = datos["giro"]
	return Transform3D(Basis.from_euler(giro * PI / 180.0) * Basis.from_scale(escala), datos["posicion"])


func _armar_dos_manos() -> void:
	super()
	_dos_manos.escala = DATOS[_quien]["dos_manos"]
