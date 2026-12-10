# Auditoría del juego — 7 de diciembre de 2026

Pedido de Ed (6/12, de noche): "hace una auditoría completa del juego, todo sin intervención que me voy a dormir, en las próximas 8 horas seguí solo, y quiero que cada nivel sea más difícil que el anterior".

Hecha sobre la rama `claude/gallant-turing-tgx43m`, sin commits ni push. Esa noche la sesión "Plan del nivel 3" armaba la sabana en la misma carpeta, así que varios archivos compartidos (`pruebas/bot.gd`, `pruebas/prueba_juego.gd`, `scripts/animal.gd`, `scripts/montana.gd`) tienen cambios de las dos sesiones. Lo que cambió esta auditoría está en la sección "Arreglos hechos".

## Resumen

| Qué | Resultado |
|---|---|
| Suite (`pruebas/prueba_juego.tscn`) al empezar | TODO OK, 328 comprobaciones, 429 s |
| Bot al empezar | Ganó isla (133 s) y montaña (186 s), 2 golpes del yeti |
| Dificultad al empezar | El camino de la montaña era **más fácil** que el de la isla: el bot torpe no recibía ni un golpe de lobos, cabras ni águilas |
| Dificultad después del ajuste | Montaña: 4,7 golpes del bot torpe contra 3 en la isla; sabana (de la otra sesión): 25. El bot de siempre gana los tres niveles |
| Errores de script en los registros | Ninguno propio del juego (ver 1.1) |
| Licencias | Ninguna prohibida: todo es CC0, CC-BY, dominio público o propio |
| Rendimiento | Isla 58–64 FPS, montaña 69–85 FPS (4K, escala 0,67, con otra sesión usando la máquina) |
| Arreglos de bajo riesgo hechos | 10 (ver "Arreglos hechos") |
| Decisiones para Ed | Ver "Lo que Ed tiene que decidir" |

## 1. Hallazgos, de más grave a menos

### Alta

1. **El nivel 2 era más fácil que el nivel 1 en el camino.** Con "atacan de a uno", el resto de la manada espera quieta y se la puede tirar de lejos sin riesgo. Medido con el bot torpe (ver sección 2): 0 golpes en el camino de la montaña contra 2,8 en la isla. **Arreglado** (sección 2).
2. **Quedarse sin balas antes de una manada hace perder hasta al bot de siempre.** Al sumar la tercera manada sin balas cerca, el bot de siempre murió a los 40 s de la montaña con el machete contra tres lobos. La relación tiros necesarios / balas tiradas es el número que más pesa en la dificultad, y es todo o nada: el bot torpe pasó de 0 a 10 mordidas con una sola manada sin balas. **Arreglado** con dos pilas de balas antes de la tercera manada; queda como regla para los niveles siguientes (sección "Dificultad" de `PLAN_NIVEL_4.md` y `PLAN_NIVEL_5.md`).
3. **La montaña ahora lleva a la sabana y la sabana está a medio hacer** (cambio de la sesión del nivel 3 de esta noche). Mientras `bot.gd` no conocía la sabana, el bot quedaba trabado en el aire después del helicóptero; esa sesión ya lo actualizó para jugar los tres niveles. Hasta que la sabana esté terminada y probada, un jugador que gana la montaña cae en un nivel sin terminar. A decidir por Ed (ver decisiones).
4. **La sabana no tiene pruebas en la suite** (la agrega la sesión del nivel 3). Sin cubrir al empezar la noche: hienas, leonas, león, hipopótamos, elefante, 4x4.

### Media

