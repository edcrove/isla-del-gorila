# Plan de trabajo — La Isla del Gorila

Fecha: 18 de noviembre de 2026. Sale de `REVISION_JUEGO.md`, de las imágenes de `arte-concepto/referencia-situaciones/` y de dos cuestionarios respondidos ese día (20 preguntas y 10 de seguimiento).

## Objetivo

Las 10 fases de abajo: el juego sin los bugs encontrados, jugable sin mouse, a 60 FPS en la Mac M2 Pro, con ajuste de calidad para las dos computadoras más lentas (una MacBook Neo y una HP Envy con Linux, i7 de 7ma generación y GTX 1050 Ti), con el aspecto lo más cerca posible de las imágenes de referencia, y con los ajustes que faltan (volumen, sensibilidad, créditos, pantalla de carga).

## Cómo corre

- La ropa de Valentina y Nicolás, que hoy hacen sesiones aparte, pasa a ser la primera fase del plan.
- Corre de corrido, también de noche, con la Mac despierta. Abre ventanas de Godot y Blender solas.
- Pasa de una fase a la siguiente sin preguntar. Al cerrar cada fase: tabla de estado, capturas, commit y reinstalación de la app en Aplicaciones.
- Cada fase termina con `prueba_juego` en `TODO OK`, el bot ganando con los animales por defecto, y la medida de FPS en los 4 lugares.
- Si un arreglo falla dos veces, se anota, se saltea y se sigue.
- Un commit por tema en la rama actual, en inglés, solo con las pruebas en verde. Sin push.
- En cada fase visual quedan guardadas las capturas de lo logrado al lado de su referencia, como evidencia.
- No se escribe más en Notion. El seguimiento va en Obsidian y en el centro de mando (ver "Seguimiento").
- No se commitean `.env`, `.medir/` ni `assets/texturas/Isla_del_Gorila_PBR_4K/`.

## Decisiones tomadas

| # | Tema | Decisión |
|---|---|---|
| 1 | Alcance | Todas las fases |
| 2 | Equipos | Esta Mac, una MacBook Neo y una HP Envy con Linux (i7 de 7ma, 16 GB, GTX 1050 Ti): ajuste de calidad gráfica y exportación para Linux con escalado barato |
| 3 | Juez de las fases visuales | Claude con codex como segundo juez; Ed mira al final |
| 4 | Sonido | Queda para revisar después; no entra en este plan salvo el control de volumen |
| 5 | Animales | Atacan de a uno por defecto; cuántos atacan a la vez se configura en Ajustes |
| 6 | Corazones en el camino | 4 por defecto; cantidad configurable en Ajustes |
| 7 | Puntería | El mouse sigue girando la cámara; Z y X, y también coma y punto, la giran con el teclado; la cámara acompaña sola al caminar |
| 8 | Al morir | Se empieza de cero |
| 9 | Efecto del tiro | Se saca el atraso fijo de la mordida. Un tiro que le pega al animal lo empuja en la dirección del tiro, lo suficiente para atrasar hasta 500 ms el ataque siguiente. Un tiro que no pega no atrasa nada. El machete también empuja, la mitad. El gorila también retrocede. El empuje depende del tamaño: serpiente más que pantera, pantera más que cocodrilo |
| 10 | Gorila | Tira cocos a cualquier distancia cuando no puede acercarse |
| 11 | Pantera y serpiente | Modelos nuevos gratis (CC0 o CC-BY) de Sketchfab; si no hay uno mejor, se arregla el actual |
| 12 | Barco | De madera, como en la referencia |
| 13 | Ropa de los personajes | Lo que están haciendo las sesiones de Valentina y Nicolás es la fase 1 del plan |
| 14 | Texturas | El peso de la app no importa. Se achican solo si mejora los FPS o la memoria y la captura de antes y después se ve igual |
| 15 | Insistencia visual | Hasta 4 vueltas por fase visual. Al terminar la tercera se escribe un plan nuevo con lo que falta y se sigue sin esperar. Quedan capturas de todo: lo logrado frente a la referencia |
| 16 | Commits | Autorizados, uno por tema, sin push |
| 17 | Punto de partida | Lo que hoy está sin commitear se commitea por tema antes de empezar |
| 18 | Codex | Sin tope fijo, con criterio. Si se acaba la cuota, se sigue sin codex y queda una lista de cosas a verificar cuando vuelva. ElevenLabs solo como respaldo y con pocos pedidos |
| 19 | App instalada | Se reinstala al cerrar cada fase |
| 20 | Documentación | Obsidian en lugar de Notion; seguimiento del proyecto y sus fases en el centro de mando |
| 21 | Ajustes | Una pantalla "Ajustes" con pestañas (Juego, Gráficos, Sonido, Controles), en el menú de inicio y en la pausa. El panel "Animales" se muda ahí |
| 22 | Récords | Todas las partidas entran en el mismo top 10, con cualquier ajuste |
| 23 | Cuándo corre | De corrido, también de noche, con la Mac despierta |
| 24 | Cara, cuello y hombros | Fase nueva (la 9): 4 vueltas por personaje para acercarlos a la referencia, y termina con un plan a futuro |
| 25 | Exportaciones viejas | Borradas de `build/` el 18/11; quedan solo la app y la carpeta `linux/` del día |

