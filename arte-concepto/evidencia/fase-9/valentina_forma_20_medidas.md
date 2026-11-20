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
