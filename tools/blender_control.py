"""Renders de control de los personajes en Blender, siempre con la misma cámara
y la misma luz, para comparar entre versiones:

    exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_control.py").read())
    crear("nicolas"); control("nicolas", "/ruta/de/salida", "v1")

Deja <quien>_<etiqueta>_{frente,perfil,espalda,cabeza_frente,cabeza_perfil,cabeza_espalda}.png
con fondo gris neutro, cámara ortográfica y luz de estudio pareja.
"""

import math
import os

exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_mpfb.py").read(), globals())

VISTAS = {"frente": (0.0, -1.0), "perfil": (1.0, 0.0), "espalda": (0.0, 1.0)}


def _estudio():
    """Cámara ortográfica, tres luces de área y mundo gris (se rehacen cada vez)."""
    escena = bpy.context.scene
    for nombre in ("Control.camara", "Control.principal", "Control.relleno", "Control.contra"):
        if nombre in bpy.data.objects:
            bpy.data.objects.remove(bpy.data.objects[nombre])
    datos = bpy.data.cameras.new("Control.camara")
    datos.type = "ORTHO"
    camara = bpy.data.objects.new("Control.camara", datos)
    escena.collection.objects.link(camara)
    escena.camera = camara
    for nombre, energia, donde in (
        ("Control.principal", 900, (-2.5, -3.0, 3.0)),
        ("Control.relleno", 350, (3.0, -2.0, 1.5)),
        ("Control.contra", 600, (1.0, 3.5, 3.0)),
    ):
        luz = bpy.data.lights.new(nombre, "AREA")
        luz.energy = energia
        luz.size = 2.5
        objeto = bpy.data.objects.new(nombre, luz)
        escena.collection.objects.link(objeto)
        objeto.location = donde
        direccion = Vector((0, 0, 1.0)) - Vector(donde)
        objeto.rotation_euler = direccion.to_track_quat("-Z", "Y").to_euler()
    mundo = escena.world or bpy.data.worlds.new("Control")
    escena.world = mundo
    mundo.use_nodes = True
    fondo = next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND")
    fondo.inputs["Color"].default_value = (0.18, 0.18, 0.19, 1.0)
    fondo.inputs["Strength"].default_value = 0.6
    escena.render.engine = "BLENDER_EEVEE"
    escena.render.film_transparent = False
    escena.view_settings.view_transform = "AgX"
    escena.render.image_settings.file_format = "PNG"
    return camara


