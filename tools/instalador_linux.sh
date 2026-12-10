#!/bin/sh
# Instalador de La Isla del Gorila @VERSION@ para Linux (64 bits, x86_64).
# Instala en la carpeta del usuario (sin sudo) y agrega el juego al menú.
#   sh La-Isla-del-Gorila-@VERSION@-Linux-Instalador.run              instala
#   sh La-Isla-del-Gorila-@VERSION@-Linux-Instalador.run --desinstalar  lo borra
# Los datos van al final de este archivo, después de la línea __DATOS__.
set -e
DATOS="${XDG_DATA_HOME:-$HOME/.local/share}"
DESTINO="$DATOS/la-isla-del-gorila"
MENU="$DATOS/applications/la-isla-del-gorila.desktop"
ATAJO="$HOME/.local/bin/la-isla-del-gorila"

if [ "$1" = "--desinstalar" ]; then
	rm -rf "$DESTINO" "$MENU" "$ATAJO"
	echo "La Isla del Gorila se desinstaló."
	exit 0
fi

echo "Instalando La Isla del Gorila @VERSION@ en $DESTINO ..."
LINEA=$(awk '/^__DATOS__$/ { print NR + 1; exit 0 }' "$0")
rm -rf "$DESTINO"
mkdir -p "$DESTINO" "$DATOS/applications" "$HOME/.local/bin"
tail -n +"$LINEA" "$0" | tar -xzf - -C "$DESTINO"
chmod +x "$DESTINO/la-isla-del-gorila.x86_64"
ln -sf "$DESTINO/la-isla-del-gorila.x86_64" "$ATAJO"
cat > "$MENU" <<FIN
[Desktop Entry]
Type=Application
Name=La Isla del Gorila
Comment=Aventura en la selva, la montaña y la sabana
Exec="$DESTINO/la-isla-del-gorila.x86_64"
Path=$DESTINO
Icon=$DESTINO/icono.png
Terminal=false
Categories=Game;
FIN
chmod +x "$MENU"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DATOS/applications" >/dev/null 2>&1 || true
echo "Listo. Abrilo desde el menú de aplicaciones o con: la-isla-del-gorila"
echo "Para desinstalarlo: sh $(basename "$0") --desinstalar"
exit 0
__DATOS__
