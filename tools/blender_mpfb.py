"""Arma a Nicolás y Valentina realistas con MPFB (MakeHuman para Blender) y los
assets CC0/CC-BY de MakeHuman, siguiendo arte-concepto/referencia-personajes.png.

Necesita en Blender 5.x el addon MPFB y los paquetes de assets: system assets,
skins01, hair01, shoes01, pants01, shirts01-03 y gloves01.

Se corre dentro de Blender, por ejemplo:
    exec(open("/ruta/a/isla-del-gorila/tools/blender_mpfb.py").read())
    crear("valentina")

El esqueleto es el "game_engine" de MPFB: sus huesos se llaman como los de las
animaciones del juego (pelvis, spine_01, thigh_l...).
"""

import os

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
from bl_ext.user_default.mpfb.services.targetservice import TargetService

DATOS = LocationService.get_user_data()
## Texturas teñidas (las originales de MakeHuman quedan como están).
TENIDAS = "/Users/crove/dev/personal/isla-del-gorila/assets/modelos/personajes_realistas/texturas/"

PERSONAJES = {
    "valentina": {
        # 0 = mujer; edad 0.5 son 25 años; un poco más musculosa y alta que el promedio.
        "macro": {
            "gender": 0.0, "age": 0.55, "muscle": 0.78, "weight": 0.5, "proportions": 0.7,
            "height": 0.58, "cupsize": 0.75, "firmness": 0.7,
            "race": {"caucasian": 0.75, "asian": 0.1, "african": 0.15},
        },
        # Como en la referencia: atlética, brazos y hombros marcados, cintura
        # angosta, cadera y cola más llenas, labios carnosos y pómulos.
        "detalles": {
            "measure-waist-circ-decr": 0.5, "hip-scale-horiz-incr": 0.25, "buttocks-volume-incr": 0.35,
            "l-upperarm-muscle-incr": 0.6, "r-upperarm-muscle-incr": 0.6,
            "l-upperarm-shoulder-muscle-incr": 0.4, "r-upperarm-shoulder-muscle-incr": 0.4,
            "l-lowerarm-muscle-incr": 0.3, "r-lowerarm-muscle-incr": 0.3, "torso-muscle-dorsi-incr": 0.25,
            "mouth-upperlip-volume-incr": 0.35, "mouth-lowerlip-volume-incr": 0.3,
            "l-cheek-bones-incr": 0.3, "r-cheek-bones-incr": 0.3,
            # Cara ovalada (la de MakeHuman es redonda).
            "head-scale-horiz-decr": 0.15, "l-cheek-volume-decr": 0.35, "r-cheek-volume-decr": 0.35,
            "chin-width-decr": 0.2,
        },
        "bronceado": (0.98, 0.88, 0.78),
        "pecas": 0.25,
        "piel": "skins/toigo_light_skin_female_bronze/toigo_light_skin_female_bronze.mhmat",
        "ojos": "eyes/materials/brown.mhmat",
        "cejas": "eyebrows/eyebrow010/eyebrow010.mhclo",
        "pestanas": "eyelashes/eyelashes02/eyelashes02.mhclo",
        "pelo": "hair/ponytail01/ponytail01.mhclo",
        "ropa": [
            "clothes/elvs_lara_tank1/elvs_lara_tank1.mhclo",
            "clothes/cortu_cargo_pants/cortu_cargo_pants.mhclo",
            "clothes/mindfront_shoes_biker_boots_female/mindfront_shoes_biker_boots_female.mhclo",
            "clothes/toigo_gloves_short/toigo_gloves_short.mhclo",
        ],
        # Colores medidos en la referencia (sRGB, comparando con un render en el
        # mismo lugar): musculosa bordó apagada, cargo marrón oliva,
        # borcegos marrón oscuro, guantes de cuero marrón y pelo castaño oscuro.
        "tenir": {
            "elvs_lara_tank1": (0.25, 0.10, 0.10),
            "cortu_cargo_pants": (0.34, 0.29, 0.21),
            "mindfront_shoes_biker_boots_female": (0.24, 0.15, 0.09),
            "toigo_gloves_short": (0.22, 0.14, 0.10),
            "ponytail01": (0.25, 0.15, 0.09),
        },
        "sin_dedos": True,
        "accesorios": ("cinturon", "funda", "collar", "correas_mochila"),
    },
    "nicolas": {
        # 1 = varón; unos 35 años, atlético.
        "macro": {
            "gender": 1.0, "age": 0.62, "muscle": 0.92, "weight": 0.5, "proportions": 0.7,
            "height": 0.62, "cupsize": 0.5, "firmness": 0.5,
            "race": {"caucasian": 0.8, "asian": 0.05, "african": 0.15},
        },
        # Como en la referencia: espalda en V, hombros anchos, pecho y brazos
        # grandes, cintura sin panza, cuello grueso y mandíbula cuadrada.
        "detalles": {
            "torso-vshape-incr": 0.7, "torso-muscle-pectoral-incr": 0.6, "torso-muscle-dorsi-incr": 0.5,
            "measure-shoulder-dist-incr": 0.35, "measure-waist-circ-decr": 0.35,
            "l-upperarm-muscle-incr": 0.85, "r-upperarm-muscle-incr": 0.85, "measure-upperarm-circ-incr": 0.3,
            "l-upperarm-shoulder-muscle-incr": 0.55, "r-upperarm-shoulder-muscle-incr": 0.55,
            "l-lowerarm-muscle-incr": 0.7, "r-lowerarm-muscle-incr": 0.7,
            "neck-scale-horiz-incr": 0.3, "chin-width-incr": 0.4, "chin-prominent-incr": 0.25,
            "chin-bones-incr": 0.35,
        },
        "piel": "skins/young_caucasian_male/young_caucasian_male.mhmat",
        "ojos": "eyes/materials/brown.mhmat",
        "cejas": "eyebrows/eyebrow001/eyebrow001.mhclo",
        "pestanas": "eyelashes/eyelashes01/eyelashes01.mhclo",
        "pelo": "hair/short02/short02.mhclo",
        "ropa": [
            "clothes/elvs_male_shirt_untucked_bd1/elvs_male_shirt_untucked_bd1.mhclo",
            "clothes/cortu_cargo_pants/cortu_cargo_pants.mhclo",
            "clothes/mindfront_shoes_biker_boots_male/mindfront_shoes_biker_boots_male.mhclo",
        ],
        # Camisa de manga corta: la manga se corta a esta fracción del brazo
        # (0 = hombro, 1 = codo).
        "manga": 0.45,
        "barba": True,
        "escote_abierto": True,
        "accesorios": ("cinturon", "funda", "reloj", "collar", "correas_mochila"),
        # En la referencia las correas de la mochila de Nicolás son de cuero.
        "correas_cuero": True,
        "tenir": {
            "elvs_male_shirt_untucked_bd1": (0.35, 0.34, 0.27),
            "cortu_cargo_pants": (0.34, 0.29, 0.21),
            "mindfront_shoes_biker_boots_male": (0.24, 0.15, 0.09),
            "short02": (0.13, 0.08, 0.05),
        },
    },
}


