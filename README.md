# La Isla del Gorila

Juego de aventura 3D con cámara alta detrás del personaje: cruzar la selva, sobrevivir a los animales, vencer al gorila gigante y escapar en barco con el tesoro. Idea de Nicolás y Valentina.

Requerimientos y diseño: página de Notion "La Isla del Gorila — Juego".

**Estado:** versión "caja gris" completa y jugable de principio a fin. Los personajes, los animales y la isla son formas simples (cubos, esferas); el arte final va después.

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
| Disparar | Espacio o clic izquierdo | Espacio o clic izquierdo |
| Apuntar | mouse | mouse |
| Cambiar arma | Q | Q |
| Pausa | Esc | Esc |
| Pantalla completa | F | F |

Si no se usa el mouse, el personaje dispara hacia donde camina. La escopeta ayuda a apuntar: le pega al animal más alineado con la mira.

## Cómo es una partida

1. Pantalla de inicio → elegir nena o varón (mismas habilidades) → escribir el nombre.
2. Arranca en el sur de la isla con 3 corazones y 5 balas. Hay un sendero hacia el norte.
3. Por el camino hay grupos de serpientes, panteras y cocodrilos, y balas tiradas (no hay corazones).
4. Al norte, un claro con antorchas: el gorila gigante. De lejos tira cocos (hay que agacharse) y de cerca golpea. Ahí van apareciendo balas y corazones.
5. Al vencerlo aparecen el cofre con el oro y el barco en la orilla norte. Con el oro, subir al barco → "¡Ganaste!".
6. Sin corazones → "Inténtalo de nuevo" y se vuelve a empezar desde cero.

## Reglas (en `scripts/reglas.gd`)

| | Tiros | Machetazos |
| --- | --- | --- |
| Serpiente | 1 (alcanza con medio) | 1 |
| Pantera | 2 | 4 |
| Cocodrilo | 2 | 4 |
| Gorila | 20 | 40 |

- Balas: arranca con 5, máximo 15, cada bala es un tiro.
- Corazones: 3 como máximo. Cada ataque saca uno; después hay 1,3 s sin recibir daño.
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

- `prueba_juego` revisa las reglas: tiros y machetazos por animal, ataques, cocos, máximo de balas y corazones, gorila, cofre, barco, victoria y derrota. Termina con `TODO OK`.
- `bot` juega con las reglas reales y dice si ganó y en cuánto tiempo. Referencia actual: gana 10 de 10, en unos 2 minutos, terminando con 1 o 2 corazones. Una persona tarda más y recibe más golpes.

## Estructura

```
escenas/        escenas de Godot (.tscn)
scripts/        scripts GDScript (.gd)
assets/
  sonidos/      música, ambiente y efectos grabados (ver CREDITOS.md);
                los recorta tools/preparar_sonidos.py
  modelos/      (vacío) modelos .glb para el arte final
  texturas/     (vacío)
pruebas/        prueba de reglas, bot que juega solo y capturas
tools/          scripts auxiliares
arte-concepto/  ilustraciones de referencia
```

## Exportar (Windows, Mac, Linux)

En Godot: **Editor → Manage Export Templates → Download**, después **Project → Export**, agregar las plataformas y exportar.

## Convenciones

- Commits chicos y descriptivos; una rama por funcionalidad.
- Cada asset nuevo se anota en `CREDITOS.md` con su licencia.
