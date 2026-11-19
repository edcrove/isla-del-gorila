# Valentina: cara, cuello y hombros, qué sigue distinto de la referencia

Escrito después de la vuelta 3 de la fase 9 (2026-11-19). Todo se cambia en
`PERSONAJES["valentina"]` de `tools/blender_mpfb.py`; lo probado y descartado
queda comentado ahí como "(Con X se veía Y)".

## Referencia de cara en 6 vistas

`arte-concepto/referencia-caras-valentina.png` (2026-11-19, generada con codex a partir de la hoja original): frente, tres cuartos y perfil de los dos lados, y de espaldas, con luz pareja. La hoja original solo trae la cara en tres cuartos; el frente, el perfil y la espalda de esta hoja son una interpretación. Dos diferencias con la original: la vista de frente tiene la cara más angosta que la de tres cuartos, y los ojos salieron avellana en lugar de gris azulado. En esos dos puntos manda la hoja original.

Para la forma hay una versión en gris, sin pelo: `arte-concepto/referencia-caras-valentina-gris.png` (2026-11-19, codex a partir de la hoja de color). El cráneo, la nuca y lo que tapaba el pelo son una interpretación. La forma se ajusta y se valida primero contra esta hoja, sin texturas; las texturas vuelven después.

## Lo que ya cambió

- Ojos más chicos, almendrados y con el párpado pesado; ojos gris azulado.
- Cabeza en escala 1.0 (con 1.07, como la hoja, se veía de muñeca).
- Cara más llena: pómulos, mejillas, mandíbula más corta, comisuras arriba.
- Cejas más gruesas con arco suave, sin fruncir.
- Pelo: línea del pelo 1,5 cm más baja con tarjetas, mechón que cruza la
  frente, mechones ondulados desde las sienes, cuero cabelludo pintado del
  color del pelo solo debajo del pelo pegado al cráneo.
- Cuello más corto y grueso, trapecio nuevo (`_trapecio`) y hombros más anchos.

Vuelta 4: mechones sueltos hasta la mandíbula (antes llegaban a los
hombros), cara en óvalo que afina al mentón, ojos apenas más juntos, línea
del pelo 2,5 cm más baja, pintura del cuero cabelludo solo de las orejas
para arriba (pintaba puntos en el cuello) y pecas en 0.65. En Blender:
perfil 2,14 mm (2,69 al empezar) y ROSTRO 6,25 px (7,09 al empezar).
Verificado en Godot el 2026-11-19 a las 02:36 (`valentina_vuelta4.jpg`, import
al día y prueba de reglas 120 de 120): los mechones llegan a la mandíbula, la
cara afina al mentón y el cuello quedó sin puntos. Sigue igual: la frente se
ve alta de frente, y en la coronilla se ven el borde de las tarjetas en
jirones y franjas más claras.

## Lo que sigue distinto

| Diferencia | Por qué | Cómo se atacaría |
|---|---|---|
| El pelo no tiene la masa de la referencia: se ven tarjetas sueltas y huecos | Límite de las tarjetas: cada tira es un mechón plano con alfa; MakeHuman no trae un peinado así | Más capas de tarjetas anchas por debajo (una "base" opaca del color del pelo) y menos tiras finas encima; o un peinado esculpido como malla con textura de mechones |
| La piel es lisa y pareja, sin el brillo y la sombra de la referencia | Textura de MakeHuman pintada encima; poca variación de rugosidad; luz de estudio del juego distinta de la de la hoja | Un mapa de oclusión de la cara horneado en Blender, rugosidad más baja en frente y nariz, y comparar con la misma luz que la hoja |
| De 3/4 el contorno de la mandíbula del lado lejano queda adentro del de la referencia (~7 px de error medio en `comparar_rostro`) | Los targets de mejilla y mentón empujan en direcciones acopladas | Un ajuste numérico local con `ajustar_perfil` (pares de cheek y chin) partiendo de estos valores, con tope en lo que ya se vio mal |
| Labios rosados y brillantes, más carnosos que los de la referencia | Color `labios` y rugosidad de la boca | Bajar la saturación de `labios` y subir la rugosidad de la zona de la boca |
| Los mechones de la cara se mueven rígidos con la cabeza | Las tarjetas pesan solo a la cabeza: no hay física | Huesos de pelo con un resorte simple en Godot, si el rendimiento lo permite |
| En la pose de reposo el torso queda girado y de perfil se ve la espalda | La animación Idle de Quaternius | Comparar el perfil en una pose de referencia (A o T) además de Idle |

## Límites

- MPFB: no hay target para el trapecio ni para la línea del pelo; los dos se
  resolvieron con código propio (`_trapecio`, `bajar` en `_pelo_tarjetas`).
- Tiempo: cada export cuesta unos 20 minutos de import en Godot; conviene
  agrupar cambios y mirar antes en Blender con `variantes_cara`.

## Forma de la cara en gris (después de la vuelta 3 de forma)

Etapa de forma sin texturas contra `referencia-caras-valentina-gris.png`,
superpuesta al 50 % por ojos y mentón (`.medir/forma/superpuesta_forma3.png`).
Ya cerca: nariz, hueso de la ceja, labios, ancho de la cara, ángulo de la
mandíbula y largo del cuello (altura 173,0 cm).

| Diferencia | Por qué | Cómo se atacaría |
|---|---|---|
| Ojos todavía algo chicos y con poco párpado marcado | MPFB solo escala el ojo; el pliegue del párpado es pintura o un target de eyefold que los cierra | Probar eyefold-concave/convex y height3 en vivo, con la referencia gris en primer plano de los ojos |
| De perfil el cuello queda grueso y adelantado respecto de la referencia | El cuello de MakeHuman nace más adelante; neck-scale-depth-decr ya está en 0.9 | Bajar el fondo de adelante del cuello con un relieve propio, como `_trapecio`, o head-trans-backward chico |
| Hombros más altos y caídos que en la referencia | La pose de reposo (A) de Blender sube los hombros; en Godot los pone la animación | Medir en Godot (pose del juego), no en Blender; si sigue, `trapecio` en 0 y clavículas marcadas con un relieve |
| Cráneo apenas bajo y largo atrás | La referencia gris lo inventa bajo el pelo; MPFB no tiene target de bóveda | No pasar de la mitad del camino: el pelo lo tapa casi todo |
| La cara de frente es más ancha que la de la hoja gris | A propósito: de frente manda la hoja original, más ancha | Dejarlo así |
