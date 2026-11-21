# Vueltas E sobre la cabeza de codex (2026-11-21)

Partida: `vueltas/cabeza_final.glb`. Medidor: `medir_cabeza.py` con `--puntos`, `--centro` y `--lado` (115 medidas que cuentan). Definición sin cambios.

Meta: total ≥ 98 %, comprobables ≥ 98 %, ninguna comprobable debajo de 95 %, ruidosas dentro de su piso.

| Vuelta | Total (115) | Comprobables | 63 de antes | Centro (42) | Perfil y 3/4 (10) | Ojos | Nariz | Boca | Mejillas | Quijada | Profundidad | Craneo | Curvas | Debajo de 95 % (comprobables) | Ruidosas fuera del piso | Qué se cambió | Qué se descartó |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| partida | 94.83 | 94.71 | 98.83 | 89.52 | 91.95 | 99.3 | 98.7 | 98.9 | 97.9 | 98.9 | 99.0 | 99.0 | 97.9 | 23 (10) | 12 | Partida: `vueltas/cabeza_final.glb` (fase B), subdividida una vez sin suavizar (72.062 → 432.362 vértices; los originales conservan índice y posición, la medición da idéntico). | — |
| 1 | 96.59 | 97.77 | 98.73 | 94.48 | 91.94 | 99.3 | 98.5 | 98.4 | 97.9 | 98.9 | 99.0 | 99.0 | 97.9 | 20 (7) | 13 | Filtro con dos columnas y surco al medio; arco de Cupido (picos 3 px arriba, centro 3,5 px abajo, reborde en los picos); base de la nariz 1,5 px arriba; labio de arriba 0,9 px adelante; ojera como surco de 2,4 px bajo cada ojo. Puntos nuevos fijados como vértices en el render de 4096: picos del arco, filtro y ojera. | Primer intento: columnas y reborde muy marcados (filtro como placa con aristas) y el arco hecho con un reborde en el centro; se suavizaron. Bajas: ángulo nasolabial 99,9→98,1 y nariz a boca 98,4→96,8 (ruidosa) por subir la base de la nariz para alargar el filtro; labio de arriba a la unión 100→97,6 porque las columnas del filtro asoman en el perfil. |
| 2 | 96.97 | 98.06 | 98.77 | 95.48 | 91.91 | 99.2 | 98.8 | 98.6 | 97.8 | 98.8 | 99.0 | 99.0 | 97.9 | 17 (5) | 12 | Nariz: dorso y punta angostados (punta 0,310→0,234), surco del ala marcado, narinas más chicas. | Una punta redondeada con lóbulo y borde bajado (bajaba el total 0,4 y la nariz se veía igual de ancha); dos versiones con escalón horizontal en la nariz (transiciones cortas) y una que angostaba las alas (ancho de las alas 98,3→92,2). |
| 3 | 97.31 | 98.31 | 98.79 | 95.55 | 95.40 | 99.3 | 98.9 | 98.6 | 98.1 | 98.8 | 99.1 | 98.9 | 97.9 | 14 (4) | 10 | Orejas: la parte de arriba del hélix comprimida hacia abajo y el lóbulo 6 px arriba; largo de perfil 0,653→0,561 y en 3/4 0,662→0,571. | Achicar la oreja entera alrededor de su centro: el borde de arriba visto de frente bajaba y el alto de frente caía a 85 %; quedaban manchas en el cuero cabelludo. Baja que queda: oreja alto de frente 97,7→95,4: en la malla el largo de perfil y el de frente no son proporcionales como en la referencia (el hélix de arriba no sobresale de frente). |
| 4 | 97.43 | 98.41 | 98.84 | 95.79 | 95.40 | 99.3 | 98.9 | 98.6 | 98.9 | 98.8 | 99.1 | 98.9 | 97.9 | 13 (3) | 9 | Pómulo más alto y adelante, mejilla de abajo un poco hundida; alto del ala; dorso a mitad y punta un poco más angostos. | — |
| 5 | 97.51 | 98.41 | 98.84 | 96.02 | 95.40 | 99.3 | 98.9 | 98.6 | 98.9 | 98.8 | 99.1 | 98.9 | 97.9 | 12 (3) | 7 | Dorso entre los ojos angostado; columela más ancha; contorno lejano del 3/4 a la altura de la base de la nariz. | Una primera versión del 3/4 tocaba la mandíbula (altura del ángulo 99,0→97,5). |
| 6 | 97.50 | 98.37 | 98.78 | 96.07 | 95.43 | 99.3 | 98.9 | 98.6 | 98.7 | 98.4 | 99.1 | 98.9 | 97.9 | 11 (3) | 7 | Alisado de las bandas horizontales de la mejilla (perfil y 3/4) y del cuello. | Meter el costado de la cara delante de la oreja (para los anchos de la cara y del ojo al borde): rayas junto a la oreja y una costura en la mejilla, y el total bajaba 0,06. Baja que queda en la vuelta: altura del ángulo de la mandíbula 99,0→97,5 (el alisado redondea el ángulo; se recupera en la 7). |
| 7 | 97.52 | 98.40 | 98.82 | 96.07 | 95.43 | 99.3 | 98.9 | 98.6 | 98.7 | 98.7 | 99.1 | 98.9 | 97.9 | 11 (3) | 7 | Ancho de la mandíbula fila por fila otra vez después del alisado. | — |
| 8 | 97.49 | 98.36 | 98.77 | 96.06 | 95.43 | 99.3 | 98.9 | 98.6 | 98.7 | 98.3 | 99.1 | 98.9 | 97.9 | 11 (3) | 7 | Alisado de un pliegue de la malla en la mandíbula derecha (ya estaba en la partida y las vueltas 6 y 7 lo agrandaron). | Zona chica: el pliegue quedaba como mancha oscura. Baja que queda: altura del ángulo de la mandíbula 99,0→97,0 (el alisado redondea la mandíbula derecha). |

