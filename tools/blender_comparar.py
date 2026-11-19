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
        # Perfil de la cara en la vista LADO (píxeles de la hoja, x hacia la
        # cara, y hacia abajo), en el borde de la piel contra el fondo (donde
        # la luminancia cruza el medio entre piel y fondo, a 12x): nasion,
        # punta de la nariz, subnasal, labio de arriba, labio de abajo, surco
        # del mentón, mentón (pogonion) y su borde de abajo (menton). Ver
        # perfil_cara. (Leído a ojo, el subnasal caía 3 px adentro de la
        # piel, sobre la sombra del surco nasolabial: +9 mm de error fijo.)
        "perfil": {
            "nasion": (1121.7, 139.5), "nariz": (1129.5, 157.0), "subnasal": (1121.7, 162.5),
            "labio_sup": (1121.8, 167.5), "labio_inf": (1119.5, 174.0), "surco": (1115.35, 179.5),
            "menton_frente": (1115.6, 182.5), "menton_abajo": (1112.6, 187.6),
        },
        # El recuadro ROSTRO de la hoja (y0, y1, x0, x1), que recorte_rostro()
        # lleva a 485 x 600, y sus puntos en píxeles de ese recorte, leídos a
        # mano con zoom: centros de los ojos, punta de la nariz, comisuras y
        # borde del mentón.
        "recuadro_rostro": (25, 245, 1347, 1525),
        # La cara está girada unos 25–30° hacia su derecha. La punta de la
        # nariz y el mentón son los menos seguros (±8 px: nada marca la línea
        # media). Ver rostro_en_referencia.
        "rostro": {
            "ojo_d": (261.7, 231.7), "ojo_i": (373.3, 240.0), "nariz": (350.0, 313.0),
            "comisura_d": (273.3, 371.7), "comisura_i": (360.0, 371.7),
            "menton": (326.7, 446.7),
        },
        # El contorno de la mejilla y la mandíbula del lado lejano en el
        # recuadro ROSTRO: (fila, x del borde de la piel contra el pelo
        # oscuro), de los pómulos al mentón. (Leídos a ojo quedaban 6–11 px
        # adentro de la cara, y los ajustes angostaban la mandíbula de más.)
        "contorno": ((340, 391.5), (360, 386.5), (380, 380.5), (400, 372.5), (420, 359.5)),
    },
    "nicolas": {
        "hoja": RAIZ + "arte-concepto/referencia-personajes.png",
        "frente": (45, 850, 0, 258), "lado": (55, 840, 228, 372), "espalda": (60, 835, 360, 580),
        # Como los de Valentina, en el borde de la piel (cruce de la luminancia
        # por fila). La barba de la hoja es corta pero tapa el borde: el bigote,
        # el surco y el mentón van 1,5 px (~3,5 mm) más adentro que el borde de
        # la barba, porque la nuestra está pintada y la malla es la piel. Sin
        # subnasal: entre la nariz y el bigote el borde cae en la sombra de la
        # fosa nasal (13 mm detrás del nasion).
        "perfil": {
            "nasion": (360.4, 119.5), "nariz": (366.4, 136.3),
            "labio_sup": (357.2, 145.0), "labio_inf": (355.6, 151.5), "surco": (350.8, 157.0),
            "menton_frente": (351.4, 162.5), "menton_abajo": (348.5, 166.8),
        },
        # En la vista LADO toda la cabeza está inclinada ~11° hacia abajo (la
        # oreja queda 2 cm más arriba respecto del nasion que en la nuestra):
        # es pose, no forma. Con head-angle-in 0.9 el perfil coincidía, pero
        # gira solo la cara y en el juego miraba al piso.
        "inclinacion_perfil": 15.0,
        # Su cara es más larga: entre 9 y 13,5 cm debajo del nasion, lo más
        # adelantado era el labio de abajo y no el mentón.
        "ventana_menton": (0.105, 0.14),
        "recuadro_rostro": (36, 258, 574, 755),
        # Girada como la de Valentina. La punta de la nariz va en el brillo de
        # la punta; el mentón, 4 px arriba del borde de abajo de la barba
        # (±8 px los dos). Las comisuras quedan bajo el bigote (±4 px): la
        # cercana, donde termina la línea de los labios (en 293 caía adentro
        # de la boca).
        "rostro": {
            "ojo_d": (274.3, 240.0), "ojo_i": (378.3, 243.3), "nariz": (356.0, 313.0),
            "comisura_d": (281.0, 382.0), "comisura_i": (377.0, 379.0),
            "menton": (338.0, 478.0),
        },
        # Del pómulo a la mandíbula; desde la fila 380, 3 px adentro del borde
        # de la barba (contra el fondo; arriba de 300 lo tapa el pelo).
        "contorno": ((320, 406.5), (340, 398.5), (360, 392.5), (380, 393.0), (400, 388.0), (420, 378.0)),
    },
}
## Cámara de cada vista (dirección en planta desde el personaje, que mira a -Y).
## LADO mira a la derecha de la imagen: se le ve el costado derecho.
CAMARAS = {"frente": (0, -1), "lado": (-1, 0), "espalda": (0, 1)}
## Las mallas de pelo (base, cola y tandas de tarjetas).
## (short02 y pelo_tarjetas son los de Nicolás.)
PELO = ("ponytail01", "cola", "gomita", "mechones", "flequillo", "costados", "copete", "nuca", "short02", "pelo_tarjetas")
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


