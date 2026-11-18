# Revisión general — La Isla del Gorila

Fecha: 18 de noviembre de 2026. Estado del repo: rama `claude/gallant-turing-tgx43m` con los cambios locales de ropa, mochila y botas sin commitear.

> **Estado al 18/11/2026, 20:10.** Esta revisión describe el juego como estaba a las 14:00. De los 9 hallazgos del resumen se arreglaron los 1, 2, 3, 4, 5, 7 y 9; el 6 se resolvió con decisiones (ver `PLAN_JUEGO.md`) y el 8 quedó a medias (pantera nueva, serpiente más gruesa). Qué se hizo y qué falta: `INFORME_PLAN.md`.

## Resumen: lo más importante primero

| # | Hallazgo | Tipo | Verificado |
|---|---|---|---|
| 1 | El juego corría a 24–28 FPS en esta Mac (M2 Pro). Dos causas, las dos arregladas: las plantas del suelo y el reescalado MetalFX temporal. Ahora da 54–65 FPS. | Rendimiento | Medido |
| 2 | Si el jugador se queda quieto al empezar, una serpiente lo mata en unos 10 segundos. | Jugabilidad | Visto al correr el juego |
| 3 | Sin mouse no se puede apuntar ni girar la cámara. | Jugabilidad | Leído en el código |
| 4 | Al gorila se le puede ganar gratis disparando desde afuera de su zona. | Jugabilidad | Leído en el código, no probado |
| 5 | Morir agachado puede dejar mal la colisión del personaje en la partida siguiente. | Bug | Leído en el código, no probado |
| 6 | Tres cosas del juego contradicen los requisitos de Notion (animales de a uno, corazones en el camino, apuntar con el mouse). | Requisitos | Comparado |
| 7 | Las balas y los corazones se ven como cápsulas amarillas y una mancha roja; el HUD ocupa mucho y es caricaturesco. | Visual | Capturas |
| 8 | La pantera y la serpiente tienen mucha menos calidad que el cocodrilo, el gorila y los personajes. | Visual | Capturas |
| 9 | La app pesa 1,4 GB; 1,07 GB son 63 texturas de 4096 px. | Tamaño | Medido sobre el paquete |

## Cómo se hizo

1. Corrí el juego con un script de capturas (`.medir/revision.gd`): menú, selección, partida, pausa, personajes de cerca, río, ruinas, gorila, tesoro, barco, victoria y derrota. Son 24 capturas.
2. Fotografié los cuatro animales con luz de día al lado de Valentina (`.medir/revision_animales.gd`), porque de noche casi no se distinguen.
3. Medí FPS en cuatro lugares y apagando de a una cosa (`.medir/revision_fps.gd`).
4. Dos revisiones del código completo, sin ejecutar nada: una de jugabilidad y otra de rendimiento.
5. Comparé con los requisitos de la página de Notion "La Isla del Gorila — Juego" y con `AUDITORIA_VISUAL.md` del 25 de octubre.
6. Le pedí a codex los resultados esperados para el objetivo "realista y oscuro", mostrándole la referencia y nueve capturas.

No evalué el sonido: no puedo escucharlo. Tampoco jugué una partida a mano; el movimiento y las animaciones en marcha quedan sin revisar.

Las capturas están en
`/private/tmp/claude-501/-Users-crove-dev-personal-isla-del-gorila/f478cb2e-a15a-4cd3-88ff-2f2a441e1948/scratchpad/rev/`.
Esa carpeta se borra al reiniciar la Mac.

## 1. Rendimiento

Medido en la Mac M2 Pro, ventana de 3600×2196, escala 3D 0,67, sin sincronía vertical.

| Lugar | FPS al revisar | Con las plantas en celdas | Con escalado espacial y pelo recortado |
|---|---|---|---|
| Inicio (playa sur) | 27 | 39 | 54 |
| Selva | 24 | 36 | 56 |
| Río | 25 | 33 | 57 |
| Pelea con el gorila | 28 | 38 | 65 |

