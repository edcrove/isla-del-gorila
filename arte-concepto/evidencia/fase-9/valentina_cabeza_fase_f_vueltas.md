# Fase F: relieve, valles y crestas (2026-11-21)

Partida: `cabeza_e8.glb` (la final de la fase E). Medidor: `medir_cabeza.py` con el grupo nuevo "relieve" (37 medidas, 10 comprobables). Todo junto: 152 medidas. La copia congelada de la tabla de la fase E está en `vueltas_fase_e.md`.

Regla del grupo nuevo (decisión (b) más silueta):
- Puntos de adentro (cresta = máximo, valle = mínimo del relieve dentro de ventanas ancladas a los puntos de antes): se leen por brillo con la misma regla en la referencia y en el modelo.
- El modelo se lee en un render de Cycles con la luz estimada de la referencia (`luz/luz_referencia.json`), fijada una vez antes de la vuelta F1 y no tocada después.
- Puntos de perfil, 3/4 y espalda: por la silueta (geometría).
- La regla por profundidad queda solo informativa (`relieve_profundidad_informativo` en el JSON).

Meta: 98 % en todo (115 + relieve).

| Vuelta | Todo (152) | Relieve (37) | Comprobables | 115 | 63 de antes | Centro (42) | Perfil y 3/4 (10) | Ojos | Nariz | Boca | Mejillas | Quijada | Profundidad | Cráneo | Curvas | Debajo de 95 % (relieve) | Qué se cambió | Qué se descartó |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| partida (e8) | 96.05 | 91.58 | 98.29 | 97.49 | 98.77 | 96.1 | 95.4 | 99.3 | 98.9 | 98.6 | 98.7 | 98.3 | 99.1 | 98.9 | 97.9 | 30 (19) | Re-medida con la regla de brillo y la luz fija. | — |
| F1 | 96.32 | 92.64 | 98.30 | 97.50 | 98.78 | 96.1 | 95.4 | 99.3 | 98.9 | 98.6 | 98.7 | 98.3 | 99.1 | 99.0 | 97.9 | 30 (19) | Eminencia frontal 1,6 px adelante; hueco bajo la ceja 1 px atrás; sien 1,2 px atrás. | — Baja que queda: hueco del ojo bajo la ceja, altura 95,2→92,0 y de la ceja al hueco 94,4→91,2 (el hueco se leyó más arriba). |
| F2 | 96.36 | 92.86 | 98.30 | 97.49 | 98.77 | 96.1 | 95.4 | 99.2 | 98.9 | 98.6 | 98.7 | 98.3 | 99.1 | 99.0 | 97.9 | 30 (19) | Ceja medial 3 px adelante y 1 px arriba, ceja lateral 0,8 px atrás (para llevar el máximo de la ceja hacia adentro); surco del cuello 1,6 px atrás. | Sien más honda, ojera marcada y el mismo surco del cuello: el total no se movía y la ojera se iba hacia adentro (distancia a la línea media 98,3→93,9). |
| F3 | 96.42 | 93.10 | 98.37 | 97.49 | 98.77 | 96.1 | 95.4 | 99.2 | 98.9 | 98.6 | 98.7 | 98.4 | 99.1 | 99.0 | 97.9 | 29 (18) | Ancho del cuello y la mandíbula fila por fila (filas 540 a 660), hacia la espalda de la referencia. | Hundir la ceja a mitad de camino para empujar el máximo hacia adentro: lo empujó hacia afuera (reborde de la ceja 66,4→37,6, ángulo ceja-ojo-pómulo 70,6→47,3; relieve 92,86→91,46). |
| F4 | 96.52 | 93.46 | 98.44 | 97.51 | 98.78 | 96.1 | 95.5 | 99.2 | 99.0 | 98.6 | 98.7 | 98.4 | 99.1 | 99.0 | 97.9 | 27 (16) | Entrecejo 0,8 px atrás; eminencia frontal 0,8 px adelante y más hacia afuera. | Una versión con la glabela más hundida: bajaba el ángulo nasofrontal 98,9→94,9 y la inclinación de la frente 97,9→96,7. |
| F5 | 96.59 | 93.76 | 98.44 | 97.51 | 98.78 | 96.1 | 95.5 | 99.2 | 99.0 | 98.6 | 98.7 | 98.4 | 99.1 | 99.0 | 97.9 | 25 (14) | Pómulo 0,8 px adelante y hueco bajo el pómulo 0,6 px atrás, en el borde de la cara; centro de la frente 1,2 px atrás (glabela y frente más planas). | Primera versión con el hueco del pómulo más grande: el valle se movía al revés. Baja que queda: ángulo pómulo-hueco-mandíbula 97,9→95,9 (ruidosa). |
| F6 | — | — | — | — | — | — | — | — | — | — | — | — | — | — | — | — | — | Ojera como surco y surco del cuello más bajo: total igual (96,59), la ojera se iba hacia adentro (98,3→96,1) y el surco del cuello hacia afuera (82,4→80,8). Se paró ahí: las vueltas daban 0,04 a 0,1 puntos cada una. |

