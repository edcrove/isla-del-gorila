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
## Control de PS5 (DualSense, por USB o Bluetooth): ver CONTROLES.md. Los
## textos que nombran teclas muestran los botones de PS si lo último que se
## tocó fue el control (ver nombre()).

signal control_cambiado(joystick: bool)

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

## Joystick (el esquema de siempre): palanca izquierda camina, la derecha
## mueve la cámara (arriba mira al cielo), gatillo derecho o R1 dispara.
const PALANCAS := {
	"izquierda": [[JOY_AXIS_LEFT_X, -1.0]],
	"derecha": [[JOY_AXIS_LEFT_X, 1.0]],
	"adelante": [[JOY_AXIS_LEFT_Y, -1.0]],
	"atras": [[JOY_AXIS_LEFT_Y, 1.0]],
	"camara_izquierda": [[JOY_AXIS_RIGHT_X, -1.0]],
	"camara_derecha": [[JOY_AXIS_RIGHT_X, 1.0]],
	"camara_arriba": [[JOY_AXIS_RIGHT_Y, -1.0]],
	"camara_abajo": [[JOY_AXIS_RIGHT_Y, 1.0]],
	"disparar": [[JOY_AXIS_TRIGGER_RIGHT, 1.0]],
	"correr": [[JOY_AXIS_TRIGGER_LEFT, 1.0]],
}

## En el DualSense: A es ✕, B es ○, X es □, Y es △, START es Options.
## Godot 4.7 no trae ✕ ni ○ en ui_accept y ui_cancel: sin esto, el control no
## apretaba ningún botón de los menús. L1 y R1 cambian de pestaña en Ajustes.
const BOTONES_JOYSTICK := {
	"disparar": [JOY_BUTTON_RIGHT_SHOULDER],
	"cambiar_arma": [JOY_BUTTON_Y],
	"agacharse": [JOY_BUTTON_B],
	"saltar": [JOY_BUTTON_A],
	"correr": [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_LEFT_STICK],
	"pausa": [JOY_BUTTON_START, JOY_BUTTON_TOUCHPAD],
	"ui_accept": [JOY_BUTTON_A],
	"ui_cancel": [JOY_BUTTON_B],
	"pestana_anterior": [JOY_BUTTON_LEFT_SHOULDER],
	"pestana_siguiente": [JOY_BUTTON_RIGHT_SHOULDER],
}

## Zona muerta de las palancas y del gatillo (Godot trae 0,5: había que
## inclinar media palanca para que el personaje arrancara).
const ZONAS_MUERTAS := {
	"adelante": 0.2, "atras": 0.2, "izquierda": 0.2, "derecha": 0.2,
	"camara_izquierda": 0.15, "camara_derecha": 0.15, "camara_arriba": 0.15, "camara_abajo": 0.15,
	"disparar": 0.3,
	# L2 corre pasado un tercio del recorrido del gatillo.
	"correr": 0.3,
}

## Cuánto hay que mover una palanca para que cuente como "usando el control"
## (los DualSense tiemblan un poco en el centro).
const UMBRAL_PALANCA := 0.4

## Cómo se nombra cada acción en los textos, con teclado o con el control.
const NOMBRES_TECLADO := {
	"adelante": "flechas o W A S D", "correr": "Shift", "agacharse": "C o Enter",
	"disparar": "Espacio o clic", "apuntar": "mouse", "camara": "Z y X, o coma y punto",
	"cambiar_arma": "Q", "pausa": "Esc", "saltar": "E",
}
const NOMBRES_PS := {
	"adelante": "palanca izquierda", "correr": "L1, L2 o L3", "agacharse": "○",
	"disparar": "R2 o R1", "apuntar": "palanca derecha", "camara": "palanca derecha",
	"cambiar_arma": "△", "pausa": "Options", "saltar": "✕",
}