def _posiciones(objeto):
    """Posiciones reales (en el mundo, en reposo) de los vértices: en el cuerpo de
    MPFB v.co es la malla base neutra; la forma del personaje está en las shape keys."""
    claves = objeto.data.shape_keys
    if claves is None:
        return [objeto.matrix_world @ v.co for v in objeto.data.vertices]
    base = claves.reference_key
    posiciones = [p.co.copy() for p in base.data]
    for clave in claves.key_blocks:
        if clave is base or clave.value == 0 or clave.mute:
            continue
        for i, (p, b) in enumerate(zip(clave.data, base.data)):
            posiciones[i] += (p.co - b.co) * clave.value
    return [objeto.matrix_world @ p for p in posiciones]


def _ruta(relativa):
    ruta = os.path.join(DATOS, relativa)
    if not os.path.exists(ruta):
        raise FileNotFoundError(ruta)
    return ruta


def _limpiar():
    for coleccion in (bpy.data.objects, bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.images):
        for dato in list(coleccion):
            coleccion.remove(dato)


def crear(quien):
    datos = PERSONAJES[quien]
    _limpiar()
    cuerpo = HumanService.create_human(macro_detail_dict=datos["macro"])
    cuerpo.name = quien.capitalize()
    for target, valor in datos.get("detalles", {}).items():
        TargetService.load_target(cuerpo, TargetService.target_full_path(target), weight=valor, name=target)
    HumanService.add_builtin_rig(cuerpo, "game_engine")
    HumanService.set_character_skin(_ruta(datos["piel"]), cuerpo, skin_type="GAMEENGINE")
    ojos = HumanService.add_mhclo_asset(_ruta("eyes/high-poly/high-poly.mhclo"), cuerpo, asset_type="Eyes", subdiv_levels=0)
    for relativa, tipo in ((datos["cejas"], "Eyebrows"), (datos["pestanas"], "Eyelashes"), (datos["pelo"], "Hair")):
        HumanService.add_mhclo_asset(_ruta(relativa), cuerpo, asset_type=tipo, subdiv_levels=0)
    for relativa in datos["ropa"]:
        HumanService.add_mhclo_asset(_ruta(relativa), cuerpo, asset_type="Clothes", subdiv_levels=0)
    if "manga" in datos:
        _acortar_mangas(cuerpo, datos["manga"])
    _meter_en_las_botas(cuerpo)
    _tapar_debajo_del_pantalon(cuerpo)
    if datos.get("barba"):
        _barba(cuerpo)
    elif "bronceado" in datos:
        _barba(cuerpo, fuerza=0.0, bronceado=datos["bronceado"])
    _poros(cuerpo, datos.get("pecas", 0.0))
    if datos.get("escote_abierto"):
        _escote_abierto(cuerpo)
    if datos.get("sin_dedos"):
        _sin_dedos(cuerpo)
    _accesorios(cuerpo, datos.get("accesorios", ()))
    _uv_detalle(cuerpo)
    for pieza, color in datos.get("tenir", {}).items():
        # La ropa queda opaca (el cargo de MakeHuman trae las rodillas rotas); el pelo no.
        _tenir(bpy.data.objects[cuerpo.name + "." + pieza], color, opaco=datos["pelo"].find(pieza) < 0)
    _barro_y_polvo(cuerpo)
    print(quien, sorted(o.name for o in bpy.data.objects))
    return cuerpo, ojos


def _tenir(objeto, color, opaco=True):
    """Tiñe la textura de color del objeto: conserva las luces, sombras y la trama
    (el brillo relativo de cada píxel) y cambia el tono por "color"."""
    material = objeto.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    original = nodo.image
    ancho, alto = original.size
    px = np.array(original.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    luz = px[..., :3] @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    # Brillo medio de la tela (sin el fondo transparente ni los bordes vacíos).
    hay = px[..., 3] > 0.5
    media = float(np.median(luz[hay])) if hay.any() else float(np.median(luz))
    relativo = np.clip(luz / max(media, 1e-3), 0.0, 1.6)[..., None]
    px[..., :3] = np.clip(np.array(color, dtype=np.float32) * relativo, 0.0, 1.0)
    if opaco:
        px[..., 3] = 1.0
        bsdf = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        for enlace in list(bsdf.inputs["Alpha"].links):
            material.node_tree.links.remove(enlace)
    os.makedirs(TENIDAS, exist_ok=True)
    nombre = objeto.name.split(".", 1)[1] + "_tenido.png"
    tenida = bpy.data.images.new(nombre, ancho, alto, alpha=True)
    tenida.pixels = px.ravel()
    tenida.filepath_raw = TENIDAS + nombre
    tenida.file_format = "PNG"
    tenida.save()
    nodo.image = tenida


def _meter_en_las_botas(cuerpo):
    """El pantalón va metido adentro de los borcegos: se borra la botamanga por
    debajo del borde de la bota."""
    botas = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name)
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    # El punto más alto es la lengüeta de atrás: el borde de adelante está más abajo.
    borde = max((botas.matrix_world @ v.co).z for v in botas.data.vertices) - 0.05
    # Centro de la caña de cada bota, a la altura del borde.
    cana = [botas.matrix_world @ v.co for v in botas.data.vertices]
    cana = [p for p in cana if p.z > borde - 0.03]
    centros = {lado: sum((p for p in cana if p.x * lado > 0), start=cana[0] * 0) / max(1, sum(1 for p in cana if p.x * lado > 0)) for lado in (1, -1)}
    bm = bmesh.new()
    bm.from_mesh(pantalon.data)
    mundo = pantalon.matrix_world
    inversa = mundo.inverted()
    # La botamanga se angosta hacia la caña (como si estuviera metida y apretada).
    for v in bm.verts:
        p = mundo @ v.co
        t = min(max((borde + 0.10 - p.z) / 0.14, 0.0), 1.0)
        if t > 0:
            c = centros[1 if p.x > 0 else -1]
            p.x = c.x + (p.x - c.x) * (1 - 0.4 * t)
            p.y = c.y + (p.y - c.y) * (1 - 0.4 * t)
            v.co = inversa @ p
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if (mundo @ f.calc_center_median()).z < borde - 0.04], context="FACES")
    bm.to_mesh(pantalon.data)
    bm.free()


