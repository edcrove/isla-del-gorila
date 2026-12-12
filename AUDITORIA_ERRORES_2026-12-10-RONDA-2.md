# Auditoría de errores, segunda vuelta — 10 de diciembre de 2026

Pedido de Ed (21:44): "volver a revisar todo el juego por más errores".

Se revisó la rama `claude/gallant-turing-tgx43m` en `13e20e9`, con los 35 arreglos de la primera vuelta (`AUDITORIA_ERRORES_2026-12-10.md`). **No se arregló nada**: Ed decide qué se arregla. Quedan afuera las 4 decisiones que ya esperan a Ed (fila 15, voseo, ladrido, balance del Amazonas) y el Komodo, que se reemplaza por el dragón.

## Resumen

| Qué | Resultado |
|---|---|
| Errores encontrados | 29: 0 de severidad 1, 7 de severidad 2, 22 de severidad 3 |
| ¿Algo traba el avance o cierra el juego? | No. El bot gana los 8 niveles y no hay `SCRIPT ERROR` |
| ¿De dónde vienen? | 19 entraron con los arreglos de hoy, 7 ya estaban y 3 ya estaban pero los arreglos de hoy los agrandaron (filas 2, 18 y 21) |
| Horas para arreglar todo | Unas 15 h: 6 h los de severidad 2 y 9 h los de severidad 3 |
| Suite (`pruebas/prueba_juego.tscn`) | `=== TODO OK ===`, 462 comprobaciones, 0 `SCRIPT ERROR`, 0 `slot >= slot_max` |
| Bot, los 8 niveles seguidos | Ganó a los 1717 s de juego, con 3 corazones, 0 `SCRIPT ERROR` |
| Recorrido en movimiento | Los 8 niveles corriendo por el sendero con los animales vivos: se llega al final en todos, sin trabarse. Pelea con los 5 jefes de los niveles 4 a 8 (40 s cada una) y las 5 salidas en vehículo |
| Capturas | `arte-concepto/capturas/errores-2026-12-10-ronda2/` |

Severidad: **1** traba el avance o cierra el juego; **2** error que se ve claro; **3** menor. Columna "Origen": el commit de hoy que lo trajo, o "Ya estaba".

## Los 5 primeros

1. **El salto del jaguar se corta en la mitad de los casos**: se agazapa, hace el arco en el lugar y no pega. Medido: 3 de 6 saltos avanzaron 0,1 a 0,2 m en vez de 6. Lo trajo la corrección de hoy que le dio choque al salto.
2. **Un jefe que muere en el aire queda flotando**: el jaguar muerto en el salto queda a 0,73 m del piso; el oso muerto parado, a 0,44 m e inclinado. Así queda hasta el final del nivel, al lado del cofre.
3. **Algunos animales se hunden en el piso al morir**: el buey almizclero, el cocodrilo, la cobra y la piraña se dan vuelta hacia abajo del suelo; del buey quedan las pezuñas.
4. **Se pierde la partida guardada si el jugador se arrepiente**: "Empezar una nueva" la borra antes de elegir personaje; si después toca "Volver", ya no hay "Continuar".
5. **Las pirañas muerden desde el barro seco del sendero** en el Amazonas: desde que la pared invisible solo frena al jugador, salen del canal.

## Severidad 2: errores que se ven

