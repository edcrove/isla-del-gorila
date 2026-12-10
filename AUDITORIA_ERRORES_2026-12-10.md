# Auditoría de errores — 10 de diciembre de 2026

Pedido de Ed: "en la última versión de juego instalado encontré un montón de errores, vamos a tener que hacer ajustes, buscá de analizar todo el juego encontrando errores".

Se revisó el código actual (rama `claude/gallant-turing-tgx43m`, commit `7bf0e69`). Para cada error se dice si ya estaba en la versión instalada, la 1.5 (commit `f05677e`). **No se arregló nada**: cada arreglo espera el OK de Ed.

## Estado de los arreglos

Ed aprobó arreglar los 41 y 11 más suyos (letras A a K). Se hace de a un tema: arreglo, suite y prueba en movimiento (cuadros desde la cámara del juego) antes del siguiente. Con el OK de Ed ("Sí, por tema"), cada tema tiene su commit, después de pasar la suite y la prueba en movimiento. Las pruebas en movimiento están en `arte-concepto/capturas/arreglos-2026-12-10/`.

| Tema | Filas | Estado | Prueba | Commit |
|---|---|---|---|---|
| T01 El jefe no se despierta con el jugador muerto | 1 | Arreglado: 0 despertares después de morir | `T01-hoja.jpg` | `63d01fd` |
| T02 "Jugar" pregunta antes de borrar la partida guardada | 2 | Arreglado: pregunta, "Volver" la deja, "Empezar una nueva" la borra | `T02-hoja.jpg` | `c588428` |
| T03 Lo que tiró el jefe no lastima después de que muere | 3 | Arreglado: la roca cae encima con 1 corazón y el jugador sigue vivo | `T03-hoja.jpg` | `0bf675c` |
| T04 El mástil de la meta se hunde al despertar al jefe | 8 | Arreglado: baja 5,5 m en 0,8 s y vuelve a salir si el jefe se duerme | `T04-hoja.jpg` | `1d502f2` |
| T05 El cofre de la isla no encaja al jugador | 9 | Arreglado: si el jugador está parado donde va, aparece del otro lado del claro | `T05-hoja.jpg` | `dfbd699` |
| T06 Las paredes invisibles solo frenan al jugador | 7, C | Arreglado: el caracal de afuera llega y muerde (3 mordidas), la mira lo toma | `T06-hoja.jpg` | `cf59122` |
| T07 Los vehículos de salida siguen el agua y el piso | 5, 18, J, K | Arreglado: el barco del Amazonas sale de un muelle por un río ancho; la lancha del volcán sale por una caleta al mar; trineo y 4x4 siguen el piso hasta el final del terreno y se inclinan con él; los barcos levantan agua, no polvo | `T07-*.jpg`, `T07-amazonas.mp4` | `f73402b` |
| T08 Lago grande, muelle largo e hidroavión a la vista | 6, H | Arreglado como en `arte-concepto/nivel-5/mapa.png`: el hidroavión espera en la punta de un muelle largo, carretea 35 m y despega sobre el lago | `T08-hoja.jpg`, `T08-hidroavion.mp4` | `2e64fe5` |
| T09 El trineo sin ruido de motor: los perros aúllan y ladran | A | Arreglado con sonidos sacados del aullido de lobo que ya estaba (dominio público). Un ladrido de perro de verdad necesita bajar un sonido CC0: **espera el OK de Ed** | `T09-hoja.jpg` | `cb03344` |
| T10 El puente del arroyo es sólido | 34, B | Arreglado: puente de tablas con rampas y barandas, como en el mapa; se cruza por arriba (pies a 0,52 m, el agua a -0,55) | `T10-hoja.jpg` | `257cd82` |
| T11 El agua del Amazonas se ve | 10 | Arreglado: agua barrosa con el cielo reflejado, distinta del suelo y de la noche | `T11-antes-despues.jpg` | `6954825` |
| T12 Las "pirámides" de la sabana | I | Eran los termiteros: conos lisos y naranjas. Ahora son montículos de barro grumosos, redondeados y de tierra apagada | `T12-antes-despues.jpg` | `1fb2f07` |
| T13 Ataques de los jefes como el animal de verdad | D, 4, 20, 23 | Arreglado (sin tocar el Komodo): rinoceronte embiste, resopla y cornea; oso, dos zarpazos y se tira encima parado; morsa, se arrastra, colmillazo y cae partiendo el hielo; jaguar, zarpazo, zigzag y salto de verdad que se esquiva. Ninguno tira piedras ni troncos. La estocada pega 5 de 5 en Difícil; desde afuera de la zona no se le saca vida | `T13-*.jpg`, `T13-medidas.txt` | `f66f8de` |
| T14 Los animales caen con su peso | E | Arreglado: se les doblan las patas, caen de costado acelerando, golpe con polvo y ruido sordo (la cámara tiembla con los grandes) y un rebote chico; después se hunden despacio en vez de aplastarse | `T14-*.jpg` | `95c89bc` |
| T15 Correr de verdad | F | Arreglado: las piernas van al ritmo de lo que avanza, corre a 9 m/s (antes 8) y 5,5 s (antes 4), y la cámara abre 9° corriendo. De costado se ve la carrera con zancadas largas | `T15-trotar-y-correr.jpg` | `9664dd2` |
| T16 El agua frena y deja ondas | G | Arreglado en los 8 niveles: metido en el agua camina a 3 m/s y corre a 6; caminando deja ondas, corriendo salpica | `T16-vadear.jpg` | `ae6f7be` |
| T17 Sin "slot >= slot_max" en el yeti | 11 | Arreglado: los trozos de la roca usan una copia de la altura del piso. En la suite pasó de 27 líneas a 0 | suite | `c2c1761` |
| T18 Volver al punto de control | 12, 13, 14, 16, 17 | Arreglado: aviso propio ("Volviste a la entrada…"), la cámara arranca detrás del jugador (0 m de vuelo), en la montaña mira a la cima, en la isla arranca afuera del claro con el gorila dormido; el corazón del arranque de la isla va sobre el sendero y en la sabana no se juntan dos pilas ni dos corazones | `T18-medidas.txt` | `910bccd` |
| T19 Las rocas quedan en el piso | 19 | Arreglado: escala 1 después de caer (antes 0) | — | `6e53f74` |
| T20 Esqueletos de Tripo por especie | 21 | Arreglado: la caché guarda 2 o 3 mallas por nivel (antes una por animal) | — | `da3476c` |
| T21 La pantera vuelve a su lugar | 22 | Arreglado | — | `3e32e48` |
| T22 Rugidos en Difícil y ajustes en memoria | 24, 27 | Arreglado: la espera del rugido baja 1 s por segundo también en Difícil; los ajustes se leen una vez | — | `f26fd77` |
| T23 Restaurar Juego y texto de la dificultad | 25, 26 | Arreglado | `T23-ajustes.jpg` | `f4c6e4a` |
| T24 HUD | 28, 29, 30, 31 | Arreglado: punto grande para todos los jefes, "+N" y velo seguidos bien, el clic que atrapa el mouse no dispara | `T24-radar.jpg`, `T24-medidas.txt` | `c8f49d1` |
| T25 Objetos fuera del agua y monos en su rama | 32, 33, 36 | Arreglado: 0 objetos bajo el agua; los monos de más de Difícil quedan en la rama (4,5 m) | `T25-medidas.txt` | `9f6dbfe` |
| T26 Muerto en el hielo fino | 35 | Arreglado: el cuerpo no se mueve | — | `fbb9b77` |
| T27 Textos | 37 (la tilde), 39 | Arreglado "Correte" y el subtítulo del menú. **Decide Ed**: "No te quedes quieto" / "No pises la lava" (de tú) o "No te quedés" / "No pisés" | `T27-menu.jpg` | `0e6c425` |
| T28 Palmeras del oasis | 40 | Arreglado: el filtro saca las que caían en el sendero | `T28-oasis.jpg` | `cf2ff62` |
| T29 Ayuda de la pausa | 41 | Arreglado: dice cómo trepar, los botones del control y el aviso ya no tapa la ayuda | `T29-pausa.jpg` | `898f12b` |
| T30 Campamentos | 38 | Arreglado: carpa de lona de dos aguas con palos y vientos, bidones de chapa con aros, techos de paja | `T30-campamentos.jpg` | `d345efa` |
| T31 Amazonas: nutrias del lago de a dos y más balas | (por T06) | Con las paredes nuevas las 6 nutrias del lago empezaron a morder y el bot perdía ahí sin balas. Ahora son dos familias de dos y hay dos pilas más antes del lago. **Balance: que lo mire Ed** | bot | `3455998` |
| T32 El salto del jaguar, menos seguido | (por T13) | Con el salto de verdad el bot perdía con el jaguar: ahora salta 3 de cada 10 veces (antes 5) y solo desde más de 3,5 m | bot | `b065c79` |
| T33 Balas de la arena del Amazonas más seguido | (por T13) | Cada 2,4 s (antes 2,8): el bot llegaba sin balas y perdía a 26 de vida | bot | `789065b` |
| T34 Correcciones de la revisión de código | (por T09, T16, T13, T14, T07) | Una revisión aparte del cambio entero encontró: el trineo no arrancaba (lo rompió T09: el nivel pasaba al siguiente sin la salida), la zanja de lava contaba como agua, un lobo muerto en el salto quedaba flotando, el salto del jaguar atravesaba rocas y la caleta bajaba el borde del cráter del Komodo. Los cinco, arreglados y probados en movimiento | `T34-trineo-sale.jpg` | `16814b3` |
| T35 El jefe no se queda esperando atrás de un tronco | (por T13 y T32) | En la última corrida del bot el jaguar quedó 1300 s parado a 3,45 m: muy cerca para saltar o cargar y sin llegar a la estocada. Ahora, cerca o después de tres intentos de acercarse, ataca igual | bot | `fbf640a` |
| — | 15 | **Decide Ed**: qué hace "Reiniciar" después del punto de control (propuesta: el principio del nivel; "Jugar de nuevo", el jefe) | — | — |
| — | 4 (Komodo) | Fuera de este trabajo: el Komodo lo reemplaza un dragón en otra sesión | — | — |

