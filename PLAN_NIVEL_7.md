# Plan del nivel 7 — La isla volcánica

Fecha: 7 de diciembre de 2026. Sale de las ideas para tres niveles más que Ed pidió el 6/12 y aprobó pasar a plan el 7/12: isla volcánica de Indonesia con selva, ríos de lava y lluvia de ceniza, al atardecer; macaco, cobra escupidora y zorro volador; jefe final un dragón de Komodo; arma secundaria un parang.

Este documento es un plan. No hay código, modelos ni recursos bajados. El arte concepto va a `arte-concepto/nivel-7/`. Todo lo que no salió de Ed va como propuesta simple marcada **[Decide Ed]**, a la espera de su OK.

## Dónde estamos

| Qué | Estado |
|---|---|
| Idea (bioma, animales, jefe, arma) | Propuesta el 6/12; Ed pidió referencias y plan |
| Recorrido y zonas | Propuesto en este documento |
| Arte concepto: mapa, estética, animales y ropa | Primeras referencias de codex (6/12): `arte-concepto/nivel-7/hoja-1-mapa.jpg`, `hoja-2-estetica.jpg`, `hoja-3-animales.jpg`, `hoja-4-ropa.jpg`. Rumbo sin aprobar. En la escena de la selva el macaco lleva algo rojo que no se lee bien como caja de balas |
| Vistas para Tripo, salida | Sin empezar |
| Código, modelos, sonidos | Sin empezar; va después del nivel 6 |

## Diseño

### Las reglas que se heredan

- Mismo objetivo que los niveles 1 a 6: cruzar, vencer al jefe, agarrar el tesoro y escapar.
- **Entrada** [Decide Ed]: un barco pesquero indonesio de madera, con flotadores de bambú, deja al jugador en una playa de arena negra y se va. Se guarda al llegar; el menú "Continuar" lleva a la isla; morir vuelve a la playa.
- **Daño** (de `scripts/reglas.gd`): un tiro de escopeta saca 2 medios tiros, el parang 1 (como el machete). "2 balas" es vida 4; "1 bala" es vida 2.
- Corazones, balas y cajas de balas: como en los otros niveles (3 corazones, 5 balas al empezar, 15 como máximo).

### Recorrido: 7 zonas

Unos 400 m, como los niveles anteriores. La dificultad viene de los animales, de la lava y de las rocas que tira el volcán.

| # | Zona | Qué hay | Animales | Vale de otros niveles |
|---|---|---|---|---|
| 1 | Playa negra | Arena volcánica negra, el barco pesquero que se va, palmeras. Caja de balas y corazón | Ninguno | Fiordo, campamento del 4x4 |
| 2 | Selva | Bambú, helechos gigantes, higueras de raíces colgantes; ramas bajas sobre el sendero | 4 macacos | Bosque con jabalíes |
| 3 | Río de lava | Se cruza saltando por piedras negras planas. **Lo nuevo:** la lava no se pisa: tocarla saca un corazón y devuelve a la última piedra | 4 cobras escupidoras | Témpanos, río del cocodrilo |
| 4 | Cueva de lava | Túnel de lava fría, oscuro, con grietas que brillan naranja | 2 bandadas de 5 zorros voladores | Cueva de hielo |
| 5 | Ladera de ceniza | Pendiente gris de ceniza con rocas negras que ruedan cuesta abajo cada tanto (se ven venir y se esquivan) | 2 macacos | Pared del cañón, cascada |
| 6 | Cráter | Claro de pasto dorado y palmeras de lontar en el borde del volcán | El dragón de Komodo | Bahía de la morsa |
| 7 | Tesoro y salida | El cofre aparece en el claro; la lancha espera en una caleta | Ninguno | Trineo, globo |

**Hora del día** [Decide Ed]: atardecer bajo un cielo rojo y naranja lleno de ceniza, con el brillo de la lava desde abajo. La alternativa es mediodía gris con la ceniza tapando el sol.

**Sin antorchas** (regla de Ed, 7/12): es atardecer, así que no van antorchas ni postes con luz de señal. El camino se marca con mojones de piedra negra, cintas de colores atadas al bambú y carteles de madera; la luz extra la da la lava. En la cueva alcanza con las grietas de lava y la linterna.

**El volcán**: cada 20 s tira una roca encendida que cae en el recorrido. La sombra y un silbido avisan 1,5 s antes. En la pelea final cae más seguido (ver el jefe).

### Animales

Mismo ciclo que los animales de los otros niveles (`animal.gd`): ve al jugador, avisa, ataca, retrocede. Los animales no salen de su zona.

