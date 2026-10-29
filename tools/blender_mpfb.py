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
from mathutils.bvhtree import BVHTree
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
from bl_ext.user_default.mpfb.services.targetservice import TargetService

DATOS = LocationService.get_user_data()
## Texturas teñidas (las originales de MakeHuman quedan como están).
## Raíz del proyecto (se puede cambiar con la variable de entorno ISLA_RAIZ).
RAIZ = os.environ.get("ISLA_RAIZ", "/Users/crove/dev/personal/isla-del-gorila") + "/"
TENIDAS = RAIZ + "assets/modelos/personajes_realistas/texturas/"

PERSONAJES = {
    "valentina": {
        # 0 = mujer; edad 0.5 son 25 años. Anatomía fija (la misma con cualquier
        # ropa o animación): 1,73 m, atlética con musculatura moderada-alta y
        # reloj de arena natural. Las medidas de "medidas" (cm, sin ropa, en
        # reposo) se comprueban con medidas("valentina") de blender_control.py.
        "macro": {
            "gender": 0.0, "age": 0.5, "muscle": 0.68, "weight": 0.52, "proportions": 0.45,
            "height": 0.62, "cupsize": 0.76, "firmness": 0.52,
            "race": {"caucasian": 0.75, "asian": 0.1, "african": 0.15},
        },
        # Busto–cintura–cadera ~101–73–104. La hoja de diseño pedía 41 de hombros
        # y 100/81 de busto y bajo busto; ver abajo por qué quedaron 39 y 101/79.
        "medidas": {
            "altura": 173, "hombros_biacromial": 39, "busto": 101, "bajo_busto": 79, "cintura": 73,
            "cadera": 104, "brazo": 30, "muslo": 59, "pantorrilla": 37, "entrepierna": 80,
        },
        # Como en la referencia: atlética, deltoides redondeados y tríceps
        # visibles, cintura/cadera ~0.70, glúteos y muslos fuertes, labios
        # carnosos y pómulos.
        "detalles": {
            # Los measure-* son los que llevan el cuerpo a "medidas" (ajustados por
            # mínimos cuadrados sobre las medidas reales de la malla). Hombros
            # y busto quedan adrede en el borde del rango de diseño: 41 cm de
            # biacromial se veía masculino (39 está en el rango 39–43), y con el
            # bajo busto en 81 el busto se veía chato (79 está en el rango 78–84).
            "measure-bust-circ-incr": 0.034, "measure-underbust-circ-incr": 0.298,
            "measure-waist-circ-incr": 0.143, "measure-hips-circ-incr": 0.062,
            "measure-shoulder-dist-incr": 0.388, "measure-upperarm-circ-decr": 0.112,
            "measure-thigh-circ-decr": 0.076, "measure-calf-circ-decr": 0.166,
            # Piernas sin alargar: entrepierna 80 cm para 1,73 m.
            "measure-upperleg-height-decr": 0.39,
            "buttocks-volume-incr": 0.5,
            "l-upperleg-muscle-incr": 0.3, "r-upperleg-muscle-incr": 0.3,
            "l-lowerleg-muscle-incr": 0.3, "r-lowerleg-muscle-incr": 0.3,
            "l-upperarm-muscle-incr": 0.6, "r-upperarm-muscle-incr": 0.6,
            "l-upperarm-shoulder-muscle-incr": 0.4, "r-upperarm-shoulder-muscle-incr": 0.4,
            "l-lowerarm-muscle-incr": 0.3, "r-lowerarm-muscle-incr": 0.3, "torso-muscle-dorsi-incr": 0.25,
            # La cara del recuadro ROSTRO: ovalada, pómulos altos y mejillas
            # llenas, mentón chico y redondeado, ojos almendrados bien abiertos,
            # cejas bajas, nariz recta y fina, y labios carnosos con el arco marcado.
            # (Más larga y angosta parecía masculina.)
            "head-oval": 0.45, "head-scale-horiz-decr": 0.05,
            "eyebrows-trans-down": 0.3, "eyebrows-trans-forward": 0.3,
            "l-eye-eyefold-down": 0.1, "r-eye-eyefold-down": 0.1, "l-eye-scale-incr": 0.3, "r-eye-scale-incr": 0.3,
            "nose-point-width-decr": 0.4, "nose-trans-forward": 0.2, "nose-width1-decr": 0.15,
            "nose-hump-decr": 0.2,
            "l-cheek-bones-incr": 0.6, "r-cheek-bones-incr": 0.6, "l-cheek-volume-incr": 0.25, "r-cheek-volume-incr": 0.25,
            "mouth-upperlip-volume-incr": 0.7, "mouth-lowerlip-volume-incr": 0.8, "mouth-cupidsbow-incr": 0.5,
            "mouth-scale-horiz-incr": 0.3,
            "chin-prominent-incr": 0.1, "chin-width-decr": 0.15, "chin-height-incr": 0.1,
        },
        # Piel tostada, medida contra el recuadro ROSTRO en Godot: más oscura que la
        # de MakeHuman y menos naranja (el naranja venía del color, no del SSS).
        "bronceado": (0.6, 0.58, 0.61),
        # Labios rosado oscuro: con el rosado de siempre, sobre la piel más
        # tostada parecían pintados de un labial claro.
        # (Medido en Godot contra el recuadro ROSTRO: con (0.68, 0.52, 0.52)
        # quedaban más saturados, anaranjados.)
        "labios": (0.62, 0.52, 0.52),
        # Pecas en nariz y mejillas, como en el recuadro ROSTRO.
        "pecas": 0.4,
        # Sin arrugas (es joven), pero con las cuencas de los ojos algo más
        # oscuras y sin la sombra de ojos anaranjada de la piel de MakeHuman.
        "arrugas": {"surcos": 0.0, "cuencas": 0.6, "parpados": 0.8},
        # Cejas castaño oscuro llenas, como en el recuadro ROSTRO.
        # (Con opacidad 0.75 se veían pesadas, con el ceño fruncido.)
        "ceja_pintada": {"color": (0.13, 0.088, 0.064), "grosor": (0.0042, 0.0016), "opacidad": 0.55, "arco": 0.0025},
        # Como en la referencia: mechones sueltos junto a la cara, una cola más
        # llena y ondulada, y arriba peinado hacia atrás con algo de volumen y
        # la raya apenas a su izquierda, con tarjetas sobre ponytail01 (castaño
        # oscuro: el cobrizo de antes era mucho más rojo que el del recuadro ROSTRO).
        "pelo_tarjetas": [
            {
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 30, "largo": (0.1, 0.19),
                "ancho": 0.016, "volumen": 0.15, "ondas": 2.0, "peinado": "_peinado_mechones",
                "filtro": "_raices_sienes", "nombre": "mechones", "semilla": 2, "pegado": 0.0,
                # Mechones medianos y ondulados: con los más finos, el alpha
                # hash los dejaba como puntitos sueltos.
                "amplitud": 0.018, "mechones": (1, 3, 5),
            },
            {
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 90, "largo": (0.2, 0.32),
                "ancho": 0.026, "volumen": 0.3, "ondas": 2.0, "peinado": "_peinado_cola",
                "filtro": "_raices_cola", "nombre": "cola", "semilla": 3, "pegado": 0.05,
            },
            {
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 240, "largo": (0.07, 0.12),
                "ancho": 0.02, "volumen": 0.08, "ondas": 1.0, "peinado": "_peinado_recogido",
                "filtro": "_raices_costados", "nombre": "costados", "semilla": 6, "pegado": 0.12,
            },
            {
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 160, "largo": (0.1, 0.16),
                "ancho": 0.02, "volumen": 0.1, "ondas": 1.5, "peinado": "_peinado_copete",
                "filtro": "_raices_copete", "nombre": "copete", "semilla": 4, "pegado": 0.12,
            },
        ],
        "piel": "skins/toigo_light_skin_female_bronze/toigo_light_skin_female_bronze.mhmat",
        "ojos": "eyes/materials/brown.mhmat",
        "cejas": "eyebrows/eyebrow002/eyebrow002.mhclo",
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
            "cortu_cargo_pants": (0.19, 0.155, 0.11),
            "mindfront_shoes_biker_boots_female": (0.13, 0.085, 0.055),
            "toigo_gloves_short": (0.22, 0.14, 0.10),
            "ponytail01": (0.16, 0.1, 0.065),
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
            # La cara del recuadro ROSTRO: larga y rectangular, cejas bajas y
            # adelantadas (ceño), ojos entrecerrados y hundidos, nariz larga y
            # recta con algo de caballete, pómulos altos, mejillas chupadas y
            # labios finos.
            "head-rectangular": 0.5, "head-oval": 0.3, "head-scale-vert-incr": 0.2, "head-scale-horiz-decr": 0.15,
            "forehead-nubian-incr": 0.3,
            "eyebrows-trans-forward": 0.6, "eyebrows-trans-down": 0.45, "eyebrows-angle-down": 0.3,
            "l-eye-height2-decr": 0.75, "r-eye-height2-decr": 0.75, "l-eye-push1-in": 0.5, "r-eye-push1-in": 0.5,
            "l-eye-bag-incr": 0.3, "r-eye-bag-incr": 0.3, "l-eye-eyefold-down": 0.8, "r-eye-eyefold-down": 0.8,
            "l-eye-height1-decr": 0.4, "r-eye-height1-decr": 0.4, "l-eye-height3-decr": 0.4, "r-eye-height3-decr": 0.4,
            "nose-scale-vert-incr": 0.45, "nose-scale-depth-incr": 0.5, "nose-hump-incr": 0.2,
            "nose-point-width-decr": 0.25, "nose-trans-forward": 0.2, "nose-width1-decr": 0.15,
            "l-cheek-bones-incr": 0.6, "r-cheek-bones-incr": 0.6, "l-cheek-volume-decr": 0.7, "r-cheek-volume-decr": 0.7,
            "l-cheek-inner-decr": 0.4, "r-cheek-inner-decr": 0.4,
            "mouth-upperlip-volume-decr": 0.4, "mouth-lowerlip-volume-decr": 0.45, "mouth-scale-horiz-incr": 0.15,
            "chin-height-incr": 0.3, "chin-jaw-drop-incr": 0.2,
        },
        # Piel tostada, medida contra el recuadro ROSTRO en Godot (saturación ~0.44:
        # la anterior quedaba naranja; el naranja venía del color, no del SSS).
        "bronceado": (0.81, 0.7, 0.65),
        # Surcos más suaves: con 1.0 la frente parecía rayada.
        "arrugas": {"surcos": 0.6},
        # Apagados, casi tapados por el bigote (los de antes se veían anaranjados).
        "labios": (0.64, 0.53, 0.52),
        "piel": "skins/young_caucasian_male/young_caucasian_male.mhmat",
        "ojos": "eyes/materials/brown.mhmat",
        "cejas": "eyebrows/eyebrow009/eyebrow009.mhclo",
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
        # Bigote y mentón tupidos y oscuros, la parte alta de la mejilla rala,
        # como en el recuadro ROSTRO.
        "barba": {"color": (0.075, 0.056, 0.045), "mejilla_rala": 0.45, "bajar_linea": 0.008},
        "escote_abierto": True,
        "accesorios": ("cinturon", "funda", "reloj", "collar", "correas_mochila"),
        # En la referencia las correas de la mochila de Nicolás son de cuero.
        "correas_cuero": True,
        # Pelo ondulado medio largo hecho con tarjetas sobre short02 (tapa media
        # oreja y llega al cuello de la camisa), con unos mechones que caen
        # sobre la frente hacia su derecha, como en el recuadro ROSTRO.
        "pelo_tarjetas": [
            {
                "clave_base": "short02", "color": (0.2, 0.15, 0.115), "cantidad": 650, "largo": (0.12, 0.21),
                "ancho": 0.021, "volumen": 0.36, "ondas": 2.0, "peinado": "_peinado_nicolas", "pegado": 0.08,
                "amplitud": 0.018,
            },
            {
                "clave_base": "short02", "color": (0.2, 0.15, 0.115), "cantidad": 14, "largo": (0.06, 0.1),
                "ancho": 0.018, "volumen": 0.25, "ondas": 1.5, "peinado": "_peinado_flequillo",
                "filtro": "_raices_flequillo", "nombre": "flequillo", "semilla": 5, "pegado": 0.025,
                "amplitud": 0.01, "mechones": (5, 7),
            },
        ],
        "tenir": {
            "elvs_male_shirt_untucked_bd1": (0.35, 0.34, 0.27),
            "cortu_cargo_pants": (0.19, 0.155, 0.11),
            "mindfront_shoes_biker_boots_male": (0.13, 0.085, 0.055),
            "short02": (0.2, 0.15, 0.115),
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


## Lo que crea el generador y los scripts de control (para no tocar nada ajeno).
PREFIJOS_PROPIOS = tuple(q.capitalize() for q in PERSONAJES) + ("Animaciones", "Mannequin", "Control.")


def _limpiar():
    """Borra solo los objetos del generador (y los datos que quedan sin uso);
    antes vaciaba todo el archivo, incluso lo que no era nuestro."""
    for objeto in list(bpy.data.objects):
        if objeto.name.startswith(PREFIJOS_PROPIOS) or objeto.name.startswith("Control"):
            bpy.data.objects.remove(objeto)
    bpy.data.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)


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
    _ajustar_canas(cuerpo)
    _meter_en_las_botas(cuerpo)
    _cordones(cuerpo)
    _tapar_debajo_del_pantalon(cuerpo)
    _tapar_debajo_del_torso(cuerpo)
    if datos.get("barba"):
        _barba(cuerpo, bronceado=datos.get("bronceado", (0.95, 0.83, 0.72)), color_labios=datos.get("labios", (0.9, 0.74, 0.72)),
               **(datos["barba"] if isinstance(datos["barba"], dict) else {}))
    elif "bronceado" in datos:
        _barba(cuerpo, fuerza=0.0, bronceado=datos["bronceado"], color_labios=datos.get("labios", (0.9, 0.74, 0.72)))
    if "arrugas" in datos:
        _arrugas(cuerpo, **datos["arrugas"])
    if "ceja_pintada" in datos:
        _ceja_pintada(cuerpo, **datos["ceja_pintada"])
    _poros(cuerpo, datos.get("pecas", 0.0))
    _rugosidad_piel(cuerpo)
    if datos.get("escote_abierto"):
        _escote_abierto(cuerpo)
    if datos.get("sin_dedos"):
        _sin_dedos(cuerpo)
    _mochila(cuerpo)  # antes: las correas se anclan a la bolsa
    _accesorios(cuerpo, datos.get("accesorios", ()))
    _uv_detalle(cuerpo)
    for pieza, color in datos.get("tenir", {}).items():
        # La ropa queda opaca (el cargo de MakeHuman trae las rodillas rotas); el
        # pelo no, ni la camisa: su cuello y su ruedo están recortados por el alpha
        # de la textura (opaca, el recorte salía como un borde negro dentado).
        _tenir(bpy.data.objects[cuerpo.name + "." + pieza], color, opaco=datos["pelo"].find(pieza) < 0 and "shirt" not in pieza)
    _bolsillos_de_tela(cuerpo)  # después de teñir: toman el color de la prenda
    _dobladillo_mangas(cuerpo)
    _pliegues(cuerpo)
    for tanda in datos.get("pelo_tarjetas", []):
        # Peinado y filtro van por nombre: PERSONAJES está antes que las funciones.
        tanda = dict(tanda, peinado=globals()[tanda["peinado"]])
        if "filtro" in tanda:
            tanda["filtro"] = globals()[tanda["filtro"]]
        _pelo_tarjetas(cuerpo, **tanda)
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
    # El relieve que traen el cargo y los borcegos de MakeHuman es un ruido de
    # vetas largas: a fuerza 1 la tela parecía pelaje y el cuero, corteza. Queda
    # apenas, y el relieve real lo pone la segunda UV (_uv_detalle).
    for n in material.node_tree.nodes:
        if n.type == "NORMAL_MAP" and n.name != "detalle":
            n.inputs["Strength"].default_value = 0.15
        if n.type == "BUMP":
            n.inputs["Strength"].default_value = 0.1
    os.makedirs(TENIDAS, exist_ok=True)
    nombre = objeto.name.split(".", 1)[1] + "_tenido.png"
    tenida = bpy.data.images.new(nombre, ancho, alto, alpha=True)
    tenida.pixels = px.ravel()
    tenida.filepath_raw = TENIDAS + nombre
    tenida.file_format = "PNG"
    tenida.save()
    nodo.image = tenida


def _pantorrilla(cuerpo, lado):
    """Para medir alrededor de la pantorrilla de un lado (1: izquierda): da, para
    puntos (N x 3), su radio y su ángulo alrededor del eje del hueso calf y el
    desvío horizontal desde ese eje."""
    esqueleto = cuerpo.find_armature()
    h = esqueleto.data.bones["calf_l" if lado > 0 else "calf_r"]
    a = np.array(esqueleto.matrix_world @ h.head_local)
    b = np.array(esqueleto.matrix_world @ h.tail_local)

    def polar(puntos):
        t = np.clip((puntos[:, 2] - a[2]) / (b[2] - a[2]), 0.0, 1.0)
        d = puntos[:, :2] - (a[:2] + t[:, None] * (b - a)[:2])
        return np.hypot(d[:, 0], d[:, 1]), np.arctan2(d[:, 1], d[:, 0]), d

    return polar, b[2]


def _maximo_cerca(z, angulo, z_ref, angulo_ref, valor, dz, dangulo):
    """Para cada (z, angulo): el máximo de "valor" entre los puntos de referencia
    a menos de dz de altura y dangulo de ángulo (NaN si no hay ninguno)."""
    cerca = np.abs(z[:, None] - z_ref[None, :]) < dz
    giro = np.abs((angulo[:, None] - angulo_ref[None, :] + np.pi) % (2 * np.pi) - np.pi)
    cerca &= giro < dangulo
    return np.where(cerca, valor[None, :], -np.inf).max(axis=1)


def _islas(malla):
    """Para cada vértice, el índice del primer vértice de su parte conexa."""
    isla = np.full(len(malla.vertices), -1)
    vecinos = [[] for _ in malla.vertices]
    for e in malla.edges:
        a, b = e.vertices
        vecinos[a].append(b)
        vecinos[b].append(a)
    for inicio in range(len(isla)):
        if isla[inicio] >= 0:
            continue
        isla[inicio] = inicio
        pila = [inicio]
        while pila:
            for otro in vecinos[pila.pop()]:
                if isla[otro] < 0:
                    isla[otro] = inicio
                    pila.append(otro)
    return isla


def _ajustar_canas(cuerpo, margen=0.009):
    """La caña de los borcegos de MakeHuman es un tubo derecho y ancho: con la
    pierna doblada parecía una bota de lluvia. Se ajusta a la pantorrilla (a
    "margen" de la piel en cada ángulo), de a poco desde el tobillo; las hebillas
    y los cordones (que se ponen después) la siguen. Los radios se miden con
    rayos desde el eje: con los vértices más cercanos del cuerpo (anillos cada
    2-3 cm) la caña quedaba con roscas."""
    botas = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name)
    grupo = cuerpo.vertex_groups["body"].index
    en_cuerpo = [any(g.group == grupo and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices]
    piel = BVHTree.FromPolygons(
        _posiciones(cuerpo), [p.vertices for p in cuerpo.data.polygons if all(en_cuerpo[i] for i in p.vertices)]
    )
    mundo = botas.matrix_world
    puntos = np.array([mundo @ v.co for v in botas.data.vertices])
    # La caña es la isla más grande de cada lado (las otras son hebillas y
    # correas: medidas con ellas, se hundían en el cuero).
    isla = _islas(botas.data)
    principales = {np.bincount(isla[puntos[:, 0] * lado > 0.02]).argmax() for lado in (1, -1)}
    cuero = BVHTree.FromPolygons(
        [Vector(p) for p in puntos], [p.vertices for p in botas.data.polygons if isla[p.vertices[0]] in principales]
    )
    nuevos = puntos.copy()
    for lado in (1, -1):
        polar, tobillo = _pantorrilla(cuerpo, lado)
        suyos = np.nonzero(puntos[:, 0] * lado > 0.02)[0]
        r, a, d = polar(puntos[suyos])
        factor = np.ones(len(suyos))
        for k, (p, angulo) in enumerate(zip(puntos[suyos], a)):
            if p[2] < tobillo + 0.03:
                continue
            centro = Vector(p) - Vector((d[k][0], d[k][1], 0.0))
            hacia = Vector((np.cos(angulo), np.sin(angulo), 0.0))
            r_piel = piel.ray_cast(centro, hacia, 0.3)[3]
            afuera = cuero.ray_cast(centro + hacia * 0.3, -hacia, 0.3)[3]
            if r_piel is not None and afuera is not None:
                factor[k] = min(1.0, max(0.6, (r_piel + margen) / (0.3 - afuera)))
        t = np.clip((puntos[suyos, 2] - tobillo - 0.03) / 0.05, 0.0, 1.0)
        factor = 1.0 - t * t * (3 - 2 * t) * (1.0 - factor)
        nuevos[suyos, :2] = puntos[suyos, :2] - d * (1.0 - factor)[:, None]
    inversa = mundo.inverted()
    for v, p in zip(botas.data.vertices, nuevos):
        v.co = inversa @ Vector(p)


def _meter_en_las_botas(cuerpo):
    """El pantalón va metido adentro de los borcegos: la botamanga se angosta
    hasta el ancho de la caña en el borde (en cada ángulo: atrás la caña es más
    alta que adelante) y lo de abajo queda adentro, contra el cuero. Antes se
    clavaba a 2,5 cm del eje, más finito que la pierna: entre la caña y el
    pantalón se veía el hueco."""
    botas = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name)
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    bota = np.array([botas.matrix_world @ v.co for v in botas.data.vertices])
    # Solo la caña (la isla más grande de cada lado), sin las hebillas.
    isla = _islas(botas.data)
    bota = bota[np.isin(isla, [np.bincount(isla[bota[:, 0] * lado > 0.02]).argmax() for lado in (1, -1)])]
    mundo = pantalon.matrix_world
    inversa = mundo.inverted()
    puntos = np.array([mundo @ v.co for v in pantalon.data.vertices])
    nuevos = puntos.copy()
    for lado in (1, -1):
        polar, _ = _pantorrilla(cuerpo, lado)
        cana = bota[bota[:, 0] * lado > 0.02]
        r_cana, a_cana, _ = polar(cana)
        suyos = np.nonzero((puntos[:, 0] * lado > 0.0) & (puntos[:, 2] < cana[:, 2].max() + 0.12))[0]
        if not len(suyos):
            continue
        p = puntos[suyos]
        r, a, d = polar(p)
        # Borde de la caña en ese ángulo (la subdivisión lo baja unos milímetros).
        cerca = np.abs((a[:, None] - a_cana[None, :] + np.pi) % (2 * np.pi) - np.pi) < 0.3
        borde = np.where(cerca, cana[None, :, 2], -np.inf).max(axis=1) - 0.005
        z = np.maximum(p[:, 2], borde - 0.03)  # no baja más de 3 cm adentro
        r_bota = _maximo_cerca(z, a, cana[:, 2], a_cana, r_cana, 0.012, 0.35)
        r_bota = np.where(np.isfinite(r_bota), r_bota, r)
        # Contra el cuero por dentro y, arriba del borde, se va soltando en 8 cm.
        t = np.clip((z - borde) / 0.08, 0.0, 1.0)
        s = t * t * (3 - 2 * t)
        objetivo = (r_bota - 0.004) * (1 - s) + r * s
        escala = np.where(r > objetivo, objetivo / np.maximum(r, 1e-6), 1.0)
        nuevos[suyos, :2] = p[:, :2] - d * (1.0 - escala)[:, None]
        nuevos[suyos, 2] = z
    for v, p in zip(pantalon.data.vertices, nuevos):
        v.co = inversa @ Vector(p)


