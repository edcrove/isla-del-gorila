# Cuerpo 4 de Valentina, medidas

Relieve muscular con la pasada `_definicion`: volumen en la forma (deltoides, bíceps, tríceps, vastos, rótula, pliegue del glúteo, gemelo y sóleo) y surcos finos en el normal map de la piel. Medido con `.medir/medir_cuerpo.py`; la sesión principal lo repitió el 2026-11-20 a las 10:53 y la salida dio igual: 2 bandas fuera (antes 3; el brazo de frente volvió a ok). La cara mide igual que en el cuerpo 3.

Revisión a ojo con luz rasante (`valentina_cuerpo_4_rasante_*.jpg`: referencia, gris lateral, gris arriba, con normal lateral, con normal arriba): deltoides y tríceps se leen bien con el normal map; el pliegue del glúteo aparece como una línea; la rodilla con el normal map queda con manchas irregulares, no como la rótula redonda de la referencia; los gemelos siguen angostos. En gris sin normal map el cambio es chico.

```
LARGOS (fracción de la altura)                 ref  modelo     dif
cabeza                                   0.130   0.120  -0.010  FUERA
cuello                                   0.042   0.044  +0.002  ok
torso                                    0.346   0.350  +0.004  ok
pierna                                   0.482   0.486  +0.004  ok
brazo                                    0.422   0.430  +0.008  ok
FRENTE: medio ancho (hombros, deltoides, cuello, cintura, cadera); ancho (brazo, pierna)
frente: hombros                          0.124   0.129  +0.005  ok
frente: deltoides                        0.128   0.133  +0.005  ok
frente: brazo                            0.045   0.050  +0.005  ok
frente: antebrazo                        0.036   0.037  +0.001  ok
frente: cuello                           0.028   0.026  -0.003  ok
frente: cintura                          0.066   0.067  +0.002  ok
frente: cadera                           0.180   0.179  -0.001  ok
frente: muslo                            0.103   0.108  +0.006  ok
frente: rodilla                          0.058   0.058  +0.001  ok
frente: gemelo                           0.072   0.076  +0.004  ok
frente: tobillo                          0.032   0.029  -0.003  ok
ESPALDA
espalda: hombros                         0.123   0.129  +0.006  ok
espalda: deltoides                       0.126   0.133  +0.007  ok
espalda: brazo                           0.051   0.050  -0.001  ok
espalda: antebrazo                       0.036   0.037  +0.001  ok
espalda: cintura                         0.064   0.067  +0.004  ok
espalda: cadera                          0.178   0.179  +0.001  ok
espalda: muslo                           0.103   0.108  +0.005  ok
espalda: rodilla                         0.058   0.058  +0.001  ok
espalda: gemelo                          0.073   0.076  +0.004  ok
espalda: tobillo                         0.032   0.029  -0.003  ok
PERFIL (adelante/atrás: desde el eje del tobillo; profundidad: de adelante a atrás)
perfil: busto_adelante                   0.121   0.125  +0.004  ok
perfil: profundidad_busto                0.159   0.161  +0.002  ok
perfil: profundidad_cintura              0.101   0.094  -0.007  FUERA
perfil: gluteos_atras                    0.056   0.061  +0.005  ok
perfil: profundidad_gluteos              0.141   0.138  -0.003  ok
perfil: profundidad_muslo                0.122   0.127  +0.006  ok
perfil: profundidad_rodilla              0.069   0.069  -0.000  ok
perfil: profundidad_gemelo               0.076   0.081  +0.005  ok
NIVELES (fracción de la altura desde la coronilla)
nivel hombros                            0.172   0.164  -0.008  ok
nivel cintura                            0.350   0.338  -0.012  ok
nivel cadera                             0.420   0.424  +0.004  ok
nivel entrepierna                        0.518   0.514  -0.004  ok
nivel rodilla                            0.738   0.720  -0.018  ok
nivel gemelo                             0.792   0.786  -0.006  ok
nivel tobillo                            0.914   0.928  +0.014  ok
nivel busto (perfil)                     0.266   0.264  -0.002  ok
nivel glúteos (perfil)                   0.488   0.470  -0.018  ok
bandas fuera: 2 (cabeza, perfil: profundidad_cintura)
```
