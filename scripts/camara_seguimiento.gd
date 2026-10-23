extends Camera3D
## Cámara alta, detrás del jugador, mirándolo desde ~30 grados.
## No gira con el personaje: "adelante" en pantalla siempre es hacia el fondo.

@export var objetivo: Node3D
@export_range(10.0, 80.0) var angulo_grados := 30.0
@export var distancia := 14.0
@export var suavizado := 6.0
## Punto del personaje al que apunta la cámara (más o menos el pecho).
@export var altura_mira := 1.2


func _ready() -> void:
	if objetivo:
		global_position = _posicion_deseada()
		look_at(objetivo.global_position + Vector3.UP * altura_mira)


func _physics_process(delta: float) -> void:
	if objetivo == null:
		return
	global_position = global_position.lerp(_posicion_deseada(), minf(suavizado * delta, 1.0))
	look_at(objetivo.global_position + Vector3.UP * altura_mira)


func _posicion_deseada() -> Vector3:
	var angulo := deg_to_rad(angulo_grados)
	var desfase := Vector3(0.0, sin(angulo), cos(angulo)) * distancia
	return objetivo.global_position + Vector3.UP * altura_mira + desfase