## Fases

### Fase 0 — Punto de partida

1. Esperar a que las sesiones de ropa cierren la vuelta que tienen en curso, para no commitear modelos a medio exportar.
2. Commits por tema: personajes (modelos, texturas, `tools/blender_mpfb.py`), rendimiento (`vegetacion.gd`, `project.godot`, pelo), HUD, informe y plan, referencias de arte.
3. Revisar qué cambió en `assets/modelos/selva/` antes de commitearlo.

Termina cuando: `git status` solo muestra lo que no se commitea.

### Fase 1 — Ropa de Valentina y Nicolás

Es una fase visual: hasta 4 vueltas por personaje, con hoja referencia | antes | después en cada una.

1. Valentina: busto (forma y tamaño), puntas de las correas bajo la axila, borde de la correa en el hombro, piel que asoma en el perfil.
2. Nicolás: botas (color casi negro como en la referencia), mochila y correas.
3. Pelo de los dos visto de espaldas.

Termina cuando: las hojas contra la referencia no muestran defectos rotos (correas, piel que asoma), o se cumplen las 4 vueltas.

### Fase 2 — Jugabilidad y bugs

1. Inicio seguro: ningún animal a menos de 20 m del punto de partida.
2. Teclas para girar la cámara, y cámara que acompaña al caminar.
3. Empuje del tiro y del machete en lugar del atraso fijo, según el tamaño del animal y también en el gorila (decisión 9).
4. Un animal herido reacciona aunque no sea su turno.
5. Gorila: cocos a cualquier distancia cuando está en el borde de su zona; se duerme si el jugador se va lejos.
6. Morir agachado no deja mal la colisión en la partida siguiente.
7. La pantalla final no se saltea con Espacio o Enter durante el primer segundo.
8. El corazón no se gasta con la vida llena.
9. Pausa automática al perder el foco; sin pausa después de morir.
10. Sin "¡Nuevo récord!" con 0 puntos.
11. Pantalla "Ajustes" con la pestaña Juego: animales por especie, cuántos atacan a la vez y corazones en el camino.
12. El bot deja de usar los ajustes guardados del jugador.

Termina cuando: hay una prueba nueva por cada punto y todas pasan.

### Fase 3 — Balas, corazones y HUD

1. Balas: grupos de cartuchos rojos en el suelo con un brillo leve.
2. Corazones: amuleto rojo con brillo suave.
3. HUD C1: ya está hecho; revisar el aviso doble de "¡Tenés el oro!".

Termina cuando: las capturas de selva y gorila muestran los objetos nuevos y se distinguen a 15 m.

### Fase 4 — Rendimiento y calidad gráfica

1. Personaje: menos triángulos en botas, mochila y cuerpo oculto bajo la ropa.
2. Árboles: distancia máxima de dibujo.
3. Serpiente y objetos con menos triángulos; la serpiente lejana no se anima.
4. Barco y cofre cargados de fondo antes de que muera el gorila.
5. Pestaña Gráficos en Ajustes: calidad baja, media y alta (escala 3D, sombras, niebla volumétrica y densidad de plantas).
7. Linux: escalado barato en lugar de FSR2 y exportación para la HP.
6. Texturas: probar 2048 y 1024 px; se adopta solo si se ve igual (decisión 14).

Termina cuando: 60 FPS en los 4 lugares en calidad alta, y calidad baja rinde al menos un 50 % más.

### Fase 5 — Luz, niebla y suelo

Referencias: `arte-concepto/referencia-situaciones/`.

1. Contraluz cálido sobre el personaje y más contraste entre primer plano y fondo.
2. Niebla en capas en lugar de un velo parejo.
3. Sendero con bordes irregulares, sin el rectángulo ni la línea del inicio.
4. Suelo con raíces, piedras, hojas y charcos; claro del gorila sin textura repetida.
5. Ruinas con musgo y sin la piedra estirada en las columnas.

Termina cuando: codex puntúa cada captura mejor que antes, o se cumplen las 4 vueltas.

### Fase 6 — Animales, barco y arma

1. Pantera nueva.
2. Serpiente nueva o engrosada.
3. Gorila: suavizar hombros y lomo; que se le lea la cara de noche.
4. Barco de madera.
5. Pose de escopeta a dos manos; mano de Nicolás.

