# Medidas de la cabeza contra la referencia (fase A, 2026-11-21)

Referencia: `arte-concepto/referencia-caras-valentina-gris.png` (6 vistas de 512 px). 68 medidas fijas; 63 entran en la similitud y 5 son informativas.

## Uso

    python3 .medir/forma/ref3d/medidas/medir_cabeza.py <cabeza.glb> --puntos <puntos.json> [--mallas regex] [--json salida.json] [--hoja salida.png]
    .medir/forma/ref3d/medidas/medir_todas.sh          # las 10 candidatas -> mediciones/
    python3 .medir/forma/ref3d/medidas/ranking.py      # mediciones/*.json -> ranking.md

`medir_cabeza.py` abre Blender sin ventana con el lock `~/.cache/isla-del-gorila/blender.lock` y tarda unos 20 s. La malla tiene que venir con +Z arriba y la cara hacia -Y. Medido dos veces da exactamente lo mismo (comprobado en las 10 candidatas).

Archivos: `medidas_referencia.json` (puntos leídos, valores, ruido y curvas de la referencia), `ranking.md`, `hoja_puntos.png` (la referencia con sus puntos; leyenda en `leyenda_hoja_puntos.txt`), `hoja_<candidata>.png` (las tres mejores con sus puntos), `puntos/` (puntos de adentro fijados en cada malla), `mediciones/` (tabla, json y renders de cada candidata).
Para rehacer la referencia: `<python de Blender> .medir/forma/ref3d/medidas/referencia.py` y `hoja_referencia.py`, desde la raíz del repo.

## Encuadre: sin usar los ojos

Cada cabeza se normaliza por la altura coronilla–mentón de su silueta de perfil: la coronilla cae en la fila 94 y el borde de abajo del mentón en la 595 de un cuadro de 1024 px. Esos 501 px son 2,004 E, con E = 250 px = la distancia ojos–mentón de la referencia, así que los largos siguen saliendo como fracción de ojos–mentón.
Los ojos no se usan para alinear: su altura es una medida más ("altura de la línea de los ojos sobre el mentón"). En Hunyuan b sin ajustar da 0,975 contra 1,006 de la referencia (8 px más abajo), y la apertura da 0,10 contra 0,08.
En la referencia cada vista se normaliza con su propia coronilla y mentón cuando los tiene (perfil 1,002; el otro perfil 0,979; frente 1,011 con el mentón leído a mano). La espalda y los 3/4 no muestran el mentón: se les aplica la escala del perfil.
El 3/4 de los modelos se renderiza a 35°: es el giro de la referencia, sacado de cuánto se acorta la separación de las comisuras de los ojos (34,4°) y de la boca (35,3°) respecto del frente.

## De dónde sale cada medida

1. **Silueta** (43 medidas): el mismo algoritmo sobre las máscaras de la referencia y sobre renders planos del modelo, con la regla de umbral de `medir_forma.py`.
   - Perfil: coronilla (v), lo más atrás (op), glabela (g), nasion (n), punta de la nariz (prn), subnasal (sn), punto más salido de cada labio (ls, li), unión de los labios (sto), surco (sl), mentón adelante (pg) y abajo (me), garganta, nuca. Los extremos se toman en el centro de su meseta (filas a menos de 1 px del extremo).
   - Frente y espalda: anchos por franjas de filas fijas, escalones de la oreja, ángulo de la mandíbula (el punto que más se aparta de la cuerda entre el lóbulo y la entrada al cuello).
   - 3/4: contorno lejano; ceja, hueco del ojo y pómulo son sus extremos locales.
   - Curvas: desvío medio fila por fila contra la curva de la referencia.
2. **Puntos de adentro** (ojos, alas, comisuras, bordes de los labios):
   - Referencia: leídos dos veces sobre recortes ampliados 5x a 8x con grilla de 4 o 5 px. Las dos lecturas difieren 1 px o menos, salvo las cejas (1 a 3 px).
   - Modelos: fijados una vez sobre cada malla (`puntos/`) y proyectados; no se leen en cada medición.
     - Familia Hunyuan b (b, v1, v2, v3, v4): son índices de vértice, leídos dos veces sobre v4 en un render de 4096 px; acompañan cualquier deformación de esa malla. Repetición: 1,5 px en ojos, 3 a 4 px en los bordes de los labios.
     - Codex v1, v2, v3: sus propios `landmarks.json`, revisados sobre la hoja de v3.
     - Juego y Hunyuan a: una lectura sobre render de 4096 px. En Hunyuan a las comisuras y los labios son dudosos (malla borrosa).