5. **El ruido del helicóptero no respetaba el volumen de efectos**: su `AudioStreamPlayer3D` no tenía canal y sonaba por Master (`scripts/helicoptero.gd`). Además ponía `loop = true` sobre el recurso compartido con `Sonido.efecto("helicoptero")`. **Arreglado.**
6. **El yeti no tenía música de jefe y su aviso no nombraba el botón** (el gorila sí: `isla.gd:161` y `:164`). **Arreglado.**
7. **El lobo y la cabra se alertan sin sonido.** `Sonido.efecto` busca `lobo` y `cabra`, que no existen en `assets/sonidos/`, y no suena nada. La hiena del nivel 3 también pide `lobo`. Propuesta: bajar el aullido de NPS (dominio público, ya elegido en `PLAN_NIVEL_2.md`) y un balido o bufido CC0.
8. **La pantalla de créditos no mostraba el enlace de cada asset** (CC-BY pide nombrar la fuente). **Arreglado.**
9. **Créditos que no coincidían con los archivos**: la cabra figuraba de "blam" y el archivo nombra a "hino"; la escopeta acreditada (`escopeta.glb`, J-Toastie) no es la que se ve (`escopeta_dos_canos.gltf`, hecha por código). **Arreglado en `CREDITOS.md`.** Siguen sin fila los cuatro animales de la sabana (Tripo): los agrega la sesión del nivel 3. Sin `LICENCIA.txt`: `vehiculos/helicoptero`, `vehiculos/helicoptero_aw101`, `playa`.
10. **Archivos que el código usa y no están en git**: `goleta.glb` y sus texturas (el barco), `cocodrilo_malla.glb`, `lobo_malla.glb`, `cabra_malla.glb`, `aguila_malla.glb`, y `bote.glb` borrado. Un commit que suba el código sin estos archivos deja el juego roto.
11. **Montaña lejos de la referencia** (`arte-concepto/referencia-situaciones-montana/`): de noche con luna y bosque cerrado en la referencia; en el juego, nieve pareja y muy iluminada, sin pinos cerca del sendero en la orilla y el bosque, y montañas del fondo planas, como de cartón (capturas `m01`, `m04`, `m07`). La cima tiene una losa con textura de puntos negros que parece un error (la plataforma del helicóptero).
12. **Escalada vista con la cámara del juego**: en la captura `m05` (trepando la pared a media altura) la cámara mira la roca y el personaje no se ve. Puede ser cómo arma la escena la herramienta de captura. A verificar jugando.

### Baja

13. **Isla frente a la referencia**: el personaje se ve chico (cámara a 5 m y alta; la referencia va casi sobre el hombro); los halos de balas y corazones son discos naranjas grandes (en la referencia, apenas un brillo); el río es azul plano, sin reflejos; las plantas cercanas tapan la cámara en la playa del barco (captura `19-barco`). Punto 1 de `AUDITORIA_VISUAL.md` sigue abierto.
14. **Control de PS5** (revisión de código, sin probar con el control):
    - Si el control se desconecta, el juego no se pausa y los textos siguen nombrando botones de PS (`controles.gd:165-169`).
    - `silenciar` y `pantalla_completa` no tienen botón del control; `camara_arriba` y `camara_abajo` no tienen tecla.
    - La nota de Ajustes > Controles solo nombra teclas (`pantalla_ajustes.gd:169-171`); la ayuda de la pausa no se actualiza si se cambia de teclado a control con la pausa abierta (`hud.gd:262`).
    - Al cerrar Ajustes o Créditos el foco volvía siempre a "Jugar" (`menu_inicio.gd:97`). **Arreglado.**
    - Ninguna pantalla exige mouse: todas ponen el foco al abrirse.
15. **Audio**:
    - La montaña usa la música de la selva.
    - Faltan sonidos de trepar, saltar, aterrizar y morir.
    - Hay 12 canales y, si están llenos, el sonido nuevo se pierde; todo suena en 2D (el águila suena igual de cerca que de lejos).
    - "Victoria" y "derrota" van por el canal de efectos, no por el de música.
    - `parar_musica()` durante un fundido deja que la música vuelva (`sonido.gd:96-105`; poco probable con los flujos actuales).
16. **Fugas al salir**: cada corrida termina con "N ObjectDB instances were leaked" y "N resources still in use" (5 a 21). No molestan al jugar.

## 2. Dificultad

### Cómo se midió

- **Números del código**: cantidad y vida de los animales, rapidez y aviso del más peligroso, vida y ataques del jefe, balas y corazones tirados (contados con `.medir/auditoria/censo.tscn`, que arma cada nivel y cuenta lo que hay).
- **Bot de siempre** (`pruebas/bot.gd`): tiene que seguir ganando.
- **Bot torpe** (`.medir/auditoria/medidor.tscn -- torpe semilla=N reaccion=1.6 cadencia=1.4 erra=0.5`): el mismo bot jugando como un chico. Tarda 1,6 s en reaccionar a cada animal, tira cada 1,4 s y erra la mitad de los tiros. No muere: cada golpe se anota (nivel, camino o jefe, y quién pegó) y se le devuelven los corazones. Promedio de 6 semillas.

