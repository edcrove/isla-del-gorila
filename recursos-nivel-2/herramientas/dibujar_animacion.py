"""Dibuja cuadros de una animación de un .glb, sin Godot ni Blender.

Uso: python -I dibujar_animacion.py <modelo.glb> <salida.png> <animacion> [cuadros] [angulo] [alto_px]
Sin <animacion> (o con "?") lista las que trae. Usa dibujar_glb.py, que está al lado.
"""
import copy
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from PIL import Image

import dibujar_glb as base


def _mezclar(a, b, f, es_giro):
    if not es_giro:
        return a + (b - a) * f
    if float(a @ b) < 0:
        b = -b
    q = a + (b - a) * f
    return q / np.linalg.norm(q)


def posar(doc, binario, animacion, t):
    """Copia del documento con los nodos en la pose de la animación en el segundo t."""
    doc = copy.deepcopy(doc)
    for canal in animacion["channels"]:
        nodo = doc["nodes"][canal["target"]["node"]]
        parte = canal["target"]["path"]
        if parte not in ("translation", "rotation", "scale"):
            continue
        muestra = animacion["samplers"][canal["sampler"]]
        tiempos = base.accesor(doc, binario, muestra["input"]).reshape(-1)
        valores = base.accesor(doc, binario, muestra["output"]).astype(np.float64)
        if muestra.get("interpolation") == "CUBICSPLINE":
            valores = valores.reshape(len(tiempos), 3, -1)[:, 1]
        else:
            valores = valores.reshape(len(tiempos), -1)
        if "matrix" in nodo:
            del nodo["matrix"]
        i = int(np.searchsorted(tiempos, t, side="right")) - 1
        if i < 0:
            valor = valores[0]
        elif i >= len(tiempos) - 1 or muestra.get("interpolation") == "STEP":
            valor = valores[min(i, len(tiempos) - 1)]
        else:
            f = (t - tiempos[i]) / max(tiempos[i + 1] - tiempos[i], 1e-9)
            valor = _mezclar(valores[i], valores[i + 1], f, parte == "rotation")
        nodo[parte] = [float(v) for v in valor]
    return doc


def cuadros(ruta, nombre, cantidad=6, angulo=90, alto=420):
    doc, binario = base.leer_glb(ruta)
    animacion = next(a for a in doc["animations"] if a.get("name") == nombre)
    dura = max(float(base.accesor(doc, binario, m["input"]).max()) for m in animacion["samplers"])
    poses = [base.mallas(posar(doc, binario, animacion, dura * k / cantidad), binario) for k in range(cantidad)]
    texturas = {}
    for (_, _, _, im) in poses[0]:
        if im is not None and im not in texturas:
            texturas[im] = np.asarray(base.imagen_con_alfa(doc, binario, im), dtype=np.float64)
    # La misma caja para todos los cuadros: así se ve cuánto se mueve.
    todo = np.concatenate([p for pose in poses for (p, _, _, _) in pose])
    caja = (todo.min(axis=0), todo.max(axis=0))
    fotos = [base.dibujar(pose, texturas, angulo, alto, caja) for pose in poses]
    hoja = Image.new("RGB", (sum(f.width for f in fotos), alto), (58, 62, 70))
    x = 0
    for f in fotos:
        hoja.paste(f, (x, 0))
        x += f.width
    return hoja, dura


if __name__ == "__main__":
    if len(sys.argv) < 4 or sys.argv[3] == "?":
        doc, _ = base.leer_glb(sys.argv[1])
        print([a.get("name") for a in doc.get("animations", [])])
        sys.exit(0)
    cantidad = int(sys.argv[4]) if len(sys.argv) > 4 else 6
    angulo = float(sys.argv[5]) if len(sys.argv) > 5 else 90
    alto = int(sys.argv[6]) if len(sys.argv) > 6 else 420
    hoja, dura = cuadros(sys.argv[1], sys.argv[3], cantidad, angulo, alto)
    hoja.save(sys.argv[2])
    print(sys.argv[3], "dura %.2f s" % dura, "->", sys.argv[2], hoja.size)
