# Plan del nivel 4 — El desierto

Fecha: 6 de diciembre de 2026. Sale del documento de Ed "Nivel 3 y 4": desierto; caracal, escorpión y buitre; jefe final un rinoceronte; arma secundaria una cimitarra.

Este documento es un plan. No hay código, modelos ni recursos bajados. El arte concepto va a `arte-concepto/nivel-4/`. Lo que el pedido no dice (entrada, salida, balas de cada animal, ataques del jefe) va como propuesta simple marcada **[Decide Ed]**, a la espera de su OK.

## Dónde estamos

| Qué | Estado |
|---|---|
| Pedido de Ed (bioma, animales, jefe, arma) | Dado en su documento "Nivel 3 y 4" |
| Recorrido y zonas | Propuesto en este documento |
| Arte concepto: mapa, estética, animales y jefe | Primeras referencias de codex (6/12), para tener una idea: `arte-concepto/nivel-4/hoja-1-mapa.jpg`, `hoja-2-estetica.jpg`, `hoja-3-animales.jpg`. Sin protagonistas. Rumbo aprobado por Ed el 6/12 |
| Protagonistas, vistas para Tripo, salida | Sin empezar |
| Código, modelos, sonidos | Sin empezar; va después del nivel 3 |

## Diseño

### Las reglas que se heredan

- Mismo objetivo que los niveles 1 a 3: cruzar, vencer al jefe, agarrar el tesoro y escapar.
- **Entrada** [Decide Ed]: solo desde el 4x4 de safari del nivel 3, que llega por una pista de tierra hasta el campamento al borde del desierto. Se guarda al llegar; el menú "Continuar" lleva al desierto; morir en el desierto vuelve a su inicio.
- **Daño** (de `scripts/reglas.gd`): un tiro de escopeta saca 2 medios tiros, la cimitarra 1 (como el machete). "2 balas" es vida 4; "1 bala" es vida 2.
- Corazones, balas y cajas de balas: como en los otros niveles (3 corazones, 5 balas al empezar, 15 como máximo).

### Recorrido: 7 zonas

Unos 400 m, como la montaña y la sabana. La dificultad viene de los animales, de la arena blanda en las dunas y de la trepada del cañón.

| # | Zona | Qué hay | Animales | Vale de la isla, la montaña o la sabana |
|---|---|---|---|---|
| 1 | Campamento al borde del desierto | Pista de tierra que se vuelve arena, una carpa, bidones, el 4x4 que se va. Caja de balas y corazón | Ninguno | Orilla con el barco, pista del helicóptero |
| 2 | Mar de dunas | Dunas rojas altas con cresta afilada; el sendero va por los valles entre dunas, marcado con estacas | 2 caracales que saltan desde la cresta | Bosque con lobos, pastizal con hienas |
| 3 | Oasis | Charca verde rodeada de palmeras datileras, algunas secas; un pozo de piedra | 2 buitres en las palmeras secas | Río con el cocodrilo, aguada con hipopótamos |
| 4 | Cañón seco | Desfiladero angosto de roca roja con piedras planas sueltas en el piso | 4 escorpiones escondidos bajo las piedras | Cornisa con cabras, cubil de hienas |
| 5 | Pared del cañón | Se trepa a una meseta (reusa la escalada de la montaña); arriba, rocas con forma de hongo | 1 caracal en la meseta, 1 buitre sobre la pared | Pared de escalada con el águila, kopje de los leones |
| 6 | Salar del rinoceronte | Lecho seco de un lago, blanco y agrietado, con árboles muertos negros y rocas sueltas | El rinoceronte | Claro del gorila, cima del yeti, baobab del elefante |
| 7 | Tesoro y salida | El cofre aparece en el centro del salar; la salida espera en el borde | Ninguno | Barco, helicóptero, 4x4 |

**Hora del día** [Decide Ed]: mediodía, con el sol alto y blanco, sombras cortas y el aire que tiembla con el calor. Separa el nivel del atardecer de la sabana. Si Ed prefiere otra, la alternativa es el amanecer, con las dunas rosadas.

**Sin antorchas** (regla de Ed, 7/12): es de día, así que no van antorchas ni postes con luz de señal. El camino se marca con estacas de madera, mojones de piedra y, en el campamento y el globo, banderas o carteles.

### Animales

Mismo ciclo que los animales de los otros niveles (`animal.gd`): ve al jugador, avisa, ataca, retrocede. Los animales no salen de su zona.

