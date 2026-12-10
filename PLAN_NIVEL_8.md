# Plan del nivel 8 — El Amazonas inundado (final)

Fecha: 7 de diciembre de 2026. Sale de las ideas para tres niveles más que Ed pidió el 6/12 y aprobó pasar a plan el 7/12: selva amazónica inundada, de noche con tormenta eléctrica; piraña, mono aullador y nutria gigante; jefe final un jaguar; arma secundaria una lanza. Es el último nivel: cierra el juego.

Este documento es un plan. No hay código, modelos ni recursos bajados. El arte concepto va a `arte-concepto/nivel-8/`. Todo lo que no salió de Ed va como propuesta simple marcada **[Decide Ed]**, a la espera de su OK.

## Dónde estamos

| Qué | Estado |
|---|---|
| Idea (bioma, animales, jefe, arma) | Propuesta el 6/12; Ed pidió referencias y plan |
| Recorrido y zonas | Propuesto en este documento |
| Arte concepto: mapa, estética, animales y ropa | Primeras referencias de codex (6/12): `arte-concepto/nivel-8/hoja-1-mapa.jpg`, `hoja-2-estetica.jpg`, `hoja-3-animales.jpg`, `hoja-4-ropa.jpg`. Rumbo sin aprobar. En la ficha de ropa la mochila de él aparece dos veces en la fila de equipo |
| Vistas para Tripo, salida, créditos | Sin empezar |
| Código, modelos, sonidos | Sin empezar; va después del nivel 7 |

## Diseño

### Las reglas que se heredan

- Mismo objetivo que los niveles 1 a 7: cruzar, vencer al jefe, agarrar el tesoro y escapar.
- **Entrada** [Decide Ed]: la lancha del nivel 7 entra por un río ancho y amarra en el muelle de una casa sobre pilotes. Se guarda al llegar; el menú "Continuar" lleva al Amazonas; morir vuelve al muelle.
- **Daño** (de `scripts/reglas.gd`): un tiro de escopeta saca 2 medios tiros, la lanza 1 (como el machete). "2 balas" es vida 4; "1 bala" es vida 2.
- Corazones, balas y cajas de balas: como en los otros niveles (3 corazones, 5 balas al empezar, 15 como máximo).

### Recorrido: 7 zonas

Unos 400 m, como los niveles anteriores. La dificultad viene de los animales, del agua honda y del agua que sube.

| # | Zona | Qué hay | Animales | Vale de otros niveles |
|---|---|---|---|---|
| 1 | Río | Río ancho de agua marrón, casa de madera sobre pilotes con muelle. Caja de balas y corazón | Ninguno | Playa negra, fiordo |
| 2 | Bosque inundado | Agua a la rodilla; el camino va por raíces altas y tablones junto a un canal hondo y oscuro | 2 cardúmenes de 4 pirañas en el canal | Río de lava, témpanos |
| 3 | Dosel bajo | Árboles gigantes con lianas, ramas bajas sobre el camino | 6 monos aulladores (dos grupos de 3) | Selva con macacos |
| 4 | Lago | Agua negra con nenúfares gigantes y troncos caídos que hacen de puente | 2 familias de 3 nutrias gigantes | Tundra con bueyes |
| 5 | Ceibo gigante | Un árbol enorme con raíces como paredes y un tronco caído para trepar (reusa la escalada de la montaña) | Ninguno: es la zona del agua que sube | Acantilado de hielo, ladera de ceniza |
| 6 | Claro del jaguar | Claro inundado entre raíces de higuerón; ramas gruesas por encima | El jaguar | Cráter del Komodo |
| 7 | Tesoro y salida | El cofre aparece sobre una raíz alta; el barco de río espera en un muelle | Ninguno | Lancha, trineo |

**Hora del día** [Decide Ed]: noche con tormenta eléctrica y lluvia fuerte; los relámpagos iluminan todo cada tanto. La alternativa es una tarde de lluvia gris verdosa.

**Luz de noche**: como es de noche, puede haber faroles en la casa sobre pilotes y en el barco final, y los protagonistas llevan linterna de cabeza. Los relámpagos son la luz grande y el momento de ver lo que está lejos.