Termina cuando: las capturas con luz de día y en juego se comparan con las referencias, con las 4 vueltas como tope.

### Fase 7 — Lo que falta

1. Pestaña Sonido en Ajustes: volumen de música y de efectos, guardado.
2. Pestaña Controles en Ajustes: sensibilidad del mouse e invertir eje vertical.
3. Pantalla de créditos con los assets CC-BY.
4. Pantalla de carga.
5. Pausa con "Reiniciar" y "Salir"; confirmación al volver al menú.
6. Selección de personaje usable solo con teclado; nombre recordado.
7. Recordar pantalla completa; panel de depuración fuera de la ayuda.
8. Limpiar del paquete lo que no se usa.

Termina cuando: cada pantalla tiene su prueba o su captura revisada.

### Fase 9 — Cara, cuello y hombros

Pedida el 18 de noviembre. Va después de la ropa (fase 1) y antes del cierre. La hacen las sesiones de personajes, que ya tienen el contexto de Blender.

1. Valentina: cara (forma del rostro, ojos, nariz, boca, cejas), cuello y hombros iguales a `arte-concepto/referencia-personajes.png` y `referencia-materiales-valentina.webp`.
2. Nicolás: lo mismo, con `referencia-materiales-nicolas.webp`; incluye barba y línea del pelo.
3. Plan a futuro: qué sigue distinto de la referencia en cada personaje, por qué, y cómo se atacaría.

Reglas: 4 vueltas por personaje. Cada vuelta deja una hoja referencia | antes | después de frente, 3/4 y perfil, medida a la misma altura de figura. Los cambios van en `PERSONAJES` de `tools/blender_mpfb.py`, nunca a mano en Blender.

Termina cuando: se cumplen las 4 vueltas de cada personaje y el plan a futuro está escrito en `arte-concepto/evidencia/fase-9/PLAN_FUTURO.md`.

### Fase 8 — Cierre (se corre al final, después de la fase 9)

1. Exportar para Mac y Linux, e instalar en esta Mac.
2. Actualizar `README.md` y `REVISION_JUEGO.md`.
3. Informe final: qué quedó hecho, qué se salteó, qué falta verificar con codex, la lista de sonido para revisar, y un plan a futuro con lo que quedó pendiente de cada fase.

## Niveles siguientes

- Nivel 4, el desierto (caracal, escorpión y buitre; jefe rinoceronte; cimitarra): [`PLAN_NIVEL_4.md`](PLAN_NIVEL_4.md), propuesto el 6/12, decisiones de Ed pendientes.
- Nivel 5, el bosque templado (alce, jabalí y búho; jefe oso pardo; hacha): [`PLAN_NIVEL_5.md`](PLAN_NIVEL_5.md), propuesto el 6/12, decisiones de Ed pendientes.
- Nivel 6, el Ártico (zorro ártico, buey almizclero y págalo; jefe morsa gigante; arpón): [`PLAN_NIVEL_6.md`](PLAN_NIVEL_6.md), propuesto el 7/12, decisiones de Ed pendientes. Tiene la tabla de dificultad de los niveles 3 a 8.
- Nivel 7, la isla volcánica (macaco, cobra escupidora y zorro volador; jefe dragón de Komodo; parang): [`PLAN_NIVEL_7.md`](PLAN_NIVEL_7.md), propuesto el 7/12, decisiones de Ed pendientes.
- Nivel 8, el Amazonas inundado, el final (piraña, mono aullador y nutria gigante; jefe jaguar; lanza): [`PLAN_NIVEL_8.md`](PLAN_NIVEL_8.md), propuesto el 7/12, decisiones de Ed pendientes.

## Seguimiento

Pendiente de aprobar. La propuesta:

- La nota del juego ya está en el vault, en `Familia/La Isla del Gorila — Juego (con Nicolás y Valentin/`, migrada de Notion. Tiene dos notas: la principal (413 líneas) y "Modelos, texturas y assets — muestras".
- Darle la forma que usa el centro de mando para un proyecto: `Backlog/` (una nota por tarea, con `Status`), `ADRs/` (decisiones) y `Notas/`.
- Una nota de tarea por cada punto de las fases, con la fase como etiqueta, para verlas en el Kanban.
- Las decisiones de este documento, en una nota de `ADRs/`.
- Sumar el proyecto a la pestaña Personal del centro de mando, con el repo `~/dev/personal/isla-del-gorila`. Eso lo hace la sesión "Centro de mando".
- Este archivo sigue siendo la especificación; el estado de cada tarea vive en el vault.

## Qué queda afuera

- Sonido (salvo el volumen; queda para revisar después), segundo nivel, guardar partida, dos jugadores, otros idiomas, joystick y exportación a Windows.
