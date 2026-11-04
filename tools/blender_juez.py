"""Juez de la cara: arma a Valentina (o a Nicolás) con cambios de targets y le pone un
puntaje contra la hoja, en un Blender sin ventana. Sirve para comparar
búsquedas en paralelo (varios agentes, cada uno con su Blender y su raíz):

    ISLA_RAIZ=/copia/del/proyecto blender -b --python tools/blender_juez.py -- cambios.json salida/ [nicolas]

"cambios.json": {target: valor} sobre PERSONAJES[quien]["detalles"]
(0 lo saca; "-" sin cambios; "@opcion": valor cambia otra opción, como
"@escala_cabeza"). Escribe salida/puntaje.json, hoja.png (ROSTRO |
3/4 | frente | perfil) y superpuesta.png (alineada por los ojos). crear()
escribe texturas en ISLA_RAIZ: con varias búsquedas a la vez, cada una
necesita su copia de assets/modelos/personajes_realistas (y enlaces a
arte-concepto y assets/texturas).

Desde otro script: exec(open(".../tools/blender_juez.py").read(), globals())
sin "--" en la línea de comandos solo define construir(), puntaje() y hoja().
"""

import contextlib
import io
import json
import os
import sys

import addon_utils
import bpy

# Sin ventana, MPFB no queda activo solo (y las preferencias no se guardan).
bpy.context.preferences.use_preferences_save = False
addon_utils.enable("bl_ext.user_default.mpfb", default_set=True)
exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_comparar.py").read(), globals())


def aplicar_cambios(cambios, quien="valentina"):
    """Targets sobre "detalles"; una clave con "@" adelante cambia otra opción
    del personaje (por ejemplo "@escala_cabeza" o "@ceja_pintada")."""
    detalles = PERSONAJES[quien]["detalles"]
    for target, valor in cambios.items():
        if target.startswith("@"):
            PERSONAJES[quien][target[1:]] = valor
        elif valor == 0:
            detalles.pop(target, None)
        else:
            detalles[target] = valor


def construir(cambios=None, quien="valentina"):
    if cambios:
        aplicar_cambios(cambios, quien)
    with contextlib.redirect_stdout(io.StringIO()):
        crear(quien)
    for objeto in [o for o in bpy.data.objects if o.name.startswith("Icosphere")]:
        bpy.data.objects.remove(objeto)


def puntaje(quien="valentina"):
    """Puntaje común (mm, menos es mejor): promedio cuadrático del error del
    perfil (comparar_perfil, girando solo lo de inclinacion_libre) y del ROSTRO (comparar_rostro, a
    0,545 mm por píxel)."""
    _, perfil, error_perfil = comparar_perfil(quien, inclinacion_libre(quien))
    giro, elevacion, rostro, error_rostro = comparar_rostro(quien)
    return {
        "total_mm": round(((error_perfil ** 2 + (error_rostro * 0.545) ** 2) / 2) ** 0.5, 3),
        "perfil_mm": round(error_perfil, 3), "rostro_px": round(error_rostro, 3), "camara_rostro": [giro, elevacion],
        "perfil": {k: round(float(v), 2) for k, v in perfil.items()},
        "rostro": {k: [round(float(x), 1), round(float(y), 1)] for k, (x, y) in rostro.items()},
    }


def hoja(ruta, variantes, recorte, quien="valentina", tamano=360):
    """Una fila por variante ({target: valor} en vivo; {} = como está): ROSTRO | 3/4 | frente | perfil."""
    variantes_cara(quien, ruta, variantes, recorte, vistas=("tres_cuartos", "frente", "perfil"),
                   tamano=tamano, distancia=0.85, alto=0.0)


if "--" in sys.argv:
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    entrada, salida = argumentos[:2]
    quien = argumentos[2] if len(argumentos) > 2 else "valentina"
    os.makedirs(salida, exist_ok=True)
    cambios = json.load(open(entrada)) if entrada != "-" else {}
    construir(cambios, quien)
    resultado = dict(puntaje(quien), cambios=cambios)
    json.dump(resultado, open(os.path.join(salida, "puntaje.json"), "w"), indent=1)
    recorte = recorte_rostro(quien, os.path.join(salida, "rostro.png"))
    hoja(os.path.join(salida, "hoja.png"), [{}], recorte, quien)
    ojos = (REFERENCIAS[quien]["rostro"]["ojo_d"], REFERENCIAS[quien]["rostro"]["ojo_i"])
    superponer_rostro(quien, os.path.join(salida, "superpuesta.png"), recorte, ojos, *resultado["camara_rostro"])
    print("PUNTAJE", json.dumps({k: resultado[k] for k in ("total_mm", "perfil_mm", "rostro_px")}))
