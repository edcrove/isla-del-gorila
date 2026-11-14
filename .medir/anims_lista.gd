extends SceneTree
func _init() -> void:
	var s: Node = load("res://assets/modelos/personajes_realistas/animaciones_humanoide.glb").instantiate()
	print((s.find_child("AnimationPlayer") as AnimationPlayer).get_animation_list())
	quit()