| Animal | Reemplaza a | Vida [Decide Ed] | Cuántos y dónde | Cómo se comporta | Aviso | Si pega | Puntos |
|---|---|---|---|---|---|---|---|
| Caracal | Pantera, leona | 4 (2 balas) | 2 en las dunas, 1 en la meseta | Felino chico y muy saltador: espera echado en la cresta de una duna o de una roca y salta desde arriba, de hasta 4 m de alto. Después del zarpazo se aleja corriendo y vuelve a subir | Sacude las orejas negras con pincel y bufa, 0,8 s | Un corazón y un empujón | 10 |
| Escorpión | Serpiente | 2 (1 bala) | 4 en el cañón | Grande para el juego (unos 60 cm) **[Decide Ed]**. Escondido bajo una piedra plana; si el jugador pasa a menos de 3 m, sale y lo persigue unos metros. Lento pero difícil de ver | La piedra tiembla y se oye el roce de las patas; levanta la cola 0,6 s | Un corazón | 2 |
| Buitre | Águila | 1 (1 bala) | 2 en el oasis, 1 sobre la pared | Como el águila de la montaña (`aguila.gd`): vuela en círculos, baja en picada, pega y vuelve a subir. Los del oasis arrancan posados en las palmeras secas | Graznido ronco y alas abiertas, 0,8 s | Un corazón | 2 |

### El jefe: el rinoceronte

Hereda la pelea del gorila, del yeti y del elefante: zona circular, se despierta al entrar, barra de vida, se calma si el jugador se va. Vida 80 (40 tiros; meta de la sección "Dificultad", subía de 40), 100 puntos, a ajustar probando. Todo **[Decide Ed]**: el pedido solo dice "rinoceronte".

| Ataque | Cómo es | Aviso | Cómo se esquiva | Si pega |
|---|---|---|---|---|
| Embestida | Carga en línea recta por el salar. Si choca contra un árbol muerto o una roca, queda aturdido 3 s: es el momento de pegarle | Escarba el suelo con una pata y resopla, 1 s | Saliendo de su camino; mejor con una roca detrás | Un corazón y un empujón fuerte |
| Cornada (de cerca) | Levanta la cabeza de golpe con el cuerno | Baja la cabeza | Alejándose a más de 3 m | Un corazón |
| Piedras | Clava el cuerno en el suelo y tira piedras y sal en abanico | Mete el cuerno en la tierra 0,8 s | Corriéndose de costado | Un corazón |

**Fases**

| Fase | Vida | Qué cambia |
|---|---|---|
| 1 | 100 % a 50 % | Embestida y piedras, con 3 s de pausa |
| 2 | Menos de 50 % | Brama y levanta polvo. Las embestidas vienen de a dos seguidas, el aturdido baja a 2 s y la pausa a 1,5 s |

- Los árboles muertos y las rocas son la cobertura y la trampa: hacer que choque es la jugada a aprender. Un árbol chocado se rompe; si se acaban, aparecen rocas nuevas.
- Código: `scripts/rinoceronte.gd` sobre la base del elefante (embestida) y de los proyectiles del yeti (piedras).

### La salida: el globo aerostático [Decide Ed]

1. Al caer el rinoceronte aparece el cofre en el centro del salar.
2. Con el tesoro, el globo amarrado en el borde del salar prende el quemador.
3. Subir a la canasta termina el nivel: el globo sube despacio sobre las dunas, la cámara lo sigue, y sale el cartel "¡Ganaste!".
4. Globo de colores cálidos (rayas rojas y arena), canasta de mimbre, sin logos.
5. Código: `scripts/globo.gd`, copiado de `helicoptero.gd` (zona de subida, aviso si falta el tesoro, salida animada).

Alternativa: una avioneta en una pista de tierra, que reusa casi todo del helicóptero. El globo se ve más distinto y deja al jugador en el nivel 5 bajando en un prado.

### Arma secundaria: la cimitarra

Sable de hoja curva y ancha, de un solo filo, con guarda simple y mango de cuero. Hace lo mismo que el machete y la panga: misma animación, mismo golpe y alcance, otro modelo.

### Ropa de desierto de los protagonistas

Mismo cuerpo y cara que en los otros niveles; cambia la ropa, como en la montaña y la sabana [Decide Ed]: camisa liviana de manga larga color arena, pañuelo grande al cuello que se puede subir sobre la boca, sombrero de ala ancha o gorra con cubrenuca, anteojos de sol sobre la frente. El pantalón cargo, las botas y la mochila de siempre. Regla de siempre: primero la forma en gris validada por Ed, después las texturas.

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

