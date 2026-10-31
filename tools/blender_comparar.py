"""Comparación de los personajes con la hoja de referencia, dentro de Blender:
renders en las vistas de la hoja (FRENTE, LADO, ESPALDA) a la misma altura que
la figura de la referencia, primeros planos para probar variantes de forma y
variantes de cara con los ojos y las cejas reajustados.

    exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_comparar.py").read())
    crear("valentina"); posar("valentina", "Idle_Loop", 0.0)
    silueta("valentina", "/ruta/de/salida", "v1")        # cuerpo sin ropa
    silueta("valentina", "/ruta/de/salida", "v1r", desnuda=False)
    hoja_silueta("valentina", "/ruta/de/salida", "v1")   # hoja_v1.png: referencia | render

Las imágenes se manejan con numpy (Blender no trae PIL).
"""

import math

exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_control.py").read(), globals())
from bl_ext.user_default.mpfb.entities.objectproperties import HumanObjectProperties
from bl_ext.user_default.mpfb.services.clothesservice import ClothesService

## Recuadros (y0, y1, x0, x1) de cada figura en arte-concepto/referencia-personajes.png,
## del pelo a la suela, y el recorte del recuadro ROSTRO.
REFERENCIAS = {
    "valentina": {
        "hoja": RAIZ + "arte-concepto/referencia-personajes.png",
        "frente": (85, 870, 768, 1013), "lado": (82, 868, 990, 1153), "espalda": (82, 861, 1133, 1348),
    },
}
## Cámara de cada vista (dirección en planta desde el personaje, que mira a -Y).
## LADO mira a la derecha de la imagen: se le ve el costado derecho.
CAMARAS = {"frente": (0, -1), "lado": (-1, 0), "espalda": (0, 1)}
## Lo que queda visible en los renders "desnuda" (cuerpo, ojos, cejas, pelo base).
SIN_ROPA = ("", ".high-poly", ".eyebrow001", ".eyebrow002", ".eyelashes01", ".eyelashes02", ".ponytail01", ".cola", ".gomita")


def leer(ruta):
    imagen = bpy.data.images.load(ruta, check_existing=False)
    ancho, alto = imagen.size
    px = np.array(imagen.pixels[:], np.float32).reshape(alto, ancho, 4)[::-1].copy()
    bpy.data.images.remove(imagen)
    return px


def escribir(px, ruta):
    alto, ancho = px.shape[:2]
    imagen = bpy.data.images.new("comparar.tmp", ancho, alto, alpha=True)
    imagen.pixels[:] = px[::-1].ravel()
    imagen.filepath_raw = ruta
    imagen.file_format = "PNG"
    imagen.save()
    bpy.data.images.remove(imagen)


def escalar(px, alto):
    """Al alto pedido, con el mismo aspecto (vecino más cercano)."""
    h, w = px.shape[:2]
    ancho = max(1, round(w * alto / h))
    ys = np.clip(((np.arange(alto) + 0.5) * h / alto).astype(int), 0, h - 1)
    xs = np.clip(((np.arange(ancho) + 0.5) * w / ancho).astype(int), 0, w - 1)
    return px[ys][:, xs]


def caja(px, umbral=0.06):
    """Recuadro de la figura sobre un fondo parejo (el color de la esquina)."""
    fondo = px[2:12, 2:12, :3].reshape(-1, 3).mean(0)
    ys, xs = np.nonzero(np.abs(px[..., :3] - fondo).max(-1) > umbral)
    return ys.min(), ys.max() + 1, xs.min(), xs.max() + 1


def figura(px, recuadro=None, alto=760, margen=6):
    """La figura recortada (por "recuadro" o sola, sobre fondo parejo) y llevada
    a "alto": así la referencia y el render quedan a la misma altura total."""
    y0, y1, x0, x1 = recuadro if recuadro else caja(px)
    return escalar(px[y0:y1, x0:x1], alto - 2 * margen)


def fila(imagenes, alto=None, sep=10, fondo=(0.12, 0.12, 0.13, 1)):
    alto = alto or max(i.shape[0] for i in imagenes)
    salida = np.empty((alto, sum(i.shape[1] for i in imagenes) + sep * (len(imagenes) + 1), 4), np.float32)
    salida[:] = fondo
    x = sep
    for i in imagenes:
        y = (alto - i.shape[0]) // 2
        salida[y:y + i.shape[0], x:x + i.shape[1]] = i
        x += i.shape[1] + sep
    return salida


def columna(filas):
    ancho = max(f.shape[1] for f in filas)
    return np.concatenate([np.pad(f, ((0, 0), (0, ancho - f.shape[1]), (0, 0))) for f in filas], 0)


