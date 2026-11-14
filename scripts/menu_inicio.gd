extends Control
## Pantalla de inicio: nombre del juego, "Jugar" y los récords.

var _records: Control


func _ready() -> void:
	Pantallas.fondo_selva(self)
	var caja := Pantallas.caja_centrada(self)
	caja.add_child(Pantallas.titulo("La Isla del Gorila", 76))
	caja.add_child(Pantallas.texto("Cruzá la selva, vencé al gorila y escapá con el tesoro", 24))
	caja.add_child(Pantallas.espacio(24))
	var jugar := Pantallas.boton("Jugar", Partida.ir_a.bind(Partida.ESCENA_SELECCION))
	caja.add_child(jugar)
	caja.add_child(Pantallas.boton("Récords", _mostrar_records))
	caja.add_child(Pantallas.boton("Pantalla completa (F)", Controles.alternar_pantalla_completa))
	caja.add_child(Pantallas.boton("Salir", get_tree().quit))
	jugar.grab_focus()
	_records = Pantallas.tabla_records(Records.lista())
	_records.visible = false
	caja.add_child(_records)
	Sonido.musica("menu")
	Sonido.ambiente("")
	ModeloHumano.precalentar(self)


func _mostrar_records() -> void:
	_records.visible = not _records.visible
