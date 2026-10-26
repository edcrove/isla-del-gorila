# Auditoría visual — La Isla del Gorila

Fecha: 25 de octubre de 2026.
Estado: revisión de capturas y código; propuestas pendientes de implementación y validación en Godot.

## Alcance y evidencia

Se compararon las nueve imágenes de `arte-concepto/capturas/` con:

- `arte-concepto/referencia-personajes.png`
- `arte-concepto/referencia-materiales-valentina.webp`
- `arte-concepto/referencia-materiales-nicolas.webp`

Se revisaron los scripts de cámara, ambiente, materiales, selección, HUD, recolectables, construcción del sendero y generación de personajes en Blender. No se ejecutó el juego ni se modificaron sus archivos durante la auditoría. Las observaciones visuales corresponden a las capturas; las causas indicadas se apoyan en el código actual y las propuestas requieren comparación dentro del juego.

El proyecto contiene cambios locales en modelos, texturas y scripts. Preservarlos y revisar el estado actual antes de aplicar propuestas; no asumir que las capturas reflejan cada cambio reciente.

## Diagnóstico

Colores y equipamiento ya siguen la referencia. La mayor distancia visual está en la presentación del personaje, las siluetas de ropa y accesorios, y la respuesta de los materiales. La selva aporta una base visual más rica que la interfaz y los recolectables. Priorizar cambios visibles a la distancia real de juego antes de aumentar el detalle fino.

## Prioridad alta

### 1. Encuadre del personaje

Observación: en las capturas de selva y playa, el personaje ocupa una porción pequeña de la pantalla y cuesta apreciar ropa y accesorios.

Código: `scripts/camara_seguimiento.gd` y `escenas/isla.tscn`.

La distancia por defecto del script es 14 m, pero la escena la sobrescribe a **5 m**. No diagnosticar el problema usando solamente el valor por defecto. El ángulo inicial del script es 30 grados y la altura de mira es 1,2 m.

Propuesta: comparar variaciones de inclinación, campo de visión y composición antes de acercar más la cámara. Conservar visibilidad de enemigos, suelo y obstáculos. Verificar recorrido de selva, combate con animales y arena del gorila.

### 2. Niebla e iluminación

Observación: el velo azulado reduce el contraste del gorila, el barco y el fondo. El primer plano también pierde separación de materiales.

Código: `scripts/isla.gd`, función `_crear_ambiente()`.

Están activas simultáneamente la niebla normal (densidad 0,022) y la volumétrica (0,012). No se afirma que combinarlas sea un error; conviene evaluar su efecto conjunto.

Propuesta: equilibrar ambas para recuperar contraste cercano y mantener profundidad a distancia. Comparar selva, gorila, cofre y barco con la misma cámara. Evitar resolverlo solamente aumentando la intensidad de todas las luces.

### 3. Materiales de personajes

Observación: en selección, ropa y accesorios se ven más lisos y uniformes que en las referencias de algodón, lona, cuero y metal.

Código: `scripts/modelo_humano.gd`, funciones `_ajustar_material()` y `luces_de_estudio()`; `tools/blender_mpfb.py`.

Hallazgos:

- La rama de hebillas/metal elimina las texturas de albedo, rugosidad y metálico y asigna valores uniformes. Se pierde parte del desgaste de referencia. El comentario explica que se hizo para evitar apariencia de camuflaje: corregir escala o textura antes de restaurarlas indiscriminadamente.
- La rama general de tela fuerza una rugosidad mínima de 0,85 y añade rim de 0,35. Revisar por pieza para distinguir algodón, lona y otros accesorios.
- Ya existe detalle de normales en UV2: no añadir otra capa equivalente sin revisar la existente.
- El render 3D está configurado a escala 0,67 en `project.godot`. Comparar temporalmente con resolución nativa para distinguir pérdida de detalle por render de problemas del material; medir rendimiento antes de adoptar el cambio.

Propuesta: hacer comparaciones con una iluminación y cámara fijas; revisar rugosidad, escala del relieve y brillo de borde por material. Evitar que la tela se vuelva plástica o que el cuero pierda su desgaste.

### 4. Postura de la escopeta

