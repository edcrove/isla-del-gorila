# Plan del nivel 3 — La sabana

Fecha: 5 de diciembre de 2026. Sale del pedido de Ed de ese día: sabana africana; hienas, leones e hipopótamos, todos con 2 balas; jefe final un elefante que tira chorros de agua y troncos con la trompa; salida en un 4x4 de safari tipo Land Rover; arma secundaria panga o seme.

Empezó como plan. La noche del 6 al 7/12 Ed pidió armar todo el nivel 3 sin intervención ("arma todo el nivel 3 … quiero que cada nivel sea más difícil que el anterior"): está jugable, ver **Estado al 7/12** abajo. El arte concepto va a `arte-concepto/nivel-3/`. Lo marcado con **[Decide Ed]** se armó con la recomendación de cada fila; Ed puede cambiarlo.

## Dónde estamos

| Qué | Estado |
|---|---|
| Pedido de Ed (animales, jefe, vehículo, arma) | Dado el 5/12 |
| Recorrido y zonas | Propuesto en este documento |
| Arte concepto: mapa y estética | Hecho (codex, 5/12): `arte-concepto/nivel-3/hoja-1-mapa.jpg`, `hoja-2-estetica.jpg` |
| Arte concepto: protagonistas de safari, animales, Land Rover, armas | Hecho (codex, 5/12, a pedido de Ed): hojas 3 a 7 en `arte-concepto/nivel-3/` |
| Vistas para Tripo (front, right, back, left) | Listas en `arte-concepto/nivel-3/tripo/`: 2 protagonistas, 5 animales y el 4x4, a la misma escala y con el mismo suelo. Hiena generada el 5/12 con OK de Ed (`.medir/tripo/sabana/hiena/modelo/`, con esqueleto y caminar). Leona generada y con esqueleto el 6/12 (`.medir/tripo/sabana/leona/modelo/leona-godot-110.glb`, sin animaciones). León generado y con esqueleto el 6/12 (`.medir/tripo/sabana/leon/modelo/leon-godot-130.glb`, sin animaciones). Hipopótamo generado y con esqueleto el 6/12 (`.medir/tripo/sabana/hipopotamo/modelo/hipopotamo-godot-150.glb`, sin animaciones); faltan los demás |
| Código, modelos, sonidos | Nivel jugable el 7/12 (sin commitear). Ver la sección siguiente |

## Estado al 7/12 (armado sin Ed, 01:00 a 02:00)

Se llega desde el helicóptero de la montaña (ya no termina la partida ahí: vuela a la sabana con puntos, corazones y balas y guarda). "Continuar" del menú vuelve a la sabana; morir la reinicia con lo guardado. Las decisiones **[Decide Ed]** se tomaron con la recomendación: atardecer, panga, chorro sin corazones, león macho incluido, entrada por el helicóptero, salida animada en el 4x4.

