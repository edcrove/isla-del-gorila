# Ranking de cabezas contra la referencia (fase A)

Similitud = promedio del puntaje de 63 medidas (definición en LEEME.md). Meta: total ≥ 98 % y ninguna medida debajo de 95 %.

| # | Candidata | Total | Ojos | Nariz | Boca | Mejillas | Quijada | Profundidad | Craneo | Curvas | Debajo de 95 % | Solo medidas comprobables |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | codex_v3 | **96.62 %** | 97.6 | 96.4 | 97.2 | 96.7 | 92.1 | 94.4 | 98.7 | 97.9 | 9 | 97.13 % |
| 2 | ajustada_v3 | **96.58 %** | 97.1 | 97.4 | 96.5 | 93.3 | 94.8 | 93.9 | 98.7 | 97.7 | 13 | 96.65 % |
| 3 | ajustada_v4 | **96.51 %** | 95.8 | 97.1 | 96.3 | 93.4 | 94.8 | 95.3 | 98.7 | 97.7 | 13 | 96.18 % |
| 4 | ajustada_v2 | **96.09 %** | 96.8 | 95.7 | 94.7 | 93.5 | 94.6 | 93.9 | 98.7 | 97.6 | 15 | 96.01 % |
| 5 | ajustada_v1 | **95.79 %** | 92.9 | 95.8 | 96.7 | 93.6 | 94.5 | 93.9 | 98.7 | 97.6 | 16 | 95.56 % |
| 6 | codex_v1 | **95.39 %** | 97.4 | 96.3 | 96.7 | 91.5 | 86.7 | 96.1 | 97.8 | 95.6 | 17 | 95.16 % |
| 7 | hunyuan_b | **94.91 %** | 92.4 | 95.7 | 95.9 | 92.0 | 94.5 | 93.6 | 97.4 | 95.0 | 23 | 95.11 % |
| 8 | codex_v2 | **94.05 %** | 98.0 | 97.4 | 76.5 | 97.1 | 89.0 | 96.2 | 98.8 | 97.5 | 17 | 93.96 % |
| 9 | juego | **93.91 %** | 89.7 | 95.9 | 93.2 | 97.2 | 89.0 | 92.2 | 97.9 | 95.6 | 26 | 94.06 % |
| 10 | hunyuan_a | **92.74 %** | 88.9 | 88.8 | 89.9 | 95.1 | 93.6 | 93.1 | 97.0 | 93.9 | 31 | 93.68 % |

"Solo medidas comprobables" deja afuera las 21 medidas cuyo piso de ruido en la referencia pasa del 2 %.

## Las 5 peores medidas de cada una