SALIDA = RAIZ + "assets/modelos/personajes_realistas/"
SUBDIVIDIR = ("pants", "tank", "shirt", "boots", "gloves")
## Bolsillos y funda: cajas biseladas que con dos subdivisiones quedan como
## bolsas de tela o cuero (sin, el bisel de dos segmentos se veía escalonado).
REDONDEAR = ("bolsillos", "funda", "mochila_lona")


def _subdividir(esqueleto):
    """Las subdivisiones con que el personaje llega al juego (las usan exportar()
    y los renders de control). Devuelve las mallas del personaje."""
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
    return mallas


def exportar(quien):
    """Escribe <quien>.gltf (con sus texturas en texturas/) para Godot."""
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    for hueso in esqueleto.pose.bones:
        hueso.matrix_basis.identity()
    mallas = _subdividir(esqueleto)
    bpy.ops.object.select_all(action="DESELECT")
    for o in mallas + [esqueleto]:
        o.select_set(True)
    con_detalle = _normales_para_exportar(mallas)
    bpy.ops.export_scene.gltf(
        filepath=SALIDA + quien + ".gltf", export_format="GLTF_SEPARATE", export_texture_dir="texturas",
        use_selection=True, export_apply=True, export_animations=False, export_skins=True,
    )
    _normales_de_vuelta(con_detalle)
    _verificar_exportado(SALIDA + quien + ".gltf")


def _normales_para_exportar(mallas):
    """Conecta el relieve propio de cada prenda (el que guardó _relieve_detalle)
    en lugar del de detalle, solo durante la exportación. Devuelve lo que hay
    que restaurar."""
    cambiados = []
    for o in mallas:
        for material in o.data.materials:
            if not material or "normal_previo" not in material:
                continue
            arbol = material.node_tree
            bsdf = next(n for n in arbol.nodes if n.type == "BSDF_PRINCIPLED")
            detalle = arbol.nodes.get("detalle")
            previo = arbol.nodes.get(material["normal_previo"]) if material["normal_previo"] else None
            if detalle is None or material in [c[0] for c in cambiados]:
                continue
            if previo is not None:
                arbol.links.new(previo.outputs[0], bsdf.inputs["Normal"])
            else:
                # La prenda no traía relieve (la camisa): sin nada conectado.
                for enlace in list(bsdf.inputs["Normal"].links):
                    arbol.links.remove(enlace)
            cambiados.append((material, detalle))
    return cambiados


def _normales_de_vuelta(cambiados):
    for material, detalle in cambiados:
        arbol = material.node_tree
        bsdf = next(n for n in arbol.nodes if n.type == "BSDF_PRINCIPLED")
        arbol.links.new(detalle.outputs["Normal"], bsdf.inputs["Normal"])


def _verificar_exportado(ruta):
    """Que el glTF esté entero: todas las texturas en disco, cada malla con
    material y piel, ningún relieve de detalle exportado por error."""
    import json
    with open(ruta) as archivo:
        g = json.load(archivo)
    carpeta = os.path.dirname(ruta)
    faltan = [i["uri"] for i in g.get("images", []) if not os.path.exists(os.path.join(carpeta, i["uri"]))]
    sin_material = [m["name"] for m in g["meshes"] if any("material" not in p for p in m["primitives"])]
    sin_piel = [n["name"] for n in g["nodes"] if "mesh" in n and "skin" not in n]
    imagenes = [i["uri"] for i in g.get("images", [])]
    detalle_exportado = [
        m["name"] for m in g["materials"]
        if "normalTexture" in m and m["normalTexture"].get("texCoord", 0) != 0
    ]
    problemas = {"texturas faltantes": faltan, "mallas sin material": sin_material, "mallas sin piel": sin_piel, "relieve de detalle exportado": detalle_exportado}
    problemas = {k: v for k, v in problemas.items() if v}
    tris = sum(a.get("count", 0) for m in g["meshes"] for p in m["primitives"] for a in [g["accessors"][p["indices"]]]) // 3
    print(f"{os.path.basename(ruta)}: {len(g['meshes'])} mallas, {len(g['materials'])} materiales, {len(imagenes)} texturas, ~{tris} triángulos")
    if problemas:
        raise RuntimeError(f"exportación con problemas: {problemas}")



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
        # Donde el borde queda por encima del pantalón (atrás, en la musculosa
        # de ella asomaba la piel) se estiran los últimos 7 cm hacia abajo.
        sectores = 24

        def sector(p):
            return int((np.arctan2(p.y - centro.y, p.x - centro.x) % (2 * np.pi)) / (2 * np.pi) * sectores) % sectores

        bordes = [min((p.z for p in puntos if sector(p) == k), default=0.0) for k in range(sectores)]
        bordes = _suavizar(bordes, 2)
        # El borde del pantalón en cada sector (adelante está más abajo).
        tela = [pantalon.matrix_world @ v.co for v in pantalon.data.vertices]
        tela = [p for p in tela if p.z > arriba - 0.12]
        cintura = _suavizar([max((p.z for p in tela if sector(p) == k), default=arriba) for k in range(sectores)], 2)
        for v, p in zip(musculosa.data.vertices, puntos):
            borde = bordes[sector(p)]
            falta = borde - (cintura[sector(p)] - 0.035)
            if falta > 0 and p.z < borde + 0.07:
                p.z -= falta * (1 - (p.z - borde) / 0.07)
                v.co = inversa @ p
        # Se mete hacia adentro solo lo que ya tapa el pantalón: arriba de su
        # borde, metida, dejaba ver la piel del cuerpo.
        for v, p in zip(musculosa.data.vertices, puntos):
            t = min(max((cintura[sector(p)] - 0.008 - p.z) / 0.04, 0.0), 1.0)
            if t > 0:
                p.x = centro.x + (p.x - centro.x) * (1 - 0.12 * t)
                p.y = centro.y + (p.y - centro.y) * (1 - 0.12 * t)
                v.co = inversa @ p
        # Lo que cuelga más abajo (la camisa de él) queda adentro del pantalón: se
        # borra, por sector y solo las caras enteras por debajo del borde: cortando
        # a una altura fija (la de atrás, donde el pantalón es más alto) el borde
        # dentado del corte asomaba adelante sobre el cinturón en la pose del juego.
        bm = bmesh.new()
        bm.from_mesh(musculosa.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if all((mundo @ v.co).z < cintura[sector(mundo @ v.co)] - 0.06 for v in f.verts)], context="FACES")
        bm.to_mesh(musculosa.data)
        bm.free()
        # La piel de la cintura, tapada entre la musculosa y el pantalón, también
        # se esconde: la tela va pegada y, subdividida, la piel la atravesaba
        # (una franja dentada de piel justo arriba del pantalón).
        tronco = {cuerpo.vertex_groups[h].index for h in ("pelvis", "spine_01", "spine_02") if h in cuerpo.vertex_groups}
        puntos = [mundo @ v.co for v in musculosa.data.vertices]
        bordes = _suavizar([min((p.z for p in puntos if sector(p) == k), default=0.0) for k in range(sectores)], 2)
        cintura_piel = []
        for v, p in zip(cuerpo.data.vertices, _posiciones(cuerpo)):
            k = sector(p)
            if bordes[k] - 0.01 < p.z < cintura[k] + 0.06 and sum(g.weight for g in v.groups if g.group in tronco) > 0.5:
                cintura_piel.append(v.index)
        grupo.add(cintura_piel, 1.0, "REPLACE")