## Resultado: `cabeza_final.glb` (= F5)

- Todo junto (152): **96,59 %**; relieve: **93,76 %** (comprobables 98,90 % en 10); 115: 97,51 %. **No se llegó al 98 %.**
- 25 medidas debajo de 95 %, 3 de ellas comprobables (los anchos de la cara de la fase C, sin cambio).
- Relieve debajo de 95 % (14, todas ruidosas):
  - ceja: reborde, distancia a la línea media 66,4; ángulo ceja-ojo-pómulo 70,6; de la ceja al hueco del ojo 91,2;
  - sien: altura 72,8 y distancia a la línea media 85,4;
  - surco del cuello: distancia a la línea media 82,4 y altura 93,0;
  - hueco del ojo bajo la ceja: distancia 92,0 y altura 92,0; ojera, altura 92,8; glabela, altura 94,4;
  - pómulo, distancia a la línea media 93,7; perfil: eminencia frontal 93,8; 3/4: hueco bajo el pómulo 89,7.
- Medición completa: `medicion_final.txt` y `medicion_final.json`. Hojas: `hoja_vueltas.png` (referencia, e8 y final en 4 vistas), `hoja_valles_crestas_final.png` (puntos del relieve en las 6 vistas) y `hoja_final_puntos.png` (puntos de antes en el render de 4096).

## Qué impide el 98 %

1. La ceja: en el render con la luz de la referencia el brillo máximo de la ceja cae en la cola (0,312 E de la línea media; la referencia 0,228). Adelantar la parte de adentro lo corrió poco (F2) y hundir la mitad lo corrió hacia afuera (F3). Esas dos medidas y el ángulo ceja-ojo-pómulo restan 0,6 puntos del total.
2. Los 4 anchos y distancias al borde de la cara (fase C) siguen igual: 0,5 puntos.
3. Sien, surco del cuello y hueco del ojo: el máximo y el mínimo del brillo en zonas casi planas se mueven varios px con cambios de menos de 1 px de forma; son ruidosas en la referencia (30 % en la sien, 58 % en el hueco del ojo de un lado al otro).

## Lo que a ojo todavía no se parece

- La ceja se ve más fuerte en la cola que en el centro; en la referencia el reborde más claro está sobre el centro del ojo.
- La nariz sigue más ancha en las alas, con las narinas a la vista de frente.
- Los labios siguen finos y el arco de Cupido suave.
- La cara se ve más ancha a la altura de los ojos; la parte de arriba de la oreja está achatada.
- Quedan bandas suaves en el cuello de frente (también en e8).

## Revisión de la sesión principal (2026-11-21 19:15)

- Medición de `vueltas_e/cabeza_final.glb` (F5) repetida: salida idéntica, 96,59 % en 152 medidas, relieve 93,76 %.
- Luz fija de la referencia en `medidas/luz/luz_referencia.json` (principal 10° a la derecha, 45° de elevación, ambiente 0,15).