## Auditoría después de los arreglos

| Qué | Resultado |
|---|---|
| Suite (estado final, T01 a T35) | `=== TODO OK ===`, 462 comprobaciones, 0 `SCRIPT ERROR`, 0 `slot >= slot_max` (antes 27) |
| Bot, los 8 niveles seguidos | Ganó los 8 a los 1772 s de juego, con 2 corazones, 0 `SCRIPT ERROR` |
| Revisión de código aparte (todo el cambio) | 5 errores, los 5 arreglados en T34 |
| Recorrido con cámara de los 8 niveles | Sin errores nuevos a la vista |

Errores nuevos que aparecieron y se arreglaron en el día:

| Qué pasaba | Por qué | Arreglo |
|---|---|---|
| El trineo no salía: el Ártico pasaba al volcán sin la salida | T09 (sonido de los perros) dejó la salida sin movimiento | T34 |
| La zanja de lava contaba como agua (frenaba y hacía ondas sobre la lava) | T16 | T34 |
| Un lobo que moría saltando quedaba flotando a 30 cm | T14 | T34 |
| El salto del jaguar atravesaba rocas | T13 | T34 |
| La caleta nueva bajaba el borde del cráter (la arena del Komodo) | T07 | T34 |
| El bot perdía en el Amazonas: las nutrias del lago empezaron a atacar y el jaguar salta de verdad | T06 y T13 | T31 a T33 (balance: que lo mire Ed) |
| El jaguar podía quedarse quieto para siempre frente al jugador atrás de un tronco | T13 y T32 | T35 |

