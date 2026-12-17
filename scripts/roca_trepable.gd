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
## La forma que se ve: la caja partida en caras chicas y corrida por capas,
## como roca de montaña. Se trepa por la caja lisa; choca la caja y la forma.
## En la cara que se trepa la roca visible queda a menos de ESCALON * 2 de la
## caja (el que trepa la sigue tocando); afuera de esa parte, bloques grandes
## que rompen la silueta.
const CARA := 0.4
## A lo alto, más fino: así el escalón entre dos capas queda casi plano (una
## repisa, con nieve) y no una rampa.
const CARA_ALTO := 0.08
## Alto de cada capa (estrato) y cuánto se mete cada una respecto de la de
## abajo. Cada tres capas la roca vuelve a salir (un alero).
const ALTO_CAPA := 0.6
const ESCALON := 0.15
## Cuánto sale la primera capa de cada tanda hacia el que trepa (las capas
## quedan entre +0,17 y -0,13 m de la caja: las manos siguen tocando).
const SALIENTE := 0.17
## Bloques: tamaño (metros) y cuánto se corren las capas a lo ancho.
const TAMANO_BLOQUE := 2.2
const CORRIDA_BLOQUE := 0.07
## Afuera de la parte trepable: cuánto suben los bloques del borde de arriba y
## cuánto salen los de los costados.
const BLOQUES_ARRIBA := 1.8
const BLOQUES_COSTADO := 0.9
const RELIEVE := 0.04

## Para comparar en las capturas: la caja lisa y la forma por capas de antes
## (la del 4/12 a la mañana: franjas parejas, se veía como una caja rayada).
static var forma_lisa := false
static var forma_por_capas := false

## La roca fracturada (lo que se ve en la cara, ver relieve()): bloques de
## unos 1,6 m con la cara cada uno inclinado para su lado, grietas entre ellos,
## repisas sueltas (donde la de abajo sale más que la de arriba queda la nieve)
## y contrafuertes y canaletas a lo alto. En la parte trepable el relieve queda
## a menos de LIMITE_TREPABLE de la caja: las manos y los pies lo tocan.
const TAMANO_FRACTURA := 2.0
const SALE_BLOQUE := 0.16
const INCLINA_BLOQUE := 0.4
const GRIETA := 0.25
const ANCHO_GRIETA := 0.06
## Una segunda fractura, más chica, adentro de cada bloque.
const TAMANO_FRACTURA_CHICA := 0.75
const FRACTURA_CHICA := 0.35
const ALTO_REPISA := 1.1
const SALE_REPISA := 0.5
const CONTRAFUERTE := 0.35
## En la parte trepable: cuánto puede salir y meterse, y cuánto puede salir
## al pie (por donde se llega caminando y se agarra).
const SALE_MAXIMO := 0.45
const METE_MAXIMO := 0.8
const SALE_AL_PIE := 0.15
## Afuera de la parte trepable todo sale bastante más (rompe la silueta).
const AFUERA_MAS := 2.2
## Tamaño de la grilla de la forma: a lo alto más fino, así una repisa queda
## casi plana (con nieve) y no una rampa.
const GRILLA := 0.3
const GRILLA_ALTO := 0.1
## La misma forma, más gruesa, para el choque: lo que se ve afuera de la caja
## (los bloques del borde de arriba y de los costados) también es sólido.
const GRILLA_CHOQUE := 0.6
const GRILLA_ALTO_CHOQUE := 0.3

## Presas: cada cuánto se prueba alrededor del lugar pedido y cuánto queda la
## mano (la muñeca) o el pie (el tobillo) delante de la piedra.
const PASO_PRESA := 0.11
const DELANTE_MANO := 0.06
const DELANTE_PIE := 0.09

var _semilla := 0
var _ondula := FastNoiseLite.new()
var _corta := FastNoiseLite.new()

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
	_semilla = hash(name)
	_ondula.frequency = 0.13
	_ondula.seed = _semilla + 5
	_corta.frequency = 0.45
	_corta.seed = _semilla + 6
	var roca := MeshInstance3D.new()
	var centro := Vector3(0.0, (alto - HUNDIDO) * 0.5, -fondo * 0.5)
	if forma_lisa:
		roca.mesh = caja
	elif forma_por_capas:
		roca.mesh = _forma_de_roca(caja, _semilla, centro)
	else:
		roca.mesh = _forma_fracturada(caja, centro)
		# Antes solo chocaba la caja lisa y el jugador atravesaba los bloques
		# que la rompen afuera de la parte trepable.
		var gruesa := BoxMesh.new()
		gruesa.size = caja.size
		var choque := CollisionShape3D.new()
		choque.shape = _forma_fracturada(gruesa, centro, GRILLA_CHOQUE, GRILLA_ALTO_CHOQUE).create_trimesh_shape()
		choque.position = Vector3(0.0, (alto - HUNDIDO) * 0.5, -fondo * 0.5)
		add_child(choque)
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


