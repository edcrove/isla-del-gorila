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