### Tabla

| Medida | Nivel 1 isla | Nivel 2 montaña antes | Nivel 2 montaña ahora | Nivel 3 sabana (medido el 7/12 a las 02:10, en armado) |
|---|---|---|---|---|
| Animales en el camino | 25 (10 serpientes, 8 panteras, 7 cocodrilos) | 11 (6 lobos, 3 cabras, 2 águilas) | 15 (9 lobos, 3 cabras, 3 águilas) | 14 (7 hienas, 3 hipopótamos, 3 leonas, 1 león) |
| Vida total de los animales (medios tiros) | 70 | 38 | 51 | 56 |
| Tiros necesarios / balas tiradas en el camino | 40 / 68 (0,59) | 20 / 24 (0,83) | 27 / 30 (0,90) | 28 / 24 (1,17) |
| El que persigue más rápido | Pantera 6,0 m/s | Lobo 5,5 m/s | Lobo 6,5 m/s | Hiena 6,8 m/s |
| Aviso más corto antes de morder | 0,40 s (serpiente) | 0,50 s (lobo) | 0,40 s (lobo) | 0,35 s (hiena) |
| Daño de cada golpe | 1 corazón | 1 corazón | 1 corazón | 1 corazón (el chorro del elefante tira al piso sin sacar) |
| Vida del jefe (medios tiros) | Gorila 40 | Yeti 50 | Yeti 50 | Elefante 70 |
| Ataques distintos del jefe | 5 (cocos, manotazo, golpe al piso, embestida, carga) | 6 (zarpazo, onda, carga, estaca, roca, bola) | 6 | 4 (chorro, tronco, pisotón; embestida en la fase 2) |
| Corazones en el camino | 4 (ajuste) + 2 en el claro | 4 (ajuste) | 4 (ajuste) | 3 al empezar (ajuste, hasta 6 lugares) |
| Corazón nuevo en la pelea final, cada | 15 s | 15 s | 25 s | 30 s |
| Bot de siempre: tiempo | 133 s | 186 s | 191 s | 192 s |
| Bot de siempre: golpes (camino / jefe) | 0 / 0 | 0 / 2 | 0 / 4 | 1 / 1 a 2 |
| Bot torpe: golpes en el camino | 2,8 | 0 | 1,0 | 20 (10 hienas, 8 leonas, 2 león) |
| Bot torpe: golpes con el jefe | 0,2 | 2,2 | 3,7 | 5 |
| Bot torpe: total | **3,0** | **2,2** | **4,7** | **25** |

### Dos perfiles de jugador

El resultado depende mucho de qué tan torpe es el bot. La tabla usa el perfil más torpe (reacción 1,6 s, un tiro cada 1,4 s, erra la mitad). Con los valores de fábrica del medidor (reacción 0,9 s, un tiro cada 1,1 s, erra el 30 %, como un chico más hábil), la misma noche dio:

| Perfil | Isla | Montaña | Sabana |
|---|---|---|---|
| Torpe (reacción 1,6 s, erra 50 %) | 3 | 4,7 | 25 |
| Más hábil (reacción 0,9 s, erra 30 %) | 0 | 7 | 11–12 |

En los dos perfiles cada nivel es más difícil que el anterior. Con el más hábil la curva es pareja; con el más torpe, el salto a la sabana es muy grande (casi todo viene de las hienas, que atacan de a dos).

### Qué se cambió (nivel 2)

| Cambio | Dónde | Por qué |
|---|---|---|
| Tercera manada de lobos, en el tramo 5 | `montana.gd`, `MANADAS_DE_LOBOS` | Más animales en el bosque |
| Tercera águila, sobre la cornisa angosta | `montana.gd`, `AGUILAS` (va al final de la lista: las pruebas usan la primera) | Peligro en el tramo más angosto |
| Dos pilas de balas antes de la tercera manada | `montana.gd`, `PILAS_DE_BALAS` | Sin ellas el bot de siempre perdía |
| Lobo de 5,5 a 6,5 m/s y aviso de 0,5 a 0,4 s | `animal.gd`, `ESPECIES["lobo"]` | Más rápido que la pantera; muerde antes de que lo tiren |
| Corazón nuevo en la cima cada 25 s (era 15 s, como en la isla) | `montana.gd`, `ESPERA_REPONER_CORAZON` | Pelea final más dura |