SALIDA = "/Users/crove/dev/personal/isla-del-gorila/assets/modelos/personajes_realistas/"
SUBDIVIDIR = ("pants", "tank", "shirt", "boots", "gloves")
## Bolsillos y funda: cajas biseladas que con dos subdivisiones quedan como
## bolsas de tela o cuero (sin, el bisel de dos segmentos se veía escalonado).
REDONDEAR = ("bolsillos", "funda")


def exportar(quien):
    """Escribe <quien>.gltf (con sus texturas en texturas/) para Godot."""
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    for hueso in esqueleto.pose.bones:
        hueso.matrix_basis.identity()
    mallas = [o for o in bpy.data.objects if o.type == "MESH" and o.find_armature() == esqueleto]
    # El cuerpo y la ropa de MakeHuman son de pocos polígonos: una subdivisión
    # redondea las siluetas y los bordes (el pelo, las cejas y el equipo armado
    # a mano quedan como están: son planos con transparencia o cajas biseladas).
    for o in mallas:
        if o.name == esqueleto.name.replace(".rig", "") or any(k in o.name for k in SUBDIVIDIR):
            if not any(m.type == "SUBSURF" for m in o.modifiers):
                sub = o.modifiers.new("Subdividir", "SUBSURF")
                sub.levels = sub.render_levels = 1
        elif any(k in o.name for k in REDONDEAR) and not any(m.type == "SUBSURF" for m in o.modifiers):
            # Antes del Armature: se subdivide en reposo y después se deforma.
            sub = o.modifiers.new("Redondear", "SUBSURF")
            sub.levels = sub.render_levels = 2
            o.modifiers.move(len(o.modifiers) - 1, 0)
    bpy.ops.object.select_all(action="DESELECT")
    for o in mallas + [esqueleto]:
        o.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=SALIDA + quien + ".gltf", export_format="GLTF_SEPARATE", export_texture_dir="texturas",
        use_selection=True, export_apply=True, export_animations=False, export_skins=True,
    )



def _tapar_debajo_del_pantalon(cuerpo):
    """La ropa de MakeHuman es de pocos polígonos: al doblar las rodillas la piel
    atraviesa el pantalón y el borde de la musculosa asoma sobre la cintura.
    Se esconde la piel de las piernas debajo del pantalón (con una máscara, como
    hace MPFB con cada prenda) y se recorta la musculosa que queda adentro."""
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    alto = [(pantalon.matrix_world @ v.co).z for v in pantalon.data.vertices]
    arriba, abajo = max(alto), min(alto)
    piernas = {cuerpo.vertex_groups[h].index for h in ("pelvis", "thigh_l", "thigh_r", "calf_l", "calf_r") if h in cuerpo.vertex_groups}
    grupo = cuerpo.vertex_groups.new(name="Delete.pantalon")
    escondidos = []
    for v, p in zip(cuerpo.data.vertices, _posiciones(cuerpo)):
        z = p.z
        if abajo + 0.02 < z < arriba - 0.04 and sum(g.weight for g in v.groups if g.group in piernas) > 0.5:
            escondidos.append(v.index)
    grupo.add(escondidos, 1.0, "REPLACE")
    mascara = cuerpo.modifiers.new("Delete.pantalon", "MASK")
    mascara.vertex_group = grupo.name
    mascara.invert_vertex_group = True
    musculosa = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("tank" in o.name or "shirt" in o.name)), None)
    if musculosa:
        # Adelante el pantalón llega más abajo que atrás: en vez de cortar a una
        # altura, lo que queda por debajo del borde de atrás se mete hacia adentro.
        mundo = musculosa.matrix_world
        inversa = mundo.inverted()
        puntos = [mundo @ v.co for v in musculosa.data.vertices]
        centro = sum(puntos, start=puntos[0] * 0) / len(puntos)
        for v, p in zip(musculosa.data.vertices, puntos):
            t = min(max((arriba + 0.01 - p.z) / 0.06, 0.0), 1.0)
            if t > 0:
                p.x = centro.x + (p.x - centro.x) * (1 - 0.12 * t)
                p.y = centro.y + (p.y - centro.y) * (1 - 0.12 * t)
                v.co = inversa @ p
        # Lo que cuelga más abajo (la camisa de él) queda adentro del pantalón: se borra.
        bm = bmesh.new()
        bm.from_mesh(musculosa.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if (mundo @ f.calc_center_median()).z < arriba - 0.07], context="FACES")
        bm.to_mesh(musculosa.data)
        bm.free()


def _acortar_mangas(cuerpo, fraccion):
    """Manga corta: corta la manga perpendicular al brazo a "fraccion" del largo
    del hueso del brazo y destapa la piel que la camisa escondía (la saca de su
    grupo Delete.<camisa>)."""
    esqueleto = cuerpo.find_armature()
    def eje(nombre):
        hueso = esqueleto.data.bones[nombre]
        a = esqueleto.matrix_world @ hueso.head_local
        return a, esqueleto.matrix_world @ hueso.tail_local - a

    huesos = [eje("upperarm_l"), eje("upperarm_r")]
    antebrazos = [eje("lowerarm_l"), eje("lowerarm_r")]

    def a_lo_largo(p):
        # Fracción a lo largo del brazo del lado del punto; 0 si el punto no está
        # cerca del brazo (el eje del brazo en pose A también pasa cerca de la panza).
        a, d = antebrazos[0] if p.x > 0 else antebrazos[1]
        t = (p - a).dot(d) / d.length_squared
        if -0.05 < t < 1.1 and (p - (a + d * t)).length < 0.08:
            return 1.0 + t  # en el antebrazo
        a, d = huesos[0] if p.x > 0 else huesos[1]
        t = (p - a).dot(d) / d.length_squared
        distancia = (p - (a + d * t)).length
        return t if distancia < 0.09 and abs(p.x) > abs(a.x) else 0.0

    camisa = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "shirt" in o.name)
    bm = bmesh.new()
    bm.from_mesh(camisa.data)
    mundo = camisa.matrix_world
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if a_lo_largo(mundo @ f.calc_center_median()) > fraccion], context="FACES")
    bm.to_mesh(camisa.data)
    bm.free()
    grupo = cuerpo.vertex_groups.get("Delete." + camisa.name.split(".", 1)[1])
    if grupo:
        # Un poco adentro de la manga también, para que no quede un hueco en el borde.
        brazo = [i for i, p in enumerate(_posiciones(cuerpo)) if a_lo_largo(p) > fraccion - 0.12]
        grupo.remove(brazo)

