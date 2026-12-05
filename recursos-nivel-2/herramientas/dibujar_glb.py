"""Dibuja un .glb sin Godot ni Blender: vistas ortográficas con textura y luz simple.

Uso: python -I dibujar_glb.py <modelo.glb> <salida.png> [alto_px] [textura_alternativa.png]
Solo lee datos (json + binario); no ejecuta nada del archivo.
"""
import io
import json
import struct
import sys

import numpy as np
from PIL import Image

TIPOS = {5120: "i1", 5121: "u1", 5122: "<i2", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
COMPONENTES = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def leer_glb(ruta):
    datos = open(ruta, "rb").read()
    assert datos[:4] == b"glTF"
    pos = 12
    doc, binario = None, b""
    while pos < len(datos):
        largo, tipo = struct.unpack_from("<II", datos, pos)
        trozo = datos[pos + 8:pos + 8 + largo]
        if tipo == 0x4E4F534A:
            doc = json.loads(trozo)
        elif tipo == 0x004E4942:
            binario = trozo
        pos += 8 + largo
    return doc, binario


def accesor(doc, binario, i):
    a = doc["accessors"][i]
    vista = doc["bufferViews"][a["bufferView"]]
    n = COMPONENTES[a["type"]]
    dt = np.dtype(TIPOS[a["componentType"]])
    base = vista.get("byteOffset", 0) + a.get("byteOffset", 0)
    paso = vista.get("byteStride", 0) or dt.itemsize * n
    cuenta = a["count"]
    if paso == dt.itemsize * n:
        arr = np.frombuffer(binario, dt, cuenta * n, base).reshape(cuenta, n)
    else:
        arr = np.stack([np.frombuffer(binario, dt, n, base + k * paso) for k in range(cuenta)])
    arr = arr.astype(np.float64) if a["componentType"] == 5126 else arr
    if a.get("normalized") and a["componentType"] != 5126:
        arr = arr.astype(np.float64) / np.iinfo(dt).max
    return arr


def matriz_nodo(nodo):
    if "matrix" in nodo:
        return np.array(nodo["matrix"], dtype=np.float64).reshape(4, 4).T
    m = np.eye(4)
    if "scale" in nodo:
        m = np.diag(list(nodo["scale"]) + [1.0]) @ m
    if "rotation" in nodo:
        x, y, z, w = nodo["rotation"]
        r = np.array([
            [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 0],
            [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 0],
            [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y), 0],
            [0, 0, 0, 1]])
        m = r @ m
    if "translation" in nodo:
        t = np.eye(4)
        t[:3, 3] = nodo["translation"]
        m = t @ m
    return m


def mallas(doc, binario):
    """Devuelve una lista de (posiciones, uvs, indices, indice_de_imagen) en espacio de mundo."""
    salida = []

    # Matriz de mundo de cada nodo, para poder poner las mallas con esqueleto en su pose de reposo.
    mundo = {}

    def medir(i, madre):
        mundo[i] = madre @ matriz_nodo(doc["nodes"][i])
        for h in doc["nodes"][i].get("children", []):
            medir(h, mundo[i])

    for raiz in doc["scenes"][doc.get("scene", 0)]["nodes"]:
        medir(raiz, np.eye(4))

    def con_esqueleto(p, at, skin):
        """Una malla con esqueleto no usa la matriz de su nodo: cada vértice sigue a sus huesos."""
        huesos = skin["joints"]
        inversas = accesor(doc, binario, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1) \
            if "inverseBindMatrices" in skin else np.tile(np.eye(4), (len(huesos), 1, 1))
        de_hueso = np.array([mundo[h] @ inversas[k] for k, h in enumerate(huesos)])
        cuales = accesor(doc, binario, at["JOINTS_0"]).astype(np.int64)
        pesos = accesor(doc, binario, at["WEIGHTS_0"]).astype(np.float64)
        pesos /= np.maximum(pesos.sum(axis=1, keepdims=True), 1e-9)
        p4 = np.c_[p, np.ones(len(p))]
        salida_p = np.zeros((len(p), 3))
        for k in range(4):
            salida_p += pesos[:, k:k + 1] * np.einsum("nij,nj->ni", de_hueso[cuales[:, k]], p4)[:, :3]
        return salida_p

    def bajar(i, madre):
        nodo = doc["nodes"][i]
        m = madre @ matriz_nodo(nodo)
        if "mesh" in nodo:
            for prim in doc["meshes"][nodo["mesh"]]["primitives"]:
                at = prim["attributes"]
                p = accesor(doc, binario, at["POSITION"])
                if "skin" in nodo and "JOINTS_0" in at:
                    p = con_esqueleto(p, at, doc["skins"][nodo["skin"]])
                else:
                    p = (np.c_[p, np.ones(len(p))] @ m.T)[:, :3]
                uv = accesor(doc, binario, at["TEXCOORD_0"]) if "TEXCOORD_0" in at else np.zeros((len(p), 2))
                idx = accesor(doc, binario, prim["indices"]).reshape(-1, 3).astype(np.int64) \
                    if "indices" in prim else np.arange(len(p)).reshape(-1, 3)
                imagen = None
                mat = doc["materials"][prim["material"]] if "material" in prim else {}
                tex = mat.get("pbrMetallicRoughness", {}).get("baseColorTexture")
                if tex is not None:
                    imagen = doc["textures"][tex["index"]].get("source")
                salida.append((p, uv, idx, imagen))
        for h in nodo.get("children", []):
            bajar(h, m)

    escena = doc["scenes"][doc.get("scene", 0)]
    for raiz in escena["nodes"]:
        bajar(raiz, np.eye(4))
    return salida


