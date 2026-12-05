# La Isla del Gorila

Juego de aventura 3D con cámara alta detrás del personaje: cruzar la selva, sobrevivir a los animales, vencer al gorila gigante y escapar en barco con el tesoro. Idea de Nicolás y Valentina.

Requerimientos y seguimiento: nota "La Isla del Gorila — Juego" del vault de Obsidian (carpeta Familia), con una nota por tarea. En este repo: `PLAN_JUEGO.md` (plan y decisiones), `REVISION_JUEGO.md` (revisión del 18/11/2026) e `INFORME_PLAN.md` (qué se hizo y qué falta).

**Estado:** jugable de principio a fin, con arte 3D: personajes animados, animales realistas, selva tropical con texturas reales, música y sonidos grabados. Todos los assets son gratis y su licencia está en `CREDITOS.md`.

## Cómo jugarlo

1. Instalar [Godot 4.7](https://godotengine.org/download) (versión estándar, no la de .NET).
2. En el Project Manager: **Import** → elegir `project.godot` de esta carpeta.
3. Apretar **F5** (o el botón ▶).

## Controles

| Acción | Flechas | WASD |
| --- | --- | --- |
| Moverse | ← ↑ → ↓ | W A S D |
| Correr (se cansa) | Shift | Shift |
| Agacharse (esquiva cocos) | Enter | C |
| Saltar | - (al lado del Shift derecho) | E |
| Disparar | Espacio o clic izquierdo | Espacio o clic izquierdo |
| Girar la cámara (y apuntar) | mouse | mouse |
| Girar la cámara sin mouse | , y . | Z y X |
| Cambiar arma | Q | Q |
| Pausa | Esc | Esc |
| Pantalla completa | F | F |

Espacio sigue disparando (sin mouse es la única forma), por eso saltar va en E y en la tecla de al lado del Shift derecho ("-" en el teclado español). El salto sube poco más de 1 m: se agacha un momento, se impulsa y cae doblando las rodillas; alcanza para subirse a escalones y bloques de hasta 1 m (el altar y la columna caída de las ruinas, los botes de la playa) y para pasar los muros bajos de las ruinas. A algo de hasta 1,75 m (la columna rota de 1,4 m, el muro de 1,6 m) se sube saltando contra el borde: se agarra, cuelga, tira, apoya los codos, sube la rodilla y se para arriba. Más alto no llega. El río no se cruza saltando ni por encima de la baranda del puente.

La cámara va a 5 m detrás del personaje y el mouse la gira (y sube o baja el ángulo); el personaje camina relativo a la cámara y al disparar se da vuelta hacia donde ella mira. Mientras se juega, el mouse queda atrapado en la ventana; en la pausa se suelta. La escopeta ayuda a apuntar: le pega al animal más alineado con la mira. Sin mouse también se puede jugar: las teclas de la tabla giran la cámara y, si el mouse lleva un rato quieto, caminar de costado la va girando hacia ese lado.

### Control de PS5 (DualSense)

Se conecta a la Mac por USB o por Bluetooth y se juega entero con él: la isla, la montaña y todos los menús. No hay que elegir nada: el juego usa el control apenas se toca.

| Botón | Jugando | En los menús |
| --- | --- | --- |
| Palanca izquierda | Moverse | Elegir (arriba, abajo, a los costados) |
| Palanca derecha | Cámara y puntería (arriba mira al cielo) | Recorre los créditos |
| R2 (o R1) | Disparar o machetazo | R1: pestaña siguiente en Ajustes |
| L1, L2 o L3 (apretar la palanca) | Correr | L1: pestaña anterior en Ajustes |
| ○ | Agacharse (esquiva cocos y el hielo del yeti) | Volver |
| △ | Cambiar de arma | — |
| ✕ | Saltar | Aceptar |
| Options (o el panel táctil) | Pausa | ○ sigue jugando |
| Cruceta | — | Elegir; a los costados cambia los números y las barras |

Para trepar no hay botón: se camina contra la roca (o se salta contra ella). □ y Create quedan libres. Pantalla completa (F), sonido (M) y depurar (I) siguen en el teclado; en el menú de inicio también hay botones de pantalla completa y sonido. Las palancas tienen zona muerta (20 % para caminar, 15 % para la cámara) y la cámara gira más fino con la palanca a medias. La sensibilidad de Ajustes → Controles vale para el mouse y para la palanca derecha. El control vibra suave al disparar y un poco más al recibir un golpe. Con el control, los textos del juego (la ayuda de la pausa, los avisos) nombran sus botones (○, △, Options) en vez de las teclas.

Lo que Godot no deja usar sin un plugin: los gatillos adaptativos y la barra de luz del DualSense.

## Cómo es una partida

1. Pantalla de inicio → elegir hombre o mujer (mismas habilidades, los dos adultos) → escribir el nombre.
2. Arranca en el sur de la isla con 3 corazones y 5 balas. Hay un sendero hacia el norte.
3. Por el camino hay serpientes, panteras y cocodrilos, cada uno por su lado, balas tiradas y algunos corazones. Ninguno arranca a menos de 20 m del punto de partida. Atacan de a uno: si hay otro cerca, espera a que el primero muera o te pierda, salvo que le pegues: el herido pasa a atacar.
4. A mitad de camino, un río cruza la isla: solo se pasa por el puente, y en la orilla esperan dos cocodrilos.
5. A un costado del sendero, un caminito con antorchas lleva a unas ruinas de piedra: dos panteras cuidan 6 balas de premio (es un desvío opcional).
6. Al norte, un claro con antorchas: el gorila gigante. De lejos tira cocos (hay que agacharse) y de cerca golpea. Ahí van apareciendo balas y corazones.
7. Al vencerlo aparecen el cofre con el oro y el barco en la orilla norte. Con el oro, subir al barco lleva al nivel 2, la montaña, con los puntos, los corazones y las balas que queden.
8. La montaña está en su primera versión y sigue el mapa de `arte-concepto/mapa-nivel-2-montana.png`: la orilla con el barco, el bosque de pinos, tres escalones de roca, la cornisa sobre el barranco (de 2 a 10 m de ancho), la pared, el puente colgante sobre la quebrada y la cima. Son unos 390 m de recorrido y 51 m de subida. Los tres escalones (5 m) y la pared (18 m) se pasan trepando: caminando contra la roca el personaje se agarra solo; con adelante sube, con atrás baja y con izquierda y derecha se mueve por la cara. Colgado no dispara. Desde arriba, caminando hacia el borde, se agarra para bajar. En el bosque hay dos manadas de tres lobos grises: persiguen de a uno, corriendo, y dos tiros los vencen (5 puntos cada uno). Más arriba hay tres cabras monteses, una en la segunda terraza, otra en la tercera y otra en la cornisa: avisan desde lejos (ojos rojos, sacuden la cabeza) y embisten en línea recta, más rápido que el jugador corriendo. Se las esquiva saliendo de su camino o se las frena con un tiro; si topan, sacan un corazón y empujan unos 4 m, que en el borde de un escalón es caerse al de abajo. No bajan de su terraza. Dos tiros las vencen (10 puntos cada una). Dos águilas reales vuelan en círculos, una sobre la pared y otra sobre el puente colgante: cuando el jugador entra en su zona chillan, se quedan aleteando un momento y bajan en picada hacia donde estaba él; se las esquiva moviéndose, y un tiro las baja (2 puntos). Atacan también al que está trepando, que colgado no puede disparar. Todavía no tiene yeti; llegar a la señal de la cima → "¡Ganaste!".
9. Al llegar a la montaña la partida queda guardada: el menú ofrece "Continuar" para seguir desde ahí.
10. Sin corazones → "Inténtalo de nuevo": en la isla se vuelve a empezar desde cero; en la montaña, desde su inicio con lo guardado.

## Reglas (en `scripts/reglas.gd`)

| | Tiros | Machetazos |
| --- | --- | --- |
| Serpiente | 1 (alcanza con medio) | 1 |
| Pantera | 2 | 4 |
| Cocodrilo | 2 | 4 |
| Gorila | 20 | 40 |

- Puntos: serpiente 2, cocodrilo 5, pantera 10, gorila 100. Al terminar (gane o pierda) la partida entra en el top 10 de récords, que se ve en el cartel final y en el menú (se guarda en la compu, en `user://records.json`).
- Balas: arranca con 5, máximo 15, cada bala es un tiro.
- Corazones: 3 como máximo. Cada ataque saca uno; después hay 1,3 s sin recibir daño. Con los 3 corazones, el que está en el piso no se gasta.
- Un tiro que le pega al animal lo empuja en la dirección del tiro (la serpiente 1,6 m, la pantera 1,2 m, el cocodrilo 0,8 m, el gorila 0,4 m); el machete, la mitad. Lo que tarda en volver a acercarse le atrasa el ataque, como mucho medio segundo.
- Gorila: no sale de su claro. Si te quedás justo afuera, te tira cocos igual; si te vas lejos, se vuelve a dormir con la vida que tenía.
- Ajustes (en el menú y en la pausa), en cuatro pestañas. Juego: animales de cada especie, cuántos atacan a la vez (1) y corazones en el camino (4). Gráficos: calidad baja, media o alta. Sonido: volumen de música y de efectos. Controles: sensibilidad del mouse e invertir el eje vertical. Se guardan en `user://ajustes.cfg`, junto con el último nombre y si se jugó a pantalla completa.
- Créditos: en el menú, leídos de `CREDITOS.md`.
- Animales: persiguen → se preparan (los ojos se ponen rojos) → atacan → retroceden unos pasos → esperan → vuelven. Los tiempos están en `scripts/animal.gd` para ajustar probando.

## Capturas

En `arte-concepto/capturas/` hay capturas reales del juego (menú, elección de personaje, selva, animales, gorila, tesoro, barco, victoria y derrota).

## Pruebas automáticas

Con Godot instalado, desde esta carpeta:

```
godot --headless --import                                  # la primera vez
godot --headless res://pruebas/prueba_juego.tscn           # reglas de punta a punta
godot --headless --fixed-fps 60 res://pruebas/bot.tscn     # un bot juega la partida entera
godot res://pruebas/capturas.tscn                          # regenera las capturas (necesita pantalla)
```

- `prueba_juego` revisa las reglas y los menús (199 comprobaciones): tiros y machetazos por animal, empuje de los golpes, turnos de ataque, inicio seguro, cámara con teclado, cocos, gorila, cofre, barco, ajustes, pausa, créditos, victoria y derrota. Termina con `TODO OK`. Usa sus propios archivos de récords y ajustes, así que se pueden correr varias a la vez.
- `prueba_juego` también revisa que el río no se pueda cruzar nadando y que el puente sí.
- `prueba_juego` también revisa el nivel 2: el paso de la isla a la montaña, el guardado y "Continuar", que el sendero tenga piso y límites en todo el recorrido, el puente colgante, la escalada (agarrarse, subir a tirones con la cadera y el torso acompañando, la salida por arriba con esfuerzo, bajar, no disparar colgado, no salirse por los costados), el salto (con E y con ✕, escalones de hasta 1 m, subirse a un borde de 1,4 y 1,6 m colgándose, no a uno de 2,2 m, el río y la baranda del puente), los lobos (manada, persecución de a uno, mordida, vida y puntos), las cabras (aviso, embestida, esquivarla, frenarla con un tiro, que no se caiga de su terraza), las águilas (vuelo en círculos, aviso, picada, esquivarla, ataque al que trepa, un tiro) y el final en la cima.
- `bot` juega con las reglas reales y dice si ganó y en cuánto tiempo, siempre con los ajustes por defecto. Referencia actual (Mac, Godot 4.7.2): gana en 116 segundos de juego, terminando con 3 corazones. Una persona tarda más y recibe más golpes.
- Si una prueba se queda colgada sin terminar, suele ser un error de script: Godot frena esperando al depurador. Conviene correrlas con un límite de tiempo, por ejemplo `perl -e 'alarm 300; exec @ARGV' godot --headless ...`.

## Estructura

```
escenas/        escenas de Godot (.tscn)
scripts/        scripts GDScript (.gd)
  modelo_humano.gd   Nicolás y Valentina: modelo, mochila, armas y animaciones
  modelo_animal.gd   gorila, pantera, serpiente y cocodrilo (cómo se mueve cada uno)
  rio.gd, ruinas.gd  lugares de la isla; isla.gd arma todo lo demás
shaders/        agua del mar y del río
assets/
  sonidos/      música, ambiente y efectos grabados; los recorta tools/preparar_sonidos.py
  modelos/
    personajes_realistas/ Nicolás y Valentina (MakeHuman) y sus animaciones
    animales/   gorila, pantera, cocodrilo, serpiente (Sketchfab)
    armas/      escopeta y machete
    selva/      árboles y plantas tropicales (3TD, pasados a .obj)
    plantas/    helechos, plantas y rocas (Poly Haven)
    playa/      bote y coco
  texturas/     suelo, barro, arena, corteza, piedra y tablas (Poly Haven)
pruebas/        prueba de reglas, bot que juega solo y capturas
tools/          scripts auxiliares (sonidos, importar la selva, pasar DDS a PNG, armar los personajes en Blender)
arte-concepto/  ilustraciones de referencia
```

## Assets de Sketchfab

Los animales vienen de Sketchfab, que pide una cuenta gratis para descargar. Para volver a bajarlos hace falta el token de la cuenta en un archivo `.env` en la raíz del repo (`SKETCHFAB_TOKEN=...`). Ese archivo está en `.gitignore`: **nunca** se sube al repo.

## Exportar (Mac y Linux)

Con las plantillas de exportación instaladas (**Editor → Manage Export Templates → Download**):

```
godot --headless --export-release "macOS" "build/La Isla del Gorila.app"
godot --headless --export-release "Linux" "build/linux/la-isla-del-gorila.x86_64"
```

La carpeta `build/` no se sube al repo. No hay preset de Windows.

## Convenciones

- Commits chicos y descriptivos; una rama por funcionalidad.
- Cada asset nuevo se anota en `CREDITOS.md` con su licencia.
