class_name RocaTrepable
extends StaticBody3D
## Un bloque de roca que corta el camino y se pasa trepando: por la cara de
## adelante se sube y se baja libremente (arriba, abajo y a los costados), y
## arriba se camina.
## El nodo queda al pie de la cara, en el medio, mirando hacia la roca: la cara
## mira hacia +Z (hacia quien llega) y la roca se extiende hacia -Z.

## Cuánto se puede trepar a cada lado del medio (la roca puede ser más ancha
## que el paso: lo que sobra es adorno).
## Cuánto sigue la roca por debajo del pie: a los costados del paso el terreno
## baja y, si no, quedaría en el aire.
const HUNDIDO := 8.0

var medio_ancho_trepable := 4.0
var alto := 5.0
var fondo := 2.5


## "ancho" es el de toda la roca; "ancho_trepable", el de la parte por donde
## se sube.
func armar(ancho: float, ancho_trepable: float, altura: float, profundidad: float, material: Material) -> void:
	add_to_group("trepables")
	collision_layer = Reglas.CAPA_MUNDO
	medio_ancho_trepable = ancho_trepable * 0.5
	alto = altura
	fondo = profundidad
	var caja := BoxMesh.new()
	caja.size = Vector3(ancho, alto + HUNDIDO, fondo)
	var roca := MeshInstance3D.new()
	roca.mesh = caja
	roca.material_override = material
	roca.position = Vector3(0.0, (alto - HUNDIDO) * 0.5, -fondo * 0.5)
	add_child(roca)
	add_child(Fabrica.colision_caja(caja.size, roca.position))


## Hacia dónde mira la cara (hacia quien llega a la roca).
func frente() -> Vector3:
	return global_transform.basis.z


## Un punto de la cara, para quien trepa: "costado" va de -medio_ancho_trepable
## a +medio_ancho_trepable (positivo a la derecha del que trepa) y "altura" de
## 0 (el pie) al alto de la roca; "separacion" es cuánto queda despegado.
func punto_de_la_cara(costado: float, altura: float, separacion: float) -> Vector3:
	return to_global(Vector3(costado, altura, separacion))


## Dónde queda parado el que termina de subir: arriba, un paso adentro.
func punto_de_arriba(costado: float) -> Vector3:
	return to_global(Vector3(costado, alto + 0.05, -minf(0.9, fondo * 0.5)))
