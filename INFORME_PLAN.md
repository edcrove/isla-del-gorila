# Informe del plan — La Isla del Gorila

Fecha: 19 de noviembre de 2026, 07:40. Cubre lo hecho el 18 y la madrugada del 19 sobre `PLAN_JUEGO.md`. Las fases 1 (ropa) y 9 (cara, cuello y hombros) cerraron esa madrugada, y también la tarea 4.03 (personaje más liviano). No queda ninguna tarea del plan en curso.

## Estado por fase

| Fase | Estado | Resultado |
|---|---|---|
| 0. Punto de partida | Hecha | Todo lo suelto quedó commiteado por tema |
| 1. Ropa de Valentina y Nicolás | Hecha | 4 vueltas cada uno. Valentina: busto, correas y musculosa. Nicolás: botas, manos sobre la escopeta, mochila y pelo de espaldas |
| 2. Jugabilidad y bugs | Hecha | 12 arreglos, cada uno con prueba |
| 3. Balas, corazones y HUD | Hecha | Cartuchos rojos en el suelo, amuleto, HUD sin marcos |
| 4. Rendimiento y calidad | Hecha, sin llegar a 60 FPS | De 24–28 a 52–58 FPS en calidad alta el día 18. Los personajes pasaron de 250.000 a unos 138.000 triángulos, sin ganar FPS |
| 5. Luz, niebla y suelo | Hecha | 4 vueltas más las ruinas |
| 6. Animales, barco y arma | Hecha, salvo 1 | Pantera, serpiente y barco nuevos. El gorila sigue facetado |
| 7. Lo que falta | Hecha | Ajustes de sonido y controles, créditos, cartel de carga, menús |
| 8. Cierre | Hecha | Este informe y la app reinstalada el 19 a las 05:32 |
| 9. Cara, cuello y hombros | Hecha, sin llegar a la referencia | 4 vueltas por personaje y un plan a futuro de cada uno. Se parecen más, pero no quedaron iguales |

## Números

| Medida | Antes | Ahora |
|---|---|---|
| FPS en esta Mac (M2 Pro), calidad alta | 24–28 | 52–58 |
| FPS en calidad media / baja | no existía | 66–74 / 87–101 |
| Memoria de video | 2.100 MB | 1.360–1.660 MB |
| Tamaño de la app | 1,4 GB | 622 MB |
| Triángulos de Valentina / Nicolás | 255.620 / 244.466 | 142.043 / 133.573 |
| Comprobaciones de `prueba_juego` | 73 | 120 |
| Bot (animales por defecto) | gana en 128 s | gana en 116 s |

## Qué se hizo

- **Jugabilidad:** inicio sin animales a 20 m; cámara con Z y X o coma y punto, y que acompaña al caminar; el golpe empuja al animal según su tamaño en lugar de atrasar la mordida; el herido toma el turno; el gorila tira cocos desde el borde de su zona y se duerme si el jugador se va.
- **Bugs:** morir agachado, pantalla final que se salteaba, corazón gastado con vida llena, pausa después de morir, "Nuevo récord" con 0 puntos, pausa al perder el foco.
- **Ajustes:** pantalla con pestañas Juego, Gráficos, Sonido y Controles, en el menú y en la pausa.
- **Aspecto:** suelo en una sola superficie con barro, charcos y arena; luna más fuerte y niebla azul en capas; ruinas con musgo; pantera, serpiente y barco nuevos; balas y corazones con forma real.
- **Rendimiento:** plantas por celdas, escalado espacial con pelo recortado, árboles con distancia de dibujo, texturas a 2048 px, barco y cofre cargados de fondo.
- **Personajes (fases 1 y 9):** Valentina con pelo recogido y mechones ondulados hasta la mandíbula, ojos gris azulado, cara en óvalo, cuello más corto y hombros más anchos. Nicolás con piel bronceada pareja en cara y cuerpo, barba castaña más densa en bigote y mentón, pelo castaño con menos volumen, cabeza más chica, cuello más grueso y hombros más anchos. Las hojas de cada vuelta, contra la referencia, están en `arte-concepto/evidencia/fase-9/`.
- **Menús:** créditos leídos de `CREDITOS.md`, cartel de carga, pausa con reiniciar y salir, selección con teclado, nombre y pantalla completa recordados.