def _tapar_debajo_del_torso(cuerpo, margen=0.015, hasta=0.04):
    """En las poses del juego la piel de los hombros y la espalda atravesaba la
    musculosa (y la camisa): se esconde la piel que la prenda tapa, es decir la
    que queda a menos de "hasta" por debajo de la tela, salvo a menos de
    "margen" de los bordes (cuello, sisas, ruedo), donde se vería el hueco."""
    from mathutils.kdtree import KDTree
    prenda = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("tank" in o.name or "shirt" in o.name)), None)
    if prenda is None:
        return
    import heapq
    bm = bmesh.new()
    bm.from_mesh(prenda.data)
    bm.transform(prenda.matrix_world)
    bm.verts.ensure_lookup_table()
    bordes = [v.co.copy() for v in bm.verts if any(e.is_boundary for e in v.link_edges)]
    # Profundidad de cada vértice de la tela: lo que hay que caminar sobre ella
    # hasta el borde más cercano.
    profundidad = [float("inf")] * len(bm.verts)
    cola = [(0.0, v.index) for v in bm.verts if any(e.is_boundary for e in v.link_edges)]
    for _, i in cola:
        profundidad[i] = 0.0
    while cola:
        d, i = heapq.heappop(cola)
        if d > profundidad[i]:
            continue
        for e in bm.verts[i].link_edges:
            otro = e.other_vert(bm.verts[i])
            nueva = d + e.calc_length()
            if nueva < profundidad[otro.index]:
                profundidad[otro.index] = nueva
                heapq.heappush(cola, (nueva, otro.index))
    bm.faces.ensure_lookup_table()
    hondura = [min(profundidad[v.index] for v in f.verts) for f in bm.faces]
    arbol = BVHTree.FromBMesh(bm)
    bm.free()
    # Normales de la piel en su forma real (v.normal es la de la malla base).
    piel = bmesh.new()
    vertices = [piel.verts.new(p) for p in _posiciones(cuerpo)]
    for cara in cuerpo.data.polygons:
        piel.faces.new([vertices[i] for i in cara.vertices])
    piel.normal_update()
    tapados = []
    hundir = {}
    # La cabeza y el cuello nunca: el cuello de la camisa queda a centímetros de
    # la mandíbula y la escondía (huecos en la cara).
    cabeza = {cuerpo.vertex_groups[h].index for h in ("head", "neck_01") if h in cuerpo.vertex_groups}
    for i, v in enumerate(vertices):
        if sum(g.weight for g in cuerpo.data.vertices[i].groups if g.group in cabeza) > 0.3:
            continue
        # El punto de la prenda más cercano, con signo (también cuenta la piel
        # que ya asoma: entre vértice y vértice de la tela, de pocos polígonos,
        # la piel más curva queda por fuera).
        cerca, normal, cara = arbol.find_nearest(v.co)[:3]
        if cerca is None or (v.co - cerca).length > hasta or normal.dot(v.normal) < 0.5:
            continue
        afuera = (v.co - cerca).dot(normal)
        if not -hasta < afuera < 0.012:
            continue
        if hondura[cara] >= margen:
            tapados.append(i)
        elif hondura[cara] > 0.002 and afuera > -0.005:
            # Cerca del borde no se puede esconder (se vería el hueco): se hunde
            # hasta 5 mm por debajo de la tela, que subdividida se achica.
            hundir[i] = -normal * (afuera + 0.005)
    piel.free()
    # Cerca de la sisa y del cuello la prenda se dobla como la piel de abajo: con
    # sus pesos propios (más del pecho que del brazo) la piel del hombro salía
    # por encima del borde en dientes al mover el brazo.
    esqueleto = cuerpo.find_armature()
    huesos = {b.name for b in esqueleto.data.bones}
    posiciones = _posiciones(cuerpo)
    en_cuerpo = cuerpo.vertex_groups["body"].index
    piel_kd = KDTree(len(posiciones))
    for v, p in zip(cuerpo.data.vertices, posiciones):
        if any(g.group == en_cuerpo and g.weight > 0.5 for g in v.groups):
            piel_kd.insert(p, v.index)
    piel_kd.balance()
    nombres = {g.index: g.name for g in cuerpo.vertex_groups}
    arriba = [p for p in bordes if p.z > min(b.z for b in bordes) + 0.2]  # sin el ruedo
    sisas = KDTree(len(arriba))
    for i, p in enumerate(arriba):
        sisas.insert(p, i)
    sisas.balance()
    for v in prenda.data.vertices:
        p = prenda.matrix_world @ v.co
        t = 1 - sisas.find(p)[2] / 0.04
        if t <= 0:
            continue
        de_la_piel = {nombres[g.group]: g.weight for g in cuerpo.data.vertices[piel_kd.find(p)[1]].groups if nombres[g.group] in huesos}
        propios = {prenda.vertex_groups[g.group].name: g.weight for g in v.groups if prenda.vertex_groups[g.group].name in huesos}
        mezcla = {h: t * de_la_piel.get(h, 0) + (1 - t) * propios.get(h, 0) for h in set(de_la_piel) | set(propios)}
        total = sum(mezcla.values()) or 1.0
        for h, peso in mezcla.items():
            grupo = prenda.vertex_groups.get(h) or prenda.vertex_groups.new(name=h)
            if peso > 1e-4:
                grupo.add([v.index], peso / total, "REPLACE")
            else:
                grupo.remove([v.index])
    if hundir:
        clave = cuerpo.shape_key_add(name="Ajuste.torso", from_mix=False)
        inversa = cuerpo.matrix_world.inverted().to_3x3()
        for i, d in hundir.items():
            clave.data[i].co += inversa @ d
        clave.value = 1.0
    grupo = cuerpo.vertex_groups.new(name="Delete.torso")
    grupo.add(tapados, 1.0, "REPLACE")
    mascara = cuerpo.modifiers.new("Delete.torso", "MASK")
    mascara.vertex_group = grupo.name
    mascara.invert_vertex_group = True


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

## Máscara y pelitos de la barba de cada cuerpo: _poros les da relieve.
_BARBAS = {}
_ARRUGAS = {}


def _suave(a, b, x):
    """smoothstep: 0 antes de a, 1 después de b."""
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)


def _barba(cuerpo, color=(0.1, 0.078, 0.062), fuerza=0.88, bronceado=(0.95, 0.83, 0.72), color_labios=(0.9, 0.74, 0.72),
           mejilla_rala=0.0, bajar_linea=0.0):
    """Barba corta y tupida pintada sobre la textura de la piel, como en la
    referencia: bigote unido a la barba del mentón, mejillas cubiertas por debajo
    de una línea limpia que sube de la comisura a la patilla, y por debajo de la
    mandíbula hasta el ángulo del cuello (con sombra de pocos días más allá).
    "mejilla_rala" aclara la parte alta de la mejilla (0: pareja) y
    "bajar_linea" baja esa línea junto a la patilla (m).
    De paso broncea la piel (la de MakeHuman es muy blanca para alguien en la
    selva); con fuerza 0, solo broncea."""
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}

    def en(v, nombre):
        return any(g.group == grupos[nombre] and g.weight > 0.5 for g in v.groups)

    vs = cuerpo.data.vertices
    posiciones = _posiciones(cuerpo)
    labios = [p for v, p in zip(vs, posiciones) if en(v, "lips")]
    orejas = [p for v, p in zip(vs, posiciones) if en(v, "ears")]
    z_labio_arriba = max(p.z for p in labios)
    z_labio_abajo = min(p.z for p in labios)
    comisura = max(labios, key=lambda p: abs(p.x))
    x_comisura, y_comisura = abs(comisura.x), comisura.y
    y_orejas = sum(p.y for p in orejas) / len(orejas)
    z_orejas = sum(p.z for p in orejas) / len(orejas)

    def densidad(v, p):
        """Distancia con signo (m) al borde de la barba: positiva adentro."""
        if en(v, "ears") or p.y > y_orejas + 0.004:
            return -1.0
        if en(v, "lips"):
            # El bigote cae sobre el borde del labio de arriba.
            if abs(p.x) > x_comisura * 0.85 or p.z < z_labio_arriba - 0.0035:
                return -1.0
            return min(p.z - (z_labio_arriba - 0.0035), 0.004)
        ax = abs(p.x)
        # Línea de la mejilla: de la comisura sube (curvada) a la patilla,
        # delante de la mitad de la oreja; sobre el labio, el bigote llega
        # hasta la base de la nariz.
        # (Hacia la oreja según la profundidad: así el pómulo, que está al
        # costado pero adelante, queda afuera.)
        if ax < x_comisura:
            arriba = z_labio_arriba + 0.011
        else:
            t = min(max((p.y - y_comisura) / (y_orejas - 0.015 - y_comisura), 0.0), 1.0)
            arriba = z_labio_arriba + 0.004 + (z_orejas - z_labio_arriba - 0.004 - bajar_linea) * t ** 2.2
        # Debajo de la mandíbula hasta el ángulo del cuello: más bajo adelante
        # (bajo el mentón) y sube hacia el ángulo de la mandíbula, bajo la oreja.
        u = min(max((p.y - (y_orejas - 0.05)) / 0.05, 0.0), 1.0)
        abajo = z_labio_abajo - 0.075 + 0.075 * u
        return min(arriba - p.z, p.z - abajo)

    def espesor(p):
        """Tupida en bigote, mentón y mandíbula; más rala arriba en la mejilla,
        como en la referencia (pareja parecía una máscara pintada)."""
        if abs(p.x) < x_comisura:
            return 1.0
        return 1.0 - mejilla_rala * _suave(z_labio_abajo, z_labio_arriba + 0.02, p.z)

    distancias = [densidad(v, p) for v, p in zip(vs, posiciones)]
    # Adentro, tupida; borde suave de ~6 mm y una sombra de pocos días que se
    # apaga en 2,5 cm (más en el cuello que en la mejilla, como en la referencia).
    valores = [max(_suave(-0.002, 0.005, d) * espesor(p), 0.22 * _suave(-0.025, 0.0, d)) if d > -0.5 else 0.0
               for d, p in zip(distancias, posiciones)]
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    ancho, alto = nodo.image.size
    mascara = np.zeros((alto, ancho), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    for cara in cuerpo.data.polygons:
        vals = [valores[i] for i in cara.vertices]
        if max(vals) <= 0:
            continue
        puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
        for k in range(1, len(puntos) - 1):
            _rellenar_triangulo(mascara, puntos[0], puntos[k], puntos[k + 1], (vals[0], vals[k], vals[k + 1]))
    for _ in range(2):
        mascara = (mascara + np.roll(mascara, 1, 0) + np.roll(mascara, -1, 0) + np.roll(mascara, 1, 1) + np.roll(mascara, -1, 1)) / 5
    # Pelitos: ruido estirado a lo largo de la cara (en el atlas de MakeHuman la
    # cara está acostada: hacia el mentón es +x de la imagen).
    azar = np.random.default_rng(7).random((alto, ancho)).astype(np.float32)
    pelitos = sum(np.roll(azar, k, 1) for k in range(-3, 4)) / 7
    pelitos = np.clip((pelitos - pelitos.mean()) / (pelitos.std() + 1e-6) * 0.35 + 0.5, 0, 1)
    if fuerza:
        _BARBAS[cuerpo.name] = (mascara, pelitos)
    cantidad = (mascara * fuerza * (0.6 + 0.4 * pelitos))[..., None]
    tono = np.array(color, dtype=np.float32) * (0.65 + 0.7 * pelitos)[..., None]
    # Los labios, sin el bronceado (quedaban naranjas): rosados, apenas más oscuros.
    boca = np.zeros((alto, ancho), dtype=np.float32)
    for cara in cuerpo.data.polygons:
        if all(en(vs[i], "lips") for i in cara.vertices):
            puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
            for k in range(1, len(puntos) - 1):
                _rellenar_triangulo(boca, puntos[0], puntos[k], puntos[k + 1])
    for _ in range(3):
        boca = (boca + np.roll(boca, 2, 0) + np.roll(boca, -2, 0) + np.roll(boca, 2, 1) + np.roll(boca, -2, 1)) / 5
    boca = boca[..., None]
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    # (Desaturados quedaban grises: el borde de los labios de MakeHuman es violáceo.)
    tostado = np.array(bronceado, dtype=np.float32)
    rosado = np.array(color_labios, dtype=np.float32)
    px[..., :3] *= tostado * (1 - boca) + rosado * boca
    px[..., :3] = px[..., :3] * (1 - cantidad) + tono * cantidad
    nombre = cuerpo.name.lower() + ("_piel_barba.png" if fuerza else "_piel.png")
    imagen = bpy.data.images.new(nombre, ancho, alto, alpha=True)
    imagen.pixels = np.clip(px, 0, 1).ravel()
    # Copia de trabajo fuera del juego: el exportador escribe la definitiva.
    imagen.filepath_raw = os.path.join(bpy.app.tempdir, nombre)
    imagen.file_format = "PNG"
    imagen.save()
    for n in material.node_tree.nodes:
        if n.type == "TEX_IMAGE" and n.image == nodo.image and n is not nodo:
            n.image = imagen
    nodo.image = imagen


def _mapa_de_posiciones(cuerpo, posiciones, z_min):
    """Para pintar la cara en 3D: la posición (x, y, z) de la piel en cada
    píxel de su textura de color, por encima de z_min. Devuelve el nodo de la
    textura, la máscara de píxeles con piel y X, Y, Z."""
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    tam_x, tam_y = nodo.image.size
    # (+10, para distinguirlas del vacío, que queda en 0.)
    mapa = np.zeros((3, tam_y, tam_x), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    for cara in cuerpo.data.polygons:
        ps = [posiciones[i] for i in cara.vertices]
        if min(p.z for p in ps) < z_min:
            continue
        puntos = [(uv[l].uv.x * tam_x, uv[l].uv.y * tam_y) for l in cara.loop_indices]
        for k in range(1, len(puntos) - 1):
            for e in range(3):
                _rellenar_triangulo(mapa[e], puntos[0], puntos[k], puntos[k + 1], (ps[0][e] + 10, ps[k][e] + 10, ps[k + 1][e] + 10))
    X, Y, Z = mapa - 10
    return nodo, mapa[0] > 0, X, Y, Z


def _ceja_pintada(cuerpo, color, grosor=(0.0065, 0.003), opacidad=0.85, arco=0.0):
    """Pinta en la piel, debajo de la ceja de MakeHuman (fina y rala), una ceja
    llena con su misma curva: gruesa adentro y fina en la cola, como en la
    referencia. Antes borra la ceja cobriza que trae dibujada la piel, que
    queda más arriba que la malla si la ceja se bajó con targets. "arco" (m)
    levanta la ceja hacia los dos tercios, para que no quede recta."""
    posiciones = _posiciones(cuerpo)
    ceja = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".eyebrow"))
    evaluada = ceja.evaluated_get(bpy.context.evaluated_depsgraph_get())
    pelos = np.array([tuple(ceja.matrix_world @ v.co) for v in evaluada.data.vertices])
    pelos = pelos[pelos[:, 0] > 0]
    curva = np.polyfit(pelos[:, 0], pelos[:, 2], 3)
    x0, x1 = pelos[:, 0].min(), pelos[:, 0].max()
    z_ceja = float(np.polyval(curva, (x0 + x1) / 2))
    nodo, hay, X, Y, Z = _mapa_de_posiciones(cuerpo, posiciones, z_ceja - 0.07)
    ax = np.abs(X)
    zc = np.polyval(curva, np.clip(ax, x0, x1))
    adelante = hay & (Y < Y[hay].min() + 0.05)
    tam_x, tam_y = nodo.image.size
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(tam_y, tam_x, 4)
    frente = adelante & (ax < 0.03) & (Z > z_ceja + 0.02) & (Z < z_ceja + 0.035)
    tono = np.median(px[frente, :3], axis=0)
    en_x = np.clip((ax - 0.004) / 0.006, 0, 1) * np.clip((x1 + 0.014 - ax) / 0.008, 0, 1)
    banda = np.exp(-((Z - zc - 0.004) / 0.011) ** 4) * en_x * adelante
    px[..., :3] += (tono - px[..., :3]) * banda[..., None]
    t = np.clip((ax - x0) / (x1 - x0), 0, 1)
    zc = zc + arco * np.sin(np.pi * t / 1.3)
    medio = grosor[0] + (grosor[1] - grosor[0]) * t
    m = np.clip((medio / 2 - np.abs(Z - zc)) / 0.0012 + 0.5, 0, 1)
    m *= np.clip((ax - x0 + 0.002) / 0.004, 0, 1) * np.clip((x1 + 0.002 - ax) / 0.004, 0, 1) * adelante
    # Pelitos: ruido estirado a lo largo de la ceja (en el atlas, vertical).
    azar = np.random.default_rng(5).random(m.shape).astype(np.float32)
    pelitos = np.clip((sum(np.roll(azar, k, 0) for k in range(-2, 3)) / 5 - 0.5) * 3 + 0.6, 0, 1)
    m = (m * opacidad * (0.6 + 0.4 * pelitos))[..., None]
    px[..., :3] = px[..., :3] * (1 - m) + np.array(color, dtype=np.float32) * m
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


