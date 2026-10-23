# La Isla del Gorila

Juego de aventura con vista desde arriba inclinada: atravesar la selva, sobrevivir a los animales, vencer al gorila gigante y escapar con el tesoro en barco. Idea de Nicolás y Valentina.

Requerimientos y diseño: página de Notion "La Isla del Gorila — Juego".

## Stack (todo gratis)

- Motor: **Godot 4** (última estable), GDScript.
- 3D: Blender · 2D/texturas: Krita, GIMP · Sonido: Audacity.
- Assets: Kenney, Quaternius, Poly Haven, ambientCG (ver `CREDITOS.md`).

## Abrir el proyecto

1. Instalar Godot 4.
2. En el Project Manager: **Import** → elegir `project.godot` de esta carpeta.

## Controles

| Acción | Flechas | WASD |
| --- | --- | --- |
| Moverse | ← ↑ → ↓ | W A S D |
| Correr (se cansa) | Shift | Shift |
| Agacharse | Enter | C |
| Disparar | Espacio o clic izquierdo | Espacio o clic izquierdo |
| Cambiar arma | Q | Q |

Al mover el mouse, el personaje apunta hacia el cursor; sin mouse, mira hacia donde camina.

## Estructura

```
escenas/        escenas de Godot (.tscn)
scripts/        scripts GDScript (.gd)
assets/
  modelos/      .glb / .gltf
  texturas/
  sonidos/      .ogg (música), .wav (efectos)
arte-concepto/  ilustraciones de referencia
```

## Convenciones

- Commits chicos y descriptivos; una rama por funcionalidad.
- Cada asset nuevo se anota en `CREDITOS.md` con su licencia.