def _sin_ropa(quien, desnuda):
    """Oculta ropa y equipo (y las máscaras que borran la piel debajo); devuelve
    con qué restaurar."""
    cuerpo = bpy.data.objects[quien.capitalize()]
    estado = {o.name: o.hide_render for o in bpy.data.objects if o.name.startswith(cuerpo.name) and o.type == "MESH"}
    mascaras = {m.name: m.show_render for m in cuerpo.modifiers}
    if desnuda:
        visibles = {cuerpo.name + s for s in SIN_ROPA}
        for nombre in estado:
            bpy.data.objects[nombre].hide_render = nombre not in visibles
        for m in cuerpo.modifiers:
            if m.type == "MASK" and m.name.startswith("Delete"):
                m.show_render = False

    def restaurar():
        for nombre, oculto in estado.items():
            bpy.data.objects[nombre].hide_render = oculto
        for m in cuerpo.modifiers:
            m.show_render = mascaras[m.name]
    return restaurar


def silueta(quien, carpeta, etiqueta, desnuda=True, vistas=("frente", "lado", "espalda")):
    """Cuerpo entero en las vistas de la hoja, en perspectiva de teleobjetivo
    (como la cámara de .medir/comparar.tscn en Godot). Conviene posarlo antes
    (posar(quien, "Idle_Loop", 0.0)): en la A de reposo los brazos cambian el ancho."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.type = "PERSP"
    camara.data.sensor_fit = "VERTICAL"
    camara.data.angle = math.radians(14)
    escena.render.resolution_x, escena.render.resolution_y = 600, 1000
    restaurar = _sin_ropa(quien, desnuda)
    try:
        for vista in vistas:
            x, y = CAMARAS[vista]
            camara.location = Vector((x * 8.6, y * 8.6, 0.95))
            camara.rotation_euler = (Vector((0, 0, 0.88)) - camara.location).to_track_quat("-Z", "Y").to_euler()
            escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_{vista}.png")
            bpy.ops.render.render(write_still=True)
    finally:
        restaurar()


def hoja_silueta(quien, carpeta, etiqueta, alto=800, vistas=("frente", "lado", "espalda")):
    """referencia | render por vista, todos a la misma altura de figura, con
    líneas cada 5 % de la altura (amarillas cada 25 %) para comparar niveles:
    mentón, hombros, busto, cintura, entrepierna, rodillas."""
    datos = REFERENCIAS[quien]
    hoja = leer(datos["hoja"])
    imagenes = []
    for vista in vistas:
        imagenes.append(figura(hoja, datos[vista], alto))
        imagenes.append(figura(leer(os.path.join(carpeta, f"{quien}_{etiqueta}_{vista}.png")), None, alto))
    salida = fila(imagenes, alto)
    for k in range(1, 20):
        salida[6 + int(k * (alto - 12) / 20), ::3] = (1, 1, 0, 1) if k % 5 == 0 else (0, 0.9, 0.9, 1)
    ruta = os.path.join(carpeta, f"hoja_{etiqueta}.png")
    escribir(salida, ruta)
    return ruta


def primer_plano(quien, ruta, vista="lado", centro=(0, 0, 1.2), escala=0.8, resolucion=(400, 500), desnuda=True):
    """Render ortográfico de una zona: "vista" es un nombre de CAMARAS o una
    dirección en planta (x, y)."""
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.ortho_scale = escala
    escena.render.resolution_x, escena.render.resolution_y = resolucion
    restaurar = _sin_ropa(quien, desnuda)
    try:
        x, y = CAMARAS[vista] if isinstance(vista, str) else vista
        c = Vector(centro)
        camara.location = c + Vector((x, y, 0)).normalized() * 5
        camara.rotation_euler = (c - camara.location).to_track_quat("-Z", "Y").to_euler()
        escena.render.filepath = ruta
        bpy.ops.render.render(write_still=True)
    finally:
        restaurar()


def probar(quien, targets=None, macros=None):
    """Cambia en vivo targets (shape keys de MPFB; los carga si faltan) y macros.
    Ojo: los huesos no se recalculan, así que en pose los hombros y los brazos
    quedan desencajados si cambia mucho el torso; para medidas que dependen de
    los huesos (biacromial, brazo) usar ajustar_medidas, que rearma el cuerpo."""
    cuerpo = bpy.data.objects[quien.capitalize()]
    for nombre, valor in (macros or {}).items():
        HumanObjectProperties.set_value(nombre, valor, entity_reference=cuerpo)
    if macros:
        TargetService.reapply_macro_details(cuerpo)
    claves = cuerpo.data.shape_keys.key_blocks
    for nombre, valor in (targets or {}).items():
        if nombre in claves:
            claves[nombre].value = valor
        elif valor:
            TargetService.load_target(cuerpo, TargetService.target_full_path(nombre), weight=valor, name=nombre)
    bpy.context.view_layer.update()


def _valores(quien, nombres):
    claves = bpy.data.objects[quien.capitalize()].data.shape_keys.key_blocks
    return {n: (claves[n].value if n in claves else 0.0) for n in nombres}


def variantes(quien, ruta, lista, vista="lado", centro=(0, 0, 1.2), escala=0.8, resolucion=(400, 500)):
    """Una fila con un primer plano por variante. lista: [(targets, macros)];
    al final deja los targets como estaban (las macros no: pasarlas de vuelta)."""
    previos = _valores(quien, {n for t, _ in lista for n in (t or {})})
    imagenes = []
    for i, (targets, macros) in enumerate(lista):
        probar(quien, targets, macros)
        parcial = ruta.replace(".png", f"_{i}.png")
        primer_plano(quien, parcial, vista, centro, escala, resolucion)
        imagenes.append(leer(parcial))
    probar(quien, previos)
    escribir(fila(imagenes), ruta)


def reajustar(quien):
    """Vuelve a ajustar ojos, cejas, pestañas y el pelo base a la forma actual
    (son mhclo: no siguen solos a las shape keys de la cara)."""
    cuerpo = bpy.data.objects[quien.capitalize()]
    datos = PERSONAJES[quien]
    for relativa in ("eyes/high-poly/high-poly.mhclo", datos["cejas"], datos["pestanas"], datos["pelo"]):
        objeto = bpy.data.objects.get(cuerpo.name + "." + os.path.splitext(os.path.basename(relativa))[0])
        if objeto:
            ClothesService.fit_clothes_to_human(objeto, cuerpo)


def variantes_cara(quien, ruta, lista, recorte_rostro, vistas=("tres_cuartos", "frente"), tamano=420, distancia=0.7, alto=0.06):
    """Una fila por variante: el recuadro ROSTRO de la referencia ("recorte_rostro":
    ruta de la imagen) y la cara en "vistas" (las de VISTAS_ROSTRO). lista: [targets].
    Los cambios de cara útiles son de 0.3 a 0.8: con 0.1–0.2 no se distinguen."""
    previos = _valores(quien, {n for t in lista for n in t})
    referencia = escalar(leer(recorte_rostro), tamano)
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.type = "PERSP"
    camara.data.lens = 85
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    centro = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0, alto))
    escena.render.resolution_x = escena.render.resolution_y = tamano
    filas = []
    for i, targets in enumerate(lista):
        probar(quien, targets)
        reajustar(quien)
        imagenes = [referencia]
        for nombre in vistas:
            x, y = VISTAS_ROSTRO[nombre]
            direccion = Vector((x, y, 0.05)).normalized()
            camara.location = centro + direccion * distancia
            camara.rotation_euler = (-direccion).to_track_quat("-Z", "Y").to_euler()
            escena.render.filepath = ruta.replace(".png", f"_{i}_{nombre}.png")
            bpy.ops.render.render(write_still=True)
            imagenes.append(leer(escena.render.filepath))
        filas.append(fila(imagenes))
    probar(quien, previos)
    reajustar(quien)
    escribir(columna(filas), ruta)


def _render_godot(ruta):
    """Un render de tools/comparar_personaje.tscn, recortado al centro si la
    ventana salió de 3600x2196 en vez de 600x1000."""
    px = leer(ruta)
    alto, ancho = px.shape[:2]
    if ancho > alto:
        px = px[:, ancho // 2 - int(alto * 0.3):ancho // 2 + int(alto * 0.3)]
    return px


def hoja_godot(quien, carpeta, etiquetas, alto=760, vistas=("frente", "lado", "espalda"), grilla=True):
    """referencia | render de Godot de cada etiqueta (antes, después...), por
    vista, todos a la misma altura de figura. Lee <carpeta>/<nena|varon>_<etiqueta>_<vista>.png."""
    datos = REFERENCIAS[quien]
    hoja = leer(datos["hoja"])
    clave = {"valentina": "nena", "nicolas": "varon"}[quien]
    imagenes = []
    for vista in vistas:
        imagenes.append(figura(hoja, datos[vista], alto))
        for etiqueta in etiquetas:
            imagenes.append(figura(_render_godot(os.path.join(carpeta, f"{clave}_{etiqueta}_{vista}.png")), None, alto))
    salida = fila(imagenes, alto)
    if grilla:
        for k in range(1, 40):
            salida[int(k * alto / 40), ::3] = (1, 1, 0, 1) if k % 4 == 0 else (0, 0.8, 0.8, 1)
    ruta = os.path.join(carpeta, f"godot_{'_'.join(etiquetas)}.png")
    escribir(salida, ruta)
    return ruta


def hoja_solape(carpeta, etiqueta, quien="nena", alto=330, franja=(0.25, 0.75),
                vistas=("frente", "tq_izq", "perfil_izq", "espalda", "perfil_der", "tq_der")):
    """Las capturas de .medir/solape.tscn (escopeta y trote) en una hoja,
    recortadas a la franja de altura "franja" (el torso, por defecto)."""
    filas = []
    for estado in ("escopeta", "trotar"):
        imagenes = []
        for vista in vistas:
            px = leer(os.path.join(carpeta, f"{quien}_{etiqueta}_{estado}_{vista}.png"))
            h, w = px.shape[:2]
            if w > 1500:
                px = px[:, w // 2 - int(h * 0.3):w // 2 + int(h * 0.3)]
            h = px.shape[0]
            imagenes.append(escalar(px[int(h * franja[0]):int(h * franja[1])], alto))
        filas.append(fila(imagenes))
    ruta = os.path.join(carpeta, f"solape_{quien}_{etiqueta}.png")
    escribir(columna(filas), ruta)
    return ruta