def _arrugas(cuerpo, surcos=1.0, cuencas=1.0, parpados=0.0, ancho=0.0007):
    """Arrugas de expresión pintadas sobre la piel, como en el recuadro ROSTRO:
    cuatro líneas en la frente, el entrecejo, patas de gallo, el pliegue bajo
    los ojos y los surcos de la nariz a la boca ("surcos" es su fuerza), más
    las cuencas de los ojos algo más oscuras ("cuencas") y, con "parpados",
    los párpados desaturados (la piel femenina de MakeHuman trae sombra de
    ojos). Oscurece el color; los surcos pasan a _poros como relieve. Las líneas se ubican en 3D (con un mapa de posiciones por
    píxel), así no dependen de cómo está armado el atlas."""
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}
    vs = cuerpo.data.vertices
    posiciones = _posiciones(cuerpo)

    def promedio(nombre):
        puntos = [p for v, p in zip(vs, posiciones) if any(g.group == grupos[nombre] and g.weight > 0.5 for g in v.groups)]
        return sum(puntos, Vector()) / len(puntos)

    ojo = promedio("joint-l-eye")
    ojo_x, ojo_z = abs(ojo.x), ojo.z
    frente_y = min(p.y for p in posiciones if abs(p.x) < 0.01 and abs(p.z - ojo_z - 0.04) < 0.01)
    rabillo_y = sorted((abs(abs(p.x) - ojo_x - 0.017) + abs(p.z - ojo_z), p.y) for p in posiciones)[0][1]
    nodo, hay, X, Y, Z = _mapa_de_posiciones(cuerpo, posiciones, ojo_z - 0.15)
    tam_x, tam_y = nodo.image.size
    azar = np.random.default_rng(11)
    fuerza_surcos = surcos
    surcos = np.zeros(X.shape, dtype=np.float32)
    adelante = Y < frente_y + 0.03

    def linea(distancia, f, a=ancho):
        return f * np.exp(-(distancia / a) ** 2)

    def segmento(a, b, sin_y=False):
        """Distancia de cada píxel al segmento a-b (en el plano x-z si sin_y)."""
        a, b = np.array(a, dtype=np.float32), np.array(b, dtype=np.float32)
        y = 0 * Y if sin_y else Y
        d = b - a
        t = np.clip(((X - a[0]) * d[0] + (y - a[1]) * d[1] + (Z - a[2]) * d[2]) / float(d @ d), 0, 1)
        return np.sqrt((X - a[0] - t * d[0]) ** 2 + (y - a[1] - t * d[1]) ** 2 + (Z - a[2] - t * d[2]) ** 2), t

    ceja = ojo_z + 0.022
    # Frente: más marcadas al medio, bajan un poco hacia los costados y ondulan.
    for i, (dz, f) in enumerate(((0.011, 0.6), (0.019, 1.0), (0.027, 0.9), (0.035, 0.6))):
        z_linea = ceja + dz - 4.0 * X ** 2 + 0.0015 * np.sin(X * 90 + azar.uniform(0, 6.28))
        largo = np.exp(-(X / (0.045 - 0.004 * i)) ** 4)
        surcos = np.maximum(surcos, linea(np.abs(Z - z_linea), f) * largo * adelante)
    for s in (-1, 1):
        # Entrecejo: dos surcos cortos, apenas abiertos hacia arriba.
        x_linea = s * (0.0055 + 0.0025 * np.clip((Z - ceja + 0.006) / 0.02, 0, 1))
        en_z = np.exp(-((Z - ceja + 0.002) / 0.007) ** 4)
        surcos = np.maximum(surcos, linea(np.abs(X - x_linea), 0.55, ancho * 1.5) * en_z * adelante)
        # Patas de gallo: rayos desde el rabillo del ojo hacia atrás.
        rabillo = np.array((s * (ojo_x + 0.017), rabillo_y, ojo_z), dtype=np.float32)
        for angulo, largo, f in ((-0.5, 0.014, 0.6), (-0.15, 0.018, 0.9), (0.2, 0.016, 0.8), (0.55, 0.012, 0.5)):
            rayo = np.array((s * 0.45, 0.85, np.tan(angulo)), dtype=np.float32)
            rayo /= np.linalg.norm(rayo)
            d, t = segmento(rabillo + rayo * 0.003, rabillo + rayo * (0.003 + largo))
            surcos = np.maximum(surcos, linea(d, f) * (1 - t) ** 0.7)
        # Pliegue curvo bajo el ojo.
        dx = X - s * (ojo_x + 0.003)
        en_x = np.exp(-(dx / 0.014) ** 4)
        surcos = np.maximum(surcos, linea(np.abs(Z - (ojo_z - 0.013 + 30.0 * dx ** 2)), 0.6) * en_x * adelante)
        # De la nariz a afuera de la comisura (más ancho y suave).
        d, t = segmento((s * 0.02, 0, ojo_z - 0.045), (s * 0.032, 0, ojo_z - 0.085), sin_y=True)
        d = d + np.maximum(Y - (frente_y + 0.04), 0)
        surcos = np.maximum(surcos, linea(d, 0.7, ancho * 2.2) * (1 - 0.5 * t))
    surcos *= hay * fuerza_surcos
    # Cuencas de los ojos (párpado y ojera) algo más oscuras y cálidas.
    sombra = np.zeros(X.shape, dtype=np.float32)
    parpado = np.zeros(X.shape, dtype=np.float32)
    for s in (-1, 1):
        r2 = ((X - s * ojo_x) / 0.02) ** 2 + ((Z - ojo_z - 0.002) / 0.016) ** 2
        sombra = np.maximum(sombra, np.exp(-r2 ** 1.5))
        r2 = ((X - s * ojo_x) / 0.022) ** 2 + ((Z - ojo_z - 0.008) / 0.012) ** 2
        parpado = np.maximum(parpado, np.exp(-r2 ** 2))
    sombra *= hay * adelante * cuencas
    parpado *= hay * adelante * parpados
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(tam_y, tam_x, 4)
    luz = np.array((0.3, 0.59, 0.11), dtype=np.float32)
    gris = (px[..., :3] @ luz)[..., None]
    # Hacia el tono de la piel (no al gris: quedaba ceniciento), algo más
    # claro (el párpado de MakeHuman es oscuro) y un poco menos saturado.
    piel = np.median(px[hay & adelante & (parpado < 0.05) & (sombra < 0.05), :3], axis=0)
    tono = np.sqrt(gris / float(piel @ luz)) * piel
    tono = tono + ((tono @ luz)[..., None] - tono) * 0.3
    px[..., :3] += (tono - px[..., :3]) * parpado[..., None]
    px[..., :3] *= (1 - 0.28 * surcos)[..., None]
    px[..., :3] *= 1 - 0.28 * sombra[..., None] * np.array((0.8, 1.0, 1.1), dtype=np.float32)
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()
    _ARRUGAS[cuerpo.name] = surcos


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
    if cuerpo.name in _BARBAS:
        # Los pelitos de la barba, con más relieve que los poros.
        mascara, pelitos = _BARBAS[cuerpo.name]
        relieve += mascara * pelitos * 2.5
    if cuerpo.name in _ARRUGAS:
        relieve -= _ARRUGAS[cuerpo.name] * 3.0  # surcos hundidos (más hondos, el borde brillaba blanco)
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