| # | Nivel | Qué pasa | Cómo reproducir | Evidencia | Causa | Arreglo | Horas | Origen |
|---|---|---|---|---|---|---|---|---|
| 1 | 8 | El salto del jaguar se corta: se agazapa, arquea en el lugar y no pega | Pelear con el jaguar a 4 a 7 m y mirar varios saltos | Medido: 3 de 6 saltos recorrieron 0,1 a 0,2 m de los 6 que querían | `jefe.gd:640-643`: `move_and_collide` horizontal choca con el piso en cualquier subida y corta el salto | Ignorar los choques con el piso (normal hacia arriba) y cortar solo contra paredes | 1 | `16814b3` (T34) |
| 2 | 4 a 8 (y 3) | Un jefe que muere en el aire queda flotando de costado hasta el final del nivel: el jaguar muerto en el salto, el oso o la morsa muertos parados en dos patas | Darle el último tiro al jaguar mientras salta, o al oso mientras está parado | `oso-muerto-flotando.jpg`, `jaguar-muerto-flotando.jpg`; medido: 0,73 m (jaguar) y 0,44 m (oso) sobre el piso | `modelo_jefe.gd:100` deja de actualizar la pose al morir y `morir()` (`:93-95`) no la vuelve a cero | En `ModeloJefe.morir()`, volver la pose a cero antes de caer | 0,5 | Ya estaba (oso); la morsa, desde `f66f8de` (T13) |
| 3 | 1, 6, 7, 8 | Al morir, el buey almizclero, el cocodrilo, la cobra y la piraña se dan vuelta hacia abajo del piso | Ártico: matar un buey. Isla: matar un cocodrilo | `buey-y-cocodrilo-se-hunden.jpg` | `modelo_pez.gd:113-117` y `modelo_animal.gd:411-413` giran 180° sobre un pivote al ras del piso; la caída nueva (T14) no los incluye | Subirlos lo que miden al darlos vuelta, o usar la caída nueva | 1 | Ya estaba |
| 4 | Menú | Se pierde la partida guardada aunque el jugador se arrepienta: "Empezar una nueva" la borra antes de elegir personaje; si toca "Volver" en la selección, ya no hay "Continuar" | Con una partida guardada: "Jugar", "Empezar una nueva" y, en la selección, "Volver" | Código | `menu_inicio.gd:121-123` borra antes de ir a la selección | Borrar recién al empezar la partida (`seleccion.gd`, `_empezar()`) | 0,25 | `c588428` (T02) |
| 5 | 8 | Las pirañas salen del canal y muerden arriba del barro seco, hasta 3 m del medio del sendero | Amazonas, tramo 1: caminar a 2 o 3 m del medio, del lado del canal | Código | Desde que la pared solo frena al jugador (`nivel_abierto.gd:493`), nada mira la altura del agua en la persecución (`animal.gd:653-654`) | Que los animales "en el agua" no salgan del agua (frenar donde el piso queda más alto que el agua) | 1,5 | `cf59122` (T06) |
| 6 | 5 | En la salida, cuando sube el hidroavión, se ve el borde del mundo: una franja de tierra que termina de golpe y el plano del agua cortado en línea recta | Ganar el bosque y subirse | `hidroavion-borde-del-mundo.jpg`, `salidas-globo-hidroavion-barco.jpg` | El lago termina justo en el borde del terreno (`bosque.gd:13-14`, `:54`) y el plano del agua mide 800 × 600 (`:197-203`) | Que el lago pase el borde del terreno y un plano de agua mucho más grande | 1,5 | `2e64fe5` (T08) |
| 7 | 5 | En el hidroavión, el jugador va parado arriba del ala, no sentado en la cabina | Ganar el bosque y subirse | `hidroavion-jugador-parado-en-el-ala.jpg` | `vehiculo_salida.gd:30`: el asiento está al 62 % del alto del avión (a la altura del ala) | Bajar el asiento a la cabina (cerca del 40 %) y medirlo | 0,25 | Ya estaba |

## Severidad 3: menores

