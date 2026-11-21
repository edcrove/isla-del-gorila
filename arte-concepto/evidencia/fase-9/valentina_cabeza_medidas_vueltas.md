# Vueltas sobre codex_v3 (fase B, 2026-11-21)

Meta: total ≥ 98 % con todas las medidas y solo con las comprobables; ninguna medida comprobable debajo de 95 %; las ruidosas dentro de su piso de ruido. La definición de similitud no cambió.

| Vuelta | Total | Comprobables | Ojos | Nariz | Boca | Mejillas | Quijada | Profundidad | Craneo | Curvas | Debajo de 95 % (comprobables) | Qué se cambió |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 96.63 % | 97.17 % | 97.4 | 96.6 | 97.3 | 96.7 | 92.1 | 94.4 | 98.7 | 97.9 | 9 (5) | codex_v3 sin tocar (línea base). |
| 1 | 97.81 % | 98.40 % | 97.4 | 98.0 | 98.9 | 95.8 | 98.4 | 95.7 | 98.7 | 98.1 | 5 (1) | Siluetas: ancho del cráneo, mandíbula y cuello de frente (la mandíbula entra al cuello 13 px más arriba); perfil del cráneo, la frente y la garganta; perfil fino de la línea media (nariz, labios, mentón). |
| 2 | 98.56 % | 98.65 % | 99.1 | 98.0 | 99.1 | 97.4 | 98.4 | 98.6 | 98.7 | 98.2 | 1 (0) | Ojos 10 px más adentro; cejas 5 px más abajo; ojos 1,75 px más anchos por lado; alas de la nariz 1,2 px más anchas por lado; pómulo y mejilla del contorno 3/4. |
| 3 | 98.71 % | 98.95 % | 98.9 | 98.8 | 99.1 | 97.5 | 98.7 | 98.6 | 99.1 | 97.7 | 2 (0) | Ojos 2 px más abajo (la subida de la vuelta 2 alargaba la nariz de frente); base de la nariz 1,3 px más arriba; orejas 10 a 12 filas más arriba (manda el frente); mandíbula de frente otra vez. |
| 4 | 98.83 % | 98.86 % | 99.3 | 98.7 | 98.9 | 97.9 | 98.9 | 99.0 | 99.0 | 97.9 | 1 (0) | Cráneo y punta de las orejas apenas hacia la vista de espalda; ojos 1,8 px más adentro; cejas 2 px más abajo; costado del mentón en el 3/4. |
| 5 | 98.83 % | 98.86 % | 99.3 | 98.7 | 98.9 | 97.9 | 98.9 | 99.0 | 99.0 | 97.9 | 1 (0) | A ojo: globos oculares alisados (sin el botón del iris, curva leve detrás de los párpados); alisado de cuatro marcas de la malla original. |

## Resultado final (cabeza_final.glb = vuelta 5)

- Total 98.83 %; solo comprobables 98.86 %; mínima comprobable: pómulo: altura en 3/4 (sobre el mentón) (96.0 %).
- Debajo de 95 %: espalda: ancho fila por fila (93.9 %, piso de ruido 93.1 %).
- Ruidosas fuera de su piso de ruido: ninguna.
- Tabla completa: `medicion_final.txt`. Puntos: `hoja_final_puntos.png` (leyenda en `leyenda_hoja_final_puntos.txt`).

## Medidas que bajaron más de 1 punto en una vuelta, y por qué

- Vuelta 1: ángulo nasofrontal 98,6 → 97,0 y hundimiento de la mejilla en 3/4 97,4 → 94,3 (ruidosas; efecto del ajuste de perfil y de mandíbula, corregidas en las vueltas 2 a 4); ancho del mentón 98,3 → 97,1 (la mandíbula de frente se angostó hacia la referencia).
- Vuelta 2: largo de la nariz de frente 96,9 → 95,5 (subí los ojos 2 px; se deshizo en la vuelta 3); ojo hundido bajo la ceja en 3/4 98,9 → 97,6 (ruidosa; por llevar los ojos hacia atrás).
- Vuelta 3: espalda fila por fila 96,4 → 93,2 (ruidosa; subir las orejas a donde las pone el frente las aleja de la espalda, que está dibujada más grande; queda dentro de su piso de 93,1); altura donde la mandíbula entra al cuello 98,4 → 96,8 y nariz a boca 100 → 98,4 (por mover orejas y base de la nariz); ojo detrás de la glabela 97,8 → 96,2 (ruidosa, corregida en la vuelta 4).
- Vuelta 4: pómulo sobre la cuerda en 3/4 99,5 → 98,1 (al meter el costado del mentón cambia la cuerda).
- Vuelta 5: ninguna.
- Las informativas (ángulo de la mandíbula en el perfil, ancho del puente, ancho de la cara delante de las orejas) no cuentan.