No se tocaron la isla, los ajustes del jugador (corazones del camino, cuántos atacan a la vez) ni los números acordados con los chicos en `reglas.gd`.

### Nivel 3

La sesión del nivel 3 tomó las metas que se le pasaron esta noche (corazón cada 30 s, jefe con más vida que el yeti, hiena más rápida que el lobo). Así medido, la sabana es mucho más difícil que la montaña: el bot torpe recibe 25 golpes contra 4,7, y 20 son en el camino (hienas y leonas). Con 3 corazones y 3 a 6 corazones en el camino, un chico que juega así muere varias veces antes del elefante. La curva queda 3 → 4,7 → 25: el salto del 2 al 3 es demasiado grande. Meta sugerida para la sabana: 6 a 8 golpes (por ejemplo, una jauría de 3 hienas en vez de 4, o más balas antes de las leonas: hoy hay 24 balas para 28 tiros y la sabana arranca con 0 balas si se llega desde la montaña). Es una decisión de Ed (ver decisiones).

### Niveles 4 y 5

Las metas para que cada nivel siga subiendo están en la sección "Dificultad" de `PLAN_NIVEL_4.md` y `PLAN_NIVEL_5.md`, con la sabana medida. El rinoceronte pasa de vida 40 a 80 y el oso de 50 a 90; el animal más rápido, a 7 y 7,2 m/s; los golpes del bot torpe, a 8–10 y 10–12.

## 3. Rendimiento

Medido con `.medir/rev_dic/isla_rev.tscn` y `montana_rev.tscn` en la Mac M2 Pro, ventana 4K, escala 3D 0,67, calidad alta. **Otra sesión corría Godot a la vez**: los FPS pueden estar unos puntos por debajo de lo real.

| Lugar | FPS | Peor cuadro | Llamadas de dibujo | Triángulos | Video |
|---|---|---|---|---|---|
| Isla: inicio | 60 | 18,5 ms | 2.216 | 6,8 M | 1.492 MB |
| Isla: selva | 58 | 18,3 ms | 2.280 | 7,6 M | 1.496 MB |
| Isla: río | 61 | 17,3 ms | 2.010 | 7,3 M | 1.496 MB |
| Isla: gorila | 64 | 18,8 ms | 1.348 | 6,0 M | 1.587 MB |
| Montaña: orilla | 69 | 15,8 ms | 498 | 1,6 M | 1.112 MB |
| Montaña: bosque | 69 | 16,3 ms | 316 | 1,7 M | 1.112 MB |
| Montaña: pared | 71 | 15,7 ms | 194 | 2,7 M | 1.111 MB |
| Montaña: puente | 83 | 13,4 ms | 314 | 3,6 M | 1.111 MB |
| Montaña: yeti | 83 | 21,8 ms | 154 | 1,3 M | 1.387 MB |
| Montaña: helicóptero | 85 | 13,3 ms | 186 | 1,4 M | 1.353 MB |

- La isla queda justo en 60 FPS en la selva (58); la meta del plan era 60 en los cuatro lugares. Las 2.200 llamadas de dibujo de la isla son 5 a 10 veces las de la montaña: la vegetación es lo que más pesa.
- Carga: isla 2,3 s; montaña 4,9 s.
- La pelea con el yeti tiene un cuadro de 21,8 ms (un tirón).

## 4. Tamaño del repo y de los assets

| Ruta | Tamaño |
|---|---|
| Carpeta completa | 11 GB |
| `.git` | 3,0 GB (sin Git LFS) |
| `.godot` (importados) | 3,0 GB |
| `.medir` (no se commitea) | 3,0 GB |
| `build` | 924 MB |
| `assets` | 1,0 GB |
| `arte-concepto` | 402 MB |
| `recursos-nivel-2` | 130 MB |
| Paquete de Linux (`.pck`) | 465 MB |

