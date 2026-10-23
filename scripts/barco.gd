class_name Barco
extends Node3D
## Barco de escape: aparece en la orilla al vencer al gorila.
## Se sube solo si el jugador ya tiene el oro.

signal abordado(jugador: Jugador)
signal falta_oro

var asiento: Node3D
var _avisado := false


func _ready() -> void:
	var madera := Color(0.3, 0.18, 0.08)
	add_child(Fabrica.caja(Vector3(2.6, 0.9, 6.0), madera, Vector3.UP * 0.2))
	add_child(Fabrica.caja(Vector3(1.6, 0.6, 1.4), madera, Vector3(0.0, 0.3, -3.2)))
	add_child(Fabrica.cilindro(0.12, 5.0, Color(0.25, 0.15, 0.07), Vector3(0.0, 3.0, 0.3)))
	add_child(Fabrica.caja(Vector3(2.4, 2.6, 0.05), Color(0.8, 0.75, 0.6), Vector3(0.0, 3.6, 0.45)))
	add_child(
		Fabrica.caja(Vector3(1.0, 0.5, 0.7), Color(1.0, 0.8, 0.2), Vector3(0.0, 0.85, 1.8), 2.0)
	)
	var farol := OmniLight3D.new()
	farol.light_color = Color(1.0, 0.75, 0.4)
	farol.light_energy = 2.5
	farol.omni_range = 10.0
	farol.position = Vector3(0.0, 2.0, -2.0)
	add_child(farol)

	asiento = Node3D.new()
	asiento.position = Vector3(0.0, 0.65, -0.8)
	add_child(asiento)

	var subida := Area3D.new()
	subida.collision_layer = Reglas.CAPA_RECOLECTABLES
	subida.collision_mask = Reglas.CAPA_JUGADOR
	# Llega hasta la playa: el jugador no puede meterse en el agua.
	subida.add_child(Fabrica.colision_caja(Vector3(5.0, 3.0, 10.0), Vector3(0.0, 1.0, 1.0)))
	subida.body_entered.connect(_al_entrar)
	subida.body_exited.connect(func(_c: Node3D) -> void: _avisado = false)
	add_child(subida)


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if jugador == null or not jugador.vivo or not jugador.controlable:
		return
	if jugador.tiene_oro:
		abordado.emit(jugador)
	elif not _avisado:
		_avisado = true
		falta_oro.emit()