Queda abierto (no son errores de hoy):

- El arroyo del bosque es bajito donde se vadea: el personaje se ve caminando casi sobre el agua.
- La estocada del Komodo ahora revolea a los 0,44 s del aviso (antes 0,55): sale del arreglo de la fila 4. El Komodo lo reemplaza el dragón de otra sesión.

## Resumen

| Qué | Resultado |
|---|---|
| Errores encontrados | 41: 0 de severidad 1, 10 de severidad 2, 31 de severidad 3 |
| ¿Algo traba el avance o cierra el juego? | No. El bot gana los 8 niveles y no hay `SCRIPT ERROR` |
| ¿Ya estaban en la 1.5? | 31 sí (3 de ellos empeoraron con los cambios de hoy); 10 son nuevos, de los 5 commits de hoy |
| Horas para arreglar todo | Unas 26 h: 10 h los de severidad 2 y 16 h los de severidad 3 |
| Suite (`pruebas/prueba_juego.tscn`) | `=== TODO OK ===`, 459 comprobaciones, 0 `SCRIPT ERROR`, 25 líneas `ERROR:` (fila 11) |
| Bot, los 8 niveles seguidos | Ganó a los 1712 s de juego, 0 `SCRIPT ERROR`, 7 líneas `ERROR:` (fila 11) |
| Capturas | Los 8 niveles y los menús, con la cámara del juego. Las que muestran un error están en `arte-concepto/capturas/errores-2026-12-10/` |

Severidad: **1** traba el avance o cierra el juego; **2** error que se ve claro; **3** menor.

