class_name Cofre
extends Area3D
## Cofre del tesoro: aparece al vencer al gorila.

signal abierto

var _tapa: Node3D
var _abierto := false


func _ready() -> void:
	collision_layer = Reglas.CAPA_RECOLECTABLES
	collision_mask = Reglas.CAPA_JUGADOR
	add_child(Fabrica.colision_caja(Vector3(2.0, 1.5, 1.6), Vector3.UP * 0.75))
	var madera := Color(0.35, 0.2, 0.08)
	add_child(Fabrica.caja(Vector3(1.4, 0.8, 0.9), madera, Vector3.UP * 0.4))
	add_child(Fabrica.caja(Vector3(1.2, 0.2, 0.7), Color(1.0, 0.8, 0.2), Vector3.UP * 0.75, 3.0))
	_tapa = Node3D.new()
	_tapa.position = Vector3(0.0, 0.8, 0.45)
	_tapa.add_child(Fabrica.caja(Vector3(1.45, 0.25, 0.95), madera, Vector3(0.0, 0.12, -0.45)))
	add_child(_tapa)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.8, 0.3)
	luz.light_energy = 2.0
	luz.omni_range = 6.0
	luz.position = Vector3.UP * 1.5
	add_child(luz)
	body_entered.connect(_al_entrar)


func _al_entrar(cuerpo: Node3D) -> void:
	var jugador := cuerpo as Jugador
	if _abierto or jugador == null or not jugador.vivo:
		return
	_abierto = true
	jugador.recoger_oro()
	Sonido.efecto("cofre")
	Sonido.efecto("monedas")
	create_tween().tween_property(_tapa, "rotation:x", deg_to_rad(-110.0), 0.5)
	abierto.emit()
