"""Copia árboles y plantas del "3TD Tropical Environment Pack" (CC0) al juego.

Uso: python3 tools/importar_selva_3td.py <carpeta game/art/shapes del pack>
Después: godot --headless --script res://tools/dds_a_png.gd

El importador Collada de Godot no lee estos .dae (exportados de 3ds Max), así que
acá se pasan a .obj + .mtl: solo el nivel de detalle más alto, con Y para arriba,
en metros y apoyado en el piso. Las texturas se copian al lado del modelo.
"""
import math
import os
import shutil
import sys
import xml.etree.ElementTree as ET

DESTINO = os.path.join(os.path.dirname(__file__), "..", "assets", "modelos", "selva")
NS = {"c": "http://www.collada.org/2005/11/COLLADASchema"}

MODELOS = {
    "ceiba": "trees/CiabaTree_01/CiabaTree_01.dae",
    "cecropia": "trees/Cecropia/CecropiaTree01.DAE",
    "copal": "trees/CopalTree/CopalTree01.DAE",
    "palmera_1": "trees/Palms/Palm01.DAE",
    "palmera_2": "trees/Palms/Palm02.DAE",
    "palmera_3": "trees/Palms/Palm03.dae",
    "palmera_reina": "trees/QueensPalm/QueensPalm01.DAE",
    "palmera_playa": "trees/BeachPalm/BeachPalm01.DAE",
    "banano_1": "trees/Banana/Banana01.DAE",
    "banano_2": "trees/Banana/Banana02.DAE",
    "oreja_elefante": "Plants/ElephantEar/ElephantEar.DAE",
    "filodendro": "Plants/Phila01/Phila01.DAE",
    "helecho_tropical": "Plants/TropicFern/TropicFern01.DAE",
    "bambu": "Plants/Bamboo01/Bamboo01.DAE",
    "nido_de_ave": "Plants/BirdsNest/BirdNestPlant01.DAE",
}


def buscar_textura(carpeta, nombre):
    """El archivo de la carpeta que corresponde a 'nombre' (sin importar mayúsculas)."""
    base = os.path.splitext(nombre)[0].lower()
    archivos = {f.lower(): f for f in os.listdir(carpeta)}
    for extension in (os.path.splitext(nombre)[1].lower(), ".png", ".jpg", ".dds"):
        if base + extension in archivos:
            return archivos[base + extension]
    return None


def numeros(texto):
    return [float(x) for x in texto.split()]


def multiplicar(a, b):
    return [sum(a[f * 4 + k] * b[k * 4 + c] for k in range(4)) for f in range(4) for c in range(4)]


def matriz_nodo(nodo):
    m = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    for hijo in nodo:
        etiqueta = hijo.tag.split("}")[1]
        if etiqueta == "matrix":
            m = multiplicar(m, numeros(hijo.text))
        elif etiqueta == "translate":
            x, y, z = numeros(hijo.text)
            m = multiplicar(m, [1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z, 0, 0, 0, 1])
        elif etiqueta == "scale":
            x, y, z = numeros(hijo.text)
            m = multiplicar(m, [x, 0, 0, 0, 0, y, 0, 0, 0, 0, z, 0, 0, 0, 0, 1])
        elif etiqueta == "rotate":
            m = multiplicar(m, rotacion(*numeros(hijo.text)))
    return m


def rotacion(x, y, z, grados):
    largo = math.sqrt(x * x + y * y + z * z) or 1.0
    x, y, z = x / largo, y / largo, z / largo
    c, s = math.cos(math.radians(grados)), math.sin(math.radians(grados))
    t = 1 - c
    return [
        t * x * x + c, t * x * y - s * z, t * x * z + s * y, 0,
        t * x * y + s * z, t * y * y + c, t * y * z - s * x, 0,
        t * x * z - s * y, t * y * z + s * x, t * z * z + c, 0,
        0, 0, 0, 1,
    ]


def instancias(nodo, matriz, salida):
    for hijo in nodo.findall("c:node", NS):
        m = multiplicar(matriz, matriz_nodo(hijo))
        for instancia in hijo.findall("c:instance_geometry", NS):
            salida.append((instancia, m))
        instancias(hijo, m, salida)