## Descartado

- Primera versión de la vuelta 1: daba 97,79 % pero dejaba escalones a la altura de las orejas y de la mandíbula (el escalón de la oreja se colaba en el suavizado). Rehecha con ventanas que no lo incluyen y rampas largas.
- Corrección del contorno 3/4 en todas las filas (vuelta 2): bajaba el total de 98,46 a 98,28 porque movía el mentón y el perfil. Quedó solo en las filas de la mejilla.
- Corrección del 3/4 a la altura de la ceja y ensanche de las orejas con ventana corta (vuelta 4): la primera bajaba ojos y labios más de 1 punto; la segunda dejaba costuras encima y debajo de la oreja y una muesca en la coronilla.
- Peso lateral de la corrección de mandíbula normalizado con el ancho de la silueta: dejaba una raya donde termina el lóbulo. Se cambió por un ancho de cara suave.
- Bajar las orejas 3 a 4 filas para acercar la espalda (vuelta 4): bajaba la altura del ángulo de la mandíbula a 94,5 %.

## Cambio en el medidor durante la fase B

- "Ancho de la cara en el pómulo (delante de las orejas)" pasó a informativa. En la referencia se lee dónde empieza la oreja; en la malla ese punto no tiene una definición geométrica estable (tres criterios dieron 1,10, 1,38 y 1,53 E para la misma cabeza; a ojo, codex_v3 da 1,25 contra 1,23 de la referencia). La similitud quedó con 63 medidas y el ranking de la fase A se rehízo con el mismo criterio.

## Control a ojo

- Hoja `hoja_vueltas.png`: referencia, codex_v3 y final en frente, 3/4, perfil y espalda.
- Sin escalones ni rayas duras. Quedan bandas suaves en la mejilla de perfil (pómulo, hueco y línea de la mandíbula) que vienen de acercar el contorno 3/4 y la mandíbula a la referencia.
- Ojos: el globo queda detrás del borde de los párpados con una curva leve; se quitó el botón del iris.
- Los 14 puntos de adentro se comprobaron sobre el render de 4096 px de la cabeza final: comisuras de los ojos, bordes de los párpados, alas de la nariz, comisuras y bordes de los labios siguen sobre su rasgo.
- No se arregló: tres manchitas bajo el ojo derecho y un defecto en el lagrimal izquierdo que ya estaban en la malla de codex.

## Cómo rehacer

    V=.medir/forma/ref3d/medidas/vueltas
    $V/bl.sh $V/glb_npz.py a_npz .medir/forma/ref3d/codex/v3/cabeza_codex_standalone.glb $V/b0.npz
    $V/cadena.sh "ops_1a:t1a ops_1b:b1 ops_2a:t2a ops_2b:t2b ops_2c:b2 ops_3a:t3a ops_3b:b3 ops_4a:t4a ops_4b:b4 ops_5a:b5"

Cada paso (`paso.sh`) aplica un archivo de operaciones con `vuelta.py`, exporta el glb y lo mide con `medir_cabeza.py` y los puntos de `puntos/puntos_codex_v3.json` (índices de vértice).

## Revisión de la sesión principal (2026-11-21 12:35)

- Medición de `cabeza_final.glb` repetida: salida idéntica, 98,83 % con 63 medidas, una debajo de 95 % (espalda fila por fila, ruidosa).
- La definición cambió durante la fase B: una medida de mejillas pasó a informativa, y la base de codex_v3 pasó de 96,50 % (64 medidas) a 96,63 % (63).
- A ojo la cabeza final no se parece a la referencia en la superficie: es un maniquí liso, sin el relieve de cejas, labios, pómulos ni surcos, y en el perfil quedan bandas horizontales suaves en la mejilla. Las medidas comprueban posiciones, anchos y siluetas, no el relieve.
- Los modelos y los scripts quedan en `.medir/forma/ref3d/medidas/` (sin commitear).