- El 62 % del historial son los personajes de MakeHuman: `valentina.bin` tiene 47 versiones (408 MB) y las texturas, 622 (1,6 GB). Hoy esos modelos ni siquiera viajan en el juego.
- `assets/texturas/Isla_del_Gorila_PBR_4K/` está en `.gitignore` pero 105 de sus archivos están en git desde el commit 176664f, y esta noche aparecen modificados.
- Viajan en el juego sin usarse: `serpiente/scene.*` (8,7 MB), `armas/escopeta.glb`, `idolo_gorila.glb`, el helicóptero AW101 y las texturas del yeti duplicadas.
- Los archivos más pesados son normales 4K de Poly Haven (16 a 19 MB cada uno) y dos zips de hielo en `recursos-nivel-2` (37 MB).

## 5. Pruebas que faltan

De más a menos importante:

1. La sabana entera (la está armando la sesión del nivel 3).
2. "Continuar" después de morir en la montaña: hoy solo se prueba recién llegado.
3. El reinicio real del nivel: las pruebas apagan el cambio de escena y solo miran a dónde iría.
4. La pausa en la montaña: Reiniciar, Volver al menú, Salir.
5. Navegación solo con el control: el cartel final, Ajustes desde la pausa, las barras de volumen, conectar y desconectar el control.
6. El volumen de efectos (solo se prueba el de música) y la música de cada nivel.
7. La carga del yeti (solo la esquiva el bot).
8. El bot no salta ni pasa por los menús.

## 6. Arreglos hechos

Cada uno con su comprobación. Al final: la suite y el bot (ver "Verificación final").

| # | Arreglo | Archivos | Comprobación |
|---|---|---|---|
| 1 | Nivel 2 más difícil que el 1 (sección 2) | `scripts/montana.gd`, `scripts/animal.gd` | Bot torpe 4,7 golpes contra 3; el bot de siempre gana |
| 2 | Ruido del helicóptero por el canal de efectos, sobre una copia del sonido | `scripts/helicoptero.gd` | Nueva en la suite: "el ruido del rotor va por el canal de efectos" |
| 3 | Música de jefe con el yeti, y vuelve la del nivel al vencerlo o al dormirse | `scripts/montana.gd` | Nuevas en la suite: "con el yeti despierto suena la música de jefe", "vencido el yeti vuelve la música del nivel" |
| 4 | El aviso del yeti nombra el botón de agacharse (teclado o control) | `scripts/montana.gd` | Igual que el del gorila |
| 5 | La pantalla de créditos muestra el enlace de cada asset | `scripts/pantalla_creditos.gd` | Nueva en la suite: "cada crédito CC-BY muestra su enlace" |
| 6 | Créditos de la cabra y de la escopeta | `CREDITOS.md` | La suite lee `CREDITOS.md` |
| 7 | Al cerrar Ajustes o Créditos, el foco vuelve al botón que los abrió | `scripts/menu_inicio.gd` | Nueva en la suite: "al volver de los créditos el foco queda en su botón" |
| 8 | La prueba "ningún lobo sale del paso" miraba todos los enemigos (fallaba con la tercera águila, que vuela en círculo sobre la cornisa) | `pruebas/prueba_juego.gd` | Mira solo los lobos; pasa |
| 9 | Metas de dificultad de los niveles 4 y 5, y nota en el plan del nivel 2 | `PLAN_NIVEL_2.md`, `PLAN_NIVEL_4.md`, `PLAN_NIVEL_5.md` | — |
| 10 | Herramientas para medir la dificultad (fuera del repo) | `.medir/auditoria/medidor.gd`, `censo.gd` | — |

## 7. Lo que Ed tiene que decidir

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Los números nuevos del nivel 2 (tercera manada, lobo más rápido, tercera águila, corazón cada 25 s) | Probarlo jugando con los chicos; si es demasiado, sacar primero la tercera águila |
| 2 | La montaña ya no termina la partida: lleva a la sabana, que está a medio hacer | Dejar que la montaña termine la partida hasta que la sabana pase la suite y el bot |
| 3 | Sonidos para el lobo y la cabra (hoy no suenan) | Bajar el aullido de NPS (dominio público) y un bufido CC0 |
| 4 | Commitear los modelos que el código ya usa (goleta, mallas de Tripo) junto con su código y `CREDITOS.md` | Sí, en el mismo commit que el código que los carga |
| 5 | Limpiar el historial de git (3 GB) y sacar del repo el pack 4K | Sacar el pack del índice (`git rm --cached`) es fácil; reescribir el historial no vale la pena salvo que el repo vaya a GitHub |
| 6 | Sacar del paquete del juego lo que no se usa (serpiente vieja, escopeta vieja, ídolo, AW101) | Sí: unos 15 MB, sin riesgo |
| 7 | Aspecto de la montaña frente a su referencia (noche, pinos cerca del sendero, montañas del fondo) | Una vuelta visual propia, como las de la isla |
| 8 | Música propia para la montaña | Buscar un tema CC-BY de Kevin MacLeod, como los demás |
| 9 | La sabana quedó mucho más difícil que la montaña (bot torpe: 25 golpes contra 4,7) | Bajarla a 6–8: una hiena menos en la jauría grande y una pila de balas antes de las leonas |

