#!/bin/bash
# Arma los tres instaladores de La Isla del Gorila en build/instaladores/:
#   Mac:     .dmg con la app y el atajo a Aplicaciones (se arrastra).
#   Windows: instalador .exe (NSIS) con accesos en el menú Inicio y el
#            escritorio, y desinstalador en "Agregar o quitar programas".
#   Linux:   instalador .run (se instala en la carpeta del usuario, sin
#            permisos de administrador) con su ícono en el menú.
# Uso: tools/instaladores.sh [mac] [windows] [linux]   (sin nada: los tres)
# Necesita Godot 4.7.2 con sus plantillas de exportación y, para Windows,
# makensis (brew install makensis).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(grep -m1 'application/short_version=' export_presets.cfg | cut -d'"' -f2)
NOMBRE="La Isla del Gorila"
SALIDA="build/instaladores"
TEMPORAL="build/tmp-instaladores"
QUE=("$@")
[ ${#QUE[@]} -eq 0 ] && QUE=(mac windows linux)
mkdir -p "$SALIDA"

exportar() {  # preset, ruta
	mkdir -p "$(dirname "$2")"
	perl -e 'alarm 3600; exec @ARGV' godot --headless --path . --export-release "$1" "$2" > "build/export-$3.log" 2>&1 || {
		echo "Falló la exportación de $1 (ver build/export-$3.log)"; exit 1; }
	grep -q "ERROR" "build/export-$3.log" && grep "ERROR" "build/export-$3.log" | grep -v "resources still in use\|ObjectDB instances" | head -5 || true
}

hacer_mac() {
	rm -rf "$TEMPORAL/mac" && mkdir -p "$TEMPORAL/mac"
	exportar "macOS" "$TEMPORAL/mac/$NOMBRE.app" mac
	ln -s /Applications "$TEMPORAL/mac/Aplicaciones"
	local dmg="$SALIDA/La-Isla-del-Gorila-$VERSION-Mac.dmg"
	rm -f "$dmg"
	hdiutil create -quiet -volname "$NOMBRE" -srcfolder "$TEMPORAL/mac" -ov -format UDZO "$dmg"
	echo "Mac:     $dmg"
}

hacer_windows() {
	rm -rf "$TEMPORAL/windows" && mkdir -p "$TEMPORAL/windows/juego"
	exportar "Windows Desktop" "$TEMPORAL/windows/juego/$NOMBRE.exe" windows
	cp CREDITOS.md "$TEMPORAL/windows/juego/CREDITOS.txt"
	ffmpeg -y -loglevel error -i assets/graficos/icono.png -vf scale=256:256 "$TEMPORAL/windows/juego/icono.ico"
	local exe="$SALIDA/La-Isla-del-Gorila-$VERSION-Windows-Instalador.exe"
	LC_ALL=en_US.UTF-8 makensis -INPUTCHARSET UTF8 -V2 -DVERSION="$VERSION" -DORIGEN="$PWD/$TEMPORAL/windows/juego" -DSALIDA="$PWD/$exe" tools/instalador_windows.nsi
	echo "Windows: $exe"
}

hacer_linux() {
	rm -rf "$TEMPORAL/linux" && mkdir -p "$TEMPORAL/linux/juego"
	exportar "Linux" "$TEMPORAL/linux/juego/la-isla-del-gorila.x86_64" linux
	cp assets/graficos/icono.png "$TEMPORAL/linux/juego/icono.png"
	cp CREDITOS.md "$TEMPORAL/linux/juego/CREDITOS.md"
	local run="$SALIDA/La-Isla-del-Gorila-$VERSION-Linux-Instalador.run"
	sed "s/@VERSION@/$VERSION/" tools/instalador_linux.sh > "$run"
	COPYFILE_DISABLE=1 tar --no-xattrs --no-mac-metadata -czf - -C "$TEMPORAL/linux/juego" . >> "$run"
	chmod +x "$run"
	echo "Linux:   $run"
}

for sistema in "${QUE[@]}"; do
	"hacer_$sistema"
done
rm -rf "$TEMPORAL"
ls -la "$SALIDA"
