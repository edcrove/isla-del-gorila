"""Acerca el yeti B a la referencia sin Blender: textura (pelaje crema, piel gris oscura) y proporciones.

Uso: python -I retocar_yeti.py <entrada.glb> <salida.glb> <carpeta_de_scripts> [lado_textura] [solo_textura]
Trabaja sobre los datos del archivo: no ejecuta nada de él.
"""
import io
import json
import struct
import sys

sys.path.insert(0, sys.argv[3])
import numpy as np
from PIL import Image
from scipy import ndimage

import dibujar_glb as d

LADO = int(sys.argv[4]) if len(sys.argv) > 4 else 2048
SOLO_TEXTURA = len(sys.argv) > 5 and sys.argv[5] == "solo_textura"


def escalon(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def ruido(p, frec, semilla):
    """Ruido de valores en 3D, entre 0 y 1."""
    q = p * np.asarray(frec)
    i = np.floor(q).astype(np.int64)
    f = q - i
    f = f * f * (3 - 2 * f)

    def azar(dx, dy, dz):
        n = (i[..., 0] + dx) * 374761393 + (i[..., 1] + dy) * 668265263 + (i[..., 2] + dz) * 2147483647 + semilla * 144665
        n = (n ^ (n >> 13)) * 1274126177
        n = n ^ (n >> 16)
        return (n & 0xFFFF) / 65535.0

    x0 = azar(0, 0, 0) * (1 - f[..., 0]) + azar(1, 0, 0) * f[..., 0]
    x1 = azar(0, 1, 0) * (1 - f[..., 0]) + azar(1, 1, 0) * f[..., 0]
    x2 = azar(0, 0, 1) * (1 - f[..., 0]) + azar(1, 0, 1) * f[..., 0]
    x3 = azar(0, 1, 1) * (1 - f[..., 0]) + azar(1, 1, 1) * f[..., 0]
    y0 = x0 * (1 - f[..., 1]) + x1 * f[..., 1]
    y1 = x2 * (1 - f[..., 1]) + x3 * f[..., 1]
    return y0 * (1 - f[..., 2]) + y1 * f[..., 2]


# ---------- lectura ----------
doc, binario = d.leer_glb(sys.argv[1])
binario = bytearray(binario)


def matriz_de_la_malla():
    def bajar(i, madre):
        nodo = doc["nodes"][i]
        m = madre @ d.matriz_nodo(nodo)
        if "mesh" in nodo:
            return m
        for h in nodo.get("children", []):
            r = bajar(h, m)
            if r is not None:
                return r
        return None

    for raiz in doc["scenes"][doc.get("scene", 0)]["nodes"]:
        r = bajar(raiz, np.eye(4))
        if r is not None:
            return r


M = matriz_de_la_malla()
prim = doc["meshes"][0]["primitives"][0]
pos_local = d.accesor(doc, bytes(binario), prim["attributes"]["POSITION"]).copy()
uv = d.accesor(doc, bytes(binario), prim["attributes"]["TEXCOORD_0"]).copy()
idx = d.accesor(doc, bytes(binario), prim["indices"]).reshape(-1, 3).astype(np.int64)
pos = (np.c_[pos_local, np.ones(len(pos_local))] @ M.T)[:, :3]

# ---------- textura: posición 3D de cada punto de la textura ----------
mapa = np.zeros((LADO, LADO, 3))
cubierto = np.zeros((LADO, LADO), dtype=bool)
ux, uy = (uv[:, 0] % 1.0) * LADO, (uv[:, 1] % 1.0) * LADO
for (a, b, c) in idx:
    x0, x1, x2, y0, y1, y2 = ux[a], ux[b], ux[c], uy[a], uy[b], uy[c]
    area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
    if area == 0:
        continue
    xa, xb = max(int(min(x0, x1, x2)) - 1, 0), min(int(max(x0, x1, x2)) + 1, LADO - 1)
    ya, yb = max(int(min(y0, y1, y2)) - 1, 0), min(int(max(y0, y1, y2)) + 1, LADO - 1)
    gx, gy = np.meshgrid(np.arange(xa, xb + 1) + 0.5, np.arange(ya, yb + 1) + 0.5)
    w0 = ((x1 - gx) * (y2 - gy) - (x2 - gx) * (y1 - gy)) / area
    w1 = ((x2 - gx) * (y0 - gy) - (x0 - gx) * (y2 - gy)) / area
    w2 = 1 - w0 - w1
    dentro = (w0 >= -0.02) & (w1 >= -0.02) & (w2 >= -0.02)
    if not dentro.any():
        continue
    punto = w0[..., None] * pos[a] + w1[..., None] * pos[b] + w2[..., None] * pos[c]
    mapa[ya:yb + 1, xa:xb + 1][dentro] = punto[dentro]
    cubierto[ya:yb + 1, xa:xb + 1][dentro] = True
_, cerca = ndimage.distance_transform_edt(~cubierto, return_indices=True)
mapa = mapa[cerca[0], cerca[1]]
print("textura cubierta por la malla: %.0f%%" % (100 * cubierto.mean()))

original = d.imagen(doc, bytes(binario), doc["textures"][doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"])
rgb = np.asarray(original.resize((LADO, LADO), Image.LANCZOS), dtype=np.float64) / 255.0
r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
luz = 0.299 * r + 0.587 * g + 0.114 * b
X, Y, Z = mapa[..., 0], mapa[..., 1], mapa[..., 2]

# Zonas del cuerpo donde hay piel a la vista (cara, manos, pies)
cabeza = escalon(0.60, 0.68, Y) * escalon(0.34, 0.26, np.abs(X))
manos = escalon(0.10, -0.02, Y) * escalon(0.42, 0.50, np.abs(X))
pies = escalon(-0.76, -0.84, Y)
zona_piel = np.clip(cabeza + manos + pies, 0, 1)
azulado = escalon(0.05, 0.14, b - r)
piel = zona_piel * azulado
naranja = escalon(0.12, 0.25, r - b) * cabeza

# Pelaje: crema, con mechones que caen (ruido estirado en vertical)
mecha = 0.6 * ruido(mapa, (75, 7, 75), 1) + 0.4 * ruido(mapa, (150, 13, 150), 2)
mechon = ruido(mapa, (11, 4, 11), 3)
sombra = np.clip((luz - 0.45) / 0.45, 0, 1)
frente = escalon(0.02, 0.12, Z) * escalon(0.42, 0.30, np.abs(X)) * escalon(-0.30, -0.15, Y) * escalon(0.55, 0.42, Y)
sombra = np.maximum(sombra, 0.6 * frente)           # tapa tetillas y ombligo pintados
valor = (0.66 + 0.34 * sombra) * (0.78 + 0.22 * mecha) * (0.88 + 0.12 * mechon)
crema = np.array([0.95, 0.93, 0.88])
hueco = np.array([0.55, 0.58, 0.64])                 # entre mechones, gris frío
pelo = crema * valor[..., None]
pelo = pelo + (hueco - pelo) * (0.45 * (1 - valor))[..., None]

# Piel: gris carbón, conserva el relieve pintado
gris = (0.10 + 0.34 * np.clip(luz, 0, 1) ** 1.2)
cuero = gris[..., None] * np.array([1.0, 0.97, 0.95])
# Ojos y boca: se apaga el naranja brillante
apagado = (0.30 * luz)[..., None] * np.array([1.0, 0.72, 0.55]) + 0.04

nuevo = pelo + (cuero - pelo) * piel[..., None]
nuevo = nuevo + (apagado - nuevo) * naranja[..., None]
textura = Image.fromarray((np.clip(nuevo, 0, 1) * 255).astype(np.uint8))

# ---------- proporciones ----------
def deformar(p):
    q = p.copy()
    x, y, z = p[:, 0], p[:, 1], p[:, 2]
    lado = np.sign(x)
    # 1. brazos más largos y gruesos, desde el hombro
    borde = 0.42 - 0.09 * escalon(0.0, 0.2, y)       # el brazo empieza más afuera a la altura del muslo
    brazo = escalon(borde, borde + 0.10, np.abs(x)) * escalon(0.72, 0.45, y) * escalon(-0.52, -0.45, y)
    hombro = np.stack([lado * 0.40, np.full_like(x, 0.48), np.full_like(x, -0.06)], axis=1)
    q = q + (hombro + (q - hombro) * 1.24 - q) * brazo[:, None]
    # 2. piernas más cortas, desde la entrepierna
    pierna = (1 - brazo) * escalon(-0.28, -0.38, y)
    q[:, 1] = q[:, 1] + ((-0.33 + (q[:, 1] + 0.33) * 0.80) - q[:, 1]) * pierna
    # 3. pecho, hombros y espalda más anchos
    bulto = 1 + 0.13 * escalon(0.05, 0.45, y) * escalon(0.85, 0.55, y)
    q[:, 0] *= bulto
    q[:, 2] = -0.06 + (q[:, 2] + 0.06) * bulto
    # 4. cabeza algo más grande y con cresta arriba y atrás
    testa = escalon(0.66, 0.80, y) * escalon(0.34, 0.22, np.abs(x))
    centro = np.array([0.0, 0.74, 0.08])
    q = q + (centro + (q - centro) * 1.10 - q) * testa[:, None]
    q[:, 1] += 0.07 * escalon(0.80, 0.97, y) * escalon(0.28, 0.0, z) * testa
    return q


pos2 = pos if SOLO_TEXTURA else deformar(pos)
pos2 = pos2 - np.array([0, pos2[:, 1].min() - pos[:, 1].min(), 0])   # los pies quedan donde estaban

# normales lisas, soldando los vértices repetidos en las costuras
_, soldado = np.unique(np.round(pos_local, 5), axis=0, return_inverse=True)
soldado = soldado.reshape(-1)
cara = np.cross(pos2[idx[:, 1]] - pos2[idx[:, 0]], pos2[idx[:, 2]] - pos2[idx[:, 0]])
suma = np.zeros((soldado.max() + 1, 3))
for k in range(3):
    np.add.at(suma, soldado[idx[:, k]], cara)
normal = suma[soldado]
normal /= np.maximum(np.linalg.norm(normal, axis=1, keepdims=True), 1e-12)

inversa = np.linalg.inv(M)
pos2_local = (np.c_[pos2, np.ones(len(pos2))] @ inversa.T)[:, :3]
normal_local = normal @ M[:3, :3]
normal_local /= np.maximum(np.linalg.norm(normal_local, axis=1, keepdims=True), 1e-12)


def escribir(i_accesor, datos):
    a = doc["accessors"][i_accesor]
    vista = doc["bufferViews"][a["bufferView"]]
    assert a["componentType"] == 5126 and vista.get("byteStride", 12) == 12
    base = vista.get("byteOffset", 0) + a.get("byteOffset", 0)
    crudo = datos.astype("<f4").tobytes()
    binario[base:base + len(crudo)] = crudo
    if "min" in a:
        a["min"] = [float(v) for v in datos.astype("<f4").min(axis=0)]
        a["max"] = [float(v) for v in datos.astype("<f4").max(axis=0)]


escribir(prim["attributes"]["POSITION"], pos2_local)
escribir(prim["attributes"]["NORMAL"], normal_local)

# ---------- se rearma el binario con la textura nueva ----------
memoria = io.BytesIO()
textura.save(memoria, "JPEG", quality=92)
i_imagen = doc["textures"][doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]
vista_imagen = doc["images"][i_imagen]["bufferView"]
doc["images"][i_imagen]["mimeType"] = "image/jpeg"
nuevo_bin = bytearray()
for i, vista in enumerate(doc["bufferViews"]):
    base = vista.get("byteOffset", 0)
    trozo = memoria.getvalue() if i == vista_imagen else bytes(binario[base:base + vista["byteLength"]])
    while len(nuevo_bin) % 4:
        nuevo_bin.append(0)
    vista["byteOffset"] = len(nuevo_bin)
    vista["byteLength"] = len(trozo)
    nuevo_bin += trozo
while len(nuevo_bin) % 4:
    nuevo_bin.append(0)
doc["buffers"][0]["byteLength"] = len(nuevo_bin)
texto = json.dumps(doc, separators=(",", ":")).encode()
texto += b" " * (-len(texto) % 4)
with open(sys.argv[2], "wb") as f:
    f.write(struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(texto) + 8 + len(nuevo_bin)))
    f.write(struct.pack("<II", len(texto), 0x4E4F534A) + texto)
    f.write(struct.pack("<II", len(nuevo_bin), 0x004E4942) + bytes(nuevo_bin))
alto0 = pos[:, 1].max() - pos[:, 1].min()
alto1 = pos2[:, 1].max() - pos2[:, 1].min()
print("alto %.2f -> %.2f | ancho %.2f -> %.2f | manos a y=%.2f -> %.2f" % (
    alto0, alto1, np.ptp(pos[:, 0]), np.ptp(pos2[:, 0]),
    pos[np.abs(pos[:, 0]) > 0.55][:, 1].min(), pos2[np.abs(pos2[:, 0]) > 0.6][:, 1].min()))
print("escrito", sys.argv[2])