**Lo nuevo: el agua que sube** [Decide Ed]: al pasar la zona 4 el agua sube 60 cm en 10 s, con aviso (trueno fuerte y el agua que se pone a correr). Los tablones de la zona 5 quedan bajo el agua y hay que seguir por las raíces y el tronco caído. Quedarse en el agua honda más de 2 s atrae pirañas: muerden una vez y se van.

### Animales

Mismo ciclo que los animales de los otros niveles (`animal.gd`): ve al jugador, avisa, ataca, retrocede. Los animales no salen de su zona.

| Animal | Reemplaza a | Vida [Decide Ed] | Cuántos y dónde | Cómo se comporta | Aviso | Si pega | Puntos |
|---|---|---|---|---|---|---|---|
| Piraña | Escorpión, serpiente | 1 (1 bala) | 2 cardúmenes de 4 en el canal | Solo en el agua honda. Si el jugador entra o se queda cerca del borde, el cardumen sale a morder y vuelve al fondo. Se las puede bajar cuando saltan | El agua burbujea y se ven aletas rojas, 0,5 s | Medio corazón por mordida | 1 |
| Mono aullador | Macaco, búho | 2 (1 bala) | 2 grupos de 3 en el dosel | Se queda arriba, en las ramas, y **tira frutos y ramas** en arco, como los cocos del gorila. No baja nunca | Aúlla fuerte; la sombra marca dónde cae, 1 s | Un corazón | 3 |
| Nutria gigante | Bueyes, hienas | 4 (2 balas) | 2 familias de 3 en el lago | En grupo: nadan rápido y salen del agua a morder a la orilla o al tronco donde está el jugador; después se zambullen y salen por otro lado | Chillido agudo de grupo y estela en el agua, 0,3 s | Un corazón y un empujón (puede tirar al agua) | 5 |

### El jefe: el jaguar

Hereda la pelea de los jefes anteriores: zona circular, se despierta al entrar, barra de vida, se calma si el jugador se va. Vida 120 (60 tiros; meta de la sección "Dificultad"), 150 puntos por ser el último, a ajustar probando. Todo **[Decide Ed]**.

| Ataque | Cómo es | Aviso | Cómo se esquiva | Si pega |
|---|---|---|---|---|
| Salto desde arriba | Espera en una rama gruesa y salta sobre el jugador | Gruñido bajo y la rama se sacude, 1 s; un relámpago lo deja ver | Saliendo de debajo de la rama | Un corazón y lo tira al piso |
| Zarpazo y mordida (de cerca) | Dos zarpazos y una mordida | Se agacha y mueve la cola, 0,5 s | Alejándose a más de 3 m | Un corazón cada uno |
| Emboscada en el agua | Se sumerge; solo se ven los ojos; sale a morder desde el agua | Los ojos brillan con el relámpago y se acercan, 1 s | Subiéndose a una raíz alta | Un corazón y un empujón |
| Carrera en zigzag | Corre de costado a costado por el claro y se tira encima | Ruge, 0,8 s | Saliendo de su camino en el último cambio | Un corazón y un empujón |

**Fases**

| Fase | Vida | Qué cambia |
|---|---|---|
| 1 | 100 % a 50 % | Salto desde arriba, zarpazo y carrera, con 3 s de pausa |
| 2 | Menos de 50 % | Ruge y el agua del claro sube: suma la emboscada en el agua y el **salto encadenado** (cambia de rama y vuelve a saltar enseguida, aviso de 0,6 s). Un rayo derriba un árbol del claro y deja un tronco nuevo para subirse. La pausa baja a 1,5 s |

- Lo propio de la pelea es que el jaguar casi nunca está a la vista: las ramas y el agua son su escondite, los relámpagos lo muestran.
- Código: `scripts/jaguar.gd` sobre la base de la pantera del nivel 1 (felino, ya tiene modelo y animaciones) y de las ramas como puntos de salto.

### La salida: el barco de río y el final del juego [Decide Ed]