| Qué | Estado | Dónde |
|---|---|---|
| Mapa: pista, pastizal, aguada, cubil, kopje, arena | Funciona. Atardecer, pasto seco y alto, río marrón con vado (en el agua se camina más lento). Desde el 7/12 a las 21:45: acacias y baobab de Sketchfab (CC-BY), rocas de granito y arbustos de Poly Haven (CC0), tierra roja con piedritas (Poly Haven) en el sendero y la arena, termiteros de forma irregular con esa textura. Probados y descartados: una segunda acacia (perdió la transparencia de las hojas), un termitero escaneado (agujeros y pasto pegado) y arbustos de rooibos (manchas negras de lejos) | `scripts/sabana.gd`, `escenas/sabana.tscn`, `shaders/sabana_suelo.gdshader`, `shaders/hierba_seca.gdshader` |
| Hienas (7: 3 en el pastizal, 4 en el cubil) | Funcionan. Modelo Tripo; andan por código; en jauría (la segunda encara por el otro lado); atacan de a dos | `scripts/modelo_sabana.gd`, `scripts/animal.gd` |
| Hipopótamos (3) | Funcionan. Hundidos en la aguada, ven recién a 9 m, embisten y no se alejan del agua (14 m) | idem |
| Leonas (3) y león (1) | Funcionan. Las leonas se quedan quietas mientras el jugador las mira; desde 10 m saltan (carrera de 12 m/s) | idem |
| Elefante (jefe) | Funciona: chorro, tronco, pisotón y, en la fase 2, embestida y dos troncos. Modelo de Tripo desde el 7/12 a las 21:20 (OK de Ed): esqueleto de 38 huesos, trompa de 6 que se levanta para el chorro y el tronco, orejas que se abren con la furia; el de código quedó en `.medir/sabana/modelo_elefante_codigo.gd.txt` | `scripts/elefante.gd`, `scripts/modelo_elefante.gd`, `scripts/proyectil_elefante.gd` |
| Cofre y 4x4 | Funcionan: el cofre aparece al pie del baobab; con el tesoro el 4x4 prende las luces y subirse termina la partida. Desde el 7/12 a las 03:15 el 4x4 es "Land Rover Series III" de m8mazay (Sketchfab, CC-BY 4.0), sin la chapa de la marca ni la patente; el armado por código queda de respaldo | `scripts/land_rover.gd`, `assets/modelos/vehiculos/land_rover/` |
| Panga | Funciona (mismo golpe que el machete). Armada por código: los machetes CC-BY de Sketchfab que se buscaron el 7/12 son machetes latinos de hoja fina, no pangas. Desde las 21:45, acero gastado y mango con veta de madera | `scripts/panga.gd` |
| Ropa de safari | Integrada el 7/12 a las 22:10 (Ed aprobó la forma de la hoja `hoja-21-ropa-safari-tripo.jpg`): esqueleto Mixamo de Tripo, `ropa = "safari"` en el Jugador de `escenas/sabana.tscn`, datos de manos y armas copiados del abrigo; la panga se toma como el pico. Sin mochila (las vistas la sacaron, como en el abrigo) | `.medir/tripo/safari/`, `scripts/modelo_tripo.gd`, `scripts/modelo_humano.gd` |
| Sonidos propios | Risa de hiena, barrito del elefante y motor del 4x4 (7/12, 03:00; CC0 y CC-BY, en `CREDITOS.md`). Leonas, león e hipopótamo siguen con los de pantera, gorila y cocodrilo | `assets/sonidos/hiena_*.wav`, `barrito_*.wav`, `motor_4x4.wav` |
| Escalada del kopje | Funciona (7/12, 02:55): una roca de 4,5 m al costado del sendero, en el tramo de las leonas, que se trepa como las de la montaña; arriba, 3 balas. Es optativa | `sabana.gd` (`_crear_kopje_trepable`) |
| Ajuste de la auditoría (7/12, 22:30, aprobado por Ed) | Pedido: sacar una hiena del cubil y sumar balas antes de las leonas, para el bot torpe en 6 a 8 golpes. Sacando la hiena quedó en 2 a 5 (más fácil que la montaña, 4,7), así que el cubil sigue con 4 y solo se sumó la pila `[8, 0.6]`. Bot torpe (semillas 1 a 6): 6, 5, 5, 8, 8, 8 (promedio 6,7). De fábrica: 10, 10, 12 (montaña 7). Además el bot rodea el 4x4 (se quedaba pegado al costado sin balas y el elefante lo mojaba sin parar) | `sabana.gd` (`PILAS_DE_BALAS`), `pruebas/bot.gd` (`_rodeando_punto`) |
| Pruebas | `prueba_juego` tiene `_probar_sabana` (28 comprobaciones, todas OK). Suite completa: TODO OK (359) a las 02:25, según la auditoría (la falla "ningún lobo sale del paso" era la prueba, que contaba la tercera águila). El bot juega isla, montaña y sabana y gana | `pruebas/` |
| Evidencia | `hoja-18-sabana-jugable.jpg`, `hoja-19-animales-andar.jpg`, `capturas-juego/` | `arte-concepto/nivel-3/` |

### Dificultad: montaña contra sabana

Medido sobre el código del 7/12 a las 02:00 (la montaña ya con los cambios de la auditoría de esa noche) y con el bot. Los dos bots corren con `--fixed-fps 60`.

