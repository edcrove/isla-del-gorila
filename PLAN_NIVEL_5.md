# Plan del nivel 5 — El bosque templado

Fecha: 6 de diciembre de 2026. Sale del documento de Ed "Nivel 3 y 4": bosque templado; alce, coyote y búho; jefe final un oso pardo; arma secundaria un hacha. El 6/12 Ed cambió el coyote por un jabalí.

Este documento es un plan. No hay código, modelos ni recursos bajados. El arte concepto va a `arte-concepto/nivel-5/`. Lo que el pedido no dice (entrada, salida, balas de cada animal, ataques del jefe) va como propuesta simple marcada **[Decide Ed]**, a la espera de su OK.

## Dónde estamos

| Qué | Estado |
|---|---|
| Pedido de Ed (bioma, animales, jefe, arma) | Dado en su documento "Nivel 3 y 4" |
| Recorrido y zonas | Propuesto en este documento |
| Arte concepto: mapa, estética, animales y jefe | Primeras referencias de codex (6/12), para tener una idea: `arte-concepto/nivel-5/hoja-1-mapa.jpg`, `hoja-2-estetica.jpg`, `hoja-3-animales.jpg`. Sin protagonistas. Rumbo aprobado por Ed el 6/12 |
| Protagonistas, vistas para Tripo, salida | Sin empezar |
| Código, modelos, sonidos | Sin empezar; va después del nivel 4 |

## Diseño

### Las reglas que se heredan

- Mismo objetivo que los niveles 1 a 4: cruzar, vencer al jefe, agarrar el tesoro y escapar.
- **Entrada** [Decide Ed]: solo desde el globo del nivel 4, que baja en un prado al borde del bosque. Se guarda al llegar; el menú "Continuar" lleva al bosque; morir en el bosque vuelve a su inicio.
- **Daño** (de `scripts/reglas.gd`): un tiro de escopeta saca 2 medios tiros, el hacha 1 (como el machete). "3 balas" es vida 6, "2 balas" vida 4, "1 bala" vida 2.
- Corazones, balas y cajas de balas: como en los otros niveles (3 corazones, 5 balas al empezar, 15 como máximo).

### Recorrido: 7 zonas

Unos 400 m. La dificultad viene de los animales, de la niebla que acorta la vista y de la trepada junto a la cascada.

| # | Zona | Qué hay | Animales | Vale de la isla, la montaña o la sabana |
|---|---|---|---|---|
| 1 | Prado de llegada | Pasto alto con flores, un cerco de madera, una cabaña de guardabosques cerrada, el globo que se va. Caja de balas y corazón | Ninguno | Orilla con el barco, pista del helicóptero |
| 2 | Bosque de pinos y hayas | Troncos altos, helechos, hojas de otoño en el suelo; el sendero tiene marcas pintadas en los árboles | Piara de 3 jabalíes hozando junto al sendero | Bosque con lobos, pastizal con hienas |
| 3 | Arroyo y pantano | Arroyo ancho y poco hondo con un dique de castores que se cruza caminando y un puente de troncos | 2 alces pastando en el agua | Río con el cocodrilo, aguada con hipopótamos |
| 4 | Bosque viejo con niebla | Árboles caídos cubiertos de musgo, troncos huecos, niebla baja | 2 búhos en las ramas | Cubil de hienas, cornisa con cabras |
| 5 | Cascada | Se trepa por las rocas junto a una cascada (reusa la escalada de la montaña); arriba, un claro de rocas | 2 jabalíes y 1 búho | Pared de escalada con el águila, kopje de los leones |
| 6 | Claro del oso | Claro junto al río frente a la boca de una cueva, con troncos caídos, rocas y una colmena en un árbol hueco | El oso pardo | Claro del gorila, cima del yeti, baobab del elefante |
| 7 | Tesoro y salida | El cofre aparece en la boca de la cueva; la salida espera en el muelle del lago | Ninguno | Barco, helicóptero, 4x4, globo |

**Hora del día** [Decide Ed]: amanecer de otoño, con niebla baja, rayos de sol entre los árboles y hojas rojas y amarillas. Separa el nivel del mediodía del desierto y le da a los búhos su luz. La alternativa es una tarde nublada de verde intenso.