Código: `scripts/modelo_humano.gd`, diccionario `MOVIMIENTOS`, entrada `escopeta`: `Pistol_Idle`.

La pose base usa una animación de pistola. Propuesta: implementar o adaptar una pose de dos manos, con mano de apoyo en el guardamanos y apoyo coherente en el hombro al apuntar. Comprobar reposo, desplazamiento, disparo y giro del torso; no limitarse a rotar el modelo del arma.

### 5. Recolectables

Observación: los cartuchos aparecen como barras amarillas luminosas y los corazones tienen un acabado de icono flotante. Contrastan mucho con los personajes y la selva.

Código: `scripts/recolectable.gd` y `scripts/fabrica.gd`.

Propuesta: cartucho con cuerpo y culote diferenciados, emisión discreta y un indicador pequeño que mantenga su legibilidad. Elegir un tratamiento coherente para la vida. Conservar reconocimiento a distancia y facilidad de recolección.

## Prioridad media

### 6. Sendero y transición a playa

Observación: hay bordes rectos y uniones visibles en el suelo, especialmente cerca del personaje y en la transición a la playa.

Código: `scripts/isla.gd`, `_crear_sendero()`, `_tramo_de_camino()` y `_crear_suelo()`.

El sendero se construye con segmentos de cajas. Propuesta: superficie continua con bordes irregulares y transición de materiales al terreno, evitando juntas, escalones y superposiciones visibles. Verificar que no cambie el recorrido jugable ni las colisiones necesarias.

### 7. Ropa y mochila: silueta y pliegues

Observación: en selección, la camisa de Nicolás se ve abultada en los costados y faltan pliegues grandes comparables a la referencia. La mochila se percibe más rígida y simplificada.

Código: `tools/blender_mpfb.py`, especialmente `_pliegues()`, `_bolsillos_de_tela()`, `_mochila()` y la generación de correas.

Ya existen bolsillos, pliegues y arrugas por código. Propuesta: mejorar distribución y forma, no duplicar esas funciones. Favorecer tensión y pliegues en cintura, codos, rodillas y tobillos frente a ruido uniforme. Ajustar volumen de mochila y contacto de correas con el cuerpo. Regenerar y exportar modelos para ver el efecto real en Godot.

### 8. Interfaz y selección

Observación: el HUD ocupa mucho espacio y sus colores, iconos y textos grandes tienen un tono más caricaturesco que los personajes.

Código: `scripts/hud.gd`, `scripts/pantallas.gd`, `scripts/seleccion.gd` y `project.godot`.

Propuesta: compactar vida, munición y aguante, reducir texto permanente y reservar avisos grandes para eventos. En selección, mejorar el encuadre y el fondo de las tarjetas para apreciar silueta y materiales. Mantener contraste, legibilidad y navegación por teclado.

## Límites y trabajo adicional

Los rostros y el pelo necesitan trabajo de forma y texturas para acercarse a la referencia; iluminación por sí sola no alcanza. El generador ya usa parámetros anatómicos, targets de detalle y pelo de tarjetas: revisar esas bases antes de sumar complejidad. No se evaluaron animaciones en movimiento, rendimiento, jugabilidad ni errores de ejecución.

## Orden sugerido y validación

1. Fijar cámaras de comparación y guardar una línea base de frente, perfil y espalda, además de una vista jugable.
2. Ajustar cámara, niebla y materiales.
3. Corregir postura de escopeta y apariencia de recolectables.
4. Ajustar silueta de ropa/mochila en Blender y regenerar modelos.
5. Mejorar sendero e interfaz.

Usar `pruebas/capturas.tscn` y `pruebas/capturas.gd` como base para repetir las mismas situaciones. Comparar antes/después con iguales resolución, cámara y estado de juego. La captura de animales actual no permite evaluar bien al animal porque queda oculto entre vegetación: añadir una toma despejada. Añadir tomas de Nicolás y de ambos personajes de cerca, ya que las capturas de recorrido muestran principalmente a Valentina.

Criterios: mejor lectura del personaje y enemigos, materiales distinguibles sin brillo excesivo, ausencia de juntas evidentes del sendero, arma sostenida de forma coherente y rendimiento aceptable medido en el equipo objetivo.
