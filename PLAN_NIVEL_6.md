# Plan del nivel 6 — El Ártico

Fecha: 7 de diciembre de 2026. Sale de las ideas para tres niveles más que Ed pidió el 6/12 y aprobó pasar a plan el 7/12: mar helado con fiordo y témpanos, de noche con aurora boreal; zorro ártico, buey almizclero y págalo; jefe final una morsa gigante; arma secundaria un arpón corto.

Este documento es un plan. No hay código, modelos ni recursos bajados. El arte concepto va a `arte-concepto/nivel-6/`. Todo lo que no salió de Ed va como propuesta simple marcada **[Decide Ed]**, a la espera de su OK.

## Dónde estamos

| Qué | Estado |
|---|---|
| Idea (bioma, animales, jefe, arma) | Propuesta el 6/12; Ed pidió referencias y plan |
| Recorrido y zonas | Propuesto en este documento |
| Arte concepto: mapa, estética, animales y ropa | Primeras referencias de codex (6/12): `arte-concepto/nivel-6/hoja-1-mapa.jpg`, `hoja-2-estetica.jpg`, `hoja-3-animales.jpg`, `hoja-4-ropa.jpg`. Rumbo sin aprobar |
| Vistas para Tripo, salida | Sin empezar |
| Código, modelos, sonidos | Sin empezar; va después del nivel 5 |

## Diseño

### Las reglas que se heredan

- Mismo objetivo que los niveles 1 a 5: cruzar, vencer al jefe, agarrar el tesoro y escapar.
- **Entrada** [Decide Ed]: el hidroavión del nivel 5 amerriza en el fiordo y amarra en un muelle de madera. Se guarda al llegar; el menú "Continuar" lleva al Ártico; morir vuelve al muelle.
- **Daño** (de `scripts/reglas.gd`): un tiro de escopeta saca 2 medios tiros, el arpón 1 (como el machete). "2 balas" es vida 4; "1 bala" es vida 2.
- Corazones, balas y cajas de balas: como en los otros niveles (3 corazones, 5 balas al empezar, 15 como máximo).

### Recorrido: 7 zonas

Unos 400 m, como los niveles anteriores. La dificultad viene de los animales, de los saltos entre témpanos y del hielo fino.

| # | Zona | Qué hay | Animales | Vale de otros niveles |
|---|---|---|---|---|
| 1 | Fiordo | Acantilados oscuros con nieve, muelle de madera, el hidroavión. Caja de balas y corazón | Ninguno | Orilla con el barco, campamento del 4x4 |
| 2 | Costa de témpanos | Placas de hielo planas separadas por agua negra; el camino salta de una a otra. Los témpanos se mecen un poco al pisarlos | 4 zorros árticos | Mar de dunas con caracales |
| 3 | Tundra | Llanura nevada con rocas bajas y musgo | Manada de 6 bueyes almizcleros | Pastizal con hienas, arroyo con alces |
| 4 | Bahía de hielo fino | Hielo azul con grietas blancas y algunos agujeros. **Lo nuevo:** el hielo fino se raja si el jugador se queda quieto más de 1,5 s y se rompe a los 3 s | 4 págalos en picada (dos parejas) | Cañón con escorpiones |
| 5 | Acantilado de hielo | Se trepa una pared de hielo azul (reusa la escalada de la montaña); arriba, la boca de una cueva de hielo | 2 zorros árticos en la cueva, 2 págalos sobre la pared | Pared del cañón, cascada |
| 6 | Bahía de la morsa | Placa de hielo grande y plana con agujeros de agua negra | La morsa gigante | Salar del rinoceronte, cueva del oso |
| 7 | Tesoro y salida | El cofre aparece sobre el hielo; el trineo de perros espera al borde | Ninguno | Globo, hidroavión |

**Hora del día** [Decide Ed]: noche despejada con aurora boreal verde y violeta, luz de luna azul sobre la nieve. Es el primer nivel de noche: el camino tiene que leerse igual. La alternativa es el sol bajo de mediodía polar, rosado y largo.

