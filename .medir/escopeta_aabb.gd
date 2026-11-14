extends SceneTree
func _init() -> void:
	var n: Node3D = load("res://assets/modelos/armas/escopeta.glb").instantiate()
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var p: Node = m
		while p != n:
			t = (p as Node3D).transform * t
			p = p.get_parent()
		print(m.name, " ", t * m.get_aabb())
	quit()