| Animal | Reemplaza a | Vida [Decide Ed] | Cuántos y dónde | Cómo se comporta | Aviso | Si pega | Puntos |
|---|---|---|---|---|---|---|---|
| Macaco | Mono (nuevo) | 2 (1 bala) | 4 en la selva, 2 en la ladera | Baja de los árboles, **roba 2 balas** y escapa trepando. Si se lo baja, suelta las balas. No pega fuerte, pero obliga a perseguirlo o a gastar el arma de mano | Chilla y muestra los dientes, 0,5 s | 2 balas menos (sin corazón) | 5 |
| Cobra escupidora | Serpiente, escorpión | 4 (2 balas) | 4 junto al río de lava | Se para con la capucha abierta y **escupe veneno** a 6 m: si acierta, la pantalla se nubla 1 s. Si el jugador llega a 2 m, muerde | Abre la capucha y sisea, 0,6 s | Escupida: vista nublada 1 s. Mordida: un corazón | 5 |
| Zorro volador | Págalo, búho | 1 (1 bala) | 2 bandadas de 5 en la cueva | Murciélago gigante. La bandada cuelga del techo; cuando el jugador entra, sale volando en remolino y cada uno baja a morder una vez y sigue de largo. Un golpe de parang alcanza | Chillidos y aleteo que crecen, 1 s | Un corazón | 2 |

### El jefe: el dragón de Komodo

Hereda la pelea de los jefes anteriores: zona circular, se despierta al entrar, barra de vida, se calma si el jugador se va. Vida 110 (55 tiros; meta de la sección "Dificultad"), 100 puntos, a ajustar probando. Todo **[Decide Ed]**.

| Ataque | Cómo es | Aviso | Cómo se esquiva | Si pega |
|---|---|---|---|---|
| Mordida venenosa (de cerca) | Muerde de costado | Saca la lengua amarilla dos veces y abre la boca, 0,8 s | Alejándose a más de 3 m | Un corazón, y **veneno**: medio corazón más cada 3 s, hasta 3 veces, salvo que se agarre un corazón |
| Coletazo | Gira y barre en arco con la cola | Se arquea de costado, 0,8 s | Saltando o alejándose por detrás de la cabeza | Un corazón y un empujón |
| Embestida corta | Corre 8 m muy rápido, bajo, y frena | Se agacha y escarba con las patas de adelante, 0,6 s | Saliendo de su camino | Un corazón y un empujón |
| Ceniza | Escarba y tira una nube de ceniza y tierra hacia el jugador | Escarba hacia atrás, 0,8 s | Corriéndose de costado | Vista nublada 1 s |

**Fases**

| Fase | Vida | Qué cambia |
|---|---|---|
| 1 | 100 % a 50 % | Mordida, embestida y coletazo, con 3 s de pausa |
| 2 | Menos de 50 % | El volcán erupciona: caen **rocas encendidas** cada 4 s sobre el claro (sombra y silbido, 1,5 s). El Komodo se mete en el **pasto alto** y sale de emboscada (se ve el pasto moverse, 1 s). La pausa baja a 1,5 s |

- El veneno es lo propio de la pelea: los corazones del claro valen más porque cortan el veneno.
- Código: `scripts/komodo.gd` sobre la base del cocodrilo de `rio.gd` (cuerpo bajo, embestida) y de los proyectiles del yeti (rocas del volcán).

### La salida: la lancha [Decide Ed]

1. Al caer el Komodo aparece el cofre en el centro del claro.
2. Con el tesoro, la lancha de la caleta arranca el motor.
3. Subir termina el nivel: la lancha sale a toda velocidad mientras el volcán erupciona atrás, la cámara la sigue, y sale el cartel "¡Ganaste!".
4. Lancha blanca de motor fuera de borda, sin logos.
5. Código: `scripts/lancha.gd`, copiado de `barco.gd` del nivel 1.

La lancha es la que llega al nivel 8 por el río.

### Arma secundaria: el parang

Machete indonesio pesado, de hoja ancha que se ensancha hacia la punta, con mango de madera y vaina de madera. Hace lo mismo que el machete: misma animación, mismo golpe y alcance, otro modelo.

### Ropa de volcán de los protagonistas

Mismo cuerpo y cara que en los otros niveles; cambia la ropa [Decide Ed], según `hoja-4-ropa.jpg`: él, camisa ventilada de manga corta y pañuelo en la cabeza; ella, musculosa gris con una camisa caqui atada a la cintura. Los dos con máscara contra la ceniza colgada al cuello, antiparras en la frente y guantes de cuero. El pantalón cargo, las botas y la mochila de siempre. Regla de siempre: primero la forma en gris validada por Ed, después las texturas.

## Dificultad

Pedido de Ed (7/12): cada nivel más difícil que el anterior. La tabla de los niveles 3 a 8 está en `PLAN_NIVEL_6.md`, sección "Dificultad". Las columnas de 6 a 8 son propuesta mía **[Decide Ed]**, siguiendo la subida pareja de la auditoría del 7/12.

| Medida | Nivel 6 Ártico (meta) | Nivel 7 volcán (meta) |
|---|---|---|
| Animales en el camino | 18 a 20 | 20 a 22 |
| Tiros que hacen falta / balas tiradas | 1,4 a 1,6 | 1,5 a 1,7 |
| Rapidez del que persigue más rápido (m/s; el jugador corre a 8) | 7,4 | 7,5 |
| Aviso más corto antes de morder (s) | 0,30 | 0,28 |
| Vida del jefe (medios tiros) | 100 | 110 |
| Ataques distintos del jefe (con los de la fase 2) | 5 | 6 |
| Corazón nuevo en la pelea final, cada | 45 s | 50 s |
| Golpes que recibe el bot torpe (promedio) | 12 a 14 | 14 a 16 |
| El bot de siempre gana | Sí | Sí |