| Medida | Nivel 2, montaña | Nivel 3, sabana |
|---|---|---|
| Animales en el camino | 15 (9 lobos, 3 cabras, 3 águilas) | 14 (7 hienas, 3 hipopótamos, 3 leonas, 1 león) |
| Vida total de los animales (medios tiros) | 51 (25,5 tiros) | 56 (28 tiros) |
| Animales que atacan a la vez | 1 | 1 (eran 2; ver el ajuste de abajo) |
| El más rápido | Lobo 6,5 m/s, aviso 0,4 s | Hiena 6,8 m/s, aviso 0,42 s; leona salta a 12 m/s con 1 s de aviso |
| Empujón más fuerte (fuerza) | Cabra 13 | Hipopótamo 15 |
| Balas en el camino | 30 (10 pilas) | 27 (9 pilas; una nueva antes de las leonas) |
| Corazones en el camino (ajuste de 4) | 4 | 3 |
| Vida del jefe | Yeti 50 (25 tiros) | Elefante 70 (35 tiros) |
| Reposición en la pelea del jefe | 3 balas cada 5 s si hay menos de 8; un corazón cada 25 s | 3 balas cada 6 s si hay menos de 6; un corazón cada 30 s |
| Bot "torpe" de la auditoría (tarda en reaccionar, erra el 30 %), golpes recibidos, semillas 1, 2 y 3 | 8, 9, 11 | 12, 12, 11 |
| Bot de siempre, partida completa: tiempo y corazones perdidos | 193 s, 3 | 191 s, 3 |

Con un perfil más torpe del mismo medidor (`reaccion=1.6 cadencia=1.4 erra=0.5`) la auditoría midió isla 3, montaña 4,7 y sabana 25 golpes (20 de hienas y leonas): para un chico, el salto de la montaña a la sabana es grande. Decide Ed si se baja (menos hienas a la vez, aviso más largo). Ver `AUDITORIA_JUEGO_2026-12-07.md`.

### Ajuste del 7/12, 02:40 (sin Ed; se vuelve atrás cambiando tres constantes)

Pedido de la sesión principal: bajar el salto de la montaña a la sabana para un chico. Meta: con el perfil más torpe del medidor, unos 8 a 10 golpes en la sabana (la montaña da 4,7); con el perfil de fábrica, la sabana tiene que seguir por encima de la montaña (7). Medido con `.medir/sabana/medir.sh <torpe|fabrica> <semillas>` (partida completa, golpes en la sabana).

| Cambio | Más torpe, 6 semillas | De fábrica, 3 semillas |
|---|---|---|
| Antes | 25 en las seis (hienas 10, leonas 8, león 2, elefante 5) | 12 (medición anterior) |
| Atacan de a uno (`ATACAN_DE_MAS` 1 → 0), aviso de la leona 0,7 → 1,0 s, pila de balas antes de las leonas | 15, 15, 15, 15, 15, 10 | 10, 10, 8 |
| + una hiena menos en el cubil (4 → 3) | 11 en las seis | 6, 6, 7: no supera a la montaña, se descartó |
| Cubil otra vez con 4, aviso de la hiena 0,35 → 0,42 s | 6, 9, 9, 9, 9, 9 (promedio 8,5) | 9, 11, 8 |
| + kopje trepable con 3 balas arriba (queda así) | 8 en las seis | 11, 13, 13 |

Para volver atrás: `ATACAN_DE_MAS` en `scripts/sabana.gd`, `tiempo_preparacion` de "hiena" y "leona" en `scripts/animal.gd`, y la pila `[8, 0.3]` de `PILAS_DE_BALAS`. El bot de siempre sigue ganando los tres niveles (sabana 190 s, 3 corazones perdidos).

Lo que falta ajustar: el elefante le pega poco (1 golpe por partida al bot torpe, con 3 troncos en la fase 2 y 2 m de alcance al caer); casi todos los golpes de la sabana son del camino (hienas 8 o 9, leones 2). Con pausas de 2,2 s entre ataques el bot de siempre perdía; con 2,6 s gana. Hay que probarlo jugando.

## Arreglos que pidió Ed el 8/12 (hechos el 9/12)