**Sin antorchas** (regla de Ed, 7/12): es de día, así que no van antorchas ni postes con luz de señal. El camino se marca con las marcas pintadas en los árboles, mojones de piedra y carteles de madera; en el muelle del hidroavión, una bandera.

### Animales

Mismo ciclo que los animales de los otros niveles (`animal.gd`): ve al jugador, avisa, ataca, retrocede. Los animales no salen de su zona.

| Animal | Reemplaza a | Vida [Decide Ed] | Cuántos y dónde | Cómo se comporta | Aviso | Si pega | Puntos |
|---|---|---|---|---|---|---|---|
| Jabalí | Lobo, hiena | 4 (2 balas) | 3 en el bosque, 2 arriba de la cascada | En piara: hozan en el suelo entre los helechos. Si el jugador se acerca a menos de 10 m, embisten de a uno, cortos y rápidos, con los colmillos: pasan de largo, frenan, se dan vuelta y vuelven. Si cae uno, los demás se enojan y embisten seguido | Gruñe, eriza el lomo y escarba con una pata, 0,6 s | Un corazón y un empujón | 5 |
| Alce | Cabra, hipopótamo | 6 (3 balas) | 2 en el arroyo | Pasta tranquilo en el agua. Si el jugador se acerca a menos de 8 m, baja las astas y embiste derecho, como la cabra montés, pero más pesado y más lejos | Bufa y sacude las astas, 1 s | Un corazón y un empujón fuerte | 10 |
| Búho | Águila, buitre | 1 (1 bala) | 2 en el bosque viejo, 1 en la cascada | Como el águila (`aguila.gd`), pero sin volar en círculos: espera posado en una rama, quieto, y se larga en picada silenciosa cuando el jugador pasa por debajo | Gira la cabeza y abre los ojos amarillos; un ulular corto, 0,8 s | Un corazón | 2 |

### El jefe: el oso pardo

Hereda la pelea del gorila, del yeti, del elefante y del rinoceronte: zona circular, se despierta al entrar (sale de la cueva), barra de vida, vuelve a la cueva si el jugador se va. Vida 90 (45 tiros; meta de la sección "Dificultad", subía de 50), 100 puntos, a ajustar probando. Todo **[Decide Ed]**: el pedido solo dice "oso pardo".

| Ataque | Cómo es | Aviso | Cómo se esquiva | Si pega |
|---|---|---|---|---|
| Carga | Corre en cuatro patas hacia el jugador y frena al llegar | Baja la cabeza y resopla, 0,8 s | Saliendo de su camino a último momento | Un corazón y un empujón |
| Zarpazo (de cerca) | Se para en dos patas y tira dos zarpazos | Se para y ruge, 1 s | Alejándose a más de 3 m | Un corazón cada uno |
| Tronco o roca | Arranca un tronco o una roca del claro y la tira en arco, como los cocos del gorila | La levanta sobre la cabeza 0,8 s; la sombra marca dónde cae | Corriéndose de costado | Un corazón |

**Fases**

| Fase | Vida | Qué cambia |
|---|---|---|
| 1 | 100 % a 50 % | Carga y tronco, con 3 s de pausa |
| 2 | Menos de 50 % | Ruge parado y golpea el suelo: suma un **pisotón** que hace temblar el claro y tira al jugador al piso si está a menos de 5 m. La pausa baja a 1,5 s |

- Los troncos caídos y las rocas son la cobertura. Si se acaban, la cueva tiene más.
- Código: `scripts/oso.gd` sobre la base de `gorila.gd` (cuerpo y ataques por código) y de los proyectiles del yeti.

### La salida: el hidroavión [Decide Ed]

1. Al caer el oso aparece el cofre en la boca de la cueva.
2. Con el tesoro, el hidroavión amarrado al muelle del lago arranca el motor.
3. Subir termina el nivel: despega sobre el lago entre la niebla, la cámara lo sigue, y sale el cartel "¡Ganaste!". El mismo hidroavión amerriza en el fiordo del nivel 6.
4. Hidroavión chico de un motor, con flotadores, pintado de rojo y blanco, sin logos.
5. Código: `scripts/hidroavion.gd`, copiado de `helicoptero.gd`.