**Luz de noche**: como es de noche, el camino puede llevar faroles de aceite en el muelle y en el trineo, y la linterna de cabeza de los protagonistas. Nada de antorchas en el hielo abierto: la aurora y la luna alcanzan.

**Agua helada**: caer al agua no mata. Saca un corazón y deja al jugador en el último témpano firme, como las caídas de la montaña.

### Animales

Mismo ciclo que los animales de los otros niveles (`animal.gd`): ve al jugador, avisa, ataca, retrocede. Los animales no salen de su zona.

| Animal | Reemplaza a | Vida [Decide Ed] | Cuántos y dónde | Cómo se comporta | Aviso | Si pega | Puntos |
|---|---|---|---|---|---|---|---|
| Zorro ártico | Lobo, jabalí | 2 (1 bala) | 4 en los témpanos, 2 en la cueva | Chico, blanco y muy rápido: se confunde con la nieve. Corre, muerde y escapa a esconderse detrás de una roca o un bloque de hielo, y vuelve | Orejas atrás y un chillido agudo, 0,3 s | Un corazón | 5 |
| Buey almizclero | Alce, hipopótamo | 6 (3 balas) | 6 en la tundra | En manada: forman una fila con los cuernos hacia afuera. Si el jugador se acerca a menos de 12 m, embisten de a dos, en línea, y vuelven a la fila | Bajan la cabeza y frotan el cuerno contra la pata, 1 s | Un corazón y un empujón fuerte | 10 |
| Págalo | Águila, buitre, búho | 1 (1 bala) | 4 en la bahía, 2 sobre la pared | Como el águila (`aguila.gd`), pero de a dos: uno baja en picada de frente y el otro desde atrás 1 s después. Sobre el hielo fino obligan a moverse | Graznido chillón, 0,6 s | Un corazón | 3 |

### El jefe: la morsa gigante

Hereda la pelea de los jefes anteriores: zona circular, se despierta al entrar (sale del agua), barra de vida, vuelve al agua si el jugador se va. Vida 100 (50 tiros; meta de la sección "Dificultad"), 100 puntos, a ajustar probando. Todo **[Decide Ed]**.

| Ataque | Cómo es | Aviso | Cómo se esquiva | Si pega |
|---|---|---|---|---|
| Arrastre | Se lanza de panza y se desliza por el hielo hacia el jugador | Se echa hacia atrás y brama, 1 s | Saliendo de su camino | Un corazón y un empujón |
| Colmillazo (de cerca) | Levanta la cabeza y baja los colmillos de golpe | Abre la boca y muestra los colmillos | Alejándose a más de 3 m | Un corazón |
| Rompehielo | Se para sobre las aletas y clava los colmillos en el hielo: la placa donde está el jugador se raja y se hunde | El hielo bajo el jugador se pone blanco y cruje, 1 s | Saltando a otra placa | Cae al agua: un corazón y vuelve a una placa firme |
| Zambullida | Se mete en un agujero y sale por otro, cerca del jugador | Burbujas en el agujero por el que va a salir, 1 s | Alejándose de los agujeros con burbujas | Un corazón y un empujón |

**Fases**

| Fase | Vida | Qué cambia |
|---|---|---|
| 1 | 100 % a 50 % | Arrastre y rompehielo, con 3 s de pausa |
| 2 | Menos de 50 % | Brama y golpea el hielo: suma la zambullida y una **ola de agua helada** que barre el claro desde un agujero (aviso: el agua sube en el borde, 1 s; se esquiva subiéndose a un bloque alto). La pausa baja a 1,5 s |

- El hielo es la trampa: cada rompehielo deja menos placas firmes. Si quedan pocas, se congelan placas nuevas.
- Código: `scripts/morsa.gd` sobre la base del gorila (cuerpo por código) y de los agujeros como puntos de salida.

### La salida: el trineo de perros [Decide Ed]

1. Al caer la morsa aparece el cofre en el centro de la bahía.
2. Con el tesoro, los seis huskies del trineo se paran y ladran.
3. Subir termina el nivel: el trineo sale por la nieve hacia el horizonte con la aurora, la cámara lo sigue, y sale el cartel "¡Ganaste!".
4. Trineo de madera con faroles, perros grises y blancos, sin logos.
5. Código: `scripts/trineo.gd`, copiado de `helicoptero.gd`. Los perros, por código o un modelo Tripo animado al trote.