| Arreglo | Qué quedó |
|---|---|
| Elefante | Se mueve más, amenaza (orejas, trompa, barrito, sacude la cabeza, pisotón) y embiste con los colmillos. Chorro de agua con física (gravedad y freno del aire) que aturde 1 s; troncos de verdad que agarra con la trompa y tira en arco con aviso de dónde caen. 20 % más grande (3,84 m a la cruz) |
| Movimiento de los animales | Todos por código con el pie clavado (`ModeloSabana._marchar`) y giran en arco, nunca sobre su eje (`Animal._girar_en_arco`). Hiena: camina de a una y pasa de golpe a galope lento, sin trote. León y leona: caminan de a una, trotan en diagonal y galopan en rotación en la embestida. Hipopótamo: camina y trota pesado, sin galope; para amenazar levanta y sacude la cabeza (la malla no tiene mandíbula: no abre la boca) |
| 4x4 | Referencia de codex: `arte-concepto/nivel-3/referencia_4x4.png`. Las 4 ruedas se separan de la malla y giran según lo que avanza; suspensión con resorte (se sienta al acelerar, rebota y se ladea), tiembla en ralentí, sacudón y humo al arrancar, polvareda roja de las ruedas de atrás, sigue el piso. Sonidos diésel CC0 de BigSoundBank: arranque, ralentí en bucle y aceleración (`CREDITOS.md`) |

Instaladores 1.4: `tools/instaladores.sh` arma en `build/instaladores/` el `.dmg` de Mac, el instalador `.exe` de Windows (NSIS, `tools/instalador_windows.nsi`) y el `.run` de Linux (`tools/instalador_linux.sh`).

## Diseño

### Las reglas que se heredan

- Mismo objetivo que los niveles 1 y 2: cruzar, vencer al jefe, agarrar el tesoro y escapar.
- **Entrada** [Decide Ed]: solo desde el helicóptero del nivel 2, que aterriza en la pista de la sabana. Se guarda al llegar; el menú "Continuar" lleva a la sabana; morir en la sabana vuelve a su inicio.
- **Daño** (de `scripts/reglas.gd`): un tiro de escopeta saca 2 medios tiros, la panga 1. "2 balas" es vida 4, la misma del cocodrilo, la pantera, el lobo y la cabra. Con la panga son 4 golpes.
- Corazones, balas y cajas de balas: como en los otros niveles (3 corazones, 5 balas al empezar, 15 como máximo).

### Recorrido: 7 zonas

Unos 400 m de recorrido, como la montaña, casi plano: la dificultad viene de los animales y de la hierba alta, no de la subida.

| # | Zona | Qué hay | Animales | Vale de la isla o la montaña |
|---|---|---|---|---|
| 1 | Pista de aterrizaje | Pista de tierra roja, manga de viento, una carpa de campamento vacía, el helicóptero que se va. Caja de balas y corazón | Ninguno | Orilla con el barco |
| 2 | Pastizal de acacias | Hierba seca hasta la rodilla, acacias de copa plana, el sendero marcado por huellas de jeep | 2 hienas sueltas (presentan la jauría) | Bosque con lobos |
| 3 | Aguada | Río lento de agua marrón con orillas de barro; se cruza por un vado de piedras y un puente de troncos | 3 hipopótamos | Río con el puente y el cocodrilo |
| 4 | Cubil de hienas | Termiteros altos, huesos, un árbol seco caído; el paso se angosta entre los termiteros | Jauría de 4 hienas | Cornisa con cabras |
| 5 | Kopje de los leones | Afloramiento de rocas redondas que se trepa (reusa la escalada de la montaña); alrededor, hierba alta hasta el pecho | 2 leonas al acecho en la hierba, 1 león macho sobre las rocas | Pared de escalada con el águila |
| 6 | Arena del elefante | Claro de tierra alrededor de un baobab enorme, con una charca a un costado y pilas de troncos caídos | El elefante | Cima con el yeti, claro con el gorila |
| 7 | Tesoro y 4x4 | El cofre aparece al pie del baobab; el Land Rover espera en el camino de salida | Ninguno | Barco y helicóptero |

**Hora del día** [Decide Ed]: atardecer, con el sol bajo y naranja, en lugar de la noche de luna de los niveles 1 y 2. Le da a la sabana su color y separa los tres niveles a simple vista. Si Ed prefiere mantener la noche, la paleta pasa a azul y ocre con antorchas.