def texturas_por_simbolo(raiz, instancia):
    """symbol del material -> nombre de la imagen que usa."""
    imagenes = {im.get("id"): os.path.basename(im.find("c:init_from", NS).text.replace("\\", "/"))
                for im in raiz.findall(".//c:image", NS)}
    efectos = {}
    for efecto in raiz.findall(".//c:effect", NS):
        superficies = {p.get("sid"): p.find(".//c:init_from", NS)
                       for p in efecto.findall(".//c:newparam", NS) if p.find("c:surface", NS) is not None}
        muestreos = {p.get("sid"): p.find(".//c:source", NS)
                     for p in efecto.findall(".//c:newparam", NS) if p.find("c:sampler2D", NS) is not None}
        difusa = efecto.find(".//c:diffuse/c:texture", NS)
        if difusa is None:
            continue
        muestreo = muestreos.get(difusa.get("texture"))
        superficie = superficies.get(muestreo.text) if muestreo is not None else None
        imagen = superficie.text if superficie is not None else difusa.get("texture")
        efectos["#" + efecto.get("id")] = imagenes.get(imagen)
    materiales = {"#" + m.get("id"): efectos.get(m.find("c:instance_effect", NS).get("url"))
                  for m in raiz.findall(".//c:material", NS)}
    return {im.get("symbol"): materiales.get(im.get("target"))
            for im in instancia.findall(".//c:instance_material", NS)}


def leer_fuente(malla, url):
    fuente = malla.find(f"c:source[@id='{url[1:]}']", NS)
    if fuente is None:  # VERTEX apunta a <vertices>, que apunta a la fuente real.
        vertices = malla.find(f"c:vertices[@id='{url[1:]}']", NS)
        return leer_fuente(malla, vertices.find("c:input[@semantic='POSITION']", NS).get("source"))
    datos = numeros(fuente.find("c:float_array", NS).text)
    paso = int(fuente.find(".//c:accessor", NS).get("stride"))
    return [datos[i:i + paso] for i in range(0, len(datos), paso)]


