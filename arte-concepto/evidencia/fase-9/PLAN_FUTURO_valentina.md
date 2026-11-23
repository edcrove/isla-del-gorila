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

## Forma de la cara en gris (después de la vuelta 6 de forma)

Medida contra `referencia-caras-valentina-gris.png` con `.medir/medir_forma.py`
(contornos de frente, perfil y espalda, desvíos fila por fila y 12 rasgos por
puntos) y `.medir/medir_tres_cuartos.py` (contorno lejano en 3/4). Imágenes y
puntos: `.medir/forma/*forma6*`; se generan con `puntos_forma`,
`espalda_alineada` y `tres_cuartos_alineada` de `tools/blender_comparar.py`.
Los valores salen de un ajuste por mínimos cuadrados en vivo sobre unos 20
targets. Resultado: PASA, 0 de 22 contornos y 1 de 12 rasgos fuera, 6 en el
límite; 3/4 dentro de 0,02. Altura 172,7 cm.

| Qué queda | Dif. | Por qué no baja |
|---|---|---|
| Extremo de afuera del ojo más alto | +0,04 | eye-corner1/2 up/down no mueven el ángulo de afuera del anillo de párpados |
| Proyección de nariz y labios, garganta | −0,05 a −0,06 | Al adelantarlos sube el desvío de perfil; mouth-trans-forward con tope 0,4 porque la boca se veía salida |
| Alas de la nariz, labio de abajo, borde de la oreja | ±0,02–0,03 | En el límite; cada uno empuja a otro (ancho de la cara, boca, mejillas) |

Techo de MPFB (lo que los targets no reproducen; necesitaría formas
esculpidas propias o una referencia 3D):

- Estructura del ojo: párpado de arriba grueso con pliegue profundo, borde del
  párpado de abajo y bolsa, arco de la ceja. MPFB solo escala, mueve y pliega
  el ojo entero.
- Forma de los labios: el arco y el volumen del labio de arriba, las comisuras
  hundidas y el surco del mentón. Los targets mueven y escalan la boca entera.
- Planos de la cara: el plano del pómulo, el surco nasogeniano y el ángulo de
  la mandíbula marcado debajo de la oreja. Con los targets de mejilla se ganan
  o se pierden volúmenes redondos, no planos.
- Orejas: el tamaño y la altura llegan; el pliegue interno (hélice, antihélice)
  es el de MakeHuman.
- El parecido de sombreado (SSIM) queda bajo aunque el contorno coincida: el
  interior de la cara es la cara base de MakeHuman.

## Forma en gris, vueltas 7 a 14 (formas propias)

Formas escritas en código en `PERSONAJES["valentina"]["formas_propias"]`
(`_formas_propias`: empujes en elipsoides con caída suave y suavizado
laplaciano, solo sobre la piel). Medición con imágenes planas (sin luz: el
sombreado cortaba la silueta) y luz fija tipo referencia en la hoja.

| Vuelta | Qué | Resultado |
|---|---|---|
| 7–8 | Nuca: relleno del cuello alto en arco, occipital bajo a la bóveda, banda relajada | Perfil por atrás 0,03 / 0,04; nuca 21° de ángulo máximo (27° sin formas); sin línea de espaldas |
| 9–12 | Mejilla: relleno del surco en tres tramos, pómulo arriba y afuera, costados de la boca atrás; cuello 4 % más fino, orejas 10 % más grandes | Surco de la malla base ya no se ve en 3/4; rasgos de frente 1 de 12 fuera |
| 13–14 | Nariz más larga, cabeza menos cuadrada; head-angle-in 0.5→0.2 (la cara estaba inclinada: frente 0,10 adelante y mentón 0,12 atrás) | Perfil de adelante dentro de tolerancia |

Segundo juez (codex, 3 corridas por vuelta): general 4,5 a 5,5 desde la vuelta 9,
sin tendencia; las zonas varían ±1 entre vueltas y en ojos, boca y mandíbula pide
direcciones opuestas de una vuelta a otra. Nunca "misma persona".

Lo que queda y por qué no se resuelve con elipsoides:
- Plano de la mejilla: la referencia tiene pómulo alto con un plano que baja en
  diagonal y mejilla magra; la cara base es ancha y chata. Hace falta esculpir
  el plano (o una referencia 3D para proyectar), no rellenar.
- Ojos y párpados: pliegue y borde del párpado de arriba; el punto del extremo
  del ojo de `puntos_forma` toma el fondo de la cuenca y no responde a los
  targets de ángulo (medida no confiable).