### Animales

Todos con vida 4 (2 tiros de escopeta o 4 golpes de panga). Mismo ciclo que los animales de los niveles 1 y 2 (`animal.gd`): ve al jugador, avisa, ataca, retrocede. Los animales no salen de su zona.

| Animal | Reemplaza a | Cuántos y dónde | Cómo se comporta | Aviso | Si pega | Puntos |
|---|---|---|---|---|---|---|
| Hiena manchada | Lobo | 2 en el pastizal, 4 en el cubil | En jauría: no atacan de frente todas juntas. Rodean al jugador a unos 6 m y, mientras una lo distrae por delante, otra muerde desde atrás. Si cae una, las demás retroceden 2 s y vuelven | Risa de hiena | Un corazón | 5 |
| León | Pantera | 2 leonas en la hierba alta del kopje, 1 macho en las rocas | Al acecho: agazapadas en la hierba, casi no se ven. Se acercan despacio y se quedan quietas si el jugador las mira (o les apunta). A 10 m saltan: carrera corta a 12 m/s y zarpazo. El macho ruge desde las rocas y baja a pelear si una leona cae | Las orejas y la cola asoman sobre la hierba; un gruñido bajo justo antes del salto | Un corazón y un empujón | 10 |
| Hipopótamo | Cocodrilo | 3 en la aguada: 2 en el agua junto al vado, 1 en la orilla | En la aguada: sumergidos, solo asoman ojos, orejas y nariz. Si el jugador pasa a menos de 8 m, emergen, abren la boca y embisten. Persiguen hasta 6 m fuera del agua y vuelven a meterse. El de la orilla pasta y embiste si el jugador lo corta del agua | Bostezo enorme con la boca abierta, 0,8 s | Un corazón y un empujón fuerte (al agua, si está en el vado) | 10 |

- Los leones y la hierba alta van juntos: sin hierba alta el acecho no funciona. La hierba es la etapa 7a, pero la del kopje se hace con los leones.
- **[Decide Ed]**: león macho incluido (más vistoso, un modelo más) o solo leonas (las que cazan; un modelo menos).

### El jefe: el elefante

Hereda la pelea del gorila y del yeti: zona circular, se despierta al entrar, barra de vida, se calma si el jugador se va. Vida 40 (20 tiros), 100 puntos, a ajustar probando.

| Ataque | Cómo viaja | Aviso | Cómo se esquiva | Si pega |
|---|---|---|---|---|
| Chorro de agua | Mete la trompa en la charca, la levanta y lanza un chorro recto, a la altura del pecho, que barre de costado | La trompa en la charca 1 s, con ruido de succión | Corriendo en contra del barrido o detrás de un tronco o una roca | Empuja unos 4 m y tira al jugador al piso 1 s. No saca corazones **[Decide Ed]** |
| Tronco | Agarra un tronco de una pila con la trompa y lo lanza en arco; al caer rueda unos metros hacia el jugador | Levanta el tronco sobre la cabeza 0,8 s; la sombra marca dónde cae | Corriéndose de costado; saltando el tronco que rueda | Saca un corazón |
| Pisotón (de cerca) | Se para en dos patas y golpea el suelo con las delanteras | Barrito y orejas abiertas | Alejándose a más de 4 m | Saca un corazón y empuja |

**Fases**

| Fase | Vida | Qué cambia |
|---|---|---|
| 1 | 100 % a 50 % | Alterna chorro y tronco, con 3 s de pausa. Se mueve poco |
| 2 | Menos de 50 % | Barrita y abre las orejas. Suma la **embestida**: carga en línea recta cruzando la arena (se esquiva como la cabra montés, saliendo de su camino). El chorro barre más ancho, los troncos vienen de a dos y la pausa baja a 1,5 s |

El chorro y el tronco se combinan: el chorro tira al jugador al piso y el tronco que viene después sí saca corazón. Es la jugada a aprender.

