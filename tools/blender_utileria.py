"""Utilería de los personajes armada por código en Blender (sin assets externos):
la escopeta de dos caños. Es un prop de videojuego, sin mecanismo.

En Blender (con tools/blender_mpfb.py al lado, que da los materiales del pack):
    exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_utileria.py").read())
    escopeta()

Sale assets/modelos/armas/escopeta_dos_canos.gltf. En Godot mira hacia -Z, arriba
es +Y y el origen es la empuñadura (donde la agarra la mano derecha).
"""

exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_mpfb.py").read(), globals())

ARMAS = RAIZ + "assets/modelos/armas/"


def _objeto(nombre, bm, material, baldosa):
    """Objeto con la malla y UV a escala real: "v" sigue el largo del arma (la
    veta de la madera corre a lo largo) y "u" el otro eje de la cara."""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    uv = bm.loops.layers.uv.verify()
    for cara in bm.faces:
        n = cara.normal
        otro = 0 if abs(n.x) < abs(n.y) else 1
        for bucle in cara.loops:
            co = bucle.vert.co
            bucle[uv].uv = (co[otro] / baldosa, co.z / baldosa)
    malla = bpy.data.meshes.new(nombre)
    bm.to_mesh(malla)
    bm.free()
    # Los costados, suaves; las tapas de las puntas (miran a lo largo del arma), planas.
    for cara in malla.polygons:
        cara.use_smooth = abs(cara.normal.z) < 0.9
    objeto = bpy.data.objects.new(nombre, malla)
    bpy.context.scene.collection.objects.link(objeto)
    malla.materials.append(material)
    return objeto