La isla tarda 1,6 s en armarse, sin pantalla de carga. La memoria de video llega a 2,1 GB.

### Corrección del 18 de noviembre, 14:36

La primera versión de esta sección decía que bajar la resolución no ayudaba. Estaba mal: mi prueba de escala dejaba sucias las medidas que venían después. Repetí todo en orden limpio. Hay dos causas, no una.

**Causa 1: las plantas del suelo. Arreglada.** Cada especie era un solo MultiMesh para toda la isla, así que se dibujaban todas las plantas en cada cuadro. Ahora `scripts/vegetacion.gd` las reparte en celdas de 20 m que dejan de dibujarse a 55 m de la cámara. Las plantas quedan en el mismo lugar. Resultado: de 27 a 40 FPS en el punto de partida. `prueba_juego` da `TODO OK` y el bot gana en 128 s.

**Causa 2: el reescalado "MetalFX temporal". Arreglada.** Se pasó a MetalFX espacial con FXAA (`project.godot`) y el pelo de tarjetas pasó de tramado a recortado (`scripts/modelo_humano.gd`), para que no dependa del modo temporal. `prueba_juego` da `TODO OK` y el bot gana en 128 s. Falta verlo en movimiento. Las medidas que llevaron a la decisión, con las plantas ya arregladas:

| Modo de escalado | FPS |
|---|---|
| MetalFX temporal 0,67 (actual) | 40 |
| MetalFX espacial 0,67 | 55 |
| FSR1 0,67 | 55 |
| Bilineal 0,67 | 58 |
| Bilineal 0,5 | 73 |
| Bilineal 1,0 (nativo) | 38 |
| MetalFX espacial + MSAA + alfa a cobertura en pelo y hojas | 25 |

El modo temporal suaviza el pelo, que usa transparencia tramada (`scripts/modelo_humano.gd:366-370`). Con el modo espacial el pelo se ve granulado de cerca y los bordes de las hojas más duros; a la distancia de juego la diferencia es chica. La opción con MSAA y alfa a cobertura sale peor que todas.

Qué más pesa, con las plantas en celdas (base: 39,8 FPS):

| Cambio | FPS |
|---|---|
| Sin niebla volumétrica | 40,6 |
| Luna sin sombras | 39,9 |
| Plantas sin sombra | 40,0 |
| Linterna del personaje sin sombras | 41,3 |
| Sin glow | 42,4 |
| Sin plantas del suelo | 44,2 |
| Sin árboles | 44,6 |
| Sin dibujar al personaje | 47,9 |
| Sin plantas ni mallas sueltas (árboles, suelo, río, animales, objetos) | 66,6 |

Conclusiones:

- El personaje es ahora lo más caro que queda: 8 FPS. Tiene 252.000 triángulos en 37 mallas; solo las botas son 63.000.
- Niebla, sombras de la luna y sombras de plantas casi no cuestan.
- Los árboles cuestan 5 FPS: 668 nodos sueltos sin distancia máxima de dibujo (`scripts/isla.gd:582-616`).
- Triángulos por grupo: animales 969.000 (10 serpientes de 70.000), árboles 741.000, balas y corazones 390.000 (unos 5.000 por objeto), personaje 252.000.

Siguientes arreglos, de mayor a menor efecto esperado:

1. Reducir el personaje: botas, mochila y el cuerpo debajo de la ropa.
2. Distancia máxima de dibujo en los árboles.
3. Serpiente y objetos con menos triángulos.

Otros puntos de rendimiento, sin medir:

- Al morir el gorila se cargan de golpe el barco y el cofre, unos 600 MB de texturas (`scripts/barco.gd:40`, `scripts/cofre.gd:36`). Es un tirón probable en el mejor momento del juego.
- Cada serpiente mueve 98 huesos por código en cada cuadro, aunque esté lejos (`scripts/modelo_animal.gd:213-215`).
- La cámara y el jugador se mueven a 60 pasos por segundo sin interpolación; en una pantalla de 120 Hz puede verse a saltos.