| # | Nivel | Qué pasa | Cómo reproducir | Evidencia | Causa | Arreglo | Horas | Origen |
|---|---|---|---|---|---|---|---|---|
| 8 | Menú | Con la pregunta "Hay una partida guardada…", Esc y ○ no hacen nada (en los demás menús vuelven) | Con partida guardada, "Jugar" y apretar ○ o Esc | Código | `menu_inicio.gd` no tiene `_unhandled_input` | Que ○/Esc llamen a `_cancelar_nueva()` | 0,1 | `c588428` (T02) |
| 9 | Todos los que tienen agua | Saltando seguido se cruza el agua casi sin freno (unos 7,7 m/s en vez de 4,5) y sin ondas | Correr y saltar seguido por el arroyo del bosque | Código | `jugador.gd:333`: el freno del agua no cuenta en el aire | Mantener el freno del agua durante el salto que empezó en el agua | 0,5 | `ae6f7be` (T16) |
| 10 | Todos los que tienen agua | Corriendo en el agua se pierden otros sonidos (el disparo, el daño): el salpicón suena cada 0,16 s y ocupa unos 8 de los 12 canales | Correr por el lago del Amazonas disparando | Código; los salpicones duran 1,3 y 1,9 s | `jugador.gd:343-346`; `sonido.gd:77-87` descarta el sonido si no hay canal libre | Un salpicón cada 0,4 s como mucho | 0,25 | `ae6f7be` (T16) |
| 11 | Pausa | Si se pausa justo cuando sale un aviso, al volver ya no está (su tiempo corre durante la pausa) | Despertar a un jefe y pausar enseguida unos segundos | Código | `hud.gd:133` sigue descontando `_tiempo_aviso` en la pausa | No descontar con el juego en pausa | 0,1 | `898f12b` (T29) |
| 12 | 3 | Los termiteros nuevos son más anchos que su choque: el jugador y las hienas se meten 30 a 50 cm adentro | Caminar pegado a un termitero en el cubil | Código | El choque sigue siendo el cono viejo (`sabana.gd:744-759`) | Armar el choque con la malla nueva | 0,5 | `1fb2f07` (T12) |
| 13 | 3 | En la charca de la arena del elefante el agua no frena ni deja ondas | Cruzar la charca del baobab corriendo | Código | `_agua_en` (`sabana.gd:1504`) solo mira el río | Sumar la charca | 0,25 | `ae6f7be` (T16) |
| 14 | 1 | Al empezar la isla, una pila de balas del sendero cae al lado de lo del arranque (en Difícil, encima del corazón) | Empezar la isla | Código | `isla.gd:619`: la primera pila cae a 2 m del inicio | Empezar las pilas desde unos 10 m (como se hizo en la sabana, fila 17) | 0,25 | Ya estaba |
| 15 | 3 | Tirándole al elefante desde afuera de la arena, después del primer aviso no se ve nada (los jefes 4 a 8 muestran un polvito) | Salir de la arena y tirarle varias veces | Código | `elefante.gd:178-183` | El mismo polvito que en `jefe.gd:238` | 0,1 | `f66f8de` (T13) |
| 16 | 5 y 6 | El pisotón del oso o de la morsa alcanza al jugador 1,5 a 3,5 m afuera de la zona, donde los tiros no les hacen nada | Ártico: quedarse en el sendero, 2 a 3 m afuera de la entrada de la bahía | Código | La inmunidad corta en `radio_zona + 1,5` (`jefe.gd:234`) y el pisotón llega hasta radio + 3,5 | En `_pisar`, no pegar más allá de la misma distancia | 0,25 | `f66f8de` (T13) |
| 17 | 8 | El jaguar salta de costado: el cuerpo mira para un lado y vuela para otro | Correrse de costado cuando se agazapa | Código | `_saltar` (`jefe.gd:623-634`) no lo gira hacia donde salta | Girarlo al saltar | 0,25 | `f66f8de` (T13) |
| 18 | 8 | En la salida final del juego se corta la tormenta: deja de llover y no hay más relámpagos | Ganar el Amazonas y subirse al barco | `salidas-globo-hidroavion-barco.jpg` (barco) | Con `_gano`, `nivel_abierto.gd:185-189` sale antes de mover la lluvia (`amazonas.gd:201-202`) | Que la lluvia siga al barco también al irse | 0,25 | Ya estaba; `f73402b` (T07) lo agranda |
| 19 | 5, 7, 8 | Las estelas de los barcos y del hidroavión: el anillo queda bajo el agua y solo se ven gotas, como cuadraditos blancos | Mirar la estela en una salida en barco | `salidas-globo-hidroavion-barco.jpg` | `nivel_abierto.gd:255` usa la altura del vehículo, no la del agua; las gotas son cuadrados sin textura (`efectos.gd`) | Usar la altura del agua y gotas redondas y suaves | 0,35 | `f73402b` (T07) |
| 20 | 6 | Al irse el trineo, la soga roja de los perros queda tirada en la nieve | Ganar el Ártico y subirse | `T34-trineo-sale.jpg` (primera vuelta) | `artico.gd:426-429`: la soga no se lleva con el trineo | Llevarla con los perros | 0,1 | Ya estaba |
| 21 | 4, 7, 8 | Al final de algunas salidas se ve el borde del terreno: el globo del desierto al subir, la lancha del volcán (x = -90) y la proa del barco del Amazonas (x = 90) | Ganar el desierto, el volcán o el Amazonas y mirar los últimos segundos | `globo-borde-del-terreno.jpg`, `salidas-globo-hidroavion-barco.jpg` | Las salidas pasan el borde del terreno (`volcan.gd:54`, `amazonas.gd:55`; el globo sube 38 m y se ve todo) | Estirar el terreno o un horizonte (agua, niebla) en esa dirección; acortar las salidas | 1,5 | El globo ya estaba; la lancha y el barco, `f73402b` (T07) |
| 22 | 5 | El muelle largo no sale del claro: el claro está 5,5 m más alto que el lago y los primeros 9 m del muelle quedan enterrados en la barranca | Ganar el bosque y mirar al norte desde el claro | `T08-hoja.jpg` (primera vuelta), cuadro 1 | `bosque.gd:114` sube el claro; el muelle va a nivel del agua desde el borde del claro (`bosque.gd:612-614`) | Una escalera o rampa de tablas desde el claro, o bajar la barranca en esa franja | 1 | `2e64fe5` (T08) |
| 23 | 8 | En Difícil, el mono de más queda metido en el tronco de su árbol | Amazonas en Difícil, mirar los monos | Código | `dificultad.gd:104-107` lo corre 0,9 m hacia el tronco | Correrlo para el otro lado | 0,25 | `9f6dbfe` (T25) |
| 24 | 8, 5, 1 | El cuerpo que se hunde a los 4 s atraviesa lo fino: el mono muerto baja a través de su rama; lo mismo sobre los puentes | Amazonas: matar un mono y mirarlo de abajo | Código | `animal.gd:888-891` hunde siempre lo mismo, sin mirar qué hay abajo | Si no está sobre el terreno, desvanecerlo en vez de hundirlo | 0,5 | `95c89bc` (T14) |
| 25 | 1 | La pantera que muere agazapada antes de su primer ataque queda 12 cm hundida | Isla: matarla cuando tiene los ojos rojos, antes de que muerda | Código | `modelo_animal.gd:302-304` y `:401-404`: solo se vuelve a cero si hubo un ataque | Volver siempre el pivote a cero al morir | 0,25 | `3e32e48` (T21) lo dejó a medias |
| 26 | 8, 5, 3 | Un animal que muere en el agua levanta una nube de tierra marrón | Amazonas: matar una nutria en el lago | Código | `efectos.gd` (`desplomar`) y `animal.gd:884` usan polvo sin mirar el agua | Salpicadura si está en el agua | 0,5 | `95c89bc` (T14) |
| 27 | 4 | El escorpión muerto queda parado de canto, como un plato | Desierto, el cañón: matar un escorpión | Código | `modelo_animal.gd:407`: le aplica la caída de cuatro patas | Darlo vuelta panza arriba, como al cocodrilo arreglado | 0,25 | Ya estaba |
| 28 | 7 | Las cobras se meten en la zanja de lava para perseguir al jugador y la lava no les hace nada | Cruzar las piedras de la lava y pararse en una de las últimas | Código | `animal.gd:593-596` va derecho al jugador sin mirar la lava | Que el animal no entre a la lava (se planta en el borde) | 1 | Ya estaba |
| 29 | 8 | En Difícil, alguna piraña de más nace en el barro seco al borde del sendero | Amazonas en Difícil, tramo 1 | Código | `dificultad.gd:99-108` corre la copia 2,5 m hacia el sendero | Si el original está en el agua, correr la copia hacia el agua | 0,5 | Ya estaba |