## Resultado: `cabeza_final.glb` (= vuelta 8)

- Total 115: 97.49 %; comprobables 98.36 %; 63 de antes 98.77 %; centro 96.06 %; perfil y 3/4 95.43 %. **No se llegó al 98 % del total.**
- Comprobables debajo de 95 %: ancho de la cara en la base de la nariz (89.6 %); ancho de la cara a la altura del párpado de abajo (89.6 %); ancho de la cara a mitad de la nariz (90.0 %).
- Ruidosas fuera de su piso: de la nariz a la boca (subnasal a la unión de los labios) (96.0 %, piso 97.6 %); triángulo: del lagrimal al ala de la nariz (97.4 %, piso 97.7 %); pómulo: altura del punto más saliente bajo la línea de los ojos (82.4 %, piso 95.8 %); pómulo: del párpado de abajo al punto más saliente (82.3 %, piso 96.2 %); comisura del ojo al borde de la cara (73.6 %, piso 97.3 %); 3/4: contorno lejano a la altura de pómulo, desde la ceja (95.7 %, piso 96.1 %); 3/4: contorno lejano a la altura de base de la nariz, desde la ceja (92.1 %, piso 94.8 %).
- Medición completa: `medicion_final.txt` y `medicion_final.json`. Puntos del centro usados: `puntos_centro_final.json` (los de codex_v3 más los releídos en la vuelta 1).

## Qué impide el 98 %

1. Los 4 anchos y distancias al borde de la cara a la altura del ojo y de la nariz (inestables desde la fase C) siguen en 73,6 a 90 %: en la malla el borde visible de la cara delante de la oreja es el frente de la oreja. Llevarlo a la medida pide meter la cara 15 px por lado sin mover la oreja; se probó (vuelta 6, descartada) y deja rayas y costuras. Solos restan 0,5 puntos del total.
2. Altura del pómulo (82,4 y 82,3 %, ruidosas): el pómulo se subió (vuelta 4), pero el punto sigue en el vértice leído en codex_v3. Con la luz gris el punto más saliente no se puede releer en un lugar firme (el brillo es muy ancho), y moverlo sin poder leerlo sería ajustar el número a mano. Restan otros 0,3 puntos.
3. Lo demás que falta está repartido: oreja alto de frente (95,4), contorno lejano del 3/4 en la base de la nariz y la boca (ruidosas, 92 a 93 %), largo del filtro (97,6).

## Cómo se trabajó

- Las manchas bajo el ojo derecho, en el lagrimal izquierdo y en el filtro no eran forma: son acné de sombras proyectadas del render en zonas de la malla de codex con triángulos muy grandes (con las sombras apagadas desaparecen, y un ajuste local de la superficie no las cambiaba). Las hojas y los recortes de control de esta fase se renderizan sin sombras proyectadas (`zoom_e.py`, `vistas4.py`). El medidor no usa sombras.
- La base se subdividió una vez para poder esculpir el filtro, el arco y la ojera, que en codex caían sobre triángulos de varios px.
- Herramientas: `vuelta.py` (operaciones nuevas: mover3, cresta, angostar, oreja_v, suavizar, mejilla), `paso.sh`, `medir.sh`, `fijar_centro.sh`, `comparar.py`, `zoom_e.py`, `hoja4.sh`. Operaciones de cada vuelta: `ops_<N>a.json`; descartadas: `ops_*_descartada.json`.
- Puntos: siguen siendo índices de vértice. Los del filtro, el arco de Cupido y la ojera se fijaron en la vuelta 1 sobre el render de 4096 (error 0,4 a 0,7 px). En la vuelta final todos se dibujaron sobre el render de 4096 (`hoja_final_puntos.png`, rojo los de antes y azul los del centro): caen sobre su rasgo, salvo los del borde de la cara (sobre el frente de la oreja, ver arriba).
- Ojos: no se tocaron en esta fase; siguen detrás del borde de los párpados.

## Lo que a ojo todavía no se parece

- La nariz sigue más ancha en las alas y con las narinas a la vista de frente; la punta no tiene el lóbulo redondo de la referencia.
- Los labios son más finos y el reborde del labio de arriba es más débil que en la referencia; el arco de Cupido se ve, pero suave.
- La cara se ve más ancha a la altura de los ojos (los anchos inestables) y las orejas sobresalen menos.
- La parte de arriba de la oreja quedó achatada; el hélix no tiene la curva de la referencia.
- Quedan bandas suaves en el cuello de frente.


## Revisión de la sesión principal (2026-11-21 19:00)

- Medición de `vueltas_e/cabeza_final.glb` repetida: las 115 medidas dan idéntico (97,49 %); el medidor ya suma el grupo relieve (37 medidas), que no existía al hacer estas vueltas: con él, 93,49 % en 152.
- A ojo cambia poco: nariz más angosta, orejas más cortas; sigue siendo un maniquí liso.