## 2. Bugs

| # | Qué pasa | Dónde | Gravedad | Estado |
|---|---|---|---|---|
| 1 | Morir agachado deja la cápsula de colisión en 1,0 m para la partida siguiente: los cocos no le pegan y los pies quedan hundidos. | `scripts/jugador.gd:358-365`, `escenas/jugador.tscn:16` | Alta | Probable, sin probar |
| 2 | La pantalla final se puede saltear sin querer: Espacio y Enter (disparar y agacharse) también aceptan el botón "Jugar de nuevo". | `scripts/hud.gd:212` | Media | Leído |
| 3 | El juego sigue corriendo si la ventana pierde el foco. | No hay manejo de foco | Media | Leído |
| 4 | Se puede pausar después de morir o durante la escena del barco; el cartel final aparece encima de la pausa. | `scripts/hud.gd:93` | Baja | Leído |
| 5 | La primera partida dice "¡Nuevo récord!" aunque tenga 0 puntos. | `scripts/records.gd:27-34` | Baja | Leído |
| 6 | El clic que vuelve a atrapar el mouse también dispara. | `scripts/hud.gd:96-104`, `scripts/jugador.gd:111` | Baja | Probable |
| 7 | El gorila despierto tira cocos para siempre aunque el jugador se vaya lejos; la música y la barra no se apagan. | `scripts/gorila.gd:99` | Baja | Leído |
| 8 | Un corazón se gasta aunque el jugador ya tenga 3. Las balas no tienen ese problema. | `scripts/jugador.gd:164-169` | Media | Verificado en el código |

## 3. Jugabilidad

1. **Muerte en el punto de partida.** La primera serpiente queda a menos de 13 m del inicio, que es su rango de detección (`scripts/isla.gd:412-417`, `scripts/animal.gd:49`). En mi primera corrida el personaje, quieto, perdió el primer corazón a los 6 s y murió a los 11 s. Un chico que mira el HUD o busca las teclas pierde antes de empezar. Arreglo: dejar libres los primeros 20 m del sendero.
2. **Sin mouse no se apunta.** La cámara solo gira con el mouse (`scripts/camara_seguimiento.gd:41-47`) y el tiro sale hacia donde mira la cámara. Con teclado solo, o con el trackpad de una notebook, es muy incómodo. Arreglo: teclas para girar la cámara, o que gire sola hacia donde camina.
3. **Zona muerta del gorila.** El gorila no sale de un radio de 17 m, golpea a 2,2 m y tira cocos desde 6 m; la escopeta llega a 22 m (`scripts/gorila.gd:95-99`, `:147-153`; `scripts/jugador.gd:29`). Parado justo afuera de las antorchas, el gorila camina hasta su borde y queda a menos de 6 m sin poder golpear ni tirar. Sin probar.
4. **"De a uno" anula a los demás animales.** Un animal que recibe un tiro no reacciona si otro tiene el turno (`scripts/animal.gd:118-119`, `:133-135`). El cocodrilo (2,2 m/s) y la serpiente (3,6 m/s) son más lentos que el jugador caminando (4,5 m/s): un cocodrilo siguiéndolo de lejos deja quieto al resto de la isla.
5. **Disparar congela al animal.** Cada tiro atrasa la mordida 0,5 s y la escopeta dispara cada 0,55 s (`scripts/animal.gd:124-130`, `scripts/jugador.gd:32`). Con balas, ningún animal llega a morder.
6. **El machete casi no conviene.** Hay unas 69 balas en el mapa para 40 necesarias, y en la zona del gorila se reponen sin límite (`scripts/isla.gd:41-48`).
7. **Sin punto de control.** Morir en el gorila manda al jugador a la playa sur. Los requisitos lo piden así ("estilo clásico"), pero con chicos conviene confirmarlo.
8. **La cámara solo vuelve transparentes los árboles.** Las columnas de las ruinas y las plantas altas tapan al personaje (`scripts/camara_seguimiento.gd:101-103`).
9. **Los récords mezclan todo.** Una derrota con más puntos queda arriba de una victoria, y con 30 animales por especie se puede sumar mucho más que en una partida normal.