Columna "¿En 1.5?": **Sí** = ya estaba en la versión instalada; **No** = entró con los commits de hoy; **Sí, peor** = estaba y los cambios de hoy lo agrandaron.

## Los 5 primeros

1. **El jefe ruge sin parar cuando el jugador muere en la arena** (niveles 3 a 8). Suena también sobre el cartel de derrota.
2. **Una partida nueva borra la partida guardada** apenas se llega al gorila. Si Nico tenía guardado el volcán y otro chico empieza de cero, "Continuar" vuelve a la isla.
3. **Ganar y morir igual**: lo que el jefe ya tiró (roca, tronco, chorro) sigue pegando después de que muere. Con 1 corazón se pierde habiendo ganado.
4. **El final del juego se ve mal**: el barco del Amazonas se hunde 1,25 m de golpe y sale andando por tierra; la lancha del volcán trepa la ladera.
5. **Animales del otro lado de las paredes invisibles** (desierto, bosque, volcán, Amazonas): no muerden y la mira no los toma; solo se los mata con el machete.

## Severidad 2: errores que se ven

| # | Nivel | Qué pasa | Cómo reproducir | Evidencia | Causa probable | Arreglo propuesto | Horas | ¿En 1.5? |
|---|---|---|---|---|---|---|---|---|
| 1 | 3 a 8 | Si el jugador muere dentro de la arena, el jefe se despierta y se duerme en cada cuadro: el rugido se repite, llena los 12 canales de sonido y tapa el de derrota; la barra y el aviso parpadean | Morir peleando con el elefante o con cualquier jefe de los niveles 4 a 8 | Código, confirmado por dos revisiones independientes | `nivel_abierto.gd:180` y `sabana.gd:231` lo despiertan sin mirar si el jugador vive; `jefe.gd:242` y `elefante.gd:205` lo duermen porque el jugador está muerto | Despertarlo solo si `_jugador.vivo` | 0,5 | Sí |
| 2 | 1, guardado | Una partida nueva pisa sin aviso la guardada de un nivel más avanzado en cuanto llega al gorila (en 1.5 pasaba recién al llegar a la montaña). Después, "Continuar" va a la isla | Tener guardado el volcán, tocar "Jugar" y llegar al gorila | Código | `isla.gd:178` llama a `Partida.punto_de_control("isla", …)` y `partida.gd:123` (`_guardar`) usa un solo archivo | No pisar una partida más avanzada, o preguntar antes de empezar una nueva si hay una guardada | 1,5 | No |
| 3 | 3 a 8 | Lo que el jefe ya tiró (tronco, roca, hielo, chorro) sigue lastimando después de que muere. Con 1 corazón se muere habiendo ganado y se vuelve al punto de control con el jefe vivo | Matar al jefe con una roca en el aire y 1 corazón | Código | `jefe.gd:594-603` y `elefante.gd:526-534` no borran los proyectiles al morir; el yeti sí (`yeti.gd:519`) | Ponerlos en un grupo y borrarlos al morir el jefe, como hace el yeti | 0,5 | Sí |
| 4 | 7 y 8 | La estocada del jaguar no pega nunca en Difícil y en Media pega solo 0,05 s; la del Komodo, 0,09 s en Difícil. El jefe amaga y no hace nada | Difícil, nivel 8, quedarse a menos de 3,4 m del jaguar | Código | `dificultad.gd:47` deja el aviso en 0,6 × 0,8 = 0,48 s, menos que `REVOLEA_ESTOCADA` = 0,55 s (`modelo_jefe.gd:25`), y `jefe.gd:276-278` solo pega después del revoleo | Que el revoleo dure una parte del aviso, no un tiempo fijo | 1 | Sí, peor (en Difícil es nuevo) |
| 5 | 7 y 8 | Al irse, el barco del río y la lancha siguen la altura del suelo: el barco baja 1,25 m de golpe, queda hundido con los cofres y sale por tierra; la lancha trepa unos 30 m por la ladera del cono. Es el cierre del juego | Ganar el volcán o el Amazonas y subirse | Código | `nivel_abierto.gd:229` pasa `altura` a todos los vehículos y `vehiculo_salida.gd:254-258` (`_avanzar`) la usa también en los barcos | Pasar la altura solo al trineo; los barcos mantienen la suya y salen hacia agua abierta | 2 | Sí |
| 6 | 5 | El hidroavión carretea derecho, sale del lago y atraviesa la colina de la orilla; recién sube a los 70 m | Ganar el bosque y subirse | Código | `vehiculo_salida.gd:247-251` (`_despegar` empieza a subir a los 70 m) con el lago de `bosque.gd:84` | Que suba desde los 30 m, o que carretee hacia el centro del lago | 1 | Sí |
| 7 | 4, 5, 7, 8 | Varios animales nacen del otro lado de las paredes invisibles del camino: 3 caracales, 3 alces y parte de 3 piaras de jabalíes, las 8 pirañas y las 6 nutrias del lago, 2 cobras. Quedan contra la pared: no muerden, la mira no los toma y solo se los mata con el machete | Desierto, tramo 1: el caracal de la derecha | Código y un cálculo de posiciones | La pared `Limites` está en `CAPA_MUNDO` (`nivel_abierto.gd:442-467`) y los metros al costado de `desierto.gd:81`, `bosque.gd:72-73`, `volcan.gd:75` y `amazonas.gd:70,73` pasan el medio ancho del paso | Poner cada animal dentro del paso, o dejar que los animales atraviesen esa pared | 1,5 | Sí |
| 8 | 4 a 8 | En la pelea con el jefe, el mástil de la bandera de la meta (5 m) queda entre la cámara y el jugador y lo tapa entero, justo en la línea por donde se entra y por donde carga el jefe | Entrar a la arena por el sendero y pelear cerca de la entrada | `arte-concepto/capturas/errores-2026-12-10/mastil-tapa-al-jugador.jpg` (los 5 niveles) | `nivel_abierto.gd:476-483` (`_crear_meta`) pone el mástil entre la entrada y el centro de la arena; `camara_seguimiento.gd:195` solo aclara los árboles marcados como `arbol`, que hay solo en la isla | Sacar o esconder el mástil al despertar al jefe, o marcarlo para que la cámara lo aclare | 0,5 | Sí |
| 9 | 1 | El cofre aparece siempre en el mismo lugar y es sólido: si el jugador está parado ahí cuando muere el gorila, queda encajado adentro | Matar al gorila parado unos 5 m al norte del centro del claro | Código | `isla.gd:219` pone el cofre fijo; montaña (`montana.gd:1554`) y sabana (`sabana.gd:1285`) ya lo corren si el jugador está encima | Usar en la isla el mismo `_lugar_del_cofre` | 0,5 | Sí |
| 10 | 8 | El agua del Amazonas es casi negra: de noche no se distingue del vacío y no se ve dónde está el agua honda con pirañas | Recorrer el Amazonas | `arte-concepto/capturas/errores-2026-12-10/amazonas-agua-negra.jpg` | `amazonas.gd:202-206`: color hondo (0,06; 0,05; 0,03), orilla (0,1; 0,09; 0,06) y destello apagado | Aclarar el agua, darle reflejo del cielo de tormenta y una orilla con espuma; probarlo en capturas | 1 | Sí |

