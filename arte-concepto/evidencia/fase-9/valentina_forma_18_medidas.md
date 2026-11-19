# Valentina, forma vueltas 17 y 18 (2026-11-19): ajuste a una cabeza 3D generada

Hoja: `valentina_forma_18_a.jpg` (referencia 2D, forma 16, forma 18). La cabeza 3D: `valentina_referencia_3d.jpg`.

## Qué se hizo

- Cabeza 3D generada con Hunyuan3D de varias vistas (demo pública de Hugging Face) a partir del frente, la espalda y los dos perfiles de la referencia gris. Tencent no reclama derechos sobre los resultados; la licencia del modelo excluye la Unión Europea, el Reino Unido y Corea del Sur.
- Alineada al modelo (escala, giro y posición; error medio de superficie 10,2 mm).
- Tipo nuevo `proyectar` en `formas_propias`: lleva la piel de la cara hacia la cabeza 3D, con los objetivos precalculados en `tools/datos/valentina_cabeza_ref3d.npz` (52 KB). Labios, orejas y párpados excluidos.
- Fuerza 0,55 en la cara y 0,85 en el centro (frente, nariz, labio de arriba, mentón).

## Hallazgos

- La cabeza 3D no es mejor que el modelo en cráneo, nuca y cuello: medida contra la referencia 2D tiene 7 de 26 contornos fuera. Por eso se proyectó solo la cara.
- Calibración del juez: codex le da a la propia cabeza 3D generada, contra la referencia, general 4 (4, 4,5, 4) y "surco de la mejilla" 7,5. El modelo está en 5. Con este pedido, codex no distingue más fino que eso y no sirve como criterio para seguir.

## Medición de la vuelta 18

- Contornos: 2 de 26 fuera, los dos de espalda por el borde de la oreja (0,17).
- Rasgos: 1 de 12 fuera (extremo del ojo, medida no confiable). El ancho de la nariz entra por primera vez desde la vuelta 13.
- Distancia de la piel de la cara a la cabeza 3D: de 5,9 a 4,9 mm de media.
- Codex: general 5; nuca 6 (era 4), mejillas 5 (era 4), mandíbula 5 (era 4), nariz 4 (era 6). Misma persona 0 de 3.

## Sin verificar

- Sin exportar ni importar: no se vio en el juego ni con pelo, cejas y piel.
- Las comisuras de la boca quedaron algo hacia abajo, como en la cabeza 3D.
- No se revisó la ropa en cuello y hombros.

## Vuelta 19 (19:00): nariz y boca

Hojas: `valentina_forma_19_a.jpg` (referencia 2D, forma 18, forma 19) y `valentina_forma_19_boca.jpg` (primer plano de frente y en 3/4: formas 16, 18 y 19).

- La boca entera sale del ajuste a la cabeza 3D (tipo nuevo `sin` dentro de `proyectar`): las comisuras vuelven a quedar neutras.
- Punta y base de la nariz a fuerza 0,55; frente, puente de la nariz y mentón a 0,85. El puente tiene que quedar fuerte: el perfil se mide apoyado en él.
- Perfil contra la referencia: proyección de la nariz 0,22 / 0,22 y de los labios 0,11 / 0,11 (en la vuelta 16 eran 0,17 y 0,06).
- Medición: 3 de 26 contornos fuera (dos de espalda por el borde de la oreja; el desvío máximo del contorno de frente quedó en 0,104 contra un límite de 0,10, a la altura del lóbulo, sin causa encontrada) y 2 de 12 rasgos (extremo del ojo y alas de la nariz, las dos medidas no confiables).
- Codex: general 5; lo único que pide en 3 de 3 corridas sin que la medición lo contradiga es el plano de la mejilla hacia la boca.
