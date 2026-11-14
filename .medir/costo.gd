extends SceneTree
func _initialize() -> void:
	await process_frame
	var serpientes := []
	for i in 9:
		var s := ModeloAnimal.new()
		root.add_child(s)
		s.armar("serpiente", 2.4)
		s.position.x = i * 3.0
		serpientes.append(s)
	await process_frame
	var t0 := Time.get_ticks_usec()
	for f in 120:
		for s in serpientes:
			s.position += -s.transform.basis.z * 0.05
			s.mover(3.0)
			s._reptar()
	print("ms por cuadro con 9 serpientes: ", (Time.get_ticks_usec() - t0) / 1000.0 / 120.0)
	quit()
