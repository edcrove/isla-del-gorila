class_name Coco
extends Area3D
## Coco que tira el gorila. Vuela recto a la altura de la cabeza:
## agachado, el jugador queda más bajo y el coco le pasa por arriba.

const ALTURA := 1.45
const VELOCIDAD := 13.0
const DURACION := 3.0

var direccion := Vector3.FORWARD
## El gorila murió: el coco sigue volando pero no lastima.
var _desarmado := false
var _vida := DURACION
var _sombra: MeshInstance3D


func _ready() -> void:
	add_to_group(ProyectilElefante.GRUPO)
	collision_layer = 0
	collision_mask = Reglas.CAPA_MUNDO | Reglas.CAPA_JUGADOR
	add_child(Fabrica.colision_esfera(0.25))
	add_child(Fabrica.esfera(0.25, Color(0.35, 0.22, 0.1)))
	# Sombra en el piso para ver por dónde viene.
	_sombra = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 0.3
	disco.bottom_radius = 0.3
	disco.height = 0.02
	_sombra.mesh = disco
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.0, 0.0, 0.0, 0.6)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sombra.material_override = mat
	_sombra.top_level = true
	add_child(_sombra)
	body_entered.connect(_al_chocar)


func _physics_process(delta: float) -> void:
	global_position += direccion * VELOCIDAD * delta
	global_position.y = ALTURA
	_sombra.global_position = Vector3(global_position.x, 0.03, global_position.z)
	rotate_x(-10.0 * delta)
	_vida -= delta
	if _vida <= 0.0:
		queue_free()


func desarmar() -> void:
	_desarmado = true


func _al_chocar(cuerpo: Node3D) -> void:
	if cuerpo is Jugador and not _desarmado:
		(cuerpo as Jugador).recibir_danio(1, global_position - direccion)
	Sonido.efecto("coco", -4.0)
	Efectos.impacto(get_parent(), global_position, Efectos.ASTILLAS, 10)
	queue_free()
