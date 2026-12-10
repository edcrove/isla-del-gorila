# Plan del nivel 2 — La montaña

Fecha: 26 de noviembre de 2026. Sale de las decisiones de Ed de ese día, del mapa `arte-concepto/mapa-nivel-2-montana.png`, de la ficha `arte-concepto/referencia-personajes-montana.png` y de las situaciones de `arte-concepto/referencia-situaciones-montana/`.

Este documento es un plan. Los recursos se bajaron el 26/11 a `recursos-nivel-2/` (ver su `LEEME.md`) y se revisaron sin abrir Godot; ninguno está probado dentro del juego.

## Dónde estamos

| Qué | Estado |
|---|---|
| Diseño del nivel (8 zonas del mapa) | Aprobado |
| Etapa 1: montaña recorrible, llegada en barco, guardado, "Continuar" | Hecha y commiteada (`99a51c3`); `prueba_juego` en TODO OK con 150 comprobaciones |
| Escalada | Empezada y frenada: el código a medio hacer está guardado como parche, fuera del repo. El repo quedó en el último estado probado |
| Animales, yeti, tesoro, helicóptero, ropa de montaña, nieve | Sin hacer: lo que planifica este documento |
| El juego se cerró solo una vez (26/11, 12:53) | Sin explicar. Ver "Lo primero" |

## Lo primero: el cierre solo

La segunda vez que Ed abrió la montaña, la ventana se cerró sola y dejó cientos de avisos de recursos sin liberar. No se pudo reproducir con cinco formas de cerrar el juego (salida normal, salida al cargar, Ctrl+C y dos señales), ni en la montaña ni en la isla.

1. Volver a abrir la montaña desde la terminal y, si se cierra sola, guardar las primeras 50 líneas de la salida: ahí está la causa. La vez anterior solo quedó el final.
2. Sospechas, de más a menos probable: dos ventanas del juego abiertas a la vez (la primera llevaba 45 minutos y cada una usa cerca de 1,5 GB de memoria de video); un error al armar el terreno con poca memoria; el cierre de la otra ventana.
3. Hasta resolverlo, no se abren ventanas de Godot desde las sesiones sin avisar.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Resolver el cierre solo | Poder abrir Godot | 1 |
| 1 | Bajar y revisar los recursos (modelos, texturas, animaciones, sonidos) | OK de Ed para bajar | 3 |
| 2 | Escalada en los escalones y la pared | Animación de trepar (etapa 1) | 6 |
| 3 | Lobo y cabra montés | Modelos (etapa 1) | 4 |
| 4 | Águila real | Modelo (etapa 1) | 4 |
| 5 | Yeti con sus tres ataques | Modelo (etapa 1) | 6 |
| 6 | Tesoro y helicóptero | Yeti (etapa 5) | 3 |
| 7a | Follaje y rocas: pinos nevados de verdad (hoy son conos), texturas en el suelo, los escalones, la pared y las rocas sueltas (hoy son ruido y el set con musgo de la isla), hielo | Texturas y pinos ya bajados (falta el hielo) | 5 |
| 7b | Nieve y efectos: nevada, ventisca, huellas, aliento, sonidos de lobo y cabra | Nada | 5 |
| 8 | Ropa de montaña de los dos personajes | Blender, sesiones de personajes | Sin estimar (ver abajo) |

Total sin la ropa: unas 37 horas de sesión (la 7 se partió en dos el 28/11, a pedido de Ed: follaje y rocas aparte). La ropa va en paralelo, porque la hacen otras sesiones.

## Recursos

Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los modelos de Sketchfab se bajan con la cuenta de Ed; las descargas en glTF son lentas y el `.glb` baja rápido.

### Modelos