Alternativa: una canoa que baja por el río. El hidroavión conecta mejor con el nivel 6 (`PLAN_NIVEL_6.md`).

### Arma secundaria: el hacha

Hacha de leñador de mango largo de madera y cabeza de acero. Hace lo mismo que el machete: misma animación, mismo golpe y alcance, otro modelo **[Decide Ed]**: un golpe más lento y más fuerte (2 medios tiros) sería la variante, con animación nueva.

### Ropa de bosque de los protagonistas

Mismo cuerpo y cara que en los otros niveles; cambia la ropa [Decide Ed]: camisa de franela a cuadros (verde y roja) sobre una remera, chaleco acolchado, gorro de lana. El pantalón cargo, las botas y la mochila de siempre. Regla de siempre: primero la forma en gris validada por Ed, después las texturas.

## Dificultad

Pedido de Ed (7/12): cada nivel más difícil que el anterior. Las metas de este nivel salen de la tabla de la auditoría del 7/12 (`AUDITORIA_JUEGO_2026-12-07.md`), que mide los niveles 1 y 2 y fija una subida pareja para los siguientes. Los corazones del camino y cuántos atacan a la vez siguen siendo ajustes del jugador: no se tocan por nivel.

| Medida | Nivel 1 isla (medido) | Nivel 2 montaña (medido) | Nivel 3 sabana (medido el 7/12, en armado) | Nivel 4 desierto (meta) | Nivel 5 bosque (meta) |
|---|---|---|---|---|---|
| Animales en el camino | 25 (10 de vida 1) | 15 | 14 | 15 a 18 | 18 a 20 |
| Tiros que hacen falta / balas tiradas en el camino | 40 / 68 (0,59) | 27 / 30 (0,90) | 28 / 24 (1,17) | 1,2 a 1,4 | 1,3 a 1,5 |
| Rapidez del que persigue más rápido (m/s; el jugador corre a 8) | 6,0 (pantera) | 6,5 (lobo) | 6,8 (hiena) | 7,0 | 7,2 |
| Aviso más corto antes de morder (s) | 0,40 (serpiente) | 0,40 (lobo) | 0,35 (hiena) | 0,33 | 0,30 |
| Vida del jefe (medios tiros) | 40 | 50 | 70 | 80 | 90 |
| Ataques distintos del jefe | 5 | 6 | 4 (5 con la embestida de la fase 2) | 6 | 7 |
| Corazón nuevo en la pelea final, cada | 15 s | 25 s | 30 s | 35 s | 40 s |
| Golpes que recibe el bot torpe (promedio) | 3 | 4,7 | 25 (muy por encima de la curva: meta 6 a 8) | 8 a 10 | 10 a 12 |
| El bot de siempre gana | Sí | Sí | Sí | Sí | Sí |

Cómo se mide:

- "Bot torpe": el bot de siempre (`pruebas/bot.gd`) jugando como un chico: tarda 1,6 s en reaccionar a cada animal, tira cada 1,4 s y erra la mitad de los tiros. No muere: cada golpe se anota y se le devuelven los corazones. Promedio de 6 semillas. La herramienta está en `.medir/auditoria/medidor.gd`.
- La relación tiros / balas es la que más pesa: por encima de 1 hay que terminar algunos animales con el arma de mano. Con todo en una sola manada sin balas cerca, el bot torpe pasa de 0 a 10 golpes de golpe; conviene repartir las balas antes de cada encuentro, como en la montaña.
- El bot de siempre tiene que seguir ganando el nivel. Si pierde, se baja primero la cantidad de animales, después la rapidez.