1. Al caer el jaguar aparece el cofre sobre una raíz alta.
2. Con el tesoro, el barco de río de dos cubiertas toca la bocina y prende las luces.
3. Subir termina el juego: en la cubierta se ven los **ocho cofres** de los ocho niveles; el barco sale por el río mientras la tormenta se va y aparece el amanecer; la cámara lo sigue.
4. Sale el cartel "¡Ganaste el juego!" con el récord total y después los **créditos** (los mismos de `CREDITOS.md`, más los nombres que Ed quiera poner).
5. Barco de madera blanco y verde, con faroles, sin logos.
6. Código: `scripts/barco_final.gd`, copiado de `barco.gd`; los créditos, una pantalla nueva que lee `CREDITOS.md`.

Si alguna vez se juega un nivel suelto desde el menú, el barco muestra solo los cofres ganados.

### Arma secundaria: la lanza

Lanza de madera con punta de acero. Variante **[Decide Ed]**: estocada hacia adelante con más alcance que el machete, con animación nueva. Si se prefiere no animar nada nuevo, el machete de siempre (ya está en la ficha de ropa).

### Ropa de selva inundada de los protagonistas

Mismo cuerpo y cara que en los otros niveles; cambia la ropa [Decide Ed], según `hoja-4-ropa.jpg`: campera de lluvia con capucha, mojada y brillante (verde oscuro él, bordó ella), linterna de cabeza, pantalón cargo arremangado a media pierna y botas de goma verde. La mochila de siempre. Regla de siempre: primero la forma en gris validada por Ed, después las texturas.

## Dificultad

Pedido de Ed (7/12): cada nivel más difícil que el anterior. La tabla de los niveles 3 a 8 está en `PLAN_NIVEL_6.md`, sección "Dificultad". Las columnas de 6 a 8 son propuesta mía **[Decide Ed]**, siguiendo la subida pareja de la auditoría del 7/12.

| Medida | Nivel 7 volcán (meta) | Nivel 8 Amazonas (meta) |
|---|---|---|
| Animales en el camino | 20 a 22 | 20 a 24 |
| Tiros que hacen falta / balas tiradas | 1,5 a 1,7 | 1,5 a 1,8 |
| Rapidez del que persigue más rápido (m/s; el jugador corre a 8) | 7,5 | 7,6 |
| Aviso más corto antes de morder (s) | 0,28 | 0,25 |
| Vida del jefe (medios tiros) | 110 | 120 |
| Ataques distintos del jefe (con los de la fase 2) | 6 | 6 |
| Corazón nuevo en la pelea final, cada | 50 s | 55 s |
| Golpes que recibe el bot torpe (promedio) | 14 a 16 | 16 a 18 |
| El bot de siempre gana | Sí | Sí |

Para este nivel: 20 animales (8 pirañas, 6 monos, 6 nutrias); nutria a 7,6 m/s en el agua con aviso de 0,3 s; jaguar con vida 120. Lo que más lo separa del anterior es el agua: lo que muerde desde abajo, el agua que sube y un jefe que se esconde.

## Orden de trabajo

Cada etapa termina con `prueba_juego` en TODO OK, capturas de la zona y un commit, con el OK de Ed. De a una, y después de cerrar el nivel 7.

| # | Etapa | Depende de | Horas de sesión |
|---|---|---|---|
| 0 | Arte concepto: OK de Ed al mapa y la estética; después vistas de los animales, el jaguar, el barco de río y la lanza | Codex | 3 |
| 1 | Amazonas recorrible: terreno de las 7 zonas, llegada en la lancha, guardado, "Continuar" (`scripts/amazonas.gd` sobre la base de `montana.gd`); agua a la rodilla que frena | Mapa aprobado | 6 |
| 2 | Agua honda y agua que sube | Etapa 1 | 4 |
| 3 | Pirañas en cardumen | Modelo Tripo o Sketchfab | 3 |
| 4 | Monos aulladores que tiran frutos (sobre los cocos del gorila) | Modelo Tripo | 3 |
| 5 | Nutrias en el lago y ceibo con escalada | Modelo Tripo; escalada de la montaña | 5 |
| 6 | Jaguar con sus ataques, ramas, agua y dos fases | Modelo Tripo o la pantera del nivel 1 | 8 |
| 7 | Tesoro, barco de río con los ocho cofres, final y créditos | Jaguar (etapa 6); modelo del barco | 5 |
| 8a | Suelo y vegetación: agua marrón y negra, raíces, lianas, ceibo, nenúfares | Texturas y modelos | 5 |
| 8b | Ambiente: tormenta, lluvia, relámpagos, truenos, amanecer del final | Nada | 4 |
| 9 | Ropa de lluvia de los dos (Tripo) | Ficha aprobada | Sin estimar |
| 10 | Lanza | Ficha aprobada | 1 a 3 (según lleve animación nueva) |

