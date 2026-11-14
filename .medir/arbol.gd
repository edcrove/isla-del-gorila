extends SceneTree
func _init() -> void:
	for ruta in ["res://assets/modelos/personajes_realistas/valentina.gltf", "res://assets/modelos/personajes_realistas/animaciones_humanoide.glb"]:
		var s: Node = load(ruta).instantiate()
		print("== ", ruta)
		_imprimir(s, s, 0)
	quit()
func _imprimir(raiz: Node, n: Node, nivel: int) -> void:
	if nivel > 3: return
	var extra := ""
	if n is Skeleton3D: extra = " huesos=%d %s" % [n.get_bone_count(), n.get_bone_name(0)]
	if n is AnimationPlayer: extra = " anims=%d" % n.get_animation_list().size()
	print("  ".repeat(nivel), raiz.get_path_to(n), " <", n.get_class(), ">", extra)
	for h in n.get_children(): _imprimir(raiz, h, nivel + 1)