Para este nivel: cumplir su columna. Jabalí a 7,2 m/s en piara (embisten de a uno); alce con vida 6; oso con vida 90 y el pisotón de la fase 2. Lo que más lo separa del anterior tiene que ser lo propio del nivel, no solo números más altos.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed. De a una, y después de cerrar el nivel 4.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Arte concepto: OK de Ed al mapa y la estética; después vistas de los animales, el oso, el hidroavión y el hacha | Codex | 3 |
| 1 | Bosque recorrible: terreno de las 7 zonas, llegada en el globo, guardado, "Continuar" (`scripts/bosque.gd` sobre la base de `montana.gd`) | Mapa aprobado | 6 |
| 2 | Jabalíes en piara (sobre el lobo y la embestida de la cabra) | Modelo Tripo (4 vistas) | 3 |
| 3 | Arroyo, dique y alces | Modelo Tripo | 5 |
| 4 | Búhos (sobre `aguila.gd`) y cascada con escalada | Modelo Tripo o Sketchfab; escalada de la montaña | 4 |
| 5 | Oso con sus ataques y dos fases | Modelo Tripo | 7 |
| 6 | Tesoro e hidroavión | Oso (etapa 5); modelo del hidroavión | 3 |
| 7a | Vegetación y suelo: pinos, hayas de otoño, helechos, musgo, hojas, agua | Texturas y modelos | 5 |
| 7b | Ambiente: amanecer con niebla, rayos de sol, hojas que caen, sonidos | Nada | 4 |
| 8 | Ropa de bosque de los dos (Tripo) | Ficha aprobada | Sin estimar |
| 9 | Hacha | Ficha aprobada | 1 |

Total sin la ropa: unas 41 horas de sesión.

## Recursos

Sin buscar ni bajar. Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los animales y el oso van por Tripo desde 4 vistas de codex (skill `personaje-tripo`); Sketchfab queda de reserva.

| Para | Camino principal | Reserva |
|---|---|---|
| Jabalí, alce, búho, oso pardo | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Hidroavión | Tripo desde 4 vistas, o Sketchfab ("seaplane", CC-BY) | Armado por código |
| Pinos, hayas, helechos, troncos | Los pinos de la montaña; Poly Haven o Sketchfab (CC0/CC-BY) | Armados por código |
| Hojas de otoño, musgo, barro | Poly Haven o ambientCG (CC0), a 2048 px | Ruido en el sombreador del suelo |
| Gruñido del jabalí, bramido del alce, ulular del búho, rugido del oso, motor del hidroavión, ambiente del bosque | NPS Sound Gallery (dominio público), BigSoundBank (CC0) | freesound CC0 |

## Pruebas

| Etapa | Comprobaciones |
|---|---|
| 1 | Se llega desde el globo; se guarda; "Continuar" abre el bosque; morir vuelve al prado; el jugador no sale del recorrido; la escalada de la cascada funciona |
| 2 | El jabalí avisa antes de embestir y no embiste hasta los 10 m; pasa de largo y vuelve; cada jabalí muere con 2 tiros y con 4 golpes de hacha |
| 3 | El alce no embiste hasta los 8 m; avisa antes; muere con 3 tiros |
| 4 | El búho espera posado y baja cuando el jugador pasa debajo; muere con un tiro |
| 5 | Despierta al entrar; avisa antes de cada ataque; pasa a la fase 2 con menos de la mitad; el pisotón tira al piso a menos de 5 m; muere con la vida 90; vuelve a la cueva si el jugador se va |
| 6 | El cofre aparece al caer el oso; el hidroavión avisa si falta el tesoro; subir termina la partida y anota el récord |

Más el bot (`pruebas/bot.gd`), que tiene que ganar los cinco niveles seguidos.

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Rumbo del arte: mapa y estética de `arte-concepto/nivel-5/` | **Aprobado por Ed el 6/12** |
| 2 | Entrada | Desde el globo del nivel 4 |
| 3 | Hora del día | Amanecer de otoño con niebla |
| 4 | Vida de cada animal | Jabalí 2 balas, alce 3, búho 1 |
| 5 | Ataques del oso | Carga, zarpazo y tronco; pisotón en la fase 2 |
| 6 | Salida | Hidroavión en el lago, como animación |
| 7 | Hacha | Igual que el machete (misma animación) |
| 8 | Ropa de bosque | Camisa de franela a cuadros, chaleco y gorro de lana |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo: los protagonistas van como "un varón joven" y "una mujer joven", con recortes sin texto.
- No se toca el código del juego hasta que Ed apruebe el plan.
