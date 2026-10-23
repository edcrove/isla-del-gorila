extends SceneTree
## Pasa las texturas .dds de assets/modelos/selva a .png de hasta 1024 px
## y corrige los .mtl para que las usen. Uso:
## godot --headless --script res://tools/dds_a_png.gd

const CARPETA := "res://assets/modelos/selva/"
const TAMANO_MAX := 1024


func _init() -> void:
	for modelo in DirAccess.get_directories_at(CARPETA):
		var carpeta := CARPETA + modelo + "/"
		var cambios := {}
		for archivo in DirAccess.get_files_at(carpeta):
			if archivo.get_extension().to_lower() != "dds":
				continue
			var imagen := Image.new()
			if imagen.load_dds_from_buffer(FileAccess.get_file_as_bytes(carpeta + archivo)) != OK:
				push_error("no se pudo leer " + archivo)
				continue
			if imagen.is_compressed():
				imagen.decompress()
			if imagen.has_mipmaps():
				imagen.clear_mipmaps()
			var lado := maxi(imagen.get_width(), imagen.get_height())
			if lado > TAMANO_MAX:
				var escala := float(TAMANO_MAX) / lado
				imagen.resize(int(imagen.get_width() * escala), int(imagen.get_height() * escala))
			var nuevo := archivo.get_basename() + ".png"
			imagen.save_png(carpeta + nuevo)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(carpeta + archivo))
			cambios[archivo] = nuevo
		for archivo in DirAccess.get_files_at(carpeta):
			if archivo.get_extension() != "mtl":
				continue
			var texto := FileAccess.get_file_as_string(carpeta + archivo)
			for viejo in cambios:
				texto = texto.replace(" " + viejo + "\n", " " + cambios[viejo] + "\n")
			FileAccess.open(carpeta + archivo, FileAccess.WRITE).store_string(texto)
		print(modelo, ": ", cambios.size(), " texturas convertidas")
	quit()