- Boca: forma de los labios y comisuras.
- Orejas de espaldas: bordes 2–3 mm desfasados (0,16 en una fila); de frente y
  de espaldas no coinciden a la vez con los targets.
- Medición: el ancho de las alas de la nariz depende de la mejilla al lado
  (0,30 a 0,42 sin cambiar la nariz); no es confiable con las mejillas rellenas.

## Forma 20: quijada, ojos y nariz (2026-11-19)

Ed, sobre la forma 19: faltaban "la quijada, posición de los ojos y forma de la nariz".

- Ojos: el ojo entero (globo, párpados y pestañas) va 9 mm atrás y el reborde de la ceja 3,5 mm adelante. El párpado queda 0,13 E detrás del nasion (antes 0,07; la referencia, leída en la imagen, 0,17). La esquina de afuera, medida con los vértices reales, sube 0,007 E (referencia 0,036). Ese "0,08" de medir_forma sale de un punto mal tomado. No se tocó.
- Nariz: alas abiertas y redondas a la altura de la punta, y punta más ancha. De perfil, la punta queda 0,18 E sobre la unión con el labio (referencia 0,15, forma 19 0,17). El ángulo nasolabial queda en 110° (referencia 100°, forma 19 108°). La proyección sigue en 0,22.
- Quijada: proyección fuerte sobre la rama y el ángulo, mentón más angosto y redondo (chin-width-decr 0.5, chin-bones 0.5) y el ángulo 5 mm afuera. El pómulo baja a 0.3, lo que saca casi todo el corte de plano del pómulo al mentón.
- El ángulo de la quijada (gonion) no se pudo medir como punto: de frente, el cuello tapa el mentón en la silueta, y de perfil el borde de abajo se pierde contra el cuello.
- medir_forma.py da los mismos 2 contornos y 2 rasgos fuera que la forma 19 (espalda y los dos puntos que no son confiables).

## Forma 21: nariz de perfil, mejilla en 3/4 y ancho de la quijada (2026-11-20)

- Nariz: `nose-point-down 0.25` en lugar de `nose-point-up 0.3`. Punta sobre la unión con el labio 0,144 E (referencia 0,152, forma 20 0,18); ángulo nasolabial 104° (100°, forma 20 110°). Proyección 0,23, labios 0,11.
- Mejilla en 3/4: tres empujes nuevos en `formas_propias` (mejilla llena 4 mm, esquina de la mejilla 8 mm, costado angosto 9 mm hacia adentro).
- Quijada: el ángulo pasa de 5 mm afuera a 3 mm adentro. Medio ancho debajo de las orejas 0,566 E (referencia 0,562, forma 20 0,606).
- Ojos: 12 mm atrás (eran 9) y el reborde de la ceja 4,5 mm adelante (era 3,5).
- Queda: el plano de la mejilla en 3/4 se suavizó pero no desapareció; medir_forma sigue con 2 contornos (espalda) y 2 rasgos (esquina del ojo, ancho de las alas) fuera, como en la 20.

## Forma 22: ojos, labios, mejilla y espalda (2026-11-20)

- Ojos: el ojo va 10 mm atrás (eran 12) en una zona más ancha, con el centro 4 mm afuera, y el reborde de la ceja 3,5 mm. Párpados menos hundidos (push 0.6/0.4), pliegue más marcado (eyefold-concave 1.0, eyefold-down 0.3), height2-decr 0.2 y corner2-up 0. Párpado 0,159 E detrás del nasion, medido en la malla (referencia ~0,17, forma 21 0,152). De frente quedan almendrados; de perfil el ojo todavía se lee como una ranura.
- Labios: upperlip-volume 0.3, lowerlip-volume 0.5, arco 1.0 y la boca 0.2 adelante (era 0.34). Proyección 0,12 (0,11), ancho 0,44.
- Mejilla: 22 pasadas de suavizado (eran 14).
- Espalda: "costado angosto" más adelante y en 11 mm. Desvío máximo 0,18 (forma 21 0,20, forma 20 0,17). Medio ancho de frente 0,578 (0,562).
- Queda: el ángulo nasolabial en la imagen sube a 112° y la punta a 0,132 (forma 21 104° y 0,144) sin tocar la nariz. Viene del volumen del labio de arriba y del cambio de los puntos de los ojos que alinean la imagen.

## Forma 23: última vuelta en gris (2026-11-20)