Para este nivel: 20 animales (6 macacos, 4 cobras, 10 zorros voladores); macaco a 7,5 m/s; los macacos roban balas (pesa en la relación tiros / balas); Komodo con vida 110 y veneno. Lo que más lo separa del anterior es el veneno, la vista nublada y lo que cae del cielo.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed. De a una, y después de cerrar el nivel 6.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Arte concepto: OK de Ed al mapa y la estética; después vistas de los animales, el Komodo, la lancha y el parang | Codex | 3 |
| 1 | Isla recorrible: terreno de las 7 zonas, llegada en el barco pesquero, guardado, "Continuar" (`scripts/volcan.gd` sobre la base de `montana.gd`) | Mapa aprobado | 6 |
| 2 | Lava que saca un corazón, rocas que ruedan y rocas del volcán | Etapa 1 | 4 |
| 3 | Macacos que roban balas | Modelo Tripo (4 vistas) | 4 |
| 4 | Cobras que escupen y vista nublada | Modelo Tripo; la serpiente de `animal.gd` | 4 |
| 5 | Cueva y zorros voladores en bandada (sobre `aguila.gd`) | Modelo Tripo o Sketchfab | 4 |
| 6 | Komodo con sus ataques, veneno y dos fases | Modelo Tripo | 8 |
| 7 | Tesoro y lancha | Komodo (etapa 6); modelo de la lancha | 3 |
| 8a | Suelo y vegetación: arena negra, roca volcánica, lava, bambú, higueras, palmeras de lontar | Texturas y modelos | 5 |
| 8b | Ambiente: atardecer rojo, ceniza que cae, humo del volcán, sonidos | Nada | 4 |
| 9 | Ropa de volcán de los dos (Tripo) | Ficha aprobada | Sin estimar |
| 10 | Parang | Ficha aprobada | 1 |

Total sin la ropa: unas 46 horas de sesión.

## Recursos

Sin buscar ni bajar. Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los animales y el Komodo van por Tripo desde 4 vistas de codex (skill `personaje-tripo`); Sketchfab queda de reserva. Los cuadrúpedos se mueven por código.

| Para | Camino principal | Reserva |
|---|---|---|
| Macaco, cobra, zorro volador, Komodo | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Barco pesquero y lancha | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Bambú, higueras, palmeras, helechos | Sketchfab o Poly Haven (CC0/CC-BY) | Armados por código |
| Arena negra, roca volcánica, lava | Poly Haven o ambientCG (CC0), a 2048 px; la lava con sombreador animado | Ruido en el sombreador del suelo |
| Chillido del macaco, siseo de la cobra, aleteo de murciélagos, retumbe del volcán, motor de la lancha | NPS Sound Gallery (dominio público), BigSoundBank (CC0) | freesound CC0 |

## Pruebas

| Etapa | Comprobaciones |
|---|---|
| 1 | Se llega en el barco pesquero; se guarda; "Continuar" abre la isla; morir vuelve a la playa; el jugador no sale del recorrido |
| 2 | Pisar lava saca un corazón y devuelve a la última piedra; las rocas del volcán avisan 1,5 s antes |
| 3 | El macaco roba 2 balas y las suelta al morir; muere con un tiro |
| 4 | La cobra escupe a 6 m y nubla la vista 1 s; muerde a 2 m; muere con 2 tiros |
| 5 | La bandada sale al entrar a la cueva; cada zorro volador muerde una vez; mueren con un tiro o un golpe |
| 6 | Despierta al entrar; el veneno saca medio corazón cada 3 s y se corta con un corazón; pasa a la fase 2 con menos de la mitad; muere con la vida 110; se calma si el jugador se va |
| 7 | El cofre aparece al caer el Komodo; la lancha avisa si falta el tesoro; subir termina el nivel |

Más el bot (`pruebas/bot.gd`), que tiene que ganar los siete niveles seguidos.

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Rumbo del arte: `arte-concepto/nivel-7/` | Atardecer rojo con lava |
| 2 | Entrada | Barco pesquero en la playa negra |
| 3 | Vida y cantidad de animales | 6 macacos (1 bala), 4 cobras (2), 10 zorros voladores (1): 20 |
| 4 | Ataques del Komodo | Mordida venenosa, coletazo, embestida corta, ceniza; en la fase 2, rocas del volcán y emboscada en el pasto |
| 5 | Salida | Lancha, como animación, con el volcán erupcionando |
| 6 | Ropa de volcán | Ropa liviana, máscara contra la ceniza, antiparras y guantes |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo: los protagonistas van como "un varón joven" y "una mujer joven", con recortes sin texto.
- No se toca el código del juego hasta que Ed apruebe el plan.