_GRUPOS = {}


def _grupo(cuerpo, nombre, minimo=0.5):
    """Máscara de los vértices del grupo (con peso > minimo), guardada: recorrer
    los grupos en Python tarda y los ajustes la piden en cada prueba."""
    clave = (cuerpo.name, len(cuerpo.data.vertices), nombre, minimo)
    if clave not in _GRUPOS:
        i = cuerpo.vertex_groups[nombre].index
        _GRUPOS[clave] = np.array([any(g.group == i and g.weight > minimo for g in v.groups) for v in cuerpo.data.vertices])
    return _GRUPOS[clave]


PUNTOS_PERFIL = ("nasion", "nariz", "subnasal", "labio_sup", "labio_inf", "surco", "menton_frente", "menton_abajo")


def perfil_cara(quien):
    """El perfil de la cara sobre la línea media, medido con rayos de frente
    contra la piel en reposo cada 0,5 mm de altura. Devuelve (alturas debajo
    del nasion, cuánto adelante del nasion, puntos) en metros; puntos tiene el
    nasion, la punta de la nariz, el mentón (lo más adelantado de 9 a 13,5 cm
    debajo del nasion, o en REFERENCIAS[quien]["ventana_menton"]) y su borde
    de abajo."""
    cuerpo = bpy.data.objects[quien.capitalize()]
    P = _posiciones_np(cuerpo).astype(float)
    piel = _grupo(cuerpo, "body")
    # La altura de los ojos, del cuerpo (la malla de los ojos no sigue en vivo a probar()).
    z_ojo = P[_grupo(cuerpo, "joint-r-eye", 0.0), 2].mean()
    caras = [p.vertices for p in cuerpo.data.polygons if all(piel[i] for i in p.vertices)]
    arbol = BVHTree.FromPolygons([Vector(p) for p in P], caras)
    zs = np.arange(z_ojo - 0.17, z_ojo + 0.035, 0.0005)
    adelante = np.full(len(zs), np.nan)
    for k, z in enumerate(zs):
        golpe = arbol.ray_cast(Vector((0.0, -0.5, z)), Vector((0.0, 1.0, 0.0)), 0.5)[0]
        if golpe is not None:
            adelante[k] = -golpe.y

    def extremo(z0, z1, mayor):
        en = (zs >= min(z0, z1)) & (zs <= max(z0, z1)) & np.isfinite(adelante)
        i = np.nonzero(en)[0][(np.nanargmax if mayor else np.nanargmin)(adelante[en])]
        return zs[i], adelante[i]

    puntos = {"nasion": extremo(z_ojo - 0.005, z_ojo + 0.025, False)}
    z_n, f_n = puntos["nasion"]
    puntos["nariz"] = extremo(z_ojo - 0.07, z_ojo - 0.01, True)
    arriba, abajo = REFERENCIAS[quien].get("ventana_menton", (0.09, 0.135))
    puntos["menton_frente"] = extremo(z_n - abajo, z_n - arriba, True)
    # El borde de abajo (como se leyó en la hoja): donde el perfil, bajando, ya
    # quedó 7 mm detrás del mentón (de ahí sigue casi horizontal hacia el cuello).
    z_m, f_m = puntos["menton_frente"]
    debajo = (zs < z_m) & np.isfinite(adelante) & (adelante > f_m - 0.007)
    z_abajo = zs[debajo].min()
    puntos["menton_abajo"] = (z_abajo, adelante[np.argmin(np.abs(zs - z_abajo))])
    puntos = {k: (z_n - z, f - f_n) for k, (z, f) in puntos.items()}
    puntos["origen"] = (z_n, f_n)
    return z_n - zs, adelante - f_n, puntos


def inclinacion_libre(quien):
    """Cuánto (grados) puede girar el perfil de la hoja al compararlo: 0 si la
    inclinación de la cabeza se ajusta con la forma (head-angle), o la
    REFERENCIAS[quien]["inclinacion_perfil"] si en la hoja es pose."""
    return REFERENCIAS[quien].get("inclinacion_perfil", 0.0)