- Nariz: point-down 0.2 y la zona de "ojo hacia atrás" 3 cm de ancho (con 3,5 corría el puente de la nariz). Punta 0,144 E en la imagen (ref 0,152) y 0,119 en la malla (forma 22 0,112). El ángulo nasolabial sigue en 111° en la imagen: viene del labio de arriba más lleno.
- Labios: tubérculo, picos más juntos, labio de arriba más alto y fino a los costados, comisuras hundidas. El de abajo, como en la 22.
- Bajo el ojo: bag-decr 0.3 (era bag-incr 0.3).
- Quijada: la medida de 0,58 caía en el lóbulo de la oreja. Fila por fila, "costado angosto" en 5 mm coincide con la referencia (0,554 contra 0,550 a 0,52 E). Espalda 0,17.
- Ceja: angle-down 0.15 y reborde 5 mm.
- Codex, tres corridas (.medir/forma/opinion23/): 5/10, "misma persona: no" en las tres. Coinciden al menos dos en: labios salidos (atrás 3–5 mm, menos volumen), surco diagonal de la mejilla (llenar 2–5 mm), mandíbula angosta (ensanchar), comisuras pellizcadas, paso brusco del labio de abajo al mentón, cuello alto ancho (5–8 %), orejas simplificadas, escalón en la base del cráneo (2 de 3) y reborde de la ceja más marcado a los costados (2 de 3).

## Textura 1 de la cara (2026-11-20)

Antes, dos arreglos de forma: sin `mouth-dimples-in` (pellizcaba las comisuras) y "surco de la mejilla", 4 mm hacia afuera. medir_forma igual que la forma 23.

Contra `referencia-caras-valentina.png` (en color):
- Antifaz alrededor de los ojos: lo hacía `modelado_cara` 3.0, que aclaraba la mejilla 18 % y oscurecía las cuencas (ahora hondas) hasta 39 %. Ahora 1.5, con un tope de 12 % para lo hundido (`sombra_max_cara`), y `cuencas` 0.3.
- Piel menos naranja: `bronceado` (0.61, 0.65, 0.72). En la referencia, verde/rojo 0,72 y azul/rojo 0,57; la textura quedó en 0,74 y 0,60 en la frente.
- Rubor nuevo (`_rubor`) en mejillas y punta de la nariz: la mejilla queda en verde/rojo 0,64, como en la referencia.
- Labios (0.55, 0.47, 0.47): rosado apagado. Labio/mejilla (0,85, 0,71, 0,80) contra (0,83, 0,70, 0,77).
- Cejas: arco 0.002 y 8,8 mm adentro. Pecas de la cara 0.6.
- Queda: un rastro de la banda a la altura de los ojos, en las sienes, y la malla de la ceja con pelos grises claros en Blender. Hay que confirmarlo en Godot.
- La luz de estudio de Blender quema la cara: el color se juzga en el juego.

## Textura 2 de la cara (2026-11-20)

Sobre la hoja del juego de la textura 1 (cara masculina y dura):
- Cejas: sin eyebrows-angle (antes angle-down 0.15), reborde 4,25 mm (antes 5). Ceja pintada castaño medio (0.13, 0.085, 0.06), 6,8 mm adentro, opacidad 0.66 y arco 0.004.
- Labios: volumen 0.2 arriba y 0.25 abajo (antes 0.5 y 0.5), sin upperlip-height-incr. Color (0.5, 0.53, 0.55): labio/mejilla (0,85, 0,69, 0,74) contra (0,83, 0,70, 0,77). Proyección 0,11.
- Ojos: iris nuevo avellana verdoso apagado (`ojos_valentina.png` desde `tools/ojos.gd`; antes gris oscuro), cuencas 0.1 y tope de sombra 6 %.
- Piel: apagar_cara 0 (con 0.3 la cara quedaba gris al lado del cuello), rubor 0.6, zona T con 30 % del brillo (opción nueva "brillo_zona_t").
- Pelo: los mechones de la cara siguen como tiras planas; no hay un arreglo de una línea, queda para una vuelta de pelo.

## Textura 3 de la cara (2026-11-20)

Sobre la hoja del juego de la textura 2:
- Párpado de arriba: eye-height1-decr 0.8 (era height1-incr 0). Tapa el borde de arriba del iris. Con eyefold-down entre 0.45 y 0.6 la apertura no cambiaba. Apertura 0,08 (referencia 0,08).
- Cejas: eyebrows-trans-down 0.15 (era 0.28). Pintada con grosor 6,2 a 2,2 mm, opacidad 0.6 y arco 0.006. Malla de cejas y pestañas en Godot: albedo (0.55, 0.44, 0.36), antes (0.45, 0.4, 0.37). Es la única línea tocada en scripts/modelo_humano.gd, autorizada.
- Piel: bronceado (0.6, 0.6, 0.62), más cálido; pecas de la cara 0.75. Labios (0.49, 0.48, 0.49): labio/mejilla (0,85, 0,70, 0,75).
- Mejilla: "bajo el pómulo" 2,5 mm y "al costado de la nariz" 2 mm, hacia afuera.
- Pelo: los mechones planos siguen pendientes.

