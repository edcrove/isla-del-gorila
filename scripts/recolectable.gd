class_name Recolectable
extends Area3D
## Bala o corazón tirado en el piso. Brilla y flota para verse en la oscuridad.

enum Tipo { BALA, CORAZON }

var tipo := Tipo.BALA
var _visual: Node3D
var _tiempo := randf() * TAU


func _ready() -> void:
	collision_layer = Reglas.CAPA_RECOLECTABLES
	collision_mask = Reglas.CAPA_JUGADOR
	add_child(Fabrica.colision_esfera(0.6, Vector3.UP * 0.5))
	_visual = Node3D.new()
	add_child(_visual)
	if tipo == Tipo.BALA:
		var vaina := Fabrica.cilindro(0.08, 0.35, Color(0.9, 0.7, 0.2))
		vaina.material_override = Fabrica.material(Color(0.95, 0.75, 0.25), 2.0)
		_visual.add_child(vaina)
		_visual.add_child(Fabrica.esfera(0.08, Color(0.95, 0.6, 0.3), Vector3.UP * 0.17, 2.0))
	else:
		var rojo := Color(0.9, 0.1, 0.15)
		_visual.add_child(Fabrica.esfera(0.17, rojo, Vector3(-0.12, 0.08, 0.0), 2.5))
		_visual.add_child(Fabrica.esfera(0.17, rojo, Vector3(0.12, 0.08, 0.0), 2.5))
		var punta := Fabrica.caja(Vector3.ONE * 0.26, rojo, Vector3(0.0, -0.08, 0.0), 2.5)
		punta.rotation.z = PI / 4.0
		_visual.add_child(punta)


func _physics_process(delta: float) -> void:
	_tiempo += delta
	_visual.position.y = 0.5 + sin(_tiempo * 3.0) * 0.1
	_visual.rotation.y = _tiempo * 2.0
	# Se revisa cada cuadro (y no solo al entrar) por si el jugador estaba
	# con 15 balas parado arriba y después disparó.
	for cuerpo in get_overlapping_bodies():
		var jugador := cuerpo as Jugador
		if jugador and jugador.vivo and _entregar(jugador):
			var color := Color(1.0, 0.8, 0.3) if tipo == Tipo.BALA else Color(1.0, 0.25, 0.3)
			Efectos.brillo(get_parent(), _visual.global_position, color)
			queue_free()
			return


func _entregar(jugador: Jugador) -> bool:
	if tipo == Tipo.BALA:
		return jugador.recoger_balas(1)
	return jugador.recoger_corazon()