def imagen(doc, binario, i):
    vista = doc["bufferViews"][doc["images"][i]["bufferView"]]
    base = vista.get("byteOffset", 0)
    return Image.open(io.BytesIO(binario[base:base + vista["byteLength"]])).convert("RGB")


def imagen_con_alfa(doc, binario, i):
    """Como imagen(), pero con la transparencia: lo transparente no se dibuja (pelo, plumas)."""
    vista = doc["bufferViews"][doc["images"][i]["bufferView"]]
    base = vista.get("byteOffset", 0)
    return Image.open(io.BytesIO(binario[base:base + vista["byteLength"]])).convert("RGBA")


def dibujar(piezas, texturas, angulo, alto, caja, fondo=(58, 62, 70)):
    """Vista ortográfica girando el modelo `angulo` grados sobre el eje vertical."""
    minimo, maximo = caja
    centro = (minimo + maximo) / 2
    radio = float(np.linalg.norm((maximo - minimo)[[0, 2]])) / 2
    altura = float(maximo[1] - minimo[1])
    escala = (alto * 0.92) / altura
    ancho = int(2 * radio * escala + alto * 0.08)
    lienzo = np.empty((alto, ancho, 3), dtype=np.float64)
    lienzo[:] = fondo
    fondo_z = np.full((alto, ancho), -1e9)
    a = np.radians(angulo)
    giro = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    luz = np.array([0.35, 0.55, 0.76])
    luz /= np.linalg.norm(luz)
    for (p, uv, idx, im) in piezas:
        q = (p - centro) @ giro.T
        sx = q[:, 0] * escala + ancho / 2
        sy = alto / 2 - q[:, 1] * escala
        sz = q[:, 2]
        tex = texturas.get(im)
        th, tw = (tex.shape[0], tex.shape[1]) if tex is not None else (1, 1)
        tri = q[idx]
        normal = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
        largo = np.linalg.norm(normal, axis=1)
        largo[largo == 0] = 1
        normal /= largo[:, None]
        for k in range(len(idx)):
            i0, i1, i2 = idx[k]
            x0, x1, x2 = sx[i0], sx[i1], sx[i2]
            y0, y1, y2 = sy[i0], sy[i1], sy[i2]
            area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
            if area == 0:
                continue
            xa, xb = max(int(min(x0, x1, x2)), 0), min(int(max(x0, x1, x2)) + 1, ancho - 1)
            ya, yb = max(int(min(y0, y1, y2)), 0), min(int(max(y0, y1, y2)) + 1, alto - 1)
            if xa > xb or ya > yb:
                continue
            gx, gy = np.meshgrid(np.arange(xa, xb + 1) + 0.5, np.arange(ya, yb + 1) + 0.5)
            w0 = ((x1 - gx) * (y2 - gy) - (x2 - gx) * (y1 - gy)) / area
            w1 = ((x2 - gx) * (y0 - gy) - (x0 - gx) * (y2 - gy)) / area
            w2 = 1 - w0 - w1
            dentro = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
            if not dentro.any():
                continue
            z = w0 * sz[i0] + w1 * sz[i1] + w2 * sz[i2]
            zona = fondo_z[ya:yb + 1, xa:xb + 1]
            gana = dentro & (z > zona)
            if not gana.any():
                continue
            if tex is not None:
                u = w0 * uv[i0, 0] + w1 * uv[i1, 0] + w2 * uv[i2, 0]
                v = w0 * uv[i0, 1] + w1 * uv[i1, 1] + w2 * uv[i2, 1]
                px = np.clip((u % 1.0) * tw, 0, tw - 1).astype(int)
                py = np.clip((v % 1.0) * th, 0, th - 1).astype(int)
                color = tex[py, px][..., :3]
                if tex.shape[2] == 4:
                    gana = gana & (tex[py, px][..., 3] > 90)
                    if not gana.any():
                        continue
            else:
                color = np.full(gx.shape + (3,), 190.0)
            brillo = 0.38 + 0.72 * abs(float(normal[k] @ luz))
            zona[gana] = z[gana]
            lienzo[ya:yb + 1, xa:xb + 1][gana] = np.clip(color[gana] * brillo, 0, 255)
    return Image.fromarray(lienzo.astype(np.uint8))


def vistas(ruta, alto=700, textura_alt=None, angulos=(0, 40, 90, 180)):
    doc, binario = leer_glb(ruta)
    piezas = mallas(doc, binario)
    texturas = {}
    for (_, _, _, im) in piezas:
        if im is not None and im not in texturas:
            t = Image.open(textura_alt).convert("RGB") if textura_alt else imagen_con_alfa(doc, binario, im)
            texturas[im] = np.asarray(t, dtype=np.float64)
    todo = np.concatenate([p for (p, _, _, _) in piezas])
    caja = (todo.min(axis=0), todo.max(axis=0))
    fotos = [dibujar(piezas, texturas, a, alto, caja) for a in angulos]
    hoja = Image.new("RGB", (sum(f.width for f in fotos), alto), (58, 62, 70))
    x = 0
    for f in fotos:
        hoja.paste(f, (x, 0))
        x += f.width
    return hoja, caja


if __name__ == "__main__":
    alto = int(sys.argv[3]) if len(sys.argv) > 3 else 700
    alt = sys.argv[4] if len(sys.argv) > 4 else None
    hoja, caja = vistas(sys.argv[1], alto, alt)
    hoja.save(sys.argv[2])
    print("caja", np.round(caja[0], 3), np.round(caja[1], 3), "->", sys.argv[2], hoja.size)
