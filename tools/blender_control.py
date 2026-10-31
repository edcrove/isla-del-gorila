"""Renders de control de los personajes en Blender, siempre con la misma cámara
y la misma luz, para comparar entre versiones:

    exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_control.py").read())
    crear("nicolas"); control("nicolas", "/ruta/de/salida", "v1")

Deja <quien>_<etiqueta>_{frente,perfil,espalda,cabeza_frente,cabeza_perfil,cabeza_espalda}.png
con fondo gris neutro, cámara ortográfica y luz de estudio pareja.
"""

import math
import os

exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_mpfb.py").read(), globals())

VISTAS = {"frente": (0.0, -1.0), "perfil": (1.0, 0.0), "espalda": (0.0, 1.0)}


def _estudio():
    """Cámara ortográfica, tres luces de área y mundo gris (se rehacen cada vez)."""
    escena = bpy.context.scene
    for nombre in ("Control.camara", "Control.principal", "Control.relleno", "Control.contra"):
        if nombre in bpy.data.objects:
            bpy.data.objects.remove(bpy.data.objects[nombre])
    datos = bpy.data.cameras.new("Control.camara")
    datos.type = "ORTHO"
    camara = bpy.data.objects.new("Control.camara", datos)
    escena.collection.objects.link(camara)
    escena.camera = camara
    for nombre, energia, donde in (
        ("Control.principal", 900, (-2.5, -3.0, 3.0)),
        ("Control.relleno", 350, (3.0, -2.0, 1.5)),
        ("Control.contra", 600, (1.0, 3.5, 3.0)),
    ):
        luz = bpy.data.lights.new(nombre, "AREA")
        luz.energy = energia
        luz.size = 2.5
        objeto = bpy.data.objects.new(nombre, luz)
        escena.collection.objects.link(objeto)
        objeto.location = donde
        direccion = Vector((0, 0, 1.0)) - Vector(donde)
        objeto.rotation_euler = direccion.to_track_quat("-Z", "Y").to_euler()
    mundo = escena.world or bpy.data.worlds.new("Control")
    escena.world = mundo
    mundo.use_nodes = True
    fondo = next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND")
    fondo.inputs["Color"].default_value = (0.18, 0.18, 0.19, 1.0)
    fondo.inputs["Strength"].default_value = 0.6
    escena.render.engine = "BLENDER_EEVEE"
    escena.render.film_transparent = False
    escena.view_settings.view_transform = "AgX"
    escena.render.image_settings.file_format = "PNG"
    return camara