## Qué se revisó

| Área | Cómo |
|---|---|
| Suite y bot | Completos, en una copia de `13e20e9` |
| En movimiento | Los 8 niveles corriendo por el sendero de punta a punta, con los animales vivos (videos en la carpeta de notas de las sesiones, `ronda2`); pelea de 40 s con cada jefe de los niveles 4 a 8; las 5 salidas en vehículo; menú, selección, pausa, créditos y las 4 pestañas de Ajustes |
| Código | Cuatro revisiones aparte (sistemas, niveles 1 a 3, niveles 4 a 8, animales), sobre el código y sobre lo que cambió cada uno de los 35 commits. Cada error de severidad 2 se confirmó en el código y, cuando se podía, en el juego |
| Lo que se revisó y está bien | Caché de ajustes, "Restaurar" de Juego, ángulo de la cámara al correr, cámara al volver al punto de control, el clic que atrapa el mouse, guardado entre niveles, zonas de subida a los vehículos, cámara siguiendo al vehículo, mástil de la meta, choque de las rocas del jefe, caché de esqueletos, arranques de la sabana y el 4x4 hasta el final del terreno |

Nota: en la isla y la montaña el agua no frena ni deja ondas, pero el jugador no puede meterse en el agua en esos dos niveles. No es un error, aunque el T16 de la primera vuelta dice "en los 8 niveles".

Tablas de cada revisión, con más detalle: `ronda2/` en la carpeta de notas de las sesiones.