## Cuerpo 1, en gris (2026-11-20)

Medido con `.medir/medir_cuerpo.py` contra `referencia-cuerpo-valentina-gris.png`. Las hojas se arman con `.medir/hoja_cuerpo.py`. Siluetas sin luz, con musculosa y sin pantalón, con los brazos bajados a unos 17° y estirados solo para medir.

- Antes, 19 bandas fuera. Muslos y gemelos finos (frente 0,093 y 0,060 de la altura contra 0,103 y 0,072; muslo de perfil 0,097 contra 0,122). Hombros anchos y altos (medio ancho 0,133 contra 0,124; línea de hombros a 0,152 contra 0,172). Cuello corto, torso largo (0,374 contra 0,346) y busto profundo.
- Cambios:
  - Piernas: muslo y gemelo más gruesos (measure-thigh-circ-incr 0.4, upperleg-muscle 1.0, lowerleg-muscle 0.75), piernas más largas (upperleg-height 0.45).
  - Hombros, cuello y brazos: shoulder-dist-decr 0.6, neck-height 0.6, brazos más largos (0.35 y 0.35).
  - Torso y busto: torso más corto (napetowaist-decr 0.6), busto más bajo y menos profundo (trans-up 0.6, cupsize 0.9, volumen_busto 0.09).
- Después, 10 bandas fuera, chicas salvo la postura.
- La altura queda en 176 cm: el macro "height" cambia la cara (con 0.555 la nariz y los labios perdían proyección).
- Queda para el cuerpo 2:
  - Postura: de perfil el torso queda más atrás del eje del tobillo (busto adelante 0,110 contra 0,121, glúteos atrás 0,081 contra 0,056, cintura de perfil 0,087 contra 0,101).
  - Profundidad del muslo: 0,111 contra 0,122.
  - Cabeza: 0,120 contra 0,130 de la altura (la referencia es estilizada).
  - Definición muscular: cuádriceps, gemelos y deltoides se ven lisos.

## Cuerpo 2, en gris (2026-11-20)

De 10 bandas fuera a 3: cabeza estilizada, brazo de frente +0,006 y cintura de perfil 0,093 contra 0,101.

- Postura: de perfil la pelvis estaba unos 5 cm detrás del eje del tobillo. hip-trans-forward 0.8 y torso-trans-forward 0.45: glúteos atrás 0,059 (ref 0,056), busto adelante 0,125 (0,121).
- Glúteos: el punto más saliente estaba alto (0,448 contra 0,488), por forma y no por postura. Nueva pasada `_piernas` en `_relieve_muscular`: la parte de abajo del glúteo hacia atrás y la de arriba menos. Queda a 0,494.
- Músculos de las piernas en la forma (opción `musculos_piernas` 2.0): recto anterior, vasto lateral, vasto medial (la gota), isquiotibiales, las dos cabezas del gemelo y el tibial. lowerleg-muscle 0.6.
- Cadera y muslo: de frente el muslo se abría en la entrepierna. hip-scale-horiz-decr 0.25, upperleg-scale-horiz-decr 0.4 y depth-incr 0.6: muslo de frente 0,104 (0,103) y de perfil 0,121 (0,122).
- Hombros: con el trapecio la línea medida subía (0,150 con 0.025), así que trapecio 0 y cuello 0.8: 0,164 contra 0,172. Ojo: en la medición un número más chico es más arriba, la línea estaba alta, no baja.
- Abdominales: `abdominales_geometria` 0.8 (eran 0.35). Debajo de la musculosa del juego, que llega casi al ombligo, solo asoma la parte baja del recto, apenas. Panza 0.6.
- La cara sigue igual: medir_forma 2 y 2, nariz 0,23, labios 0,11, párpado 0,159. El fondo del cuello de perfil queda en el límite (0,83 contra 0,89). Altura 176,7 cm.

## Cuerpo 3, en gris (2026-11-20)

