# Recursos del nivel 2, para revisar

Bajados el 26 de noviembre de 2026 con el OK de Ed. Todavía no están en el juego: esta carpeta tiene `.gdignore`, así que Godot no la importa. Cuando uno se use, se copia a `assets/` y su crédito pasa a `CREDITOS.md`.

Se revisaron sin abrir Godot: licencia y autor dentro de cada archivo, triángulos, huesos, animaciones, nombres de materiales y la miniatura de Sketchfab (`hoja_modelos.jpg`).

## Modelos

| Carpeta | Modelo | Crédito | Triángulos | Animaciones | Veredicto |
|---|---|---|---|---|---|
| `lobo/` | Animated Wolf Scene | "Animated Wolf Scene" (https://sketchfab.com/3d-models/animated-wolf-scene-5d55506494e5460eaadf04370e07cd5c) by Roo (https://sketchfab.com/roo3d), CC-BY 4.0 | 11.776, 44 huesos | sentado, acechar, correr, quieto, caminar | Sirve. Sin mordida: el ataque se hace por código |
| `lobo_reserva/` | Alpha wolf | "Alpha wolf" (https://sketchfab.com/3d-models/eabfb1220f3d4c4c88f3216bcf3d3bd0) by PrinceAli (https://sketchfab.com/PrinceAli), CC-BY 4.0 | 6.542, 43 huesos | aullido, caminata amenazante | Reserva: es casi negro y no corre. El aullido puede servir |
| `cabra_montes/` | Ibex run | "Ibex run" (https://sketchfab.com/3d-models/ibex-run-0e053d8eb11747eba0009cd1eeebb4b1) by Rainbow Yoshi Gun (https://sketchfab.com/yoshi2024-2025), CC-BY 4.0 | 27.136, sin huesos | una sola (correr), hecha deformando la malla | Dudoso: se ve bien, pero no tiene esqueleto, trae una sola animación y el archivo nombra a otro autor (Zazuyoshi). Origen sin aclarar |
| `cabra_b/` | fantasy ram animation | "fantasy ram animation" (https://sketchfab.com/3d-models/fantasy-ram-animation-4961d2ac3ad84420881e4aab5dee3940) by blam (https://sketchfab.com/Blam577895), CC-BY 4.0 | 3.068, 24 huesos | 9: idle, walk, run, Idle01, Idle02, hit, attack, Attack01, Death | Bajado el 27/11 y revisado. Cuernos de íbice, pelo pintado a mano. Duda de origen: el archivo nombra como autor a "hino (Slava251114)", perfil que hoy da 404 (puede ser un cambio de nombre de la misma cuenta, sin confirmar); la cuenta tiene 206 modelos desde junio de 2026 y la página no trae descripción. Vista en `hoja_cabra_b.jpg` |
| `aguila/` | animated EAGLE | "animated EAGLE" (https://sketchfab.com/3d-models/animated-eagle-8fb150270adb45aa9653e857f3fa351b) by Asim3d (https://sketchfab.com/Asim3d), CC-BY 4.0 | 3.858, 86 huesos | un vuelo | Sirve con retoque: es un águila calva (cabeza blanca); para águila real hay que oscurecerle la cabeza |
| `helicoptero/` | AS350 B2 | "AS350 B2" (https://sketchfab.com/3d-models/as350-b2-76cf31c232bf4514ab1794d28a2b0ee1) by Artyotrix (https://sketchfab.com/Artyoptrix), CC-BY 4.0 | 5.739, 6 piezas | ninguna | Sirve: rojo, de rescate, con las piezas separadas para girar el rotor |
| `helicoptero_aw101/` | AW101 | "Animated AW101 helicopter" (https://sketchfab.com/3d-models/e8453a0b5a7d43c985cc43f5bf9f7f0f) by Aditya Voxel (https://sketchfab.com/Adityakm), CC-BY 4.0 | 4.738 | "Take 001": gira los dos rotores | Segunda opción, para comparar: gris militar, 22,8 m (el doble del AS350) |
| `pinos_nevados/` | Snow Pine Tree and Bush Pack LOWPOLY | "Snow Pine Tree and Bush Pack LOWPOLY" (https://sketchfab.com/3d-models/7afc4ca23dd84adea90dc0ba8506c500) by EFX (https://sketchfab.com/evan4129), CC-BY 4.0 | 1.246 entre 7 piezas | ninguna | Sirve: tres pinos con nieve y un arbusto, livianos |
| `pino/` | Pine tree | "Pine tree" (https://sketchfab.com/3d-models/e52769d653cd4e52a4acff3041961e65) by Andriy Shekh (https://sketchfab.com/sheh5262), CC-BY 4.0 | 2.173 | ninguna | Reserva: verde, sin nieve |

Descartado y borrado: el yeti ("the yeti", toro ardido modelos 3d). Su material se llama `EBlackDesertcharactertextureM0002_Gorilla_0001.dds`: es una copia de un personaje del juego comercial Black Desert, aunque en Sketchfab figure como CC-BY.

### Otros yetis (búsqueda del 26/11 a las 15:10, a pedido de Ed)

Unos 350 resultados de Sketchfab revisados (yeti, pie grande, hombre de las nieves, trol, simio gigante), más poly.pizza e itch.io. La mayoría son copias de juegos (Diablo, League of Legends, Plants vs. Zombies, GTA, Gorilla Tag) y quedaron fuera. Ninguno es a la vez yeti, realista, con esqueleto y con animaciones. Hoja: `hoja_yetis.jpg`. Finalistas en `yeti_candidatos/`:

| Letra | Archivo | Crédito | Triángulos | Esqueleto y animaciones | Veredicto |
|---|---|---|---|---|---|
| A | `yeti_gorila_blanco.glb` | "yeti" (https://sketchfab.com/3d-models/22a583684d0747dea9159b8c69f5c0a9) by sudo-self, CC-BY 4.0 | 33.706 | Sin esqueleto | El que más se parece a la referencia. Hay que ponerle esqueleto antes de usarlo. Parece hecho con un generador de modelos (sin confirmar) |
| B | `yeti_azulado.glb` | "The Abominable Snowman" (https://sketchfab.com/3d-models/93c5b990efb345f29b01f6903828b799) by jebals.bro, CC-BY 4.0 | 30.000 | Sin esqueleto | Hecho con el generador Meshy (lo dice su descripción). Hay que ponerle esqueleto |
| C | sin guardar | "Yeti" (https://sketchfab.com/3d-models/cdd922dfbd21473984d6e6bb979ba7e1) by wdylewski, CC-BY 4.0 | 499.955 | Sin esqueleto | Muy lindo pero 90 veces más pesado que el gorila; habría que aliviarlo y ponerle esqueleto |
| D | `trol.glb` | "Troll" (https://sketchfab.com/3d-models/bceb1cb47186457c8571a23e6aff1b8e) by SJunior3d, CC-BY 4.0 | 10.467 | 117 huesos; idle, idle_break, walk, run, attack1, attack2, take_damage, death | Único listo para usar hoy. Es un trol marrón sin pelo y con garrote: no es un yeti |
| E | `pie_grande_hielo.glb` | "Lowpoly bigfoot" (https://sketchfab.com/3d-models/a85b050494a14d8aa7a5a94c82a6176c) by Sololopenko, CC-BY 4.0 | 3.410 | 25 huesos (esqueleto de Mixamo); una animación | Estilo de caras planas, distinto al resto del juego |
| F | sin guardar | "Yeti Giant" (https://sketchfab.com/3d-models/b33ebfbcff0d48b6b22fb18a4ceeb169) by zhaohaoxuanzhao16, CC-BY 4.0 | 4.792 | 43 huesos; una animación (quieto) | De dibujito |
| G | sin guardar | "Gorilla primal rage animated" by Kalani.Foxworthy | 59.154 | 110 huesos; 15 animaciones | No usar: es un personaje del juego comercial Primal Rage rehecho por un fan |

Un modelo con esqueleto de persona (como el de Mixamo) puede usar las 43 animaciones que ya tiene el juego (`animaciones_humanoide.glb`: caminar, puñetazos, empujar, lanzar un hechizo, golpe recibido, muerte). Sin probar.

### Yeti elegido: B, retocado (26/11, 17:10)

Ed eligió el B y pidió acercarlo a la referencia de la cima (`arte-concepto/referencia-situaciones-montana/5-cima-yeti.png`). Comparación: `hoja_yeti_b.jpg`.

- `yeti_candidatos/yeti_azulado_retocado.glb`: el B con la textura rehecha (2048 px: pelaje crema con mechones, cara, manos y pies gris oscuro, ojos apagados) y otras proporciones (brazos 24 % más largos y gruesos, piernas 20 % más cortas, pecho y espalda 13 % más anchos, cabeza 10 % más grande con cresta). Mismos 30.000 triángulos. Mide 1,92 m de alto; el tamaño final se da en el juego.
- Se hace con `herramientas/retocar_yeti.py` (entrada: `yeti_azulado.glb`), sin Blender ni Godot. `herramientas/dibujar_glb.py` dibuja cualquier `.glb` en cuatro vistas. Los dos se corren con `uv run --with pillow --with numpy --with scipy python -I <script> ...`.
- `yeti_candidatos/yeti_b_para_mixamo.zip`: el retocado en OBJ con su textura, para subirlo a Mixamo y que le ponga esqueleto.
- PENDIENTE de Ed (decidido el 26/11 a las 17:12: Mixamo, más adelante). Pasos, unos 10 minutos:
  1. Entrar a https://www.mixamo.com con la cuenta de Adobe.
  2. "Upload character" y elegir `yeti_candidatos/yeti_b_para_mixamo.zip`.
  3. Poner las marcas que pide (mentón, muñecas, codos, rodillas, ingle) y seguir hasta que el yeti se mueva.
  4. "Download": formato FBX Binary, pose T-pose. Guardarlo en `yeti_candidatos/`.
  5. Avisar a la sesión del nivel 2; las animaciones se eligen después, en la misma web.
- Lo que el retoque no da: pelo largo que sobresale (va con un sombreador de capas en Godot), postura encorvada sobre los nudillos (va con la animación), colmillos grandes.
- Sin abrir en Godot. El relieve de tetillas y ombligo sigue en la malla, apenas visible.

## Texturas (Poly Haven, CC0, 2048 px: color, relieve y rugosidad)

| Carpeta | Textura | Enlace |
|---|---|---|
| `textura_snow_02/` | Snow 02 | https://polyhaven.com/a/snow_02 |
| `textura_rock_face_03/` | Rock Face 03 | https://polyhaven.com/a/rock_face_03 |
| `textura_aerial_rocks_02/` | Aerial Rocks 02 | https://polyhaven.com/a/aerial_rocks_02 |

## Sonidos (`sonidos/`)

| Archivo | Crédito | Licencia |
|---|---|---|
| `lobo_aullido_nps.mp3` | "Wolf", NPS, NPS Sound Gallery (https://www.nps.gov/subjects/sound/sounds-wolf.htm) | Dominio público |
| `aguila_nps.mp3` | "Bald Eagle", NPS, NPS Sound Gallery (https://www.nps.gov/subjects/sound/sounds-bald-eagle.htm) | Dominio público |
| `helicoptero_despegue_bigsoundbank_2732.mp3` | "2 helicopters, start and takeoff #1", BigSoundBank.com (https://bigsoundbank.com/2-helicopters-start-and-takeoff-1-s2732.html) | CC0 |
| `helicoptero_bigsoundbank_0264.mp3` | "Helicopter #2", BigSoundBank.com (https://bigsoundbank.com/helicopter-2-s0264.html) | CC0 |

No se escucharon: solo se comprobó que son archivos de audio válidos.

## Sin bajar

- Animaciones "Universal Animation Library 2 [Standard]" de Quaternius (CC0, 17 MB): itch.io no dejó bajarlas por comando. Se bajan a mano desde https://quaternius.itch.io/universal-animation-library-2 ("Download Now", "No thanks, just take me to the downloads"). La versión gratis trae 42 animaciones; de trepar solo tiene "ClimbUp 1m" (el último tirón para subirse), no un trepar en bucle.
- Hielo, viento, rugido del yeti, pasos en la nieve, balido: sin candidato todavía.