def _barba(cuerpo, color=(0.03, 0.022, 0.016), fuerza=0.88, bronceado=(0.95, 0.83, 0.72)):
    """Barba de pocos días pintada sobre la textura de la piel: bigote, mentón,
    mandíbula y patillas finas junto a las orejas (sin los labios). De paso
    broncea la piel (la de MakeHuman es muy blanca para alguien en la selva);
    con fuerza 0, solo broncea."""
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}

    def en(v, nombre):
        return any(g.group == grupos[nombre] and g.weight > 0.5 for g in v.groups)

    vs = cuerpo.data.vertices
    posiciones = _posiciones(cuerpo)
    labios = [p for v, p in zip(vs, posiciones) if en(v, "lips")]
    orejas = [p for v, p in zip(vs, posiciones) if en(v, "ears")]
    z_labio_arriba = max(p.z for p in labios)
    z_labio_abajo = min(p.z for p in labios)
    y_orejas = sum(p.y for p in orejas) / len(orejas)
    z_orejas = sum(p.z for p in orejas) / len(orejas)

    def zona(v, p):
        if en(v, "lips") or en(v, "ears"):
            return False
        if p.y > y_orejas + 0.01:  # detrás de las orejas (adelante es -y)
            return False
        if p.z < z_labio_abajo - 0.05:  # cuello
            return False
        # Patilla: franja angosta delante de la oreja, hasta la mitad de la oreja.
        if abs(p.x) > 0.062 and p.y > y_orejas - 0.03:
            return p.z < z_orejas
        # Bigote, y en las mejillas sube en diagonal hacia la patilla (barba corta tupida).
        return p.z < z_labio_arriba + (0.014 if abs(p.x) < 0.03 else 0.008 + 0.35 * (abs(p.x) - 0.03))

    en_zona = [zona(v, p) for v, p in zip(vs, posiciones)]
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    ancho, alto = nodo.image.size
    mascara = np.zeros((alto, ancho), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    for cara in cuerpo.data.polygons:
        if not all(en_zona[i] for i in cara.vertices):
            continue
        puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
        for k in range(1, len(puntos) - 1):
            _rellenar_triangulo(mascara, puntos[0], puntos[k], puntos[k + 1])
    # Borde suave (la barba se desvanece) y pelitos sueltos.
    for _ in range(5):
        mascara = (mascara + np.roll(mascara, 3, 0) + np.roll(mascara, -3, 0) + np.roll(mascara, 3, 1) + np.roll(mascara, -3, 1)) / 5
    pelitos = np.random.default_rng(7).random((alto, ancho)).astype(np.float32)
    cantidad = (mascara * fuerza * (0.25 + 0.75 * pelitos))[..., None]
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    px[..., :3] *= np.array(bronceado, dtype=np.float32)
    px[..., :3] = px[..., :3] * (1 - cantidad) + np.array(color, dtype=np.float32) * cantidad
    nombre = cuerpo.name.lower() + ("_piel_barba.png" if fuerza else "_piel.png")
    imagen = bpy.data.images.new(nombre, ancho, alto, alpha=True)
    imagen.pixels = px.ravel()
    # Copia de trabajo fuera del juego: el exportador escribe la definitiva.
    imagen.filepath_raw = os.path.join(bpy.app.tempdir, nombre)
    imagen.file_format = "PNG"
    imagen.save()
    for n in material.node_tree.nodes:
        if n.type == "TEX_IMAGE" and n.image == nodo.image and n is not nodo:
            n.image = imagen
    nodo.image = imagen


def _poros(cuerpo, pecas=0.0):
    """Piel menos lisa: un normal map de poros finos y un leve moteado (con
    pecas si "pecas" > 0) sobre la textura de color, como en la referencia."""
    material = cuerpo.data.materials[0]
    arbol = material.node_tree
    nodo = next(n for n in arbol.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    imagen = nodo.image
    ancho, alto = imagen.size
    azar = np.random.default_rng(3)

    def suavizar(a, pasos, d=1):
        for _ in range(pasos):
            a = (a + np.roll(a, d, 0) + np.roll(a, -d, 0) + np.roll(a, d, 1) + np.roll(a, -d, 1)) / 5
        return a

    px = np.array(imagen.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    manchas = suavizar(azar.random((alto, ancho)).astype(np.float32), 6, 8)
    manchas = (manchas - manchas.mean()) / (manchas.std() + 1e-6)
    px[..., :3] *= (1.0 + 0.035 * manchas)[..., None]
    if pecas:
        puntos = suavizar((azar.random((alto, ancho)) < 0.0015).astype(np.float32), 2)
        px[..., :3] *= (1.0 - np.clip(puntos * 4.0, 0, 1) * pecas)[..., None]
    imagen.pixels = np.clip(px, 0, 1).ravel()
    imagen.save()
    # Poros: ruido fino como relieve, pasado a normal map (OpenGL).
    # (Con poros de 3 píxeles y más fuerza parecía piel de lagarto.)
    relieve = azar.random((alto, ancho)).astype(np.float32)
    dx = (np.roll(relieve, -1, 1) - np.roll(relieve, 1, 1)) * 0.22
    dy = (np.roll(relieve, -1, 0) - np.roll(relieve, 1, 0)) * 0.22
    n = np.dstack([-dx, -dy, np.ones_like(relieve)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    normal = np.ones((alto, ancho, 4), dtype=np.float32)
    normal[..., :3] = n * 0.5 + 0.5
    nombre = cuerpo.name.lower() + "_piel_normal.png"
    salida = bpy.data.images.new(nombre, ancho, alto)
    salida.pixels = normal.ravel()
    salida.filepath_raw = TENIDAS + nombre
    salida.file_format = "PNG"
    salida.save()
    salida.colorspace_settings.name = "Non-Color"
    bsdf = next(n for n in arbol.nodes if n.type == "BSDF_PRINCIPLED")
    textura = arbol.nodes.new("ShaderNodeTexImage")
    textura.image = salida
    mapa = arbol.nodes.new("ShaderNodeNormalMap")
    arbol.links.new(textura.outputs["Color"], mapa.inputs["Color"])
    arbol.links.new(mapa.outputs["Normal"], bsdf.inputs["Normal"])


def _rellenar_triangulo(mascara, a, b, c, valores=None):
    """Pinta el triángulo a-b-c (en píxeles) con 1, o interpolando los
    "valores" de sus vértices (se queda con el mayor donde ya había algo)."""
    alto, ancho = mascara.shape
    x0, x1 = int(max(min(a[0], b[0], c[0]), 0)), int(min(max(a[0], b[0], c[0]) + 1, ancho))
    y0, y1 = int(max(min(a[1], b[1], c[1]), 0)), int(min(max(a[1], b[1], c[1]) + 1, alto))
    if x1 <= x0 or y1 <= y0:
        return
    xs, ys = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
    d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(d) < 1e-9:
        return
    l1 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / d
    l2 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / d
    adentro = (l1 >= 0) & (l2 >= 0) & (l1 + l2 <= 1)
    if valores is None:
        mascara[y0:y1, x0:x1][adentro] = 1.0
        return
    va, vb, vc = valores
    v = l1 * va + l2 * vb + (1 - l1 - l2) * vc
    zona = mascara[y0:y1, x0:x1]
    zona[adentro] = np.maximum(zona[adentro], v[adentro])


def _ensuciar(cuerpo, clave, peso, color, fuerza):
    """Barro o polvo horneado en la textura de una prenda (ya teñida): "peso"
    da cuánto lleva cada punto (en metros, en reposo) y la máscara de manchas
    del pack de la isla lo rompe en salpicaduras."""
    objeto = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and clave in o.name)
    material = objeto.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    imagen = nodo.image
    ancho, alto = imagen.size
    mundo = objeto.matrix_world
    pesos = [peso(mundo @ v.co) for v in objeto.data.vertices]
    mascara = np.zeros((alto, ancho), dtype=np.float32)
    uv = objeto.data.uv_layers.active.data
    for cara in objeto.data.polygons:
        puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
        vals = [pesos[i] for i in cara.vertices]
        for k in range(1, len(puntos) - 1):
            _rellenar_triangulo(mascara, puntos[0], puntos[k], puntos[k + 1], (vals[0], vals[k], vals[k + 1]))
    for _ in range(3):
        mascara = (mascara + np.roll(mascara, 4, 0) + np.roll(mascara, -4, 0) + np.roll(mascara, 4, 1) + np.roll(mascara, -4, 1)) / 5
    manchas = bpy.data.images.load(PBR + "manchas_suciedad_mask.png", check_existing=True)
    if tuple(manchas.size) != (ancho // 2, alto // 2):
        manchas.scale(ancho // 2, alto // 2)
    patron = np.array(manchas.pixels[:], dtype=np.float32).reshape(alto // 2, ancho // 2, 4)[..., 0]
    patron = np.tile(patron, (2, 2))
    cantidad = np.clip(mascara * (0.3 + 0.7 * patron) * fuerza, 0.0, 1.0)[..., None]
    px = np.array(imagen.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    px[..., :3] = px[..., :3] * (1 - cantidad) + np.array(color, dtype=np.float32) * cantidad
    imagen.pixels = px.ravel()
    imagen.save()


def _barro_y_polvo(cuerpo):
    """Como en la referencia: rodillas y botamangas sucias, y botas embarradas."""
    esqueleto = cuerpo.find_armature()
    rodillas = [esqueleto.matrix_world @ esqueleto.data.bones[h].head_local for h in ("calf_l", "calf_r")]
    z_rodilla = rodillas[0].z

    def pantalon(p):
        rodilla = max(0.0, 1.0 - min((p - r).length for r in rodillas) / 0.13)
        abajo = min(max((z_rodilla - 0.22 - p.z) / 0.2, 0.0), 1.0) * 0.6
        return min(1.0, 0.15 + rodilla + abajo)

    def botas(p):
        return min(1.0, 0.25 + max((0.13 - p.z) / 0.1, 0.0))

    _ensuciar(cuerpo, "pants", pantalon, (0.15, 0.11, 0.08), 0.7)
    _ensuciar(cuerpo, "boots", botas, (0.33, 0.26, 0.18), 0.75)


PBR = "/Users/crove/dev/personal/isla-del-gorila/assets/texturas/Isla_del_Gorila_PBR_4K/"


def _material_pbr(nombre, tamano=1024, metal=False, tono=None):
    """Material con las texturas PBR del pack de la isla (color, rugosidad y el
    relieve pasado a normal map), achicadas a "tamano" para las piezas chicas.
    Las copias quedan en TENIDAS (las originales de 4K no van al juego)."""
    if nombre in bpy.data.materials:
        return bpy.data.materials[nombre]
    material = bpy.data.materials.new(nombre)
    material.use_nodes = True
    nodos = material.node_tree
    bsdf = next(n for n in nodos.nodes if n.type == "BSDF_PRINCIPLED")

    def imagen(mapa, color=True):
        destino = TENIDAS + nombre + "_" + mapa + ".png"
        if not os.path.exists(destino):
            original = bpy.data.images.load(PBR + nombre + "_" + mapa + ".png")
            original.scale(tamano, tamano)
            px = np.array(original.pixels[:], dtype=np.float32).reshape(tamano, tamano, 4)
            if mapa == "height":
                # Relieve -> normal map (OpenGL: verde hacia arriba).
                alto = px[..., 0]
                dx = (np.roll(alto, -1, 1) - np.roll(alto, 1, 1)) * 4.0
                dy = (np.roll(alto, -1, 0) - np.roll(alto, 1, 0)) * 4.0
                n = np.dstack([-dx, -dy, np.ones_like(alto)])
                n /= np.linalg.norm(n, axis=2, keepdims=True)
                px[..., :3] = n * 0.5 + 0.5
                px[..., 3] = 1.0
                destino = TENIDAS + nombre + "_normal.png"
            salida = bpy.data.images.new(os.path.basename(destino), tamano, tamano)
            salida.pixels = px.ravel()
            salida.filepath_raw = destino
            salida.file_format = "PNG"
            salida.save()
            bpy.data.images.remove(original)
            bpy.data.images.remove(salida)
        if mapa == "height":
            destino = TENIDAS + nombre + "_normal.png"
        img = bpy.data.images.load(destino, check_existing=True)
        if not color:
            img.colorspace_settings.name = "Non-Color"
        nodo = nodos.nodes.new("ShaderNodeTexImage")
        nodo.image = img
        return nodo

    color = imagen("diff").outputs["Color"]
    if tono:
        # glTF lo exporta como factor del color base (textura x tono).
        mezcla = nodos.nodes.new("ShaderNodeMix")
        mezcla.data_type = "RGBA"
        mezcla.blend_type = "MULTIPLY"
        mezcla.inputs["Factor"].default_value = 1.0
        nodos.links.new(color, mezcla.inputs["A"])
        mezcla.inputs["B"].default_value = (*tono, 1.0)
        color = mezcla.outputs["Result"]
    nodos.links.new(color, bsdf.inputs["Base Color"])
    nodos.links.new(imagen("rough", False).outputs["Color"], bsdf.inputs["Roughness"])
    normal = nodos.nodes.new("ShaderNodeNormalMap")
    nodos.links.new(imagen("height", False).outputs["Color"], normal.inputs["Color"])
    nodos.links.new(normal.outputs["Normal"], bsdf.inputs["Normal"])
    if metal:
        nodos.links.new(imagen("metal", False).outputs["Color"], bsdf.inputs["Metallic"])
    return material


# --- Accesorios (como en la referencia) ---------------------------------------


def _pieza(cuerpo, nombre, bm, hueso, material, baldosa):
    """Objeto nuevo con la malla bm, pegado a un hueso del esqueleto y con UV
    a escala real (la textura se repite cada "baldosa" metros)."""
    esqueleto = cuerpo.find_armature()
    malla = bpy.data.meshes.new(nombre)
    uv = bm.loops.layers.uv.verify()
    for cara in bm.faces:
        n = cara.normal
        eje = max(range(3), key=lambda i: abs(n[i]))
        a, b = [i for i in range(3) if i != eje]
        for bucle in cara.loops:
            co = bucle.vert.co
            bucle[uv].uv = (co[a] / baldosa, co[b] / baldosa)
    bm.to_mesh(malla)
    bm.free()
    objeto = bpy.data.objects.new(cuerpo.name + "." + nombre, malla)
    bpy.context.scene.collection.objects.link(objeto)
    malla.materials.append(material)
    for cara in malla.polygons:
        cara.use_smooth = True
    grupo = objeto.vertex_groups.new(name=hueso)
    grupo.add(range(len(malla.vertices)), 1.0, "REPLACE")
    objeto.parent = esqueleto
    objeto.modifiers.new("Armature", "ARMATURE").object = esqueleto
    return objeto


def _caja(bm, centro, ancho, alto, fondo, angulo=0.0, bisel=0.008):
    """Caja (bolsillo, funda) de ancho x alto x fondo, girada "angulo" sobre la vertical."""
    caja = bmesh.ops.create_cube(bm, size=1.0)["verts"]
    giro = Matrix.Rotation(angulo, 4, "Z")
    for v in caja:
        v.co = giro @ Vector((v.co.x * ancho, v.co.y * fondo, v.co.z * alto)) + centro
    bmesh.ops.bevel(bm, geom=list({e for v in caja for e in v.link_edges}), offset=bisel, segments=2, affect="EDGES")


def _anillo(bm, centro, rx, ry, alto, grosor, eje=None, segmentos=24):
    """Banda cerrada (cinturón, correa, malla del reloj) alrededor de "eje"."""
    eje = (eje or Vector((0, 0, 1))).normalized()
    u = eje.orthogonal().normalized()
    w = eje.cross(u)
    anillos = []
    for r_extra, h in ((grosor, -alto / 2), (grosor, alto / 2), (0, alto / 2), (0, -alto / 2)):
        anillo = []
        for k in range(segmentos):
            t = 2 * np.pi * k / segmentos
            p = centro + u * (np.cos(t) * (rx + r_extra)) + w * (np.sin(t) * (ry + r_extra)) + eje * h
            anillo.append(bm.verts.new(p))
        anillos.append(anillo)
    for i in range(4):
        a, b = anillos[i], anillos[(i + 1) % 4]
        for k in range(segmentos):
            bm.faces.new((a[k], a[(k + 1) % segmentos], b[(k + 1) % segmentos], b[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])


def _contorno(puntos, centro, z_bajo, z_alto, segmentos):
    """Radio de la malla en cada ángulo (alrededor de "centro") entre dos
    alturas: el mayor de los puntos de esa porción. z_bajo/z_alto pueden ser
    números o funciones del ángulo."""
    radios = [0.0] * segmentos
    for p in puntos:
        d = Vector((p.x - centro.x, p.y - centro.y))
        t = np.arctan2(d.y, d.x) % (2 * np.pi)
        k = int(t / (2 * np.pi) * segmentos) % segmentos
        bajo = z_bajo(t) if callable(z_bajo) else z_bajo
        alto = z_alto(t) if callable(z_alto) else z_alto
        if bajo <= p.z <= alto:
            radios[k] = max(radios[k], d.length)
    # Ángulos sin puntos: el promedio de los vecinos.
    for k in range(segmentos):
        if radios[k] == 0:
            vecinos = [radios[(k + j) % segmentos] for j in (-2, -1, 1, 2) if radios[(k + j) % segmentos] > 0]
            radios[k] = sum(vecinos) / len(vecinos) if vecinos else 0.1
    return radios


def _suavizar(valores, ancho):
    """Promedio móvil circular (los valores dan la vuelta)."""
    n = len(valores)
    return [sum(valores[(k + j) % n] for j in range(-ancho, ancho + 1)) / (2 * ancho + 1) for k in range(n)]


def _banda(bm, centro, radios, z_bajo, z_alto, extra, grosor):
    """Banda cerrada que sigue un contorno (radios por ángulo) entre dos alturas
    (números o funciones del ángulo), separada "extra" de la superficie."""
    n = len(radios)
    capas = []
    for r_extra, cual in ((extra + grosor, 0), (extra + grosor, 1), (extra, 1), (extra, 0)):
        capa = []
        for k in range(n):
            t = 2 * np.pi * (k + 0.5) / n
            z = (z_bajo, z_alto)[cual]
            z = z(t) if callable(z) else z
            r = radios[k] + r_extra
            capa.append(bm.verts.new((centro.x + np.cos(t) * r, centro.y + np.sin(t) * r, z)))
        capas.append(capa)
    for i in range(4):
        a, b = capas[i], capas[(i + 1) % 4]
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])


def _corte(puntos, z, banda=0.012, lado=0):
    """Centro y radios (x, y) de un corte horizontal de una malla a la altura z."""
    sel = [p for p in puntos if abs(p.z - z) < banda and (lado == 0 or p.x * lado > 0.02)]
    xs = [p.x for p in sel]
    ys = [p.y for p in sel]
    return Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, z)), (max(xs) - min(xs)) / 2, (max(ys) - min(ys)) / 2


def _accesorios(cuerpo, cuales):
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    pp = [pantalon.matrix_world @ v.co for v in pantalon.data.vertices]
    arriba = max(p.z for p in pp)
    cuero = _material_pbr("cuero_cinturon")
    metal = _material_pbr("metal_gastado", metal=True)
    if "cinturon" in cuales:
        # El borde del pantalón no es horizontal (adelante está más abajo): el
        # cinturón sigue la altura del borde en cada ángulo.
        n = 48
        cintura = [p for p in pp if p.z > arriba - 0.12]
        centro = sum(cintura, start=Vector()) / len(cintura)
        por_angulo = [[] for _ in range(n)]
        for p in cintura:
            por_angulo[int((np.arctan2(p.y - centro.y, p.x - centro.x) % (2 * np.pi)) / (2 * np.pi) * n) % n].append(p.z)
        # Un poco por debajo del punto más alto (presillas, puntas) y suavizado.
        crudos = [float(np.percentile(zs, 85)) if zs else arriba - 0.03 for zs in por_angulo]
        bordes = _suavizar(crudos, 4)

        def borde(t):
            return bordes[int(t / (2 * np.pi) * n) % n] - 0.008

        def debajo(t):
            return borde(t) - 0.045

        radios = _suavizar(_contorno(cintura, centro, debajo, borde, n), 2)
        bm = bmesh.new()
        _banda(bm, centro, radios, debajo, borde, 0.003, 0.006)
        _pieza(cuerpo, "cinturon", bm, "pelvis", cuero, 0.2)

        def en_la_cintura(grados, afuera):
            t = np.radians(grados) % (2 * np.pi)
            r = radios[int(t / (2 * np.pi) * n) % n] + afuera
            return Vector((centro.x + np.cos(t) * r, centro.y + np.sin(t) * r, borde(t) - 0.022)), t

        # Hebilla adelante (-y) y bolsillos a los costados y atrás.
        sitio, t = en_la_cintura(270, 0.012)
        bm = bmesh.new()
        _caja(bm, sitio, 0.05, 0.042, 0.008, angulo=t + np.pi / 2, bisel=0.003)
        _pieza(cuerpo, "hebilla", bm, "pelvis", metal, 0.1)
        bm = bmesh.new()
        for grados in (215, 325, 160, 20):
            sitio, t = en_la_cintura(grados, 0.03)
            _caja(bm, sitio - Vector((0, 0, 0.03)), 0.08, 0.095, 0.04, angulo=t + np.pi / 2)
        # Cartucheras de cuero oscuro, como en la referencia.
        _pieza(cuerpo, "bolsillos", bm, "pelvis", _material_pbr("cuero_botas"), 0.3)
    if "funda" in cuales:
        # Muslo derecho del personaje (mira hacia -y: su derecha es -x).
        pierna = [p for p in pp if p.x < -0.015]
        entrepierna = min(p.z for p in pp if abs(p.x) < 0.02 and p.z > arriba - 0.45)
        bm = bmesh.new()
        for dz in (-0.03, -0.19):
            z = entrepierna + dz
            tramo = [p for p in pierna if abs(p.z - z) < 0.03]
            centro = sum(tramo, start=Vector()) / len(tramo)
            radios = _contorno(tramo, centro, z - 0.015, z + 0.015, 32)
            _banda(bm, centro, radios, z - 0.015, z + 0.015, 0.003, 0.005)
        _pieza(cuerpo, "correas_muslo", bm, "thigh_r", cuero, 0.2)
        z = entrepierna - 0.11
        tramo = [p for p in pierna if abs(p.z - z) < 0.03]
        centro = sum(tramo, start=Vector()) / len(tramo)
        radios = _contorno(tramo, centro, z - 0.02, z + 0.02, 32)
        afuera = centro + Vector((-radios[16] - 0.022, 0.0, 0.0))  # ángulo 180°: hacia -x
        bm = bmesh.new()
        _caja(bm, afuera, 0.035, 0.19, 0.075)
        _caja(bm, afuera + Vector((0.0, 0.02, 0.115)), 0.028, 0.075, 0.032, bisel=0.006)  # culata
        _pieza(cuerpo, "funda", bm, "thigh_r", cuero, 0.2)
    esqueleto = cuerpo.find_armature()
    piel = _posiciones(cuerpo)
    if "reloj" in cuales:
        hueso = esqueleto.data.bones["lowerarm_l"]
        a = esqueleto.matrix_world @ hueso.head_local
        b = esqueleto.matrix_world @ hueso.tail_local
        eje = (b - a).normalized()
        sitio = b - eje * 0.04
        cerca = [p for p in piel if abs((p - sitio).dot(eje)) < 0.012 and (p - sitio).length < 0.07]
        radio = float(np.median([((p - sitio) - eje * (p - sitio).dot(eje)).length for p in cerca])) if cerca else 0.03
        bm = bmesh.new()
        _anillo(bm, sitio, radio + 0.002, radio + 0.002, 0.02, 0.004, eje=eje, segmentos=20)
        _pieza(cuerpo, "reloj_malla", bm, "lowerarm_l", _material_pbr("cuero_reloj"), 0.1)
        # Esfera del reloj: arriba de la muñeca (en pose A, hacia afuera y arriba).
        arriba_muneca = (Vector((0, 0, 1)) - eje * eje.z).normalized()
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=16, radius1=0.017, radius2=0.017, depth=0.008,
                              matrix=Matrix.Translation(sitio + arriba_muneca * (radio + 0.008)) @ arriba_muneca.to_track_quat("Z", "Y").to_matrix().to_4x4())
        _pieza(cuerpo, "reloj", bm, "lowerarm_l", metal, 0.05)
    if "correas_mochila" in cuales:
        # Ella: más hacia los costados y más cortas (si no, bajan desde el busto y quedan en el aire).
        es_ella = any("tank" in o.name for o in bpy.data.objects if o.name.startswith(cuerpo.name + "."))
        _correas_mochila(cuerpo, *((0.125, 0.17) if es_ella else (0.105, 0.27)))
    if "collar" in cuales:
        cuello = esqueleto.data.bones["neck_01"]
        base = esqueleto.matrix_world @ cuello.head_local
        centro, rx, ry = _corte(piel, base.z - 0.01, banda=0.01)
        bm = bmesh.new()
        # Cadena fina, más baja adelante (cae sobre el pecho).
        inclinada = Vector((0, -0.5, 1)).normalized()  # el plano baja hacia adelante (-y)
        _anillo(bm, centro + Vector((0, -0.004, -0.035)), rx + 0.004, ry + 0.006, 0.003, 0.002, eje=inclinada, segmentos=32)
        frente = min((v.co for v in bm.verts), key=lambda c: c.y + abs(c.x) * 3)  # adelante y al centro
        dije = bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=0.009, radius2=0.009, depth=0.003,
                                     matrix=Matrix.Translation(frente + Vector((0, -0.004, -0.012))) @ Matrix.Rotation(np.pi / 2, 4, "X"))
        _pieza(cuerpo, "collar", bm, "spine_03", metal, 0.05)


def _sin_dedos(cuerpo):
    """Guantes sin dedos: se borra la parte del guante de las dos últimas
    falanges y se destapan esos dedos (se sacan del grupo Delete.<guante>)."""
    guante = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "gloves" in o.name)
    puntas = [f"{d}_0{i}_{s}" for d in ("index", "middle", "ring", "pinky") for i in (2, 3) for s in "lr"] + ["thumb_03_l", "thumb_03_r"]

    def en_punta(objeto, v):
        indices = {objeto.vertex_groups[h].index for h in puntas if h in objeto.vertex_groups}
        return sum(g.weight for g in v.groups if g.group in indices) > 0.5

    bm = bmesh.new()
    bm.from_mesh(guante.data)
    capa = bm.verts.layers.deform.active
    indices = {guante.vertex_groups[h].index for h in puntas if h in guante.vertex_groups}
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(sum(w for g, w in v[capa].items() if g in indices) > 0.5 for v in f.verts)], context="FACES")
    bm.to_mesh(guante.data)
    bm.free()
    grupo = cuerpo.vertex_groups.get("Delete." + guante.name.split(".", 1)[1])
    if grupo:
        grupo.remove([v.index for v in cuerpo.data.vertices if en_punta(cuerpo, v)])


