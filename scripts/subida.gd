extends RefCounted
## (Sin class_name: se carga con preload, ver Jugador.Subida.)
## Subirse a un borde alto saltando (un muro de las ruinas, una columna rota):
## se agarra del borde, cuelga, tira, apoya los antebrazos arriba, sube la
## rodilla, empuja y se para. Es la salida por arriba de la escalada
## (Escalador.salida) para cualquier borde, sin presas: los pies van contra la
## pared.
## Todo en el espacio del borde: x a la derecha del que sube, y desde el borde
## de arriba (0 es arriba), z hacia afuera de la pared (hacia el que sube).

## Desde qué alto (sobre el piso del que salta) y hasta qué alto se sube así.
## Hasta ALTO_MINIMO alcanza con el salto; más de ALTO_MAXIMO no llega.
const ALTO_MINIMO := 0.8
const ALTO_MAXIMO := 1.75
## Cuánto tarda: más cuanto más alto.
const TIEMPO := Vector2(1.0, 1.4)
## Dónde queda parado arriba, desde el borde.
const ADENTRO := 0.45

## El borde, en el mundo: origen en el canto, z hacia el que sube.
var borde := Transform3D()
## Cuánto mide desde el piso del que sube.
var alto := 1.0
var dura := 1.0
## Dónde estaba el cuerpo (los pies) al agarrarse, en el espacio del borde.
var _inicio := Vector3.ZERO


func armar(canto: Vector3, hacia_afuera: Vector3, alto_del_borde: float, pies: Vector3) -> void:
	var z := Vector3(hacia_afuera.x, 0.0, hacia_afuera.z).normalized()
	borde = Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), canto)
	alto = alto_del_borde
	dura = lerpf(TIEMPO.x, TIEMPO.y, clampf((alto_del_borde - 1.0) / (ALTO_MAXIMO - 1.0), 0.0, 1.0))
	_inicio = borde.affine_inverse() * pies


## La pose en "t" (0: recién agarrado, 1: parado arriba), como la de
## Escalador.salida: dónde va el cuerpo y cuánto se inclina, las manos y los
## pies con su peso, el torso y adónde mira.
func pose(t: float) -> Dictionary:
	var piso := -alto
	# Colgado: los pies no más abajo que el piso, ni más arriba que 0,9 m del borde.
	var colgado := clampf(_inicio.y - 0.05, piso, -0.9)
	var claves := [
		[0.0, Vector3(_inicio.y, _inicio.z, 0.0)],
		[0.15, Vector3(colgado, 0.35, 0.06)],
		[0.42, Vector3(maxf(-0.8, colgado), 0.3, -0.22)],
		[0.58, Vector3(-0.5, 0.22, -0.5)],
		[0.75, Vector3(-0.25, 0.08, -0.55)],
		[0.9, Vector3(0.0, -0.3, -0.18)],
		[1.0, Vector3(0.02, -ADENTRO, 0.0)],
	]
	var cuerpo := _entre(claves, t)
	var lugares := {}
	for lado: float in [1.0, -1.0]:
		var miembro := "mano_d" if lado > 0.0 else "mano_i"
		var demora := 0.0 if lado > 0.0 else 0.04
		var desde := Vector3(0.3 * lado, -0.15, 0.25)
		var mano := _mover(desde, Vector3(0.3 * lado, 0.03, -0.1), t, demora, 0.12 + demora)
		mano = _mover(mano, Vector3(0.27 * lado, 0.03, -0.36), t, 0.42 + demora, 0.56)
		mano = _mover(mano, Vector3(0.22 * lado, 0.03, -0.3), t, 0.72, 0.85)
		lugares[miembro] = mano
	# Los pies: contra la pared mientras tira (no más abajo que el piso), el
	# derecho sube al borde con la rodilla arriba y el izquierdo llega parado.
	var en_la_pared := func(lado: float, y: float) -> Vector3:
		return Vector3(0.15 * lado, maxf(y, piso + 0.05), 0.05)
	var pie_d := _mover(Vector3(0.15, _inicio.y, _inicio.z), en_la_pared.call(1.0, colgado + 0.05), t, 0.0, 0.15)
	pie_d = _mover(pie_d, en_la_pared.call(1.0, -0.85), t, 0.2, 0.42)
	pie_d = _mover(pie_d, Vector3(0.15, 0.03, -0.14), t, 0.56, 0.74)
	pie_d = _mover(pie_d, Vector3(0.12, 0.03, -ADENTRO), t, 0.88, 1.0)
	var pie_i := _mover(Vector3(-0.15, _inicio.y, _inicio.z), en_la_pared.call(-1.0, colgado + 0.2), t, 0.03, 0.18)
	pie_i = _mover(pie_i, en_la_pared.call(-1.0, -0.65), t, 0.26, 0.48)
	pie_i = _mover(pie_i, Vector3(-0.12, 0.03, -ADENTRO + 0.05), t, 0.8, 0.97)
	lugares["pie_d"] = pie_d
	lugares["pie_i"] = pie_i
	var mundo := {}
	for miembro: String in lugares:
		mundo[miembro] = borde * (lugares[miembro] as Vector3)
	var agarra := smoothstep(0.0, 0.08, t)
	var suelta_manos := agarra * (1.0 - smoothstep(0.84, 0.95, t))
	var suelta_pies := smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.9, 1.0, t))
	var torso := _entre([
		[0.0, Vector3.ZERO],
		[0.15, Vector3(-0.05, 0.0, 0.0)],
		[0.42, Vector3(0.22, 0.0, 0.0)],
		[0.58, Vector3(0.32, 0.0, 0.0)],
		[0.75, Vector3(0.28, -0.12, 0.06)],
		[0.9, Vector3(0.12, -0.05, 0.0)],
		[1.0, Vector3.ZERO],
	], t)
	var mira := _entre([
		[0.0, Vector3(0.0, 0.1, -0.1)],
		[0.5, Vector3(0.0, 0.0, -0.6)],
		[0.75, Vector3(0.1, 0.0, -0.5)],
		[1.0, Vector3(0.0, 1.6, -4.0)],
	], t)
	return {
		"cuerpo": borde * Vector3(0.0, cuerpo.x, cuerpo.y),
		"inclinacion": cuerpo.z,
		"objetivos": mundo,
		"pesos": {"mano_d": suelta_manos, "mano_i": suelta_manos, "pie_d": suelta_pies, "pie_i": suelta_pies},
		"torso": torso,
		"mirar": borde * mira,
	}


## Hacia dónde mira la pared (hacia el que sube), para EscaladaIK.frente.
func frente() -> Vector3:
	return borde.basis.z


## Dónde queda parado al terminar.
func arriba() -> Vector3:
	return borde * Vector3(0.0, 0.02, -ADENTRO)


func _mover(desde: Vector3, hasta: Vector3, t: float, empieza: float, termina: float) -> Vector3:
	var k := smoothstep(empieza, termina, t)
	var punto := desde.lerp(hasta, k)
	punto.z += sin(k * PI) * 0.1
	return punto


func _entre(claves: Array, t: float) -> Vector3:
	for i in range(1, claves.size()):
		if t <= claves[i][0]:
			var k := smoothstep(claves[i - 1][0], claves[i][0], t)
			return (claves[i - 1][1] as Vector3).lerp(claves[i][1], k)
	return claves[-1][1]
