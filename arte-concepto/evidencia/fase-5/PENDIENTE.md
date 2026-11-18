# Fase 5 (luz, niebla y suelo): qué quedó y qué falta

Fecha: 18 de noviembre de 2026. Se hicieron las 4 vueltas. Cada hoja de esta carpeta muestra referencia | antes | después.

## Puntaje de codex (1 a 10, solo luz, niebla y suelo)

| Escena | Antes | Vuelta 1 | Vuelta 2 | Vuelta 3 | Vuelta 4 |
|---|---|---|---|---|---|
| Sendero con serpiente | 4 | 5 | 5 | 5 | 6 |
| Río y puente | 3–4 | 4 | 5 | 5 | 5,5 |
| Claro del gorila | 3–3,5 | 4 | 5,5 | 5 | 5 |

Después de la vuelta 4 se corrigieron dos cosas que codex marcó (manchas oscuras duras en el claro y río demasiado azul). Esa corrección no se volvió a puntuar.

## Hecho

- Suelo en una sola superficie: hojarasca, barro mojado con charcos y arena, con bordes irregulares. Ya no hay rectángulo del sendero ni línea en el punto de partida.
- Luna más fuerte, más azul y más de costado; luz de fondo más baja; contraluz cálido sobre el personaje.
- Niebla azul oscura en lugar del velo gris, con bancos bajos a los costados del sendero y sobre el río.
- Río con destellos; claro del gorila con luz de luna propia y contraluz detrás del gorila.
- Piedras con musgo en los bordes del sendero.

## Falta (plan para una pasada posterior)

1. **Ruinas:** hecho después de las 4 vueltas: piedra con bloques más chicos y más oscura, capa de musgo (`shaders/musgo.gdshader`) y cascotes alrededor. Falta lo que pide la referencia y no se hizo: enredaderas colgando, columnas rotas con el borde irregular en lugar de cilindros, y piedra mojada que refleje las antorchas.
2. **Relieve del suelo:** sigue siendo plano. La referencia tiene raíces, desniveles y hojas grandes caídas. Arreglo: sembrar raíces y troncos caídos como mallas (hay que conseguir modelos CC0), o dar relieve real al terreno, que obliga a rehacer colisiones.
3. **Reflejos:** los charcos y el río no reflejan el entorno porque no hay cielo ni sondas de reflexión. Arreglo: probar reflejos en espacio de pantalla solo en calidad alta, midiendo FPS.
4. **Claro del gorila:** todavía se lee como una explanada. Arreglo: más variación fina (piedras, hojarasca en mallas) y sombras de follaje proyectadas.
5. **Sombras de contacto:** falta oclusión ambiental. Arreglo: probar SSAO en calidad alta, midiendo FPS.

## Costo

En calidad alta el juego pasó de 57–70 a 53–59 FPS en esta Mac (bancos de niebla, piedras y dos luces nuevas). Media da 66–74 y baja 87–101.
