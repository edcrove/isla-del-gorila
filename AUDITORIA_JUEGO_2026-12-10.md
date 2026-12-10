# Auditoría del juego — 10 de diciembre de 2026

Pedido de Ed: "revisar los movimientos de todos los animales de todo el juego, que coincidan a como se mueven en la naturaleza, hacer también un relevamiento del juego de jugabilidad y de que mejoras se pueden aplicar."

Hecha sobre la versión 1.5 (commit `f05677e`, rama `claude/gallant-turing-tgx43m`).

## Resumen

| Qué | Resultado |
|---|---|
| Animales revisados | 34, en los 8 niveles: 23 de cuatro patas, 2 serpientes, 1 escorpión, 1 pez, 5 aves (el zorro volador entre ellas), el gorila, el elefante y el yeti |
| Movimientos corregidos | 25 animales (tabla de abajo) |
| Esqueletos de Tripo rotos que se veían en el juego | 5, arreglados por código al cargar: rinoceronte, jaguar, morsa, nutria y Komodo |
| Animales que giraban sobre su eje | 8; ahora todos doblan en arco |
| Suite de pruebas | 3 fallas al empezar, arregladas; resultado final en "Verificación" |
| Relevamiento de jugabilidad | Sección 3: 12 mejoras propuestas, ordenadas por impacto para chicos |

## 1. Movimiento de los animales

Cómo se revisó:

- Cada animal se capturó andando cuadro a cuadro, de los dos lados, y algunos desde arriba.
- Herramienta: `.medir/andares/hojas.sh`.
- Las aves se midieron con una simulación de 30 s de vuelo.
- Se comparó con cómo anda cada especie en la naturaleza: el orden en que pisan las patas, la marcha (paso, trote o galope), el giro y el vuelo.

### Lo que estaba mal y cómo quedó

| Nivel | Animal | Antes | Ahora |
|---|---|---|---|
| 1 Isla | Serpiente, pantera, cocodrilo | Giraban sobre su eje antes de avanzar | Doblan en arco mientras avanzan; el cocodrilo pivota en el medio del cuerpo |
| 2 Montaña | Lobo, cabra | Giraban sobre su eje | Doblan en arco |
| 2 Montaña | Águila | Aleteaba sin parar mientras daba vueltas | Planea con las alas extendidas el 71 % del tiempo y da rachas de 3 aletazos, como el águila real en las térmicas |
| 4 Desierto | Rinoceronte (jefe) | Tripo le armó mal la pata de atrás derecha: lo que se llamaba así era la cola y la pata colgaba de su punta. Andaba con tres patas y el lomo se hundía | Pata nueva, espejo de la izquierda (huesos y pesos). Camina, trota y, cargando, galopa como el rinoceronte negro |
| 4 Desierto | Escorpión | Giraba sobre su eje | Gira en arco cerrado. Las ocho patas ya iban de a cuatro alternadas, como en la naturaleza |
| 4 Desierto | Buitre | Aleteaba siempre | Planea el 87 % del tiempo y casi no aletea |
| 5 Bosque | Búho | Aleteaba siempre | Alterna 4 aletazos y un planeo corto |
| 6 Ártico | Morsa (jefe) | Caminaba como un perro de patas cortas, a 4 pasos por segundo. La aleta de atrás derecha se daba vuelta porque Tripo la había atado a la aleta de adelante y a la cabeza | Se arrastra a envites: las aletas de adelante tiran juntas, el pecho sube, el lomo ondula y las aletas de atrás se arrastran. Pesos arreglados |
| 6 Ártico | Buey almizclero | Al cargar a 10 m/s se hamacaba como caminando | Desde 4 m/s galopa, con hamaqueo de adelante atrás |
| 6 Ártico | Págalo | Aleteo lento | Aleteo rápido y seguido, con planeos cortos |
| 6 Ártico | Perros del trineo | Corrían a 7 m/s fijos aunque el trineo arrancara despacio y patinaban | Corren a lo que va el trineo: paso, trote y galope |
| 7 Volcán | Macaco | Caminaba como un cerdo. Además, el código tomaba como cola un hueso de la cadera y la meneaba | Secuencia diagonal, como todos los primates: atrás izquierda, adelante derecha, atrás derecha, adelante izquierda. No trota; corriendo galopa |
| 7 Volcán | Cobra | Todo el cuerpo rígido meneándose como un pez | Repta con una onda de lado a lado por el cuerpo. La parte alzada con la capucha queda quieta, mirando al frente |
| 7 Volcán | Zorro volador | Aleteaba igual que el águila | Aletea siempre (un murciélago no planea), más rápido |
| 7 Volcán | Komodo (jefe) | Patas de a una, a 3 pasos por segundo, sin mover la columna. El "coletazo" era pararse en dos patas como un oso | Patas en pares diagonales, menos de 2 pasos por segundo. La columna ondula de lado a lado como en los lagartos, la cola sigue la onda y la cabeza la compensa. El coletazo enrosca el cuerpo y suelta la cola de golpe. Un hueso de la pata de adelante izquierda que estaba en la de atrás quedó afuera |
| 8 Amazonas | Piraña | Todo el cuerpo se meneaba ±14° | Bate la cola rápido y la cabeza casi no se mueve, como los peces de cuerpo alto |
| 8 Amazonas | Mono aullador | La cola larga no se movía | La cola prensil se mece. Como primate, si caminara iría en secuencia diagonal. No baja de las ramas |
| 8 Amazonas | Nutria gigante | Trotaba como un cerdo y meneaba la pata de atrás izquierda como si fuera la cola | Apurada va a saltos, arqueando y estirando el lomo, como los mustélidos. La cola es la cola |
| 8 Amazonas | Jaguar (jefe) | La pata de adelante derecha se estiraba horizontal hacia adelante: Tripo le puso un hueso de más, 1,5 m atrás. Andaba con los pasos cortos del caracal. El salto era pararse en dos patas | Anda como felino grande, igual que la leona. Se agazapa y salta. El hueso de más quedó afuera |