def comparar_perfil(quien, inclinacion_max=10.0):
    """Cuánto sobresale (mm, + de más) nuestro perfil a la altura de cada punto
    del perfil de la hoja, con la referencia escalada a la misma altura
    nasion–mentón y girada (dentro de ±inclinacion_max grados) para descontar
    la inclinación de la cabeza de la figura. Devuelve (grados, {punto: mm},
    error medio)."""
    alturas, adelante, puntos = perfil_cara(quien)
    orden = np.argsort(alturas)
    alturas, adelante = alturas[orden], adelante[orden]
    validos = np.isfinite(adelante)
    ref = REFERENCIAS[quien]["perfil"]
    x0, y0 = ref["nasion"]
    crudo = {k: (y - y0, x - x0) for k, (x, y) in ref.items()}
    escala = puntos["menton_abajo"][0] / crudo["menton_abajo"][0]
    mejor = None
    for grados in np.arange(-inclinacion_max, inclinacion_max + 0.01, 0.5):
        a = math.radians(grados)
        dif = {}
        for k in [k for k in PUNTOS_PERFIL[1:] if k in ref]:
            h, f = crudo[k]
            h, f = (h * math.cos(a) - f * math.sin(a)) * escala, (h * math.sin(a) + f * math.cos(a)) * escala
            dif[k] = (float(np.interp(h, alturas[validos], adelante[validos])) - f) * 1000
        error = float(np.sqrt(np.mean([d * d for d in dif.values()])))
        if mejor is None or error < mejor[2]:
            mejor = (float(grados), dif, error)
    return mejor


def _poner_pares(quien, pares, valores):
    """Cada par (incr, decr) de targets como un solo valor con signo. Un lado
    del par puede ser una tupla de nombres (los dos lados de la cara)."""
    targets = {}
    for par, v in zip(pares, valores):
        for i, nombres in enumerate(par):
            for n in (nombres,) if isinstance(nombres, str) else nombres:
                targets[n] = max(v, 0.0) if i == 0 else max(-v, 0.0)
    probar(quien, targets)


def ajustar_perfil(quien, pares, inicio, vueltas=8, rigidez=1.5, paso=0.15, rostro=True):
    """Ajusta pares de targets con signo (en vivo, con probar) para que el
    perfil de la cara coincida con el de la hoja (comparar_perfil sin girar la
    referencia: la inclinación de la cabeza también se ajusta, con
    head-angle) y, con "rostro", que los puntos de la cara caigan donde en el
    recuadro ROSTRO (comparar_rostro, pasado a mm). Mínimos cuadrados
    amortiguados; "rigidez" (mm por unidad) frena los cambios grandes.
    Devuelve los valores y deja puestos los mejores."""
    x = np.array(inicio, dtype=float)
    # La cámara del ROSTRO queda fija durante el ajuste (elegida de una grilla,
    # el error cambia a saltos y el ajuste se trababa).
    _poner_pares(quien, pares, x)
    camara = comparar_rostro(quien)[:2]

    def residuos(v):
        _poner_pares(quien, pares, v)
        dif = list(comparar_perfil(quien, inclinacion_libre(quien))[1].values())
        if rostro:
            dif += [d * 0.545 for xy in comparar_rostro(quien, (camara[0],), (camara[1],))[2].values() for d in xy]
        return np.concatenate([np.array(dif), rigidez * (v - np.array(inicio))])

    r = residuos(x)
    amortiguar = 1.0
    for vuelta in range(vueltas):
        J = np.zeros((len(r), len(x)))
        for j in range(len(x)):
            d = np.zeros(len(x))
            d[j] = paso if x[j] + paso <= 1.0 else -paso
            J[:, j] = (residuos(x + d) - r) / d[j]
        while True:
            nuevo = np.clip(x - np.linalg.solve(J.T @ J + amortiguar * np.eye(len(x)), J.T @ r), -1.0, 1.0)
            r_nuevo = residuos(nuevo)
            if r_nuevo @ r_nuevo < r @ r:
                x, r, amortiguar = nuevo, r_nuevo, amortiguar / 3
                break
            amortiguar *= 4
            if amortiguar > 1e4:
                break
        print("vuelta", vuelta, "error", round(float(np.sqrt(np.mean(r[:-len(x)] ** 2))), 2), np.round(x, 3))
        if amortiguar > 1e4:
            break
    _poner_pares(quien, pares, x)
    return x


