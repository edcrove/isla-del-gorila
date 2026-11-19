# Valentina, forma vueltas 7 a 9 (2026-11-19): formas propias por código

Hoja: `valentina_forma_9_a.jpg` (arriba la referencia, abajo el modelo en arcilla). `valentina_forma_7_nuca.jpg`: perfil y espalda de la referencia, la vuelta 6 y la 7.

## Qué cambió

- Paso nuevo `_formas_propias` en `tools/blender_mpfb.py`: empujes por zona (elipsoide con caída coseno) y suavizado laplaciano, en la shape key `Ajuste.formas`. Solo Valentina tiene la clave `formas_propias`.
- `defectos_forma(quien)` en `tools/blender_comparar.py`: ángulo máximo y percentil 95 entre caras vecinas de la piel, por zona.
- La medición usa imágenes planas (emisión, sin luz): con la arcilla iluminada, la sombra bajo el occipital cortaba la silueta y parte del "escalón" medido en la vuelta 6 era sombra.
- Vuelta 7: nuca hacia atrás, relleno bajo el occipital, coronilla. Vuelta 8: cuello alto en arco, occipital bajo pasado a la bóveda, suavizado de la base del cráneo. Vuelta 9: relleno del surco de la mejilla, pómulo más arriba y afuera, suavizado de la mejilla.

## Medidas

| Control | Vuelta 6 | Vuelta 7 | Vuelta 9 | Límite |
|---|---|---|---|---|
| Perfil por atrás, máximo | 0,11 (con sombra) | 0,04 | 0,06 | 0,06 |
| Espalda fila por fila, máximo | 0,45 (con sombra) | 0,16 | 0,15 (borde de oreja) | 0,06 |
| Espalda sin filas de oreja, máximo | sin medir | sin medir | 0,064 | 0,06 |
| Pliegue de la nuca, máximo | sin medir | 34,2° | 20,8° | 27° (malla sin formas) |
| Mejilla, percentil 95 | sin medir | 28,4° | 19,7° | sin fijar |
| Rasgos fuera | 1 de 12 | 1 de 12 | 0 de 12 | 2 |
| Resultado | NO PASA | NO PASA | NO PASA (solo espalda, por orejas) | |

## Opinión de codex sobre la vuelta 9 (3 corridas, mediana)

General 5; cráneo 7; nuca 4; frente y sienes 6; cejas y órbitas 5; ojos 5; nariz 6; pómulos y mejillas 4; boca 4; mandíbula y mentón 4; orejas 5; cuello 4. Misma persona: 0 de 3. Escalón de la nuca 7 sobre 10 (0 = no hay); surco de la mejilla 6 sobre 10.

Este pedido no es el del juez de la vuelta 6 (otra hoja, otra luz): los puntajes no se comparan entre sí.

## Sin verificar

- Codex sigue marcando escalón y surco aunque los pliegues medidos bajaron. Lectura: lo que queda es de silueta (orejas chicas y cuello alto angosto, vistos de espaldas), no un pliegue. No está comprobado.
- La luz de la hoja de la vuelta 9 es más plana que la de la referencia y puede esconder huecos.
- Codex se contradice entre corridas en varias direcciones (mentón adelante o atrás, punto alto del cráneo).
- Nada de esto está exportado ni importado al juego.