def convertir(archivo, salida, nombre):
    raiz = ET.parse(archivo).getroot()
    unidad = raiz.find(".//c:unit", NS)
    escala = float(unidad.get("meter")) if unidad is not None else 1.0
    lista = []
    for escena in raiz.findall(".//c:visual_scene", NS):
        instancias(escena, [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], lista)
    geometrias = {g.get("id"): g for g in raiz.findall(".//c:geometry", NS)}

    def triangulos(instancia):
        g = geometrias[instancia.get("url")[1:]]
        return sum(int(p.get("count")) for p in g.find("c:mesh", NS) if p.tag.endswith(("triangles", "polylist")))

    lista = [x for x in lista if "collision" not in x[0].get("url").lower()]
    instancia, matriz = max(lista, key=lambda x: triangulos(x[0]))
    texturas = texturas_por_simbolo(raiz, instancia)
    malla = geometrias[instancia.get("url")[1:]].find("c:mesh", NS)

    posiciones, normales, uvs, caras = [], [], [], []  # caras: (material, [(v, vt, vn)...])
    for prim in malla:
        tipo = prim.tag.split("}")[1]
        if tipo not in ("triangles", "polylist"):
            continue
        entradas = prim.findall("c:input", NS)
        paso = max(int(e.get("offset")) for e in entradas) + 1
        partes = {}
        for e in entradas:
            semantica = e.get("semantic")
            if semantica == "TEXCOORD" and "map1" not in e.get("source") and "TEXCOORD" in partes:
                continue
            partes[semantica] = (int(e.get("offset")), leer_fuente(malla, e.get("source")))
        indices = [int(x) for x in prim.find("c:p", NS).text.split()]
        cantidades = ([int(x) for x in prim.find("c:vcount", NS).text.split()]
                      if tipo == "polylist" else [3] * int(prim.get("count")))
        base_v, base_n, base_t = len(posiciones), len(normales), len(uvs)
        posiciones += partes["VERTEX"][1]
        if "NORMAL" in partes:
            normales += partes["NORMAL"][1]
        if "TEXCOORD" in partes:
            uvs += partes["TEXCOORD"][1]
        cursor = 0
        for cantidad in cantidades:
            esquinas = []
            for k in range(cantidad):
                i = (cursor + k) * paso
                v = indices[i + partes["VERTEX"][0]] + base_v
                n = indices[i + partes["NORMAL"][0]] + base_n if "NORMAL" in partes else None
                t = indices[i + partes["TEXCOORD"][0]] + base_t if "TEXCOORD" in partes else None
                esquinas.append((v, t, n))
            for k in range(1, cantidad - 1):
                caras.append((prim.get("material"), [esquinas[0], esquinas[k], esquinas[k + 1]]))
            cursor += cantidad

    def transformar(p, w):
        x = matriz[0] * p[0] + matriz[1] * p[1] + matriz[2] * p[2] + matriz[3] * w
        y = matriz[4] * p[0] + matriz[5] * p[1] + matriz[6] * p[2] + matriz[7] * w
        z = matriz[8] * p[0] + matriz[9] * p[1] + matriz[10] * p[2] + matriz[11] * w
        return [x, z, -y]  # Z arriba -> Y arriba

    posiciones = [[c * escala for c in transformar(p, 1)] for p in posiciones]
    normales = [transformar(n, 0) for n in normales]
    normales = [[c / (math.sqrt(sum(k * k for k in n)) or 1.0) for c in n] for n in normales]
    usados = sorted({v for _, esquinas in caras for v, _, _ in esquinas})
    minimo_y = min(posiciones[i][1] for i in usados)
    centro_x = sum(posiciones[i][0] for i in usados) / len(usados)
    centro_z = sum(posiciones[i][2] for i in usados) / len(usados)
    posiciones = [[p[0] - centro_x, p[1] - minimo_y, p[2] - centro_z] for p in posiciones]

    carpeta = os.path.dirname(archivo)
    with open(os.path.join(salida, nombre + ".mtl"), "w") as mtl:
        for simbolo in sorted({m for m, _ in caras}):
            mtl.write(f"newmtl {simbolo}\nKd 1 1 1\n")
            pedido = texturas.get(simbolo)
            encontrado = buscar_textura(carpeta, pedido) if pedido else None
            if encontrado:
                shutil.copy(os.path.join(carpeta, encontrado), os.path.join(salida, encontrado))
                mtl.write(f"map_Kd {encontrado}\n")
                normal = buscar_textura(carpeta, os.path.splitext(encontrado)[0] + "_NRM.png")
                if normal:
                    shutil.copy(os.path.join(carpeta, normal), os.path.join(salida, normal))
                    mtl.write(f"map_bump {normal}\n")
            else:
                print(f"  {nombre}: sin textura para {simbolo} ({pedido})")
            mtl.write("\n")

    with open(os.path.join(salida, nombre + ".obj"), "w") as obj:
        obj.write(f"mtllib {nombre}.mtl\n")
        for p in posiciones:
            obj.write("v %.4f %.4f %.4f\n" % tuple(p))
        for t in uvs:
            obj.write("vt %.5f %.5f\n" % (t[0], t[1]))
        for n in normales:
            obj.write("vn %.4f %.4f %.4f\n" % tuple(n))
        actual = None
        for material, esquinas in caras:
            if material != actual:
                obj.write(f"usemtl {material}\n")
                actual = material
            obj.write("f " + " ".join(
                f"{v + 1}/{'' if t is None else t + 1}/{'' if n is None else n + 1}" for v, t, n in esquinas
            ) + "\n")
    alto = max(posiciones[i][1] for i in usados)
    print(f"modelo {nombre}: {len(caras)} triángulos, {alto:.1f} m de alto")


def main():
    origen = sys.argv[1]
    for nombre, relativo in MODELOS.items():
        salida = os.path.join(DESTINO, nombre)
        os.makedirs(salida, exist_ok=True)
        convertir(os.path.join(origen, relativo), salida, nombre)


if __name__ == "__main__":
    main()