def _rugosidad_piel(cuerpo, base=0.55):
    """Rugosidad por zonas, como la piel real: zona T (frente y nariz),
    pómulos y labios más brillantes; la barba y las cejas, mates; y un poco de
    ruido de poros. Va como textura de rugosidad (el exportador la pasa al
    canal verde de metallicRoughness, que Godot sí lee)."""
    posiciones = _posiciones(cuerpo)
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}
    vs = cuerpo.data.vertices

    def en(v, nombre):
        return any(g.group == grupos[nombre] and g.weight > 0.5 for g in v.groups)

    puntos = [p for v, p in zip(vs, posiciones) if en(v, "joint-l-eye")]
    ojo = sum(puntos, Vector()) / len(puntos)
    ojo_x, ojo_z = abs(ojo.x), ojo.z
    nodo, hay, X, Y, Z = _mapa_de_posiciones(cuerpo, posiciones, ojo_z - 0.15)
    tam_x, tam_y = nodo.image.size
    frente_y = Y[hay].min()
    adelante = hay & (Y < frente_y + 0.04)
    ceja = ojo_z + 0.022
    rug = np.full((tam_y, tam_x), base, dtype=np.float32)
    # Frente (zona T): al medio, entre las cejas y el nacimiento del pelo.
    # (Más brillante, la frente de Valentina parecía de plástico en Godot.)
    rug -= 0.08 * np.exp(-(X / 0.03) ** 2) * np.clip((Z - ceja + 0.005) / 0.01, 0, 1) * np.clip((ceja + 0.06 - Z) / 0.015, 0, 1) * adelante
    # Nariz: el puente y la punta.
    rug -= 0.1 * np.exp(-(X / 0.012) ** 2) * np.clip((Z - ojo_z + 0.05) / 0.01, 0, 1) * np.clip((ojo_z + 0.012 - Z) / 0.01, 0, 1) * adelante
    # Pómulos.
    for s in (-1, 1):
        rug -= 0.08 * np.exp(-(((X - s * (ojo_x + 0.006)) / 0.016) ** 2 + ((Z - ojo_z + 0.028) / 0.012) ** 2)) * adelante
    # Labios (apenas húmedos: más, parecían con brillo labial).
    labios = np.zeros((tam_y, tam_x), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    for cara in cuerpo.data.polygons:
        if all(en(vs[i], "lips") for i in cara.vertices):
            esquinas = [(uv[l].uv.x * tam_x, uv[l].uv.y * tam_y) for l in cara.loop_indices]
            for k in range(1, len(esquinas) - 1):
                _rellenar_triangulo(labios, esquinas[0], esquinas[k], esquinas[k + 1])
    rug -= 0.05 * labios
    if cuerpo.name in _BARBAS:
        mascara, pelitos = _BARBAS[cuerpo.name]
        rug += 0.2 * mascara
    rug += (np.random.default_rng(9).random((tam_y, tam_x)).astype(np.float32) - 0.5) * 0.06
    rug = np.clip(rug, 0.25, 0.9)
    nombre = cuerpo.name.lower() + "_piel_rugosidad.png"
    imagen = bpy.data.images.new(nombre, tam_x, tam_y)
    px = np.ones((tam_y, tam_x, 4), dtype=np.float32)
    px[..., 0] = px[..., 1] = px[..., 2] = rug
    imagen.pixels = px.ravel()
    imagen.filepath_raw = TENIDAS + nombre
    imagen.file_format = "PNG"
    imagen.save()
    imagen.colorspace_settings.name = "Non-Color"
    arbol = cuerpo.data.materials[0].node_tree
    bsdf = next(n for n in arbol.nodes if n.type == "BSDF_PRINCIPLED")
    textura = arbol.nodes.new("ShaderNodeTexImage")
    textura.image = imagen
    arbol.links.new(textura.outputs["Color"], bsdf.inputs["Roughness"])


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
        return min(1.0, 0.45 + rodilla + abajo)

    def botas(p):
        return min(1.0, 0.35 + max((0.13 - p.z) / 0.1, 0.0))

    # Polvo seco claro por todo el pantalón (la máscara de manchas lo rompe) y
    # barro más oscuro en las botas, como en la hoja de referencia.
    _ensuciar(cuerpo, "pants", pantalon, (0.42, 0.36, 0.27), 0.55)
    _ensuciar(cuerpo, "boots", botas, (0.3, 0.24, 0.17), 0.6)


PBR = RAIZ + "assets/texturas/Isla_del_Gorila_PBR_4K/"


def _material_pbr(nombre, tamano=1024, metal=False, tono=None, como=None):
    """Material con las texturas PBR del pack de la isla (color, rugosidad y el
    relieve pasado a normal map), achicadas a "tamano" para las piezas chicas.
    Las copias quedan en TENIDAS (las originales de 4K no van al juego)."""
    como = como or nombre  # otro nombre: la misma tela con otro tono
    if como in bpy.data.materials:
        return bpy.data.materials[como]
    material = bpy.data.materials.new(como)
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


def _material_liso(nombre, color, rugosidad):
    """Material de un color, sin texturas (plástico, goma)."""
    if nombre in bpy.data.materials:
        return bpy.data.materials[nombre]
    material = bpy.data.materials.new(nombre)
    material.use_nodes = True
    bsdf = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = rugosidad
    return material


def _normales_afuera(bm):
    """En cada isla cerrada de la malla, las normales hacia afuera. Blender
    dibuja las dos caras y no se notaba; Godot descarta la de atrás y las cajas
    con normales invertidas (fondo y esquinas de la mochila) salían negras.
    Las tiras abiertas (correas) se dejan como están."""
    vistos = set()
    for cara in bm.faces:
        if cara.index in vistos:
            continue
        isla, pila = [], [cara]
        while pila:
            f = pila.pop()
            if f.index in vistos:
                continue
            vistos.add(f.index)
            isla.append(f)
            pila.extend(h for e in f.edges for h in e.link_faces if h.index not in vistos)
        if all(len(e.link_faces) == 2 for f in isla for e in f.edges):
            bmesh.ops.recalc_face_normals(bm, faces=isla)


def _pieza(cuerpo, nombre, bm, hueso, material, baldosa):
    """Objeto nuevo con la malla bm, pegado a un hueso del esqueleto y con UV
    a escala real (la textura se repite cada "baldosa" metros)."""
    esqueleto = cuerpo.find_armature()
    bm.faces.ensure_lookup_table()
    _normales_afuera(bm)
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
    # Esquinas nítidas (más de 50°): con todo suave, una correa de sección
    # rectangular parecía un tubo y las cajas, almohadones.
    malla.set_sharp_from_angle(angle=np.radians(50))
    grupo = objeto.vertex_groups.new(name=hueso)
    grupo.add(range(len(malla.vertices)), 1.0, "REPLACE")
    objeto.parent = esqueleto
    objeto.modifiers.new("Armature", "ARMATURE").object = esqueleto
    return objeto


def _seccion(centro, ancho, alto, n=16, redondez=4.0):
    """Puntos de una sección (superelipse en el plano XY): redondez 2 es una
    elipse; más alta, un rectángulo de esquinas redondeadas."""
    puntos = []
    for k in range(n):
        t = 2 * np.pi * k / n
        c, s = np.cos(t), np.sin(t)
        x = ancho * np.sign(c) * abs(c) ** (2 / redondez)
        y = alto * np.sign(s) * abs(s) ** (2 / redondez)
        puntos.append(centro + Vector((x, y, 0)))
    return puntos


def _loft(bm, secciones, n=16, redondez=4.0):
    """Sólido que pasa por las secciones (z, x, y, medio ancho, medio alto),
    con tapas en las puntas."""
    anillos = [[bm.verts.new(p) for p in _seccion(Vector((x, y, z)), a, h, n, redondez)] for z, x, y, a, h in secciones]
    for a, b in zip(anillos, anillos[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(anillos[0])
    bm.faces.new(list(reversed(anillos[-1])))


def _tubo(bm, puntos, radio, n=8):
    """Caño fino que sigue una línea de puntos (el guardamonte)."""
    anillos = []
    for i, p in enumerate(puntos):
        adelante = (puntos[min(i + 1, len(puntos) - 1)] - puntos[max(i - 1, 0)]).normalized()
        lado = Vector((1, 0, 0))
        arriba = adelante.cross(lado).normalized()
        anillos.append([bm.verts.new(p + (lado * np.cos(t) + arriba * np.sin(t)) * radio) for t in np.linspace(0, 2 * np.pi, n, endpoint=False)])
    for a, b in zip(anillos, anillos[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))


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


def _superficie(objeto, subdivision=1):
    """Árbol para buscar sobre la superficie del objeto tal como se ve en el
    juego (con la subdivisión que le agrega exportar())."""
    modificador = objeto.modifiers.new("Temporal", "SUBSURF") if subdivision else None
    if modificador:
        modificador.levels = subdivision
    bm = bmesh.new()
    bm.from_object(objeto, bpy.context.evaluated_depsgraph_get())
    bm.transform(objeto.matrix_world)
    if modificador:
        objeto.modifiers.remove(modificador)
    return BVHTree.FromBMesh(bm)


def _contorno_rayos(arbol, centro, z, segmentos, respaldo):
    """Radio de la superficie en cada ángulo a la altura z (z puede ser función
    del ángulo): donde la toca un rayo desde "centro" hacia afuera (la prenda
    es una cáscara: desde adentro no hay otra pierna en el medio).
    Con la malla rala, el radio por puntos quedaba hasta 2 cm afuera."""
    radios = []
    for k in range(segmentos):
        t = 2 * np.pi * k / segmentos
        altura = z(t) if callable(z) else z
        direccion = Vector((np.cos(t), np.sin(t), 0.0))
        origen = Vector((centro.x, centro.y, altura))
        golpe = arbol.ray_cast(origen, direccion, 0.3)[0]
        radios.append((golpe - Vector((centro.x, centro.y, altura))).length if golpe else respaldo[k])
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
    tela = _superficie(pantalon)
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

        radios = _contorno(cintura, centro, debajo, borde, n)
        radios = _suavizar(_contorno_rayos(tela, centro, lambda t: borde(t) - 0.022, n, radios), 2)
        bm = bmesh.new()
        _banda(bm, centro, radios, debajo, borde, 0.003, 0.006)
        _copiar_pesos(_pieza(cuerpo, "cinturon", bm, "pelvis", cuero, 0.2), pantalon)

        def en_la_cintura(grados, afuera):
            t = np.radians(grados) % (2 * np.pi)
            r = radios[int(t / (2 * np.pi) * n) % n] + afuera
            return Vector((centro.x + np.cos(t) * r, centro.y + np.sin(t) * r, borde(t) - 0.022)), t

        # Hebilla adelante (-y) y bolsillos a los costados y atrás.
        sitio, t = en_la_cintura(270, 0.012)
        bm = bmesh.new()
        _caja(bm, sitio, 0.05, 0.042, 0.008, angulo=t + np.pi / 2, bisel=0.003)
        _copiar_pesos(_pieza(cuerpo, "hebilla", bm, "pelvis", metal, 0.1), pantalon)
        bm = bmesh.new()
        for grados in (215, 325, 160, 20):
            sitio, t = en_la_cintura(grados, 0.024)
            _caja(bm, sitio - Vector((0, 0, 0.03)), 0.08, 0.095, 0.04, angulo=t + np.pi / 2)
        # Cartucheras de cuero oscuro, como en la referencia.
        _copiar_pesos(_pieza(cuerpo, "bolsillos", bm, "pelvis", _material_pbr("cuero_botas"), 0.3), pantalon)
    if "funda" in cuales:
        # Muslo derecho del personaje (mira hacia -y: su derecha es -x).
        pierna = [p for p in pp if p.x < -0.015]
        entrepierna = min(p.z for p in pp if abs(p.x) < 0.02 and p.z > arriba - 0.45)
        bm = bmesh.new()
        for dz in (-0.03, -0.19):
            z = entrepierna + dz
            tramo = [p for p in pierna if abs(p.z - z) < 0.03]
            centro = sum(tramo, start=Vector()) / len(tramo)
            radios = _contorno_rayos(tela, centro, z, 32, _contorno(tramo, centro, z - 0.015, z + 0.015, 32))
            _banda(bm, centro, radios, z - 0.019, z + 0.019, 0.002, 0.004)
        _copiar_pesos(_pieza(cuerpo, "correas_muslo", bm, "thigh_r", cuero, 0.2), pantalon)
        z = entrepierna - 0.11
        tramo = [p for p in pierna if abs(p.z - z) < 0.03]
        centro = sum(tramo, start=Vector()) / len(tramo)
        radios = _contorno_rayos(tela, centro, z, 32, _contorno(tramo, centro, z - 0.02, z + 0.02, 32))
        # Adelante y afuera del muslo (a 240°, girada 60° hacia adelante), como
        # en la referencia: de frente se ve la cara ancha de la funda, no el canto.
        giro = np.radians(60)
        hacia = Vector((-np.cos(giro), -np.sin(giro), 0.0))
        afuera = centro + hacia * (radios[21] + 0.024)

        def girar(bm):
            bmesh.ops.rotate(bm, verts=bm.verts[:], cent=Vector((afuera.x, afuera.y, z)), matrix=Matrix.Rotation(giro, 3, "Z"))
        # Funda de cuero ahusada (más ancha arriba, donde entra la pistola), con
        # solapa y broche; una correa la cuelga del cinturón.
        bm = bmesh.new()
        x, y = afuera.x, afuera.y + 0.01
        _loft(bm, [(z - 0.10, x, y + 0.008, 0.016, 0.026), (z + 0.02, x, y, 0.02, 0.042), (z + 0.09, x, y - 0.004, 0.022, 0.047)], n=16, redondez=3.0)
        _loft(bm, [(z + 0.06, x - 0.004, y - 0.02, 0.02, 0.024), (z + 0.1, x - 0.004, y - 0.02, 0.021, 0.026)], n=12, redondez=4.0)
        cintura = arriba - 0.03  # el cinturón, en el borde del pantalón
        _caja(bm, Vector((x + 0.016, y, (z + 0.09 + cintura) / 2)), 0.006, cintura - z - 0.09, 0.035, bisel=0.002)
        girar(bm)
        _pieza(cuerpo, "funda", bm, "thigh_r", cuero, 0.2)
        # Pistola de utilería (sin mecanismo): asoma la empuñadura y la cola de la corredera.
        bm = bmesh.new()
        _loft(bm, [(z + 0.08, x, y + 0.012, 0.013, 0.024), (z + 0.16, x, y + 0.022, 0.014, 0.026)], n=12, redondez=5.0)
        _loft(bm, [(z + 0.155, x, y - 0.03, 0.012, 0.016), (z + 0.185, x, y - 0.03, 0.012, 0.016)], n=12, redondez=5.0)
        girar(bm)
        _pieza(cuerpo, "pistola", bm, "thigh_r", _material_liso("polimero_negro", (0.03, 0.03, 0.033), 0.65), 0.1)
        bm = bmesh.new()
        _caja(bm, Vector((x - 0.026, y - 0.02, z + 0.075)), 0.004, 0.012, 0.012, bisel=0.002)  # broche
        girar(bm)
        for dz in (-0.03, -0.19):  # hebillas de las correas, adelante del muslo
            zz = entrepierna + dz
            frente = min((p for p in pierna if abs(p.z - zz) < 0.03), key=lambda p: p.y)
            frente.z = zz
            _caja(bm, frente + Vector((0, -0.008, 0)), 0.03, 0.026, 0.005, bisel=0.002)
        _copiar_pesos(_pieza(cuerpo, "hebillas_muslo", bm, "thigh_r", _material_pbr("metal_gastado", metal=True), 0.1), pantalon)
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
        # Ella: más hacia los costados (si no, bajan desde el busto y quedan en el
        # aire). Cortas daban la vuelta a la altura del brazo, que las atravesaba
        # en la pose de la escopeta: van hasta debajo de la axila, como las de él.
        es_ella = any("tank" in o.name for o in bpy.data.objects if o.name.startswith(cuerpo.name + "."))
        _correas_mochila(cuerpo, *((0.125, 0.26) if es_ella else (0.105, 0.27)))
    if "collar" in cuales:
        cuello = esqueleto.data.bones["neck_01"]
        base = esqueleto.matrix_world @ cuello.head_local
        centro, _, _ = _corte(piel, base.z + 0.02, banda=0.01)
        # Cadena fina apoyada en la piel: en la nuca a la altura de la base del
        # cuello y adelante 5 cm más abajo, sobre el pecho. Cada punto sale de un
        # rayo desde el eje del cuello (con un anillo elíptico fijo, al cambiar
        # el ancho de hombros los costados se metían en el trapecio). La piel
        # va entera, sin las máscaras de la ropa, que la agujerean.
        grupo = cuerpo.vertex_groups["body"].index
        en_cuerpo = [any(g.group == grupo and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices]
        arbol = BVHTree.FromPolygons(piel, [tuple(p.vertices) for p in cuerpo.data.polygons if all(en_cuerpo[i] for i in p.vertices)])
        puntos = []
        for t in np.linspace(0, 2 * np.pi, 48, endpoint=False):
            adelante = (1 - np.sin(t)) / 2  # 1 adelante (-y), 0 en la nuca
            z = base.z - 0.005 - 0.05 * adelante ** 2
            golpe, normal, _, _ = arbol.ray_cast(Vector((centro.x, centro.y, z)), Vector((np.cos(t), np.sin(t), 0)), 0.3)
            puntos.append(golpe + normal * 0.003)
        puntos = [(puntos[k - 1] + puntos[k] * 2 + puntos[(k + 1) % len(puntos)]) / 4 for k in range(len(puntos))]
        bm = bmesh.new()
        anillos = []
        for k, p in enumerate(puntos):
            tangente = (puntos[(k + 1) % len(puntos)] - puntos[k - 1]).normalized()
            afuera = (p - Vector((centro.x, centro.y, p.z))).normalized()
            arriba = tangente.cross(afuera).normalized()
            anillos.append([bm.verts.new(p + (afuera * np.cos(a) + arriba * np.sin(a)) * 0.0018) for a in np.linspace(0, 2 * np.pi, 6, endpoint=False)])
        for a, b in zip(anillos, anillos[1:] + anillos[:1]):
            for k in range(6):
                bm.faces.new((a[k], a[(k + 1) % 6], b[(k + 1) % 6], b[k]))
        frente = puntos[36]  # t = 3π/2: adelante y al centro
        bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=0.009, radius2=0.009, depth=0.003,
                              matrix=Matrix.Translation(frente + Vector((0, -0.006, -0.011))) @ Matrix.Rotation(np.pi / 2 - 0.35, 4, "X"))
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
    # Primero se corta la tela justo por las dos líneas de la V (borrando caras
    # enteras, con lo grandes que son, el escote quedaba dentado) y después se
    # borra lo que queda adentro.
    z0 = base - profundidad
    normales = mundo.to_3x3().inverted().transposed()
    for lado in (-1, 1):
        frente = [f for f in bm.faces if (mundo @ f.calc_center_median()).y < 0 and (mundo @ f.calc_center_median()).z > z0 - 0.05]
        geom = list({g for f in frente for g in (f, *f.edges, *f.verts)})
        # El plano x = lado * ancho * (z - z0): normal (lado, 0, -ancho).
        bmesh.ops.bisect_plane(bm, geom=geom, plane_co=mundo.inverted() @ Vector((0, 0, z0)), plane_no=(normales @ Vector((lado, 0, -ancho))).normalized(), dist=0.0001)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if en_la_v(mundo @ f.calc_center_median())], context="FACES")
    bm.to_mesh(camisa.data)
    bm.free()
    grupo = cuerpo.vertex_groups.get("Delete." + camisa.name.split(".", 1)[1])
    if grupo:
        grupo.remove([i for i, p in enumerate(_posiciones(cuerpo)) if en_la_v(p + Vector((0, 0, 0.015)))])


# Mechones del atlas de pelo, uno por franja: (pelos, ancho relativo a la
# franja, cuánto convergen hacia la punta, amplitud y cantidad de ondas,
# largo mínimo). Los dos últimos son finos, para pelos sueltos. Con margen
# transparente a los costados: lleno hasta el borde, se veía el rectángulo.
MECHONES_ATLAS = [
    (220, 0.62, 0.55, 0.012, 1.5, 0.8),
    (180, 0.55, 0.7, 0.02, 2.0, 0.75),
    (260, 0.66, 0.4, 0.008, 1.0, 0.85),
    (140, 0.5, 0.8, 0.025, 2.5, 0.7),
    (200, 0.62, 0.6, 0.015, 1.8, 0.8),
    (90, 0.42, 0.85, 0.03, 3.0, 0.6),
    (240, 0.66, 0.5, 0.01, 1.2, 0.85),
    (60, 0.38, 0.3, 0.02, 2.0, 0.55),
]


def _hornear_atlas_pelo(tamano=2048, radio_px=0.6, semilla=1):
    """Atlas de mechones hecho con pelos de verdad: curvas de pelo de Blender
    (una franja vertical por mechón, la raíz arriba) en una escena aparte,
    renderizadas en Cycles desde arriba con fondo transparente. Cada mechón
    son sub-mechones con huecos entre ellos y algún pelo suelto; el brillo
    va de la raíz (oscura) a la punta (clara) y varía pelo a pelo. Devuelve
    los píxeles (en gris, se tiñen después) y por mechón su franja en "u" y
    hasta dónde llega la punta en "v"."""
    azar = np.random.default_rng(semilla)
    escena = bpy.data.scenes.new("AtlasPelo")
    curvas = bpy.data.hair_curves.new("atlas_pelo")
    n = len(MECHONES_ATLAS)
    franjas, trazos = [], []
    for i, (pelos, ancho, converge, amplitud, ondas, largo_min) in enumerate(MECHONES_ATLAS):
        cx, w = (i + 0.5) / n, ancho / n
        fase = azar.uniform(0, 6.28)
        subs = [(cx + azar.uniform(-w * 0.35, w * 0.35), azar.uniform(-0.6, 0.6), azar.uniform(0.004, 0.012))
                for _ in range(azar.integers(3, 6))]
        punta = 1.0
        for _ in range(pelos):
            sx, sf, sw = subs[azar.integers(len(subs))]
            rx = np.clip(sx + azar.normal(0, sw), cx - w / 2, cx + w / 2)
            t = np.linspace(0, 1, 28)
            y = 0.99 - 0.97 * azar.uniform(largo_min, 1.0) * t
            suelto = azar.random() < 0.06  # se escapa del mechón
            x = (rx + (sx - rx) * converge * t ** 1.3 + (cx - sx) * 0.4 * t ** 2
                 + amplitud * np.sin(np.pi * ondas * t + fase + sf) * t
                 + (azar.normal(0, 0.012) * t ** 2 if suelto else azar.normal(0, 0.0015) * t))
            trazos.append(np.stack([x, y, np.zeros_like(t)], 1))
            punta = min(punta, y[-1])
        franjas.append((i / n, (i + 1) / n, max(punta - 0.01, 0.0)))
    curvas.add_curves([len(tr) for tr in trazos])
    curvas.position_data.foreach_set("vector", np.concatenate(trazos).astype(np.float32).ravel())
    radios = np.concatenate([np.linspace(radio_px, radio_px * 0.45, len(tr)) for tr in trazos]) / tamano
    if "radius" not in curvas.attributes:
        curvas.attributes.new("radius", "FLOAT", "POINT")
    curvas.attributes["radius"].data.foreach_set("value", radios.astype(np.float32))
    objeto = bpy.data.objects.new("atlas_pelo", curvas)
    escena.collection.objects.link(objeto)
    # Solo emisión: brillo = (0.6 + 0.4 * de raíz a punta) * (0.75 + 0.5 * azar por pelo).
    material = bpy.data.materials.new("atlas_pelo_emision")
    material.use_nodes = True
    arbol = material.node_tree
    for nodo in list(arbol.nodes):
        arbol.nodes.remove(nodo)
    info = arbol.nodes.new("ShaderNodeHairInfo")
    largo, azar_pelo, brillo = (arbol.nodes.new("ShaderNodeMath") for _ in range(3))
    largo.operation = azar_pelo.operation = "MULTIPLY_ADD"
    brillo.operation = "MULTIPLY"
    largo.inputs[1].default_value, largo.inputs[2].default_value = 0.4, 0.6
    azar_pelo.inputs[1].default_value, azar_pelo.inputs[2].default_value = 0.5, 0.75
    emision = arbol.nodes.new("ShaderNodeEmission")
    emision.inputs["Color"].default_value = (0.5, 0.5, 0.5, 1.0)
    salida = arbol.nodes.new("ShaderNodeOutputMaterial")
    arbol.links.new(info.outputs["Intercept"], largo.inputs[0])
    arbol.links.new(info.outputs["Random"], azar_pelo.inputs[0])
    arbol.links.new(largo.outputs[0], brillo.inputs[0])
    arbol.links.new(azar_pelo.outputs[0], brillo.inputs[1])
    arbol.links.new(brillo.outputs[0], emision.inputs["Strength"])
    arbol.links.new(emision.outputs[0], salida.inputs["Surface"])
    curvas.materials.append(material)
    camara = bpy.data.objects.new("atlas_camara", bpy.data.cameras.new("atlas_camara"))
    camara.data.type = "ORTHO"
    camara.data.ortho_scale = 1.0
    camara.location = (0.5, 0.5, 1.0)
    escena.collection.objects.link(camara)
    escena.camera = camara
    escena.world = bpy.data.worlds.new("atlas_mundo")
    escena.render.engine = "CYCLES"
    escena.cycles.samples = 32
    escena.render.film_transparent = True
    escena.render.resolution_x = escena.render.resolution_y = tamano
    escena.render.image_settings.file_format = "PNG"
    escena.render.image_settings.color_mode = "RGBA"
    escena.view_settings.view_transform = "Standard"
    escena.render.filepath = os.path.join(bpy.app.tempdir, "atlas_pelo.png")
    bpy.ops.render.render(write_still=True, scene=escena.name)
    imagen = bpy.data.images.load(escena.render.filepath, check_existing=False)
    px = np.array(imagen.pixels[:], dtype=np.float32).reshape(tamano, tamano, 4)
    bpy.data.images.remove(imagen)
    mundo, datos_camara = escena.world, camara.data
    bpy.data.objects.remove(camara)
    bpy.data.objects.remove(objeto)
    bpy.data.scenes.remove(escena)
    bpy.data.cameras.remove(datos_camara)
    bpy.data.worlds.remove(mundo)
    bpy.data.hair_curves.remove(curvas)
    bpy.data.materials.remove(material)
    return px, franjas


def _atlas_pelo(nombre, color, tamano=2048):
    """El atlas de mechones (_hornear_atlas_pelo) teñido para un personaje.
    Devuelve el material y, por mechón, su franja en "u" y hasta dónde llega
    la punta en "v"."""
    if nombre in bpy.data.materials:
        return bpy.data.materials[nombre], bpy.data.materials[nombre]["franjas"]
    px, franjas = _hornear_atlas_pelo(tamano)
    # Un poco más cubierto: los pelos son finos y, achicada la textura, el
    # mechón se volvía translúcido (como con el atlas del pack).
    px[..., 3] = np.clip(px[..., 3] * 1.25, 0.0, 1.0)
    # La raíz (arriba del atlas) se desvanece: si no, cada tarjeta terminaba
    # en un borde recto que se veía en la coronilla.
    v = np.linspace(0.0, 1.0, tamano)[:, None]
    px[..., 3] *= np.clip((0.985 - v) / 0.16, 0.0, 1.0)
    luz = px[..., :3] @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    media = float(np.median(luz[px[..., 3] > 0.5]))
    # Raíces oscuras, puntas y algunos pelos más claros (con más contraste,
    # las puntas se veían grises).
    relativo = np.clip(luz / media, 0.6, 1.35)
    px[..., :3] = np.clip(np.array(color, dtype=np.float32) * relativo[..., None], 0, 1)
    # Donde no hay pelo, el color del pelo (no negro): al filtrar la textura
    # el borde de cada pelo se mezcla con el vecino transparente.
    vacio = px[..., 3] < 0.02
    px[vacio, :3] = np.array(color, dtype=np.float32) * 0.8
    imagen = bpy.data.images.new(nombre, tamano, tamano, alpha=True)
    imagen.pixels = px.ravel()
    imagen.filepath_raw = TENIDAS + nombre + ".png"
    imagen.file_format = "PNG"
    imagen.save()
    material = bpy.data.materials.new(nombre)
    material.use_nodes = True
    arbol = material.node_tree
    bsdf = next(n for n in arbol.nodes if n.type == "BSDF_PRINCIPLED")
    textura = arbol.nodes.new("ShaderNodeTexImage")
    textura.image = imagen
    arbol.links.new(textura.outputs["Color"], bsdf.inputs["Base Color"])
    arbol.links.new(textura.outputs["Alpha"], bsdf.inputs["Alpha"])
    bsdf.inputs["Roughness"].default_value = 0.6
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.15  # si no, se ve grisáceo
    material["franjas"] = franjas
    return material, franjas


def _pelo_tarjetas(cuerpo, clave_base, color, cantidad, largo, ancho, volumen, ondas, peinado, semilla=1, filtro=None, nombre="pelo_tarjetas", pegado=0.035, amplitud=0.011, mechones=None):
    """Pelo de tarjetas (tiras con un mechón del atlas) que nacen del pelo de
    MakeHuman ("clave_base", que queda abajo de relleno): cada tira sale un poco
    hacia afuera, va hacia donde dice "peinado(raíz, centro)" y cae por la
    gravedad, ondulando de costado. "largo" es (mínimo, máximo) en metros;
    "filtro(raíz, centro)" elige de qué zona nacen. Mientras están a menos de
    "pegado" del pelo base avanzan sobre su superficie (cráneo o cola); más
    lejos caen libres. "peinado" puede devolver un tercer valor: cuánto del
    volumen se usa en esa zona (menos arriba, más a los costados), y un cuarto:
    cuánto del largo (cortos a los costados, largos arriba); "amplitud"
    es cuánto ondula cada mechón de costado; "mechones" elige qué mechones
    del atlas usar (índices de MECHONES_ATLAS; por defecto, todos)."""
    base = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and clave_base in o.name)
    esqueleto = cuerpo.find_armature()
    centro = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0.01, 0.09))
    material, franjas = _atlas_pelo(cuerpo.name.lower() + "_pelo_tarjetas", color)
    if mechones:
        franjas = [franjas[i] for i in mechones]
    azar = np.random.default_rng(semilla)
    mundo = base.matrix_world
    bm_base = bmesh.new()
    bm_base.from_mesh(base.data)
    bm_base.transform(mundo)
    arbol = BVHTree.FromBMesh(bm_base)
    raices = [(mundo @ v.co, (mundo.to_3x3() @ v.normal).normalized()) for v in base.data.vertices]
    # Sin las raíces del borde de adelante (el pelo base baja hasta las cejas):
    # ahí "hacia atrás" sobre la cabeza queda "hacia abajo", sobre la cara.
    raices = [(r, n) for r, n in raices if not (r.y < centro.y - 0.03 and r.z < centro.z + 0.02) or filtro]
    if filtro:
        raices = [(r, n) for r, n in raices if filtro(r, centro)]
    elegidas = azar.choice(len(raices), size=min(cantidad, len(raices)), replace=False)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    abajo = Vector((0, 0, -1))
    # Con 7 tramos y el pegado al pelo base, las tarjetas quebraban en zigzag.
    segmentos = 14
    for i in elegidas:
        raiz, normal = raices[i]
        # Hacia afuera desde el centro de la cabeza (las normales del pelo base no
        # son confiables: algunas miran hacia adentro y paraban mechones).
        afuera = (raiz - centro).normalized()
        direccion, gravedad, *resto = peinado(raiz, centro)
        mi_volumen = volumen * (resto[0] if resto else 1.0)
        mi_largo = azar.uniform(*largo) * (resto[1] if len(resto) > 1 else 1.0)
        paso = mi_largo / segmentos
        # La fase de la onda depende de dónde nace: las vecinas ondulan juntas y
        # forman mechones (con una fase al azar por tarjeta era un garabato).
        fase = (raiz.x * 70 + raiz.y * 45 + raiz.z * 30) % (2 * np.pi) + azar.normal(0, 0.35)
        esponja = azar.uniform(0.6, 1.2)  # cada mechón con su volumen (capas)
        u0, u1, punta = franjas[azar.integers(len(franjas))]
        p = raiz + afuera * 0.003
        camino, normales = [], []
        for k in range(segmentos + 1):
            camino.append(p)
            cerca, normal_cuero, _, distancia = arbol.find_nearest(p)
            if cerca is not None and normal_cuero.dot(p - centro) < 0:
                normal_cuero = -normal_cuero
            normales.append(normal_cuero if cerca is not None and distancia < 0.05 else (p - centro).normalized())
            t = k / segmentos
            # Cae de a poco según la gravedad de esa zona; cerca del pelo base
            # avanza sobre su superficie (cráneo o cola), si no cae libre.
            quiere = direccion.normalized() * (1 - gravedad * t) + abajo * (gravedad * t)
            cerca, normal_cuero, _, distancia = arbol.find_nearest(p)
            d = quiere.normalized()
            if cerca is not None and distancia < pegado:
                if normal_cuero.dot(p - centro) < 0:
                    normal_cuero = -normal_cuero
                sobre = quiere - normal_cuero * quiere.dot(normal_cuero)
                if sobre.length > 1e-6:
                    d = (sobre.normalized() + normal_cuero * mi_volumen * (1 - t)).normalized()
            p = p + d * paso
            # Pegado al pelo base (no a una esfera: sobre la coronilla quedaba
            # flotando) a una altura que crece con el volumen; pasado el borde
            # (nuca, orejas) cuelga libre.
            cerca, normal_cuero, _, distancia = arbol.find_nearest(p)
            if cerca is not None and distancia < pegado:
                if normal_cuero.dot(p - centro) < 0:
                    normal_cuero = -normal_cuero
                altura = 0.004 + 0.06 * mi_volumen * t * esponja
                encima = (p - cerca).dot(normal_cuero)
                if encima < altura:
                    p = cerca + normal_cuero * altura
                elif encima > altura + 0.012:
                    p = cerca + normal_cuero * (altura + 0.012)
        # Suavizado: el pegado al pelo base movía el camino a saltos.
        for _ in range(3):
            camino = [camino[0]] + [(a + b * 2 + c) / 4 for a, b, c in zip(camino, camino[1:], camino[2:])] + [camino[-1]]
        # El ancho de la tarjeta, acostado sobre la cabeza en cada punto (fijo
        # desde la raíz, al bajar por el costado quedaba de canto: una raya fina).
        angulo = azar.uniform(-0.2, 0.2)
        filas, anterior = [], None
        for k, q in enumerate(camino):
            t = k / segmentos
            avance = (camino[min(k + 1, segmentos)] - camino[max(k - 1, 0)]).normalized()
            costado = avance.cross(normales[k])
            if costado.length < 1e-4:
                costado = anterior if anterior is not None else avance.orthogonal()
            costado.normalize()
            if anterior is not None and costado.dot(anterior) < 0:
                costado = -costado
            anterior = costado
            q = q + costado * np.sin(fase + t * np.pi * ondas) * amplitud * t
            giro = costado * np.cos(angulo) + normales[k] * np.sin(angulo)
            a, b = bm.verts.new(q - giro * ancho / 2), bm.verts.new(q + giro * ancho / 2)
            filas.append((a, b, 0.99 - (0.99 - punta) * t))
        for (a, b, va), (c, d, vc) in zip(filas, filas[1:]):
            cara = bm.faces.new((a, b, d, c))
            for bucle, coord in zip(cara.loops, ((u0, va), (u1, va), (u1, vc), (u0, vc))):
                bucle[uv].uv = coord
    malla = bpy.data.meshes.new(nombre)
    bm.to_mesh(malla)
    bm.free()
    objeto = bpy.data.objects.new(cuerpo.name + "." + nombre, malla)
    bpy.context.scene.collection.objects.link(objeto)
    malla.materials.append(material)
    for cara in malla.polygons:
        cara.use_smooth = True
    grupo = objeto.vertex_groups.new(name="head")
    grupo.add(range(len(malla.vertices)), 1.0, "REPLACE")
    objeto.parent = esqueleto
    objeto.modifiers.new("Armature", "ARMATURE").object = esqueleto
    return objeto


