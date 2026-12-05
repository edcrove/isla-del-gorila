# Revisión general — La Isla del Gorila

Fecha: 4 de diciembre de 2026. Estado del repo: rama `claude/gallant-turing-tgx43m`, sin commitear (los arreglos de esta revisión se suman al trabajo sin commitear de otras sesiones). La revisión anterior, del 18/11, está en el historial de git (commit `2bcd189`).

## Resumen: lo más importante primero

| # | Hallazgo | Estado | Cómo se verificó |
|---|---|---|---|
| 1 | **No se podía ganar la montaña caminando.** La losa del helicóptero tenía un borde de 35 cm: el jugador se frenaba a 6,4 m del centro y la zona para subir llega a 4,5 m. Ahora el borde es una rampa de 1 m. | Arreglado | Medido: antes no sube en 6 s; ahora sube en 1,3 s. Captura antes/después. Prueba nueva |
| 2 | **El yeti estaba girado 180°**: caminaba, golpeaba y tiraba de espaldas al jugador. | Arreglado | Medido (la puntera del pie apuntaba hacia atrás). Captura antes/después. Prueba nueva |
| 3 | **En la cima no había balas**: el yeti aguanta 20 tiros, se llevan 15 como máximo y la subida gasta casi todas. Ahora se reponen como en la zona del gorila. | Arreglado | Medido con el bot: antes perdía siempre sin balas contra el yeti; ahora gana. Prueba nueva |
| 4 | El bot ahora juega el juego entero: gana la isla en 155 s y la montaña en 179 s, sin ayudas. | Arreglado | Medido, 4 corridas iguales |
| 5 | Siete bugs más del final de la montaña (jugador que se baja del helicóptero, tiros del yeti después de morir, estaca que pega agachado, etc.). Ver sección 1. | Arreglado | Leído en el código; 5 con prueba nueva |
| 6 | El sonido de despegue duraba 235 s (5,6 MB) y los 7 s que se oían estaban casi en silencio (−60 dB). Ahora son 12 s del tramo fuerte (0,24 MB). | Arreglado; Ed lo tiene que escuchar | Medido |
| 7 | En la app exportada la soga y los postes del puente salían sin textura: la corteza estaba excluida del paquete. | Arreglado | Medido en el paquete: antes 0 archivos, ahora 6 |
| 8 | Nadie jugó la montaña a mano. Faltan decisiones de balance y sonido del yeti, y del momento en que llega el helicóptero. | Para Ed | — |
| 9 | FPS: isla 59–66, montaña 71–90. Carga: isla 1,4 s, montaña 3,8 s. | Medido | Mac M2 Pro, ventana 3600×2196 |
| 10 | La app exporta sin errores en 17 s y pesa 729 MB (paquete de 583 MB). Se puede bajar a unos 400 MB. | Mejora | Medido |

## Cómo se hizo

1. Corrí `prueba_juego` antes de tocar nada (TODO OK, 244 comprobaciones, 5 min 22 s) y leí toda la salida de Godot de la suite, el bot, las capturas y la app exportada, buscando SCRIPT ERROR, WARNING y recursos faltantes.
2. Extendí el bot (`pruebas/bot.gd`) para que juegue también la montaña: sendero, peleas, trepar las cuatro rocas, el yeti, el cofre y el helicóptero. Así aparecieron los hallazgos 1 y 3.
3. Dos revisiones del código completo, sin ejecutar nada: una de jugabilidad y bugs, y otra de rendimiento y recursos. Verifiqué cada hallazgo antes de actuar.
4. Capturas y FPS: 22 de la montaña (`.medir/rev_dic/montana_rev.tscn`), 24 de la isla y los menús (`.medir/rev_dic/isla_rev.tscn`, copia de `revision.tscn` adaptada al nivel 2), y antes/después de la plataforma (`.medir/rev_dic/plataforma_cap.tscn`).
5. Exporté la app de Mac, leí la lista de archivos del paquete y la abrí sin ventana.
6. Al final, `prueba_juego` da TODO OK con 251 comprobaciones (7 nuevas) y el bot gana los dos niveles.

No escuché el sonido. No jugué a mano.

Las capturas y las hojas están en `arte-concepto/capturas/revision-2026-12-04/`:

| Archivo | Qué tiene |
|---|---|
| `antes-despues.jpg` | Los arreglos visibles: plataforma, yeti y final |
| `montana-1.jpg`, `montana-2.jpg` | La montaña de punta a punta |
| `isla-y-menus.jpg` | Menús, isla, gorila, barco y derrota |
| `yeti-antes-despues.jpg` | Las poses del yeti, de espaldas y de frente |
| `medidas-*.txt` | FPS, llamadas de dibujo, triángulos y memoria de video |

