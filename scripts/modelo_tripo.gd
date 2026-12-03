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
## - "armas": corrimiento de cada arma respecto de ModeloHumano.ARMAS, en los
##   ejes del hueso de la mano (las manos son más largas que las de MPFB y la
##   empuñadura quedaba contra la muñeca).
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
		"armas": {"escopeta": Vector3(-0.025, 0.03, 0.0), "machete": Vector3(0.0, 0.06, 0.0)},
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
		"armas": {"escopeta": Vector3.ZERO, "machete": Vector3.ZERO},
		# Brazo y antebrazo miden 53,3 cm contra 55,8 del modelo de MPFB.
		"dos_manos": 0.95,
		"brazos": {"LeftUpperArm": 0.0, "RightUpperArm": -5.0},
		# En el nivel 1 la piel daba (159, 128, 107) con (0,9, 0,82, 0,8) contra
		# (159, 120, 99) del modelo de MPFB.
		"tinte": Color(0.9, 0.77, 0.74),
		"rugosidad": 0.85,
	},
}


func armar(quien: String) -> void:
	super(quien)
	var cuerpo := esqueleto.owner as Node3D
	cuerpo.position.y = DATOS[quien]["subir"]
	esqueleto.position = DATOS[quien]["corrimiento"]
	var brazos: Dictionary = DATOS[quien]["brazos"]
	for hueso: String in brazos:
		_brazos.baja[hueso] = deg_to_rad(brazos[hueso])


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


func _armar_dos_manos() -> void:
	super()
	_dos_manos.escala = DATOS[_quien]["dos_manos"]