def _peinado_nicolas(raiz, centro):
    """Ondulado medio largo, como en la referencia: adelante peinado hacia el
    costado y atrás, con poco volumen (si no, quedaba un jopo); la coronilla
    hacia atrás; los costados caen tapando media oreja, abiertos y con mucho
    volumen, y atrás hasta la nuca (más largos caían como cortinas hasta los
    hombros). Devuelve (dirección, gravedad, volumen, largo)."""
    alto = raiz.z - centro.z
    # La raya, despareja: recta dejaba ver el pelo base como una franja oscura.
    lado = 1.0 if raiz.x + 0.012 * np.sin(raiz.y * 400) > 0 else -1.0
    if raiz.y < centro.y - 0.02 and alto > -0.01:  # adelante, sobre la frente
        return Vector((lado * 0.9, 0.7, -0.1)), 0.55, 0.4, 1.0
    if alto > 0.03:  # coronilla
        return Vector((lado * 0.4, 1.0, -0.35)), 0.6, 0.6, 1.0
    if raiz.y < centro.y + 0.02:  # costados
        return Vector((lado * 0.7, 0.35, -0.9)), 0.7, 2.0, 0.6
    return Vector((lado * 0.35, 0.6, -1.0)), 0.8, 1.6, 0.75


def _raices_flequillo(raiz, centro):
    """Mechones sobre la frente: del borde de adelante, apenas a su derecha (-x)."""
    return raiz.y < centro.y - 0.05 and raiz.z > centro.z + 0.01 and -0.045 < raiz.x < 0.01


def _peinado_flequillo(raiz, centro):
    """Caen sobre la frente hacia su derecha."""
    return Vector((-0.7, -0.2, -0.5)), 0.7


def _raices_sienes(raiz, centro):
    """Mechones sueltos: nacen en el borde de adelante, a los costados de la frente."""
    return raiz.y < centro.y - 0.015 and 0.035 < abs(raiz.x) < 0.085 and centro.z - 0.05 < raiz.z < centro.z + 0.06