def control(quien, carpeta, etiqueta):
    """Cuerpo entero (frente, perfil, espalda) y cabeza en tres vistas."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    _subdividir(esqueleto)  # como llega al juego
    cabeza = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0, 0.1))
    for nombre, (x, y) in VISTAS.items():
        for plano, centro, alto, (ancho_px, alto_px) in (
            ("", Vector((0, 0, 0.92)), 2.05, (900, 1400)),
            ("cabeza_", cabeza, 0.42, (900, 900)),
        ):
            escena.render.resolution_x, escena.render.resolution_y = ancho_px, alto_px
            camara.data.ortho_scale = alto * max(1.0, ancho_px / alto_px)
            camara.location = centro + Vector((x, y, 0)) * 6
            camara.rotation_euler = (Vector((-x, -y, 0))).to_track_quat("-Z", "Y").to_euler()
            escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_{plano}{nombre}.png")
            bpy.ops.render.render(write_still=True)


ANIMACIONES = RAIZ + "assets/modelos/personajes_realistas/animaciones_humanoide.glb"
## Poses para revisar deformaciones e intersecciones: (animación, fracción del ciclo).
POSES = (("Walk_Loop", 0.25), ("Jog_Fwd_Loop", 0.25), ("Sprint_Loop", 0.25), ("Crouch_Idle_Loop", 0.5), ("Pistol_Idle_Loop", 0.5))


def _fuente():
    """El esqueleto de las animaciones de Quaternius (se importa una vez)."""
    if "Animaciones" in bpy.data.objects:
        return bpy.data.objects["Animaciones"]
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=ANIMACIONES)
    nuevos = [o for o in bpy.data.objects if o not in antes]
    fuente = next(o for o in nuevos if o.type == "ARMATURE")
    fuente.name = "Animaciones"
    for o in nuevos:
        if o is not fuente:
            o.hide_render = o.hide_viewport = True
    return fuente


def posar(quien, accion, fraccion):
    """Pone al personaje en la pose de esa animación (adaptada como en Godot:
    se alinea primero la dirección de reposo de cada hueso con la de Quaternius,
    que está en T, y después se aplica la rotación de la animación)."""
    fuente = _fuente()
    fuente.animation_data_create()
    fuente.animation_data.action = bpy.data.actions[accion]
    inicio, fin = fuente.animation_data.action.frame_range
    bpy.context.scene.frame_set(int(inicio + (fin - inicio) * fraccion))
    destino = bpy.data.objects[quien.capitalize() + ".rig"]
    huesos_fuente = {b.name.lower(): b for b in fuente.pose.bones}
    for hueso in destino.pose.bones:
        hueso.matrix_basis.identity()
    bpy.context.view_layer.update()
    raiz_f = huesos_fuente["pelvis"]
    escala = (destino.matrix_world @ destino.data.bones["pelvis"].head_local).z / (fuente.matrix_world @ raiz_f.bone.head_local).z

    def orden(hueso):
        yield hueso
        for hijo in hueso.children:
            yield from orden(hijo)

    for hueso in orden(destino.pose.bones[0] if destino.pose.bones[0].parent is None else destino.pose.bones["Root"]):
        origen = huesos_fuente.get(hueso.name.lower())
        if origen is None:
            continue
        reposo_f = (fuente.matrix_world @ origen.bone.matrix_local).to_quaternion()
        pose_f = (fuente.matrix_world @ origen.matrix).to_quaternion()
        reposo_d = destino.matrix_world @ hueso.bone.matrix_local
        # De la dirección de reposo de MPFB (A) a la de Quaternius (T).
        dir_d = reposo_d.to_3x3() @ Vector((0, 1, 0))
        dir_f = (fuente.matrix_world @ origen.bone.matrix_local).to_3x3() @ Vector((0, 1, 0))
        alinear = dir_d.rotation_difference(dir_f)
        giro = (pose_f @ reposo_f.inverted()) @ alinear @ reposo_d.to_quaternion()
        actual = destino.matrix_world @ hueso.matrix
        posicion = actual.translation
        if hueso.name == "pelvis":
            mov = (fuente.matrix_world @ origen.matrix).translation - (fuente.matrix_world @ origen.bone.matrix_local).translation
            posicion = reposo_d.translation + mov * escala
        hueso.matrix = destino.matrix_world.inverted() @ (Matrix.Translation(posicion) @ giro.to_matrix().to_4x4())
        bpy.context.view_layer.update()


def poses(quien, carpeta, etiqueta):
    """Una imagen por pose (de costado y de tres cuartos), para revisar el pelo,
    la cola, las correas y la ropa en movimiento."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    _subdividir(esqueleto)
    escena.render.resolution_x, escena.render.resolution_y = 900, 1200
    for accion, fraccion in POSES:
        posar(quien, accion, fraccion)
        for nombre, (x, y) in (("perfil", (1.0, 0.0)), ("tres_cuartos", (0.7, -0.7))):
            camara.data.ortho_scale = 2.1
            camara.location = Vector((0, 0, 0.9)) + Vector((x, y, 0)).normalized() * 6
            camara.rotation_euler = Vector((-x, -y, 0)).to_track_quat("-Z", "Y").to_euler()
            escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_{accion}_{nombre}.png")
            bpy.ops.render.render(write_still=True)
    for hueso in esqueleto.pose.bones:
        hueso.matrix_basis.identity()


## Vistas de la cara: (dirección de la cámara desde la cabeza, en planta).
## "tres_cuartos" es el ángulo del recuadro ROSTRO de la hoja de referencia
## (la cara gira hacia la derecha de la imagen: cámara del lado derecho del personaje).
VISTAS_ROSTRO = {"frente": (0.0, -1.0), "tres_cuartos": (-0.55, -0.83), "perfil": (-1.0, 0.0)}


