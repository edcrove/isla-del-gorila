extends SceneTree
func _initialize() -> void:
	var m := StandardMaterial3D.new()
	for p in m.get_property_list():
		if "billboard" in p.name or "keep" in p.name: print(p.name)
	quit()