def _camara_rostro(quien, angulo, elevacion, distancia):
    """Cámara de retrato (85 mm) mirando la cabeza desde "angulo" grados hacia
    su derecha (0 de frente) y "elevacion" grados hacia arriba."""
    camara = _estudio()
    camara.data.type = "PERSP"
    camara.data.lens = 85
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    centro = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0, 0.03))
    a, e = math.radians(angulo), math.radians(elevacion)
    direccion = Vector((-math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    camara.location = centro + direccion * distancia
    camara.rotation_euler = (-direccion).to_track_quat("-Z", "Y").to_euler()
    bpy.context.view_layer.update()
    return camara


## Comisura derecha de la boca (el vértice del fondo de la ranura) en la malla
## base de MakeHuman; la izquierda es su espejo. El extremo del grupo "lips" es
## un anillo de piel 4 mm por fuera: la boca se medía ~14 px más ancha.
COMISURA = 527
_ESPEJOS = {}


def _espejo(cuerpo, i):
    """El vértice simétrico (x -> -x) de "i" en la malla base."""
    clave = (cuerpo.name, len(cuerpo.data.vertices), i)
    if clave not in _ESPEJOS:
        base = np.array([v.co[:] for v in cuerpo.data.vertices])
        _ESPEJOS[clave] = int(np.argmin(((base - base[i] * np.array([-1, 1, 1])) ** 2).sum(axis=1)))
    return _ESPEJOS[clave]


def puntos_rostro(quien):
    """Centros del iris (derecho, izquierdo), punta de la nariz, borde de abajo
    del mentón y comisuras, en el mundo (en reposo; siguen a probar())."""
    cuerpo = bpy.data.objects[quien.capitalize()]
    P = _posiciones_np(cuerpo).astype(float)

    def cornea(nombre):
        # Lo más adelantado del ojo de ayuda del cuerpo (sigue a los targets, la
        # malla de los ojos no): la córnea, a 1–1,5 mm de la de los ojos. Los
        # puntos de la hoja son centros del iris visible; el joint-*-eye está
        # 16,5 mm más atrás y en 3/4 corría los ojos 10–15 px (todo lo de
        # abajo quedaba escalado un 4,5 % y corrido ~12 px).
        ojo = P[_grupo(cuerpo, nombre, 0.0)]
        return ojo[ojo[:, 1] < ojo[:, 1].min() + 0.0007].mean(axis=0)

    _, _, puntos = perfil_cara(quien)
    z_n, f_n = puntos["origen"]

    def absoluto(nombre):
        h, f = puntos[nombre]
        return np.array([0.0, -(f_n + f), z_n - h])

    return {"ojo_d": cornea("helper-r-eye"), "ojo_i": cornea("helper-l-eye"),
            "nariz": absoluto("nariz"), "menton": absoluto("menton_abajo"),
            "comisura_d": P[COMISURA], "comisura_i": P[_espejo(cuerpo, COMISURA)]}


def recorte_rostro(quien, ruta):
    """Escribe en "ruta" el recuadro ROSTRO de la hoja, a 600 px de alto: el
    recorte en el que están los puntos de REFERENCIAS[quien]["rostro"]."""
    y0, y1, x0, x1 = REFERENCIAS[quien]["recuadro_rostro"]
    escribir(escalar(leer(REFERENCIAS[quien]["hoja"])[y0:y1, x0:x1], 600), ruta)
    return ruta


def rostro_en_referencia(quien, angulo=12.0, elevacion=0.0, distancia=0.8, puntos=None):
    """Dónde caen nuestros puntos de la cara (los de REFERENCIAS[quien]["rostro"],
    o "puntos": {nombre: punto o arreglo N x 3}) en el recuadro ROSTRO, vistos
    con la cámara de retrato y alineados por los ojos. Sin renderizar: sirve
    para ajustar. Devuelve números complejos (x + y·i, en píxeles)."""
    camara = _camara_rostro(quien, angulo, elevacion, distancia)
    proyeccion = np.array(camara.calc_matrix_camera(bpy.context.evaluated_depsgraph_get(), x=100, y=100))
    matriz = proyeccion @ np.array(camara.matrix_world.inverted())
    puntos = puntos or puntos_rostro(quien)

    def proyectar(p):
        p = np.atleast_2d(np.asarray(p, dtype=float))
        h = np.column_stack([p, np.ones(len(p))]) @ matriz.T
        return (h[:, 0] / h[:, 3] + 1) / 2 + 1j * (1 - (h[:, 1] / h[:, 3] + 1) / 2)

    en_imagen = {n: proyectar(p) for n, p in puntos.items()}
    ref = {k: complex(*v) for k, v in REFERENCIAS[quien]["rostro"].items()}
    k = (ref["ojo_i"] - ref["ojo_d"]) / (en_imagen["ojo_i"][0] - en_imagen["ojo_d"][0])
    return {n: (z - en_imagen["ojo_d"][0]) * k + ref["ojo_d"] for n, z in en_imagen.items()}


def comparar_rostro(quien, angulos=(12, 16, 20, 24, 28, 32), elevaciones=(-12, -8, -4, 0, 4)):
    """Distancia (px del recuadro ROSTRO; entre los ojos hay ~112 px, unos
    61 mm) de cada punto nuestro al de la referencia, y del contorno de la
    mandíbula del lado lejano ("contorno_<fila>": (dx, 0)), con el giro y la
    altura de la cámara que mejor coinciden. Devuelve (giro, elevación,
    {punto: (dx, dy)}, error medio)."""
    puntos = puntos_rostro(quien)
    ref = REFERENCIAS[quien]["rostro"]
    cuerpo = bpy.data.objects[quien.capitalize()]
    P = _posiciones_np(cuerpo).astype(float)
    piel = _grupo(cuerpo, "body")
    # Vértices y puntos a 1/3 y 2/3 de cada arista: con los vértices solos, el
    # borde salía dentado (filas sin ningún punto cerca del contorno).
    aristas = np.array([tuple(e.vertices) for e in cuerpo.data.edges])
    aristas = aristas[piel[aristas[:, 0]] & piel[aristas[:, 1]]]
    a, b = P[aristas[:, 0]], P[aristas[:, 1]]
    P = np.concatenate([P[piel], a + (b - a) / 3, a + 2 * (b - a) / 3])
    ojo = puntos["ojo_d"][2]
    # Hasta 7,5 cm detrás de la córnea (6 desde el centro del ojo): sin la oreja.
    cara = P[(P[:, 2] > puntos["menton"][2] - 0.005) & (P[:, 2] < ojo) & (P[:, 1] < puntos["ojo_d"][1] + 0.075)]
    mejor = None
    for angulo in angulos:
        for elevacion in elevaciones:
            nuestro = rostro_en_referencia(quien, angulo, elevacion, puntos=dict(puntos, cara=cara))
            dif = {k: ((nuestro[k][0] - complex(*ref[k])).real, (nuestro[k][0] - complex(*ref[k])).imag)
                   for k in ref if not k.startswith("ojo")}
            borde = nuestro["cara"]
            for fila, x in REFERENCIAS[quien]["contorno"]:
                cerca = borde[np.abs(borde.imag - fila) < 3]
                dif[f"contorno_{fila}"] = ((cerca.real.max() if len(cerca) else x + 30) - x, 0.0)
            error = float(np.sqrt(np.mean([x * x + y * y for x, y in dif.values()])))
            if mejor is None or error < mejor[3]:
                mejor = (angulo, elevacion, dif, error)
    return mejor


def superponer_rostro(quien, ruta, recorte, ojos_ref, angulo=33.0, elevacion=0.0, distancia=0.8, tamano=600):
    """Nuestra cara (sin los mechones sueltos) superpuesta al 50 % sobre el
    recorte de la referencia ("recorte": ruta), alineada por los centros de
    los ojos ("ojos_ref": ((x, y) del derecho, (x, y) del izquierdo) en píxeles
    del recorte). Así se ve qué queda corrido: mentón, boca, nariz, contorno.
    Devuelve dónde caen nuestros puntos en el recorte."""
    from bpy_extras.object_utils import world_to_camera_view
    escena = bpy.context.scene
    camara = _camara_rostro(quien, angulo, elevacion, distancia)
    escena.render.resolution_x = escena.render.resolution_y = tamano
    sueltos = [o for o in bpy.data.objects if o.name.split(".")[-1] in ("mechones", "flequillo")]
    pelo = [o for o in bpy.data.objects if o.name.split(".")[-1] in PELO]
    try:
        for o in sueltos:
            o.hide_render = True
        escena.render.filepath = ruta.replace(".png", "_nuestro.png")
        bpy.ops.render.render(write_still=True)
        # Sin nada de pelo, para el contorno de la cabeza y la cara.
        for o in pelo:
            o.hide_render = True
        escena.render.filepath = ruta.replace(".png", "_pelada.png")
        bpy.ops.render.render(write_still=True)
    finally:
        for o in sueltos + pelo:
            o.hide_render = False
    nuestro = leer(ruta.replace(".png", "_nuestro.png"))
    pelada = leer(escena.render.filepath)
    fondo = pelada[2, 2, :3]
    silueta = np.abs(pelada[..., :3] - fondo).max(axis=-1) > 0.03
    puntos = puntos_rostro(quien)
    en_imagen = {}
    for nombre, p in puntos.items():
        u = world_to_camera_view(escena, camara, Vector(p))
        en_imagen[nombre] = np.array([u.x * tamano, (1 - u.y) * tamano])
    # Semejanza (escala, giro, traslado) que lleva nuestros ojos a los de la referencia.
    a0, a1 = en_imagen["ojo_d"], en_imagen["ojo_i"]
    b0, b1 = (np.array(o, dtype=float) for o in ojos_ref)
    za, zb = complex(*(a1 - a0)), complex(*(b1 - b0))
    k = zb / za

    def llevar(p):
        z = (complex(*(p - a0))) * k + complex(*b0)
        return np.array([z.real, z.imag])

    ref = leer(recorte)
    alto, ancho = ref.shape[:2]
    ys, xs = np.mgrid[0:alto, 0:ancho]
    z = ((xs - b0[0]) + 1j * (ys - b0[1])) / k + complex(*a0)
    u = np.clip(np.round(z.real).astype(int), 0, tamano - 1)
    v = np.clip(np.round(z.imag).astype(int), 0, tamano - 1)
    mezcla = ref.copy()
    mezcla[..., :3] = 0.5 * ref[..., :3] + 0.5 * nuestro[v, u, :3]
    # Nuestro contorno (sin pelo), en celeste sobre la referencia.
    adentro = silueta[v, u]
    borde = adentro & ~(np.roll(adentro, 1, 0) & np.roll(adentro, -1, 0) & np.roll(adentro, 1, 1) & np.roll(adentro, -1, 1))
    contorno = ref.copy()
    contorno[borde, :3] = (0.2, 1.0, 1.0)
    escribir(fila([contorno, mezcla, nuestro[v, u]]), ruta)
    return {n: llevar(p).round(1) for n, p in en_imagen.items()}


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


## Forma en gris (medida con .medir/medir_forma.py): imágenes alineadas de
## 1024x1024 con los ojos en y=340 y el mentón en y=590, el centro de la cara de
## frente en x=565 y el frente del ojo de perfil en x=775, como la celda de
## arte-concepto/referencia-caras-<quien>-gris.png ampliada al doble.
ALINEADA = {"ojos": 340, "menton": 590, "centro_frente": 565, "ojo_perfil": 775}


def _forma_reposo(quien):
    """Posiciones del cuerpo en reposo, sin subdivisión ni diezmado ni máscaras,
    y (z de los ojos, y del frente del ojo, distancia ojos-mentón)."""
    cuerpo = bpy.data.objects[quien.capitalize()]
    mods = [m for m in cuerpo.modifiers if m.type in ("SUBSURF", "DECIMATE", "MASK", "ARMATURE")]
    estados = [m.show_viewport for m in mods]
    for m in mods:
        m.show_viewport = False
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    evaluado = cuerpo.evaluated_get(dg)
    malla = evaluado.to_mesh()
    P = np.array([(cuerpo.matrix_world @ v.co)[:] for v in malla.vertices])
    evaluado.to_mesh_clear()
    for m, s in zip(mods, estados):
        m.show_viewport = s
    ojo = bpy.data.objects[quien.capitalize() + ".high-poly"]
    E = np.array([(ojo.matrix_world @ v.co)[:] for v in ojo.data.vertices])
    oz, oy = E[:, 2].mean(), E[:, 1].min()
    medio = P[(np.abs(P[:, 0]) < 0.004) & (P[:, 2] > oz - 0.16) & (P[:, 2] < oz) & (P[:, 1] < oy + 0.03)]
    return P, E, oz, oy, oz - medio[:, 2].min()


def puntos_forma(quien, etiqueta, carpeta):
    """Los 21 puntos de referencia-caras-<quien>-gris.puntos.json, de la malla
    proyectados al cuadro de frente alineado (ortográfico): ángulos y bordes de
    los párpados (el anillo de piel pegado al globo del ojo), orejas (grupo
    "ears"), comisuras (COMISURA y su espejo), labios (grupo "lips" en la línea
    media), subnasal (lo más atrás entre la punta de la nariz y el labio) y alas
    (lo más ancho de la nariz que queda por delante de la mejilla). Escribe
    <carpeta>/puntos_<etiqueta>.json; "izq" y "der" son los de la imagen."""
    import json
    cuerpo = bpy.data.objects[quien.capitalize()]
    P, E, oz, oy, d = _forma_reposo(quien)
    a = ALINEADA
    pxm = (a["menton"] - a["ojos"]) / d
    cam_x = -(a["centro_frente"] - 512) / pxm
    zc = oz - (512 - a["ojos"]) / pxm

    def px(p):
        return [round(512 + (p[0] - cam_x) * pxm, 1), round(512 - (p[2] - zc) * pxm, 1)]

    def grupo(nombre):
        i = cuerpo.vertex_groups[nombre].index
        return np.array([any(g.group == i and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices])

    B = P[grupo("body")]
    out = {}
    for lado, signo in (("izq", -1), ("der", 1)):
        Eo = E[np.sign(E[:, 0]) == signo]
        c = (Eo.max(0) + Eo.min(0)) / 2
        r = (Eo.max(0) - Eo.min(0)).max() / 2
        anillo = B[(np.linalg.norm(B - c, axis=1) < r + 0.0015) & (B[:, 1] < c[1] - 0.004)]
        ext = anillo[np.argmax(np.abs(anillo[:, 0]))]
        interno = anillo[np.argmin(np.abs(anillo[:, 0]))]
        mx, mz = (ext[0] + interno[0]) / 2, (ext[2] + interno[2]) / 2
        cen = anillo[np.abs(anillo[:, 0] - mx) < 0.0025]
        sup, inf = cen[cen[:, 2] > mz], cen[cen[:, 2] <= mz]
        out[f"ojo_{lado}_ext"], out[f"ojo_{lado}_int"] = px(ext), px(interno)
        out[f"parpado_sup_{lado}"] = px(sup[np.argmin(sup[:, 2])] if len(sup) else cen[np.argmax(cen[:, 2])])
        out[f"parpado_inf_{lado}"] = px(inf[np.argmax(inf[:, 2])] if len(inf) else cen[np.argmin(cen[:, 2])])
        O = P[grupo("ears")]
        O = O[np.sign(O[:, 0]) == signo]
        out[f"oreja_{lado}_arriba"], out[f"oreja_{lado}_abajo"] = px(O[np.argmax(O[:, 2])]), px(O[np.argmin(O[:, 2])])
        comisura = P[COMISURA] if np.sign(P[COMISURA][0]) == signo else P[COMISURA] * np.array([-1, 1, 1])
        out[f"comisura_{lado}"] = px(comisura)
    labios = P[grupo("lips")]
    labios = labios[np.abs(labios[:, 0]) < 0.003]
    z_sup, z_inf = labios[:, 2].max(), labios[:, 2].min()
    medio = B[(np.abs(B[:, 0]) < 0.003) & (B[:, 2] < oz) & (B[:, 2] > z_sup)]
    frente = []
    for z in np.arange(z_sup, oz - 0.02, 0.0008):
        f = medio[np.abs(medio[:, 2] - z) < 0.0006]
        if len(f):
            frente.append((z, f[:, 1].min()))
    frente = np.array(frente)
    z_punta = frente[np.argmin(frente[:, 1]), 0]
    debajo = frente[frente[:, 0] < z_punta]
    # Sin las muestras del interior de la fosa nasal (más de 2 cm detrás de la punta),
    # que aparecen en la línea media cuando la nariz se alarga.
    debajo = debajo[debajo[:, 1] < frente[:, 1].min() + 0.02]
    # El surco del labio de arriba es casi plano: el más hundido saltaba hasta 7 mm
    # entre dos construcciones casi iguales. Se toma la unión con la nariz: bajando
    # desde la punta, el primero que llega a 1 mm de lo más hundido.
    hondo = debajo[:, 1].max()
    z_sub = debajo[debajo[:, 1] > hondo - 0.001][:, 0].max()
    menton = B[(np.abs(B[:, 0]) < 0.003) & (B[:, 1] < oy + 0.03) & (B[:, 2] < z_inf) & (B[:, 2] > oz - 0.16)][:, 2].min()
    for nombre, z in (("subnasal", z_sub), ("labio_sup", z_sup), ("boca", P[COMISURA][2]), ("labio_inf", z_inf), ("menton", menton)):
        out[nombre] = px((0, 0, z))
    banda = B[np.abs(B[:, 2] - (z_sub + 0.004)) < 0.0025]
    for lado, signo in (("izq", -1), ("der", 1)):
        mitad = banda[np.sign(banda[:, 0]) == signo]
        mejilla = mitad[np.abs(np.abs(mitad[:, 0]) - 0.028) < 0.002][:, 1].min()
        nariz = mitad[(mitad[:, 1] < mejilla - 0.003) & (np.abs(mitad[:, 0]) < 0.028)]
        out[f"ala_{lado}"] = px((signo * np.abs(nariz[:, 0]).max(), 0, z_sub + 0.004))
    ruta = os.path.join(carpeta, f"puntos_{etiqueta}.json")
    with open(ruta, "w") as archivo:
        json.dump(out, archivo, indent=1)
    return ruta


def espalda_alineada(quien, etiqueta, carpeta, coronilla):
    """Vista de espaldas ortográfica a la escala de las alineadas, con lo más
    alto de la cabeza en la fila "coronilla" (la de la celda de espaldas de la
    referencia gris). Usa el render tal como esté la escena (arcilla incluida)."""
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.type = "ORTHO"
    camara.data.sensor_fit = "VERTICAL"
    P, _, oz, _, d = _forma_reposo(quien)
    pxm = (ALINEADA["menton"] - ALINEADA["ojos"]) / d
    arriba = P[np.abs(P[:, 0]) < 0.08][:, 2].max()
    escena.render.resolution_x = escena.render.resolution_y = 1024
    camara.data.ortho_scale = 1024 / pxm
    camara.location = Vector((0, 3, arriba - (512 - coronilla) / pxm))
    camara.rotation_euler = Vector((0, -1, 0)).to_track_quat("-Z", "Y").to_euler()
    ruta = os.path.join(carpeta, f"arcilla_{etiqueta}_espalda_alineada.png")
    escena.render.filepath = ruta
    bpy.ops.render.render(write_still=True)
    return ruta


def tres_cuartos_alineada(quien, etiqueta, carpeta, giros=(25, 30, 35, 40, 45, 50)):
    """Vistas de 3/4 ortográficas (la cara gira hacia la derecha de la imagen,
    como la celda de arriba al medio de referencia-caras-<quien>-gris.png), con
    los ojos en y=340 y el mentón en y=590, una por cada giro en grados desde
    el frente. Escribe arcilla_<etiqueta>_34_<giro>.png; las mide
    .medir/medir_tres_cuartos.py. Usa la escena tal como esté (arcilla incluida)."""
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.type = "ORTHO"
    camara.data.sensor_fit = "VERTICAL"
    _, _, oz, _, d = _forma_reposo(quien)
    pxm = (ALINEADA["menton"] - ALINEADA["ojos"]) / d
    escena.render.resolution_x = escena.render.resolution_y = 1024
    camara.data.ortho_scale = 1024 / pxm
    zc = oz - (512 - ALINEADA["ojos"]) / pxm
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    cabeza = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local
    rutas = []
    for giro in giros:
        a = math.radians(giro)
        direccion = Vector((-math.sin(a), -math.cos(a), 0))
        camara.location = Vector((cabeza.x, cabeza.y, zc)) + direccion * 3
        camara.rotation_euler = (-direccion).to_track_quat("-Z", "Y").to_euler()
        ruta = os.path.join(carpeta, f"arcilla_{etiqueta}_34_{giro}.png")
        escena.render.filepath = ruta
        bpy.ops.render.render(write_still=True)
        rutas.append(ruta)
    return rutas


def defectos_forma(quien, zonas=None):
    """Ángulo máximo (grados) entre caras vecinas por zona, en la malla en
    reposo con todas las shape keys, y el mismo ángulo con "Ajuste.formas"
    apagada (la malla del generador sin las formas propias). Un pliegue o un
    escalón nuevo sube el máximo. zonas: {nombre: (hueso, desde, radio)};
    por defecto la nuca y las dos mejillas. Solo la piel (grupo "body", sin
    las orejas): los bordes de los ojos y la geometría auxiliar dan 90–130°."""
    import bmesh as _bmesh
    cuerpo = bpy.data.objects[quien.capitalize()]
    esqueleto = cuerpo.find_armature()
    _, _, oz, oy, _ = _forma_reposo(quien)
    cabeza = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local
    if zonas is None:
        zonas = {"nuca": (cabeza + Vector((0, 0.07, -0.025)), 0.07),
                 "mejilla izquierda": (Vector((-0.045, oy + 0.025, oz - 0.035)), 0.035),
                 "mejilla derecha": (Vector((0.045, oy + 0.025, oz - 0.035)), 0.035),
                 "oreja izquierda": (cabeza + Vector((-0.075, 0.03, 0.035)), 0.035),
                 "mandíbula izquierda": (Vector((-0.05, oy + 0.06, oz - 0.09)), 0.03)}
    claves = cuerpo.data.shape_keys.key_blocks
    formas = claves.get("Ajuste.formas")

    grupos = {g.name: g.index for g in cuerpo.vertex_groups}
    piel = np.array([any(g.group == grupos["body"] and g.weight > 0.5 for g in v.groups)
                     and not any(g.group == grupos.get("ears", -1) and g.weight > 0.1 for g in v.groups)
                     for v in cuerpo.data.vertices])

    def maximos():
        bm = _bmesh.new()
        bm.from_mesh(cuerpo.data)
        bm.verts.ensure_lookup_table()
        for v, p in zip(bm.verts, _posiciones(cuerpo)):
            v.co = p
        bm.normal_update()
        salida = {}
        for nombre, (centro, radio) in zonas.items():
            angulos = []
            for e in bm.edges:
                if len(e.link_faces) != 2 or (e.verts[0].co - centro).length > radio:
                    continue
                if "oreja" not in nombre and not all(piel[v.index] for f in e.link_faces for v in f.verts):
                    continue
                f1, f2 = e.link_faces
                angulos.append(math.degrees(f1.normal.angle(f2.normal, 0.0)))
            angulos = np.array(angulos or [0.0])
            salida[nombre] = {"max": round(float(angulos.max()), 1), "p95": round(float(np.percentile(angulos, 95)), 1)}
        bm.free()
        return salida

    con = maximos()
    sin = None
    if formas is not None:
        valor = formas.value
        formas.value = 0.0
        sin = maximos()
        formas.value = valor
    return {"con formas propias": con, "sin formas propias": sin}