## Qué no se hizo o quedó a medias

| Tema | Estado | Por qué |
|---|---|---|
| Personaje con menos triángulos | Hecho, sin el efecto esperado | Cada personaje bajó un 45 % y se ve igual (hojas en `arte-concepto/evidencia/fase-4/`). Los FPS no cambiaron: 47/46/48/50 antes y 47/47/49/51 después, medidos en las mismas condiciones. El personaje es el 2,5 % de los 9,7 millones de triángulos por cuadro; la estimación de 8 FPS de la revisión estaba mal |
| Personajes iguales a la referencia | A medias | Después de 4 vueltas de cara siguen distintos: piel lisa y pareja, pelo con borde en jirones, barba de Nicolás pintada y sin volumen, frente alta de Valentina. El detalle está en los dos `PLAN_FUTURO_<quien>.md` |
| Gorila con hombros facetados | Sin hacer | Se probó recalcular normales y no cambia: el modelo tiene 5.500 triángulos. Hace falta otro modelo |
| Serpiente nueva | A medias | No apareció una gratis con animaciones utilizables; se engrosó la actual |
| 60 FPS en calidad alta | A medias | Quedó en 52–58 el día 18 (la fase 5 costó unos 5 FPS). El 19 se midió 47–51, con el juego instalado y Blender abiertos a la vez; no se repitió con la máquina libre |
| Suelo con relieve | Sin hacer | Sigue plano; ver el plan a futuro |
| Exportación para Linux | Sin probar | Se exportó a `build/linux/`, pero no se corrió en la HP |

## Sin verificar

- No se jugó ninguna partida a mano. Todo está cubierto por pruebas automáticas, el bot y capturas.
- El movimiento en pantalla (pelo recortado, bordes de las hojas, cámara que acompaña) no se vio en movimiento.
- El cierre de dedos sobre la escopeta se revisó en Nicolás y no en Valentina.
- Las caras se revisaron en hojas quietas con luz de estudio, no dentro del juego ni en movimiento.
- Con la escopeta en las manos, a los dos personajes les queda un dedo apuntando hacia abajo por debajo del arma (`arte-concepto/evidencia/fase-4/manos_escopeta_aligerados.jpg`). No se comparó con una captura anterior; no parece venir del aligerado, porque aparece igual con guante y sin guante.
- Qué limita los FPS se midió el 19 a las 07:30 (sección de abajo), con el juego instalado y Blender abiertos; la base repetida 6 veces varió 0,1 ms. No se midió en la MacBook Neo ni en la HP.
- Entre las 20:02 y las 23:10 del 18 el import de Godot quedó viejo y dos vueltas de personaje se dieron por verificadas con el modelo anterior. Desde entonces cada vuelta se revisó con un import comprobado por fecha de archivo.
- Las correcciones posteriores a la vuelta 4 de la fase 5 (manchas del claro, río menos azul, ruinas) no se volvieron a puntuar con codex.
- Calidad media y baja se midieron en esta Mac, no en la MacBook Neo ni en la HP.

## Qué limita los FPS en calidad alta

Medido el 19 a las 07:30 en la selva (z = 40) y frente al gorila, apagando de a una cosa, sin cambiar el juego. Ventana de 3600 × 2196. Los archivos con todas las líneas están en `.medir/limite/` y las escenas son `.medir/limite_fps.tscn`, `limite_personaje.tscn` y `limite_animales.tscn`.

El límite es la placa de video: de los 21,3 ms de cada cuadro en la selva, la CPU usa 1,7 ms para dibujar y 1 ms para los animales. No hay un solo culpable: hay cuatro bloques de 3,5 a 4,7 ms. Para 60 FPS hacen falta 16,7 ms, o sea bajar 4,7 ms en la selva y 2,6 ms frente al gorila.