## Si lo último que se tocó fue un control (cambia solo, con cada tecla, clic
## o palanca), y cuál: la vibración va a ese.
var usando_joystick := false
var dispositivo := 0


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
	for accion in PALANCAS:
		_asegurar_accion(accion)
		for palanca: Array in PALANCAS[accion]:
			var evento := InputEventJoypadMotion.new()
			evento.axis = palanca[0]
			evento.axis_value = palanca[1]
			InputMap.action_add_event(accion, evento)
	for accion in BOTONES_JOYSTICK:
		_asegurar_accion(accion)
		for boton in BOTONES_JOYSTICK[accion]:
			var evento := InputEventJoypadButton.new()
			evento.button_index = boton
			InputMap.action_add_event(accion, evento)
	for accion: String in ZONAS_MUERTAS:
		InputMap.action_set_deadzone(accion, ZONAS_MUERTAS[accion])
	get_tree().root.theme = tema_con_foco()
	Input.joy_connection_changed.connect(_al_conectar_control)
	for id in Input.get_connected_joypads():
		_al_conectar_control(id, true)
	# Arranca como quedó la última vez (las pruebas sin pantalla no tocan la ventana).
	if DisplayServer.get_name() != "headless" and Ajustes.numero("pantalla_completa") == 1:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _asegurar_accion(accion: String) -> void:
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)


## Antes que los menús y el juego: solo anota con qué se está jugando.
func _input(event: InputEvent) -> void:
	var joystick := usando_joystick
	if event is InputEventJoypadButton:
		joystick = true
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) >= UMBRAL_PALANCA:
			joystick = true
	elif event is InputEventKey or event is InputEventMouseButton:
		joystick = false
	elif event is InputEventMouseMotion:
		if (event as InputEventMouseMotion).relative.length() > 4.0:
			joystick = false
	if joystick and (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		dispositivo = event.device
	if joystick != usando_joystick:
		usando_joystick = joystick
		control_cambiado.emit(joystick)


func _al_conectar_control(id: int, conectado: bool) -> void:
	if conectado:
		print("Control conectado (%d): %s" % [id, Input.get_joy_name(id)])
	else:
		print("Control desconectado (%d)" % id)


## Cómo nombrar una acción en un texto ("Agachate (C o Enter)" o "(○)").
func nombre(accion: String) -> String:
	var nombres := NOMBRES_PS if usando_joystick else NOMBRES_TECLADO
	return nombres.get(accion, accion)


## La ayuda de la pausa, según con qué se esté jugando.
func texto_controles() -> String:
	if usando_joystick:
		return "\n".join([
			"Moverse: palanca izquierda      Correr: L1, L2 o L3",
			"Cámara y puntería: palanca derecha",
			"Disparar: R2 o R1      Saltar: ✕      Agacharse: ○      Cambiar arma: △",
			"Trepar: caminá contra una roca de las que se trepan; arriba sube, abajo baja",
			"Pausa: Options      En los menús: ✕ elige, ○ vuelve",
		])
	var lineas := [
		"Moverse: flechas o W A S D",
		"Correr: Shift      Saltar: E      Agacharse: Enter o C",
		"Disparar: Espacio o clic      Apuntar: mouse",
		"Girar la cámara sin mouse: Z y X, o coma y punto",
		"Cambiar arma: Q      Pausa: Esc",
		"Trepar: caminá contra una roca de las que se trepan; adelante sube, atrás baja",
		"Sonido sí/no: M      Pantalla completa: F",
	]
	# Con un control enchufado (aunque se esté usando el teclado), sus botones.
	if not Input.get_connected_joypads().is_empty():
		lineas.append("Con el control: palanca izquierda se mueve, R2 dispara, ✕ salta, Options pausa")
	return "\n".join(lineas)


## Vibración suave en el control que se está usando (con teclado, nada).
## "debil" y "fuerte" van de 0 a 1: el motor chico y el grande.
func vibrar(debil: float, fuerte: float, segundos: float) -> void:
	if usando_joystick:
		Input.start_joy_vibration(dispositivo, debil, fuerte, segundos)


## Palanca a medio camino, giro a menos de la mitad: apuntar fino sin perder
## el giro rápido a fondo. Con teclas (1 o 0) no cambia nada.
static func curva(valor: float) -> float:
	return signf(valor) * pow(absf(valor), 1.6)


## Borde dorado en el botón (o control) que tiene el foco: con el control o
## las flechas se ve dónde se está parado. Va en la ventana raíz, así vale
## para todos los menús sin tocar cada botón.
static func tema_con_foco() -> Theme:
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.border_color = Color(1.0, 0.8, 0.3)
	foco.set_border_width_all(3)
	foco.set_corner_radius_all(6)
	foco.set_expand_margin_all(3)
	var tema := Theme.new()
	for tipo in ["Button", "CheckButton", "OptionButton", "LineEdit", "HSlider", "SpinBox"]:
		tema.set_stylebox("focus", tipo, foco)
	tema.set_stylebox("tab_focus", "TabBar", foco)
	return tema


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