## La caja partida en muchas caras y corrida con ruido que depende solo del
## lugar (así las aristas no se abren). Las caras quedan planas (sombreado por
## cara) y la nieve del suelo se queda en las que miran para arriba.
## "centro" es dónde queda la caja respecto del pie de la roca.
func _forma_de_roca(caja: BoxMesh, semilla: int, centro: Vector3) -> ArrayMesh:
	caja.subdivide_width = maxi(int(caja.size.x / CARA), 1)
	caja.subdivide_height = maxi(int(caja.size.y / CARA_ALTO), 1)
	caja.subdivide_depth = maxi(int(caja.size.z / CARA), 1)
	var bloques := FastNoiseLite.new()
	bloques.noise_type = FastNoiseLite.TYPE_CELLULAR
	bloques.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	bloques.frequency = 1.0 / TAMANO_BLOQUE
	bloques.seed = semilla
	var fino := FastNoiseLite.new()
	fino.frequency = 1.3
	fino.seed = semilla + 1
	var ondula := FastNoiseLite.new()
	ondula.frequency = 0.15
	ondula.seed = semilla + 2
	var medio := caja.size * 0.5
	var datos := MeshDataTool.new()
	var plano := SurfaceTool.new()
	plano.create_from(caja, 0)
	plano.deindex()
	datos.create_from_surface(plano.commit(), 0)
	for i in datos.get_vertex_count():
		var p := datos.get_vertex(i)
		# El mismo punto, desde el pie de la roca (y = 0 al pie, z = 0 en la cara).
		var q := p + centro
		var corrida := Vector3(fino.get_noise_3d(q.x, q.y, q.z), fino.get_noise_3d(q.y, q.z, q.x), fino.get_noise_3d(q.z, q.x, q.y)) * RELIEVE
		# Capas: la de cada altura (el borde ondula a lo ancho y cambia de
		# bloque en bloque) se mete ESCALON más que la de abajo; cada tres,
		# vuelve a salir.
		var capa := floorf((q.y + ondula.get_noise_1d(q.x) * 0.5 + bloques.get_noise_2d(q.x, 7.0) * 0.3) / ALTO_CAPA)
		var metida := SALIENTE - ESCALON * posmod(int(capa), 3) + bloques.get_noise_2d(q.x, capa * 11.3) * CORRIDA_BLOQUE
		# Qué tan afuera de la parte trepable está (0 adentro, 1 bien afuera).
		var afuera := smoothstep(medio_ancho_trepable + 0.3, medio_ancho_trepable + 2.5, absf(q.x))
		var bloque := bloques.get_noise_3d(q.x, q.y * 1.4, q.z) * 0.5 + 0.5
		if p.z > medio.z - 0.05:
			corrida.z += metida + afuera * (bloque - 0.5) * BLOQUES_COSTADO
		elif p.z > -medio.z + 0.05 and absf(p.x) > medio.x - 0.05:
			# Los costados: capas que salen y entran, y bloques.
			corrida.x += signf(p.x) * (metida + (bloque - 0.3) * BLOQUES_COSTADO)
		if p.y > medio.y - 0.05:
			# Arriba se camina por la parte trepable: ahí queda plano. Afuera,
			# bloques que suben y rompen el borde.
			corrida.y = afuera * bloque * BLOQUES_ARRIBA
		elif q.y > alto - ALTO_CAPA:
			# La última capa de la cara acompaña a los bloques de arriba.
			corrida.y += afuera * bloque * BLOQUES_ARRIBA * (q.y - (alto - ALTO_CAPA)) / ALTO_CAPA
		datos.set_vertex(i, p + corrida)
	var forma := ArrayMesh.new()
	datos.commit_to_surface(forma)
	var caras := SurfaceTool.new()
	caras.create_from(forma, 0)
	caras.generate_normals()
	caras.generate_tangents()
	return caras.commit()