def _material_madera(tamano=1024):
    """Madera de nogal lustrada: veta generada (anillos ondulados a lo largo de
    "v" y fibras finas), con su rugosidad y relieve."""
    if "madera_culata" in bpy.data.materials:
        return bpy.data.materials["madera_culata"]
    azar = np.random.default_rng(5)

    def suave(a, pasos, d):
        for _ in range(pasos):
            a = (a + np.roll(a, d, 0) + np.roll(a, -d, 0) + np.roll(a, d, 1) + np.roll(a, -d, 1)) / 5
        return a

    u = np.linspace(0, 1, tamano, endpoint=False)[None, :]
    onda = suave(azar.random((tamano, tamano)).astype(np.float32), 8, 24)
    onda = (onda - onda.mean()) / (onda.std() + 1e-6)
    anillos = 0.5 + 0.5 * np.sin(2 * np.pi * (u * 14 + 0.35 * onda))
    fibras = suave(np.repeat(azar.random((1, tamano)), tamano, 0).astype(np.float32), 1, 1)
    fibras = fibras * 0.6 + suave(azar.random((tamano, tamano)).astype(np.float32), 1, 1) * 0.4
    t = np.clip(anillos ** 1.6 * 0.75 + fibras * 0.35, 0, 1)
    oscuro, claro = np.array((0.16, 0.07, 0.03)), np.array((0.38, 0.19, 0.08))
    color = np.ones((tamano, tamano, 4), dtype=np.float32)
    color[..., :3] = oscuro + (claro - oscuro) * t[..., None]
    rugosidad = np.ones_like(color)
    rugosidad[..., :3] = (0.38 + 0.2 * (1 - t))[..., None]
    dx = (np.roll(t, -1, 1) - np.roll(t, 1, 1)) * 0.6
    dy = (np.roll(t, -1, 0) - np.roll(t, 1, 0)) * 0.6
    n = np.dstack([-dx, -dy, np.ones_like(t)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    normal = np.ones_like(color)
    normal[..., :3] = n * 0.5 + 0.5

    material = bpy.data.materials.new("madera_culata")
    material.use_nodes = True
    nodos = material.node_tree
    bsdf = next(nd for nd in nodos.nodes if nd.type == "BSDF_PRINCIPLED")
    for nombre, px, entrada in (("diff", color, "Base Color"), ("rough", rugosidad, "Roughness"), ("normal", normal, None)):
        imagen = bpy.data.images.new("madera_culata_" + nombre, tamano, tamano)
        imagen.pixels = px.ravel()
        imagen.filepath_raw = ARMAS + "texturas/madera_culata_" + nombre + ".png"
        imagen.file_format = "PNG"
        imagen.save()
        nodo = nodos.nodes.new("ShaderNodeTexImage")
        nodo.image = imagen
        if nombre != "diff":
            imagen.colorspace_settings.name = "Non-Color"
        if entrada:
            nodos.links.new(nodo.outputs["Color"], bsdf.inputs[entrada])
        else:
            mapa = nodos.nodes.new("ShaderNodeNormalMap")
            nodos.links.new(nodo.outputs["Color"], mapa.inputs["Color"])
            nodos.links.new(mapa.outputs["Normal"], bsdf.inputs["Normal"])
    return material


def escopeta():
    """Escopeta de dos caños yuxtapuestos, de 82 cm (como la del juego):
    culata y guardamanos de madera, báscula y caños de acero gastado."""
    _limpiar()
    metal = _material_pbr("metal_gastado", metal=True)
    madera = _material_madera()
    # Culata: de la empuñadura (z = 0) hacia atrás (+z), bajando hasta la cantonera.
    bm = bmesh.new()
    _loft(bm, [
        (-0.03, 0, 0.000, 0.017, 0.020), (0.00, 0, -0.004, 0.016, 0.019), (0.05, 0, -0.012, 0.018, 0.025),
        (0.12, 0, -0.024, 0.020, 0.037), (0.20, 0, -0.034, 0.021, 0.048), (0.27, 0, -0.041, 0.022, 0.057),
        (0.29, 0, -0.042, 0.021, 0.056),
    ], n=20, redondez=3.0)
    # Guardamanos, debajo de los caños.
    _loft(bm, [(-0.15, 0, 0.013, 0.021, 0.012), (-0.25, 0, 0.014, 0.021, 0.012), (-0.33, 0, 0.016, 0.019, 0.010)], n=16, redondez=3.0)
    culata = _objeto("culata", bm, madera, 0.25)
    # Báscula, caños (con la banda de arriba), martillos y guardamonte.
    bm = bmesh.new()
    _loft(bm, [(-0.03, 0, 0.010, 0.023, 0.024), (-0.13, 0, 0.018, 0.023, 0.022)], n=16, redondez=6.0)
    for x in (-0.0118, 0.0118):
        _loft(bm, [(-0.12, x, 0.030, 0.0118, 0.0118), (-0.53, x, 0.030, 0.0112, 0.0112)], n=20, redondez=2.0)
    _loft(bm, [(-0.13, 0, 0.041, 0.004, 0.003), (-0.53, 0, 0.041, 0.004, 0.003)], n=8, redondez=4.0)
    for x in (-0.009, 0.009):
        _loft(bm, [(-0.01, x, 0.030, 0.003, 0.004), (-0.035, x, 0.042, 0.003, 0.004)], n=8, redondez=4.0)
    arco = [Vector((0, -0.012 - 0.022 * np.sin(t), -0.075 + 0.05 * (t / np.pi))) for t in np.linspace(0, np.pi, 10)]
    _tubo(bm, arco, 0.0025)
    _loft(bm, [(-0.05, 0, -0.008, 0.0025, 0.004), (-0.045, 0, -0.026, 0.0025, 0.004)], n=8, redondez=4.0)
    acero = _objeto("acero", bm, metal, 0.1)
    bpy.ops.object.select_all(action="DESELECT")
    for o in (culata, acero):
        # Modelada con Y arriba y -Z adelante (como en Godot); el exportador
        # pasa Z de Blender a Y: se la para antes.
        o.rotation_euler.x = np.pi / 2
        o.select_set(True)
    bpy.context.view_layer.objects.active = acero
    bpy.ops.object.transform_apply(rotation=True)
    bpy.ops.export_scene.gltf(
        filepath=ARMAS + "escopeta_dos_canos.gltf", export_format="GLTF_SEPARATE", export_texture_dir="texturas",
        use_selection=True, export_apply=True, export_animations=False,
    )