Alternativa: un rompehielos que llega por el fiordo. El trineo se ve más distinto y deja al jugador en un puerto donde toma el barco al nivel 7.

### Arma secundaria: el arpón corto

Arpón de mano con mango de madera y punta de acero con soga enrollada. Hace lo mismo que el machete: misma animación, mismo golpe y alcance, otro modelo. Variante **[Decide Ed]**: estocada hacia adelante en vez de tajo, con algo más de alcance.

### Ropa ártica de los protagonistas

Mismo cuerpo y cara que en los otros niveles; cambia la ropa [Decide Ed], según `hoja-4-ropa.jpg`: parka de expedición con capucha de piel (naranja él, azul petróleo ella), sobrepantalón de nieve negro, botas de nieve, mitones, gorro de lana con antiparras. La mochila de siempre. Regla de siempre: primero la forma en gris validada por Ed, después las texturas.

## Dificultad

Pedido de Ed (7/12): cada nivel más difícil que el anterior. Las columnas de los niveles 6 a 8 siguen la subida pareja de la auditoría del 7/12 (`AUDITORIA_JUEGO_2026-12-07.md`), que llega hasta el 5. Son propuesta mía **[Decide Ed]**.

| Medida | Nivel 3 sabana (medido) | Nivel 4 (meta) | Nivel 5 (meta) | Nivel 6 Ártico (meta) | Nivel 7 volcán (meta) | Nivel 8 Amazonas (meta) |
|---|---|---|---|---|---|---|
| Animales en el camino | 14 | 15 a 18 | 18 a 20 | 18 a 20 | 20 a 22 | 20 a 24 |
| Tiros que hacen falta / balas tiradas | 1,17 | 1,2 a 1,4 | 1,3 a 1,5 | 1,4 a 1,6 | 1,5 a 1,7 | 1,5 a 1,8 |
| Rapidez del que persigue más rápido (m/s; el jugador corre a 8) | 6,8 | 7,0 | 7,2 | 7,4 | 7,5 | 7,6 |
| Aviso más corto antes de morder (s) | 0,35 | 0,33 | 0,30 | 0,30 | 0,28 | 0,25 |
| Vida del jefe (medios tiros) | 70 | 80 | 90 | 100 | 110 | 120 |
| Ataques distintos del jefe (con los de la fase 2) | 4 (5 con la fase 2) | 6 | 7 | 5 | 6 | 6 |
| Corazón nuevo en la pelea final, cada | 30 s | 35 s | 40 s | 45 s | 50 s | 55 s |
| Golpes que recibe el bot torpe (promedio) | 25 (meta 6 a 8) | 8 a 10 | 10 a 12 | 12 a 14 | 14 a 16 | 16 a 18 |
| El bot de siempre gana | Sí | Sí | Sí | Sí | Sí | Sí |

- La rapidez sube poco de ahora en más: el jugador corre a 8 m/s y nadie tiene que alcanzarlo en línea recta.
- La cantidad de ataques del jefe no sube en 6 a 8: lo que suma es la trampa propia de cada pelea (hielo que se rompe, veneno, emboscada desde arriba). Los planes 4 y 5 piden 6 y 7 ataques pero describen 3 y 4; conviene igualar esa fila cuando Ed decida.
- Cómo se mide: igual que en los planes 4 y 5 (bot torpe de `.medir/auditoria/medidor.gd`, promedio de 6 semillas; si el bot de siempre pierde, se baja primero la cantidad de animales, después la rapidez).

