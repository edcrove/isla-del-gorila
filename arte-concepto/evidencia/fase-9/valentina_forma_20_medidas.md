# Valentina, forma en gris, vuelta 20

Pedido de Ed sobre la forma 19: "la quijada, posición de los ojos y forma de la nariz".
Hojas: `valentina_forma_20_a.jpg` y los recortes `valentina_forma_20_frente.jpg`,
`valentina_forma_20_tres_cuartos.jpg` y `valentina_forma_20_perfil.jpg`
(referencia | forma 19 | forma 20).

## Qué cambió

| Zona | Cambio |
|---|---|
| Ojos | Ojo entero (globo, párpados y pestañas) 9 mm atrás y reborde de la ceja 3,5 mm adelante |
| Nariz | Alas abiertas y redondas a la altura de la punta, punta más ancha; la punta sale de la proyección 3D |
| Quijada | Rama y ángulo de la mandíbula proyectados con fuerza 0,9, ángulo 5 mm afuera, mentón redondeado, pómulo de 0,6 a 0,3 |

## Medidas nuevas (fracción de ojos-mentón, mismo método en los dos)

| Medida | Referencia | Forma 19 | Forma 20 |
|---|---|---|---|
| Párpado detrás del nasion, de perfil | 0,17 (a ojo) | 0,07 | 0,13 |
| Punta de la nariz sobre la unión con el labio | 0,15 | 0,17 | 0,18 |
| Ángulo nasolabial | 100° | 108° | 110° |
| Nasion bajo la ceja | 0,02 | 0,02 | 0,02 |
| Ángulo de la quijada bajo los ojos | 0,45 | 0,44 | 0,44 |
| Medio ancho en el ángulo de la quijada | 0,56 | 0,64 | 0,61 |

## medir_forma.py

| | Forma 19 | Forma 20 |
|---|---|---|
| Contornos fuera | 3 de 26 | 2 de 26 |
| Rasgos fuera | 2 de 12 | 2 de 12 |
| Desvíos fila por fila fuera | 3 de 8 | 2 de 8 |
| Contorno de frente, desvío máximo | 0,10 | 0,07 |
| Ancho de las mejillas bajo las orejas | +0,07 | +0,01 |
| Resultado | NO PASA | NO PASA |

Sigue fuera: el ancho de espaldas a la altura de las orejas (0,17) y dos rasgos
medidos con puntos poco confiables (extremo del ojo y ancho de las alas). Con los
vértices reales, el extremo de afuera del ojo sube 0,007 (referencia 0,036).

## Sin resolver

- De perfil la punta de la nariz queda más alta y en punta que la de la referencia
  (110° contra 100°); en la referencia es más redonda.
- El ángulo de la quijada no se puede medir como punto en la silueta: el cuello la tapa.
- En 3/4 la mejilla todavía tiene un plano hundido del pómulo al mentón, más suave que en la 19.
- No se vio con pelo, cejas ni piel, ni dentro del juego.

# Vuelta 21

Hojas: `valentina_forma_21_a.jpg` y recortes `valentina_forma_21_{frente,tres_cuartos,perfil}.jpg` (referencia | forma 20 | forma 21).

| Medida | Referencia | Forma 20 | Forma 21 |
|---|---|---|---|
| Punta de la nariz sobre la unión con el labio | 0,152 | 0,18 | 0,144 |
| Ángulo nasolabial | 100° | 110° | 104° |
| Medio ancho en el ángulo de la quijada | 0,562 | 0,606 | 0,566 |
| Proyección de la nariz / labios | 0,22 / 0,11 | 0,22 / 0,11 | 0,23 / 0,11 |
| Espalda, desvío máximo fila por fila | 0 a 0,06 | 0,17 | 0,20 |

Cambios: punta de la nariz hacia abajo, tres empujes en la mejilla, ángulo de la quijada 3 mm adentro, ojo 12 mm atrás y reborde de la ceja 4,5 mm adelante. medir_forma.py: 2 de 26 contornos y 2 de 12 rasgos fuera, igual que la 20.

Sin resolver: de perfil el ojo se ve como un hueco sin párpado; de frente los ojos no tienen la forma almendrada ni el pliegue del párpado; labios planos y anchos frente a los de la referencia; transición del pómulo a la quijada todavía visible en 3/4; la espalda empeoró de 0,17 a 0,20 sin tocarla.

# Vuelta 22

Hojas: `valentina_forma_22_a.jpg` y recortes `valentina_forma_22_{frente,tres_cuartos,perfil}.jpg` (referencia | forma 21 | forma 22).

| Medida | Referencia | Forma 21 | Forma 22 |
|---|---|---|---|
| Párpado detrás del nasion (malla) | ~0,17 | 0,152 | 0,159 |
| Punta de la nariz sobre la unión con el labio (imagen) | 0,152 | 0,144 | 0,132 |
| Ángulo nasolabial (imagen) | 100° | 104° | 112° |
| Medio ancho en el ángulo de la quijada | 0,562 | 0,566 | 0,578 |
| Proyección de labios | 0,11 | 0,11 | 0,12 |
| Espalda, desvío máximo fila por fila | 0 a 0,06 | 0,20 | 0,18 |

Cambios: ojo 10 mm atrás en una zona más ancha, párpados menos hundidos y pliegue marcado, más volumen y arco de cupido en los labios, más suavizado en la mejilla, "costado angosto" corrido adelante. medir_forma.py: 2 de 26 contornos y 2 de 12 rasgos fuera.

Sin resolver: el ángulo nasolabial retrocedió sin tocar la nariz (volumen del labio y cambio en los puntos de alineación); de frente los labios siguen anchos y en banda; de perfil hay un bulto bajo el ojo.

# Vuelta 23 (última en gris de esta tanda)

Hojas: `valentina_forma_23_a.jpg` y recortes `valentina_forma_23_{frente,tres_cuartos,perfil}.jpg` (referencia | forma 22 | forma 23).

| Medida | Referencia | Forma 22 | Forma 23 |
|---|---|---|---|
| Punta de la nariz sobre la unión con el labio (imagen) | 0,152 | 0,132 | 0,144 |
| Ángulo nasolabial (imagen) | 100° | 112° | 111° |
| Párpado detrás del nasion (malla) | ~0,17 | 0,159 | 0,16 |
| Medio ancho a 0,52 E bajo los ojos (fila por fila) | 0,550 | — | 0,554 |
| Espalda, desvío máximo fila por fila | 0 a 0,06 | 0,18 | 0,17 |

Cambios: zona de "ojo hacia atrás" más angosta (corría el puente de la nariz), labio de arriba con tubérculo y picos, comisuras hundidas, sin bolsa bajo el ojo, "costado angosto" en 5 mm, ceja más pesada. medir_forma.py: 2 de 26 contornos y 2 de 12 rasgos fuera, los mismos de siempre.

Opinión de codex (3 corridas, `.medir/forma/opinion23/`): 5/10 y "misma persona: no" en las tres. Coinciden 3 de 3 en: labios salidos de perfil, surco diagonal de la mejilla, mandíbula angosta, comisuras pellizcadas, paso brusco del labio de abajo al mentón, cuello alto ancho y orejas simplificadas. El ángulo nasolabial sigue 11° arriba de la referencia.