3. **Geometría del modelo** (mapas de profundidad de 2048 px, de frente y de lado):
   - Ceja: lo que más sale de la cuerda entre el párpado de arriba y 0,32 E más arriba, en la columna del centro del ojo.
   - Ojo en profundidad: lo más adelante dentro de la abertura, contra la silueta en la fila del nasion y de la glabela.
   - Mejilla delante de la oreja: 0,144 E bajo la línea de los ojos, donde la superficie se da vuelta.
   - Línea de la mandíbula de frente y ancho del mentón: el salto de profundidad del mentón al cuello, del surco para abajo.
   - Borde de atrás de la oreja: en el mapa de lado, el pie del reborde.
   En la referencia esas cantidades se leen de la imagen: el ojo y la oreja a mano en el perfil, la mejilla a mano de frente, y la línea de la mandíbula como la fila más oscura de la sombra bajo el mentón (automático).

## Similitud (fijada antes de medir ningún modelo)

- Largos: puntaje = 1 − |modelo − referencia| / máx(|referencia|, 0,25 E). El piso de 0,25 E hace que en las medidas chicas 1,25 px de error cueste 2 %.
- Ángulos: puntaje = 1 − |diferencia| / 90°. Un grado cuesta 1,1 %.
- Curvas: puntaje = 1 − desvío medio / 0,5 E. Un desvío medio de 0,01 E (2,5 px) cuesta 2 %.
- Total = promedio de los puntajes. Meta: total ≥ 98 % y ninguna medida debajo de 95 %.
- Se informa también el total por grupo: ojos, nariz, boca, mejillas, quijada, profundidad, cráneo, curvas.

## Informativas: se muestran y no cuentan

- Ángulo de la mandíbula en el perfil: en la referencia se lee de una sombra blanda (142° a 146° según cómo se lea); en el modelo sale de dónde la superficie se mete al cuello. No son la misma cosa.
- Ancho del puente de la nariz: en la referencia es el ancho de la zona iluminada; en el modelo, la zona de pendiente menor a 0,6.
- Ancho de la cara en el pómulo, delante de las orejas (pasó a informativa en la fase B): en la referencia se lee dónde empieza la oreja; en la malla ese punto no tiene una definición geométrica estable (tres criterios dieron 1,10, 1,38 y 1,53 E para la misma cabeza).
- Alto de cada labio de frente (borde del bermellón): en una malla gris sin textura el borde no está definido; tres lecturas del labio de abajo de v4 dieron 513, 517 y 523. En su lugar cuentan "del punto más salido a la unión de los labios", que salen de la silueta del perfil.

## Piso de ruido de la referencia

La hoja son seis dibujos, no seis vistas de un mismo objeto. La misma cantidad tomada de otra vista cambia así (tabla completa en `ranking.md`):

- 21 de las 59 medidas con segunda vista pasan del 2 %. Con esas, un 98 % no se puede comprobar.
- Los dos perfiles difieren 3 a 8 % en profundidades (punta de la nariz, glabela, mentón, largo de la cabeza) y 13 a 14 % en la nuca.
- Frente contra espalda: 3,5 % fila por fila; la espalda está dibujada unos 5 % más grande.
- Los dos 3/4: 3,7 % en el contorno lejano.
- Lectura repetida de puntos: 0,1 a 1,9 %, salvo la ceja (3,1 %) y el ojo en el perfil (2,4 %).
- 9 medidas de frente no tienen otra vista con qué compararse.
- El recuadro ROSTRO de `referencia-personajes.png` es un 3/4 de unos 120 px de cara: a ese tamaño 1 px es 1 % de la cara, así que no sirve para corregir medidas; no se encontró ninguna contradicción medible con él.

## Límites conocidos

- La normalización por coronilla–mentón reparte un error de altura del cráneo entre todas las medidas.
- El método de lectura de la línea de la mandíbula en la referencia (fila más oscura) puede quedar 2 a 4 px debajo del borde real.
- Las cabezas se miden como vienen: no se corrige inclinación ni giro.

## Fase B

Las vueltas sobre codex_v3 están en `vueltas/` (`vueltas.md`, `cabeza_final.glb`, `hoja_vueltas.png`). Resultado: 98,83 % (63 medidas), 98,86 % solo con las comprobables.

## Fase C: centro de la cara (2026-11-21)

42 medidas nuevas en el grupo "centro" (de la línea de las cejas a la boca, de pómulo a pómulo). Las 63 de antes no cambiaron; su total se sigue informando aparte. Misma fórmula de puntaje. Resultados en `ranking_c.md`, mediciones en `mediciones_c/`.