def _escote_abierto(cuerpo, profundidad=0.13, ancho=0.6):
    """Camisa con los botones de arriba abiertos: un escote en V adelante (y la
    piel que la camisa escondía ahí queda a la vista)."""
    esqueleto = cuerpo.find_armature()
    base = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
    camisa = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "shirt" in o.name)

    def en_la_v(p):
        return p.y < -0.02 and p.z > base - profundidad and abs(p.x) < (p.z - (base - profundidad)) * ancho

    bm = bmesh.new()
    bm.from_mesh(camisa.data)
    mundo = camisa.matrix_world
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if en_la_v(mundo @ f.calc_center_median())], context="FACES")
    bm.to_mesh(camisa.data)
    bm.free()
    grupo = cuerpo.vertex_groups.get("Delete." + camisa.name.split(".", 1)[1])
    if grupo:
        grupo.remove([i for i, p in enumerate(_posiciones(cuerpo)) if en_la_v(p + Vector((0, 0, 0.015)))])


def _correas_mochila(cuerpo, separacion=0.105, largo=0.27):
    """Las correas de la mochila por delante: bajan desde arriba del hombro por
    el pecho, apoyadas sobre la remera (o la piel)."""
    torso = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("shirt" in o.name or "tank" in o.name))
    esqueleto = cuerpo.find_armature()
    cuello = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
    puntos = [torso.matrix_world @ v.co for v in torso.data.vertices] + [p for p in _posiciones(cuerpo) if p.z < cuello]
    bm = bmesh.new()
    for lado in (1, -1):
        x0 = separacion * lado
        franja = [p for p in puntos if abs(p.x - x0) < 0.012]
        arriba = max(p.z for p in franja)
        camino = []
        # Por delante, de arriba hacia abajo: lo más adelante (-y) de cada altura.
        for z in np.arange(arriba - 0.03, arriba - 0.03 - largo, -0.02):
            capa = [p for p in franja if abs(p.z - z) < 0.012]
            if capa:
                camino.append(Vector((x0, min(p.y for p in capa) - 0.006, z)))
        camino.reverse()
        # Una curva suave por esos puntos (la cinta va tirante: no sigue cada bulto
        # de la camisa ni salta entre la tela y la piel de la sisa).
        zs = np.array([p.z for p in camino])
        curva = np.polyfit(zs, [p.y for p in camino], 2)
        for p in camino:
            p.y = float(np.polyval(curva, p.z)) - 0.004
        # Por arriba del hombro, de adelante hacia atrás: lo más alto de cada punto.
        y0 = camino[-1].y
        hombro = []
        for y in np.arange(y0 + 0.02, y0 + 0.16, 0.02):
            capa = [p for p in franja if abs(p.y - y) < 0.012]
            if capa:
                hombro.append(Vector((x0, y, max(p.z for p in capa) + 0.006)))
        if len(hombro) > 2:
            curva = np.polyfit([p.y for p in hombro], [p.z for p in hombro], 2)
            for p in hombro:
                p.z = float(np.polyval(curva, p.y))
        camino += hombro
        bordes = []
        for p in camino:
            bordes.append((bm.verts.new(p + Vector((-0.02, 0, 0))), bm.verts.new(p + Vector((0.02, 0, 0)))))
        for (a, b), (c, d) in zip(bordes, bordes[1:]):
            bm.faces.new((a, b, d, c))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.004)
    if PERSONAJES[cuerpo.name.lower()].get("correas_cuero"):
        material = _material_pbr("cuero_cinturon")
    else:
        material = _material_pbr("cinta_nylon", tono=(0.55, 0.5, 0.42))
    _pieza(cuerpo, "correas_mochila", bm, "spine_03", material, 0.2)