- Glúteo de perfil: en el cuerpo 2 la cara de atrás quedaba chata y vertical, con un quiebre abajo, por el empuje de abajo (6 mm) más el de arriba hacia adentro (3 mm). Ahora es un volumen redondo y ancho, centrado abajo (`GLUTEO` en `_piernas`: 4,5 mm, t 0.13, ancho 0.2 y 70°), con buttocks-volume 0.7. Curva continua de la cintura al pliegue. Atrás del tobillo 0,060 (ref 0,056); punto más saliente a 0,470 (ref 0,488; estaba a 0,494 con la caja).
- El bulto de espaldas al costado del glúteo era la luz de costado: con luz de frente no está.
- Gemelos: cabezas más marcadas y juntas, con un surco entre las dos (`GEMELO`). De espaldas se leen algo más, todavía menos que en la referencia.
- Cintura de perfil: panza 0.3; 0,094 contra 0,101, sigue fuera.
- Siguen 3 bandas fuera (cabeza, brazo de frente, cintura de perfil). Cara, ropa y altura (176,7 cm) igual.

## Cuerpo 4, en gris (2026-11-20)

Relieve muscular, no silueta. Revisado con luz rasante en Cycles (lateral a 55° y 25° de alto, y de arriba a 50°, sin sombras proyectadas porque en la malla decimada dan picos falsos), en recortes de cerca contra la referencia (`.medir/forma/ras_c4f_*.png`).

- La malla no sostiene surcos: en las piernas las aristas miden de 2 a 4 cm antes de subdividir. Nueva pasada `_definicion` (opción `definicion` 1.0, solo Valentina) que devuelve dos partes:
  - grueso, a la forma (`Ajuste.musculos`): tres cabezas del deltoides, pico del bíceps, dos cabezas del tríceps, recto y vasto externo, la gota del vasto interno, la rótula, el pliegue del glúteo con la cola del glúteo arriba, cabezas del gemelo y sóleo;
  - fino, al normal map de la piel (`_musculos_y_tono`): los surcos entre las cabezas del deltoides, su borde en V, bíceps y tríceps, recto y vastos, el sartorio, los costados del tendón rotuliano, el pliegue del glúteo y el surco del gemelo.
- Constantes en `DEF_BRAZO`, `DEF_MUSLO`, `DEF_RODILLA`, `PLIEGUE` y `DEF_GEMELO`. Los bordes usan `_borde` (como `_bulto`, con exponente 0,6: el músculo sube rápido desde su contorno).
- En gris sin normal map el cambio es suave; con el normal map (lo que se ve en el juego) se leen el deltoides, la separación bíceps/tríceps, los vastos y el pliegue del glúteo.
- medir_cuerpo: 2 bandas fuera (cabeza y cintura de perfil). El brazo de frente pasó a ok. Muslo de frente +0,006 y gemelo +0,004 están cerca del límite, por eso los gemelos no se ensancharon más; todavía son más angostos que en la referencia.
- Cara igual a la del cuerpo 3 (medir_forma idéntico). Ropa vestida bien en 3 vistas. Altura 176,7 cm. Brazo 32,6 cm, pantorrilla 42,1 cm.

## Cabeza envuelta en el cráneo (2026-11-20)

- Nueva pasada `_envolver_craneo` (opción `craneo_ref3d`), shape key `Ajuste.craneo`, después de las formas propias y antes del pelo y la ropa. Fuente: `.medir/forma/ref3d/ajustada/cabeza_ajustada.glb` (vuelta 4, 08:42), diezmada al 10 % y recortada de los hombros para arriba en `tools/datos/valentina_craneo_ref3d.npz` (34 mil vértices). El `valentina_cabeza_ref3d.npz` de las vueltas 17-18 sigue siendo el de la proyección de la cara.
- Alineación: escala por ojos-mentón (encuadre de medir_forma: ojo_z 0,397, menton_z -0,17), x centrada, y por la frente en la línea media (siete alturas, 5 mm de dispersión).
- Rayos desde el centro del cráneo arriba del lóbulo y horizontales desde el eje del cuello abajo; los que caen a más de 3 cm (la oreja de la cabeza 3D) se descartan y se rellenan de los vecinos. Las orejas siguen al cráneo. Suavizado de 12 pasadas.
- La cara se mueve 0 mm: peso 0 delante de la oreja, entre la línea de la mandíbula y la línea del pelo (0,7 de ojos-mentón sobre los ojos), con caída de 2 cm en la línea del pelo y 1,2 cm delante de la oreja y bajo la mandíbula.
- El cuello, solo la nuca (detrás del medio de la oreja) y hasta su parte más fina. Con el cuello entero el ancho de frente pasaba a 0,96 (ref 0,88) y la mandíbula a 0,94: la cabeza 3D se abre abajo en un cuello de hombre. Con la nuca hasta 1,45 de ojos-mentón el fondo del cuello mejoraba (0,85) pero el ancho de frente subía a 0,93.
- La geometría auxiliar copia el desplazamiento de la piel más cercana: el pelo (ponytail01 se ajusta sobre helper-hair) calza sobre el cráneo nuevo.
- Resultado: medir_forma 2 de 26 contornos y 2 de 12 rasgos, como en el cuerpo 4. Cambian el alto sobre los ojos (1,00 a 0,98; ref 0,97), el fondo del cráneo (1,84 a 1,90; ref 1,86), el ancho de la nuca de espaldas (0,86 a 0,88; ref 0,90) y el cuello de frente (0,86 a 0,88; ref 0,88). Siguen fuera las dos filas de espaldas a la altura de la mandíbula (la mandíbula no se toca) y los mismos rasgos.
- medir_cuerpo: la banda de la cabeza no cambia con el envolvimiento (0,118 con y sin, contra 0,130): el cráneo de la cabeza 3D sigue a la hoja de caras, y la hoja del cuerpo tiene la cabeza estilizada, más grande.
- Ojo: el "ancho de la mandíbula, sobre el mentón" de frente pasa de 0,89 a 0,91 (ref 0,89) aunque la mandíbula no se mueve: en esa fila la silueta de frente la da la nuca, que quedó más ancha. El fondo del cuello sigue en el límite (0,83 contra 0,89).