Uso: `medir_cabeza.py <glb> --puntos <puntos.json> --centro <puntos/centro_<malla>.json> ...` (o `medir_todas.sh mediciones_c`, que ya incluye la cabeza final de la fase B).

### Qué miden
- Nariz por dentro: ancho del dorso en 3 alturas (entre los lagrimales, a mitad, sobre la punta), ancho de la punta, alto y ancho del ala, ancho y alto de la narina, separación entre narinas (columela).
- Entre la nariz y la boca: largo y ancho del filtro, separación y altura de los picos del arco de Cupido, hueco del labio de arriba en el perfil.
- Bajo los ojos: altura y distancia a la línea media del punto más saliente del pómulo, del párpado de abajo al pómulo, del párpado de abajo al surco bajo el ojo (ojera).
- Anchos de la cara en 5 filas: párpado de abajo, mitad de la nariz, base de la nariz (bordes leídos), boca y entre boca y mentón (silueta); comisura del ojo y de la boca al borde de la cara.
- Triángulos: lagrimal-ala, ala-comisura, lagrimal-comisura, comisura del ojo-ala, comisura del ojo-comisura de la boca, y simetría izquierda menos derecha de dos de ellos.
- Relieve: perfil del dorso contra la cuerda nasion-punta en 3 puntos, inclinación de la columela, altura de la punta sobre el subnasal, contorno lejano del 3/4 a 5 alturas medido desde la vertical de la ceja.
- No se agregó el surco nasolabial: en la referencia gris apenas se insinúa y no se pudo leer dos veces en el mismo lugar.

### Lectura
- Referencia: 34 puntos de frente leídos dos veces (zoom 8 con grilla de 5 px; zoom 7 con grilla de 4 px corrida 1 px). Las medidas de perfil y de 3/4 salen de la silueta, como antes. Hoja: `hoja_puntos_centro.png` y `leyenda_hoja_puntos_centro.txt` (en el 3/4 el quinto corte, entre la boca y el mentón, queda fuera del recorte; está en la leyenda).
- Modelos: los 34 puntos se leyeron una vez por malla sobre el render de frente de 4096 px con grilla de 4 px (`puntos/lecturas_centro_<malla>.json`) y se fijaron como índices de vértice (`puntos/centro_<malla>.json`): el vértice visible más cercano en la vista de frente. Error proyectado medio 0,7 a 1,2 px; máximo 1,3 a 2,2 px, salvo la malla del juego (pocos vértices): 8 px en el borde de la cara a la altura de la base de la nariz.
- Familias: hunyuan_b y ajustada v1–v4 comparten malla y puntos; codex_v3 y la final de la fase B también.
- Rasgo ausente: si la malla no tiene filtro, arco de Cupido o surco bajo el ojo, el punto se marca "ausente" y esa medida vale 0. Ausentes: arco de Cupido en todas menos la del juego; filtro en hunyuan_a, hunyuan_b y codex_v2; ojera en hunyuan_b.
- Repetición: las 11 cabezas medidas dos veces dan exactamente lo mismo.

### Piso de ruido
- 23 de las 42 son comprobables (ruido ≤ 2 %); 19 pasan del 2 %. Las más ruidosas: contorno lejano del 3/4 en la boca y bajo ella (10 a 12 %, los dos 3/4 no coinciden), base de la nariz en el 3/4 (5,2 %), narina y punta de la nariz (5 a 5,5 %), dorso en el perfil (2,5 a 4,4 %).

### Inestables
Cuatro medidas dependen de dónde termina la mejilla y empieza la oreja de frente: comisura del ojo al borde de la cara y los anchos de la cara al párpado de abajo, a mitad de la nariz y en la base de la nariz. En las mallas ese límite no tiene una definición estable (la misma ambigüedad que en la fase B dejó informativa "ancho de la cara delante de las orejas"; en codex el reborde de la oreja se confunde con la mejilla). Cuentan en el total; `ranking_c.md` da también los totales sin ellas.

### Brillo a lo largo de cortes: probado y descartado
Se comparó el brillo de la referencia en 4 cortes horizontales (ojos, pómulo, base de la nariz, boca) y 2 verticales (centro de cada ojo) con renders de frente bajo 7 luces distintas, normalizando cada corte. La prueba de control fue la misma cabeza con relieve y alisada (60 pasadas de Laplace: ojos, labios y alas borrados). No distingue: con la mejor luz, Hunyuan b daba 0,828 y su versión alisada 0,815, y la cabeza final 0,829 contra 0,826; con otras luces el orden se invierte. La diferencia entre cabezas (0,02) es menor que el cambio por mover la luz (0,15), porque la luz de la referencia no se conoce y la sombra del pelo de los costados y la piel con poros no están en las mallas. No se sumó.

