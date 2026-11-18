class_name Enemigo
extends CharacterBody3D
## Base de todo lo que el jugador puede lastimar (animales y gorila).

signal murio(enemigo: Enemigo)

var vida := 1
var vida_max := 1


func _ready() -> void:
	add_to_group("enemigos")
	collision_layer = Reglas.CAPA_ANIMALES
	collision_mask = Reglas.CAPA_MUNDO | Reglas.CAPA_JUGADOR | Reglas.CAPA_ANIMALES


func esta_vivo() -> bool:
	return vida > 0


## Punto al que apunta la escopeta.
func centro() -> Vector3:
	return global_position + Vector3.UP * 0.5


## Radio aproximado del cuerpo, para el machete y la mira.
func radio() -> float:
	return 0.5


func recibir_danio(_cantidad: int, _desde: Vector3) -> void:
	pass


## Un golpe que le pegó lo corre "metros" hacia "direccion" (en el piso).
func empujar(_direccion: Vector3, _metros: float) -> void:
	pass