### Arreglos que sirven para todos los animales de Tripo

- **Pesos lejanos:** Tripo a veces ata vértices a un hueso de pata o de cabeza que está muy lejos. Al cargar, ese peso pasa al hueso bueno más cercano. Se calcula una vez por especie y tarda unos 0,3 s.
- **Cadenas de pata con huesos de más:** se cortan donde un hueso queda más lejos de la cadera de lo que puede medir una pata.
- **Cola:** ya no se toma por cola una cadena que lleva una pata.

### Revisados y sin cambios

Se ven como en la naturaleza:

- Hiena: camina de a una y galopa lento, sin trotar.
- Leona y león: caminan de a una, trotan en diagonal y galopan en rotación.
- Hipopótamo: trota y no galopa.
- Elefante: andar pesado, con el pie clavado.
- Caracal.
- Jabalí.
- Alce: trota y casi no galopa.
- Oso: se para en dos patas para el zarpazo, como el oso pardo.
- Zorro ártico: trota.
- Gorila: sobre los nudillos, en secuencia diagonal.

El yeti es inventado.

### Lo que queda

- La pata trasera izquierda del jaguar visto del lado derecho, y la del macaco, muestran pliegues finos de la malla de Tripo. Se ven de cerca y no cambian el andar.
- El Komodo de costado: las patas de Tripo son una maraña de dedos. Se ve mejor desde arriba que de costado.

## 2. Verificación

- **Suite completa** (`pruebas/prueba_juego.tscn`): TODO OK, 0 SCRIPT ERROR.
- **Bot jugando los 8 niveles seguidos:** ganó en 2238 s de juego, con 0 SCRIPT ERROR. Corazones perdidos: isla 0, montaña 1, sabana 1, desierto 3, bosque 0, Ártico 2, volcán 2, Amazonas 5.
  - En esa corrida el volcán tardó 525 s, contra 222 s antes.
  - Tres corridas más, solo del volcán: 229, 253 y 260 s. La lenta fue el azar del bot, que se quedó sin balas contra el Komodo.