## Severidad 3: menores

| # | Nivel | Qué pasa | Cómo reproducir | Evidencia | Causa probable | Arreglo propuesto | Horas | ¿En 1.5? |
|---|---|---|---|---|---|---|---|---|
| 11 | 2 | En la pelea con el yeti, Godot escribe `ERROR: Condition "slot >= slot_max" is true` (25 veces en la suite, 7 en el bot). No se ve en el juego, pero ensucia el registro | Que el yeti tire rocas | Suite: después de "si se corre de costado, la roca no le pega" (8) y "tira por turno…" (17). Bot: a los 291 s | Probable: `proyectil_yeti.gd:336-340`, la función que mueve los trozos usa `piso` de la roca, que ya se borró (`queue_free` en `:165`) | Guardar `piso` en una variable local antes de crear la función | 0,5 | Sí |
| 12 | 2 a 8 | Al volver al punto de control sale el aviso de llegada ("Llegaste al desierto. Cruzá las dunas…") con el jugador ya en la entrada del jefe. En la montaña, además, mira al norte con el yeti a un costado | Morir con el jefe y tocar "Jugar de nuevo" | Código | `nivel_abierto.gd:169`, `sabana.gd:219`, `montana.gd:261`; `montana.gd:253` no gira al jugador | Otro aviso si arranca en el jefe, y girarlo hacia la cima | 0,5 | No |
| 13 | 1 a 8 | Al cargar, la cámara cruza volando hasta el jugador: unos 270 m desde el punto de control en los niveles 4 a 8, 300 m en montaña y sabana, 124 m al empezar la montaña | Reintentar desde el punto de control | Código | `camara_seguimiento.gd:70-74` se ubica antes de que el nivel mueva al jugador (`nivel_abierto.gd:158-161`, `isla.gd:142`, `montana.gd:253`, `sabana.gd:210`) | Una función que ponga la cámara en su lugar de golpe, llamada al final del `_ready` de cada nivel | 0,5 | Sí, peor |
| 14 | 1 | Al volver al punto de control el jugador aparece ya dentro del claro (a 16 m del centro, el radio es 17) y 8 m al costado del sendero: el gorila despierta en el primer cuadro | Morir con el gorila y tocar "Jugar de nuevo" | Código | `isla.gd:141` usa x = 0; el sendero termina en x ≈ 8,2 | z = centro + radio + 1,5 y x sobre el sendero | 0,25 | No |
| 15 | 1 a 8 | Después del punto de control, "Reiniciar", "Jugar de nuevo" y "Continuar" siempre vuelven al jefe con lo que se traía al entrar. Quien llegó con 1 corazón y 0 balas no puede repetir el nivel desde el principio | Entrar a la arena con 1 corazón y morir | Código | `partida.gd:123`: un solo guardado | **Decide Ed.** Propuesta: "Reiniciar" de la pausa vuelve al principio del nivel y "Jugar de nuevo" al jefe | 1 | No |
| 16 | 1 | El corazón del arranque queda unos 3 m afuera del sendero, entre las plantas | Empezar la isla | Código | `isla.gd:136` pasa `Vector3.FORWARD`, pero el sendero arranca torcido unos 28° | Pasar la dirección del primer tramo del sendero | 0,25 | No |
| 17 | 3 | Al arrancar la sabana hay dos montones de balas a 1,6 m uno del otro y, según el ajuste, dos corazones juntos | Empezar la sabana | Código | `sabana.gd:206` deja lo del arranque al lado de la pila y el corazón de la pista (`sabana.gd:114` y `:119`) | Sacar o correr la pila y el corazón de la pista | 0,25 | No |
| 18 | 3 y 6 | Al irse, el 4x4 de la sabana y el trineo del Ártico recorren los últimos metros más allá del borde del terreno, sobre el vacío | Ganar la sabana o el Ártico | Código | Los 70 m de `land_rover.gd:413` y de `vehiculo_salida.gd:254` pasan el borde (`sabana.gd:68`, `artico.gd:50`) | Estirar el terreno o acortar la salida | 1 | Sí |
| 19 | 4 a 8 | Las rocas del rinoceronte, el tronco del oso, el hielo y el fruto del mono desaparecen al caer en vez de quedar en el piso | Ver caer una roca del rinoceronte | Código | `proyectil_elefante.gd:428`: con `rodar_hacia` en cero (`jefe.gd:547`, `animal.gd:693`) queda con escala 0 de ancho y largo | Si no rueda, mantener la orientación que traía | 0,5 | Sí |
| 20 | 3 a 8 | Truco: desde 9 a 10 m fuera de la arena se le puede tirar al jefe dormido; cada tiro lo despierta y se vuelve a dormir en el mismo cuadro, así que nunca ataca | Disparar desde más de radio + 9 m | Código | `jefe.gd:242` y `elefante.gd:205` lo duermen a 9 m del borde; `jefe.gd:218` lo despierta al recibir daño. El gorila usa 30 m (`gorila.gd:28-30`) | Dormirlo más lejos que el alcance de la escopeta (22 m) | 1 | Sí |
| 21 | 4 a 8 | El arreglo de los esqueletos de Tripo, pensado para hacerse una vez por especie, se rehace en cada animal y guarda una malla por animal y por reintento: la carga tarda más (peor en Difícil) y la memoria crece | Recargar el volcán o el Amazonas varias veces | Código | `modelo_sabana.gd:481` y `:635` guardan en caché por la ruta del nodo, que es distinta en cada animal | Guardar por especie y nombre de la malla | 1 | No |
| 22 | 1 | Si a la pantera la empujan mientras se prepara para morder, queda 12 cm hundida y 20 cm corrida hasta su próximo ataque | Pegarle cuando tiene los ojos rojos | Código | `modelo_animal.gd:293-296` la baja; `preparar(false)` (llamado desde `animal.gd:467` y `:546`) no la devuelve | Volverla a su lugar al cancelar | 0,5 | Sí |
| 23 | 8 | El salto del jaguar es solo de dibujo y en el lugar: el daño llega cuando recién despega, a 3,5 m | Quedarse a 3 o 4 m cuando se agazapa | Código | `jefe.gd:552-558` pega al terminar el aviso, cuando `modelo_jefe.gd:149-157` empieza el salto | Pegar a mitad del salto y mover el cuerpo hacia adelante | 2 | No |
| 24 | 1 y 2 | En Difícil también se acortan los rugidos del gorila y del yeti, que son pausas sin ataque: se frenan más seguido, al revés de lo buscado | Difícil, pegarle al gorila 3 tiros seguidos | Código | `gorila.gd:165` y `yeti.gd:211` | No acelerar esas dos esperas | 0,25 | No |
| 25 | Ajustes | "Restaurar valores por defecto" de la pestaña Juego también vuelve a cero el volumen de la música, el de los efectos y la sensibilidad de la cámara | Bajar la música y restaurar en Juego | Código | `pantalla_ajustes.gd:258` recorre todos los números | Recorrer solo los de Juego | 0,25 | Sí |
| 26 | Ajustes | La explicación de la dificultad no dice que cambia la vida y el ritmo de los jefes | Abrir Ajustes | Código | `pantalla_ajustes.gd:106` | Agregar una línea sobre los jefes | 0,1 | No |
| 27 | Todos | En cada cuadro de la pelea con un jefe se lee `ajustes.cfg` del disco (con el control, también al girar la cámara) | Pelear con cualquier jefe | Código | `dificultad.gd:27`, llamado desde `jefe.gd:248`, `elefante.gd:211`, `gorila.gd:161`, `yeti.gd:208` y `camara_seguimiento.gd:133` | Leer el ajuste una vez y actualizarlo al guardar | 0,5 | Sí, peor |
| 28 | HUD | En el radar, el yeti, el elefante y los jefes de 4 a 8 salen como punto chico; solo el gorila tiene el grande | Mirar el radar cerca de un jefe | Código | `hud.gd:684` | Incluir a los demás jefes | 0,1 | Sí |
| 29 | HUD | Si se matan dos animales casi a la vez, el segundo "+N" se borra antes de tiempo | Matar dos animales seguidos | Código | `hud.gd:231-235`: no corta la animación anterior | Cortar la animación anterior | 0,1 | Sí |
| 30 | 7 | Con dos escupidas seguidas de la cobra o dos nubes de ceniza, el velo se va antes de tiempo | Recibir dos escupidas seguidas | Código | `jugador.gd:375-378` | Cortar la animación anterior | 0,1 | Sí |
| 31 | Todos | El clic para volver a atrapar el mouse también dispara | Con el mouse suelto y sin pausa, hacer clic | Código (confianza media) | `hud.gd:145-153` | No disparar en el cuadro en que se atrapa el mouse | 0,25 | Sí |
| 32 | 5 | Una pila de balas cae dentro del arroyo, 45 cm bajo el agua, y no se ve | Llegar al arroyo | Código | `bosque.gd:84`, la pila `[4, 0.2]` | Moverla a la orilla | 0,25 | Sí |
| 33 | 8 | En la pelea con el jaguar, las balas y corazones que se reponen pueden caer en el borde norte del claro, bajo el agua del muelle | Pelear con el jaguar y mirar el borde norte | Código | `amazonas.gd:118-119`; `nivel_abierto.gd:684-692` no mira la altura | Descartar lugares más bajos que el agua | 0,5 | Sí |
| 34 | 5 | El puente de troncos del arroyo no es sólido: el jugador lo atraviesa caminando por el fondo | Cruzar el arroyo | Código | `bosque.gd:399-405` | Darle choque al puente | 0,5 | Sí |
| 35 | 6 | Con el jugador ya muerto y quieto sobre el hielo fino, a los 3,2 s suena el agua y el cuerpo salta al último lugar firme, con el cartel de derrota en pantalla | Morir quieto en el tramo del hielo fino | Código | `artico.gd:133-161` no mira si el jugador vive | No hacer nada si el jugador murió | 0,1 | Sí |
| 36 | 8 | En Difícil, los monos aulladores de más nacen en el piso con su lugar en la rama 4,6 m más arriba | Amazonas en Difícil | Código | `dificultad.gd:101-103`, `amazonas.gd:148-150` | Que la copia conserve la altura del original | 0,5 | Sí |
| 37 | 2, 3, 5, 6, 7, 8 | Textos: "Corréte" lleva una tilde de más (va "Correte", como "subite"). "No te quedes quieto" y "No pises la lava" van de tú; de vos serían "No te quedés" y "No pisés" | Despertar a un jefe; empezar el Ártico o el volcán | Código | `montana.gd:1525`, `sabana.gd:1258`, `bosque.gd:89`, `artico.gd:90-91`, `volcan.gd:93`, `amazonas.gd:87` | Corregir los textos (el voseo lo decide Ed) | 0,25 | Sí |
| 38 | 3, 4, 5, 8 | Los campamentos del arranque tienen formas sin textura: la carpa es un prisma liso, los bidones son cilindros rojos y verdes y los techos de las chozas son prismas de un solo color | Empezar el desierto o la sabana | `arte-concepto/capturas/errores-2026-12-10/campamentos-sin-textura.jpg` | `desierto.gd:160-178`, `bosque.gd:210`, `amazonas.gd:268` | Usar modelos o al menos texturas de lona, metal y paja | 2 | Sí |
| 39 | Menú | El subtítulo del menú sigue diciendo "Cruzá la selva, vencé al gorila y escapá con el tesoro", como si el juego fuera solo la isla | Abrir el juego | `arte-concepto/capturas/errores-2026-12-10/menu-subtitulo-nivel-1.jpg` | `menu_inicio.gd:23` | Un texto que hable de los 8 lugares | 0,1 | Sí |
| 40 | 4 | El filtro que debía alejar las palmeras del oasis del sendero no hace nada: algunas quedan sobre el camino o pegadas a él (su tronco es sólido) | Cruzar el oasis | `arte-concepto/capturas/errores-2026-12-10/desierto-oasis-palmera-en-sendero.jpg` (confianza media) | `desierto.gd:240-241`: el `if` termina en `pass` | Saltear esas palmeras con `continue` | 0,25 | Sí |
| 41 | Pausa | La ayuda de la pausa muestra solo el teclado: no dice los botones del control de PS5 ni cómo trepar | Pausar el juego | Captura `06-pausa` de la isla | `hud.gd` (texto de la pausa) | Mostrar los botones del control si hay uno conectado | 0,5 | Sí |