## 1. Bugs

| # | Qué pasaba | Dónde | Gravedad | Estado |
|---|---|---|---|---|
| 1 | La losa de la plataforma (35 cm de escalón) no se podía subir: el jugador no llegaba a la zona de subida del helicóptero. Tampoco el yeti, que quedaba trabado contra ella. | `scripts/montana.gd` `_crear_plataforma` | Alta: no se podía ganar | Arreglado: borde en rampa de 1 m (19°). Prueba "caminando desde el cofre se sube…" |
| 2 | El modelo del yeti mira hacia su +Z y el juego usa −Z como adelante (los personajes ya se giraban, el yeti no). | `scripts/modelo_yeti.gd` | Alta | Arreglado: giro de 180° y caída dada vuelta (sigue cayendo de espaldas). Prueba "el yeti mira hacia adelante" |
| 3 | Sin reposición de balas en la cima. | `scripts/montana.gd` | Alta | Arreglado: copia la regla del gorila (mínimo 8 balas, 3 cada 5 s, un corazón cada 15 s), fuera de la losa. Prueba nueva |
| 4 | Al despegar, la red de seguridad del nivel bajaba al jugador del helicóptero al sendero, cuadro por cuadro, a los 4,7 s. La prueba miraba a los 1,5 s. | `montana.gd` `_physics_process` | Alta | Arreglado: no corre después de ganar. La prueba ahora revisa los 7 s |
| 5 | Si el jugador esperaba en la puerta, entraba a la zona antes de que el helicóptero se posara y nunca subía. | `scripts/helicoptero.gd` | Media | Arreglado: al posarse mira quién está adentro. Prueba nueva |
| 6 | Agachado sobre la losa, la estaca del yeti pegaba igual: volaba a la altura del piso del yeti. | `scripts/yeti.gd` `_tirar` | Media | Arreglado: vuela a la altura del piso del jugador. Prueba nueva |
| 7 | Una estaca o una roca en el aire podía sacar el último corazón después de vencer al yeti. | `yeti.gd`, `proyectil_yeti.gd` | Media | Arreglado: al caer el yeti desaparecen. Prueba nueva |
| 8 | El cofre aparecía en el centro aunque el jugador estuviera parado ahí (es sólido: lo encajaba). | `montana.gd` `_al_vencer_yeti` | Baja | Arreglado: se corre 2,5 m. Sin prueba |
| 9 | La subida al barco y al helicóptero es una llamada diferida y no revisaba si el jugador seguía vivo; en la isla tampoco evitaba subir dos veces. | `isla.gd`, `montana.gd` `_victoria` | Baja | Arreglado. Sin prueba |
| 10 | La textura de la corteza estaba excluida del paquete y la usa el puente. | `export_presets.cfg` | Media, solo en la app exportada | Arreglado. Verificado en el paquete |
| 11 | Al salir, Godot avisa "ObjectDB instances leaked": es la música que sigue sonando al cerrar, no un error del juego. | `Sonido` | Ninguna | Sin cambios |

El aviso "Primero agarrá el tesoro" del helicóptero no puede salir nunca: el helicóptero llega recién al abrir el cofre. No es un error, pero hay que decidir (ver "Para Ed").

## 2. Jugabilidad

**El flujo completo funciona.** Isla → barco → montaña → yeti → cofre → helicóptero → ¡Ganaste!, jugado por el bot con las reglas reales.

| Nivel | Tiempo del bot | Corazones al final | Rocas trepadas |
|---|---|---|---|
| Isla | 155 s | 3 | — |
| Montaña | 179 s | 3 | 4 |

Lo que confirma `prueba_juego`:

- Morir en la isla reinicia en la isla.
- Morir o reiniciar en la montaña la empieza otra vez con lo que se traía al llegar.
- Ganar vuelve a la isla y borra lo guardado.
- La pausa está bloqueada con el jugador muerto o en el final.
- Los animales no alcanzan a quien trepa a 1 m o más.
- El arma de golpe es machete en la isla y pico en la montaña.

Qué vio el bot y conviene decidir:

1. **Se puede llegar a la montaña con 0 balas.** En una corrida, el bot gastó todas con el gorila (la zona deja de reponer cuando el gorila cae) y la primera manada de lobos lo mató con el pico a los 15 s. Con las balas que quedaban en el claro, llegó con 5 y ganó.
2. **El yeti es duro sin balas.** De cerca golpea a 2,4 m (más 1 m de tolerancia). El borde de su zona (16 m) deja 1 m hasta el límite de la cima: quien retrocede derecho queda acorralado. Hay que esquivarlo de costado.
3. **La estaca pega si uno se para justo cuando pasa por arriba**, porque sigue tocando la cabeza. El bot tuvo que esperar a que se alejara 1,5 m.
4. Morir con el yeti obliga a subir otra vez desde la orilla: 390 m y 4 rocas, unos 2 minutos.