- **Aves:** simulación de 30 s, mismo resultado que la tabla.
- **Capturas** en `arte-concepto/capturas/animales-2026-12-10/`:
  - Hojas de andar de los 17 cuadrúpedos de Tripo, de los dos lados (`todos-1..3.jpg`).
  - Antes y después del jaguar y del rinoceronte.
  - Morsa, nutria y macaco.
  - Komodo y cobra desde arriba.

Tres pruebas fallaban al empezar:

| Prueba | Causa | Arreglo |
|---|---|---|
| "serpiente 2 + pantera 10 + cocodrilo 5 = 17 puntos" y "el gorila da 100 puntos" | Una segunda serpiente llegaba antes, porque ahora avanza mientras gira, y moría de un machetazo en medio de la prueba de la pantera. El comportamiento es correcto; la prueba dependía del momento exacto | La prueba saca a los demás animales en esa parte |
| "un tiro que no le pega no lo empuja" | El cocodrilo, al girar hacia el jugador, se corría porque pivotaba sobre las patas de atrás | Pivota en el medio del cuerpo |
| SCRIPT ERROR en la prueba del control de PS5 | La prueba buscaba un ajuste por especie que ya no existe. La suite igual decía "TODO OK", porque los SCRIPT ERROR no cuentan como falla | La prueba usa el ajuste que existe hoy |

## 3. Relevamiento de jugabilidad

Datos del bot que gana el juego entero en dificultad media: 29 minutos, del log del 10/12.

| # | Nivel | Jefe (tiros) | Mecánica propia | Tiempo nivel / jefe | Corazones perdidos |
|---|---|---|---|---|---|
| 1 | Isla | Gorila (20) | Ruinas, cocos | 133 s | 0 |
| 2 | Montaña | Yeti (25) | Trepar, ventisca | 212 s | 3 |
| 3 | Sabana | Elefante (35) | Hierba alta | 193 / 94 s | 1 |
| 4 | Desierto | Rinoceronte (40), queda aturdido al chocar | — | 201 / 112 s | 3 |
| 5 | Bosque | Oso (45) | El arroyo frena | 246 / 134 s | 1 |
| 6 | Ártico | Morsa (50) | Hielo fino | 254 / 156 s | 2 |
| 7 | Volcán | Komodo (55), veneno | Lava, rocas que caen y ruedan | 222 / 138 s | 1 |
| 8 | Amazonas | Jaguar (60) | Tormenta (solo se ve) | 294 / 187 s | 4 |

Qué está bien:

- La dificultad sube de nivel en nivel.
- Cada nivel avisa el objetivo, menos el primero.
- La brújula guía todo el camino.
- El control de PS5 funciona entero y vibra.
- Caerse del sendero no castiga.
- Hay 3 dificultades y ajustes para atacan-a-la-vez y corazones.

### Mejoras propuestas, de más a menos impacto

Para chicos de 6 a 12 años. Esfuerzo: S = horas, M = un día, L = varios días.