def rostro(quien, carpeta, etiqueta, tamano=900):
    """Primer plano de la cara con cámara en perspectiva (teleobjetivo, como un
    retrato), para compararla con los recuadros ROSTRO de la referencia."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.type = "PERSP"
    camara.data.lens = 85
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    _subdividir(esqueleto)
    cabeza = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local
    centro = cabeza + Vector((0, 0, 0.075))
    escena.render.resolution_x = escena.render.resolution_y = tamano
    for nombre, (x, y) in VISTAS_ROSTRO.items():
        direccion = Vector((x, y, 0.05)).normalized()
        camara.location = centro + direccion * 0.9
        camara.rotation_euler = (-direccion).to_track_quat("-Z", "Y").to_euler()
        escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_rostro_{nombre}.png")
        bpy.ops.render.render(write_still=True)


def _posiciones_np(objeto, sin=()):
    """Como _posiciones() de blender_mpfb, pero en un array (es mucho más
    rápido). "sin": shape keys que no cuentan."""
    claves = objeto.data.shape_keys
    n = len(objeto.data.vertices)
    base = np.empty(n * 3, np.float32)
    claves.reference_key.data.foreach_get("co", base)
    base = base.reshape(n, 3)
    posiciones = base.copy()
    otra = np.empty(n * 3, np.float32)
    for clave in claves.key_blocks:
        if clave is claves.reference_key or clave.value == 0 or clave.mute or clave.name in sin:
            continue
        clave.data.foreach_get("co", otra)
        posiciones += (otra.reshape(n, 3) - base) * clave.value
    matriz = np.array(objeto.matrix_world)
    return posiciones @ matriz[:3, :3].T + matriz[:3, 3]


def _cinta(puntos, normal):
    """Largo de una cinta métrica alrededor de los puntos: el perímetro de su
    envolvente convexa, proyectada al plano de la sección."""
    normal = np.asarray(normal, float) / np.linalg.norm(normal)
    u = np.cross(normal, (0, 0, 1) if abs(normal[2]) < 0.9 else (1, 0, 0))
    u /= np.linalg.norm(u)
    v = np.cross(normal, u)
    plano = sorted(map(tuple, np.stack([puntos @ u, puntos @ v], 1)))

    def giro(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    mitades = []
    for orden in (plano, plano[::-1]):
        mitad = []
        for p in orden:
            while len(mitad) >= 2 and giro(mitad[-2], mitad[-1], p) <= 0:
                mitad.pop()
            mitad.append(p)
        mitades += mitad[:-1]
    casco = np.array(mitades)
    return float(np.linalg.norm(np.roll(casco, -1, 0) - casco, axis=1).sum())


class _Cuerpo:
    """La malla del cuerpo (sin ayudantes) en su forma real, para cortarla."""

    def __init__(self, quien):
        self.objeto = bpy.data.objects[quien.capitalize()]
        self.esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
        # Sin el hundido de la piel debajo de la musculosa (es ajuste de la
        # ropa, no anatomía: con la musculosa corta caía en la cintura).
        self.P = _posiciones_np(self.objeto, sin=("Ajuste.torso",))
        grupo = self.objeto.vertex_groups["body"].index
        self.en_cuerpo = np.zeros(len(self.P), bool)
        for v in self.objeto.data.vertices:
            self.en_cuerpo[v.index] = any(g.group == grupo and g.weight > 0.5 for g in v.groups)
        caras = np.empty(len(self.objeto.data.polygons) * 4, np.int64)
        self.objeto.data.polygons.foreach_get("vertices", caras)  # la malla base es toda de quads
        caras = caras.reshape(-1, 4)
        self.caras = caras[self.en_cuerpo[caras].all(1)]
        self.piso = self.P[self.en_cuerpo, 2].min()

    def hueso(self, nombre):
        b = self.esqueleto.data.bones[nombre]
        return np.array(self.esqueleto.matrix_world @ b.head_local), np.array(self.esqueleto.matrix_world @ b.tail_local)

    def corte(self, origen, normal=(0, 0, 1)):
        """Sección por un plano: una lista de anillos (arrays de puntos), uno por
        cada parte cortada (tronco, brazos, piernas)."""
        normal = np.asarray(normal, float) / np.linalg.norm(normal)
        d = (self.P - origen) @ normal
        caras = self.caras[(d[self.caras] > 0).any(1) & ~(d[self.caras] > 0).all(1)]
        puntos, padre = {}, {}

        def raiz(k):
            while padre[k] != k:
                padre[k] = padre[padre[k]]
                k = padre[k]
            return k
        for cara in caras:
            aristas = []
            for a, b in zip(cara, np.roll(cara, -1)):
                if (d[a] > 0) != (d[b] > 0):
                    k = (min(a, b), max(a, b))
                    if k not in puntos:
                        t = d[k[0]] / (d[k[0]] - d[k[1]])
                        puntos[k] = self.P[k[0]] + t * (self.P[k[1]] - self.P[k[0]])
                        padre[k] = k
                    aristas.append(k)
            for k in aristas[1:]:
                padre[raiz(k)] = raiz(aristas[0])
        anillos = {}
        for k, p in puntos.items():
            anillos.setdefault(raiz(k), []).append(p)
        return [np.array(a) for a in anillos.values()]

    def tronco(self, z):
        anillos = [a for a in self.corte(np.array((0, 0, z))) if a[:, 0].min() < 0 < a[:, 0].max()]
        return max(anillos, key=len) if anillos else None

    def pierna(self, z):
        anillos = [a for a in self.corte(np.array((0, 0, z))) if a[:, 0].min() > 0.01]
        return min(anillos, key=lambda a: abs(a[:, 0].mean() - 0.1)) if anillos else None


def medidas(quien, mostrar=True):
    """Medidas del cuerpo en cm (en reposo, sin ropa), como las toma una cinta,
    y la diferencia con las de PERSONAJES[quien]["medidas"]."""
    c = _Cuerpo(quien)
    vertical = (0, 0, 1)
    r = {"altura": c.P[c.en_cuerpo, 2].max() - c.piso}
    # Biacromial: entre los centros de las articulaciones de los hombros, más
    # ~2 cm por lado hasta el borde del acromion.
    r["hombros_biacromial"] = np.linalg.norm(c.hueso("upperarm_l")[0] - c.hueso("upperarm_r")[0]) + 0.04
    # Entrepierna: la altura más alta a la que las piernas ya están separadas.
    z = c.hueso("pelvis")[0][2]
    while z > 0.4:
        # (Sin las manos: en reposo quedan a la altura de la pelvis.)
        anillos = [a for a in c.corte(np.array((0, 0, z))) if len(a) > 20 and np.abs(a[:, 0]).max() < 0.3]
        if any(a[:, 0].min() > 0 for a in anillos) and any(a[:, 0].max() < 0 for a in anillos):
            break
        z -= 0.002
    entrepierna = z
    r["entrepierna"] = entrepierna - c.piso
    # Busto: a la altura de los pezones.
    grupo = c.objeto.vertex_groups["nippleTip"].index
    pezon = float(np.mean([c.P[v.index, 2] for v in c.objeto.data.vertices if any(g.group == grupo for g in v.groups)]))
    r["busto"] = max(_cinta(c.tronco(pezon + dz), vertical) for dz in np.arange(-0.02, 0.021, 0.005))
    # Bajo busto: 1 cm debajo del pliegue, donde el frente a la altura de las
    # mamas ya no sobresale del esternón.
    pliegue = pezon
    while pliegue > pezon - 0.15:
        pliegue -= 0.003
        anillo = c.tronco(pliegue)
        x = np.abs(anillo[:, 0])
        if anillo[(x > 0.05) & (x < 0.12), 1].min() >= anillo[x < 0.02, 1].min() - 0.003:
            break
    r["bajo_busto"] = _cinta(c.tronco(pliegue - 0.01), vertical)
    # Cintura: el contorno mínimo del tronco; cadera: el máximo debajo de ella.
    alturas = np.arange(entrepierna + 0.12, pezon - 0.1, 0.005)
    contornos = [_cinta(c.tronco(h), vertical) for h in alturas]
    cintura = alturas[int(np.argmin(contornos))]
    r["cintura"] = min(contornos)
    r["cadera"] = max(_cinta(c.tronco(h), vertical) for h in np.arange(entrepierna + 0.02, cintura - 0.05, 0.005))
    r["muslo"] = max(_cinta(a, vertical) for a in (c.pierna(entrepierna - dz) for dz in (0.02, 0.03, 0.04)) if a is not None)
    r["pantorrilla"] = max(_cinta(a, vertical) for a in (c.pierna(h) for h in np.arange(0.25, 0.45, 0.01)) if a is not None)
    # Brazo relajado: a mitad del húmero, perpendicular al hueso.
    a, b = c.hueso("upperarm_l")
    anillo = min(c.corte((a + b) / 2, b - a), key=lambda anillo: np.linalg.norm(anillo.mean(0) - (a + b) / 2))
    r["brazo"] = _cinta(anillo, b - a)
    r = {k: round(float(v) * 100, 1) for k, v in r.items()}
    objetivo = PERSONAJES[quien].get("medidas", {})
    if mostrar:
        for k, v in r.items():
            print(f"{k:20s} {v:6.1f}" + (f"  (objetivo {objetivo[k]}, {v - objetivo[k]:+.1f})" if k in objetivo else ""))
    return r


## Medida -> target de MPFB que la mueve (con signo: el valor positivo carga
## el "-incr" y el negativo el "-decr").
TARGETS_DE_MEDIDAS = {
    # (Sin "bajo_busto": su medida salta cuando cambia el pliegue del busto.)
    "busto": "measure-bust-circ", "cintura": "measure-waist-circ",
    "cadera": "measure-hips-circ", "hombros_biacromial": "measure-shoulder-dist", "brazo": "measure-upperarm-circ",
    "muslo": "measure-thigh-circ", "pantorrilla": "measure-calf-circ", "entrepierna": "measure-upperleg-height",
}


def _poner_medida(cuerpo, base, valor):
    """Carga (o cambia) el par -incr/-decr de un target de medida."""
    claves = cuerpo.data.shape_keys.key_blocks
    for sufijo, v in (("-incr", max(valor, 0.0)), ("-decr", max(-valor, 0.0))):
        nombre = base + sufijo
        if nombre in claves:
            claves[nombre].value = v
        elif v:
            TargetService.load_target(cuerpo, TargetService.target_full_path(nombre), weight=v, name=nombre)


def _solo_cuerpo(quien, detalles):
    """Arma solo el cuerpo con su esqueleto (sin ropa ni pelo, unos segundos):
    los huesos se calculan con la forma, y el biacromial y el brazo dependen
    de ellos, así que esas medidas no se pueden ajustar cambiando los
    targets en vivo. Borra el personaje completo (después hay que crearlo)."""
    datos = PERSONAJES[quien]
    _limpiar()
    cuerpo = HumanService.create_human(macro_detail_dict=datos["macro"])
    cuerpo.name = quien.capitalize()
    for target, valor in detalles.items():
        if valor:
            TargetService.load_target(cuerpo, TargetService.target_full_path(target), weight=valor, name=target)
    if "escala_cabeza" in datos:
        _escalar_cabeza(cuerpo, datos["escala_cabeza"])
    HumanService.add_builtin_rig(cuerpo, "game_engine")
    if "musculos_geometria" in datos:
        _musculos_en_la_malla(cuerpo, datos["musculos_geometria"])
    for o in bpy.data.objects:
        if o.name == "Icosphere":
            bpy.data.objects.remove(o)
    return cuerpo


def ajustar_medidas(quien, objetivo=None, vueltas=3, paso=0.15):
    """Lleva el cuerpo a las medidas de PERSONAJES[quien]["medidas"] moviendo los
    measure-* de MPFB por mínimos cuadrados (son casi lineales: con dos o tres
    vueltas alcanza). Rearma el cuerpo solo (_solo_cuerpo) en cada prueba.
    Devuelve los "detalles" nuevos para copiar a PERSONAJES."""
    objetivo = objetivo or PERSONAJES[quien]["medidas"]
    nombres = [k for k in TARGETS_DE_MEDIDAS if k in objetivo]
    detalles = dict(PERSONAJES[quien]["detalles"])

    def con(x):
        d = {k: v for k, v in detalles.items() if not any(k.startswith(TARGETS_DE_MEDIDAS[n] + "-") for n in nombres)}
        for n, v in zip(nombres, x):
            d[TARGETS_DE_MEDIDAS[n] + ("-incr" if v >= 0 else "-decr")] = round(abs(float(v)), 3)
        return d

    def medir(x):
        _solo_cuerpo(quien, con(x))
        return medidas(quien, mostrar=False)
    x = np.array([detalles.get(TARGETS_DE_MEDIDAS[k] + "-incr", 0.0) - detalles.get(TARGETS_DE_MEDIDAS[k] + "-decr", 0.0) for k in nombres])

    def errores(m):
        return np.array([objetivo[k] - m[k] for k in nombres])
    m0 = medir(x)
    for _ in range(vueltas):
        error = errores(m0)
        print("error", dict(zip(nombres, np.round(error, 1))))
        if np.abs(error).max() < 0.3:
            break
        J = np.zeros((len(nombres), len(nombres)))
        for j in range(len(nombres)):
            m1 = medir(x + paso * np.eye(len(nombres))[j])
            J[:, j] = [(m1[n] - m0[n]) / paso for n in nombres]
        delta = np.linalg.lstsq(J, error, rcond=None)[0]
        # Amortiguado: los pares -incr/-decr no son lineales al cruzar el cero
        # (busto, bajo busto y cintura se acoplan y el paso entero divergía).
        for _ in range(4):
            nuevo = np.clip(x + delta, -1.0, 1.0)
            m1 = medir(nuevo)
            if np.linalg.norm(errores(m1)) < np.linalg.norm(error):
                x, m0 = nuevo, m1
                break
            delta /= 2
        else:
            break
    medir(x)
    medidas(quien)
    return {k: v for k, v in con(x).items() if k.startswith("measure-")}