## 4. Requisitos de Notion contra el juego

| Requisito | Juego | Estado |
|---|---|---|
| "A veces atacan varios animales juntos al mismo tiempo" | Atacan de a uno | Contradice |
| En el camino hay balas pero "no hay corazones" | Hay 4 corazones en el sendero (`scripts/isla.gd:51`) | Contradice |
| "La cámara no gira con el personaje"; el personaje apunta al cursor; "sin mouse, mira y dispara hacia donde camina" | El mouse gira la cámara; sin mouse no se apunta | Cambió |
| Primero se ve "al personaje en el barco" alejándose | El barco se aleja; el personaje no se distingue y el HUD sigue en pantalla | Parcial |
| Estética "realista y oscura" | Oscura sí; realista a medias (ver sección 5) | Parcial |
| Exportar a Mac, Windows y Linux | Hay presets de Mac y Linux; falta Windows | Parcial |
| Dos personajes, nombre, 3 corazones, 5 balas, máximo 15, Q, correr con cansancio, agacharse | Todo está | Cumple |
| Tiros y machetazos por animal; gorila 20 tiros o 40 machetazos | Cubierto por `prueba_juego` | Cumple |
| Inicio con "Jugar", "¡Ganaste!", "Inténtalo de nuevo" | Todo está | Cumple |
| Segundo nivel | No existe; quedó como idea | Pendiente a propósito |

Los tres primeros conviene decidirlos con Nicolás y Valentina: o se cambia el juego o se actualiza Notion.

## 5. Cómo se ve

### Personajes

- Con la luz del juego se reconocen los colores y el equipo de la referencia. La cara de Valentina funciona; la de Nicolás queda oscura.
- Los dos sostienen la escopeta abajo, con pose de pistola. Es el punto 4 de la auditoría de octubre y sigue abierto.
- Nicolás, de espaldas, tiene la mano derecha abierta en garra.
- A la distancia de juego el personaje ocupa poco y se pierde el detalle de la ropa. Las vueltas de detalle fino en el pecho y las correas casi no se notan jugando.
- Codex coincide: modelos "más genéricos, rígidos y plásticos" que la referencia, y la mochila de Nicolás "parece una caja adherida a la espalda".

### Animales

| Animal | Calidad | Problema |
|---|---|---|
| Cocodrilo | Buena | Ninguno grave |
| Gorila | Aceptable | Hombros y lomo facetados; de noche es una masa oscura sin cara |
| Pantera | Baja | Es un tigre teñido: se le ven las rayas, las patas son bloques, y de noche casi no se ve |
| Serpiente | Baja | Parece una cinta plana de 5 cm de grosor; cerca de la cabeza el cuello se quiebra en dos bultos |

Los ojos amarillos que brillan ayudan a ubicarlos, pero son lo único que se distingue de noche.

### Mundo y luz

- La selva tiene buena base: vegetación densa, río con puente, ruinas, playa y claro del gorila con antorchas.
- El sendero sigue siendo un rectángulo con bordes rectos sobre el suelo; se ve una línea que cruza justo en el punto de partida (auditoría, punto 6).
- La luz azul grisácea aplana todo; falta contraste entre el primer plano y el fondo.
- El suelo del claro del gorila es una textura plana que se repite.
- En las ruinas, la textura de piedra se estira en las columnas inclinadas.
- El barco es un velero moderno con salvavidas. La imagen de victoria muestra un barco de madera antiguo.

### HUD y objetos

- El HUD ocupa el cuarto superior izquierdo con íconos grandes y brillantes (auditoría, punto 8, abierto).
- Las balas son cápsulas amarillas luminosas y los corazones una mancha roja (auditoría, punto 5, abierto). Codex: "parecen marcadores de depuración".
- El aviso "¡Tenés el oro!" aparece dos veces a la vez, en el panel y abajo.
- El radar con brújula y la barra del gorila funcionan bien.

