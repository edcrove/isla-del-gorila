class_name ModeloPez
extends ModeloAnimal
## Animales de una sola pieza, sin esqueleto que sirva, que se mueven por
## código. La piraña del Amazonas (nivel 8) nada como un pez: la cola bate
## rápido y la cabeza apenas se mece (un pez de cuerpo alto no culebrea);
## avisando, cabecea y los ojos se ponen rojos; al morder, una embestida corta;
## muerta, queda panza arriba.
## La cobra repta: una onda de lado a lado corre por su cuerpo (los 5 huesos
## de la cola) de adelante para atrás, y la parte alzada con la capucha se
## mantiene quieta, mirando al frente, como hacen las cobras.
## El buey almizclero del Ártico (nivel 6; el pelo largo le tapa las patas y
## Tripo no le pudo armar el esqueleto) anda hamacándose: sube y baja con cada
## paso y se mece de costado; cargando galopa, y al galope se hamaca de
## adelante atrás; avisando, baja la cabeza (se inclina adelante).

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
## La cobra: los huesos de su cuerpo, su reposo y el eje para doblarlos de lado.
var _cuerpo_cobra: Array[int] = []
var _reposo_cobra: Array[Quaternion] = []
var _eje_cobra: Array[Vector3] = []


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
	# Sin esferas (ver ModeloAnimal._armar_ojos): quedaban afuera de la cabeza.
	for lado in ([-1.0, 1.0] if PONER_OJOS else []):
		var ojo := Fabrica.esfera(0.018, COLOR_OJOS)
		ojo.material_override = _ojos
		ojo.position = Vector3(lado * caja.size.x * 0.32, caja.size.y * 0.62, -caja.size.z * 0.4)
		_pivote.add_child(ojo)
	_armar_destello()
	if nombre == "cobra":
		_preparar_cobra()


func _preparar_cobra() -> void:
	var esqueletos := _modelo.find_children("*", "Skeleton3D", true, false)
	if esqueletos.is_empty():
		return
	_esqueleto = esqueletos[0]
	for n in 6:
		var i := _buscar_sufijo("Tail_%d" % n)
		if i == -1:
			break
		_cuerpo_cobra.append(i)
		_reposo_cobra.append(_esqueleto.get_bone_rest(i).basis.get_rotation_quaternion())
		var arriba := _esqueleto.global_basis.inverse() * global_basis.y if is_inside_tree() else Vector3.UP
		_eje_cobra.append((_esqueleto.get_bone_global_rest(i).basis.orthonormalized().inverse() * arriba).normalized())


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
	aviso_rojo(false)
	# El buey cae de costado con su peso, como los de cuatro patas.
	if especie == "buey":
		var alto_buey := Efectos._caja_local(_pivote).end.y
		Efectos.desplomar(_pivote, clampf((alto_buey - 0.4) / 2.6, 0.0, 1.0), get_parent().get_parent() if get_parent() else self, 0.0, cae_en_el_agua)
		return
	var caja := Efectos._caja_local(_pivote)
	var tween := create_tween()
	if especie == "cobra":
		# La cobra, parada con la capucha, se desploma de costado sobre el piso.
		tween.tween_property(_pivote, "rotation:z", PI / 2.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(_pivote, "position:y", caja.size.x * 0.5, 0.5)
		return
	# La piraña queda panza arriba. Girando sobre el pivote, que está al ras
	# del piso, el cuerpo quedaba abajo del suelo: se sube lo que mide.
	tween.tween_property(_pivote, "rotation:z", PI, 0.6)
	tween.parallel().tween_property(_pivote, "position:y", caja.end.y, 0.6)


func _process(delta: float) -> void:
	if _muerto:
		return
	_mordida = move_toward(_mordida, 0.0, delta * 3.0)
	if not especie in NADA:
		# Anda: un paso cada medio ciclo. Desde los 4 m/s galopa: menos
		# pasos, más largos, y el cuerpo se hamaca de adelante atrás.
		var rapidez := absf(_rapidez)
		var anda := clampf(rapidez / 3.0, 0.0, 1.0)
		var galope := smoothstep(4.0, 6.0, rapidez)
		_t += delta * lerpf(1.5 + rapidez * 2.2, 4.5 + rapidez * 0.6, galope)
		_pivote.position.y = absf(sin(_t)) * lerpf(0.06, 0.1, galope) * anda
		_pivote.rotation.z = sin(_t) * 0.035 * anda * (1.0 - galope)
		_pivote.rotation.x = (-0.1 if _preparando else 0.0) - 0.15 * _mordida + 0.07 * galope * sin(_t)
		_pivote.position.z = -0.4 * _mordida
		return
	if especie == "cobra":
		_reptar_cobra(delta)
		return
	# El pez: la cola bate y el cuerpo apenas se mece (y más rápido cuanto
	# más rápido nada).
	_t += delta * (9.0 + absf(_rapidez) * 3.0)
	_pivote.rotation.y = sin(_t) * 0.08
	_pivote.rotation.x = -0.25 * _mordida + (0.12 * sin(_t * 0.6) if _preparando else 0.0)
	_pivote.position.z = -0.25 * _mordida


## La onda corre por el cuerpo de adelante para atrás y crece hacia la cola;
## avanza tanto como el cuerpo, así el cuerpo "pisa" donde pisó la cabeza.
func _reptar_cobra(delta: float) -> void:
	var rapidez := absf(_rapidez)
	var anda := clampf(rapidez / 1.5, 0.0, 1.0)
	_t += delta * rapidez / 0.9 * TAU * 0.5
	for k in _cuerpo_cobra.size():
		var onda := 0.32 * anda * (0.5 + 0.12 * k) * sin(_t - k * 1.1)
		_esqueleto.set_bone_pose_rotation(_cuerpo_cobra[k], _reposo_cobra[k] * Quaternion(_eje_cobra[k], onda))
	# La capucha: alzada y quieta; avisando, se echa atrás; mordiendo, se tira.
	_pivote.rotation.x = 0.12 * float(_preparando) - 0.3 * _mordida
	_pivote.position.z = -0.3 * _mordida
