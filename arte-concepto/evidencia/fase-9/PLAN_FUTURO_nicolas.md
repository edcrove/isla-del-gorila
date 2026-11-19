# Nicolás, fase 9: qué sigue distinto de la referencia y cómo atacarlo

Escrito al cerrar la vuelta 3 (2026-11-19, con la vuelta 4 en construcción).
Hojas: `nicolas_vuelta<N>_cara.jpg` (referencia | antes | después; frente, 3/4 y perfil)
y `nicolas_vuelta<N>.jpg` (cuerpo entero, de la sesión principal).

## Referencia de cara en 6 vistas

`arte-concepto/referencia-caras-nicolas.png` (2026-11-19, generada con codex a partir de la hoja original): frente, tres cuartos y perfil de los dos lados, y de espaldas, con luz pareja. La hoja original solo trae la cara en tres cuartos; el frente, el perfil y la espalda de esta hoja son una interpretación. Usarla para comparar la cara, el pelo y la barba en cada vista.

Para la forma hay una versión en gris, sin pelo ni barba: `arte-concepto/referencia-caras-nicolas-gris.png` (2026-11-19, codex a partir de la hoja de color). El cráneo, la nuca y lo que tapaba el pelo son una interpretación. La forma se ajusta y se valida primero contra esta hoja, sin texturas; las texturas vuelven después.

## Lo hecho en las vueltas 1 a 4

| Vuelta | Cambio | Resultado en Godot |
|---|---|---|
| 1 | Bronceado más oscuro, barba oscura, cejas más altas, ojos más abiertos, boca sin puchero, pelo castaño con menos volumen | La cara quedó gris y oscura, como una máscara sobre brazos rosados |
| 2 | `_igualar_piel` (el cuerpo toma el tono de la cara: el atlas de MakeHuman trae la cabeza más morena), bronceado cálido, cabeza al 92 %, cuello más grueso, hombros más anchos | Se fue la máscara; quedó naranja, como plástico |
| 3 | Bronceado más marrón y menos saturado, músculos y sol en los brazos, tierra, barba hasta la patilla, nariz más angosta, cejas sin ceño | Tono bronceado marrón; la barba sigue pareja; boca rosada con brillo |
| 4 | Barba con densidad por zona (bigote y mentón tupidos, costados ralos) y borde de 1,4 cm, línea de la boca, bigote sobre el labio, piel más rugosa, ojos más abiertos, cejas con arco | Verificado a las 03:57 (`nicolas_vuelta4.jpg`, prueba 120 de 120): bigote y mentón más densos, línea de la boca marcada, ojos más abiertos. La barba sigue plana y los brazos lisos |

## Sigue distinto, en orden de cuánto se nota

1. **Barba sin volumen.** Está pintada en la piel: en la referencia el bigote y el mentón
   tienen pelo con volumen que rompe la silueta, sobre todo de perfil.
   Cómo: tarjetas cortas de pelo (como `_pelo_tarjetas`) con raíces en la máscara de la
   barba (`_BARBAS`), de 6 a 12 mm, tupidas en bigote y mentón. Ojo con el material de
   Godot (alpha scissor 0,3) y con la lista de mallas de `modelo_humano.gd`.
2. **Pelo con borde en jirones** en la coronilla y sobre la frente. Las tarjetas de 2,6 cm
   con el recorte del alpha scissor dejan puntas cortadas. Cómo: atlas con mechones más
   llenos y puntas más finas (`_hornear_atlas_pelo`), o menos tarjetas más largas arriba;
   revisar `_peinado_nicolas` en la coronilla (dirección hacia atrás, sin volumen).
3. **Cara ancha y plana de frente, pómulos sin sombra.** La forma se ajustó en noviembre
   a 3 mm contra los puntos de la hoja, pero en Godot la cara se ve ancha. Cómo:
   `superponer_rostro("nicolas")` para ver el contorno; probar `head-scale-horiz-decr`
   0,15 y `cheek-volume-decr` más alto con `ajustar_perfil`, sin perder el perfil.
4. **Labios.** Siguen un poco rosados y con el de abajo grueso. Cómo: si la vuelta 4 no
   alcanza, pintar los labios con el tono de la piel x0,9 en vez del rosado
   (`color_labios`) y bajar `mouth-lowerlip-volume`.
5. **Ojos.** En la referencia son gris azulados, entrecerrados por la luz pero con la
   ceja separada del párpado. Cómo: medir en el ROSTRO el alto del ojo y la distancia
   ceja–párpado (en px sobre la altura de la cara) y ajustar `eye-height2` y
   `eyebrows-trans-up` con esos números.
6. **Brazos.** La definición del antebrazo casi no se nota en Godot. Cómo: subir
   `musculos_geometria` (forma, no solo normal map) a 2,5 como Valentina y mirar
   los antebrazos de cerca con `.medir/brazos.tscn`.
7. **Cuello de la camisa.** En la referencia es un cuello camisero abierto que deja ver el
   collar; la camisa de MakeHuman tiene un cuello chico. Es ropa: `_escote_abierto` más
   profundo y un cuello con solapas (pieza nueva).

## Cómo trabajar (lo aprendido)

- Cada export cuesta unos 20 minutos de import: la sesión principal corre el import; avisar
  "exporté" con la hora y agrupar cambios.
- Sin el Blender MCP, `Blender -b -noaudio --python construir.py` con el lock.
- Medir el color en Godot contra la referencia y comparar en lineal; el tono del atlas de
  MakeHuman no es parejo (cabeza más morena que el cuerpo).
- La hoja de cara: `.medir/zz_cara.tscn` (frente, 3/4 y perfil) y `.medir/zz_hoja_f9.sh`.
