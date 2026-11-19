# Valentina, forma vuelta 6: opinión visual de codex y qué no miraba la medición

Fecha: 2026-11-19, 15:57. Hoja: `valentina_forma_6_referencia_vs_modelo.jpg` (arriba la referencia gris, abajo el modelo en arcilla de Blender, mismas 6 vistas).

Ed dijo que la cabeza no está bien (forma de la cabeza, pómulos y otras cosas) aunque la medición de la vuelta 6 daba PASA. Se le pidió opinión a codex dos veces, con la referencia y el modelo, sin puntajes. Las dos corridas coinciden.

## Resumen de las dos opiniones

No se lee como la misma persona. Lo primero que se ve mal es el cráneo; después, las mejillas.

| Orden | Zona | Qué cambiar |
|---|---|---|
| 1 | Nuca | Sacar el escalón horizontal bajo el cráneo; la parte baja del occipital entra 10 a 15 mm de más y el cuello arranca de golpe. Tiene que ser una curva continua |
| 2 | Bóveda del cráneo | Coronilla chata y esquinas cuadradas: subir el centro 5 a 8 mm y angostar los costados de arriba 5 a 10 % |
| 3 | Pómulo | El punto alto está bajo y hacia adentro: llevarlo unos 5 mm arriba y afuera, como un plano ancho hacia la oreja |
| 4 | Mejilla | Rellenar el surco diagonal del ojo a la boca (4 a 7 mm, o la mitad de su profundidad); la mejilla de la referencia es magra pero continua |
| 5 | Mandíbula y mentón | 5 a 12 % más angostos, ángulos más suaves, mentón menos ancho y 3 a 5 mm menos salido |
| 6 | Frente y sienes | Frente menos vertical y más curva; sienes 5 % más angostas con un hueco suave |
| 7 | Boca | 5 a 8 % más angosta, comisuras neutras (hoy parece sonreír), labios 2 a 4 mm hacia adentro |
| 8 | Ojos y órbitas | Abertura 5 % más larga hacia afuera, borde de arriba de la órbita definido, sin el pellizco del extremo |

Además: orejas 10 a 15 % chicas, bajas y demasiado pegadas; cuello fino justo bajo el cráneo; ceja y entrecejo sin estructura; nariz corta y blanda.

Defectos de malla, no de parecido: escalón de la nuca, surco de las mejillas, pellizco donde el cuello entra al cráneo, tramos rectos en mandíbula y mentón.

Método que recomiendan las dos: formas propias escritas en código por zona (cráneo y nuca, pómulo y mejilla, mandíbula, órbitas, boca), ajustadas con varias vistas, de lo grande a lo chico. No seguir afinando los controles del generador para el parecido final y no reemplazar la cabeza.

## Por qué la medición daba PASA

Medía el borde de adelante del perfil, anchos en siete franjas, el fondo máximo del cráneo y 12 rasgos de frente. No medía el borde de atrás del perfil, la espalda fila por fila ni la superficie entre contornos. Medido ahora sobre las mismas imágenes de la vuelta 6:

| Control nuevo | Valor | Límite |
|---|---|---|
| Perfil, cráneo y nuca por atrás: desvío medio | 0,05 | 0,03 |
| Perfil, cráneo y nuca por atrás: desvío máximo | 0,11 (unos 12 mm) | 0,06 |
| Espalda, ancho fila por fila: desvío medio | 0,05 | 0,03 |
| Espalda, ancho fila por fila: desvío máximo | 0,45 (donde terminan las orejas); 0,16 en la entrada al cuello | 0,06 |

Con estos controles la vuelta 6 da NO PASA. La regla cambió: ningún desvío fila por fila puede quedar fuera (antes se perdonaban 2).

El escalón de la nuca no estaba en la malla de partida (`f0`): aparece entre las vueltas 1 y 4, con los cambios de cuello y cráneo.

## Sin verificar

- El surco de la mejilla no se puede medir por contorno; hace falta un control sobre la malla (ángulo entre caras vecinas) o comparar sombreado.
- De los controles que propone codex, el mapa de profundidad no se puede hacer: la referencia es una imagen, no un modelo 3D.
- Los milímetros de la tabla son estimaciones de codex a ojo, no medidas.