- La charca, las pilas de troncos y las rocas son la cobertura de la arena. Si se acaban los troncos, las pilas se reponen.
- Código: `scripts/elefante.gd` sobre la base de `gorila.gd` y del yeti; los proyectiles (agua y tronco) con el script compartido de los proyectiles del yeti, con el tipo como parámetro.

### El final: el Land Rover de safari

1. Al caer el elefante aparece el cofre al pie del baobab.
2. Con el tesoro, el 4x4 que estaba en el camino de salida prende las luces y el motor.
3. Subir al 4x4 termina la partida: arranca, se aleja por el camino de tierra levantando polvo hacia el sol, la cámara lo sigue, y sale el cartel "¡Ganaste!" con el récord.
4. Vehículo: 4x4 de safari clásico, cuadrado, verde oliva o arena, techo abierto con barra antivuelco, rueda de auxilio en el capó, bidones y una lona enrollada. Sin logos ni la marca escrita.
5. Código: `scripts/land_rover.gd`, copiado de `helicoptero.gd` (zona de subida, aviso si falta el tesoro, salida animada).

**[Decide Ed]**: la salida es una animación, como el barco y el helicóptero. Manejar el 4x4 queda para más adelante, si se quiere.

### Arma secundaria: panga o seme

| | Panga | Seme |
|---|---|---|
| Qué es | El machete de África oriental: hoja ancha y pesada de un solo filo, punta en ángulo o curva, mango de madera | La espada corta tradicional de los masái: hoja de doble filo en forma de hoja de árbol, de unos 45 cm, vaina de cuero rojo |
| Para qué se usa | Herramienta de trabajo: cortar monte, hierba, ramas | Arma y objeto de identidad de un pueblo concreto |
| En el juego | Hace lo mismo que el machete de la isla: misma animación, mismo golpe y alcance, otro modelo | Pide otra animación (estocada en vez de tajo) o se maneja como un machete corto |
| Riesgo | Ninguno | Se lleva un objeto cultural masái a un juego de disparos a animales |

**Recomendación: la panga.** Reusa todo lo del machete (solo cambia el modelo), encaja con la idea de abrirse paso en la hierba alta, y no toma prestado un objeto con significado cultural. **[Decide Ed]**

### Ropa de safari de los protagonistas

Mismo cuerpo y cara que en los otros niveles; cambia la ropa. Colores claros, por el calor y para que se lean contra la hierba seca.

| | Él (varón joven) | Ella (mujer joven) |
|---|---|---|
| Arriba | Camisa de safari caqui de manga larga arremangada, con bolsillos de solapa y charreteras | Camisa de safari arena sin mangas, con bolsillos de solapa, abierta sobre una musculosa blanca **[Decide Ed]** |
| Cabeza | Sombrero de ala ancha caqui (bush hat) con banda de cuero | Sombrero de ala ancha arena, con la cola de caballo saliendo por atrás |
| Cuello | Pañuelo verde oliva | Pañuelo rojo óxido |
| Abajo | El pantalón cargo de siempre | El pantalón cargo de siempre |
| Pies, cinturón, mochila | Los de siempre | Los de siempre |
| Equipo | Escopeta, panga, binoculares, cantimplora | Escopeta, panga, binoculares, cantimplora |

Se hace como los abrigos de la montaña: un modelo Tripo aparte por personaje (`protagonista_*_tripo_safari`), elegido por nivel en `modelo_tripo.gd` y `jugador.gd`. Regla de siempre: primero la forma en gris validada por Ed, después las texturas.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed. De a una.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Arte concepto: mapa y estética (OK de Ed), después protagonistas, animales en 4 vistas, Land Rover y panga | Codex | 3 |
| 1 | Sabana recorrible: terreno de las 7 zonas, llegada en helicóptero, guardado, "Continuar" (`scripts/sabana.gd` sobre la base de `montana.gd`) | Mapa aprobado | 6 |
| 2 | Hienas en jauría | Modelo Tripo (4 vistas) | 5 |
| 3 | Aguada e hipopótamos (agua, vado, puente de troncos) | Modelo Tripo | 5 |
| 4 | Hierba alta del kopje y leones al acecho; escalada del kopje | Modelo Tripo; escalada de la montaña | 6 |
| 5 | Elefante con sus tres ataques y dos fases | Modelo Tripo | 7 |
| 6 | Tesoro y Land Rover | Elefante (etapa 5); modelo del 4x4 | 3 |
| 7a | Vegetación y suelo: acacias, baobab, hierba seca, termiteros, tierra roja, barro | Texturas y modelos | 5 |
| 7b | Ambiente: cielo de atardecer, polvo, aire que tiembla con el calor, sonidos de los animales y de la sabana | Nada | 4 |
| 8 | Ropa de safari de los dos (Tripo) | Ficha aprobada (etapa 0) | Sin estimar; los abrigos llevaron una vuelta por personaje |
| 9 | Panga | Ficha aprobada; decisión de Ed | 1 |