Total sin la ropa: unas 47 horas de sesión.

## Recursos

Sin buscar ni bajar. Licencias aceptadas: CC0 y CC-BY, con crédito en `CREDITOS.md`. Los animales y el jaguar van por Tripo desde 4 vistas de codex (skill `personaje-tripo`); Sketchfab queda de reserva. Los cuadrúpedos se mueven por código.

| Para | Camino principal | Reserva |
|---|---|---|
| Piraña, mono aullador, nutria gigante, jaguar | Tripo desde 4 vistas | Sketchfab, CC-BY; para el jaguar, la pantera del nivel 1 con otra textura |
| Casa sobre pilotes, barco de río | Tripo desde 4 vistas | Sketchfab, CC-BY |
| Ceibo, higuerones, lianas, nenúfares | Sketchfab o Poly Haven (CC0/CC-BY) | Armados por código |
| Agua marrón, barro, corteza | Poly Haven o ambientCG (CC0), a 2048 px | Ruido en el sombreador |
| Aullido del mono, chillido de las nutrias, rugido del jaguar, lluvia, truenos, bocina del barco | NPS Sound Gallery (dominio público), BigSoundBank (CC0) | freesound CC0 |

## Pruebas

| Etapa | Comprobaciones |
|---|---|
| 1 | Se llega en la lancha; se guarda; "Continuar" abre el Amazonas; morir vuelve al muelle; el jugador no sale del recorrido |
| 2 | El agua sube al pasar la zona 4, con aviso; quedarse más de 2 s en el agua honda atrae pirañas |
| 3 | El cardumen sale a morder y vuelve al fondo; cada piraña muere con un tiro |
| 4 | El mono tira frutos con sombra de aviso y no baja; muere con un tiro |
| 5 | Las nutrias salen del agua a morder y se zambullen; mueren con 2 tiros |
| 6 | Despierta al entrar; salta desde las ramas con aviso; pasa a la fase 2 con menos de la mitad; muere con la vida 120; se calma si el jugador se va |
| 7 | El cofre aparece al caer el jaguar; el barco avisa si falta el tesoro; subir muestra los cofres ganados, el cartel final y los créditos |

Más el bot (`pruebas/bot.gd`), que tiene que ganar los ocho niveles seguidos.

## Decisiones que necesito de Ed

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Rumbo del arte: `arte-concepto/nivel-8/` | Noche de tormenta, agua marrón |
| 2 | Entrada | La lancha del nivel 7 por el río |
| 3 | Vida y cantidad de animales | 8 pirañas (1 bala), 6 monos (1), 6 nutrias (2): 20 |
| 4 | Ataques del jaguar | Salto desde arriba, zarpazo y mordida, carrera en zigzag; en la fase 2, emboscada en el agua y salto encadenado |
| 5 | Salida y final | Barco de río con los ocho cofres, cartel final y créditos |
| 6 | Arma | Lanza con estocada nueva, o el machete de siempre |
| 7 | Ropa de lluvia | Campera de lluvia (verde él, bordó ella), linterna de cabeza y botas de goma |

## Reglas que siguen valiendo

- Un commit por tema, en inglés, sin push, con el OK de Ed.
- Los nombres de los personajes no se mandan a codex ni a ningún servicio externo: los protagonistas van como "un varón joven" y "una mujer joven", con recortes sin texto.
- No se toca el código del juego hasta que Ed apruebe el plan.
