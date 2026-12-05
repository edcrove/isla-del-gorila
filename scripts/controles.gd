extends Node
## Registra las acciones de teclado y mouse al arrancar (autoload "Controles").
## Flechas y WASD hacen lo mismo. Shift (izquierdo o derecho) corre;
## C o Enter agachan, así cada esquema tiene su tecla cerca.
## F pone o saca la pantalla completa en cualquier pantalla (F11 en Mac
## muestra el escritorio, por eso no se usa). I muestra los datos de depuración.
## E (o la tecla de al lado del Shift derecho: "-" en el teclado español, "/"
## en el inglés) salta: Espacio ya dispara y sin mouse es la única forma.
## M apaga o prende el sonido. Z y X, o coma y punto, giran la cámara (para
## jugar sin mouse: cada esquema tiene su par de teclas cerca).

const TECLAS := {
	"adelante": [KEY_W, KEY_UP],
	"atras": [KEY_S, KEY_DOWN],
	"izquierda": [KEY_A, KEY_LEFT],
	"derecha": [KEY_D, KEY_RIGHT],
	"correr": [KEY_SHIFT],
	"agacharse": [KEY_C, KEY_ENTER, KEY_KP_ENTER],
	"saltar": [KEY_E, KEY_SLASH],
	"disparar": [KEY_SPACE],
	"cambiar_arma": [KEY_Q],
	"camara_izquierda": [KEY_Z, KEY_COMMA],
	"camara_derecha": [KEY_X, KEY_PERIOD],
	"pausa": [KEY_ESCAPE, KEY_P],
	"pantalla_completa": [KEY_F],
	"depurar": [KEY_I],
	"silenciar": [KEY_M],
}

const BOTONES_MOUSE := {
	"disparar": [MOUSE_BUTTON_LEFT],
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for accion in TECLAS:
		_asegurar_accion(accion)
		for tecla in TECLAS[accion]:
			var evento := InputEventKey.new()
			evento.physical_keycode = tecla
			InputMap.action_add_event(accion, evento)
	for accion in BOTONES_MOUSE:
		_asegurar_accion(accion)
		for boton in BOTONES_MOUSE[accion]:
			var evento := InputEventMouseButton.new()
			evento.button_index = boton
			InputMap.action_add_event(accion, evento)
	# Arranca como quedó la última vez (las pruebas sin pantalla no tocan la ventana).
	if DisplayServer.get_name() != "headless" and Ajustes.numero("pantalla_completa") == 1:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _asegurar_accion(accion: String) -> void:
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pantalla_completa"):
		alternar_pantalla_completa()
		get_viewport().set_input_as_handled()


## Entre pantalla completa y ventana grande (antes volvía a una ventana chica).
func alternar_pantalla_completa() -> void:
	var completa := DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if completa else DisplayServer.WINDOW_MODE_MAXIMIZED
	)
	Ajustes.guardar_numero("pantalla_completa", 1 if completa else 0)