## Cabeza entera, cara incluida (2026-11-21)

Fuente: `.medir/forma/ref3d/medidas/vueltas_e/cabeza_final.glb` (codex, 96,59 % en 152 medidas). Reemplaza a `craneo_ref3d` (queda comentado).

- Nueva pasada `_envolver_cabeza` (opción `cabeza_ref3d`), shape key `Ajuste.cabeza3d`, en el mismo lugar que el cráneo. Datos en `tools/datos/valentina_cabeza_codex.npz`: la cabeza diezmada al 15 % (65 mil vértices), sus 50 puntos de medición y dónde caen esos puntos en la malla base de Valentina (triángulo y baricéntricas).
- Pasos: alineación por coronilla, mentón y línea media (no por los ojos); deformación suave (spline de placa delgada) con los 50 puntos, rayos al cráneo y al cuello y el cuello de abajo fijo; segunda deformación con 600 anclas de toda la cara a la superficie más cercana; piel pegada a la superficie (hasta 8 mm, con caída) salvo a 3-7 mm del globo del ojo, en las orejas y lo de adentro de boca y nariz (que sigue a sus vecinos pegados); 8 pasadas que corrigen la malla base para que, subdividida una vez como en el juego, caiga sobre la superficie.
- Los ojos (globo y lagrimal), los dientes, la lengua y las pestañas solo siguen la deformación suave; el pelo y la ropa copian además el pegado. El pelo calza (6 vistas) y la ropa también (3 vistas vestida).
- Errores en el camino: sin anclas en la cara entre los puntos quedaba hasta 1,5 cm y el pegado dejaba un escalón de la nariz a la mandíbula; la corrección de la subdivisión sin suavizar también. El labio de abajo y el mentón se perdían con la subdivisión (el medidor no encontraba el surco bajo el labio: 92,15 %).
- Medidor nuevo, cabeza del juego: de 91,95 % a **95,79 %** en 152 (63 de antes 97,65; centro 95,77; relieve 93,15; perfil y 3/4 93,84). La fuente da 96,59. Lo que falta (0,8 puntos): relieve alrededor del ojo (hueco bajo la ceja 52 %, ojera 78,5 %: la piel junto al ojo no se pega para no tapar el globo), el cuello debajo de 0,2 de coronilla-mentón (inclinación del cuello 88 %, ángulo mentón-garganta 89 %: ahí el cuello sigue siendo el del cuerpo) y detalle chico que la malla base y la subdivisión redondean (dorso de la nariz, ancho de la punta, labios).
- Puntos para medir el juego con esta topología (cambió: 28414 vértices): `.medir/forma/ref3d/medidas/puntos/puntos_juego_cabeza.json`, `centro_juego_cabeza.json`, `lado_juego_cabeza.json` (los de `*_juego.json` quedan para la malla anterior).
- medir_cuerpo: sin bandas nuevas. Con la clave apagada y prendida en el mismo estado, "frente: brazo" queda fuera por 1 px en las dos (+0,006 a doble resolución); la cabeza solo cambia la banda de la cabeza (0,118 a 0,120) y el cuello.
- Texturas: cejas, pecas y labios siguen sobre su rasgo. El color del labio de arriba llega un poco por encima del labio nuevo, que es más fino, y la línea roja entre los labios ya estaba en la textura 3, igual que el arco claro sobre la ceja.