## 3. Cómo se ve

### Montaña

- Personajes de Tripo con abrigo, de cerca: bien, sin cortes ni piezas flotando (`montana-1.jpg`, 02 y 03).
- Lobos, puente y pared trepada: se leen bien de noche. La pared tiene relieve.
- **Yeti:** ahora encara al jugador y se le ve la cara. Las poses rugir, tirar y golpe al piso se ven casi iguales a los 0,45 s: los dos brazos arriba. En las 6 poses de cerca no vi auto-intersecciones.
- **Helicóptero:** se posa bien sobre la losa y levanta nieve. Con el jugador adentro no asoma nada: las ventanas son opacas y desde arriba no se ve (capturas 18 a 20). El despegue se ve con el helicóptero inclinado alejándose.
- El cartel ¡Ganaste! de la montaña usa la imagen del barco de la isla.

### Isla y menús

- Igual que el 3/12: menú, ajustes, selección, pausa con Reiniciar y Salir, derrota.
- Siguen abiertos de `AUDITORIA_VISUAL.md`:
  - Punto 8: la selección muestra los personajes en cajas negras.
  - El gorila se ve como una masa oscura y facetada.
- El texto del menú ("Cruzá la selva, vencé al gorila y escapá con el tesoro") no menciona la montaña.

### HUD

- Corazones, balas, aguante, brújula, barra del jefe ("Yeti") y "Llevás el oro" se ven bien en los dos niveles.
- Con el golpe de un tiro, el yeti destella rojo (sigue funcionando después del cambio de rendimiento).

## 4. Rendimiento

Medido en la Mac M2 Pro: ventana 3600×2196, escala 3D 0,67, sin sincronía vertical, con el editor de Godot abierto.

| Lugar | FPS | Peor cuadro | Memoria de video |
|---|---|---|---|
| Isla: inicio | 60 | 17,9 ms | 1.283 MB |
| Isla: selva | 59 | 17,7 ms | 1.287 MB |
| Isla: río | 63 | 16,8 ms | 1.287 MB |
| Isla: pelea con el gorila | 66 | 19,5 ms | 1.386 MB |
| Montaña: orilla | 71 | 15,6 ms | 892 MB |
| Montaña: bosque con lobos | 71 | 16,2 ms | 893 MB |
| Montaña: trepando la pared | 73 | 15,4 ms | 892 MB |
| Montaña: puente | 85 | 13,8 ms | 892 MB |
| Montaña: pelea con el yeti | 86 | 23,4 ms | 1.104 MB |
| Montaña: helicóptero posado | 90 | 13,2 ms | 1.039 MB |

- **Carga:** isla 1,4 s y montaña 3,8 s, las dos con el cartel de carga.
- **Arreglado, sin medir aparte:**
  - La capa del destello de golpe ya no se dibuja siempre (era cada animal dibujado dos veces: unos 97.000 triángulos en la montaña, cerca de un millón en la isla).
  - El cofre y el helicóptero se cargan durante la pelea con el yeti, como el barco en la isla. Antes se cargaban de golpe al ganar.
- **El peor cuadro de la pelea con el yeti (22 a 30 ms en tres corridas)** no tiene la causa medida; el promedio no se resiente (86 FPS).
- Qué más se puede bajar está en "Mejoras".

## 5. Exportación y tamaño

- La exportación de Mac termina sin errores ni avisos en 17 s.
- **Tamaño:** la app pesa 729 MB, con un paquete de 583 MB y 787 archivos. El 3/12 eran 678 MB, todavía sin el yeti ni los helicópteros. Lo que pesaba 1.360 MB en la revisión del 18/11 ya no corresponde.
- **Arranque:** la app exportada arranca y corre el menú sin errores (`--headless --quit-after 600`).
- **Qué entra al paquete:** no entran `recursos-nivel-2/`, `.medir/`, `arte-concepto/`, `build/`, `tools/` ni `pruebas/`.
- **Lo que más pesa y se puede sacar o achicar:**

| Qué | Cuánto | Cómo |
|---|---|---|
| Modelos y texturas de MPFB (Valentina y Nicolás) que ya no usa nadie: el juego usa los de Tripo | 183 MB | Excluirlos del paquete (el machete usa `metal_gastado_*`: moverlo antes) |
| Texturas del cofre a 4096 px (el resto del juego tiene tope 2048) | 50 MB | `size_limit=2048` y reimportar |
| Música a 320 kbps | 13 MB | Pasarla a 160 kbps |