def control(quien, carpeta, etiqueta):
    """Cuerpo entero (frente, perfil, espalda) y cabeza en tres vistas."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    _subdividir(esqueleto)  # como llega al juego
    cabeza = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0, 0.1))
    for nombre, (x, y) in VISTAS.items():
        for plano, centro, alto, (ancho_px, alto_px) in (
            ("", Vector((0, 0, 0.92)), 2.05, (900, 1400)),
            ("cabeza_", cabeza, 0.42, (900, 900)),
        ):
            escena.render.resolution_x, escena.render.resolution_y = ancho_px, alto_px
            camara.data.ortho_scale = alto * max(1.0, ancho_px / alto_px)
            camara.location = centro + Vector((x, y, 0)) * 6
            camara.rotation_euler = (Vector((-x, -y, 0))).to_track_quat("-Z", "Y").to_euler()
            escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_{plano}{nombre}.png")
            bpy.ops.render.render(write_still=True)


ANIMACIONES = RAIZ + "assets/modelos/personajes_realistas/animaciones_humanoide.glb"
## Poses para revisar deformaciones e intersecciones: (animación, fracción del ciclo).
POSES = (("Walk_Loop", 0.25), ("Jog_Fwd_Loop", 0.25), ("Sprint_Loop", 0.25), ("Crouch_Idle_Loop", 0.5), ("Pistol_Idle_Loop", 0.5))


def _fuente():
    """El esqueleto de las animaciones de Quaternius (se importa una vez)."""
    if "Animaciones" in bpy.data.objects:
        return bpy.data.objects["Animaciones"]
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=ANIMACIONES)
    nuevos = [o for o in bpy.data.objects if o not in antes]
    fuente = next(o for o in nuevos if o.type == "ARMATURE")
    fuente.name = "Animaciones"
    for o in nuevos:
        if o is not fuente:
            o.hide_render = o.hide_viewport = True
    return fuente


def posar(quien, accion, fraccion):
    """Pone al personaje en la pose de esa animación (adaptada como en Godot:
    se alinea primero la dirección de reposo de cada hueso con la de Quaternius,
    que está en T, y después se aplica la rotación de la animación)."""
    fuente = _fuente()
    fuente.animation_data_create()
    fuente.animation_data.action = bpy.data.actions[accion]
    inicio, fin = fuente.animation_data.action.frame_range
    bpy.context.scene.frame_set(int(inicio + (fin - inicio) * fraccion))
    destino = bpy.data.objects[quien.capitalize() + ".rig"]
    huesos_fuente = {b.name.lower(): b for b in fuente.pose.bones}
    for hueso in destino.pose.bones:
        hueso.matrix_basis.identity()
    bpy.context.view_layer.update()
    raiz_f = huesos_fuente["pelvis"]
    escala = (destino.matrix_world @ destino.data.bones["pelvis"].head_local).z / (fuente.matrix_world @ raiz_f.bone.head_local).z

    def orden(hueso):
        yield hueso
        for hijo in hueso.children:
            yield from orden(hijo)

    for hueso in orden(destino.pose.bones[0] if destino.pose.bones[0].parent is None else destino.pose.bones["Root"]):
        origen = huesos_fuente.get(hueso.name.lower())
        if origen is None:
            continue
        reposo_f = (fuente.matrix_world @ origen.bone.matrix_local).to_quaternion()
        pose_f = (fuente.matrix_world @ origen.matrix).to_quaternion()
        reposo_d = destino.matrix_world @ hueso.bone.matrix_local
        # De la dirección de reposo de MPFB (A) a la de Quaternius (T).
        dir_d = reposo_d.to_3x3() @ Vector((0, 1, 0))
        dir_f = (fuente.matrix_world @ origen.bone.matrix_local).to_3x3() @ Vector((0, 1, 0))
        alinear = dir_d.rotation_difference(dir_f)
        giro = (pose_f @ reposo_f.inverted()) @ alinear @ reposo_d.to_quaternion()
        actual = destino.matrix_world @ hueso.matrix
        posicion = actual.translation
        if hueso.name == "pelvis":
            mov = (fuente.matrix_world @ origen.matrix).translation - (fuente.matrix_world @ origen.bone.matrix_local).translation
            posicion = reposo_d.translation + mov * escala
        hueso.matrix = destino.matrix_world.inverted() @ (Matrix.Translation(posicion) @ giro.to_matrix().to_4x4())
        bpy.context.view_layer.update()


def poses(quien, carpeta, etiqueta):
    """Una imagen por pose (de costado y de tres cuartos), para revisar el pelo,
    la cola, las correas y la ropa en movimiento."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    _subdividir(esqueleto)
    escena.render.resolution_x, escena.render.resolution_y = 900, 1200
    for accion, fraccion in POSES:
        posar(quien, accion, fraccion)
        for nombre, (x, y) in (("perfil", (1.0, 0.0)), ("tres_cuartos", (0.7, -0.7))):
            camara.data.ortho_scale = 2.1
            camara.location = Vector((0, 0, 0.9)) + Vector((x, y, 0)).normalized() * 6
            camara.rotation_euler = Vector((-x, -y, 0)).to_track_quat("-Z", "Y").to_euler()
            escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_{accion}_{nombre}.png")
            bpy.ops.render.render(write_still=True)
    for hueso in esqueleto.pose.bones:
        hueso.matrix_basis.identity()


## Vistas de la cara: (dirección de la cámara desde la cabeza, en planta).
## "tres_cuartos" es el ángulo del recuadro ROSTRO de la hoja de referencia
## (la cara gira hacia la derecha de la imagen: cámara del lado derecho del personaje).
VISTAS_ROSTRO = {"frente": (0.0, -1.0), "tres_cuartos": (-0.55, -0.83), "perfil": (-1.0, 0.0)}


def rostro(quien, carpeta, etiqueta, tamano=900):
    """Primer plano de la cara con cámara en perspectiva (teleobjetivo, como un
    retrato), para compararla con los recuadros ROSTRO de la referencia."""
    os.makedirs(carpeta, exist_ok=True)
    escena = bpy.context.scene
    camara = _estudio()
    camara.data.type = "PERSP"
    camara.data.lens = 85
    esqueleto = bpy.data.objects[quien.capitalize() + ".rig"]
    _subdividir(esqueleto)
    cabeza = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local
    centro = cabeza + Vector((0, 0, 0.075))
    escena.render.resolution_x = escena.render.resolution_y = tamano
    for nombre, (x, y) in VISTAS_ROSTRO.items():
        direccion = Vector((x, y, 0.05)).normalized()
        camara.location = centro + direccion * 0.9
        camara.rotation_euler = (-direccion).to_track_quat("-Z", "Y").to_euler()
        escena.render.filepath = os.path.join(carpeta, f"{quien}_{etiqueta}_rostro_{nombre}.png")
        bpy.ops.render.render(write_still=True)