- **codex_v3**: quijada: altura donde la mandíbula entra al cuello (75.2 %; ref 0.218, modelo 0.156); profundidad: ojo: cuánto queda detrás del puente (81.2 %; ref -0.129, modelo -0.082); profundidad: ojo: cuánto queda detrás de la glabela (82.8 %; ref -0.151, modelo -0.108); ojos: altura de la ceja sobre la línea de los ojos (86.1 %; ref 0.163, modelo 0.198); quijada: altura del ángulo de la mandíbula sobre el mentón (87.1 %; ref 0.402, modelo 0.350)
- **ajustada_v3**: mejillas: pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) (79.5 %; ref 0.057, modelo 0.006); quijada: altura donde la mandíbula entra al cuello (82.4 %; ref 0.218, modelo 0.174); profundidad: ojo: cuánto queda detrás de la glabela (83.6 %; ref -0.151, modelo -0.110); profundidad: ojo: cuánto queda detrás del puente (85.9 %; ref -0.129, modelo -0.094); profundidad: ojo: cuánto queda hundido bajo la ceja en 3/4 (89.7 %; ref 0.046, modelo 0.072)
- **ajustada_v4**: mejillas: pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) (79.1 %; ref 0.057, modelo 0.005); quijada: altura donde la mandíbula entra al cuello (82.4 %; ref 0.218, modelo 0.174); profundidad: ojo: cuánto queda detrás de la glabela (89.2 %; ref -0.151, modelo -0.124); profundidad: ojo: cuánto queda hundido bajo la ceja en 3/4 (89.6 %; ref 0.046, modelo 0.072); ojos: inclinación: cuánto sube la comisura externa (90.4 %; ref 7.405, modelo -1.255)
- **ajustada_v2**: mejillas: pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) (79.8 %; ref 0.057, modelo 0.006); quijada: altura donde la mandíbula entra al cuello (82.4 %; ref 0.218, modelo 0.174); boca: labio de arriba: de su punto más salido a la unión de los labios (82.4 %; ref 0.074, modelo 0.118); profundidad: ojo: cuánto queda detrás de la glabela (83.6 %; ref -0.151, modelo -0.110); profundidad: ojo: cuánto queda detrás del puente (85.9 %; ref -0.129, modelo -0.094)
- **ajustada_v1**: mejillas: pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) (79.1 %; ref 0.057, modelo 0.005); quijada: altura donde la mandíbula entra al cuello (82.4 %; ref 0.218, modelo 0.174); profundidad: ojo: cuánto queda detrás de la glabela (83.6 %; ref -0.151, modelo -0.110); profundidad: ojo: cuánto queda detrás del puente (85.9 %; ref -0.129, modelo -0.094); ojos: ancho del ojo izquierdo (de la imagen) (87.0 %; ref 0.303, modelo 0.263)
- **codex_v1**: quijada: ancho del mentón (0,04 E sobre su borde de abajo) (55.8 %; ref 0.340, modelo 0.490); mejillas: pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) (74.2 %; ref 0.057, modelo -0.007); quijada: altura del ángulo de la mandíbula sobre el mentón (82.6 %; ref 0.402, modelo 0.332); quijada: altura donde la mandíbula entra al cuello (84.0 %; ref 0.218, modelo 0.178); profundidad: ojo: cuánto queda hundido bajo la ceja en 3/4 (88.3 %; ref 0.046, modelo 0.075)
- **hunyuan_b**: quijada: altura donde la mandíbula entra al cuello (79.2 %; ref 0.218, modelo 0.270); mejillas: pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) (80.7 %; ref 0.057, modelo 0.009); ojos: ancho del ojo izquierdo (de la imagen) (85.3 %; ref 0.303, modelo 0.258); profundidad: ojo: cuánto queda detrás de la glabela (86.3 %; ref -0.151, modelo -0.117); curvas: espalda: ancho fila por fila (87.2 %; ref 0.000, modelo 0.064)
- **codex_v2**: boca: labio de arriba: de su punto más salido a la unión de los labios (50.4 %; ref 0.074, modelo 0.198); boca: de la nariz a la boca (subnasal a la unión de los labios) (52.8 %; ref 0.182, modelo 0.300); boca: de la boca al mentón (67.5 %; ref 0.382, modelo 0.258); quijada: altura del ángulo de la mandíbula sobre el mentón (72.1 %; ref 0.402, modelo 0.514); boca: labio de abajo: de la unión de los labios a su punto más salido (76.0 %; ref 0.060, modelo 0.000)
- **juego**: quijada: altura donde la mandíbula entra al cuello (64.8 %; ref 0.218, modelo 0.306); ojos: ancho del ojo izquierdo (de la imagen) (73.2 %; ref 0.303, modelo 0.222); ojos: ancho del ojo derecho (de la imagen) (76.2 %; ref 0.294, modelo 0.224); quijada: ancho del mentón (0,04 E sobre su borde de abajo) (78.1 %; ref 0.340, modelo 0.414); profundidad: ojo: cuánto queda detrás del puente (79.7 %; ref -0.129, modelo -0.180)
- **hunyuan_a**: nariz: ángulo nasofrontal (glabela-nasion-punta) (73.9 %; ref 138.553, modelo 162.045); boca: de la nariz a la boca (subnasal a la unión de los labios) (75.2 %; ref 0.182, modelo 0.120); nariz: largo en el perfil (nasion a subnasal) (75.4 %; ref 0.496, modelo 0.618); ojos: ancho del ojo derecho (de la imagen) (75.8 %; ref 0.294, modelo 0.223); ojos: ancho del ojo izquierdo (de la imagen) (76.9 %; ref 0.303, modelo 0.233)

