class_name ModeloPez
extends ModeloAnimal
## Animales de una sola pieza, sin esqueleto que sirva, que se mueven por
## código. La piraña del Amazonas (nivel 8) nada: el cuerpo se mece de lado a
## lado (más rápido cuanto más rápido va); avisando, cabecea y los ojos se
## ponen rojos; al morder, una embestida corta; muerta, queda panza arriba.
## El buey almizclero del Ártico (nivel 6; el pelo largo le tapa las patas y
## Tripo no le pudo armar el esqueleto) anda hamacándose: sube y baja con cada
## paso y se mece de costado; avisando, baja la cabeza (se inclina adelante).

const ARCHIVOS_PECES := {
	"pirana": "res://assets/modelos/animales/pirana/pirana.glb",
	"buey": "res://assets/modelos/animales/buey/buey.glb",
	# La cobra (nivel 7): parada con la capucha abierta; repta meciéndose de
	# costado (el esqueleto de Tripo le salió de 6 huesos: no alcanza).
	"cobra": "res://assets/modelos/animales/cobra/cobra.glb",
}
## Largo en el juego (la piraña, más grande que una de verdad, para verla;
## el buey, ya viene a su alto).
const LARGOS := {"pirana": 0.45, "buey": 0.0, "cobra": 0.0}
const NADA := ["pirana", "cobra"]

var _t := 0.0
var _mordida := 0.0


func armar(nombre: String, _largo: float) -> void:
	especie = nombre
	_pivote = Node3D.new()
	add_child(_pivote)
	if ResourceLoader.exists(ARCHIVOS_PECES[nombre]):
		_modelo = (load(ARCHIVOS_PECES[nombre]) as PackedScene).instantiate()
	else:
		_modelo = Fabrica.esfera(0.2, Color(0.6, 0.6, 0.6))
	_pivote.add_child(_modelo)
	# El largo va a lo largo de -Z: el modelo viene con el largo en X (de
	# costado, mirando a +X).
	var caja := _caja_de(_modelo)
	if caja.size.x > caja.size.z:
		_modelo.rotation.y = PI / 2.0
		caja = _caja_de(_modelo)
	var largo: float = LARGOS.get(nombre, 0.0)
	if largo > 0.0:
		_modelo.scale = Vector3.ONE * largo / maxf(caja.size.z, 0.01)
	caja = _caja_de(_modelo)
	_modelo.position -= caja.get_center()
	_modelo.position.y += caja.size.y * 0.5
	_ojos = Fabrica.material(COLOR_OJOS, 4.0)
	for lado in [-1.0, 1.0]:
		var ojo := Fabrica.esfera(0.018, COLOR_OJOS)
		ojo.material_override = _ojos
		ojo.position = Vector3(lado * caja.size.x * 0.32, caja.size.y * 0.62, -caja.size.z * 0.4)
		_pivote.add_child(ojo)
	_armar_destello()


func _caja_de(nodo: Node3D) -> AABB:
	var caja := AABB()
	var primera := true
	var a_mi := global_transform.affine_inverse() if is_inside_tree() else Transform3D.IDENTITY
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false) + ([nodo] if nodo is MeshInstance3D else []):
		var t := malla.transform
		var p := malla.get_parent()
		while p != null and p != self and p is Node3D:
			t = (p as Node3D).transform * t
			p = p.get_parent()
		var suya := t * malla.get_aabb()
		caja = suya if primera else caja.merge(suya)
		primera = false
	return caja if not primera else AABB(Vector3(-0.1, 0, -0.2), Vector3(0.2, 0.2, 0.4))


func mover(rapidez: float) -> void:
	_rapidez = rapidez


func preparar(si: bool, _tiempo := 0.5) -> void:
	_preparando = si
	ojos_rojos(si)


func atacar() -> void:
	preparar(false)
	_mordida = 1.0


func morir() -> void:
	_muerto = true
	_ojos.emission_enabled = false
	var tween := create_tween()
	tween.tween_property(_pivote, "rotation:z", PI, 0.6)


func _process(delta: float) -> void:
	if _muerto:
		return
	_mordida = move_toward(_mordida, 0.0, delta * 3.0)
	if not especie in NADA:
		# Anda: un paso cada medio ciclo.
		var anda := clampf(absf(_rapidez) / 3.0, 0.0, 1.0)
		_t += delta * (1.5 + absf(_rapidez) * 2.2)
		_pivote.position.y = absf(sin(_t)) * 0.06 * anda
		_pivote.rotation.z = sin(_t) * 0.035 * anda
		_pivote.rotation.x = (-0.1 if _preparando else 0.0) - 0.15 * _mordida
		_pivote.position.z = -0.4 * _mordida
		return
	_t += delta * (3.0 + absf(_rapidez) * 2.5)
	_pivote.rotation.y = sin(_t) * 0.25
	_pivote.rotation.x = -0.25 * _mordida + (0.12 * sin(_t * 3.0) if _preparando else 0.0)
	_pivote.position.z = -0.25 * _mordida
