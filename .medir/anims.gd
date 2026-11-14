extends SceneTree
func _initialize() -> void:
	var f: Node = load("res://assets/modelos/personajes/animaciones_humanos.glb").instantiate()
	var ap := f.find_child("AnimationPlayer", true, false) as AnimationPlayer
	print(ap.get_animation_list())
	quit()