## Otros hallazgos (no son del juego)

- **Los registros de Ed se perdieron.** La app instalada, el editor y las pruebas escriben en la misma carpeta (`~/Library/Application Support/Godot/app_userdata/La Isla del Gorila/logs`), que guarda solo 5 archivos. Las corridas de pruebas de hoy borraron los de las partidas de Ed: no hay registro de los errores que vio. Propuesta: que las pruebas usen otra carpeta.
- **Los récords de Ed tienen entradas de prueba**: cuatro "Explorador 396" del 9 y 10/12 en `records.json`. Alguna herramienta de `.medir/` no cambia `Records.ruta`.
- **Herramientas viejas**: `.medir/sabana/sabana_cap.gd:148` llama a `_tirar_troncos`, que el elefante ya no tiene, y se cuelga. El bot imprime "sabana 1393 s" cuando es el tiempo total hasta el final.
- **Copia de trabajo**: hay texturas y modelos de los personajes modificados sin commitear (de otra sesión). Las pruebas y capturas se hicieron con esa copia.

## Qué se revisó

| Área | Cómo |
|---|---|
| Registros | Suite y bot completos; los registros de las capturas de cada nivel; la carpeta de registros de la app (vacía de partidas de Ed, ver arriba) |
| Avance | El bot ganó los 8 niveles. Se leyó el punto de control de los 8 niveles: altura, jefe al volver y salida funcionan |
| Jugabilidad | Dificultad, balas, corazones, recolectables, vehículos de salida, trepar, teclado y acciones del control (todas definidas en `controles.gd`) |
| Animales y jefes | Lectura de `animal.gd`, `jefe.gd`, los modelos y los proyectiles; vida de los jefes con la dificultad: bien |
| Visual e interfaz | Capturas de los 8 niveles con la cámara del juego y desde arriba, menús, ajustes, créditos, pausa y derrota |
| `AUDITORIA_VISUAL.md` (25/10) | En las capturas de hoy siguen a la vista dos puntos: los recolectables brillan como íconos flotantes (punto 5) y la niebla del bosque aplana los colores (punto 2). Los demás puntos no se volvieron a medir |
| `AUDITORIA_JUEGO_2026-12-10.md` | No se repitió nada de lo que ya lista |

Rendimiento en las capturas (ventana de 3600 × 2260, calidad alta): isla 59–65 FPS, montaña 69–87, niveles 4 a 8 entre 81 y 114. Carga de cada nivel: 2 a 5 s.

Registros completos de esta revisión: `suite.log`, `bot.log` y `cap_sabana.log` en la carpeta de notas de las sesiones (`logs-errores-12-10/`).
