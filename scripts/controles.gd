extends Node
## Registra las acciones de teclado y mouse al arrancar (autoload "Controles").
## Flechas y WASD hacen lo mismo. Shift (izquierdo o derecho) corre;
## C o Enter agachan, así cada esquema tiene su tecla cerca.

const TECLAS := {
	"adelante": [KEY_W, KEY_UP],
	"atras": [KEY_S, KEY_DOWN],
	"izquierda": [KEY_A, KEY_LEFT],
	"derecha": [KEY_D, KEY_RIGHT],
	"correr": [KEY_SHIFT],
	"agacharse": [KEY_C, KEY_ENTER, KEY_KP_ENTER],
	"disparar": [KEY_SPACE],
	"cambiar_arma": [KEY_Q],
	"pausa": [KEY_ESCAPE, KEY_P],
}

const BOTONES_MOUSE := {
	"disparar": [MOUSE_BUTTON_LEFT],
}


func _ready() -> void:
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


func _asegurar_accion(accion: String) -> void:
	if not InputMap.has_action(accion):
		InputMap.add_action(accion)