## Cuánto sale (positivo) o se mete la roca que se ve respecto de la cara de la
## caja, en un punto de la cara: "costado" y "altura" como en punto_de_la_cara.
## Lo usa la forma y también quien trepa, para apoyar manos y pies en la roca.
func relieve(costado: float, altura: float) -> float:
	var afuera := _afuera(costado)
	var total := _fractura(costado, altura, 0, TAMANO_FRACTURA)
	total += _fractura(costado, altura, 3, TAMANO_FRACTURA_CHICA) * FRACTURA_CHICA
	total += _repisas(costado, altura)
	total += _ondula.get_noise_2d(costado, altura * 0.25) * CONTRAFUERTE
	total *= 1.0 + afuera * AFUERA_MAS
	var sale := lerpf(SALE_AL_PIE, SALE_MAXIMO, smoothstep(0.8, 2.0, altura))
	return lerpf(clampf(total, -METE_MAXIMO, sale), total, afuera)


## Lo más que sale la roca a la altura del pecho del que trepa (los pies en
## "altura"): así el torso queda pegado a la roca y no se mete adentro. Manos y
## pies buscan la roca por su cuenta (AnimacionTrepar).
func relieve_del_cuerpo(costado: float, altura: float) -> float:
	var mas := -INF
	for dx: float in [-0.2, 0.0, 0.2]:
		for dy: float in [0.9, 1.2, 1.5]:
			mas = maxf(mas, relieve(costado + dx, altura + dy))
	return mas


## Una presa cerca de (costado, altura): el punto de la roca que mejor se
## agarra o se pisa en unos 22 cm a la redonda, el borde de arriba de un bloque
## o de una repisa (donde la roca de abajo sale más que la de arriba). Devuelve
## el punto en el espacio de la roca, apenas delante de la piedra.
func presa_cerca(costado: float, altura: float, es_pie: bool) -> Vector3:
	var limite := medio_ancho_trepable
	var mejor := Vector3(clampf(costado, -limite, limite), clampf(altura, 0.0, alto), 0.0)
	var mejor_puntaje := -INF
	for i in range(-2, 3):
		for j in range(-2, 3):
			var x := clampf(costado + i * PASO_PRESA, -limite, limite)
			var y := clampf(altura + j * PASO_PRESA, 0.0, alto - 0.05)
			var borde := relieve(x, y - 0.07) - relieve(x, y + 0.07)
			var puntaje := borde - Vector2(x - costado, y - altura).length() * 0.6
			if puntaje > mejor_puntaje:
				mejor_puntaje = puntaje
				mejor = Vector3(x, y, 0.0)
	mejor.z = relieve(mejor.x, mejor.y) + (DELANTE_PIE if es_pie else DELANTE_MANO)
	return mejor


## Qué tan afuera de la parte trepable está (0 adentro, 1 bien afuera).
func _afuera(costado: float) -> float:
	return smoothstep(medio_ancho_trepable + 0.3, medio_ancho_trepable + 2.5, absf(costado))


## Bloques de Voronoi: cada uno con su cara plana inclinada para su lado y una
## grieta en el borde. "plano" separa la cara de los costados (otra fractura).
func _fractura(a: float, b: float, plano: int, tamano: float) -> float:
	var u := a / tamano
	var v := b / (tamano * 0.85)
	var iu := floori(u)
	var iv := floori(v)
	var mejor := INF
	var segundo := INF
	var celda := Vector2i.ZERO
	var centro := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var c := Vector2i(iu + i, iv + j)
			var p := Vector2(c.x + 0.15 + 0.7 * _azar(c, plano, 0), c.y + 0.15 + 0.7 * _azar(c, plano, 1))
			var d := Vector2(u, v).distance_squared_to(p)
			if d < mejor:
				segundo = mejor
				mejor = d
				celda = c
				centro = p
			elif d < segundo:
				segundo = d
	var borde := sqrt(segundo) - sqrt(mejor)
	var sale := (_azar(celda, plano, 2) * 2.0 - 1.0) * SALE_BLOQUE
	sale += ((_azar(celda, plano, 3) * 2.0 - 1.0) * (u - centro.x) + (_azar(celda, plano, 4) * 2.0 - 1.0) * (v - centro.y)) * INCLINA_BLOQUE
	sale -= GRIETA * (1.0 - smoothstep(0.0, ANCHO_GRIETA, borde))
	return sale


