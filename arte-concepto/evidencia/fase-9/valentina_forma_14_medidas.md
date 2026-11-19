# Valentina, forma vueltas 10 a 14 (2026-11-19): meseta

Hoja: `valentina_forma_14_a.jpg` (arriba la referencia, abajo el modelo en arcilla). Ed le pidió a la sesión de Valentina seguir hasta que codex no pidiera más cambios. La sesión paró en la 14: codex no converge.

## Codex por vuelta (3 corridas, mediana; 10 = misma forma)

| Vuelta | General | Misma persona |
|---|---|---|
| 9 | 5 | 0 de 3 |
| 11 | 4,5 | 0 de 3 |
| 12 | 4,5 | 0 de 3 |
| 13 | 5 | 0 de 3 |
| 14 | 4,5 | 0 de 3 |

Sin tendencia. En ojos, boca y mandíbula pide direcciones opuestas de una vuelta a la otra. El "surco de la mejilla" no baja (6 a 8 sobre 10) aunque el pliegue de la malla ya no está: lo que ve es el plano ancho y chato de la mejilla.

## Medición de la vuelta 14

- Contornos: 2 de 26 fuera, los dos de espalda fila por fila, por los bordes de oreja (máximo 0,16).
- Rasgos: 2 de 12 fuera (extremo del ojo y ancho de las alas de la nariz). Las dos medidas no son confiables: el extremo del ojo toma el fondo de la cuenca, y el ancho de las alas cambia de 0,30 a 0,42 con la mejilla de al lado sin que cambie la nariz.
- Perfil de adelante y de atrás, y 3/4 lejano: dentro.
- Nuca: 21° de ángulo máximo.

## Qué cambió

- `head-angle-in` de 0,5 a 0,2: la cara entera estaba inclinada respecto de la referencia (frente 0,10 adelante, mentón 0,12 atrás).
- Formas propias solo sobre la piel: el suavizado movía 16 mm la geometría con la que se ajusta la ropa.
- Nuca y cuello alto más anchos; rellenos de mejilla; nariz más angosta y larga; cabeza menos cuadrada; orejas más grandes.
- `puntos_forma`: el punto bajo la nariz saltaba hasta 7 mm; ahora es la unión nariz–labio.

## Conclusión

Con controles del generador y empujes por elipsoide la forma llegó a su meseta. Lo que falta son planos (pómulo y mejilla), párpados, labios y detalle de orejas. Hace falta una cabeza 3D de referencia para ajustar la malla punto a punto, o aceptar esta forma.

## Sin verificar

- Sin exportar ni importar: no se vio en el juego ni con pelo, cejas y piel.
- No se revisó si la ropa sigue calzando en cuello y hombros.
- El techo de este pedido a codex no está calibrado (referencia contra sí misma).
