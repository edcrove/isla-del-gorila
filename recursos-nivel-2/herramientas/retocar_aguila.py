"""Convierte el águila calva bajada en un águila real: cabeza dorada y cola oscura.

Uso: python -I retocar_aguila.py <entrada.glb> <salida.glb>
Cambia solo la textura (las plumas blancas) y el modo de transparencia: el
archivo pide mezcla (BLEND) para los flecos de las plumas y en Godot eso se
dibuja en mal orden; con recorte (MASK) no.
Trabaja sobre los datos del archivo: no ejecuta nada de él.
"""
import io
import json
import struct
import sys

import numpy as np
from PIL import Image

# La cabeza ocupa esta parte de la textura (fracciones del ancho y del alto).
CABEZA = (0.08, 0.10, 0.37, 0.38)
DORADO = np.array([1.0, 0.72, 0.36]) * 0.74
PARDO = np.array([0.47, 0.35, 0.25]) * 0.62


def leer(ruta):
    datos = open(ruta, "rb").read()
    assert datos[:4] == b"glTF"
    largo = struct.unpack_from("<I", datos, 12)[0]
    doc = json.loads(datos[20:20 + largo])
    return doc, datos[20 + largo + 8:]


def retocar(textura):
    a = np.asarray(textura.convert("RGBA")).astype(np.float64)
    color = a[..., :3] / 255.0
    alto, ancho = color.shape[:2]
    maximo = color.max(axis=2)
    minimo = color.min(axis=2)
    saturacion = (maximo - minimo) / np.maximum(maximo, 1e-6)
    # Plumas blancas o crema: claras y poco saturadas. El pico, las patas y el
    # iris (amarillos, saturados) quedan como están.
    blancura = np.clip((minimo - 0.33) / 0.2, 0, 1) * np.clip((0.42 - saturacion) / 0.14, 0, 1)
    ys, xs = np.mgrid[0:alto, 0:ancho]
    x0, y0, x1, y1 = CABEZA
    en_cabeza = (xs >= x0 * ancho) & (xs <= x1 * ancho) & (ys >= y0 * alto) & (ys <= y1 * alto)
    luz = (color @ np.array([0.3, 0.59, 0.11]))[..., None]
    tinte = np.where(en_cabeza[..., None], DORADO, PARDO)
    nuevo = luz * tinte
    mezcla = blancura[..., None]
    a[..., :3] = np.clip((color * (1 - mezcla) + nuevo * mezcla) * 255.0, 0, 255)
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def main(entrada, salida):
    doc, binario = leer(entrada)
    vista_imagen = doc["images"][0]["bufferView"]
    v = doc["bufferViews"][vista_imagen]
    textura = Image.open(io.BytesIO(binario[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]))
    png = io.BytesIO()
    retocar(textura).save(png, "PNG", optimize=True)
    # Se rearma el binario vista por vista (alineado de a 4), con la imagen nueva.
    nuevo = bytearray()
    for i, vista in enumerate(doc["bufferViews"]):
        base = vista.get("byteOffset", 0)
        trozo = png.getvalue() if i == vista_imagen else binario[base:base + vista["byteLength"]]
        while len(nuevo) % 4:
            nuevo.append(0)
        vista["byteOffset"] = len(nuevo)
        vista["byteLength"] = len(trozo)
        nuevo += trozo
    while len(nuevo) % 4:
        nuevo.append(0)
    doc["buffers"][0]["byteLength"] = len(nuevo)
    doc["images"][0]["mimeType"] = "image/png"
    for material in doc["materials"]:
        if material.get("alphaMode") == "BLEND":
            material["alphaMode"] = "MASK"
            material["alphaCutoff"] = 0.5
    texto = json.dumps(doc, separators=(",", ":")).encode()
    texto += b" " * (-len(texto) % 4)
    total = 12 + 8 + len(texto) + 8 + len(nuevo)
    with open(salida, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total))
        f.write(struct.pack("<II", len(texto), 0x4E4F534A) + texto)
        f.write(struct.pack("<II", len(nuevo), 0x004E4942) + bytes(nuevo))
    print(salida, total, "bytes")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