## Estratos sueltos, apenas inclinados: cada uno sale distinto, con el cambio
## en 12 cm (casi plano: si el de abajo sale más, queda una repisa con nieve).
## Se cortan a lo ancho, así no son franjas de punta a punta.
func _repisas(costado: float, altura: float) -> float:
	var y := altura + costado * 0.07 + _ondula.get_noise_1d(costado + 40.0) * 0.6
	var franja := floorf(y / ALTO_REPISA)
	var dentro := y / ALTO_REPISA - franja
	var esta := _azar(Vector2i(int(franja), 0), 9, 0) - 0.5
	var abajo := _azar(Vector2i(int(franja) - 1, 0), 9, 0) - 0.5
	var paso := lerpf(abajo, esta, smoothstep(0.0, 0.12 / ALTO_REPISA, dentro))
	var corta := smoothstep(-0.15, 0.25, _corta.get_noise_2d(costado, franja * 3.7))
	return paso * SALE_REPISA * corta


## Un número de 0 a 1 que depende solo de la celda, del plano y de "cual".
func _azar(celda: Vector2i, plano: int, cual: int) -> float:
	var h := hash(Vector4i(celda.x, celda.y, plano * 16 + cual, _semilla))
	return float(h & 0xFFFF) / 65535.0


## La caja partida en caras chicas y corrida según relieve() en la cara, la
## misma fractura (más fuerte) en los costados, y bloques que rompen el borde
## de arriba afuera de la parte trepable. Todo depende solo del lugar (las
## aristas no se abren) y se calcula una vez por punto.
func _forma_fracturada(caja: BoxMesh, centro: Vector3, grilla := GRILLA, grilla_alto := GRILLA_ALTO) -> ArrayMesh:
	caja.subdivide_width = maxi(int(caja.size.x / grilla), 1)
	caja.subdivide_height = maxi(int(caja.size.y / grilla_alto), 1)
	caja.subdivide_depth = maxi(int(caja.size.z / grilla), 1)
	var fino := FastNoiseLite.new()
	fino.frequency = 1.3
	fino.seed = _semilla + 1
	var medio := caja.size * 0.5
	var datos := MeshDataTool.new()
	var plano := SurfaceTool.new()
	plano.create_from(caja, 0)
	plano.deindex()
	datos.create_from_surface(plano.commit(), 0)
	var hechos := {}
	for i in datos.get_vertex_count():
		var p := datos.get_vertex(i)
		if hechos.has(p):
			datos.set_vertex(i, hechos[p])
			continue
		var q := p + centro
		var corrida := Vector3(fino.get_noise_3d(q.x, q.y, q.z), fino.get_noise_3d(q.y, q.z, q.x), fino.get_noise_3d(q.z, q.x, q.y)) * RELIEVE
		var afuera := _afuera(q.x)
		if p.z > medio.z - 0.05:
			corrida.z += relieve(q.x, q.y)
			# El borde de arriba de la parte trepable, gastado (no una arista de caja).
			var gasto := 0.25 + 0.35 * (_ondula.get_noise_1d(q.x * 3.0) * 0.5 + 0.5)
			var al_borde := clampf((q.y - (alto - 0.6)) / 0.6, 0.0, 1.0)
			corrida.z -= al_borde * al_borde * gasto * (1.0 - afuera)
		elif p.z > -medio.z + 0.05 and absf(p.x) > medio.x - 0.05:
			corrida.x += signf(p.x) * (0.25 + _fractura(q.z, q.y, 1 if p.x > 0.0 else 2, TAMANO_FRACTURA) * (1.0 + AFUERA_MAS))
		var bloque := _azar(Vector2i(floori(q.x / 1.7), floori(q.z / 1.7)), 3, 0)
		if p.y > medio.y - 0.05:
			# Arriba se camina por la parte trepable: ahí queda plano. Afuera,
			# bloques que suben y rompen el borde.
			corrida.y = afuera * bloque * BLOQUES_ARRIBA
		elif q.y > alto - ALTO_CAPA:
			corrida.y += afuera * bloque * BLOQUES_ARRIBA * (q.y - (alto - ALTO_CAPA)) / ALTO_CAPA
		hechos[p] = p + corrida
		datos.set_vertex(i, p + corrida)
	var forma := ArrayMesh.new()
	datos.commit_to_surface(forma)
	var caras := SurfaceTool.new()
	caras.create_from(forma, 0)
	caras.generate_normals()
	caras.generate_tangents()
	return caras.commit()