## Textura de la cabeza envuelta, vuelta 1 (2026-11-22)

La forma no cambia: 95,79 % en las 152 medidas (igual que ed5caf7).

- Labios (`_labios_de_referencia`, opción `labios_referencia`): se pintan desde la referencia en color. La boca se segmenta por rojo/verde, se lleva a la cara por la línea de los ojos, la unión de los labios y las comisuras, y toda la zona de la boca se repinta con el tono de la piel de alrededor por la relación labio/piel de la referencia (en lineal, ^1.4). Lo que no mira adelante toma el tono medio del labio (si no, la línea oscura entre los labios cubría la cara de arriba del labio de abajo).
  - La raya roja era la isla de la boca por dentro: el borde de adentro de los labios usa esa isla y se ve entre los labios. Se pinta entera de un rojo oscuro (la isla se encuentra por las caras tapadas por los labios).
  - Las caras de la unión de los labios son casi líneas en la textura y quedaban con el negro original: se extiende lo pintado a los píxeles vacíos. La piel estimada se acota al tono de un anillo alrededor de la boca (junto a la unión daba casi negro).
- Mejillas y mandíbula (`_ablandar_mejillas`): aclara lo hundido bajo el pómulo y lo que mira abajo bajo la mandíbula (5 %); sombra pintada con tope 3 % (era 6 %); rubor 0.9 (era 0.6). El relieve contrario en el normal map ("relleno") se probó y se sacó: oscurecía la boca y dejaba una banda en la mandíbula.
- Ojos (`_contorno_ojos`): línea de las pestañas sobre el borde del agujero del ojo, más suave abajo, y sombra del pliegue. El blanco alrededor del iris sigue: el iris es chico para la abertura nueva y se agranda en `tools/ojos.gd` (pendiente, vuelta 2).
- Cejas: el arco claro era la malla de la ceja, que tiene pelos en los dos bordes de una banda de ~5 mm. Su textura, más oscura (copia `valentina_cejas.png`, factor 0.5), y la ceja pintada más gruesa (11 a 4,5 mm) y 2,5 mm más arriba, cubriendo la banda. El tono con que se borra la ceja de MakeHuman se toma justo encima (opción `tono_cerca`).

## Textura de la cabeza envuelta, vuelta 2 (2026-11-22)

Forma igual: 95,79 % en las 152.

- Ojos: `tools/ojos.gd` agranda el iris 22 % desde su centro (cuarto valor de IRIS) y lo pasa a marrón miel (0.075, 0.62, 1.2). Las texturas de Nicolás y la marrón salen iguales (mismo md5). Párpado de arriba 10 % más oscuro y pliegue más marcado (`contorno_ojos`).
- Labios: el color es el de los labios de la referencia, con la luminancia de nuestra piel (`tono_ref`); por relación heredaban el naranja de la piel, y con la relación a una potencia quedaban marrón oscuro. Tono parejo por labio (mediana) y de la referencia solo lo más oscuro (sus brillos los dejaban blanquecinos). 2 mm más llenos (`llenar`). Brillo solo en una franja al medio del labio de abajo (en todo el labio se veía gris).
- Cara: luz pintada en el hueco del pómulo y la mandíbula 9 % (era 5 %), sombra pintada con tope 1,5 % (era 3 %), nariz y frente 30 % menos saturadas (`naranja`).
- Cejas: pintadas más oscuras (0.07, 0.045, 0.035) y opacas (0.85); la malla, a 0.3 de su color.
- En los renders de Blender los labios siguen viéndose pálidos con la luz del estudio; sin luz tienen el tono de la referencia. El juicio de color va en Godot.

## Textura de la cabeza envuelta, vuelta 3 (2026-11-22)

Forma igual: 95,79 % en las 152.

