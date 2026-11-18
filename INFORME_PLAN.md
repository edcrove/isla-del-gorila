# Informe del plan — La Isla del Gorila

Fecha: 18 de noviembre de 2026, 20:10. Cubre lo hecho ese día sobre `PLAN_JUEGO.md`. Las fases 1 (ropa) y 9 (cara, cuello y hombros) siguen en curso en las sesiones de personajes; este informe se actualiza cuando cierren.

## Estado por fase

| Fase | Estado | Resultado |
|---|---|---|
| 0. Punto de partida | Hecha | Todo lo suelto quedó commiteado por tema |
| 1. Ropa de Valentina y Nicolás | En curso | Valentina: 1 de 4 vueltas. Nicolás: manos cerradas sobre la escopeta; botas, mochila y pelo pendientes |
| 2. Jugabilidad y bugs | Hecha | 12 arreglos, cada uno con prueba |
| 3. Balas, corazones y HUD | Hecha | Cartuchos rojos en el suelo, amuleto, HUD sin marcos |
| 4. Rendimiento y calidad | Hecha, salvo 1 | De 24–28 a 52–58 FPS en calidad alta. Falta aligerar el personaje |
| 5. Luz, niebla y suelo | Hecha | 4 vueltas más las ruinas |
| 6. Animales, barco y arma | Hecha, salvo 1 | Pantera, serpiente y barco nuevos. El gorila sigue facetado |
| 7. Lo que falta | Hecha | Ajustes de sonido y controles, créditos, cartel de carga, menús |
| 8. Cierre | En curso | Este informe; falta actualizarlo al cerrar las fases 1 y 9 |
| 9. Cara, cuello y hombros | Encargada | 4 vueltas por personaje, a cargo de las sesiones de personajes |

## Números

| Medida | Antes | Ahora |
|---|---|---|
| FPS en esta Mac (M2 Pro), calidad alta | 24–28 | 52–58 |
| FPS en calidad media / baja | no existía | 66–74 / 87–101 |
| Memoria de video | 2.100 MB | 1.360–1.660 MB |
| Tamaño de la app | 1,4 GB | 616 MB |
| Comprobaciones de `prueba_juego` | 73 | 120 |
| Bot (animales por defecto) | gana en 128 s | gana en 116 s |

## Qué se hizo

- **Jugabilidad:** inicio sin animales a 20 m; cámara con Z y X o coma y punto, y que acompaña al caminar; el golpe empuja al animal según su tamaño en lugar de atrasar la mordida; el herido toma el turno; el gorila tira cocos desde el borde de su zona y se duerme si el jugador se va.
- **Bugs:** morir agachado, pantalla final que se salteaba, corazón gastado con vida llena, pausa después de morir, "Nuevo récord" con 0 puntos, pausa al perder el foco.
- **Ajustes:** pantalla con pestañas Juego, Gráficos, Sonido y Controles, en el menú y en la pausa.
- **Aspecto:** suelo en una sola superficie con barro, charcos y arena; luna más fuerte y niebla azul en capas; ruinas con musgo; pantera, serpiente y barco nuevos; balas y corazones con forma real.
- **Rendimiento:** plantas por celdas, escalado espacial con pelo recortado, árboles con distancia de dibujo, texturas a 2048 px, barco y cofre cargados de fondo.
- **Menús:** créditos leídos de `CREDITOS.md`, cartel de carga, pausa con reiniciar y salir, selección con teclado, nombre y pantalla completa recordados.

## Qué no se hizo o quedó a medias

| Tema | Estado | Por qué |
|---|---|---|
| Personaje con menos triángulos (252.000) | Sin hacer | Depende de que cierren la ropa y la cara; después se reduce en Blender |
| Gorila con hombros facetados | Sin hacer | Se probó recalcular normales y no cambia: el modelo tiene 5.500 triángulos. Hace falta otro modelo |
| Serpiente nueva | A medias | No apareció una gratis con animaciones utilizables; se engrosó la actual |
| 60 FPS en calidad alta | A medias | Quedó en 52–58. La fase 5 costó unos 5 FPS |
| Suelo con relieve | Sin hacer | Sigue plano; ver el plan a futuro |
| Exportación para Linux | Sin probar | Se exportó a `build/linux/`, pero no se corrió en la HP |

## Sin verificar

- No se jugó ninguna partida a mano. Todo está cubierto por pruebas automáticas, el bot y capturas.
- El movimiento en pantalla (pelo recortado, bordes de las hojas, cámara que acompaña) no se vio en movimiento.
- El cierre de dedos sobre la escopeta se revisó en Nicolás y no en Valentina.
- Las correcciones posteriores a la vuelta 4 de la fase 5 (manchas del claro, río menos azul, ruinas) no se volvieron a puntuar con codex.
- Calidad media y baja se midieron en esta Mac, no en la MacBook Neo ni en la HP.

## Sonido, para revisar después

No se evaluó: no se puede escuchar desde las pruebas. Para la revisión:

1. Que cada cosa tenga su sonido: disparo, sin balas, machete, golpe, cada animal, coco, pasos, recoger bala y corazón, cofre, barco, victoria y derrota.
2. Que la música cambie al despertar el gorila y vuelva al vencerlo o al alejarse.
3. Volúmenes relativos entre música, ambiente y efectos con los ajustes en 8 y 10.
4. El sonido no tiene posición: un animal lejano suena igual que uno cercano.

## Plan a futuro

Ordenado por cuánto se nota jugando.

1. **Probarlo con Nicolás y Valentina.** Una partida de cada uno en la Mac y otra en la HP. Anotar dónde se traban, si la cámara con teclado alcanza y si la dificultad es la que quieren. Es lo que más información da y no se hizo.
2. **Cerrar personajes (fases 1 y 9).** Al terminar, reducir triángulos de botas, mochila y cuerpo oculto. Vale unos 8 FPS.
3. **Suelo con relieve.** Raíces, troncos caídos y hojas grandes como mallas sembradas (modelos CC0), sin tocar las colisiones. Es lo que más separa al juego de las referencias.
4. **Gorila y serpiente nuevos.** Buscar modelos con más detalle y animaciones separadas; si no hay gratis, evaluar uno pago.
5. **Reflejos y sombras de contacto.** Probar reflejos en pantalla y oclusión ambiental solo en calidad alta, midiendo FPS antes y después.
6. **Sonido.** La revisión de arriba, y sonido con posición para los animales.
7. **Requisitos pendientes de decidir con los chicos:** si atacan varios animales a la vez por defecto, si se reaparece en el puente al morir, y el segundo nivel.
8. **Distribución.** Notarizar la app de Mac si se la van a pasar a otra gente, y agregar el preset de Windows si hace falta.

Los pendientes puntuales de cada fase visual están en `arte-concepto/evidencia/fase-5/PENDIENTE.md` y, cuando cierre, en `arte-concepto/evidencia/fase-9/`.