## Piso de ruido de la referencia

Cuánto cambia el puntaje de una medida si se la toma de otra vista de la misma hoja (el otro perfil, el otro 3/4, la espalda) o de la segunda lectura de los puntos. Si pasa del 2 %, un 98 % no se puede comprobar con esa medida.

| Grupo | Medida | Valor | Ruido | Contra |
|---|---|---|---|---|
| curvas | perfil: cráneo y nuca por atrás | 0.000 | **14.2 %** | otra vista |
| craneo | nuca: cuánto entra el cuello por atrás | 0.401 | **13.1 %** | otro perfil |
| profundidad | glabela: cuánto sale sobre el puente | 0.022 | **8.4 %** | otro perfil |
| nariz | ángulo nasofrontal (glabela-nasion-punta) | 138.553 | **7.8 %** | otro perfil |
| nariz | proyección de la punta desde el puente | 0.233 | **7.7 %** | otro perfil |
| curvas | espalda: ancho fila por fila | 0.000 | **6.9 %** | frente contra espalda |
| nariz | largo en el perfil (nasion a subnasal) | 0.496 | **6.9 %** | otro perfil |
| quijada | mentón: proyección desde el puente | 0.032 | **5.0 %** | otro perfil |
| profundidad | garganta: cuánto entra bajo el mentón | -0.621 | **4.3 %** | otro perfil |
| nariz | punta por delante del subnasal | 0.145 | **4.1 %** | otro perfil |
| curvas | 3/4: contorno lejano | 0.000 | **3.7 %** | otra vista |
| curvas | contorno de frente (medio ancho fila por fila) | 0.000 | **3.5 %** | frente contra espalda |
| profundidad | largo de la cabeza (glabela a lo más atrás) | 1.854 | **3.3 %** | otro perfil |
| ojos | altura de la ceja sobre la línea de los ojos | 0.163 | **3.1 %** | segunda lectura |
| curvas | perfil: borde de adelante, de la frente al mentón | 0.000 | **2.8 %** | otra vista |
| mejillas | mejilla: hundimiento en 3/4 (bajo la cuerda pómulo-mandíbula) | -0.001 | **2.6 %** | otro 3/4 |
| boca | de la nariz a la boca (subnasal a la unión de los labios) | 0.182 | **2.4 %** | otro perfil |
| quijada | mentón: alto (del surco al borde de abajo) | 0.220 | **2.4 %** | otro perfil |
| profundidad | ojo: cuánto queda detrás del puente | -0.129 | **2.4 %** | segunda lectura |
| profundidad | ojo: cuánto queda detrás de la glabela | -0.151 | **2.4 %** | segunda lectura |
| profundidad | ojo: cuánto queda hundido bajo la ceja en 3/4 | 0.046 | **2.0 %** | otro 3/4 |
| ojos | ancho del ojo derecho (de la imagen) | 0.294 | 1.9 % | segunda lectura |
| boca | alto del labio de abajo | 0.105 | 1.7 % | segunda lectura |
| ojos | apertura del ojo derecho (de la imagen) | 0.081 | 1.7 % | segunda lectura |
| nariz | ángulo nasolabial (punta-subnasal-labio) | 115.724 | 1.7 % | otro perfil |
| boca | labio de abajo: de la unión de los labios a su punto más salido | 0.060 | 1.6 % | otro perfil |
| boca | alto del labio de arriba | 0.077 | 1.6 % | segunda lectura |
| boca | surco bajo el labio: hundimiento | -0.043 | 1.5 % | otro perfil |
| nariz | ancho del puente entre los lagrimales | 0.148 | 1.5 % | segunda lectura |
| craneo | frente: inclinación hacia atrás | 20.081 | 1.3 % | otro perfil |
| craneo | cuello: ancho mínimo | 0.894 | 1.3 % | frente contra espalda |
| craneo | espalda: nuca en su parte más fina | 0.906 | 1.3 % | frente contra espalda |
| quijada | ángulo de la mandíbula en el perfil (lóbulo-ángulo-cuerpo) | 142.904 | 1.2 % | segunda lectura |
| mejillas | pómulo: cuánto sale del contorno en 3/4 (sobre la cuerda ceja-mandíbula) | 0.057 | 1.2 % | otro 3/4 |
| craneo | ancho medio del cráneo (0,16 a 0,6 E bajo la coronilla) | 1.186 | 1.1 % | frente contra espalda |
| craneo | espalda: ancho del cráneo | 1.200 | 1.1 % | frente contra espalda |
| ojos | distancia entre lagrimales | 0.320 | 1.1 % | segunda lectura |
| boca | de la boca al mentón | 0.382 | 1.1 % | otro perfil |
| profundidad | oreja: borde de atrás respecto del puente | -1.194 | 1.0 % | segunda lectura |
| boca | labio de abajo: proyección sobre la línea subnasal-mentón | 0.024 | 1.0 % | otro perfil |
| craneo | ancho con orejas | 1.545 | 0.9 % | frente contra espalda |
| craneo | espalda: ancho con orejas | 1.530 | 0.9 % | frente contra espalda |
| nariz | ancho de las alas | 0.310 | 0.9 % | segunda lectura |
| mejillas | ancho de la cara en el pómulo (delante de las orejas) | 1.230 | 0.9 % | segunda lectura |
| ojos | ancho del ojo izquierdo (de la imagen) | 0.303 | 0.8 % | segunda lectura |
| mejillas | pómulo: altura en 3/4 (sobre el mentón) | 0.808 | 0.7 % | otro 3/4 |
| nariz | largo de frente (de la línea de los ojos a la base) | 0.426 | 0.7 % | segunda lectura |
| boca | ancho | 0.460 | 0.6 % | segunda lectura |
| craneo | nuca: altura de lo más atrás del cráneo (bajo la coronilla) | 0.824 | 0.5 % | otro perfil |
| ojos | distancia entre comisuras externas | 0.911 | 0.4 % | segunda lectura |
| ojos | inclinación: cuánto sube la comisura externa | 7.405 | 0.4 % | segunda lectura |
| ojos | altura de la línea de los ojos sobre el mentón | 1.006 | 0.2 % | segunda lectura |
| quijada | ancho del mentón (0,04 E sobre su borde de abajo) | 0.340 | 0.2 % | segunda lectura |
| craneo | coronilla: alto sobre la punta de la nariz | 1.316 | 0.1 % | otro perfil |
| profundidad | cuello: fondo en su parte más fina | 0.890 | 0.1 % | otro perfil |
| boca | labio de arriba: proyección sobre la línea subnasal-mentón | 0.042 | 0.1 % | otro perfil |
| curvas | línea de la mandíbula de frente | 0.000 | 0.1 % | segunda lectura |
| ojos | apertura del ojo izquierdo (de la imagen) | 0.081 | 0.1 % | segunda lectura |
| boca | labio de arriba: de su punto más salido a la unión de los labios | 0.074 | 0.0 % | otro perfil |

Medidas con ruido conocido: 59; mediana 1.3 %; pasan del 2 %: 21. Sin segunda vista para comparar (9): ancho en la sien (0,8 E bajo la coronilla); ancho máximo sobre las orejas; oreja: borde de arriba sobre el mentón; oreja: alto; ancho de las mejillas bajo las orejas; ancho en el ángulo de la mandíbula; altura del ángulo de la mandíbula sobre el mentón; altura donde la mandíbula entra al cuello; ancho de la mandíbula sobre el mentón.

