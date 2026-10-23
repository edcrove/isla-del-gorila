extends Control
## Pantalla de inicio: nombre del juego y botón "Jugar".


func _ready() -> void:
	Pantallas.fondo_selva(self)
	var caja := Pantallas.caja_centrada(self)
	caja.add_child(Pantallas.titulo("La Isla del Gorila", 76))
	caja.add_child(Pantallas.texto("Cruzá la selva, vencé al gorila y escapá con el tesoro", 24))
	caja.add_child(Pantallas.espacio(24))
	var jugar := Pantallas.boton("Jugar", Partida.ir_a.bind(Partida.ESCENA_SELECCION))
	caja.add_child(jugar)
	caja.add_child(Pantallas.boton("Pantalla completa (F)", Controles.alternar_pantalla_completa))
	caja.add_child(Pantallas.boton("Salir", get_tree().quit))
	jugar.grab_focus()
	Sonido.musica("menu")
	Sonido.ambiente("")
