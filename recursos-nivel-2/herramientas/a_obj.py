"""Pasa un .glb a .zip con OBJ + MTL + JPG (lo que acepta Mixamo). Uso: python -I a_obj.py <scripts> <glb> <salida.zip>"""
import io, sys, zipfile
sys.path.insert(0, sys.argv[1])
import numpy as np
import dibujar_glb as d
doc, binario = d.leer_glb(sys.argv[2])
p, uv, idx, im = d.mallas(doc, binario)[0]
lineas = ["mtllib yeti.mtl", "o yeti", "usemtl pelaje"]
lineas += ["v %.5f %.5f %.5f" % tuple(v) for v in p]
lineas += ["vt %.5f %.5f" % (u, 1 - v) for u, v in uv]
lineas += ["f %d/%d %d/%d %d/%d" % (a + 1, a + 1, b + 1, b + 1, c + 1, c + 1) for a, b, c in idx]
jpg = io.BytesIO()
d.imagen(doc, binario, im).save(jpg, "JPEG", quality=92)
with zipfile.ZipFile(sys.argv[3], "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("yeti.obj", "\n".join(lineas) + "\n")
    z.writestr("yeti.mtl", "newmtl pelaje\nKd 1 1 1\nmap_Kd yeti.jpg\n")
    z.writestr("yeti.jpg", jpg.getvalue())
print(len(p), "vertices,", len(idx), "caras ->", sys.argv[3])