- Labios con color fijo por labio, como relación con la piel en sRGB (`relacion_fija`: arriba 0.74/0.52/0.6, abajo 0.9/0.64/0.74): con el tono de la referencia saturado salían naranjas (la saturación en lineal empuja al naranja); con más azul que verde quedan rosados. De la referencia queda solo lo que oscurece (la línea entre los labios, los bordes), y en las comisuras ni eso (caían oscuras).
- Bigote: el labio de arriba se pinta 1,5 mm más bajo que en la referencia (`llenar_arriba`), porque el labio de la cabeza envuelta es más fino, y su borde es mate (`mate_borde`, +0.15 de rugosidad), porque su brillo se leía como una línea clara.
- Cara masculina: con color ya no se puede ablandar más sin que se note pintado (luz en el hueco 9 %, sombra pintada 1,5 %, rubor 0.9, nariz y frente menos saturadas). Lo que la hace masculina es la forma: la mandíbula ancha y marcada, el hueco bajo el pómulo y la ceja ósea de la cabeza de codex. Para cambiarlo hay que tocar la forma.
- Muslo roto en el export de la vuelta 3 (corregido, 2026-11-22): fue la primera construcción después de que Blender se cerró solo y se reabrió. En esa construcción 10 vértices del pantalón en el muslo derecho quedaron sin ningún grupo (y de ahí las correas, que copian el peso del pantalón: 46, y las hebillas: 7); el exportador los colgó de un "neutral_bone" y en el juego quedaron quietos (picos, funda baja). La rugosidad también salió sin empaquetar (gris 163 en lugar de 255/G/255). Construyendo otra vez en la misma sesión salió bien: pesos y mallas del pantalón, las correas, la funda y las hebillas iguales a la vuelta 2, sin neutral_bone, la textura de color de la piel idéntica byte a byte a la de la vuelta 3 y 95,79 %. `crear()` ahora termina con `_verificar_pesos`, que corta con error si algún vértice del personaje queda sin peso de hueso.

### Cara menos masculina, forma en gris (2026-11-22, sin exportar)

- `_cara_femenina` en `tools/blender_mpfb.py` (shape key `Ajuste.cara_femenina`, después de la cabeza envuelta): mandíbula 3 % más angosta del mentón al lóbulo, esquina de perfil 4 mm hacia adentro, mentón 5 % más fino, hueco bajo el pómulo relleno (2 mm más 80 % del hueco), hueso de la ceja 3 mm atrás y 2 mm abajo, frente sin detalle chico. Ojos, nariz, boca, cráneo y orejas protegidos.
- Medición de la construcción: 95,61 % (de 95,79). Quijada 97,1 -> 96,6, mejillas 98,6 -> 97,9, centro igual. La referencia tiene la mandíbula más ancha que la nuestra (1,077 contra 1,048 E en el ángulo): angostar aleja esa medida.
- La reconstrucción dio 1 vértice menos en la cintura (máscaras de la ropa, no la cara): para medir se reubicaron los puntos por posición.
- Hoja: `.medir/forma/hoja_cara_gris.png`. Falta el OK de Ed antes de exportar.
- Versión 2, "más fuerte" (2026-11-22, sin exportar): mejilla 4,5 mm más todo el hueco hasta 6 mm, hueso de la ceja 6 mm atrás, y aristas de mandíbula, pómulo y ceja ablandadas con suavizado Taubin por zonas (el laplaciano común encogía la mandíbula: quijada -9,5). Mandíbula y mentón como en la versión 1. Medición de la construcción: 95,36 %; el grupo que más baja es mejillas, 98,6 -> 95,8. Hoja: `.medir/forma/hoja_cara_gris2.png`. La reconstrucción dio 28411 vértices (cintura): puntos reubicados por posición para medir.
- Versión 3, ojos y boca (2026-11-22, sin exportar): sobre la versión 2, surco bajo la ceja rellenado hasta el pliegue del párpado (5 mm más el hueco) y labio de abajo más grueso hacia abajo y adelante, con el borde del grupo "lips" un poco afuera. Medición de la construcción: 95,05 %; ningún grupo baja más de 2,8 puntos; ojos sube (98,1 -> 98,4). El anillo alrededor del ojo es un pliegue de la malla base que estas deformaciones no mueven (probados relleno de ojera y suavizado en banda: sin efecto visible). Hoja: `.medir/forma/hoja_cara_gris3.png`.
- Exportada la versión 3 (2026-11-22 21:45, sin importar ni commitear): `valentina.gltf` sin neutral_bone; pantalón, correas y hebillas del muslo iguales a la vuelta 3 (a menos de 0,04 mm; las hebillas con 20 vértices repetidos menos), funda con la misma caja (sus vértices cambian de orden y hasta 22 mm de forma) y en su lugar en la pose Idle. Malla del cuerpo: 27337 vértices (antes 27338); con los ojos, como la mide medir_cabeza, 28413 (antes 28414). Texturas regeneradas: la piel (color, normales, rugosidad) y la tela de la ropa.
- Puntos de medición del juego actualizados: `centro_` y `lado_juego_cabeza.json` (índices, 29 de 34 y 2 de 2 cambian) y `puntos_juego_cabeza.json` (posiciones: los labios se movieron hasta 1,8 mm). Los de la malla de 28414 quedan en `*_juego_cabeza_28414.json`. Medición del export con ellos: 95,04 % (boca 94,8, nariz 96,5; ningún grupo baja más de 2,8 puntos).