| Qué se apagó | ms que ahorra en la selva | ms que ahorra frente al gorila |
|---|---|---|
| Resolución del 3D de 0,67 a 0,5 | 4,5 | 4,7 |
| Plantas y árboles (árboles 2,3; plantas 1,8) | 4,7 | 2,4 |
| Todas las sombras (luna 2,7; linterna 0,8) | 3,7 | 2,9 |
| Personaje y su linterna (linterna 1,8; efecto de piel 1,15) | 3,6 | 3,2 |
| Las 16 luces sin sombra | 1,0 | 2,5 |
| Escalado MetalFX (pasando a bilineal) | 1,2 | 1,5 |
| Glow | 0,8 | 0,8 |
| Suavizado de bordes | 0,6 | 0,5 |
| HUD | 0,6 | 0,7 |
| Niebla en volumen | 0,4 | 0,5 |
| Animales (dibujarlos; moverlos cuesta 1 ms de CPU) | 0,4 | 0,1 |
| Suelo, partículas, bancos de niebla | 0 a 0,1 | 0 a 0,3 |

Los ahorros se pisan entre sí y no se suman. Lo que se aprendió:

- Cada megapíxel dibujado cuesta unos 2,7 ms: 9,5 de los 21,3 ms dependen de la resolución. Con la ventana en 1920 × 1080 da 91 FPS.
- El cuerpo del personaje cuesta 1,3 ms por el efecto de piel (dispersión de la luz), que agrega una pasada a toda la pantalla; por eso bajar triángulos no cambió nada. El resto de sus 37 mallas no se nota.
- La sombra de la luna vuelve a dibujar 5,3 de los 9,9 millones de triángulos del cuadro.
- El suelo y la niebla en volumen, que parecían caros, casi no cuestan.
- Con la isla entera oculta da 120 FPS justos; no se sabe si es un tope de la pantalla o costo real.
- Frente al gorila, al activar los animales, la física midió 12,8 ms una vez; en la selva midió 1,1 ms y no se repitió. Los FPS no bajaron en ninguno de los dos casos.

## Sonido, para revisar después

No se evaluó: no se puede escuchar desde las pruebas. Para la revisión:

1. Que cada cosa tenga su sonido: disparo, sin balas, machete, golpe, cada animal, coco, pasos, recoger bala y corazón, cofre, barco, victoria y derrota.
2. Que la música cambie al despertar el gorila y vuelva al vencerlo o al alejarse.
3. Volúmenes relativos entre música, ambiente y efectos con los ajustes en 8 y 10.
4. El sonido no tiene posición: un animal lejano suena igual que uno cercano.

## Plan a futuro

Ordenado por cuánto se nota jugando.

1. **Probarlo con Nicolás y Valentina.** Una partida de cada uno en la Mac y otra en la HP. Anotar dónde se traban, si la cámara con teclado alcanza y si la dificultad es la que quieren. Es lo que más información da y no se hizo.
2. **Personajes.** Lo que más acerca las caras a la referencia: barba con tarjetas de pelo en Nicolás, atlas de pelo con mechones más llenos en los dos, y piel con más variación de brillo y sombra. Ver `arte-concepto/evidencia/fase-9/PLAN_FUTURO_valentina.md` y `PLAN_FUTURO_nicolas.md`.
3. **Suelo con relieve.** Raíces, troncos caídos y hojas grandes como mallas sembradas (modelos CC0), sin tocar las colisiones. Es lo que más separa al juego de las referencias.
4. **Gorila y serpiente nuevos.** Buscar modelos con más detalle y animaciones separadas; si no hay gratis, evaluar uno pago.
5. **Llegar a 60 FPS en calidad alta.** Con lo medido, probar juntos los cambios que menos se ven: piel sin dispersión, linterna sin sombra, menos alcance en las luces extra y resolución del 3D en 0,6. Medir y comparar capturas antes de dejarlo.
5b. **Reflejos y sombras de contacto.** Probar reflejos en pantalla y oclusión ambiental solo en calidad alta, midiendo FPS antes y después.
6. **Sonido.** La revisión de arriba, y sonido con posición para los animales.
7. **Requisitos pendientes de decidir con los chicos:** si atacan varios animales a la vez por defecto, si se reaparece en el puente al morir, y el segundo nivel.
8. **Distribución.** Notarizar la app de Mac si se la van a pasar a otra gente, y agregar el preset de Windows si hace falta.

Los pendientes puntuales de cada fase visual están en `arte-concepto/evidencia/fase-5/PENDIENTE.md` y en `arte-concepto/evidencia/fase-9/`.