| # | Mejora | Por qué | Esfuerzo |
|---|---|---|---|
| 1 | **Al reintentar, empezar con 3 corazones y al menos 5 balas** | Hoy se reintenta con lo que se traía al llegar (`partida.gd:100`). El bot llegó sin balas a 6 de 7 niveles: quien llega mal, pierde una y otra vez igual | S |
| 2 | **Punto de control en la entrada de la arena del jefe** | En los niveles 4 a 8 el jefe es la mitad del nivel. Morir con él obliga a repetir 1,5 a 2 min de camino (`nivel_abierto.gd:256`) | M |
| 3 | **Jefes más cortos en Fácil** | La vida del jefe no depende de la dificultad (`jefe.gd:168`): son 40 a 60 tiros siempre. Al bot le lleva de 2 a 3 minutos y a un chico mucho más | S |
| 4 | **Disparo sostenido**: dejar apretado dispara cada 0,55 s | Hoy hay que apretar cada tiro (`jugador.gd:248`). Con 60 tiros por jefe cansa el dedo | S |
| 5 | **Más balas en el camino de desierto, Ártico y Amazonas** | Tiros que hacen falta contra balas puestas: desierto 21/12, Ártico 30/18, Amazonas 30/27. En la isla sobran | S |
| 6 | **Música de pelea para los jefes de los niveles 3 a 8 y más temas** | Del nivel 3 al 8 suena siempre "selva". La isla y la montaña sí cambian de música con el jefe | S |
| 7 | **Sonido de ambiente en los niveles 4 a 8** (viento, selva, hielo, volcán) | No tienen ninguno (`nivel_abierto.gd:164`) | S |
| 8 | **Avisos que no se pisen** | Hay un solo renglón: "¡Sin balas!" borra el objetivo (`hud.gd:177`). Para los más chicos: un ícono o una voz, y el objetivo repetido en la pausa | M |
| 9 | **La isla tiene que decir el objetivo al empezar** | Los niveles 2 a 8 lo dicen; la isla solo en el menú | S |
| 10 | **Un récord por partida, no uno por cada muerte** | El top 10 se llena de intentos de la misma partida (`nivel_abierto.gd:247`) | S |
| 11 | **Elegir nivel ya ganado** | No se puede rejugar un nivel; solo Continuar | M |
| 12 | **Jefes con ideas propias** | Los 5 jefes de los niveles 4 a 8 son la misma máquina de estados con otros números. Quedaron afuera ideas de los planes: el jaguar escondido en las ramas y saliendo del agua (`PLAN_NIVEL_8.md:60`) | L |

### Errores chicos encontrados

| Dónde | Qué |
|---|---|
| `hud.gd:245` | Con cimitarra, hacha, arpón, parang o lanza, el HUD muestra el ícono del machete |
| `jugador.gd:467` | "cambiá al %s" queda "al cimitarra", "al hacha", "al lanza" |
| `hud.gd:224` | "Inténtalo" va de tú; el resto del juego, de vos |
| `amazonas.gd:388` | El final dice que muestra los créditos y solo cambia el título |
| `volcan.gd:145` | Si nunca pisó firme, vuelve a `sendero[3]` sin calcular la altura del suelo |
| La suite | Un SCRIPT ERROR no la hace fallar. Así pasó inadvertido el de la prueba del control de PS5 |

## 4. Lo que decidió Ed y cómo quedó (10/12)

| # | Decisión | Cómo quedó |
|---|---|---|
| 1 | No reintentar con 3 corazones: cada nivel arranca con lo que se trae del anterior, y además hay 5 balas y un corazón en el piso al arrancar | En los 8 niveles, unos pasos adelante del inicio: las balas a la derecha del camino y el corazón a la izquierda (`Recolectable.dejar_al_empezar`) |
| 2 | Punto de control en la zona del jefe: sí | En los 8 niveles. Al despertar al jefe se guarda lo que el jugador trae en ese momento. Si muere, "Jugar de nuevo" (o Continuar desde el menú) lo deja en la entrada de la zona con eso (`Partida.punto_de_control`). Llegar al nivel siguiente lo borra |
| 3 | En Fácil, la mitad de los tiros; en Difícil, la misma vida pero más agresivo | Los 8 jefes con la mitad de la vida en Fácil. En Difícil las esperas entre ataques pasan un 40 % más rápido. En los jefes de los niveles 4 a 8 además avisan un 20 % menos, se mueven un 15 % más rápido y cargan más seguido (`Dificultad.vida_jefe`, `ritmo_jefe`, `datos_jefe`) |
| 4 | Disparo sostenido: no | Sin cambios |
| 5 | Más balas en el camino: sí | Desierto de 12 a 21, Ártico de 18 a 30, Amazonas de 27 a 33 |

Las mejoras 6 a 12 quedan para más adelante.