def _raices_copete(raiz, centro):
    """Lo de arriba de la cabeza, de la coronilla hacia adelante."""
    return raiz.z > centro.z + 0.02 and raiz.y < centro.y + 0.04


def _peinado_copete(raiz, centro):
    """Hacia atrás, pegado al cráneo, abriéndose desde la raya (apenas a su izquierda)."""
    lado = 1.0 if raiz.x > 0.012 else -1.0
    return Vector((lado * 0.25, 1.0, -0.25)), 0.3


def _peinado_mechones(raiz, centro):
    """Caen junto a la cara, hacia afuera (hacia adelante cruzaban la cara)."""
    return Vector((0.4 if raiz.x > 0 else -0.4, 0.05, -1.0)), 0.95


def _raices_costados(raiz, centro):
    """Sienes, costados y nuca, debajo de la coronilla y fuera de la cola
    (sin tarjetas se veía el pelo base liso, como un casco)."""
    return raiz.z < centro.z + 0.03 and raiz.y > centro.y - 0.06 and not _raices_cola(raiz, centro)


def _peinado_recogido(raiz, centro):
    """Tirante hacia el atado de la cola, arriba y atrás de la cabeza, sin
    pasarse (los que seguían de largo se enrulaban en un nudo sobre el atado)."""
    atado = centro + Vector((0.0, 0.1, 0.0))
    return (atado - raiz).normalized(), 0.05, 1.0, min(1.0, max((atado - raiz).length - 0.015, 0.02) / 0.12)


def _raices_cola(raiz, centro):
    """La cola de caballo: lo que cuelga detrás del atado (la nuca no: sus
    mechones colgaban por el cuello en vez de subir al atado)."""
    return raiz.z < centro.z + 0.04 and (raiz.y > centro.y + 0.105 or (raiz.z < centro.z - 0.15 and abs(raiz.x) < 0.035))


def _peinado_cola(raiz, centro):
    """Hacia abajo por la superficie de la cola (que sale hacia atrás)."""
    return Vector((0.0, 0.5, -1.0)), 0.5


def _tela_del_color(prenda, tela, nombre):
    """La tela del pack recoloreada al color medio de la prenda (como _tenir:
    conserva la trama). Multiplicarla por un factor la dejaba gris verdosa."""
    if nombre in bpy.data.materials:
        return bpy.data.materials[nombre]
    material = _material_pbr(tela, como=nombre)
    nodo = next(n for n in prenda.data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(-1, 4)[::97]
    px = px[(px[:, 3] > 0.5) & (px[:, :3].sum(axis=1) > 0.15)]
    color = np.median(px[:, :3], axis=0)
    textura = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and n.image.name.startswith(tela + "_diff"))
    origen = textura.image
    ancho, alto = origen.size
    pp = np.array(origen.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    luz = pp[..., :3] @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    pp[..., :3] = np.clip(color * np.clip(luz / np.median(luz), 0.5, 1.6)[..., None], 0, 1)
    imagen = bpy.data.images.new(nombre + "_diff", ancho, alto)
    imagen.pixels = pp.ravel()
    imagen.filepath_raw = TENIDAS + nombre + "_diff.png"
    imagen.file_format = "PNG"
    imagen.save()
    textura.image = imagen
    return material


def _tono_de(prenda, tela):
    """Factor de color para que la tela del pack ("tela") quede del color de la
    prenda: la mediana de la prenda teñida sobre la de la tela."""
    def mediana(imagen):
        px = np.array(imagen.pixels[:], dtype=np.float32).reshape(-1, 4)[::97]
        # Sin lo transparente ni las zonas negras sin usar de la textura (en el
        # pantalón son más de la mitad: la mediana daba negro).
        px = px[(px[:, 3] > 0.5) & (px[:, :3].sum(axis=1) > 0.15)]
        return np.median(px[:, :3], axis=0)
    nodo = next(n for n in prenda.data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    pack = bpy.data.images.load(TENIDAS + tela + "_diff.png", check_existing=True)
    return tuple(float(v) for v in np.clip(mediana(nodo.image) / np.maximum(mediana(pack), 1e-3), 0, 3))


def _parche(bm, arbol, centro, angulos, alturas, afuera=0.003, n=8):
    """Panel que sigue la superficie de una prenda (cáscara alrededor de
    "centro"): en cada ángulo y altura, donde la toca un rayo desde adentro,
    un poco afuera. Para bolsillos y tapas."""
    filas = []
    for z in np.linspace(*alturas, n):
        fila = []
        for t in np.linspace(*angulos, n):
            direccion = Vector((np.cos(t), np.sin(t), 0.0))
            golpe, normal, _, _ = arbol.ray_cast(Vector((centro.x, centro.y, z)), direccion, 0.3)
            if golpe is None:
                golpe, normal = Vector((centro.x, centro.y, z)) + direccion * 0.1, direccion
            if normal.dot(direccion) < 0:
                normal = -normal
            fila.append(bm.verts.new(golpe + normal * afuera))
        filas.append(fila)
    caras = []
    for a, b in zip(filas, filas[1:]):
        for k in range(n - 1):
            caras.append(bm.faces.new((a[k], a[k + 1], b[k + 1], b[k])))
    return caras


def _dobladillo_mangas(cuerpo, radio=0.006):
    """Dobladillo con grosor en el borde de las mangas cortas: un tubo que
    recorre el borde cortado de cada manga, de la tela de la camisa."""
    camisa = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "shirt" in o.name), None)
    if camisa is None:
        return
    esqueleto = cuerpo.find_armature()
    mundo = camisa.matrix_world
    bm_camisa = bmesh.new()
    bm_camisa.from_mesh(camisa.data)
    bm_camisa.verts.ensure_lookup_table()
    bm_camisa.normal_update()
    bm = bmesh.new()
    for lado in ("l", "r"):
        hueso = esqueleto.data.bones["upperarm_" + lado]
        a = esqueleto.matrix_world @ hueso.head_local
        eje = (esqueleto.matrix_world @ hueso.tail_local - a).normalized()
        # Bordes abiertos de la manga (lejos del torso, cerca del eje del brazo).
        def de_la_manga(v):
            p = mundo @ v.co
            t = (p - a).dot(eje)
            return 0.05 < t < 0.4 and (p - (a + eje * t)).length < 0.1
        bordes = [e for e in bm_camisa.edges if e.is_boundary and all(de_la_manga(v) for v in e.verts)]
        if not bordes:
            continue
        # Recorre el borde como un lazo ordenado.
        vecinos = {}
        for e in bordes:
            for v, w in ((e.verts[0], e.verts[1]), (e.verts[1], e.verts[0])):
                vecinos.setdefault(v, []).append(w)
        inicio = bordes[0].verts[0]
        lazo, previo, actual = [inicio], None, inicio
        while True:
            siguientes = [w for w in vecinos[actual] if w is not previo]
            if not siguientes or siguientes[0] is inicio:
                break
            previo, actual = actual, siguientes[0]
            lazo.append(actual)
        if len(lazo) < 4:
            continue
        anillos = []
        for v in lazo:
            p = mundo @ v.co
            n = (mundo.to_3x3() @ v.normal).normalized()
            # Afuera y a lo largo del brazo: el tubo queda pegado al borde.
            u = n
            w = (eje - n * eje.dot(n)).normalized()
            centro = p + n * 0.002 - w * radio * 0.5
            anillos.append([bm.verts.new(centro + (u * np.cos(t) + w * np.sin(t)) * radio) for t in np.linspace(0, 2 * np.pi, 8, endpoint=False)])
        for r1, r2 in zip(anillos, anillos[1:] + anillos[:1]):
            for k in range(8):
                bm.faces.new((r1[k], r1[(k + 1) % 8], r2[(k + 1) % 8], r2[k]))
    bm_camisa.free()
    if not bm.faces:
        bm.free()
        return
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    material = _tela_del_color(camisa, "camisa_oliva", "camisa_oliva_" + cuerpo.name.lower())
    _copiar_pesos(_pieza(cuerpo, "dobladillos", bm, "spine_03", material, 0.25), camisa)


def _pliegues(cuerpo, fuerza=0.011, tamano=0.055):
    """Arrugas de la camisa: un desplazamiento con ruido, más fuerte en la
    cintura y las axilas, nulo en el cuello y en los bordes (antes del
    esqueleto y de la subdivisión, que lo suaviza)."""
    camisa = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "shirt" in o.name), None)
    if camisa is None:
        return
    esqueleto = cuerpo.find_armature()
    cuello = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
    cintura = (esqueleto.matrix_world @ esqueleto.data.bones["spine_02"].head_local).z
    axilas = [esqueleto.matrix_world @ esqueleto.data.bones["upperarm_" + l].head_local - Vector((0, 0, 0.06)) for l in ("l", "r")]
    puntos = [camisa.matrix_world @ v.co for v in camisa.data.vertices]
    abajo = min(p.z for p in puntos)
    grupo = camisa.vertex_groups.new(name="pliegues")
    for v, p in zip(camisa.data.vertices, puntos):
        peso = 0.3
        if p.z < cintura + 0.08:
            peso = 1.0
        if min((p - ax).length for ax in axilas) < 0.12:
            peso = 1.0
        if p.z > cuello - 0.06 or p.z < abajo + 0.04:
            peso = 0.0
        grupo.add([v.index], peso, "REPLACE")
    textura = bpy.data.textures.new("pliegues_" + cuerpo.name.lower(), "CLOUDS")
    textura.noise_scale = tamano
    textura.noise_depth = 1
    desplazar = camisa.modifiers.new("Pliegues", "DISPLACE")
    desplazar.texture = textura
    desplazar.texture_coords = "LOCAL"
    desplazar.strength = fuerza
    desplazar.mid_level = 0.5
    desplazar.vertex_group = grupo.name
    camisa.modifiers.move(len(camisa.modifiers) - 1, 0)


def _bolsillos_de_tela(cuerpo):
    """Bolsillos cargo a los costados de los muslos y, si hay camisa, dos de
    pecho con tapa (como en la referencia). Siguen la prenda subdividida, de su
    misma tela y color, y se doblan con ella."""
    esqueleto = cuerpo.find_armature()
    for clave, tela, piezas in (("pants", "cargo_sarga", "cargo"), ("shirt", "camisa_oliva", "pecho")):
        prenda = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and clave in o.name), None)
        if prenda is None:
            continue
        arbol = _superficie(prenda)
        bm = bmesh.new()
        cuerpos, tapas = [], []
        if piezas == "cargo":
            for lado, mitad in (("l", 0.0), ("r", np.radians(165))):
                # Centro: el eje del muslo (la malla del pantalón es muy rala
                # para promediar sus puntos a una altura).
                cadera = esqueleto.matrix_world @ esqueleto.data.bones["thigh_" + lado].head_local
                rodilla_p = esqueleto.matrix_world @ esqueleto.data.bones["calf_" + lado].head_local
                rodilla = rodilla_p.z
                centro = rodilla_p.lerp(cadera, 0.14 / (cadera.z - rodilla))
                ancho = np.radians(30)
                cuerpos += _parche(bm, arbol, centro, (mitad - ancho, mitad + ancho), (rodilla + 0.05, rodilla + 0.21), 0.006)
                tapas += _parche(bm, arbol, centro, (mitad - ancho * 1.08, mitad + ancho * 1.08), (rodilla + 0.18, rodilla + 0.225), 0.011, n=6)
        else:
            cuello = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
            z = cuello - 0.17
            centro = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
            for medio in (np.radians(270 - 22), np.radians(270 + 22)):
                ancho = np.radians(9)
                cuerpos += _parche(bm, arbol, centro, (medio - ancho, medio + ancho), (z - 0.06, z + 0.04), 0.004, n=6)
                tapas += _parche(bm, arbol, centro, (medio - ancho * 1.1, medio + ancho * 1.1), (z + 0.02, z + 0.05), 0.008, n=5)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.003)
        material = _tela_del_color(prenda, tela, tela + "_" + cuerpo.name.lower())
        _copiar_pesos(_pieza(cuerpo, "bolsillos_" + piezas, bm, "pelvis", material, 0.25), prenda)


## Medido contra la hoja de referencia: lona oliva amarronada, cuero oscuro.
COLOR_LONA = (0.42, 0.29, 0.19)
COLOR_CUERO_MOCHILA = (0.5, 0.34, 0.25)


def _tira(bm, camino, ancho, grosor):
    """Cinta que sigue un camino de puntos, de "ancho" a lo largo de X y
    "grosor" de espesor (tapa, correas de la mochila)."""
    bordes = [(bm.verts.new(p - Vector((ancho / 2, 0, 0))), bm.verts.new(p + Vector((ancho / 2, 0, 0)))) for p in camino]
    caras = [bm.faces.new((a, b, d, c)) for (a, b), (c, d) in zip(bordes, bordes[1:])]
    bmesh.ops.recalc_face_normals(bm, faces=caras)
    bmesh.ops.solidify(bm, geom=caras, thickness=grosor)


def _camino_tapa(fondo, alto, hasta, afuera, radio=0.03):
    """De atrás hacia adelante por arriba de la bolsa, dobla con un radio en la
    esquina y baja por el frente hasta "hasta" (coordenadas y, z locales)."""
    y_frente, z_arriba = fondo / 2 + afuera, alto / 2 + afuera
    puntos = [Vector((0, -fondo / 2, z_arriba)), Vector((0, y_frente - radio, z_arriba))]
    for t in np.linspace(0, np.pi / 2, 6)[1:]:
        puntos.append(Vector((0, y_frente - radio + radio * np.sin(t), z_arriba - radio + radio * np.cos(t))))
    puntos.append(Vector((0, y_frente, hasta)))
    return puntos