## Fase D: perfil y 3/4 (2026-11-21)

11 medidas nuevas en el grupo "perfil y 3/4": 10 cuentan y 1 es informativa. Las 105 de antes no cambiaron: medidas, puntajes y totales de las 11 cabezas son idénticos a los de `mediciones_c/` (comprobado). Misma fórmula de puntaje (ángulos: 1 − |Δ|/90°). Resultados en `ranking_d.md`, mediciones en `mediciones_d/`.

Uso: `medir_cabeza.py <glb> --puntos ... --centro ... --lado <puntos/lado_<malla>.json> ...` (o `medir_todas.sh mediciones_d`, que ya lo incluye). Sin `--lado` se miden las 6 que no usan la oreja.

### Qué miden
- Perfil, de la silueta (automáticas): inclinación del dorso de la nariz (del nasion al punto del borde a 0,7 del camino a la punta, sobre la vertical); convexidad de la cara (glabela-subnasal-mentón); ángulo mentón-garganta-cuello (en la garganta, entre el mentón de abajo y el borde del cuello 0,2 E más abajo); inclinación del cuello adelante (de la garganta a 0,2 E más abajo).
- Perfil, con la oreja: largo (de lo más alto del hélix a lo más bajo del lóbulo) e inclinación sobre la vertical (positivo = el lóbulo más hacia la cara).
- 3/4 (35°): de la punta de la nariz al contorno lejano en su fila; oreja del lado cercano: largo e inclinación; de la comisura externa del ojo cercano al centro de la oreja.
- Informativa: inclinación de la mandíbula en el 3/4 (del ángulo al mentón). En la referencia el ángulo se lee de una sombra; en el modelo sale del gonion detectado en el mapa de lado. Es la misma razón por la que el ángulo de la mandíbula en el perfil ya era informativo. Se decidió antes de medir.
- Ya estaban y no se repitieron: ángulos nasofrontal y nasolabial, largo y proyección de la nariz, labios contra subnasal-mentón, inclinación de la frente, ángulo de la mandíbula en el perfil, borde de atrás de la oreja, contorno lejano y pómulo del 3/4, garganta.
- No se agregó el ancho del mentón en el 3/4: en esa vista el mentón no tiene bordes que se puedan leer igual en la referencia y en la malla; de frente ya está ("ancho del mentón, 0,04 E sobre su borde de abajo").

### Lectura
- Referencia (`referencia_d.py`, fijada antes de medir modelos): perfil, oreja leída dos veces (grilla de 25 px a 2x y de 5 px a 4x); 3/4, oreja, punta de la nariz, ángulo de la mandíbula y mentón, dos veces; la comisura del ojo del 3/4 es "ex_cerca" de `referencia.py` (no se volvió a leer). Otro perfil y otro 3/4: una lectura sobre la imagen espejada. Hoja: `hoja_puntos_perfil34.png` y `leyenda_hoja_puntos_perfil34.txt`.
- Modelos: la oreja del lado derecho del personaje se leyó una vez por malla en el render de perfil de 4096 (`zoom_lado/<malla>/zoom_perfil.png`, grilla de 5 px; `puntos/lecturas_lado_<malla>.json`) y se fijó como índice de vértice con `--fijar-lado` (`puntos/lado_<malla>.json`; error 0,4 a 1,5 px, 2,6 px en la oreja de arriba del juego). Familias como en la fase C: ajustada v1–v4 usan la de hunyuan_b y la final la de codex_v3. La punta de la nariz y el mentón del 3/4 salen de la silueta del perfil (en la línea media) y se proyectan; el ojo, del punto "ex_i" de cada malla.

### Piso de ruido
Ruido = la mayor pérdida entre segunda lectura y la otra vista (otro perfil u otro 3/4). Comprobables (ruido ≤ 2 %): 2 de 10, el dorso de la nariz (1,2 %) y el largo de la oreja en 3/4 (1,1 %). Las más ruidosas: punta de la nariz al contorno lejano (43,8 %: el otro 3/4 está dibujado con menos giro), del ojo a la oreja en 3/4 (16,6 %), ángulo mentón-garganta-cuello e inclinación del cuello (9,2 y 9,6 %: los dos perfiles dibujan el cuello distinto), inclinación de la oreja en 3/4 (5,8 %).