## Relieve de las texturas del pack de la isla sobre cada prenda (lo usa
## modelo_humano.gd como "detalle" con la segunda UV): pieza -> (textura, metros
## que cubre una baldosa).
DETALLE = {
    "tank": ("musculosa_bordo", 0.2),
    "shirt": ("camisa_oliva", 0.25),
    "pants": ("cargo_sarga", 0.3),
    "boots": ("cuero_botas", 0.3),
    "gloves": ("cuero_guantes", 0.1),
}


def _uv_detalle(cuerpo):
    """Segunda UV ("detalle") a escala real en cada prenda, proyectada desde
    los seis lados (como las piezas nuevas), y el normal map de su textura."""
    for objeto in [o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and o.type == "MESH"]:
        clave = next((k for k in DETALLE if k in objeto.name), None)
        if clave is None:
            continue
        textura, baldosa = DETALLE[clave]
        _material_pbr(textura)  # deja <textura>_normal.png en TENIDAS
        malla = objeto.data
        capa = malla.uv_layers.new(name="detalle")
        mundo = objeto.matrix_world
        for cara in malla.polygons:
            n = mundo.to_3x3() @ cara.normal
            eje = max(range(3), key=lambda i: abs(n[i]))
            a, b = [i for i in range(3) if i != eje]
            for indice in cara.loop_indices:
                co = mundo @ malla.vertices[malla.loops[indice].vertex_index].co
                capa.data[indice].uv = (co[a] / baldosa, co[b] / baldosa)