- La app no está notarizada: en otra Mac va a pedir permiso para abrirse.
- No hay preset de Windows.

## 6. Pruebas

- `prueba_juego`: TODO OK con 251 comprobaciones (eran 244).
- Pruebas nuevas:
  - Se sube caminando a la plataforma y al helicóptero.
  - El jugador va arriba todo el despegue.
  - Si esperaba en la puerta, sube apenas se posa.
  - Agachado sobre la losa, la estaca pasa por arriba.
  - Hay balas en la cima durante la pelea.
  - Al caer el yeti, sus tiros desaparecen.
  - El yeti mira hacia adelante.
- **Bot:**
  - `godot --headless --fixed-fps 60 --path . res://pruebas/bot.tscn` juega los dos niveles. `-- montana` juega solo la montaña y `-- detalle` cuenta cada golpe y cada bala.
  - Termina con código 0 si gana.
  - Cuenta los "empujones" (veces que hubo que moverlo por estar trabado): hoy 0.
- `.medir/revision.tscn` (el script de capturas del 18/11) se cuelga al zarpar, porque ahora el barco cambia a la montaña. La copia `.medir/rev_dic/isla_rev.tscn` ya está adaptada.
- Sin prueba: el cofre corrido y la subida con el jugador muerto (arreglos 8 y 9).

## Qué falta

### Para Ed (decisiones, arte o jugar a mano)

1. **Jugar la montaña a mano**, entera. Nadie lo hizo todavía. Mirar sobre todo la pelea con el yeti y la trepada de la pared con el águila.
2. **Cuándo llega el helicóptero.** Hoy llega al abrir el cofre, y por eso el aviso "Primero agarrá el tesoro" no sale nunca. Las opciones:
   - que llegue al caer el yeti, como el barco cuando cae el gorila;
   - dejarlo como está y borrar el aviso.
3. **Balance del yeti:**
   - 40 de vida (20 tiros);
   - tira cada 2,8 s (1,6 s furioso);
   - la reposición de balas en la cima, que agregué copiando la del gorila: confirmarla o sacarla;
   - morir obliga a volver a la orilla, sin punto de control en la cima.
4. **Sonido:**
   - escuchar el despegue nuevo (tramo del segundo 163 al 175 del original);
   - el yeti usa los sonidos del gorila y la estaca el del coco;
   - en la montaña suena la música de la selva y no hay música de jefe.
5. **Arte:**
   - las poses del yeti (rugir, tirar y golpe al piso) se parecen mucho;
   - el cartel ¡Ganaste! de la montaña muestra el barco;
   - el AW101 a tamaño real es el doble que el AS350;
   - manos y pies al trepar no apoyan;
   - las rocas no se parecen a la referencia.

Más, de menor peso:

- Llegar a la montaña con 0 balas (¿un mínimo al llegar?).
- Cada muerte en la montaña agrega una fila a los récords.
- Una cabra en el borde de arriba puede tirar al que termina de trepar (probable, sin probar).
- El HUD no muestra el oro de la isla en la montaña.
- El texto del menú no menciona la montaña.
- Notarizar la app y armar el preset de Windows.

### Mejoras (claras, pero cambian cómo se ve o son trabajo largo)

1. **Tamaño:** sacar los modelos de MPFB del paquete (−183 MB), las texturas del cofre a 2048 (−50 MB) y la música a 160 kbps (−13 MB). Quedaría en unos 340 MB.
2. **Memoria de video:** las texturas de los personajes de Tripo y del yeti están sin comprimir (unos 134 MB en la montaña; comprimidas, unos 22 MB). Hay que mirar la cara de cerca después.
3. **Montaña:**
   - los pinos son un solo MultiMesh para todo el bosque, como eran las plantas de la isla: repartirlos en celdas;
   - el terreno es una sola malla de 62.000 triángulos: partirlo en bloques;
   - el suelo lee 25 texturas por píxel.
   
   Hoy da 71–90 FPS, así que no urge.
4. **Calidad gráfica:** los pinos no bajan con la calidad Baja o Media (no están en el grupo `arboles`); la nevada calcula 2.100 copos en el procesador.
5. **Editor:** `import_etc2_astc` genera 900 MB de texturas en `.godot/imported` que la app de Mac no usa. Apagarlo obliga a reimportar todo.

## Orden sugerido

1. Ed juega la montaña a mano y decide los puntos 2 y 3 de "Para Ed": cuándo llega el helicóptero y el balance del yeti.
2. Sonido del yeti y música de jefe.
3. Achicar el paquete: MPFB fuera, cofre a 2048, música (unos 340 MB).
4. Poses del yeti y cartel de victoria de la montaña.
5. Rendimiento de la montaña (pinos en celdas), solo si en otra máquina da menos de 60 FPS.
