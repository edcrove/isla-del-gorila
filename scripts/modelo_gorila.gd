class_name ModeloGorila
extends ModeloAnimal
## El gorila: el modelo de Sketchfab (ver ModeloAnimal) movido por código con
## CuerpoGorila en vez de sus cuatro animaciones (andaba a los saltos y el
## ataque duraba 0,2 s). Las patas siguen solas al cuerpo; Gorila le dice qué
## acción hacer, adónde mirar y cuándo lo golpean.

var cuerpo: CuerpoGorila


func armar(nombre: String, largo: float) -> void:
	super.armar(nombre, largo)
	if _animaciones:
		_animaciones.stop()
		_animaciones.active = false
	cuerpo = CuerpoGorila.new()
	_esqueleto.add_child(cuerpo)


## Una acción de CuerpoGorila (pecho, manotazo, embestida, golpe_piso, tirar,
## rugir, frenar).
func accion(nombre: String) -> void:
	if not _muerto:
		cuerpo.hacer(nombre)


## Hacia dónde mira (en el mundo); sin punto, mira alrededor.
func mirar(punto: Vector3) -> void:
	cuerpo.mirar = punto


func dormir(si: bool) -> void:
	cuerpo.dormido = si


## Un tiro desde "desde": se sacude.
func reaccionar(desde: Vector3) -> void:
	if not _muerto:
		cuerpo.reaccionar(desde)


func cansar(cuanto: float) -> void:
	cuerpo.cansar(cuanto)


## La rapidez la mide CuerpoGorila solo (así cuentan también los empujones).
func mover(rapidez: float) -> void:
	_rapidez = rapidez


func preparar(si: bool, _tiempo := 0.5) -> void:
	_preparando = si
	ojos_rojos(si)


func atacar() -> void:
	preparar(false)


func pisoton() -> void:
	accion("pecho")


func morir() -> void:
	_muerto = true
	_ojos.emission_enabled = false
	aviso_rojo(false)
	cuerpo.muerto = true
	cuerpo.hacer("morir")