## Verificación final

7/12, 02:25, con todos los cambios de esta auditoría y los de la sesión del nivel 3 juntos:

| Prueba | Resultado |
|---|---|
| `godot --headless --path . res://pruebas/prueba_juego.tscn` | TODO OK, 359 comprobaciones, 453 s |
| `godot --headless --fixed-fps 60 --path . res://pruebas/bot.tscn` | Ganó los tres niveles: isla 133 s, montaña 193 s, sabana 191 s; 2 corazones al final; 0 empujones |
| Bot torpe, 6 semillas (`.medir/auditoria/medidor.tscn -- torpe ...`) | Isla 3 golpes, montaña 4,7, sabana 25 |

Nada commiteado ni subido.

## 8. Decisiones aplicadas (7/12, 22 h)

Ed pidió "arreglá todo como esté mejor recomendado". Qué pasó con cada decisión de la sección 7:

| # | Decisión | Qué se hizo |
|---|---|---|
| 1 | Números nuevos del nivel 2 | Quedan como están; falta probarlos jugando con los chicos |
| 2 | La montaña lleva a la sabana | Se deja así: la sabana ya tiene pruebas en la suite (`_probar_sabana`) y el bot la gana |
| 3 | Sonidos del lobo y la cabra | `assets/sonidos/lobo.mp3` (NPS, dominio público, 4,5 s) y `cabra_1.wav`, `cabra_2.wav` (Wikimedia Commons, dominio público). El código ya los buscaba por nombre. Nueva en la suite: "el lobo y la cabra tienen sonido al alertarse" |
| 4 | Commitear los modelos que usa el código | Pendiente del commit: van en el mismo commit que el código que los carga |
| 5 | Pack 4K en git | `git rm -r --cached assets/texturas/Isla_del_Gorila_PBR_4K` (105 archivos, quedan en el disco). La baja está preparada en el índice; entra con el próximo commit |
| 6 | Sacar del paquete lo que no se usa | `export_presets.cfg` (macOS y Linux) excluye la serpiente vieja (`scene.*`, `textures/`), `armas/escopeta.glb` e `idolo_gorila/`. El AW101 y `yeti.glb` se quedan: el código los usa (la sección 4 estaba mal en eso) |
| 7 | Aspecto de la montaña | No se pudo abrir la sesión aparte desde acá (Ed está por Remote Control y esta sesión la abrió otra). Queda para abrirla desde la sesión principal |
| 8 | Música propia para la montaña | "Myst on the Moor" (Kevin MacLeod, CC-BY 4.0) en `musica_montana.mp3`; `montana.gd` la usa al llegar y al terminar la pelea con el yeti. Nueva en la suite: "en la montaña suena su propia música" |
| 9 | Sabana más difícil de la cuenta | Hecho por la sesión del nivel 3: una pila de balas `[8, 0.6]` antes de las leonas. La hiena se quedó, porque sin ella la sabana quedaba más fácil que la montaña. Bot torpe: 5 a 8 golpes (promedio 6,7), por encima de la montaña (4,7) |

De paso: `parar_musica()` corta el fundido en curso, así un tema que se estaba cambiando ya no vuelve después de parar (hallazgo 15).

Verificación (7/12, 22:32): suite TODO OK con 365 comprobaciones (4 nuevas pasan); el bot gana los tres niveles (isla 133 s, montaña 213 s, sabana 203 s, 2 corazones). Nada commiteado.

Pendiente chico: el bot normal se traba un momento en la fase del helicóptero de la montaña, en (109, 51, -131). Sale con un paso al costado y gana igual; lo vieron las dos sesiones.