def _mochila(cuerpo, alto=0.36, ancho=0.24, fondo=0.13):
    """Mochila de lona como la de la referencia: bolsa redondeada, un poco
    vencida hacia abajo, con tapa, dos correas de cuero verticales con hebillas
    que bajan por la tapa y el bolsillo frontal, bolsillos laterales con tapa,
    fondo de cuero y manija. Va pegada al hueso del pecho alto, contra la
    espalda. La lona se subdivide y se arruga al exportar (REDONDEAR)."""
    esqueleto = cuerpo.find_armature()
    pecho = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
    # Apoyada contra la prenda del torso (o la piel), 1 cm separada.
    torso = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("shirt" in o.name or "tank" in o.name)), None)
    golpe = _superficie(torso).ray_cast(pecho, Vector((0, 1, 0)), 0.4)[0] if torso else None
    espalda = golpe.y if golpe else pecho.y + 0.1
    centro = Vector((0.0, espalda + 0.012 + fondo / 2, pecho.z + 0.06))
    lona = _material_pbr("lona_mochila", tono=COLOR_LONA)
    cuero = _material_pbr("cuero_cinturon", tono=COLOR_CUERO_MOCHILA, como="cuero_mochila")
    metal = _material_pbr("metal_gastado", metal=True)
    piezas = {"lona": bmesh.new(), "cuero": bmesh.new(), "metal": bmesh.new()}
    a2, f2 = ancho / 2, fondo / 2
    # La bolsa: redondeada, más llena abajo (el peso la vence hacia adelante)
    # y angosta arriba, donde la cierra la tapa.
    # Sin estrechar hacia abajo: la panza dejaba una cara mirando al piso, que
    # en el juego se veía como una franja negra sobre la base de cuero.
    _loft(piezas["lona"], [
        (-alto / 2, 0, 0.012, a2 + 0.002, f2 + 0.01), (-alto / 2 + 0.04, 0, 0.012, a2 + 0.004, f2 + 0.012),
        (-alto / 2 + 0.14, 0, 0.012, a2 + 0.006, f2 + 0.014), (alto / 2 - 0.09, 0, 0.004, a2, f2 + 0.004),
        (alto / 2 - 0.03, 0, -0.004, a2 - 0.012, f2 - 0.008), (alto / 2, 0, -0.008, a2 - 0.03, f2 - 0.02),
    ], n=28, redondez=3.0)
    # Tapa: cubre la parte de arriba y baja un tercio por el frente.
    _tira(piezas["lona"], _camino_tapa(fondo, alto, alto / 2 - alto * 0.36, 0.004, radio=0.035), ancho - 0.01, 0.008)
    # Bolsillo frontal ancho con su tapa, abajo; bolsillos laterales con tapa.
    frente = f2 + 0.014
    _caja(piezas["lona"], Vector((0, frente + 0.02, -alto / 2 + alto * 0.2)), ancho * 0.66, alto * 0.3, 0.04, bisel=0.012)
    _tira(piezas["lona"], [Vector((0, frente + 0.012, -alto / 2 + alto * 0.37)), Vector((0, frente + 0.046, -alto / 2 + alto * 0.37)),
                           Vector((0, frente + 0.046, -alto / 2 + alto * 0.27))], ancho * 0.68, 0.005)
    for lado in (-1, 1):
        x = lado * (a2 + 0.016)
        _caja(piezas["lona"], Vector((x - lado * 0.004, 0.012, -alto / 2 + alto * 0.26)), 0.026, alto * 0.3, fondo * 0.6, bisel=0.008)
        _caja(piezas["lona"], Vector((x + lado * 0.003, 0.012, -alto / 2 + alto * 0.45)), 0.038, 0.028, fondo * 0.66, bisel=0.004)
    # Correas verticales de cuero sobre la tapa y el bolsillo, con hebillas.
    for x in (-ancho * 0.22, ancho * 0.22):
        camino = [p + Vector((x, 0, 0)) for p in _camino_tapa(fondo, alto, -alto / 2 + 0.05, 0.02, radio=0.04)]
        camino[0] += Vector((0, -0.02, 0))
        _tira(piezas["cuero"], camino, 0.024, 0.004)
        for z in (alto / 2 - alto * 0.42, -alto / 2 + alto * 0.27):
            _caja(piezas["metal"], Vector((x, f2 + 0.034, z)), 0.03, 0.026, 0.006, bisel=0.002)
    # Fondo y esquinas de cuero por fuera de la bolsa (metidos debajo de su
    # panza quedaban en un hueco en sombra y salían negros en el juego), manija arriba.
    _caja(piezas["cuero"], Vector((0, 0.008, -alto / 2 + 0.006)), ancho + 0.012, 0.018, fondo + 0.036, bisel=0.004)
    for lado in (-1, 1):
        _caja(piezas["cuero"], Vector((lado * (a2 + 0.004), 0.008, -alto / 2 + 0.03)), 0.04, 0.055, fondo + 0.036, bisel=0.004)
    manija = [Vector((0, -0.025 + 0.05 * t, alto / 2 + 0.004 + 0.022 * np.sin(np.pi * t))) for t in np.linspace(0, 1, 7)]
    _tira(piezas["cuero"], manija, 0.02, 0.005)
    for nombre, bm in piezas.items():
        material = {"lona": lona, "cuero": cuero, "metal": metal}[nombre]
        for v in bm.verts:
            v.co += centro
        objeto = _pieza(cuerpo, "mochila_" + nombre, bm, "spine_03", material, 0.3 if nombre == "lona" else 0.1)
        if nombre == "lona":
            # Arrugas de la lona (antes del esqueleto y de la subdivisión).
            textura = bpy.data.textures.new("arrugas_mochila_" + cuerpo.name.lower(), "CLOUDS")
            textura.noise_scale = 0.04
            desplazar = objeto.modifiers.new("Arrugas", "DISPLACE")
            desplazar.texture = textura
            desplazar.texture_coords = "LOCAL"
            desplazar.strength = 0.006
            desplazar.mid_level = 0.5
            objeto.modifiers.move(len(objeto.modifiers) - 1, 0)


def _cordones(cuerpo, separacion=0.016, paso=0.022):
    """Borcegos con cordones (como en la referencia): ojalillos de bronce a los
    dos lados del frente de la caña y el cordón cruzado en X entre ellos. Los
    pesos del esqueleto se copian de la bota, así se doblan con el tobillo."""
    botas = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name)
    puntos = [botas.matrix_world @ v.co for v in botas.data.vertices]
    arriba = max(p.z for p in puntos)
    ojalillos, cordon = bmesh.new(), bmesh.new()
    for lado in (1, -1):
        bota = [p for p in puntos if p.x * lado > 0.02]
        cx = sum(p.x for p in bota) / len(bota)

        def frente(x, z):
            capa = [p for p in bota if abs(p.z - z) < 0.008 and abs(p.x - x) < 0.006]
            return Vector((x, min(p.y for p in capa) - 0.002, z)) if capa else None

        filas = []
        for z in np.arange(0.075, arriba - 0.035, paso):
            par = [frente(cx - separacion, z), frente(cx + separacion, z)]
            if all(par):
                filas.append(par)
        for par in filas:
            for p in par:
                _anillo(ojalillos, p, 0.0045, 0.0045, 0.0025, 0.0022, eje=Vector((0, -1, 0)), segmentos=10)
        for (a, b), (c, d) in zip(filas, filas[1:]):
            for desde, hasta in ((a, d), (b, c)):
                medio = (desde + hasta) / 2 + Vector((0, -0.003, 0))
                _tubo(cordon, [desde, medio, hasta], 0.0024, n=6)
    for nombre, bm, material in (
        ("ojalillos", ojalillos, _material_liso("bronce_ojalillos", (0.6, 0.42, 0.2), 0.35)),
        ("cordones", cordon, _material_liso("cordon", (0.42, 0.33, 0.2), 0.85)),
    ):
        # Los de abajo heredaban el peso de los dedos (ball) y al doblar el pie
        # se salían de la bota como una tira.
        _pasar_pesos(_copiar_pesos(_pieza(cuerpo, nombre, bm, "foot_l", material, 0.05), botas), {"ball_l": "foot_l", "ball_r": "foot_r"})


def _copiar_pesos(objeto, origen):
    """Los pesos del esqueleto de cada vértice, copiados de lo más cercano de
    "origen" (para que una pieza agregada se doble con la prenda de abajo)."""
    objeto.vertex_groups.clear()
    transferir = objeto.modifiers.new("Pesos", "DATA_TRANSFER")
    transferir.object = origen
    transferir.use_vert_data = True
    transferir.data_types_verts = {"VGROUP_WEIGHTS"}
    transferir.vert_mapping = "POLYINTERP_NEAREST"
    with bpy.context.temp_override(object=objeto, active_object=objeto):
        bpy.ops.object.datalayout_transfer(modifier=transferir.name)
        bpy.ops.object.modifier_move_to_index(modifier=transferir.name, index=0)
        bpy.ops.object.modifier_apply(modifier=transferir.name)
    return objeto


def _sin_brazos(objeto):
    """Las correas de la mochila heredan de la prenda pesos del brazo y del
    cuello: el brazo arrastraba el tramo de debajo de la axila (se cruzaba por
    delante del brazo) y girar la cabeza torcía la cinta sobre el trapecio. Ese
    peso pasa a la clavícula de su lado y al pecho."""
    _pasar_pesos(objeto, {"upperarm_l": "clavicle_l", "upperarm_r": "clavicle_r", "neck_01": "spine_03"})


def _pasar_pesos(objeto, pasar):
    """Suma el peso de cada hueso de "pasar" al de su destino y borra el grupo."""
    grupos = objeto.vertex_groups
    for origen, destino in pasar.items():
        if origen not in grupos:
            continue
        de = grupos[origen]
        a = grupos.get(destino) or grupos.new(name=destino)
        pesos = [(v.index, g.weight) for v in objeto.data.vertices for g in v.groups if g.group == de.index and g.weight > 0]
        for i, peso in pesos:
            a.add([i], peso, "ADD")
        grupos.remove(de)


def _correas_mochila(cuerpo, separacion=0.105, largo=0.3):
    """Las correas de la mochila: desde arriba del hombro bajan por el pecho,
    apoyadas sobre la remera (o la piel), y abajo doblan por el costado hacia
    la espalda (por debajo del brazo), donde se engancha la mochila. Llevan una
    hebilla a la altura del pecho y se doblan con la prenda del torso."""
    torso = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("shirt" in o.name or "tank" in o.name))
    esqueleto = cuerpo.find_armature()
    cuello = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
    puntos = [torso.matrix_world @ v.co for v in torso.data.vertices] + [p for p in _posiciones(cuerpo) if p.z < cuello]
    bm = bmesh.new()
    hebillas = bmesh.new()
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
        if len(camino) < 3:
            raise RuntimeError("correas de mochila: no hay puntos del torso en x=%.3f" % x0)
        zs = np.array([p.z for p in camino])
        curva = np.polyfit(zs, [p.y for p in camino], 2)
        for p in camino:
            p.y = float(np.polyval(curva, p.z)) - 0.004
        # Abajo: rodea el costado hacia atrás siguiendo el contorno del torso.
        z0 = camino[0].z
        # Solo la prenda del torso: en pose A los brazos pasan a esta altura.
        capa = [torso.matrix_world @ v.co for v in torso.data.vertices]
        capa = [p for p in capa if abs(p.z - z0) < 0.015 and abs(p.x) < 0.22]
        centro = sum(capa, start=Vector()) / len(capa)
        centro.z = z0
        inicio = np.arctan2(camino[0].y - centro.y, camino[0].x - centro.x)
        vuelta = []
        for grados in range(12, 72, 12):
            t = inicio + lado * np.radians(grados)  # hacia el costado de su lado y atrás
            direccion = Vector((np.cos(t), np.sin(t), 0))
            cerca = [p for p in capa if (Vector((p.x - centro.x, p.y - centro.y, 0)).normalized() - direccion).length < 0.25]
            if not cerca:
                continue
            r = max(Vector((p.x - centro.x, p.y - centro.y, 0)).length for p in cerca) + 0.008
            vuelta.append(Vector((centro.x, centro.y, z0 - 0.018 * len(vuelta))) + direccion * r)
        camino = list(reversed(vuelta)) + camino
        # Termina en la esquina de abajo de la bolsa (ver _mochila: 13 cm detrás
        # y 10 cm arriba del hueso del pecho; la bolsa mide unos 40 cm de alto).
        bolsa = bpy.data.objects[cuerpo.name + ".mochila_lona"]
        caja = [bolsa.matrix_world @ Vector(c) for c in bolsa.bound_box]
        anclaje = Vector((lado * 0.12, min(p.y for p in caja) + 0.03, min(p.z for p in caja) + 0.05))
        camino.insert(0, (camino[0] + anclaje) / 2 + Vector((0, 0, -0.01)))
        camino.insert(0, anclaje)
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
        n_hombro = len(hombro)
        camino += hombro
        # Sin esquinas: donde la cinta pasa del pecho a la vuelta por el costado
        # quedaba un codo en ángulo recto.
        for _ in range(4):
            camino = [camino[0]] + [(camino[i - 1] + camino[i] * 2 + camino[i + 1]) / 4 for i in range(1, len(camino) - 1)] + [camino[-1]]
        # Cinta de 4 cm: el ancho va de costado respecto del avance y de "afuera"
        # (afuera es arriba sobre el hombro y hacia el lado contrario al torso el resto).
        bordes = []
        for i, p in enumerate(camino):
            avance = (camino[min(i + 1, len(camino) - 1)] - camino[max(i - 1, 0)]).normalized()
            afuera = Vector((0, 0, 1)) if i >= len(camino) - n_hombro else Vector((p.x - centro.x, p.y - centro.y, 0)).normalized()
            ancho = avance.cross(afuera).normalized() * 0.02
            bordes.append((bm.verts.new(p - ancho), bm.verts.new(p + ancho)))
        for (a, b), (c, d) in zip(bordes, bordes[1:]):
            bm.faces.new((a, b, d, c))
        # Hebilla a mitad del pecho.
        pecho = camino[len(vuelta):len(camino) - n_hombro]
        medio = pecho[len(pecho) // 2]
        _caja(hebillas, medio + Vector((0, -0.006, 0)), 0.048, 0.03, 0.006, bisel=0.002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.004)
    _sin_brazos(_copiar_pesos(_pieza(cuerpo, "hebillas_mochila", hebillas, "spine_03", _material_pbr("metal_gastado", metal=True), 0.1), torso))
    if PERSONAJES[cuerpo.name.lower()].get("correas_cuero"):
        material = _material_pbr("cuero_cinturon")
    else:
        material = _material_pbr("cinta_nylon", tono=(0.55, 0.5, 0.42))
    _sin_brazos(_copiar_pesos(_pieza(cuerpo, "correas_mochila", bm, "spine_03", material, 0.2), torso))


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


def _relieve_detalle(objeto, pack, capa):
    """El normal map de la tela del pack sobre la prenda, con la UV "capa" (a
    escala real), sumado al relieve propio de la prenda. En el juego lo hace
    modelo_humano.gd; acá es para que los renders de control lo muestren."""
    material = objeto.data.materials[0]
    arbol = material.node_tree
    bsdf = next(n for n in arbol.nodes if n.type == "BSDF_PRINCIPLED")
    imagen = next(n.image for n in pack.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and "_normal" in n.image.name)
    uv = arbol.nodes.new("ShaderNodeUVMap")
    uv.uv_map = capa
    textura = arbol.nodes.new("ShaderNodeTexImage")
    textura.image = imagen
    arbol.links.new(uv.outputs["UV"], textura.inputs["Vector"])
    normal = arbol.nodes.new("ShaderNodeNormalMap")
    normal.name = "detalle"  # _tenir apaga los otros relieves, no este
    normal.uv_map = capa
    normal.inputs["Strength"].default_value = 0.6
    arbol.links.new(textura.outputs["Color"], normal.inputs["Color"])
    # El nodo Normal Map no acepta otro normal de entrada (no se encadenan):
    # en Blender se ve solo el detalle y el relieve de MakeHuman queda guardado
    # para volver a conectarlo al exportar (en el juego el detalle lo agrega
    # modelo_humano.gd con la segunda UV; si se exportara este, iría estirado
    # sobre la primera UV y encima duplicado).
    material["normal_previo"] = bsdf.inputs["Normal"].links[0].from_node.name if bsdf.inputs["Normal"].is_linked else ""
    arbol.links.new(normal.outputs["Normal"], bsdf.inputs["Normal"])
    # Tela mate; cuero algo brillante (el 0,7 parejo de MakeHuman dejaba
    # todo plástico).
    es_cuero = any(k in objeto.name for k in ("boots", "gloves"))
    bsdf.inputs["Roughness"].default_value = 0.55 if es_cuero else 0.85


def _uv_detalle(cuerpo):
    """Segunda UV ("detalle") a escala real en cada prenda, proyectada desde
    los seis lados (como las piezas nuevas), y el normal map de su textura."""
    for objeto in [o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and o.type == "MESH"]:
        clave = next((k for k in DETALLE if k in objeto.name), None)
        if clave is None:
            continue
        textura, baldosa = DETALLE[clave]
        pack = _material_pbr(textura)  # deja <textura>_normal.png en TENIDAS
        malla = objeto.data
        capa = malla.uv_layers.new(name="detalle")
        _relieve_detalle(objeto, pack, "detalle")
        mundo = objeto.matrix_world
        for cara in malla.polygons:
            n = mundo.to_3x3() @ cara.normal
            eje = max(range(3), key=lambda i: abs(n[i]))
            a, b = [i for i in range(3) if i != eje]
            for indice in cara.loop_indices:
                co = mundo @ malla.vertices[malla.loops[indice].vertex_index].co
                capa.data[indice].uv = (co[a] / baldosa, co[b] / baldosa)