Para este nivel: cumplir su columna. Caracal a 7 m/s con aviso de 0,33 s; escorpión escondido (aviso corto pero lento); rinoceronte con vida 80 y la embestida doble de la fase 2. Lo que más lo separa del anterior tiene que ser lo propio del nivel, no solo números más altos.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed. De a una, y después de cerrar el nivel 3.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Arte concepto: OK de Ed al mapa y la estética; después vistas de los animales, el jefe, el globo y la cimitarra | Codex | 3 |
| 1 | Desierto recorrible: terreno de las 7 zonas, llegada en el 4x4, guardado, "Continuar" (`scripts/desierto.gd` sobre la base de `montana.gd`) | Mapa aprobado | 6 |
| 2 | Caracales | Modelo Tripo (4 vistas) | 4 |
| 3 | Buitres (sobre `aguila.gd`) | Modelo Tripo o Sketchfab | 2 |
| 4 | Cañón, escorpiones y pared del cañón | Modelo Tripo; escalada de la montaña | 5 |
| 5 | Rinoceronte con sus tres ataques y dos fases | Modelo Tripo | 7 |
| 6 | Tesoro y globo | Rinoceronte (etapa 5); modelo del globo | 3 |
| 7a | Suelo y vegetación: dunas, sal agrietada, roca roja, palmeras, árboles muertos | Texturas y modelos | 5 |
| 7b | Ambiente: sol de mediodía, aire que tiembla, arena que vuela en las crestas, sonidos | Nada | 4 |
| 8 | Ropa de desierto de los dos (Tripo) | Ficha aprobada | Sin estimar |
| 9 | Cimitarra | Ficha aprobada | 1 |

Total sin la ropa: unas 40 horas de sesión.

## Recursos

Sin buscar ni bajar. Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los animales y el rinoceronte van por Tripo desde 4 vistas de codex (skill `personaje-tripo`); Sketchfab queda de reserva.

| Para | Camino principal | Reserva |
|---|---|---|
| Caracal, escorpión, buitre, rinoceronte | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Globo | Tripo desde 4 vistas, o armado por código (esfera estirada y canasta) | Sketchfab, CC-BY |
| Palmeras, árboles muertos, rocas | Sketchfab o Poly Haven (CC0/CC-BY) | Armados por código |
| Arena, sal agrietada, roca roja | Poly Haven o ambientCG (CC0), a 2048 px | Ruido en el sombreador del suelo |
| Bufido del caracal, graznido del buitre, resoplido del rinoceronte, quemador del globo, viento del desierto | NPS Sound Gallery (dominio público), BigSoundBank (CC0) | freesound CC0 |

## Pruebas

| Etapa | Comprobaciones |
|---|---|
| 1 | Se llega desde el 4x4; se guarda; "Continuar" abre el desierto; morir vuelve al campamento; el jugador no sale del recorrido; la escalada del cañón funciona |
| 2 | El caracal salta desde arriba y avisa antes; muere con 3 tiros y con 6 golpes de cimitarra (antes 2 y 4; decisión de Ed del 17/12); no sale de su zona |
| 3 | El buitre baja en picada y vuelve a subir; muere con 2 tiros (antes 1) |
| 4 | El escorpión no sale hasta los 3 m; avisa antes de picar; muere con 2 tiros (antes 1) |
| 5 | Despierta al entrar; la embestida contra un árbol o una roca lo aturde; pasa a la fase 2 con menos de la mitad; muere con la vida 80; se calma si el jugador se va |
| 6 | El cofre aparece al caer el rinoceronte; el globo avisa si falta el tesoro; subir termina el nivel |

Más el bot (`pruebas/bot.gd`), que tiene que ganar los cuatro niveles seguidos.

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Rumbo del arte: mapa y estética de `arte-concepto/nivel-4/` | **Aprobado por Ed el 6/12** |
| 2 | Entrada | Desde el 4x4 del nivel 3 |
| 3 | Hora del día | Mediodía |
| 4 | Vida de cada animal | Caracal 2 balas, escorpión 1, buitre 1 |
| 5 | Tamaño del escorpión | Grande para el juego, unos 60 cm |
| 6 | Ataques del rinoceronte | Embestida que lo aturde si choca, cornada y piedras |
| 7 | Salida | Globo aerostático, como animación |
| 8 | Ropa de desierto | Camisa arena, pañuelo grande y sombrero |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo: los protagonistas van como "un varón joven" y "una mujer joven", con recortes sin texto.
- No se toca el código del juego hasta que Ed apruebe el plan.