### Menús

- El menú de inicio, la victoria y la derrota se ven muy bien con el arte generado.
- En la selección, los personajes aparecen en cajas negras, chicos y de costado. Godot avisa que el brillo de la piel no funciona con fondo transparente. El arte de fondo deja en evidencia la diferencia con los modelos 3D.
- Enter en el campo del nombre arranca la partida; con teclado solo, las flechas no llegan a las tarjetas de personaje (`scripts/seleccion.gd:34-39`).
- La pausa no tiene "Reiniciar" ni "Salir", y "Volver al menú" no pide confirmación.

## 6. Qué falta

| Función | Estado |
|---|---|
| Volumen (hoy solo sonido sí/no, y no se guarda) | Falta |
| Sensibilidad del mouse e invertir eje | Falta |
| Calidad gráfica (con 25 FPS es la que más importa) | Falta |
| Joystick | Falta |
| Dificultad | Parcial: cantidad de animales |
| Ayuda al empezar | Parcial: los controles solo están en la pausa |
| Pantalla de carga | Falta |
| Pantalla de créditos (hay assets CC-BY que piden crédito) | Falta; solo `CREDITOS.md` |
| Borrar récords | Falta |
| Recordar pantalla completa | Falta; F pasa a ventana y no vuelve a maximizada |
| Panel de depuración con la tecla I | Queda a la vista del jugador y está anunciado en la pausa |
| Guardar partida, segundo nivel, dos jugadores, otros idiomas | Faltan; no están pedidos |

## 7. Pruebas

- `prueba_juego` y `bot` no cubren: reiniciar una partida (el bug 1), pausa, pantalla final, corazones con vida llena, zona muerta del gorila, cantidades extremas de animales (0 y 30), orden de los récords.
- El bot escribe la dirección de la mirada directamente, sin pasar por la cámara, y se teletransporta si se traba: no detecta que sin mouse no se puede apuntar ni los lugares donde uno se atasca.
- `prueba_juego.gd:309-317` mide con el reloj real; puede fallar con la máquina cargada.
- El bot usa los ajustes guardados del jugador. Hoy están en 0 animales de cada especie: así llega al gorila con pocas balas y pierde en 59 s. Con los valores por defecto gana en 128 s (`.medir/bot_por_defecto.gd`).

## 8. Tamaño y exportación

- El paquete pesa 1.360 MB. 63 texturas de 4096 px suman 1.070 MB. Solo el velero, que se ve al final, son 537 MB.
- Limitando a 1024 px (2048 para barco y cofre) el paquete quedaría en 350–550 MB (estimado).
- 73 texturas de los personajes se importan sin compresión y sin mipmaps: unos 100 MB de memoria de video por personaje y posible titileo a distancia.
- Se empaquetan cosas que no se usan: `tools/`, la textura "corteza" (33 MB), `armas/escopeta.glb`, `idolo_gorila.glb` y unas 17 texturas de personajes.
- La carpeta `build/` (4,8 GB) no tiene `.gdignore`; el ícono de la app anterior termina dentro del paquete.
- La app de Mac no está notarizada: en otra Mac va a pedir permiso para abrirse.

## 9. Orden sugerido

1. Rendimiento: plantas en celdas y escalado (hecho, 54–65 FPS). Quedan el personaje y los árboles.
2. Inicio seguro y apuntar sin mouse.
3. Bugs 1, 2 y 8, y la zona muerta del gorila, con una prueba para cada uno.
4. Decidir con los chicos los tres puntos que contradicen Notion.
5. Balas y corazones con forma real, y HUD más chico.
6. Pantera y serpiente.
7. Texturas a 1024/2048 y limpieza del paquete.
8. Volumen, sensibilidad, calidad gráfica y pantalla de créditos.

El detalle fino de la ropa de los personajes es lo que menos se nota a la distancia de juego; conviene dejarlo para después de los puntos 1 a 5.