Para este nivel: zorro ártico a 7,4 m/s con aviso de 0,3 s; págalos de a dos sobre el hielo fino; morsa con vida 100. Lo que más lo separa del anterior es el piso: témpanos, hielo fino y el rompehielo.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed. De a una, y después de cerrar el nivel 5.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Arte concepto: OK de Ed al mapa y la estética; después vistas de los animales, la morsa, el trineo y el arpón | Codex | 3 |
| 1 | Ártico recorrible: terreno de las 7 zonas, llegada en el hidroavión, guardado, "Continuar" (`scripts/artico.gd` sobre la base de `montana.gd`); agua que saca un corazón | Mapa aprobado | 6 |
| 2 | Témpanos que se mecen y hielo fino que se rompe | Etapa 1 | 4 |
| 3 | Zorros árticos | Modelo Tripo (4 vistas) | 3 |
| 4 | Bueyes almizcleros en fila | Modelo Tripo | 4 |
| 5 | Págalos de a dos (sobre `aguila.gd`) y acantilado con escalada | Modelo Tripo o Sketchfab; escalada de la montaña | 4 |
| 6 | Morsa con sus ataques, agujeros y dos fases | Modelo Tripo | 8 |
| 7 | Tesoro y trineo | Morsa (etapa 6); modelos del trineo y los perros | 4 |
| 8a | Suelo y entorno: nieve, hielo azul, agua negra, acantilados, cueva de hielo | Texturas y modelos | 5 |
| 8b | Ambiente: noche, aurora que se mueve, luna, viento, crujidos del hielo | Nada | 4 |
| 9 | Ropa ártica de los dos (Tripo) | Ficha aprobada | Sin estimar |
| 10 | Arpón | Ficha aprobada | 1 |

Total sin la ropa: unas 46 horas de sesión.

## Recursos

Sin buscar ni bajar. Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los animales y la morsa van por Tripo desde 4 vistas de codex (skill `personaje-tripo`); Sketchfab queda de reserva. Los cuadrúpedos se mueven por código (Tripo text-to-motion no sirve en cuatro patas).

| Para | Camino principal | Reserva |
|---|---|---|
| Zorro ártico, buey almizclero, págalo, morsa | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Trineo y huskies | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Hielo, nieve, roca del fiordo | Poly Haven o ambientCG (CC0), a 2048 px | Ruido en el sombreador del suelo |
| Aurora boreal | Sombreador del cielo por código | Textura de cielo CC0 |
| Chillido del zorro, bramido de la morsa, graznido del págalo, ladridos, crujido del hielo, viento | NPS Sound Gallery (dominio público), BigSoundBank (CC0) | freesound CC0 |

## Pruebas

| Etapa | Comprobaciones |
|---|---|
| 1 | Se llega en el hidroavión; se guarda; "Continuar" abre el Ártico; morir vuelve al muelle; caer al agua saca un corazón y devuelve a un témpano firme |
| 2 | El hielo fino se raja a 1,5 s y se rompe a 3 s si el jugador está quieto; corriendo no se rompe |
| 3 | El zorro muerde y escapa; avisa antes; muere con un tiro |
| 4 | Los bueyes embisten de a dos y vuelven a la fila; mueren con 3 tiros |
| 5 | Los págalos bajan de a dos, el segundo 1 s después; mueren con un tiro |
| 6 | Despierta al entrar; el rompehielo hunde la placa del jugador; pasa a la fase 2 con menos de la mitad; muere con la vida 100; vuelve al agua si el jugador se va |
| 7 | El cofre aparece al caer la morsa; el trineo avisa si falta el tesoro; subir termina el nivel |

Más el bot (`pruebas/bot.gd`), que tiene que ganar los seis niveles seguidos.

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Rumbo del arte: `arte-concepto/nivel-6/` | Noche con aurora, hielo azul |
| 2 | Entrada | El hidroavión del nivel 5 amerriza en el fiordo |
| 3 | Vida y cantidad de animales | 6 zorros (1 bala), 6 bueyes (3), 6 págalos (1): 18 |
| 4 | Ataques de la morsa | Arrastre, colmillazo, rompehielo; en la fase 2, zambullida y ola |
| 5 | Salida | Trineo de perros, como animación |
| 6 | Ropa ártica | Parka con capucha de piel (naranja él, azul ella) |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo: los protagonistas van como "un varón joven" y "una mujer joven", con recortes sin texto.
- No se toca el código del juego hasta que Ed apruebe el plan.
