class_name ModeloTripo
extends ModeloHumano
## La protagonista generada con Tripo: una sola malla con la ropa, la mochila y
## los guantes puestos (18.934 triángulos, un material), con esqueleto de Mixamo
## importado como humanoide de Godot (mapa_huesos_mixamo.tres). Mide 1,65 m.
## Las animaciones, las armas, el giro del torso y la escopeta a dos manos son
## los de ModeloHumano; acá va solo lo que cambia por ser otro cuerpo.
## (El GLB lleva la traslación del nodo "Armature" pasada al hueso de la cadera:
## el importador la descarta al adaptar el esqueleto y el modelo quedaba 22 cm
## bajo el piso.)

## Cuánto se sube el modelo para que la suela apoye en el piso (metros). Medido
## con las animaciones del juego: sin subirlo, la suela queda 2 mm por debajo
## en reposo.
const SUBIR := 0.002
## Las animaciones dejan la cadera 5 cm detrás del origen; la de este esqueleto
## está 2 cm adelante. El cuerpo se corre esa diferencia (escalada a su altura
## de cadera) para que quede parado donde lo estaba al importarlo.
const CORRIMIENTO := Vector3(0.0, 0.0, 0.074)
## Corrimiento de cada arma respecto de la posición de ModeloHumano.ARMAS, en
## los ejes del hueso de la mano: esta mano es 34 % más larga (13,4 cm de la
## muñeca al nudillo contra 10,0) y la empuñadura quedaba contra la muñeca.
const AJUSTE_ARMAS := {
	"escopeta": Vector3(-0.025, 0.03, 0.0),
	"machete": Vector3(0.0, 0.06, 0.0),
}
## Brazo y antebrazo miden 47,0 cm contra 53,3 de los modelos de MPFB: con las
## distancias de DosManos sin achicar, trotaba con el brazo izquierdo estirado
## (codo a 169°). Con 0,8 los codos quedan como en esos modelos: 62° el
## derecho y 142° el izquierdo al trotar (68° y 136°).
const ESCALA_DOS_MANOS := 0.8
## Color que multiplica la textura (una sola para piel, pelo y ropa): con la
## luz del juego la piel salía más pálida que la de los modelos de MPFB. Con
## este, en el nivel 1 da (166, 125, 108) contra (165, 127, 108) de aquellos.
const TINTE := Color(0.82, 0.76, 0.7)


func armar(quien: String) -> void:
	super(quien)
	var cuerpo := esqueleto.owner as Node3D
	cuerpo.position.y = SUBIR
	esqueleto.position = CORRIMIENTO


## Un solo material opaco, con su mapa de normales (el importador le genera
## las tangentes: sin ellas quedaba una costura en la cara).
func _mejorar_materiales() -> void:
	# Los extremos de los dedos y de la cabeza llegan como nodos colgados de
	# huesos: no se usan y se actualizarían en cada cuadro.
	for sobrante: BoneAttachment3D in esqueleto.find_children("*", "BoneAttachment3D", false, false):
		esqueleto.remove_child(sobrante)
		sobrante.free()
	for malla: MeshInstance3D in esqueleto.find_children("*", "MeshInstance3D", true, false):
		for superficie in malla.mesh.get_surface_count():
			var material := malla.mesh.surface_get_material(superficie).duplicate() as StandardMaterial3D
			material.albedo_color = TINTE
			material.roughness = 0.85
			material.metallic_specular = 0.35
			material.cull_mode = BaseMaterial3D.CULL_BACK
			malla.set_surface_override_material(superficie, material)


func _armar_armas() -> void:
	super()
	for nombre: String in AJUSTE_ARMAS:
		(armas[nombre] as Node3D).position += AJUSTE_ARMAS[nombre]


func _armar_dos_manos() -> void:
	super()
	_dos_manos.escala = ESCALA_DOS_MANOS