| Para | Candidato | Autor | Licencia | Triángulos y animaciones | Riesgo |
|---|---|---|---|---|---|
| Lobo gris | [Animated Wolf Scene](https://sketchfab.com/3d-models/animated-wolf-scene-5d55506494e5460eaadf04370e07cd5c) | Roo (roo3d) | CC-BY 4.0 | 11.776; correr, caminar, quieto, acechar, sentado | Bajo: bajado y revisado. Falta animación de mordida |
| Lobo gris (reserva) | [Alpha wolf](https://sketchfab.com/3d-models/eabfb1220f3d4c4c88f3216bcf3d3bd0) | PrinceAli | CC-BY | 6.542; 2 animaciones | Sin revisar |
| Cabra montés | [Ibex run](https://sketchfab.com/3d-models/ibex-run-0e053d8eb11747eba0009cd1eeebb4b1) | Rainbow Yoshi Gun | CC-BY 4.0 | 27.136; solo correr; textura de 512 px | Dudoso: bajado y revisado. Se ve bien, pero no tiene esqueleto (la animación deforma la malla), trae una sola animación y el archivo nombra a otro autor |
| Águila real | [animated EAGLE](https://sketchfab.com/3d-models/animated-eagle-8fb150270adb45aa9653e857f3fa351b) | Asim3d | CC-BY 4.0 | 3.858; un vuelo | Medio: bajada y revisada. Es un águila calva (cabeza blanca): hay que oscurecerle la cabeza |
| Águila (reserva) | [White Eagle Animation Fast Fly](https://sketchfab.com/3d-models/30203bf39e5145f19c79e83c550139d3) | GremorySaiyan | CC-BY | 3.128; un vuelo | Es blanca |
| Yeti | "The Abominable Snowman" (modelo B), retocado por código | jebals.bro | CC-BY 4.0 | 30.000; sin esqueleto ni animaciones | Elegido por Ed el 26/11. Falta esqueleto, animaciones y el pelo largo (sombreador en Godot) |
| Yeti (descartado) | "the yeti" de toro ardido modelos 3d | — | Figura como CC-BY | 20.482; 43 animaciones | Descartado y borrado: su material se llama como una textura del juego comercial Black Desert; es una copia |
| Helicóptero | [AS350 B2](https://sketchfab.com/3d-models/as350-b2-76cf31c232bf4514ab1794d28a2b0ee1) | Artyotrix | CC-BY 4.0 | 5.739; sin animación | Bajo: bajado y revisado. Rojo, de rescate, en 6 piezas; el rotor se gira por código |
| Pinos | [Snow Pine Tree and Bush Pack LOWPOLY](https://sketchfab.com/3d-models/7afc4ca23dd84adea90dc0ba8506c500) | EFX (evan4129) | CC-BY 4.0 | 1.246 entre tres pinos nevados y un arbusto | Bajo: bajado y revisado |
| Pinos (reserva) | [Pine tree](https://sketchfab.com/3d-models/e52769d653cd4e52a4acff3041961e65) | sheh5262 | CC-BY 4.0 | 2.173 | Verde, sin nieve |
| Rocas | Rock 07 y Rock 09 de Poly Haven | Poly Haven | CC0 | 27.830 y 23.280 | Bajo. Hoy se usa el set con musgo de la isla |

Los pinos de Poly Haven (de 0,4 a 17 millones de triángulos) quedan descartados por peso.

### Texturas

| Para | Candidato | Fuente | Licencia |
|---|---|---|---|
| Nieve del suelo | Snow 02, Snow Field Aerial | Poly Haven | CC0 |
| Roca de los escalones, la pared y la cornisa | Rock Face 03, Aerial Rocks 02, Rock 06 | Poly Haven | CC0 |
| Hielo del río y de los flancos | Sin candidato en Poly Haven; buscar en ambientCG ("Ice", "Snow") | ambientCG | CC0 |

Se bajan a 2048 px, como las de la isla. Hoy el suelo no usa texturas: nieve y roca salen de un ruido en `shaders/montana_suelo.gdshader`.

### Animaciones del personaje

| Para | Candidato | Licencia | Nota |
|---|---|---|---|
| Subirse al borde | [Universal Animation Library 2](https://quaternius.itch.io/universal-animation-library-2), de Quaternius, versión gratis (42 animaciones) | CC0 | Trae "ClimbUp 1m": el último tirón para subirse a la roca. No trae un trepar en bucle. Sin bajar: itch.io no dejó por comando; son 17 MB a mano |
| Trepar en bucle | Sin candidato gratis. La versión paga de la misma librería (14,99 dólares, más de 130 animaciones) podría traerlo; no se pudo ver su lista | — | Plan B, sin costo: la animación de nadar que ya está en el juego, con el cuerpo levantado contra la roca (es lo que quedó a medio hacer) |

### Sonidos

| Para | Candidato | Licencia |
|---|---|---|
| Aullido de lobo | ["Wolf", NPS Sound Gallery](https://www.nps.gov/subjects/sound/sounds-wolf.htm) | Dominio público |
| Chillido del águila | ["Bald Eagle", NPS Sound Gallery](https://www.nps.gov/subjects/sound/sounds-bald-eagle.htm) (es de águila calva, sirve igual) | Dominio público |
| Helicóptero | ["2 helicopters, start and takeoff #1"](https://bigsoundbank.com/2-helicopters-start-and-takeoff-1-s2732.html) y "Helicopter #2", BigSoundBank | CC0 |
| Viento de montaña | Categoría "Wind" de BigSoundBank | CC0, sin elegir |
| Cabra, rugido del yeti, pasos en la nieve, hielo que se rompe | Sin buscar | — |

## Cómo se hace cada cosa

### Escalada (etapa 2)

1. Los tres escalones y la pared dejan de ser rampas: pasan a ser bloques de roca de 5 y 18 m con la cara vertical.
2. Caminando contra la cara, el personaje se agarra solo. Con adelante sube, con atrás baja y con izquierda y derecha se mueve por toda la cara. Arriba queda parado sobre la roca; desde arriba, caminando hacia el borde, se agarra para bajar.
3. Colgado no dispara: el arma se guarda. La cámara se acomoda detrás, mirando la roca.
4. Los flancos de la montaña no se trepan: solo los bloques del camino.
5. Pruebas: se agarra al caminar contra la roca; no dispara colgado; llega arriba; baja; no se sale por los costados.

Avance (26/11, 17:30): hecha y probada sin ventana. `prueba_juego` termina en TODO OK con 165 comprobaciones (15 de escalada). Falta verla en pantalla: la animación es la de nadar con el cuerpo levantado contra la roca, y las rocas son bloques lisos con textura de piedra. Commit `9b903e2`.

### Lobo y cabra montés (etapa 3)

- Son dos especies nuevas en `animal.gd` y `modelo_animal.gd`, con el mismo ciclo que los animales de la isla: persigue, avisa, ataca, retrocede.
- Lobo: toma el lugar del cocodrilo (4 de vida, 5 puntos), pero rápido y en grupo de tres en el bosque. Como no trae animación de mordida, el ataque es un salto corto hecho por código.
- Cabra montés: toma el lugar de la pantera (4 de vida, 10 puntos). Embiste en línea recta y empuja; en la cornisa de 2 m eso es el peligro.
- Los animales no trepan: cada tramo entre rocas tiene los suyos, y no cruzan los límites del paso.
- Avance (26/11, 23:20): el lobo está hecho y probado sin ventana (`prueba_juego` en TODO OK, 175 comprobaciones, 10 del lobo): dos manadas de tres en el bosque, 1,6 m de largo, corre a 5,5 m/s, salta al atacar. Sin ver en pantalla y sin sonido propio. Commiteado el 27/11 (`5b77484`). La cabra montés sigue esperando la decisión 2.
- Cabra (27/11): nueva búsqueda en Sketchfab; comparación en `recursos-nivel-2/hoja_cabras.jpg`. Candidata nueva sin bajar: [fantasy ram animation](https://sketchfab.com/3d-models/fantasy-ram-animation-4961d2ac3ad84420881e4aab5dee3940) de Blam577895, CC-BY 4.0, 3.070 caras, 9 animaciones, cuernos de íbice, aspecto pintado a mano. Bajada el 27/11 a `recursos-nivel-2/cabra_b/` y revisada: 24 huesos, 3.068 triángulos, animaciones idle, walk, run, Idle01, Idle02, hit, attack, Attack01 y Death; vista en `recursos-nivel-2/hoja_cabra_b.jpg`. Duda de origen: el archivo nombra a otro autor ("hino", perfil que ya no existe). Ed dio el OK el 27/11. Descartadas: "COTW goat" (sacada de un juego comercial), "Mountain goat" de WildMesh_3D (no comercial, 2 animaciones) y "Animated Goat" de 3d_Tech (cabra de granja).

- Avance (27/11, 11:25): la cabra está hecha y probada sin ventana (`prueba_juego` en TODO OK, 189 comprobaciones, 14 de la cabra). Tres cabras: segunda terraza, tercera terraza y parte ancha de la cornisa. Pasta mientras nadie la molesta; a 8 m avisa 0,8 s (ojos rojos, sacude la cabeza) y embiste derecho a 10 m/s hasta 13 m. Se esquiva saliendo de su camino (0,9 m a cada lado) o se frena con un tiro. Si topa: un corazón y un empujón de unos 4 m (en el borde de un escalón, el jugador cae al de abajo). No baja de su terraza ni persigue al que está en otro nivel. 4 de vida, 10 puntos. Sin ver en pantalla y sin sonido propio. Commiteada el 27/11 (`dacd64e`). No hay regla de caerse al barranco: los límites invisibles de la cornisa siguen frenando al jugador.

### Águila real (etapa 4)

- Comportamiento nuevo (`scripts/aguila.gd`): vuela en círculos a 12 m, baja en picada hacia el jugador, pega y vuelve a subir. Un tiro la mata (1 de vida, 2 puntos, como la serpiente).
- Ataca también al que está trepando; como colgado no se dispara, hay que soltarse o apurar la subida.
- Vuela por código: el modelo solo aporta el aleteo.
- Avance (27/11, 12:45): hecha y probada sin ventana (`prueba_juego` en TODO OK, 199 comprobaciones, 10 del águila). `scripts/aguila.gd`. Dos águilas: una sobre el pie de la pared (vuela a 22 m, por encima del borde) y otra sobre el medio del puente (a 12 m). Círculo de 8 m de radio a 6 m/s; zona de 14 m alrededor de su lugar; chilla y aletea 0,8 s, baja a 15 m/s hacia donde estaba el jugador, alcanza a 1 m del pecho, sube a 8 m/s y planea 2 s antes de repetir. 1 de vida, 2 puntos. El modelo era un águila calva: se le recoloreó la textura (`recursos-nivel-2/herramientas/retocar_aguila.py`, vista en `recursos-nivel-2/hoja_aguila.jpg`). Chillido: el de NPS, 2,5 s. De paso: un golpe recibido colgado ya no deja un empujón guardado para cuando el jugador se suelta. Sin ver en pantalla y sin commitear.
- Vista en pantalla (28/11): capturas en `arte-concepto/capturas/montana-animales/` (8 a 13; las `-juntos` muestran el águila y el personaje en el mismo cuadro). La del puente también pega. Con la cámara del juego el águila aparece recién a unos 2 m del golpe; Ed decidió (28/11) dejarla así, sin marca en el suelo: el aviso es el chillido y la brújula. Sin commitear.

### Yeti (etapa 5)

Hereda la pelea del gorila (zona circular, se despierta al entrar, barra de vida, se duerme si el jugador se va) y cambia los ataques. Pedido de Ed: lanza hielo, rocas y nieve.

| Ataque | Cómo viaja | Cómo se esquiva | Qué hace si pega |
|---|---|---|---|
| Estaca de hielo | Recta y rápida, a la altura del pecho | Agachándose, como los cocos | Saca un corazón |
| Roca | En arco; cae, rebota y rueda unos metros | Corriéndose de costado; la sombra marca dónde cae | Saca un corazón y empuja |
| Bola de nieve | En arco, lenta y grande; al caer deja una mancha de nieve | Saliendo de la mancha | No saca corazones: frena al jugador unos segundos |

- De cerca golpea el suelo, como el gorila.
- Con menos de la mitad de la vida alterna los tres ataques más seguido.
- La base es `coco.gd`: los tres proyectiles comparten un script con el tipo como parámetro.
- Vida y puntos: los del gorila (40 medios tiros, 100 puntos), a ajustar probando.

### Tesoro y helicóptero (etapa 6)

1. Al caer el yeti aparece el cofre (el mismo de la isla) al costado de la cima.
2. Con el tesoro, el helicóptero baja a una plataforma de roca junto a la cima, con el rotor girando y nieve levantada.
3. Subir al helicóptero termina la partida: despega, la cámara lo sigue, y sale el cartel "¡Ganaste!" con el récord.
4. Código: `scripts/helicoptero.gd`, copiado de `barco.gd` (zona de subida, aviso si falta el tesoro, salida animada).

### Nieve y aspecto (etapa 7)

- Avance 7a (28/11): hechos los pinos nevados (modelo de EFX en lugar de los conos), la nieve y la roca con texturas de Poly Haven en el suelo, los escalones, la pared y las rocas sueltas (roca gris con nieve arriba). Sombreador `shaders/montana_suelo.gdshader`, texturas vistas desde los tres ejes. Capturas antes y después en `arte-concepto/capturas/montana-etapa-7a/`. `prueba_juego` en TODO OK. Falta el hielo (textura sin bajar). Sin commitear.

| Efecto | Cómo |
|---|---|
| Nevada | Partículas que acompañan a la cámara, como las luciérnagas de la isla; más densas en la cima |
| Ventisca en la cornisa y la cima | Las mismas partículas, más rápidas y de costado, con niebla más cerrada |
| Huellas | Marcas que el jugador deja al caminar y que se borran a los segundos |
| Aliento | Una nubecita cada pocos segundos, en el jugador y en los animales |
| Polvo de nieve | Al correr, al caer un proyectil del yeti y bajo el helicóptero |
| Pinos, roca, hielo | Reemplazar los pinos de conos por el modelo, y el ruido del suelo por las texturas |
| Picos del fondo | Mejorar el cielo pintado o sumar montañas lejanas de verdad |
| Bordes de la ladera | Sacar las mesetas rectas que se ven desde arriba |

### Ropa de montaña (etapa 8)

La hacen las sesiones de personajes, en Blender con MPFB, igual que la ropa actual.

1. Cada personaje suma una variante "montaña" en `PERSONAJES` de `tools/blender_mpfb.py`: mismo cuerpo y misma cabeza, otra ropa.
2. Prendas a conseguir en los packs de MakeHuman (CC0 o CC-BY): campera o parka, guantes enteros, gorro de lana, bufanda. El pantalón, las botas, el cinturón y la mochila se reutilizan.
3. El gorro tapa casi todo el pelo: la variante puede llevar un pelo más simple debajo.
4. Se exporta a un archivo aparte por personaje (por ejemplo `valentina_montana.gltf`) y el juego elige el modelo según el nivel.
5. Vale la regla de siempre: primero la forma en gris validada por Ed, después las texturas.
6. Sin estimar: la ropa del nivel 1 llevó 4 vueltas por personaje.

## Dificultad (auditoría del 7/12)

Pedido de Ed: cada nivel más difícil que el anterior. Medido con un bot que juega como un chico (tarda en reaccionar y erra la mitad de los tiros), el camino de la montaña era más fácil que el de la isla: 0 golpes contra 2,8. Cambios, sin commitear: tercera manada de lobos (tramo 5) con dos pilas de balas antes; lobo de 5,5 a 6,5 m/s y aviso de 0,5 a 0,4 s; tercera águila sobre la cornisa angosta; corazón nuevo en la cima cada 25 s en vez de 15. Resultado: 4,7 golpes en la montaña contra 3 en la isla, y el bot de siempre sigue ganando. Detalle y tabla en `AUDITORIA_JUEGO_2026-12-07.md`.

## Pendiente para más adelante

- Antorchas de fuego en canasta, como en la referencia del puente, en lugar de las bolas de luz. Decidido por Ed (28/11): se hace más adelante y para los dos niveles a la vez (la isla y la montaña usan la misma `Fabrica.antorcha`).

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Yeti: Ed eligió el B (26/11, 17:01) y pidió acercarlo a la referencia. Hecho por código: `recursos-nivel-2/yeti_candidatos/yeti_azulado_retocado.glb` (hoja `recursos-nivel-2/hoja_yeti_b.jpg`). No tiene esqueleto. DECIDIDO (26/11, 17:12): se le pone con Mixamo, más adelante; queda pendiente de Ed. Pasos en `recursos-nivel-2/LEEME.md` | Hecho: Mixamo, con `yeti_candidatos/yeti_b_para_mixamo.zip` |
| 2 | Cabra montés dudosa (sin esqueleto, una animación, autor que no coincide): usarla igual, seguir buscando, o cambiar de animal | Seguir buscando; si no aparece, usarla solo para correr y embestir |
| 3 | Trepar: animación de nadar adaptada (gratis) o comprar la librería completa | Probar primero la de nadar |
| 4 | Cuándo se puede volver a abrir Godot. DECIDIDO (26/11, 17:13): sin ventana sí (pruebas); con ventana todavía no | Hecho en parte: falta el permiso para abrir ventanas (capturas y el cierre solo) |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo.
- No se toca `.medir/puntos/`, `tools/blender_mpfb.py` ni los modelos de personajes desde la sesión del nivel.