Total sin la ropa: unas 45 horas de sesión. La ropa y la panga van en paralelo, en otras sesiones.

## Recursos

Sin buscar ni bajar. Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los animales y el elefante van por Tripo desde las 4 vistas de codex (skill `personaje-tripo`), como el yeti y los protagonistas; Sketchfab queda de reserva.

| Para | Camino principal | Reserva |
|---|---|---|
| Hiena, leona, león, hipopótamo, elefante | Tripo desde las 4 vistas, rig y animaciones de Tripo | Sketchfab, CC-BY |
| Land Rover | Tripo desde 4 vistas, o Sketchfab ("safari land rover", CC-BY) | Modelo armado por código con cajas |
| Panga | Tripo desde la ficha, o modelado simple en Blender | Machete actual retocado |
| Acacias, baobab, termiteros, hierba | Sketchfab o Poly Haven (CC0/CC-BY), livianos | Armados por código, como los primeros pinos |
| Tierra roja, barro, hierba seca | Texturas de Poly Haven o ambientCG (CC0), a 2048 px | Ruido en el sombreador del suelo |
| Rugido, risa de hiena, bostezo del hipopótamo, barrito, motor del 4x4, ambiente de sabana | NPS Sound Gallery (dominio público), BigSoundBank (CC0) | freesound CC0 |

## Pruebas

Lo que `prueba_juego` tiene que comprobar en cada etapa, sin abrir ventana:

| Etapa | Comprobaciones |
|---|---|
| 1 | Se llega desde el helicóptero; se guarda; "Continuar" abre la sabana; morir vuelve a la pista; el jugador no sale del recorrido; la escalada del kopje funciona |
| 2 | Cada hiena muere con 2 tiros y con 4 golpes de panga; la jauría rodea (hay hienas a ambos lados del jugador antes de la mordida); al caer una, las demás retroceden; no salen de su zona |
| 3 | El hipopótamo sumergido no ataca hasta los 8 m; emerge y avisa antes de embestir; no persigue más de 6 m fuera del agua; muere con 2 tiros |
| 4 | La leona no se mueve mientras el jugador la mira; salta a los 10 m; avisa antes del salto; el macho baja cuando cae una leona; mueren con 2 tiros |
| 5 | Despierta al entrar; el chorro empuja y tira al piso sin sacar corazón; el tronco saca un corazón; pasa a la fase 2 con menos de la mitad; embiste en la fase 2; muere con la vida 40; se calma si el jugador se va |
| 6 | El cofre aparece al caer el elefante; el 4x4 avisa si falta el tesoro; subir termina la partida y anota el récord |

Más el bot (`pruebas/bot.gd`), que tiene que ganar los tres niveles seguidos.

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Rumbo del arte: mapa y estética de `arte-concepto/nivel-3/` | Aprobarlo o corregirlo antes de pedir las vistas de los animales |
| 2 | Hora del día | Atardecer |
| 3 | Arma secundaria | Panga |
| 4 | Chorro de agua del elefante | Empuja y tira al piso, sin sacar corazón |
| 5 | León macho | Incluido, en las rocas del kopje |
| 6 | Entrada | Solo desde el helicóptero del nivel 2 |
| 7 | Salida en el 4x4 | Animación, sin manejarlo |
| 8 | Ropa de ella | Camisa sin mangas sobre musculosa blanca |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo: los protagonistas van como "un varón joven" y "una mujer joven", con recortes sin texto.
- El código del nivel se armó el 7/12 con el pedido de Ed de esa noche; sin commitear.
