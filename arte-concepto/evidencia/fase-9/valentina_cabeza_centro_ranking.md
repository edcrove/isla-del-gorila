# Ranking con el centro de la cara (fase C, 2026-11-21)

Medidas: 63 de antes (sin cambios) + 42 nuevas del centro de la cara = 105. Misma fórmula de puntaje. Sin vueltas de ajuste.

| # | Cabeza | Total anterior (63) | Centro de la cara (42) | Total general (105) | Centro sin inestables (38) | General sin inestables (101) | Centro, solo comprobables (23) | Rasgos ausentes | Centro debajo de 95 % |
|---|---|---|---|---|---|---|---|---|---|
| 1 | final | 98.83 | **89.52** | 95.10 | 89.93 | 95.48 | 87.57 | 2 | 18 |
| 2 | codex_v3 | 96.62 | **88.90** | 93.53 | 89.28 | 93.86 | 87.22 | 2 | 20 |
| 3 | juego | 93.91 | **92.39** | 93.30 | 93.96 | 93.93 | 93.42 | 0 | 18 |
| 4 | codex_v1 | 95.39 | **87.69** | 92.31 | 87.59 | 92.46 | 85.86 | 2 | 23 |
| 5 | ajustada_v3 | 96.58 | **84.85** | 91.88 | 83.91 | 91.81 | 79.01 | 4 | 21 |
| 6 | ajustada_v4 | 96.51 | **84.40** | 91.67 | 83.45 | 91.60 | 78.82 | 4 | 22 |
| 7 | ajustada_v2 | 96.09 | **84.63** | 91.50 | 83.71 | 91.43 | 78.77 | 4 | 23 |
| 8 | codex_v2 | 94.05 | **87.26** | 91.33 | 87.21 | 91.48 | 83.05 | 3 | 17 |
| 9 | ajustada_v1 | 95.79 | **83.16** | 90.74 | 82.11 | 90.64 | 77.80 | 4 | 26 |
| 10 | hunyuan_b | 94.91 | **83.58** | 90.38 | 82.34 | 90.18 | 77.88 | 4 | 24 |
| 11 | hunyuan_a | 92.74 | **84.63** | 89.50 | 83.64 | 89.32 | 81.46 | 3 | 25 |

- "final" es `vueltas/cabeza_final.glb` (fase B). "Rasgos ausentes": medidas cuyo rasgo no está modelado (filtro, arco de Cupido u ojera); valen 0.
- Inestables (cuentan en el total; se informan también sin ellas): ancho de la cara a la altura del párpado de abajo; ancho de la cara a mitad de la nariz; ancho de la cara en la base de la nariz; comisura del ojo al borde de la cara. Dependen de dónde termina la mejilla y empieza la oreja de frente; en las mallas ese límite no tiene una definición estable (es la misma ambigüedad que en la fase B dejó informativa "ancho de la cara delante de las orejas"), y en la malla del juego, con pocos vértices, el punto queda hasta 8 px corrido.

## Las 5 peores medidas nuevas de cada cabeza

- **final**: boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); nariz: ancho de la punta (66.0 %; ref 0.225, modelo 0.310); comisura del ojo al borde de la cara (73.6 %; ref 0.164, modelo 0.230); pómulo: del párpado de abajo al punto más saliente (82.0 %; ref 0.145, modelo 0.190)
- **codex_v3**: boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); nariz: ancho de la punta (68.4 %; ref 0.225, modelo 0.304); comisura del ojo al borde de la cara (71.3 %; ref 0.164, modelo 0.236); pómulo: altura del punto más saliente bajo la línea de los ojos (81.0 %; ref 0.171, modelo 0.219)
- **juego**: comisura del ojo al borde de la cara (43.9 %; ref 0.164, modelo 0.305); nariz: ancho de la punta (58.8 %; ref 0.225, modelo 0.327); nariz: ancho del dorso sobre la punta (79.9 %; ref 0.148, modelo 0.198); boca: altura de los picos sobre el centro del arco (85.0 %; ref 0.016, modelo -0.022); 3/4: contorno lejano a la altura de párpado de abajo, desde la ceja (86.9 %; ref 0.045, modelo 0.013)
- **codex_v1**: boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); 3/4: contorno lejano a la altura de entre la boca y el mentón, desde la ceja (55.7 %; ref 0.180, modelo 0.069); nariz: ancho de la punta (71.3 %; ref 0.225, modelo 0.296); 3/4: contorno lejano a la altura de boca, desde la ceja (75.1 %; ref 0.111, modelo 0.048)
- **ajustada_v3**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); ojera: del párpado de abajo al surco bajo el ojo (0.0 %; ref 0.056, modelo ausente); nariz: ancho de la punta (74.5 %; ref 0.225, modelo 0.288)
- **ajustada_v4**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); ojera: del párpado de abajo al surco bajo el ojo (0.0 %; ref 0.056, modelo ausente); nariz: ancho de la punta (74.3 %; ref 0.225, modelo 0.289)
- **ajustada_v2**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); ojera: del párpado de abajo al surco bajo el ojo (0.0 %; ref 0.056, modelo ausente); nariz: ancho de la punta (74.5 %; ref 0.225, modelo 0.288)
- **codex_v2**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); nariz: ancho de la punta (70.9 %; ref 0.225, modelo 0.297); comisura del ojo al borde de la cara (76.7 %; ref 0.164, modelo 0.222)
- **ajustada_v1**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); ojera: del párpado de abajo al surco bajo el ojo (0.0 %; ref 0.056, modelo ausente); nariz: ancho de la punta (57.4 %; ref 0.225, modelo 0.331)
- **hunyuan_b**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); ojera: del párpado de abajo al surco bajo el ojo (0.0 %; ref 0.056, modelo ausente); nariz: ancho de la punta (60.6 %; ref 0.225, modelo 0.323)
- **hunyuan_a**: boca: ancho del filtro a media altura (0.0 %; ref 0.091, modelo ausente); boca: separación de los picos del arco de Cupido (0.0 %; ref 0.120, modelo ausente); boca: altura de los picos sobre el centro del arco (0.0 %; ref 0.016, modelo ausente); nariz: ancho de la punta (66.1 %; ref 0.225, modelo 0.309); pómulo: del párpado de abajo al punto más saliente (72.8 %; ref 0.145, modelo 0.077)

## Revisión de la sesión principal (2026-11-21 15:38)

- Medición de `cabeza_final.glb` con los puntos del centro repetida: salida idéntica (centro 89,5 %).
- Puntos de la referencia revisados a ojo sobre `valentina_cabeza_centro_puntos.jpg`: caen sobre su rasgo.
- Con el centro de la cara, la cabeza del juego queda primera en ese grupo (92,39 %; 93,42 % solo comprobables) y es la única con filtro, arco de Cupido y ojera modelados. La final de la fase B baja a 89,52 %.
