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
        # ropa o animación): 1,73 m, fibrosa (poca grasa, mucho músculo) y
        # reloj de arena, medida sobre la hoja de referencia (vistas FRENTE,
        # LADO y ESPALDA a la misma altura). Las medidas de "medidas" (cm, sin
        # ropa, en reposo) se comprueban con medidas("valentina") y se ajustan
        # con ajustar_medidas("valentina") de blender_control.py.
        # (Con weight 0.52 y muscle 0.68, cintura 73 y brazo 30, como pedía la
        # primera hoja de diseño, quedaba más ancha y maciza que la referencia,
        # y con firmness 0.52 el busto caía en vez de quedar alto y redondo.)
        "macro": {
            "gender": 0.0, "age": 0.5, "muscle": 0.85, "weight": 0.44, "proportions": 0.45,
            # (Con cupsize 0.75 el busto quedaba chico al lado de DETALLE SUPERIOR.)
            # (Fase 9: con la cabeza en 1.0 y el cuello más corto medía 170,4 con 0.583.)
            # (Forma en arcilla, vuelta 1: con el cuello más corto medía 171,4 con 0.601.)
            # (Forma vuelta 3: con el cuello de nuevo más largo, 174,5 con 0.611.)
            # Cuerpo 1 (contra referencia-cuerpo-valentina-gris.png, medido con .medir/medir_cuerpo.py):
            # busto menos profundo de perfil (0,177 de la altura contra 0,159) con cupsize 0.9 y
            # volumen_busto 0.09. (Con cupsize 0.8 y volumen 0.08 el busto quedaba chico: 0,110
            # adelante contra 0,121.) La altura queda en 0.6: con 0.555 la cara cambiaba (la
            # proyección de la nariz bajaba de 0,23 a 0,20 y la de los labios de 0,11 a 0,08, porque
            # las formas propias de la cara van en metros); mide 176 cm.
            "height": 0.6, "cupsize": 0.9, "firmness": 1.0,
            "race": {"caucasian": 0.75, "asian": 0.1, "african": 0.15},
        },
        # Busto–cintura–cadera 100–66–104: la cintura medida en la hoja (0,14 de
        # la altura de ancho en la vista ESPALDA); busto, glúteos, muslos y
        # brazos de la referencia corporal (en bikini): curvas grandes y
        # músculo marcado sobre poca grasa.
        "medidas": {
            # Cuerpo 1: hombros, muslo, pantorrilla y entrepierna medidos sobre la forma que coincide
            # con referencia-cuerpo-valentina-gris.png (antes 37,5, 58, 34,5 y 80,5: piernas finas,
            # hombros anchos y altos y torso largo).
            # (Altura: 176 desde el cuerpo 1 y 177 desde el cuerpo 2, con el cuello más largo; ver "height".)
            "altura": 177, "hombros_biacromial": 36.4, "busto": 100, "bajo_busto": 75, "cintura": 66,
            "cadera": 106, "brazo": 31, "muslo": 63, "pantorrilla": 41.5, "entrepierna": 86,
        },
        # Como en la referencia: espalda en V hacia una cintura fina, vientre
        # plano, glúteos altos y redondos, busto alto, deltoides redondeados y
        # tríceps visibles, labios carnosos y pómulos.
        "detalles": {
            # Los measure-* son los que llevan el cuerpo a "medidas"
            # (ajustar_medidas, por mínimos cuadrados sobre la malla real).
            # (El bajo busto no se ajusta: el pliegue cambia con la forma del
            # busto, la medida salta y el ajuste divergía; queda en ~75.)
            # (El busto ya no se achica a 100 cm: con measure-bust-circ-decr
            # 0.17 se veía chico y cónico al lado de DETALLE SUPERIOR.)
            "measure-waist-circ-incr": 0.078, "measure-hips-circ-incr": 0.262,
            # (Con upperarm-circ-decr 0.269 y upperarm-fat-decr 1.0, el brazo
            # caía de 38 a 26 cm de contorno entre el bíceps y el codo: se veía
            # una parte finita, antinatural. Con 0.1 y 0.6 queda en 33-30.)
            # (Fase 9: sin achicar los hombros, measure-shoulder-dist-decr 0.082 los dejaba angostos.)
            "measure-upperarm-circ-decr": 0.1,
            # Cuerpo 1: muslos y gemelos más gruesos (de frente medían 0,093 y 0,060 de la altura
            # contra 0,103 y 0,072; de perfil el muslo 0,097 contra 0,122), hombros más angostos y
            # bajos con el cuello más largo (medio ancho 0,133 contra 0,124; la línea de hombros a
            # 0,152 de la altura contra 0,172), piernas y brazos más largos (torso 0,374 contra 0,346).
            # (Antes thigh-circ-decr 0.644, calf-circ-decr 0.525 y upperleg-height 0.055. Con
            # lowerleg-muscle 1.0 el gemelo de perfil medía 0,088 contra 0,076.)
            "measure-thigh-circ-incr": 0.4,
            # (Cuello: 0.8 desde el cuerpo 2, la línea de hombros a 0,164 contra 0,172; con 1.0 medía
            # 0,048 contra 0,042 y la cabeza se inclinaba hacia atrás. El
            # torso más corto con napetowaist: 0,352 contra 0,346; antes 0,374.)
            "measure-upperleg-height-incr": 0.45, "measure-shoulder-dist-decr": 0.6, "measure-neck-height-incr": 0.8,
            "measure-napetowaist-dist-decr": 0.6,
            "measure-upperarm-length-incr": 0.35, "measure-lowerarm-length-incr": 0.35,
            # Volumen arriba: busto alto y lleno como en la referencia (con 0.4
            # se veía caído, con el volumen abajo).
            # (Cuerpo 1: trans-up 0.6, era 1.0: el busto quedaba a 0,246 de la altura contra 0,266.)
            "breast-trans-up": 0.6, "breast-volume-vert-up": 0.9,
            # Pechos redondos y más juntos, como en DETALLE SUPERIOR: los de
            # MakeHuman eran cónicos, separados y apuntaban hacia afuera. (Con
            # point-decr 0.7 y nipple 0.6 todavía se veían en punta de 3/4.)
            # (Con dist-decr 0.5 quedaban separados: en la referencia el escote
            # entre los dos es profundo.)
            "breast-dist-decr": 1.0, "breast-point-decr": 1.0, "nipple-point-decr": 1.0,
            # Cuerpo 2: de perfil la pelvis y el torso quedaban unos 5 cm detrás del eje del
            # tobillo (busto adelante 0,110 contra 0,121; glúteos atrás 0,081 contra 0,056): cadera
            # y torso adelante. De frente el muslo se abría a la altura de la entrepierna (0,120
            # contra 0,106 a 0,58 de la altura): cadera y muslo más angostos y el muslo más profundo
            # (de perfil 0,111 contra 0,122). Panza 0.3 (era 1.0; 0.6 en el cuerpo 2): la cintura de
            # perfil medía 0,087 contra 0,101. (Con hip-trans 1.0 y torso 0.6 el busto pasaba a 0,129.)
            "hip-trans-forward": 0.8, "torso-trans-forward": 0.45, "hip-scale-horiz-decr": 0.25,
            "l-upperleg-scale-depth-incr": 0.6, "r-upperleg-scale-depth-incr": 0.6,
            "l-upperleg-scale-horiz-decr": 0.4, "r-upperleg-scale-horiz-decr": 0.4,
            "stomach-pregnant-decr": 0.3, "torso-vshape-incr": 0.25,
            # (Cuerpo 3: 0.7, era 1.0; el volumen redondo y bajo del glúteo va en _piernas.)
            "buttocks-volume-incr": 0.7, "pelvis-tone-incr": 0.6,
            "l-upperleg-muscle-incr": 1.0, "r-upperleg-muscle-incr": 1.0,
            # (Cuerpo 2: 0.6, con los gemelos en la geometría; con 0.75 el gemelo de perfil medía 0,082 contra 0,076.)
            "l-lowerleg-muscle-incr": 0.6, "r-lowerleg-muscle-incr": 0.6,
            # Brazos magros y marcados (sin la grasa, el músculo se ve).
            "l-upperarm-fat-decr": 0.6, "r-upperarm-fat-decr": 0.6,
            # (Con lowerarm-fat-decr 1.0, sin measure-wrist y con los antebrazos
            # angostados, el antebrazo se afinaba de golpe en una "cintura" sobre
            # la muñeca: 13 cm de contorno en el juego; se veía raro.)
            "l-lowerarm-fat-decr": 0.2, "r-lowerarm-fat-decr": 0.2, "measure-wrist-circ-incr": 0.6,
            "l-upperarm-muscle-incr": 1.0, "r-upperarm-muscle-incr": 1.0,
            # (Con el músculo del hombro en 1 y la V en 0.8, al bajar los brazos
            # el deltoides se plegaba en un escalón, como una hombrera.)
            # (Con 0.5, más los músculos de la geometría, los deltoides abrían los
            # hombros un 20 % más que en la referencia: espalda de fisicoculturista.)
            # (Fase 9: con 0.15 los hombros se veían angostos y poco marcados.)
            "l-upperarm-shoulder-muscle-incr": 0.2, "r-upperarm-shoulder-muscle-incr": 0.2,
            # Cuello largo y fino, como en la referencia.
            # (Fase 9: con height 0.5 y los dos decr en 0.3, en el juego el cuello
            # se veía largo y fino al lado de la referencia.)
            # (Caras en 6 vistas, vuelta 1: con horiz y circ en 0.05 el cuello se
            # veía más grueso que en referencia-caras-valentina.png.)
            # (Forma en arcilla, vuelta 1: con height-incr 0.2 y los dos decr en 0.3, en Godot
            # el cuello se veía muy largo y fino al lado de referencia-caras-valentina.png.)
            # (Forma vuelta 3: con height-decr 0.3, de frente mentón–escotadura daba 0,67 de
            # ojos–mentón contra 0,76 de la referencia; con circ y horiz 0.1 se veía grueso.)
            # (Forma vuelta 4: con horiz 0.3 y circ 0.25, en Godot el ancho del cuello daba 0,70 del
            # de la cara contra 0,79 de la referencia gris.)
            # (Vuelta 12: con 0, de frente el cuello medía 0,92 contra 0,88 y se veía grueso.)
            "neck-scale-horiz-decr": 0.15, "measure-neck-circ-decr": 0.0, "neck-back-scale-depth-decr": 0.78,
            # (Vuelta 2: de perfil el cuello se veía grueso y echado hacia adelante; con 0.6, todavía.)
            "neck-scale-depth-decr": 0.0,
            # Antebrazos finos: con lowerarm-muscle 0.6 eran un 28 % más
            # gruesos que en la referencia (vista ESPALDA). (Con scale-horiz-decr
            # 0.25, brazo 26,5 y depth-decr 0.15 se pasaron: se veían flacos.)
            # (Con 0.25 el antebrazo quedaba finito al lado del bíceps.)
            "l-lowerarm-muscle-incr": 0.5, "r-lowerarm-muscle-incr": 0.5,
            "torso-muscle-dorsi-incr": 0.5, "torso-muscle-pectoral-incr": 0.3,
            # La cara del recuadro ROSTRO: óvalo que se angosta en V hacia un
            # mentón definido, pómulos suaves, ojos almendrados grandes y
            # abiertos, cejas bajas y casi rectas, nariz recta y labios con el
            # arco marcado. Elegida entre tres búsquedas en paralelo (forma de
            # la cabeza, rasgos, ajuste numérico) con el mismo puntaje
            # (comparar_perfil y comparar_rostro de blender_comparar.py): la
            # forma de una y los rasgos de otra, 4,8 -> 3,8 mm. Una segunda
            # ronda, con los puntos de la referencia releídos en el borde de la
            # piel, la afinó con un ajuste numérico local: 3,25 -> 3,0 mm.
            # La cabeza de la referencia es ~6 % más grande respecto de la
            # altura: escala pareja en los tres ejes (solo vertical la alargaba).
            # (Con head-scale-horiz-incr 0.3 la cara se veía ancha y plana de
            # frente; con head-scale-vert 0.15–0.25, nariz 0.4 y mentón angosto
            # 0.35, demacrada y alargada.)
            # (Fase 9: con oval 0.45 y scale-vert 0.219 la cara se veía larga y
            # angosta al lado del ROSTRO.)
            # (Vuelta 4: con scale-horiz 0.15 y mentón 0.47 la cara quedaba
            # ancha abajo, casi cuadrada.)
            # (Caras en 6 vistas, vuelta 2: con scale-horiz-incr 0.05, de frente y alineada por
            # ojos y mentón, la cara era ~15 % más ancha que la referencia.)
            # (Forma en arcilla, vuelta 1: con scale-depth-incr 0.249 el cráneo se alargaba hacia
            # atrás; ahora la nuca se acorta un poco.)
            # (Forma vuelta 3: con back-scale-depth-decr 0.3, forehead-scale-vert-decr 0.9 y diamond
            # 0.3 el cráneo quedaba bajo, chato arriba, largo atrás y en punta de frente.)
            "head-oval": 0.62, "head-scale-horiz-decr": 0.4, "head-back-scale-depth-decr": 0.0,
            "head-diamond": 0.1, "forehead-temple-incr": 0.0,
            # Tercio de abajo más corto y facciones más suaves (head-age-decr),
            # y la mandíbula en V del lado lejano (invertedtriangular). (Con
            # head-age-decr 1.0 se veía aniñada; invertedtriangular 0.6 dejaba
            # el mentón en punta.)
            # (Caras en 6 vistas, vuelta 1: con age-decr 0.641 e invertedtriangular
            # 0.45 la mitad de abajo de la cara se veía ancha y redonda.)
            # (Vuelta 2: con invertedtriangular 0.55 la mandíbula seguía ancha, en escudo.)
            # (Forma en arcilla, vuelta 1: con age-decr 0.45 el cráneo era grande y la cara chica,
            # proporción de nena.)
            # (Vuelta 3: con 0.8 el mentón terminaba chico y en punta.)
            "head-invertedtriangular": 0.55,
            # La cabeza de MakeHuman mira ~9° más arriba que la de la hoja
            # (línea oreja–nasion): la cara se inclinaba, frente atrás y mentón
            # adelante. Con 1.0 ya miraba hacia abajo de frente.
            # (Forma vuelta 14: con 0.5, contra la referencia gris la cara quedaba inclinada:
            # arriba de la frente 0,10 adelante y el mentón 0,12 atrás, apoyados en el puente
            # de la nariz; el segundo juez lo leía como un hocico.)
            "head-angle-in": 0.2,
            # Sin cachetes pero no demacrada (con head-fat-decr 0.15 y
            # cheek-volume 0.4 se veía redonda y aniñada; con 1.0, huesuda).
            # (Fase 9: frente más baja; con 0.5 la línea del pelo quedaba muy atrás.)
            "head-fat-decr": 1.0, "forehead-scale-vert-decr": 0.5,
            # Cejas bajas y casi rectas, sin fruncir. (Con eyebrows-angle-up la
            # expresión era de preocupación; con angle-down 0.3, trans-down 0.6
            # y trans-forward 0.3, pesadas y enojadas.)
            # (Fase 9: con trans-down 0.45 y angle-down 0.15, junto al párpado
            # más pesado, se veía enojada.)
            # (Caras en 6 vistas, vuelta 1: con trans-down 0.25 la ceja quedaba
            # alta sobre el ojo; en la referencia está pegada al párpado.)
            # (Vuelta 2: con trans-down 0.35, bajas y rectas, en Godot daban cara de enojo.)
            # Textura 2: ceja sin ángulo, entre la forma 22 (angle-up 0.1) y la 23. (Forma 23: con
            # angle-down 0.15, en el juego el ceño era exagerado y la cara se leía masculina.)
            # Textura 3: 0.15 (era 0.28): en el juego la ceja quedaba baja, pegada al ojo.
            "eyebrows-trans-down": 0.15,
            # Hueso de la ceja y ojos más hundidos en la cuenca (en arcilla los ojos eran
            # ranuras planas, sin párpado ni arco de la ceja).
            # (Vuelta 2: con trans-forward 0.4 el hueso de la ceja era una visera y la cara se
            # leía de varón; con push 0.4/0.3 los ojos quedaban ranuras.)
            "eyebrows-trans-forward": 0.1, # (Vuelta 16: con push1 0.53 y eyefold-concave 0.5, órbitas poco hondas y párpado de arriba
            # poco marcado; con forehead-temple-incr 0.3, sienes llenas. Vuelta 15: con
            # neck-double 0.3, la garganta entraba 0,08 de más.)
            # Forma 22: párpados menos hundidos (con 1.0/0.8 de la forma 20 y el ojo 12 mm
            # atrás, de perfil el ojo era un hueco oscuro, sin párpado); el pliegue arriba del
            # párpado más marcado (eyefold-concave 1.0, eyefold-down 0.3) y el ojo un poco
            # más bajo (height2-decr) para que de frente quede almendrado y no ovalado.
            # (Con push 0.8/0.6, eyefold-down 0.4 y height2-decr 0.3 casi igual a 0.6/0.4.)
            "l-eye-push1-in": 0.6, "r-eye-push1-in": 0.6,
            "l-eye-push2-in": 0.4, "r-eye-push2-in": 0.4,
            "l-eye-height2-decr": 0.2, "r-eye-height2-decr": 0.2,
            # La frente sube casi vertical, como en el perfil de la referencia (caía hacia atrás).
            "forehead-trans-forward": 0.1,
            # Ojos almendrados grandes y abiertos, apenas más separados, como en
            # el ROSTRO. (Con eye-scale 0.5 y el párpado caído la mirada quedaba
            # fija o chica y cerrada; con trans-out 0.45 y scale 0.6, de muñeca.)
            # (Fase 9: con scale 0.5 y sin párpado, en Godot se veía blanco
            # alrededor de todo el iris, mirada fija; en el ROSTRO el párpado
            # de arriba tapa el borde del iris.)
            # (Con scale 0.4, eyefold 0.3 y height2 0.25 casi no cambiaba; con
            # trans-out 0.387 se veían separados.) Almendrados y entrecerrados.
            # (Caras en 6 vistas, vuelta 1: con scale 0.2 los ojos se veían más
            # grandes que en la referencia.)
            # (Vuelta 2: con scale-incr 0.05, trans-in 0.1 y eyefold 0.5, en Godot seguían grandes,
            # separados y con blanco alrededor del iris.)
            # (Forma vuelta 3: con scale-decr 0.1 y height2-decr 0.3, contra la referencia gris los
            # ojos eran chicos y sin párpados.)
            # (Vuelta 4: con 0.5 y sin pliegue no se leían los párpados; con eyefold-convex o
            # eyefold-up el borde del párpado se marcaba menos que con concave.)
            "l-eye-scale-incr": 0.32, "r-eye-scale-incr": 0.32, "l-eye-eyefold-concave": 1.0, "r-eye-eyefold-concave": 1.0,
            # Forma 23: sin bolsa bajo el ojo (bag-decr 0.3, era bag-incr 0.3): de perfil y en
            # 3/4 se veía un bulto entre el párpado de abajo y el pómulo que la referencia no tiene.
            # Textura 3: párpado de arriba más bajo (height1-decr 0.8): en el juego se veía blanco
            # arriba del iris, mirada fija; en la referencia el párpado tapa el borde del iris.
            # (Con eyefold-down 0.45-0.6 la apertura no cambiaba.)
            "l-eye-bag-decr": 0.3, "r-eye-bag-decr": 0.3, "l-eye-height1-decr": 0.8, "r-eye-height1-decr": 0.8, "l-eye-trans-in": 0.0, "r-eye-trans-in": 0.0,
            # (Forma en arcilla, vuelta 2: con eyefold 0.65 y height2-decr 0.6 los ojos se veían
            # como ranuras planas; en la referencia, abiertos y almendrados.)
            "l-eye-eyefold-down": 0.3, "r-eye-eyefold-down": 0.3, 
            "l-eye-corner1-up": 0.0, "r-eye-corner1-up": 0.0, "l-eye-corner2-up": 0.0, "r-eye-corner2-up": 0.0,
            # Nariz recta, la punta redondeada (más fina, se veía pellizcada).
            "nose-point-width-incr": 0.3, "nose-trans-forward": 0.0, "nose-width1-decr": 0.35,
            # (Vuelta 2: con scale-vert-decr 0.061 el tercio medio quedaba corto.)
            # (Forma en arcilla, vuelta 1: con vert 0.2 y sin depth, nariz chica y corta de perfil.)
            # (Forma en arcilla, vuelta 2: con vert 0.4 y depth 0.3, en Godot la nariz de perfil
            # quedaba grande, salida y con la punta hacia abajo.)
            # (Forma vuelta 11: con flaring-decr 0.3, sin nostrils-width y scale-vert 0.3 las
            # alas medían 0,37 contra 0,30 y la nariz 0,46 de largo contra 0,42, una vez que
            # el punto bajo la nariz se tomó en la unión con el labio.)
            # (Vuelta 13: con scale-vert 0.12, 0,38 de largo contra 0,42.)
            "nose-hump-decr": 0.5, "nose-scale-vert-incr": 0.18, "nose-point-down": 0.2, "nose-volume-decr": 0.0, "nose-flaring-incr": 1.0,
            # Forma 20 (Ed: "forma de la nariz"): de frente la punta colgaba debajo de las alas
            # y se veían las fosas como ranuras; en la referencia las alas son redondas y anchas,
            # a la altura de una punta corta y redonda. Alas abiertas (flaring-incr, antes
            # flaring-decr 0.7 y nostrils-width-decr 0.4), punta más ancha y apenas arriba; la
            # punta queda fuera de la proyección para que los targets actúen. La proyección
            # sigue en 0,22. De perfil la punta queda a 0,18 E sobre la unión con el labio
            # (referencia 0,15) y el ángulo nasolabial en 110° (referencia 100°).
            # (Con nose-point-up 1.0, base-up 0.4 y flaring-decr 1.0, de frente la punta
            # quedaba redonda pero de perfil 0,06 E más alta que la referencia, a 116°; con
            # septumangle ±0.7 o nostrils-angle ±0.6 casi no cambiaba.)
            # Forma 21: de perfil la punta más baja y redonda, como en la referencia: point-down
            # 0.25 (era point-up 0.3) deja la punta a 0,15 E sobre la unión con el labio y el
            # ángulo nasolabial en 101° (referencia 0,15 y 100°); de frente las alas siguen a la
            # altura de la punta. (Con point-up 0, 0,17 y 108°; con point-up 0.1, volume-incr
            # 0.2 y septumangle-decr 0.4, la base de la nariz se corría hacia el labio.)
            # Sin el pómulo saliente del lado lejano (con cheek-bones 0.7 el
            # contorno salía 8–15 px afuera del ROSTRO) y con el hueco de abajo
            # relleno: la cara se veía demacrada y masculina. El pómulo, apenas
            # más adentro (el contorno a la altura de los ojos todavía sale ~7 px).
            # (Forma en arcilla, vuelta 1: con inner-incr 0.479 no había hueco bajo el pómulo.)
            # (Vuelta 2: con 0.3 quedaba un hueco diagonal marcado en el 3/4.)
            "l-cheek-inner-decr": 0.0, "r-cheek-inner-decr": 0.0,
            # (Fase 9: con cheek-bones-decr 0.15 y volume 0.15, en el juego la
            # cara se veía larga y plana; la referencia tiene pómulos marcados
            # y mejillas más llenas.)
            # (Caras en 6 vistas, vuelta 1: con bones 0.3 y volume 0.27 las
            # mejillas eran más anchas que los pómulos, cara redonda abajo.)
            # (Forma vuelta 3: con bones 0.45 y sin subirlos, la mejilla era plana.)
            # Forma 20: pómulo 0.3 (era 0.6): marcaba un corte de plano del pómulo a la
            # esquina del mentón que Ed vio en la forma 19. (Con cheek-volume-decr 0.3 el
            # corte seguía; con 20 pasadas de suavizado sobre la mejilla, también.)
            "l-cheek-bones-incr": 0.3, "r-cheek-bones-incr": 0.3, "l-cheek-trans-up": 0.5, "r-cheek-trans-up": 0.5,
            "l-cheek-volume-incr": 0.0, "r-cheek-volume-incr": 0.0,
            # Labio de arriba fino con el arco marcado y el de abajo lleno, sin
            # sobresalir. (Con 0.7/0.8 de volumen se veían hinchados.) Boca más
            # angosta: alineada por los ojos con el ROSTRO, las comisuras
            # quedaban afuera.
            # (Fase 9: con el de abajo en 0.5, en Godot se veía en trompa al
            # lado del ROSTRO.)
            # (Fase 9: con el de abajo en 0.3 y sin levantar las comisuras, la
            # boca caía, con el labio de abajo pesado.)
            # (Caras en 6 vistas, vuelta 1: con upperlip-volume-incr 0.1 y el de
            # abajo en 0.15 los labios se veían más gruesos que en la referencia.)
            # (Vuelta 2: con el de abajo en +0.05, carnoso de frente.)
            # (Forma vuelta 4: con upperlip-decr 0.25 y lowerlip-decr 0.2, de frente la boca era
            # chica y fina contra la referencia gris.)
            # Forma 22: en la referencia el labio de arriba tiene volumen y el arco marcado y el
            # de abajo es lleno y redondo; acá eran dos bandas planas. Volumen en los dos, arco
            # 1.0 (era 0.8) y la boca 0.2 adelante (era 0.34) para que la proyección siga en
            # 0,11–0,12. (Con philtrum-volume-incr 0.3 y volumen 0.4/0.5 los labios salían a
            # 0,13; con trans-forward 0.15 el labio de arriba quedaba hundido bajo la nariz.)
            # Forma 23: el labio de arriba con tubérculo (middle-down 1.0), los picos más juntos
            # (cupidsbow-width-decr), más alto y lleno en el medio y fino a los costados (ext-up),
            # y las comisuras hundidas (dimples-in), como en la referencia; el de abajo queda como
            # en la forma 22. (Con lowerlip-middle-down 0.6 y ext-up 1.0 el de abajo se afinaba en
            # el medio; con middle-up 0.6 o ext-down 0.8 quedaba un rectángulo.)
            # Textura 2: menos volumen (0.2 y 0.25, eran 0.5 y 0.5) y el de arriba sin height-incr: en
            # el juego los labios se veían hinchados y eran lo primero que se veía.
            "mouth-cupidsbow-incr": 1.0, "mouth-upperlip-volume-incr": 0.2, "mouth-lowerlip-volume-incr": 0.25,
            "mouth-upperlip-middle-down": 1.0, "mouth-cupidsbow-width-decr": 0.5,
            # (Forma 23: con dimples-in 0.5 las comisuras se veían pellizcadas, con un corte hacia
            # la mejilla; los tres jueces lo marcaron como defecto.)
            "mouth-upperlip-ext-up": 0.6,
            "mouth-angles-up": 0.0,  # (vuelta 15: con 0.35, comisuras pellizcadas y hacia arriba)
            # (Forma en arcilla, vuelta 2: con scale-depth-decr 0.3 y trans-backward 0.5
            # los labios eran chatos de perfil.)
            "mouth-scale-horiz-incr": 0.91, "mouth-trans-down": 0.016,
            # El mentón detrás del labio de abajo, como en el perfil de la vista
            # LADO, y la mandíbula no tan en punta de frente (chin-bones).
            # (Con prognathism y prominent en 1.0 el mentón sobresalía 2 cm y la
            # mandíbula era cuadrada.)
            # (Vuelta 2: con prominent 0.354 el mentón quedaba hundido de perfil.)
            "chin-prominent-incr": 1.0,
            # Forma vuelta 5, rasgos medidos con --puntos: lagrimales 0,25 contra 0,32 (ojos
            # más separados), boca 0,39 contra 0,46, labio de abajo 0,13 contra 0,10, oreja
            # 0,13 alta y nasion adelantado (la nariz medía 0,07 corta).
            "l-eye-trans-out": 0.47, "r-eye-trans-out": 0.47, "mouth-lowerlip-height-decr": 0.4,
            "l-ear-scale-decr": 0.0, "r-ear-scale-decr": 0.0, "nose-greek-decr": 0.5,
            # (Vuelta 5: con cheek-volume-incr 0.05 las mejillas bajo las orejas medían 0,07
            # anchas; con forehead-trans-forward 0.4 la frente de arriba salía 0,12 y con
            # prognathism 0.25 el pliegue sobre el mentón quedaba 0,11 atrás, de perfil.)
            "l-cheek-volume-decr": 0.0, "r-cheek-volume-decr": 0.0,
            # Forma vuelta 6: el mismo ajuste minimizando la suma de cuadrados de todo
            # (contornos, desvíos, rasgos, espalda y el contorno lejano de 3/4 de
            # .medir/medir_tres_cuartos.py), sin hundir las mejillas.
            # (Con cheek-volume-decr 0.6 las mejillas medían bien de frente pero
            # quedaban hundidas, con un pliegue diagonal, y en 3/4 el contorno lejano
            # entraba; con mouth-trans-forward 0.57 la boca se veía salida de frente.)
            # Forma vuelta 5: ajuste numérico contra referencia-caras-valentina-gris.png con
            # .medir/medir_forma.py (de 9 a 2 contornos fuera de 15; ver los valores de arriba).
            # (Con head-scale-horiz-decr 0.15, forehead-temple 0.3 y orejas 0.4 sin pegar, el
            # cráneo y la cara eran 0,07–0,14 más anchos; con back-scale-depth-decr 0.5 el
            # cráneo quedaba 0,08 corto; con neck-scale-depth-decr 0.9 el cuello de perfil era
            # 0,15 fino y la garganta 0,17 atrás; con eye-scale-incr 0.6 y push 0.2/0.15 los
            # ojos sobresalían del puente de la nariz y nariz, labios y mentón medían cortos;
            # con chin-width-decr 0.3 la mandíbula sobre el mentón era angosta.)
            # (Forma 20: el mentón de frente era cuadrado y chato; con chin-width-decr 0.5 y
            # chin-bones 0.5 queda redondo, y la proyección de la quijada sostiene el ancho
            # sobre el mentón en 0,91 contra 0,89.)
            # (Vuelta 15: con neck-double 0.6, de perfil un bulto bajo la mandíbula cerca del
            # mentón. Vuelta 13: con head-square 0.25, mejillas +0,06 y la parte de abajo de
            # la cara ancha.)
            "mouth-trans-forward": 0.2, "neck-double-incr": 0.5, "head-square": 0.1,
            "nose-scale-depth-incr": 0.5, "chin-prognathism-incr": 0.85, "chin-jaw-drop-incr": 0.0,
            # (Caras en 6 vistas, vuelta 1: con chin-bones 0.5 y height-decr 0.42
            # el mentón era chico y redondo; en la referencia, definido.)
            # (Vuelta 2: con width-decr 0.65 y height-decr 0.25, mentón corto y ancho.)
            # (Con chin-bones 0.7 el ángulo de la mandíbula ensanchaba la cara abajo.)
            # (Forma en arcilla, vuelta 1: con chin-bones 0.35 la mandíbula no tenía ángulo.)
            # (Vuelta 2: con width-decr 0.9 la mandíbula era angosta a la altura del mentón.)
            # (Vuelta 3: con width-decr 0.6 y bones 0.6, mandíbula blanda y mentón chico.)
            "chin-width-decr": 0.5, "chin-bones-incr": 0.5, "chin-height-decr": 0.01,
            # Orejas: con 0.35 grandes y salidas a los costados; un punto medio, más pegadas.
            # (Vuelta 4: con 0.15 y trans-up 0.4, chicas y bajas: en la referencia el borde de
            # arriba está a la altura de la ceja y el lóbulo a la de la base de la nariz.)
            "l-ear-scale-incr": 0.15, "r-ear-scale-incr": 0.15, "l-ear-flap-decr": 0.67, "r-ear-flap-decr": 0.67,
            # (Vuelta 3: más abajo que en la referencia gris. Forma vuelta 7: con 0.4,
            # de espaldas la oreja empezaba y terminaba 3 mm más arriba; con 0 el lóbulo
            # entraba en las mejillas y el borde de frente quedaba 0,04 bajo.)
            "l-ear-trans-up": 0.27, "r-ear-trans-up": 0.27,
            # (Fase 9: con jaw-drop 0.6 y chin-height-decr 0.046 la mandíbula se
            # veía larga.) Vuelta 4: ajuste local con ajustar_perfil (mejilla,
            # ancho y alto del mentón, ancho de la boca), promediado con los
            # valores de antes: el ajuste solo pedía la boca en +0.46, muy ancha.
        },
        # Piel tostada, medida contra el recuadro ROSTRO en Godot: más oscura que la
        # de MakeHuman y menos naranja (el naranja venía del color, no del SSS).
        # Textura 1: contra la referencia en color, menos naranja (verde/rojo 0,72 y
        # azul/rojo 0,57 en la piel de la referencia; en la textura, 0,67 y 0,48). A
        # mitad de camino, para medirlo en el juego. (Con (0.61, 0.6, 0.6), naranja.)
        # Textura 3: más cálido y saturado (en el juego la textura 2 se veía pálida y rosada al
        # lado de la referencia). (Textura 1 y 2: (0.61, 0.65, 0.72).)
        "bronceado": (0.6, 0.6, 0.62),
        # Textura 1: mejillas y punta de la nariz rosadas, como en la referencia en color.
        # (Textura 2: 0.6; con 1.0 y la cara sin apagar, manchas rojas en las mejillas.)
        "rubor": 0.9,
        # Labios rosado oscuro: con el rosado de siempre, sobre la piel más
        # tostada parecían pintados de un labial claro.
        # (Medido en Godot contra el recuadro ROSTRO: con (0.68, 0.52, 0.52)
        # quedaban más saturados, anaranjados.)
        # (Con (0.62, 0.52, 0.52) seguían naranjas y claros en Godot: tono 11°
        # contra 6° en la referencia.)
        # (Caras en 6 vistas, vuelta 1: con (0.57, 0.45, 0.47) se veían rosados.)
        # Textura 1: menos rojo-naranja, más rosado apagado: labio/mejilla (0,85, 0,65, 0,69)
        # contra (0,83, 0,70, 0,77) en la referencia en color. (Con (0.55, 0.43, 0.41), rojizos.)
        # Textura 2: más cerca del tono de la piel (en el juego, anaranjados y lo primero que se veía).
        # (Con (0.58, 0.5, 0.5) y la cara sin apagar, labio/mejilla (0,96, 0,65, 0,68): rojos.)
        # (Textura 3: con (0.5, 0.53, 0.55) y el bronceado nuevo, labio/mejilla (0,87, 0,77, 0,85):
        # casi del color de la piel.)
        "labios": (0.49, 0.48, 0.49),
        # Piel algo más mate que la de Nicolás: con 0.55 la frente brillaba
        # como plástico bajo la luz de estudio.
        "rugosidad_piel": 0.64,
        # Textura 2: la zona T (frente, nariz, pómulos) brilla 30 % de lo de antes: en el juego
        # la frente y el puente de la nariz tenían un brillo que la referencia no tiene.
        "brillo_zona_t": 0.3,
        # Poros apenas marcados: con 0.22 la frente se veía granulada, como
        # piel de naranja, y la de la referencia es lisa con poros finos.
        "relieve_poros": 0.08,
        # Pecas en nariz y mejillas, como en el recuadro ROSTRO.
        # (Fase 9: con 0.4 la piel se veía lisa al lado del ROSTRO.)
        # (Vuelta 4: con 0.9 se veían puntos oscuros en grilla en el cuello.)
        # (Caras en 6 vistas, vuelta 2: pecas parejas en todo el cuerpo y la cara lisa;
        # ahora pocas en el cuerpo y más en nariz y mejillas, como en la referencia.)
        # Textura 1: pecas de la cara más suaves (con 0.9, puntos oscuros gruesos al lado
        # de la referencia en color, donde son finas y claras).
        # (Textura 3: 0.75 en la cara, pecas finas más visibles, como en la referencia.)
        "pecas": 0.2, "pecas_cara": 0.75,
        # La piel de la cara, menos naranja (fracción hacia el gris).
        # Textura 2: 0 (con 0.3, en el juego la cara se veía gris y pálida al lado del cuello).
        "apagar_cara": 0.0,
        # Brazos definidos (deltoides, bíceps, tríceps) y tono: hombros más
        # tostados, codos rojizos, interior de los brazos más claro y pecas en
        # los hombros, como en la referencia.
        "musculos_y_tono": {"musculos": 1.7, "sol": 1.0, "codos": 1.0, "pecas_hombros": 0.5},
        # Luces y sombras de la cara pintadas según su forma (lo que sobresale,
        # más claro), como en el recuadro ROSTRO: pareja, se veía plana.
        # (Fase 9: con 1.5 seguía plana en el juego.)
        # (Vuelta 2: con 2.2, sin la sombra bajo el pómulo y la mandíbula.)
        # Textura 1: 1.5 y lo hundido oscurece como mucho 12 %. Desde la forma 20 la cara tiene
        # la forma de la referencia (cuencas hondas, pómulos): con 3.0 la mejilla se aclaraba
        # 18 % y la cuenca se oscurecía 39 %, y quedaba un antifaz (cuenca 0,65 de la mejilla;
        # en la referencia en color la ojera es 0,8). (Con 3.0 y tope 18 %, seguía el antifaz.)
        "modelado_cara": 1.5,
        # (Textura 2: tope 6 %; con 12 % las cuencas quedaban muy oscuras en el juego.)
        # (Cabeza envuelta, textura 1: 3 %; con 6 % la mejilla y la mandíbula se veían duras.)
        "sombra_max_cara": 0.015,
        # Tierra en manchas (más en antebrazos, codos y hombros) y raspones
        # finos en los brazos, como en la referencia.
        "tierra": {"tierra": 1.0, "raspones": 12},
        # Los mismos músculos en la forma (shape key), para que se vean en el contorno.
        "musculos_geometria": 2.5,
        # Cuerpo 2: cuádriceps, isquiotibiales, gemelos y la parte de abajo del glúteo en la forma
        # (_piernas); de perfil el punto más saliente del glúteo queda a 0,470 de la altura contra
        # 0,488 (estaba a 0,448; 0,494 en el cuerpo 2, pero con la cara de atrás chata). (Con 1.0 casi no se veían.) Abdominales 0.8 (eran 0.35): debajo de
        # la musculosa casi no se leían.
        "musculos_piernas": 2.0, "abdominales_geometria": 0.8,
        # Cuerpo 4: separación entre músculos (_definicion), con luz rasante contra la referencia.
        "definicion": 1.0,
        # Cabeza envuelta (después del cuerpo 4): cráneo, nuca, la mitad de atrás del cuello y las
        # orejas sobre la cabeza 3D ajustada a las 6 vistas (.medir/forma/ref3d/ajustada, vuelta 4),
        # sin tocar la cara (se mueve 0 mm). El cuello se apaga entre 1,05 y 1,25 de ojos-mentón bajo
        # los ojos. (Con el cuello entero, la cabeza 3D, que se abre en un cuello de hombre, lo
        # ensanchaba a 0,96 contra 0,88; con la nuca hasta 1,45 el fondo del cuello pasaba de 0,83 a
        # 0,85 pero el ancho de frente subía a 0,93 y la mandíbula a 0,93.)
        # (Reemplazado por cabeza_ref3d: la cabeza entera, cara incluida.)
        # "craneo_ref3d": {"archivo": "tools/datos/valentina_craneo_ref3d.npz"},
        # Cabeza entera (2026-11-21): cráneo, orejas y cara sobre la cabeza de codex medida contra la
        # referencia (.medir/forma/ref3d/medidas/vueltas_e/cabeza_final.glb, 96,59 % en 152 medidas).
        # El cuello, hasta 0,2 de coronilla-mentón bajo el mentón (con 0,13: 95,36 %; con 0,2: 95,53 %),
        # y la piel pegada hasta 3-7 mm del globo del ojo (con 4-10 mm: 95,53 %; así, 95,74 %).
        "cabeza_ref3d": {"archivo": "tools/datos/valentina_cabeza_codex.npz", "cuello": (0.08, 0.2), "ojo": (0.003, 0.007)},
        # Cara menos masculina sobre la cabeza envuelta (2026-11-22, forma en gris; medido con
        # medir_cabeza.py y los puntos *_juego_cabeza, 152 medidas, partiendo de 95,79 %).
        # Probado y descartado:
        # - mandíbula empujada contra la normal en el ángulo (4 mm): la esquina de frente
        #   desaparecía, el ángulo medido saltaba de 0,37 a 0,59 E y quijada bajaba 7 puntos;
        #   angostarla con una fracción pareja (del mentón al lóbulo) la deja en su lugar.
        # - frente alisada contra la superficie suavizada 30 veces: la achicaba hasta 8 mm
        #   (el pelo de la frente se iba con ella); ahora se alisa solo el detalle chico.
        # - normales de cada vértice: una dada vuelta junto a la oreja hacía una púa.
        # - mandíbula 0.04 + mentón 0.08 (y 0.035 + 0.06): quijada bajaba 1,2 a 1,4 puntos.
        # Versión 1 (95,61 %): mejilla 0.002, llenar_mejilla 0.8, ceja 0.003, sin alisar.
        # Versión 2, "más fuerte" (pedido de Ed; piso ~94 %, ningún grupo -3 puntos):
        # - alisar con laplaciano común: encogía mandíbula y mentón (quijada -9,5); con
        #   Taubin, y sin la esquina de la mandíbula, quijada queda igual.
        # - un vértice bajo la oreja salía como mota brillante: recorte de desvíos de 0,3 mm.
        # - mejilla 0.005 y hueco hasta 7 mm: mejillas -3,5 puntos (pasa el límite).
        # Quedó (95,36 % en vivo): mejillas 98,6 -> 95,8, nariz 97,5 -> 96,8, resto -1 o menos.
        # Versión 3, ojos y boca (pedido de Ed, "más todavía"; mismos topes):
        # - órbita: con la protección del globo no se movía (la piel del párpado está a
        #   1-4 mm de él); sin ella, el surco bajo la ceja se rellena hasta el pliegue.
        # - el anillo alrededor del ojo es un pliegue de la malla base más fino que estas
        #   deformaciones: ni rellenar la ojera ni suavizar una banda de 4 a 20 mm del globo
        #   lo movieron, y el suavizado bajaba nariz 2 puntos. Se dejó.
        # - labio de abajo: más grueso hacia abajo; "de la unión de los labios a su punto
        #   más salido" pasa de 0,042 a 0,054 E (la referencia, 0,060).
        "cara_femenina": {"archivo": "tools/datos/valentina_cabeza_codex.npz", "mandibula": 0.03, "redondear": 0.004,
                          "menton": 0.05, "mejilla": 0.0045, "llenar_mejilla": 1.0, "hueco_max": 0.006, "ceja": 0.006,
                          "bajar_ceja": 0.002, "frente": 1.0, "alisar": {"mandibula": 1.0, "pomulo": 1.0, "ceja": 1.0},
                          "pasadas_alisar": 50, "orbita": 0.005, "hueco_orbita": 1.0, "labio_abajo": 0.001,
                          "labio_bajar": 0.002, "labio_arriba": 0.0008, "borde_labio": 0.0006},
        # Textura de la cabeza nueva, vuelta 1: los labios pintados desde la referencia en color.
        "labios_referencia": {"archivo": "tools/datos/valentina_cabeza_codex.npz", "referencia": "arte-concepto/referencia-caras-valentina.png",
                              # Textura 2: más llenos (2 mm), terracota, y el de abajo con brillo.
                              # (Con la relación a la potencia 2.2 quedaban marrón oscuro; con brillo 0.25, blanquecinos.)
                              # (Con "saturar" 1.7 sobre la relación, naranjas.)
                              # Textura 3: el de arriba 1,5 mm más bajo que en la referencia (pintado
                              # más alto que el labio fino se leía como bigote), más rojos y saturados
                              # para la luz del juego, el borde de arriba mate.
                              "llenar": 0.002, "llenar_arriba": -0.0015, "relacion_fija": ((0.74, 0.52, 0.6), (0.9, 0.64, 0.74)),
                              "brillo": 0.2, "mate_borde": 0.15},
        # Vuelta 1: mejillas y mandíbula más suaves con la luz, y la línea de las pestañas.
        # (Con "relleno" 0.6, el contrario del hueco en el normal map, la boca y el borde de la
        # mandíbula salían oscuros y grises con luz: queda solo la luz pintada.)
        "ablandar_mejillas": {"archivo": "tools/datos/valentina_cabeza_codex.npz", "relleno": 0.0, "luz": 0.09, "naranja": 0.3},
        "contorno_ojos": {"abajo": 0.35, "pliegue": 0.15, "parpado": 0.1},
        "oscurecer_cejas": 0.3,
        # Formas propias (ver _formas_propias), contra referencia-caras-valentina-gris.png:
        # medido fila por fila con .medir/filas_atras.py. Forma vuelta 7: la nuca bajo el
        # cráneo entraba 6–10 mm de más (un escalón de espaldas y de perfil) con
        # cualquier combinación de targets de cuello y cráneo, también los de la forma 0;
        # la coronilla quedaba baja y chata, los costados de arriba del cráneo anchos
        # y la entrada al cuello angosta de espaldas.
        "formas_propias": [
            # (Con la nuca sola, centrada 2,5 cm debajo del hueso de la cabeza, quedaba el
            # escalón justo debajo del occipital: un salto de 6,6 mm en una fila.)
            {"zona": "nuca", "hueso": "head", "desde": (0.0, 0.07, -0.025), "radio": (0.065, 0.05, 0.055),
             "direccion": (0.0, 1.0, 0.0), "mirando": (0.0, 1.0, 0.0), "cantidad": 0.011},
            {"zona": "debajo del occipital", "hueso": "head", "desde": (0.0, 0.07, -0.004), "radio": (0.06, 0.06, 0.035),
             "direccion": (0.0, 1.0, 0.0), "mirando": (0.0, 1.0, -0.3), "cantidad": 0.007},
            {"zona": "coronilla", "hueso": "head", "desde": (0.0, 0.03, 0.158), "radio": (0.07, 0.08, 0.05),
             "direccion": (0.0, 0.0, 1.0), "mirando": (0.0, 0.0, 1.0), "cantidad": 0.006},
            # (Forma vuelta 8: con los costados de arriba del cráneo 3,5 mm adentro se veían
            # 5–8 % angostos; el ancho ya medía como la referencia.)
            # (Con 3 mm en un radio de 3 cm, de espaldas la entrada al cuello seguía 0,06 angosta.)
            {"zona": "entrada al cuello", "hueso": "head", "desde": (0.052, 0.035, -0.035), "radio": (0.04, 0.06, 0.055),
             "direccion": (1.0, 0.0, 0.0), "mirando": (1.0, 0.0, 0.0), "cantidad": 0.013, "simetrico": True},  # (vuelta 15: con 9 mm, filas 1,6–1,9 de espaldas -0,05)
            # Forma vuelta 8: con solo la línea del medio rellena, de perfil el occipital
            # colgaba sobre el cuello detrás de la oreja y de espaldas quedaba una línea
            # dura en la base del cráneo (34° entre caras, 27° sin formas). El cuello alto
            # sube en arco de costado a costado, el occipital bajo pasa a la bóveda y la
            # banda se relaja: 20,8° de máximo.
            # (Vuelta 10: con 5 mm en 7,5 cm de ancho, en 3/4 desde atrás el occipital todavía
            # colgaba como una bola sobre el cuello.)
            {"zona": "cuello alto en arco", "hueso": "head", "desde": (0.0, 0.06, -0.05), "radio": (0.09, 0.06, 0.04),
             "direccion": "normal", "cantidad": 0.008},
            {"zona": "cuello oblicuo", "hueso": "head", "desde": (0.04, 0.05, -0.04), "radio": (0.035, 0.045, 0.04),
             "direccion": "normal", "cantidad": 0.005, "simetrico": True},
            {"zona": "occipital bajo", "hueso": "head", "desde": (0.0, 0.08, 0.02), "radio": (0.06, 0.04, 0.03),
             "direccion": "normal", "cantidad": -0.003},
            {"zona": "bóveda atrás", "hueso": "head", "desde": (0.0, 0.06, 0.09), "radio": (0.07, 0.05, 0.05),
             "direccion": "normal", "cantidad": 0.003},
            # (Relajar también la coronilla, 4 pasadas, la achicaba: de perfil el borde de
            # atrás quedaba 0,12 adentro.)
            {"zona": "relajar base del cráneo", "hueso": "head", "desde": (0.0, 0.06, -0.015), "radio": (0.11, 0.08, 0.07),
             "suavizar": 12, "fuerza": 0.5},
            # Forma vuelta 9, pómulo y mejilla: con los targets quedaba un surco diagonal del
            # ojo a la boca (ángulo entre caras p95 28°) y el punto alto del pómulo bajo y
            # adentro. Relleno del surco en dos tramos, pómulo arriba y afuera, y la mejilla
            # relajada para que siga continua hasta la mandíbula (cheek-bones 0.79→0.6).
            # (Vuelta 12: con 3, 4 y 3 mm en los tres rellenos, en 3/4 seguía un plano hundido
            # del pómulo a la comisura.)
            # (Forma vuelta 17: "surco de la mejilla" lo reemplaza la proyección a la cabeza 3D.)
            # (Vuelta 10: centrado 2,4 cm sobre el hueso de la cabeza y con 1,8 cm de alto
            # llegaba al párpado de abajo y movía el extremo del ojo.)
            # (Vuelta 13: con 2 mm el pómulo seguía poco marcado para el segundo juez.)
            # (Forma vuelta 17: "pómulo" lo reemplaza la proyección a la cabeza 3D.)
            # (Vuelta 10: con 2,5 mm al costado de la boca, en 3/4 la boca se leía como un
            # hocico salido entre mejillas hundidas; los labios ya quedaban atrás de la
            # referencia, así que se rellena el costado en lugar de retraer la boca.)
            # (Forma vuelta 17: "surco bajo" lo reemplaza la proyección a la cabeza 3D.)
            # (Forma vuelta 17: "hueco bajo el pómulo" lo reemplaza la proyección a la cabeza 3D.)
            # Los costados del cilindro de la boca, 2,5 mm atrás: en 3/4 la boca se leía como
            # un hocico; la proyección de los labios en el medio no cambia.
            # (Forma vuelta 17: "costado de la boca" lo reemplaza la proyección a la cabeza 3D.)
            # Forma vuelta 16: reborde de la ceja, 2,5 mm adelante sobre cada ojo (los targets
            # de cejas mueven la ceja entera; el arco de la órbita no se leía).
            # (Forma vuelta 17: "reborde de la ceja" lo reemplaza la proyección a la cabeza 3D.)
            # (Vuelta 10: con 3,5 cm de ancho y 5,5 de alto el suavizado llegaba a la base de
            # la nariz y al párpado de abajo: borraba el hueco bajo la nariz.)
            # Forma vuelta 17: la cara proyectada hacia una cabeza 3D de referencia
            # (Hunyuan3D de varias vistas a partir de referencia-caras-valentina-gris.png,
            # alineada por ICP con escala, 10 mm de RMS). Solo la cara: medida contra la
            # referencia 2D, la cabeza 3D coincide adelante (nariz, labios, mentón, frente)
            # pero tiene el cráneo 0,08 más largo atrás y el cuello 0,08 más ancho; las
            # mejillas le dan 0,07 angostas donde el modelo da 0,06 anchas, así que va a
            # mitad de fuerza. Nada en labios, orejas ni párpados.
            {"zona": "proyectar cara", "proyectar": "tools/datos/valentina_cabeza_ref3d.npz", "hueso": "head",
             # (Vuelta 18: con 0,55 en toda la cara la distancia a la cabeza 3D bajaba poco,
             # de 5,9 a 5,1 mm de media; el centro va a 0,85.)
             # (Vuelta 19: con 0,85 en todo el centro la nariz tomaba la forma de la cabeza 3D,
             # que el segundo juez veía peor, y las comisuras quedaban hacia abajo: el centro
             # fuerte queda solo en la frente y el mentón, y la boca entera sale de la proyección.)
             # El puente de la nariz tiene que quedar en 0,85: el perfil se mide apoyado ahí, y con
             # la frente sola a 0,85 todo el borde de atrás se corría 0,05.
             "zonas": [{"desde": (0.0, -0.08, 0.0), "radio": (0.085, 0.075, 0.105), "fuerza": 0.55},
                       {"desde": (0.0, -0.1, 0.045), "radio": (0.04, 0.06, 0.06), "fuerza": 0.85},
                       {"desde": (0.0, -0.09, -0.062), "radio": (0.035, 0.05, 0.025), "fuerza": 0.85},
                       # Forma 20 (Ed: "la quijada"): rama, ángulo y borde de abajo de la
                       # mandíbula, fuerte, para que de perfil el ángulo quede bajo el lóbulo.
                       {"desde": (0.045, 0.0, -0.05), "radio": (0.03, 0.045, 0.032), "fuerza": 0.9,
                        "simetrico": True}],
             # Sin la boca y, desde la forma 20, sin la punta de la nariz (la forman los targets).
             "sin": [{"desde": (0.0, -0.09, -0.029), "radio": (0.03, 0.03, 0.018)},
                     {"desde": (0.0, -0.115, -0.008), "radio": (0.022, 0.035, 0.024)}],
             "excluir": ("lips", "ears"), "lejos_de_los_ojos": (0.013, 0.024)},
            # Forma 20 (Ed: "posición de los ojos"): de perfil el ojo estaba adelante, a la
            # altura del puente; en la referencia queda bajo el reborde de la ceja. El párpado
            # estaba 0,07 E detrás del nasion (en la referencia, 0,17 E). El ojo entero (globo,
            # párpados y pestañas, por eso con_ayudas) va 9 mm atrás, sin deformarse en el
            # centro (nucleo), y el reborde de la ceja 3,5 mm adelante. (Con 6 mm, 0,10 E.)
            # Forma 22: 10 mm atrás y el reborde 3,5 mm, con la zona más ancha y más alta y el
            # centro corrido 4 mm afuera: con 12 mm en una zona chica el ojo quedaba en un pozo
            # y de perfil se leía como un hueco oscuro, sin párpado. Así la cuenca baja en
            # pendiente y el párpado queda 0,16 E detrás del nasion (referencia 0,17; forma 21
            # 0,15, medido en la malla, línea de pestañas). (Forma 21: 12 mm y 4,5 mm. Con la
            # zona centrada en el ojo y 4 cm de ancho quedaba un pliegue vertical entre las
            # cejas; empujar la piel al costado del ojo hacia adentro o atrás, de 4 a 10 mm,
            # casi no cambiaba el perfil y de frente dejaba una muesca.)
            # Forma 23: la zona 3 cm de ancho (era 3,5): llegaba al puente de la nariz y lo
            # corría atrás; de perfil la punta medía 0,13 y el ángulo nasolabial 112° sin tocar
            # la nariz. Reborde de la ceja 5 mm (ceja pesada, como en la referencia).
            # (Con el centro en x 0.038 los lagrimales quedaban juntos, 0,28 contra 0,32.)
            {"zona": "reborde de la ceja", "hueso": "head", "desde": (0.03, -0.093, 0.055),
             "radio": (0.03, 0.02, 0.012), "direccion": (0.0, -1.0, 0.0), "cantidad": 0.00425, "simetrico": True},
            # (Textura 2: 4,25 mm, entre la forma 22 y la 23; con 5 mm el ceño era duro en el juego.)
            {"zona": "ojo hacia atrás", "hueso": "head", "desde": (0.034, -0.078, 0.0334), "radio": (0.03, 0.04, 0.032),
             "nucleo": 0.6, "direccion": (0.0, 1.0, 0.0), "cantidad": 0.010, "simetrico": True, "con_ayudas": True},
            # Forma 21: el ángulo de la quijada 3 mm adentro (en la forma 20 iba 5 mm afuera):
            # de frente la cara medía 0,61 E de medio ancho debajo de las orejas contra 0,56.
            # (Forma 20: con 3 mm afuera no se notaba.)
            {"zona": "ángulo de la quijada", "hueso": "head", "desde": (0.052, -0.005, -0.045),
             "radio": (0.02, 0.03, 0.025), "direccion": "normal", "mirando": (1.0, 0.0, 0.0), "cantidad": -0.003,
             "simetrico": True},
            # Forma 21 (mejilla en 3/4): en la referencia la mejilla es llena y continua hasta la
            # mandíbula; acá un plano hundido iba del pómulo a la quijada. Se llena adelante de
            # la mejilla (4 mm) y la esquina entre el frente y el costado (8 mm), y el costado
            # debajo del pómulo entra 9 mm para que de frente el ancho quede en 0,57 E (0,56).
            # (Con 4 mm en la esquina el plano casi no cambiaba; con cheek-volume-incr 0.4 la
            # mejilla se llenaba al lado de la boca y no en el plano.)
            {"zona": "mejilla llena", "hueso": "head", "desde": (0.042, -0.066, -0.022), "radio": (0.022, 0.03, 0.03),
             "direccion": "normal", "mirando": (0.6, -0.8, 0.0), "cantidad": 0.004, "simetrico": True},
            # Forma 22: el costado más adelante y 11 mm (era desde y -0.02, radio 0.035, 9 mm): llegaba a
            # la rama de la mandíbula y de espaldas la cara quedaba 0,20 angosta a 0,47 E bajo
            # los ojos. Ahora la espalda vuelve a 0,18 y el medio ancho de frente queda en 0,58.
            # (Con 9 mm y y -0.035, 0,60.)
            # Forma 23: 5 mm. La medida de 0,58 caía en el lóbulo de la oreja; fila por fila,
            # de 0,48 a 0,68 E bajo los ojos la cara con 11 mm quedaba 0,02–0,04 más angosta que
            # la referencia, y la espalda 0,18. Con 5 mm coincide (0,554 contra 0,550 a 0,52 E)
            # y la espalda vuelve a 0,17. (Sin el empuje, 0,02–0,03 ancha.)
            {"zona": "costado angosto", "hueso": "head", "desde": (0.066, -0.028, -0.016), "radio": (0.02, 0.028, 0.03),
             "direccion": (-1.0, 0.0, 0.0), "mirando": (1.0, 0.0, 0.0), "cantidad": 0.005, "simetrico": True},
            {"zona": "esquina de la mejilla", "hueso": "head", "desde": (0.056, -0.042, -0.022),
             "radio": (0.022, 0.03, 0.045), "direccion": "normal", "mirando": (0.7, -0.7, 0.0), "cantidad": 0.008,
             "simetrico": True},
            # Forma 20: más grande y más abajo (era desde z -0.015, radio 0.027/0.04/0.04, 10 pasadas).
            # Después de la forma 23: el surco diagonal del pómulo a la boca, 4 mm hacia afuera
            # (los tres jueces lo veían como un surco tallado). (Con 3 y 5 mm en una zona más
            # chica, centrada 4 mm más abajo, el surco seguía marcado.)
            {"zona": "surco de la mejilla", "hueso": "head", "desde": (0.042, -0.068, -0.004),
             "radio": (0.02, 0.025, 0.035), "direccion": "normal", "cantidad": 0.004, "simetrico": True},
            # Textura 3: con la luz del juego quedaba una sombra dura bajo el pómulo y al costado
            # de la nariz: 2,5 y 2 mm hacia afuera.
            {"zona": "bajo el pómulo", "hueso": "head", "desde": (0.048, -0.06, 0.0), "radio": (0.018, 0.022, 0.02),
             "direccion": "normal", "cantidad": 0.0025, "simetrico": True},
            {"zona": "al costado de la nariz", "hueso": "head", "desde": (0.022, -0.09, 0.005), "radio": (0.01, 0.012, 0.015),
             "direccion": "normal", "cantidad": 0.002, "simetrico": True},
            # Forma 22: 22 pasadas (eran 14): en 3/4 seguía la transición del pómulo a la quijada.
            {"zona": "relajar mejilla", "hueso": "head", "desde": (0.046, -0.06, -0.028), "radio": (0.03, 0.045, 0.055),
             "suavizar": 22, "fuerza": 0.5, "simetrico": True},
        ],
        # Trapecio (metros en el pico, ver _trapecio): en la vista LADO de la
        # referencia, la línea del cuello al hombro está ~3,5 cm más alta que
        # la nuestra cerca del cuello, y el cuello se ve más corto y fuerte.
        # (Con 0.012 no se notaba en el juego.)
        # (Forma en arcilla, vuelta 1: con 0.02, en Godot el trapecio junto al cuello
        # quedaba bajo y los hombros caídos.)
        # (Forma vuelta 3: con 0.03 el trapecio subía en rampa hasta el cuello y lo
        # acortaba; en la referencia los hombros son casi horizontales.)
        # (Cuerpo 2: 0. El trapecio subía la línea de hombros medida: con 0.015, 0,156 y con
        # 0.025, 0,150, contra 0,172 en la referencia corporal.)
        "trapecio": 0.0,
        # El pliegue de abajo de cada pecho en U, como en la referencia: el de
        # MakeHuman es una línea horizontal y bajo la musculosa el busto se veía
        # triangular. (metros que suben las esquinas, medio ancho del pecho)
        "busto_en_u": (0.05, 0.07),
        # Busto redondo y lleno como en la referencia (de perfil, un arco desde
        # la axila): el de MakeHuman es una gota en punta, con la mitad de arriba
        # recta. (Radio de la esfera en m, fuerza.) (Llevado del todo a la esfera,
        # sin suavizar, quedaban bordes duros; con un bulto solo arriba de la
        # punta, un estante chato.)
        # (Con 8-10 cm el cambio se notaba poco bajo la musculosa; con 20 el
        # busto llegaba a los brazos y la musculosa era un globo.)
        # (Cuerpo 1: 9 cm, era 12: de perfil el busto era más profundo que en la referencia.)
        "volumen_busto": (0.09, 1.0),
        # El busto más alto, como en la referencia (vista LADO): la punta, a
        # 0,725 de la altura y 0,098 por debajo de la base del cuello; estaba a
        # 0,706 y 0,121 (breast-trans-up ya está al máximo). (metros, radio)
        # (metros que adelanta: al lado de la referencia se veía chato.)
        "subir_busto": (0.035, 0.13, 0.015),
        # Correas de la mochila como en la referencia: por fuera del busto, por
        # el costado del torso, hasta justo arriba del ruedo de la musculosa, y
        # ahí la vuelta hacia la mochila (lejos de la axila, el brazo no la
        # arrastra). (separación del centro y largo en metros.) (Encima del
        # pecho, a 12,5 cm, y cortas debajo del busto, no tenían sentido.)
        # En diagonal: arriba a 10 cm del centro (cerca del cuello, como en la
        # referencia) y abajo a 15,5 cm. (A 15 cm parejo quedaban sobre la punta
        # del hombro.)
        # (Abajo a 15,5 cm la correa quedaba fuera del torso, que bajo el
        # busto mide unos 14 cm de medio ancho, y de perfil se veía una pieza
        # suelta debajo del busto.)
        "correas_mochila": ((0.1, 0.135), 0.34),
        # (Con 14, en la vuelta hacia la espalda quedaba una esquina marcada.)
        "suavizar_correas": 30,
        # (Con 2 cm sobre el hombro la correa se veía suelta de 3/4.)
        "holgura_correas": (0.008, 0.013),
        # Cinta de 3 cm, como en la referencia (de 4 cm se doblaba sobre el busto).
        "ancho_correas": 0.015,
        "holgura_vuelta": 0.014,
        "suavizar_normales_correas": 6,
        # La cabeza de la referencia mide 1/7 de la altura (estilizada); la de
        # MakeHuman, 1/8: un punto medio.
        # (Fase 9: con 1.07, como la hoja, en el juego la cabeza se veía grande
        # para el cuerpo y la cara de muñeca.)
        "escala_cabeza": 1.0,
        # Sin arrugas (es joven), pero con las cuencas de los ojos algo más
        # oscuras y sin la sombra de ojos anaranjada de la piel de MakeHuman.
        # Textura 1: cuencas 0.3 (con 0.6 y el ojo más hundido de la forma 20-23 quedaba un
        # antifaz oscuro alrededor de los ojos, 0,6 del tono de la mejilla; en la
        # referencia en color la ojera es 0,8 y angosta).
        # Textura 2: cuencas 0.1: en el juego la forma ya las oscurece y los ojos quedaban en sombra.
        "arrugas": {"surcos": 0.0, "cuencas": 0.1, "parpados": 0.8},
        # Cejas castaño oscuro llenas y casi rectas, como en el recuadro ROSTRO.
        # (Con opacidad 0.75 y arco se veían pesadas, con el ceño fruncido.)
        # ("arco" va en metros: con 0.1 la ceja se estiraba hasta el nacimiento
        # del pelo, dos líneas finas cruzando la frente.) Más ancha abajo y
        # sin arco: con grosor (0.0052, 0.0019) quedaba fina y en V.
        # (Fase 9: con grosor (0.0042, 0.0024) y sin arco se veían finas y
        # rectas; en el ROSTRO son más gruesas, con un arco suave.)
        # (Caras en 6 vistas, vuelta 1: con color (0.12, 0.08, 0.058) y
        # opacidad 0.74 se veían claras al lado de la referencia.)
        # (Y con grosor (0.0058, 0.0033), finas: en la referencia, el doble.)
        # (Vuelta 2: con arco 0.002, rectas; con más arco, menos enojo.)
        # Textura 1: más horizontal y más gruesa adentro, sobre el reborde nuevo (forma 23),
        # como en la referencia en color, donde la ceja es recta, pesada y da el ceño.
        # (Con arco 0.004 y grosor 0.0078 adentro, la ceja subía hacia la cola.)
        # Textura 2: castaño medio, más finas y con un arco suave hacia afuera, como en la
        # referencia en color. (Textura 1: con color (0.075, 0.05, 0.038), grosor 8,8 mm,
        # opacidad 0.86 y arco 0.002, en el juego eran muy gruesas, oscuras y con ceño.)
        # Textura 3: cola más fina (2,2 mm) y el arco más alto afuera; en el juego seguían gruesas.
        # (Textura 2: con grosor (0.0068, 0.0034), opacidad 0.66 y arco 0.004.)
        "ceja_pintada": {"color": (0.07, 0.045, 0.035), "grosor": (0.011, 0.0045), "opacidad": 0.85, "arco": 0.006, "tono_cerca": True,
                         # (Cabeza envuelta, textura 1: más gruesa y 2,5 mm arriba, cubriendo toda la banda de los
                         # pelitos de la malla de la ceja (tiene pelos en los dos bordes: quedaba un arco encima o una línea debajo).)
                         "subir": 0.0025},
        # Como en la referencia: mechones sueltos junto a la cara, una cola más
        # llena y ondulada, y arriba peinado hacia atrás con algo de volumen y
        # la raya apenas a su izquierda, con tarjetas sobre ponytail01 (castaño
        # oscuro: el cobrizo de antes era mucho más rojo que el del recuadro ROSTRO).
        "pelo_tarjetas": [
            {
                # (Vuelta 4: de 14 a 24 cm llegaban a los hombros y de frente se
                # leía melena suelta; en la referencia llegan a la mandíbula.)
                # (Fase 9: con 70 finos, ondas 2.5 y amplitud 0.026 colgaban rectos
                # delante de la cara, como hilos mojados.) Ondas blandas que
                # enmarcan la cara desde las sienes, hacia afuera de los ojos.
                # (Caras en 6 vistas, vuelta 1: con 45 y volumen 0.18, de 3/4 y de
                # perfil cruzaban la mejilla como una rejilla oscura.)
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 18, "largo": (0.11, 0.16),
                # (Vuelta 2: con 26 y volumen 0.26 todavía cruzaban la mejilla de perfil.)
                "ancho": 0.03, "volumen": 0.32, "ondas": 3.5, "peinado": "_peinado_enmarcar",
                "filtro": "_raices_sienes", "nombre": "mechones", "semilla": 2, "pegado": 0.0,
                # Mechones medianos y ondulados hasta la mandíbula: con los más
                # finos, el alpha hash los dejaba como puntitos sueltos.
                # (Vuelta 4: con 8–13 cm y amplitud 0.04 terminaban enrulados a la
                # altura de los ojos.)
                "amplitud": 0.025, "mechones": (1, 3, 5),
            },
            {
                # La línea del pelo: el borde de adelante del pelo base de
                # MakeHuman queda casi en la coronilla y la frente se veía
                # altísima. Raíces corridas 1,5 cm hacia la frente, peinadas
                # hacia el atado.
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 180, "largo": (0.12, 0.18),
                "ancho": 0.02, "volumen": 0.06, "ondas": 1.0, "peinado": "_peinado_atras",
                "filtro": "_raices_linea_frente", "nombre": "linea_frente", "semilla": 11, "pegado": 0.12,
                # (Vuelta 4: con 120 y 1,5 cm la frente seguía alta y arriba se
                # veía el borde en jirones.)
                "bajar": 0.025,
            },
            {
                # Un mechón desde la raya que cruza la frente, como en el ROSTRO.
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 8, "largo": (0.12, 0.17),
                "ancho": 0.024, "volumen": 0.1, "ondas": 1.5, "peinado": "_peinado_flequillo",
                "filtro": "_raices_flequillo", "nombre": "mechon_frente", "semilla": 13, "pegado": 0.025,
                "amplitud": 0.015, "mechones": (1, 3, 5),
            },
            {
                # Mechones que se escapan de la raya y caen hacia los costados
                # sobre las sienes, como en el recuadro ROSTRO.
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 24, "largo": (0.09, 0.14),
                "ancho": 0.02, "volumen": 0.2, "ondas": 2.0, "peinado": "_peinado_cortina",
                "filtro": "_raices_raya", "nombre": "flequillo", "semilla": 7, "pegado": 0.03,
                "amplitud": 0.022, "mechones": (1, 3, 5),
            },
            # (Fase 9: costados 240 y copete 340 dejaban ver el cráneo entre las tiras.)
            {
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 330, "largo": (0.07, 0.12),
                "ancho": 0.02, "volumen": 0.08, "ondas": 1.0, "peinado": "_peinado_recogido",
                "filtro": "_raices_costados", "nombre": "costados", "semilla": 6, "pegado": 0.12,
            },
            {
                # Arriba, pelo denso y con algo de volumen, como en la referencia
                # (con 200 tarjetas se veía el casquete claro en la frente).
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 480, "largo": (0.18, 0.24),
                "ancho": 0.02, "volumen": 0.16, "ondas": 1.0, "peinado": "_peinado_atras",
                "filtro": "_raices_copete", "nombre": "copete", "semilla": 4, "pegado": 0.12,
            },
            {
                # La nuca, tirante hacia el atado: sin tarjetas se veía el pelo
                # base como una "V" oscura y lisa, de borde duro.
                "clave_base": "ponytail01", "color": (0.17, 0.105, 0.065), "cantidad": 130, "largo": (0.05, 0.09),
                "ancho": 0.016, "volumen": 0.03, "ondas": 0.5, "peinado": "_peinado_recogido",
                "filtro": "_raices_nuca", "nombre": "nuca", "semilla": 9, "pegado": 0.12, "amplitud": 0.004,
            },
        ],
        # El borde de abajo del pelo base, en la nuca y detrás de las orejas, se
        # desvanece en estos metros (opaco hasta el borde, era una línea dura).
        "borde_suave": 0.025,
        # La piel bajo el pelo, del color del pelo (color, fuerza): entre las
        # tarjetas se veía el cráneo claro y la frente parecía altísima.
        # (Con los mechones, crecer 3 y fuerza 0.9 bajaba a la frente y la sien:
        # una máscara gris oscura.)
        "cuero_cabelludo": ((0.12, 0.075, 0.05), 0.85, 3, 0),
        # La cola, abierta en mechones ondulados que caen hasta los omóplatos.
        "cola_de_caballo": {
            "color": (0.17, 0.105, 0.065), "cantidad": 130, "largo": (0.24, 0.33), "ancho": 0.03,
            "radio": 0.058, "ondas": 3.0, "amplitud": 0.04,
        },
        "piel": "skins/toigo_light_skin_female_bronze/toigo_light_skin_female_bronze.mhmat",
        "ojos": "eyes/materials/brown.mhmat",
        # Llenas y casi rectas como en el recuadro ROSTRO (la 002, arqueada y
        # fina, se veía como una raya alta sobre el ojo).
        "cejas": "eyebrows/eyebrow001/eyebrow001.mhclo",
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
            # Ladrillo desteñido (con (0.25, 0.10, 0.10), bordó parejo; con la
            # textura de _tela se ve más gastada).
            "elvs_lara_tank1": (0.28, 0.125, 0.105),
            # Caqui oliva: _tela suma sombra y suciedad, y cada personaje escribe
            # su textura. (Con (0.27, 0.215, 0.15) quedaba amarillento; con
            # (0.19, 0.155, 0.11), más oscuro que el caqui de la hoja; con
            # (0.27, 0.235, 0.165), muslo en Godot (77, 64, 45) contra (75, 65, 52)
            # de la hoja: amarillento. Corregido por esa proporción y 5 % más oscuro.)
            "cortu_cargo_pants": (0.245, 0.218, 0.178),
            # Marrón gastado (con (0.13, 0.085, 0.055) casi negro).
            "mindfront_shoes_biker_boots_female": (0.16, 0.11, 0.075),
            # Guantes negros, como en la referencia (con (0.22, 0.14, 0.10), marrones).
            "toigo_gloves_short": (0.07, 0.065, 0.06),
            "ponytail01": (0.16, 0.1, 0.065),
        },
        # Escote redondo y bajo de la musculosa, como en DETALLE SUPERIOR (la de
        # MakeHuman llega casi al cuello). (Con 0.19 bajaba hasta debajo del
        # busto: la tela solo tapaba la parte de abajo de los pechos y hacía un
        # escalón; en la referencia termina a media altura del pecho.)
        # (Con curva 5 el escote era una U ancha; en la referencia es más cerrado.)
        "escote_redondo": {"profundidad": 0.15, "curva": 8.0, "curva4": 600.0},
        # Como en la referencia: musculosa corta (se ve la panza) y el pantalón
        # de tiro alto con el cinturón a la altura del ombligo (en metros sobre
        # el ombligo). Con el cargo de tiro bajo, el torso se veía largo.
        # (Con 0.06 quedaban ~9 cm de panza entre el ruedo y el cinturón; en
        # la referencia, ~3.)
        # (Con 0.01 llegaba al cinturón; en la referencia se ve una franja de
        # panza sobre el cinturón.)
        "musculosa_corta": 0.035,
        # Musculosa ajustada, pegada al busto y a las costillas como en la
        # referencia: (holgura sobre la piel en m, fracción del exceso que
        # queda). La de MakeHuman caía recta desde el busto, como una carpa.
        "cenir_musculosa": (0.005, 0.2),
        "tiro_alto": 0.0,
        # Cargo justo en el muslo y recto de la rodilla para abajo, como en la
        # referencia: la tela, al menos a estos metros de la piel. (Ceñido con
        # cenir_pantalon (0.012, 0.35) se pegaba a la rodilla y la pantorrilla,
        # como una calza.)
        "holgar_pantalon": 0.025,
        # Sin las muescas de rasgado del cuello y las sisas de la musculosa.
        "alisar_bordes": "tank",
        # La máscara de MakeHuman de la musculosa, solo lejos de los bordes:
        # junto a ellos cortaba la piel en dientes y se veía el hueco.
        "mascara_lejos_del_borde": ("tank", 0.04),
        # Hasta 3,5 cm del borde, hundida 9 mm debajo de la tela y más cuanto
        # más lejos (con 5 mm, al trotar la piel asomaba junto a las sisas y
        # debajo del escote; con 1,5 cm de margen en el escote volvían los dientes).
        "tapar_torso": {"margen": 0.035, "hundido": 0.009, "pendiente": 0.25},
        # El collar baja hasta el escote, como en DETALLE SUPERIOR.
        # Como en DETALLE SUPERIOR: cordón fino y oscuro en V desde los costados
        # del cuello hasta una medalla redonda en lo alto del pecho. (Con caída
        # 0.1 en U, alambre plateado de 3,6 mm y disco de 1,8 cm se veía como
        # una gargantilla de metal.)
        # La medalla, a mitad de camino entre la base del cuello y la punta
        # del busto (medido en la referencia).
        "caida_collar": 0.09,
        # (Con forma 5 todavía era una U; con 12 baja en V hacia la medalla.)
        "collar": {"forma": 12, "grosor": 0.0012, "cordon": (0.05, 0.042, 0.036), "medalla": 0.0105},
        "sin_dedos": True,
        "accesorios": ("cinturon", "funda", "collar", "correas_mochila"),
        # En la foto de los dos de espaldas, las correas de la mochila de ella
        # también son de cuero marrón (de nylon gris no se parecían).
        "correas_cuero": True,
        # Marrón oscuro gastado, como en FRENTE y DETALLE SUPERIOR (con el
        # cuero del cinturón tal cual se veían color suela, claras y brillantes).
        # (Multiplica el color de cuero_cinturon.)
        "tono_correas": (0.3, 0.32, 0.38),
        # En la referencia, cinturón, funda, correas del muslo y cartucheras
        # son negros (los de Nicolás, marrones), y los cordones oscuros.
        "cuero_negro": True,
        "color_cordones": (0.1, 0.065, 0.04),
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
            # Fase 9: hombros más anchos y cuadrados, como en la referencia (con
            # 0.35 se veían caídos al lado de la cabeza).
            "measure-shoulder-dist-incr": 0.5, "measure-waist-circ-decr": 0.35,
            "l-upperarm-muscle-incr": 0.85, "r-upperarm-muscle-incr": 0.85, "measure-upperarm-circ-incr": 0.3,
            "l-upperarm-shoulder-muscle-incr": 0.55, "r-upperarm-shoulder-muscle-incr": 0.55,
            # (Con lowerarm-muscle 0.7 y sin measure-wrist, la muñeca medía 15 cm
            # y el antebrazo se afinaba de golpe sobre la mano.)
            "l-lowerarm-muscle-incr": 0.9, "r-lowerarm-muscle-incr": 0.9, "measure-wrist-circ-incr": 0.8,
            # Mandíbula cuadrada y ancha de frente, con el mentón detrás del
            # labio de abajo como en el perfil de la vista LADO (con
            # chin-prominent-decr 1.0 el mentón quedaba débil y en punta).
            "neck-scale-horiz-incr": 0.3,
            # Fase 9: cuello más grueso y con nuca llena (trapecios), como en la
            # referencia.
            "measure-neck-circ-incr": 0.35, "neck-back-scale-depth-incr": 0.3, "chin-width-incr": 0.7, "chin-prominent-decr": 0.67,
            "chin-prognathism-decr": 0.08, "chin-bones-incr": 0.35,
            # La cara del recuadro ROSTRO: larga y rectangular, cejas bajas y
            # adelantadas (ceño), ojos entrecerrados y hundidos, nariz recta,
            # pómulos altos, mejillas chupadas y labios finos. Ajustada a los
            # puntos de la hoja (comparar_perfil y comparar_rostro) con dos
            # búsquedas en paralelo (forma y rasgos): 14,6 -> 3,0 mm.
            "head-rectangular": 0.5, "head-oval": 0.3, "head-scale-vert-incr": 0.2,
            "forehead-nubian-incr": 0.3,
            # Ceño apenas marcado y mirada abierta, como en el recuadro ROSTRO
            # (fase 9). (Con trans-down 0.45, angle-down 0.6 y height2-decr 0.6,
            # en Godot las cejas pesadas tapaban los ojos y se veía enojado. Con
            # height2-decr 0.75 medían 6 px de alto contra 9–10 en el ROSTRO.)
            "eyebrows-trans-forward": 0.6, "eyebrows-trans-up": 0.2, "eyebrows-angle-down": 0.1,
            # (Vuelta 4: con height2-decr 0.35, push1-in 0.5 y eyefold-down 0.8, los
            # ojos quedaban chicos y hundidos bajo la ceja.)
            "l-eye-height2-decr": 0.15, "r-eye-height2-decr": 0.15, "l-eye-push1-in": 0.3, "r-eye-push1-in": 0.3,
            "l-eye-bag-incr": 0.3, "r-eye-bag-incr": 0.3, "l-eye-eyefold-down": 0.5, "r-eye-eyefold-down": 0.5,
            "l-eye-height1-decr": 0.4, "r-eye-height1-decr": 0.4, "l-eye-height3-decr": 0.4, "r-eye-height3-decr": 0.4,
            # Nariz más corta y de punta ancha: del ojo a la punta medía 48 mm
            # contra 35–40 en el ROSTRO (con nose-scale-vert-incr 0.45).
            "nose-scale-vert-decr": 0.2, "nose-trans-up": 0.5, "nose-point-up": 0.3, "nose-greek-incr": 0.4,
            "nose-scale-depth-incr": 0.38, "nose-hump-incr": 0.2, "nose-trans-forward": 0.2,
            # Fase 9: puente angosto y marcado como en el ROSTRO (con
            # width1-decr 0.15 y sin los otros, de frente era ancha y plana).
            "nose-width1-decr": 0.45, "nose-width2-decr": 0.35, "nose-scale-horiz-decr": 0.25,
            "l-cheek-bones-incr": 0.49, "r-cheek-bones-incr": 0.49, "l-cheek-volume-decr": 0.7, "r-cheek-volume-decr": 0.7,
            "l-cheek-inner-decr": 0.4, "r-cheek-inner-decr": 0.4,
            # Boca más arriba y atrás, con los labios finos y la boca derecha,
            # como en el ROSTRO. (Con lowerlip-decr 0.2 y angles-down 0.15, en
            # Godot el labio de abajo sobresalía en puchero y las comisuras
            # caían: cara de enojado. Con angles-down 0.3, puchero.)
            "mouth-upperlip-volume-decr": 0.8, "mouth-lowerlip-volume-decr": 0.9, "mouth-scale-horiz-incr": 0.38,
            "mouth-trans-up": 0.41, "mouth-trans-backward": 0.3,
            "chin-height-incr": 0.52, "chin-jaw-drop-incr": 0.2,
        },
        # Fase 9: la cabeza medía 15 % de la altura (coronilla a mentón) contra
        # 13,5 % en la hoja: más chica, sin cambiar sus proporciones.
        "escala_cabeza": 0.92,
        # Cabeza llevada a la referencia de puntos (2026-11-29; labios afinados el 2026-11-30). Los "detalles" de la cara
        # salen de un ajuste contra esos puntos y reemplazan a los escritos arriba (más cuello ancho: los dos
        # targets del cuello a 0,9). El campo deforma después la malla hacia los puntos y los contornos de la
        # referencia, y talla la mandíbula, el perfil y la cúpula (tools/campo_puntos.py).
        "detalles_archivo": "tools/datos/nicolas_detalles_puntos.json",
        "campo_puntos": "tools/datos/nicolas_campo_puntos.json",
        # Piel tostada, medida contra el recuadro ROSTRO en Godot (saturación ~0.44:
        # la anterior quedaba naranja; el naranja venía del color, no del SSS).
        # Fase 9: algo más oscura y menos rosada que (0.81, 0.7, 0.65), y cálida.
        # (Con (0.53, 0.54, 0.6), medida en la frente contra el ROSTRO, la cara
        # quedó gris y oscura: el atlas trae la cabeza más morena que el cuerpo
        # y los brazos seguían rosados. Por eso "igualar_piel".)
        # (Con (0.68, 0.59, 0.52), igualado, cara y brazos naranjas como plástico:
        # más marrón y menos saturado.)
        "bronceado": (0.6, 0.545, 0.5),
        # Fase 9: antebrazos y bíceps marcados, tono de sol y algo de tierra,
        # como en la referencia (lisos, los brazos parecían de plástico).
        "musculos_y_tono": {"musculos": 1.5, "sol": 0.8, "codos": 0.8},
        "tierra": {"tierra": 0.7, "raspones": 8},
        # El cuerpo toma el tono de la cara (ver _igualar_piel).
        "igualar_piel": 1.0,
        # Surcos más suaves: con 1.0 la frente parecía rayada.
        "arrugas": {"surcos": 0.6},
        # Apagados, casi tapados por el bigote (los de antes se veían anaranjados).
        # Fase 9: apenas más rosados que la piel (con (0.64, 0.53, 0.52), sobre la
        # piel más oscura, quedaban rosa salmón).
        "labios": (0.42, 0.32, 0.29),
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
        # Arremangada como en la referencia: el borde de la manga lleva un puño
        # enrollado (alto a lo largo del brazo y grosor hacia afuera, en metros)
        # en vez del dobladillo fino.
        "puno_manga": (0.022, 0.007, 0.75),
        # Camisa metida en el pantalón, como en la referencia (suelta, el faldón
        # tapaba el cinturón y su borde se veía dentado).
        "camisa_metida": True,
        # Cargo holgado y recto, como en la referencia: la tela queda al menos a
        # estos metros de la piel (el de MakeHuman se pegaba a los muslos).
        "holgar_pantalon": 0.045,
        # Cordones de cuero marrón oscuro (los claros se veían blancos en Godot).
        "color_cordones": (0.1, 0.065, 0.04),
        # Cartucheras del cinturón con tapa, como en la referencia (sin tapa,
        # subdivididas, parecían bollos redondos).
        "tapas_bolsillos": True,
        # Como en la referencia: cinturón ancho (5,5 cm) casi negro, con dos
        # cartucheras a cada lado de la hebilla y dos atrás (con 4 sueltas a 45°
        # el cinturón se veía vacío), y la funda del muslo negra, alta y
        # pegada a la pierna (en metros: cuánto se sube y su distancia a la tela).
        "cuero_negro": True,
        "ancho_cinturon": 0.055,
        "cartucheras": (202, 230, 310, 338, 150, 30),
        # Borcegos de caña media como en la referencia (el borde a ~29 cm del
        # suelo); los de MakeHuman llegan a 34 cm y parecían botas de lluvia.
        "alto_botas": 0.29,
        # Mochila más llena y oscura que la de ella, como en la referencia: lona
        # oliva parda (medida (52, 44, 33) contra (91, 69, 51) del juego), 21 cm
        # de fondo en vez de 16 (de costado se veía una caja chata pegada a la
        # espalda), más panza abajo y cintas de 4 cm que se leen de lejos.
        # Cintas casi negras: con la lona más oscura, las grises de ella se
        # perdían en la bolsa.
        "mochila": {"fondo": 0.21, "panza": 1.8, "color_lona": (0.15, 0.105, 0.066), "ancho_cinta": 0.04,
                    "color_cinta": (0.06, 0.055, 0.05)},
        # Hebilla de marco rectangular de 6,5 x 5 cm, como en la referencia.
        "hebilla_marco": (0.065, 0.05),
        # Cadena fina oscura con una medalla chica (la de antes, de bronce y
        # 3,6 mm de grosor, llamaba la atención en el escote).
        # (El color es el del cordón de ella: el material se reusa por nombre.)
        "collar": {"grosor": 0.0011, "cordon": (0.05, 0.042, 0.036), "medalla": 0.0075},
        "funda": {"subir": 0.04, "separacion": 0.014},
        # Bigote y mentón tupidos y oscuros, la parte alta de la mejilla rala,
        # como en el recuadro ROSTRO.
        # Fase 9: más oscura, tupida solo en bigote y mentón, y rala en la
        # mejilla con la línea más baja, para que se funda con la piel. (Con
        # (0.075, 0.056, 0.045), rala 0.45 y la línea 8 mm abajo, en Godot era una
        # mancha gris pareja que llegaba al pómulo.)
        # (Con (0.045, 0.034, 0.028) y fuerza 0.88, en Godot un bloque gris parejo:
        # castaña oscura y algo menos cubriente, así se ve la piel debajo.)
        # La línea junto a la oreja sube hasta la patilla: con 2 cm más abajo quedaba
        # una franja de piel clara entre la barba y el pelo.
        # Vuelta 4: bigote y mentón tupidos y oscuros, costados ralos que se funden
        # en la piel (borde de 1,4 cm), la línea de la boca marcada y el bigote
        # tapando apenas el borde del labio. (Pareja y con borde de 7 mm, en
        # Godot era una mancha de un solo tono.)
        "barba": {"color": (0.055, 0.035, 0.024), "mejilla_rala": 0.6, "bajar_linea": -0.012, "fuerza": 0.86,
                  "borde": (-0.006, 0.008), "rala_lateral": 0.55, "linea_boca": 0.5, "bigote_labio": 0.0045},
        # Piel menos brillante: con 0.55 los brazos brillaban parejo, como plástico.
        "rugosidad_piel": 0.68,
        # Cejas tupidas pintadas debajo de las de MakeHuman (finas y claras).
        # (Con opacidad 0.85 y casi negras parecían de marcador.)
        # Vuelta 4: con algo de arco (3 mm), como en el ROSTRO: rectas y bajas
        # daban gesto de enojo.
        "ceja_pintada": {"color": (0.13, 0.09, 0.065), "grosor": (0.0068, 0.0036), "opacidad": 0.6, "arco": 0.003},
        "escote_abierto": True,
        "accesorios": ("cinturon", "funda", "reloj", "collar", "correas_mochila"),
        # En la referencia las correas de la mochila de Nicolás son de cuero.
        "correas_cuero": True,
        # Pelo ondulado medio largo hecho con tarjetas sobre short02 (tapa media
        # oreja y llega al cuello de la camisa), con unos mechones que caen
        # sobre la frente hacia su derecha, como en el recuadro ROSTRO.
        "pelo_tarjetas": [
            {
                # Castaño casi negro y en mechones ondulados que se separan, como
                # en la referencia vista de espaldas. (Con (0.2, 0.15, 0.115), 650
                # tarjetas finas de 2,1 cm y ondas de 1,8 cm, de espaldas se veía
                # una mancha castaña lisa.)
                # Fase 9: castaño oscuro, no negro, y menos volumen (con
                # (0.1, 0.072, 0.055) y volumen 0.36 era un casco casi negro).
                "clave_base": "short02", "color": (0.16, 0.115, 0.082), "cantidad": 520, "largo": (0.12, 0.21),
                "ancho": 0.026, "volumen": 0.15, "ondas": 2.6, "peinado": "_peinado_nicolas", "pegado": 0.08,
                "amplitud": 0.028, "mechones": (1, 3, 5),
            },
            {
                "clave_base": "short02", "color": (0.16, 0.115, 0.082), "cantidad": 14, "largo": (0.06, 0.1),
                "ancho": 0.018, "volumen": 0.25, "ondas": 1.5, "peinado": "_peinado_flequillo",
                "filtro": "_raices_flequillo", "nombre": "flequillo", "semilla": 5, "pegado": 0.025,
                "amplitud": 0.01, "mechones": (5, 7),
            },
        ],
        # Medidos contra la referencia en Godot: con (0.35, 0.34, 0.27) la camisa
        # salía caqui claro (el doble de luz que el oliva de la hoja) y con el
        # cargo de ella, (0.19, 0.155, 0.11), el pantalón salía más oscuro.
        "tenir": {
            # (Con (0.22, 0.225, 0.205) la camisa perdía el verde y se veía gris.)
            # (Con (0.22, 0.23, 0.19), y la textura de _tela, muy verde y saturada.)
            "elvs_male_shirt_untucked_bd1": (0.205, 0.215, 0.18),
            # Caqui oliva (con (0.32, 0.265, 0.2) quedaba claro y marrón; con
            # (0.27, 0.245, 0.18), verde; con (0.29, 0.25, 0.18), muslo en Godot
            # (81, 66, 46) contra (72, 60, 47) de la hoja: claro y amarillento.
            # Corregido por esa proporción y 5 % más oscuro.)
            "cortu_cargo_pants": (0.245, 0.218, 0.178),
            # Borcegos casi negros, con apenas el marrón del cuero, como en la
            # referencia (con (0.2, 0.125, 0.07) se veían marrón chocolate).
            "mindfront_shoes_biker_boots_male": (0.085, 0.066, 0.05),
            "short02": (0.16, 0.115, 0.082),
        },
    },
}

# "detalles_archivo": detalles calculados por programa, que reemplazan a los escritos a mano en la entrada.
for _datos in PERSONAJES.values():
    if "detalles_archivo" in _datos:
        import json as _json
        with open(os.path.join(RAIZ, _datos["detalles_archivo"])) as _f:
            _datos["detalles"] = _json.load(_f)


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


def _suavizar_codos(cuerpo, ancho=0.05):
    """Reparte el paso del brazo al antebrazo en ±"ancho" alrededor del codo.
    Con los pesos de MakeHuman el antebrazo pasaba de 0,46 a 1 en 2 cm justo
    en la articulación: al doblar el brazo, el codo se plegaba en una esquina
    finita. Solo toca vértices que dependen nada más que de esos dos huesos."""
    esqueleto = cuerpo.find_armature()
    grupos = cuerpo.vertex_groups
    # MakeHuman también tiene grupos que no son huesos ("body", "Left"...).
    de_huesos = {g.index for g in grupos if g.name in esqueleto.data.bones}
    for lado in ("l", "r"):
        brazo, antebrazo = grupos.get("upperarm_" + lado), grupos.get("lowerarm_" + lado)
        if brazo is None or antebrazo is None:
            continue
        huesos = esqueleto.data.bones
        mundo = esqueleto.matrix_world
        codo = mundo @ huesos["lowerarm_" + lado].head_local
        hacia_mano = (mundo @ huesos["lowerarm_" + lado].tail_local - codo).normalized()
        hacia_hombro = (mundo @ huesos["upperarm_" + lado].head_local - codo).normalized()
        for v in cuerpo.data.vertices:
            r = cuerpo.matrix_world @ v.co - codo
            s = (r.dot(hacia_mano) - r.dot(hacia_hombro)) / 2
            if abs(s) > 2 * ancho or (r - hacia_mano * r.dot(hacia_mano)).length > 0.08:
                continue
            pesos = {g.group: g.weight for g in v.groups if g.weight > 0.0 and g.group in de_huesos}
            total = sum(pesos.values())
            if total <= 0 or pesos.get(brazo.index, 0) + pesos.get(antebrazo.index, 0) < 0.99 * total:
                continue
            t = min(max((s + ancho) / (2 * ancho), 0.0), 1.0)
            t = t * t * (3 - 2 * t)
            antebrazo.add([v.index], total * t, "REPLACE")
            brazo.add([v.index], total * (1 - t), "REPLACE")


def crear(quien):
    datos = PERSONAJES[quien]
    _limpiar()
    cuerpo = HumanService.create_human(macro_detail_dict=datos["macro"])
    cuerpo.name = quien.capitalize()
    for target, valor in datos.get("detalles", {}).items():
        TargetService.load_target(cuerpo, TargetService.target_full_path(target), weight=valor, name=target)
    if "escala_cabeza" in datos:
        # Antes del esqueleto: los huesos de la cabeza se ubican con la forma.
        _escalar_cabeza(cuerpo, datos["escala_cabeza"])
    HumanService.add_builtin_rig(cuerpo, "game_engine")
    # Antes que la ropa: las prendas copian los pesos del cuerpo.
    _suavizar_codos(cuerpo)
    if "musculos_geometria" in datos:
        # Antes que la ropa: las prendas se ajustan sobre los músculos.
        _musculos_en_la_malla(cuerpo, datos["musculos_geometria"], datos.get("abdominales_geometria", 0.35))
    if "formas_propias" in datos:
        # Después de los músculos y antes de la ropa: las prendas se ajustan sobre esta forma.
        _formas_propias(cuerpo, datos["formas_propias"])
    if "craneo_ref3d" in datos:
        # Después de la cara y antes del pelo y la ropa, que se ajustan sobre el cráneo nuevo.
        _envolver_craneo(cuerpo, **datos["craneo_ref3d"])
    if "cabeza_ref3d" in datos:
        # La cabeza entera, cara incluida (reemplaza a craneo_ref3d). Antes del pelo y la ropa.
        _envolver_cabeza(cuerpo, **datos["cabeza_ref3d"])
    if "campo_puntos" in datos:
        # La malla de la cabeza hacia los puntos de la referencia. Antes de los ojos, el pelo y la ropa.
        _deformar_por_puntos(cuerpo, datos["campo_puntos"])
    if "cara_femenina" in datos:
        # Sobre la cabeza envuelta, antes del pelo y la ropa.
        _cara_femenina(cuerpo, **datos["cara_femenina"])
    if "subir_busto" in datos:
        # Antes del pliegue en U (que se mide desde la punta del busto).
        _subir_busto(cuerpo, *datos["subir_busto"])
    if "busto_en_u" in datos:
        # Antes que la ropa: la musculosa se ajusta sobre esta forma.
        _busto_en_u(cuerpo, *datos["busto_en_u"])
    if "volumen_busto" in datos:
        _volumen_busto(cuerpo, *datos["volumen_busto"])
    HumanService.set_character_skin(_ruta(datos["piel"]), cuerpo, skin_type="GAMEENGINE")
    ojos = HumanService.add_mhclo_asset(_ruta("eyes/high-poly/high-poly.mhclo"), cuerpo, asset_type="Eyes", subdiv_levels=0)
    for relativa, tipo in ((datos["cejas"], "Eyebrows"), (datos["pestanas"], "Eyelashes"), (datos["pelo"], "Hair")):
        HumanService.add_mhclo_asset(_ruta(relativa), cuerpo, asset_type=tipo, subdiv_levels=0)
    for relativa in datos["ropa"]:
        HumanService.add_mhclo_asset(_ruta(relativa), cuerpo, asset_type="Clothes", subdiv_levels=0)
    if "manga" in datos:
        _acortar_mangas(cuerpo, datos["manga"])
    if datos.get("alisar_bordes"):
        _alisar_bordes(cuerpo, datos["alisar_bordes"])
    if "escote_redondo" in datos:
        _escote_redondo(cuerpo, **datos["escote_redondo"])
    if "musculosa_corta" in datos:
        _acortar_musculosa(cuerpo, datos["musculosa_corta"])
    if "cenir_musculosa" in datos:
        _cenir_musculosa(cuerpo, *datos["cenir_musculosa"])
    if "tiro_alto" in datos:
        _subir_pantalon(cuerpo, datos["tiro_alto"])
    if "cenir_pantalon" in datos:
        _cenir_pantalon(cuerpo, *datos["cenir_pantalon"])
    if "holgar_pantalon" in datos:
        _holgar_pantalon(cuerpo, datos["holgar_pantalon"])
    if "alto_botas" in datos:
        _acortar_canas(cuerpo, datos["alto_botas"])
    _ajustar_canas(cuerpo)
    _meter_en_las_botas(cuerpo)
    _cordones(cuerpo, color=datos.get("color_cordones", (0.42, 0.33, 0.2)))
    # (Con la musculosa corta, su ruedo queda afuera: no se estira hasta el pantalón.)
    _tapar_debajo_del_pantalon(cuerpo, estirar_musculosa="musculosa_corta" not in datos, metida=datos.get("camisa_metida", False))
    if "mascara_lejos_del_borde" in datos:
        _mascara_lejos_del_borde(cuerpo, *datos["mascara_lejos_del_borde"])
    if "escote_redondo" in datos:
        _tela_sobre_la_piel(cuerpo, "tank")
        _tela_tensa_bajo_busto(cuerpo)
    _tapar_debajo_del_torso(cuerpo, **datos.get("tapar_torso", {}))
    if datos.get("barba"):
        _barba(cuerpo, bronceado=datos.get("bronceado", (0.95, 0.83, 0.72)), color_labios=datos.get("labios", (0.9, 0.74, 0.72)),
               **(datos["barba"] if isinstance(datos["barba"], dict) else {}))
    elif "bronceado" in datos:
        _barba(cuerpo, fuerza=0.0, bronceado=datos["bronceado"], color_labios=datos.get("labios", (0.9, 0.74, 0.72)))
    if "igualar_piel" in datos:
        # Después del bronceado y la barba: el cuerpo toma el tono de la cara.
        _igualar_piel(cuerpo, datos["igualar_piel"])
    if "labios_referencia" in datos:
        _labios_de_referencia(cuerpo, **datos["labios_referencia"])
    if "arrugas" in datos:
        _arrugas(cuerpo, **datos["arrugas"])
    if "ceja_pintada" in datos:
        _ceja_pintada(cuerpo, **datos["ceja_pintada"])
    if "musculos_y_tono" in datos:
        _musculos_y_tono(cuerpo, **datos["musculos_y_tono"])
    if "modelado_cara" in datos:
        _modelado_cara(cuerpo, datos["modelado_cara"], sombra_max=datos.get("sombra_max_cara", 1.0))
    if "rubor" in datos:
        _rubor(cuerpo, datos["rubor"])
    if "oscurecer_cejas" in datos:
        _oscurecer_cejas(cuerpo, datos["oscurecer_cejas"])
    if "ablandar_mejillas" in datos:
        _ablandar_mejillas(cuerpo, **datos["ablandar_mejillas"])
    if "contorno_ojos" in datos:
        _contorno_ojos(cuerpo, **datos["contorno_ojos"])
    if "tierra" in datos:
        _tierra_y_raspones(cuerpo, **datos["tierra"])
    _poros(cuerpo, datos.get("pecas", 0.0), datos.get("relieve_poros", 0.22),
           datos.get("pecas_cara", 0.0), datos.get("apagar_cara", 0.0))
    _rugosidad_piel(cuerpo, datos.get("rugosidad_piel", 0.55), datos.get("brillo_zona_t", 1.0))
    if datos.get("escote_abierto"):
        _escote_abierto(cuerpo)
    if datos.get("sin_dedos"):
        _sin_dedos(cuerpo)
    _mochila(cuerpo)  # antes: las correas se anclan a la bolsa
    _accesorios(cuerpo, datos.get("accesorios", ()), datos.get("caida_collar", 0.05), datos.get("cuero_negro", False), datos.get("collar"))
    _uv_detalle(cuerpo)
    for pieza, color in datos.get("tenir", {}).items():
        # La ropa queda opaca (el cargo de MakeHuman trae las rodillas rotas); el
        # pelo no, ni la camisa: su cuello y su ruedo están recortados por el alpha
        # de la textura (opaca, el recorte salía como un borde negro dentado).
        _tenir(bpy.data.objects[cuerpo.name + "." + pieza], color, opaco=datos["pelo"].find(pieza) < 0 and "shirt" not in pieza)
    _bolsillos_de_tela(cuerpo)  # después de teñir: toman el color de la prenda
    _dobladillo_mangas(cuerpo, *datos.get("puno_manga", (0.006, 0.006)))
    _pliegues(cuerpo)
    if "correas_mochila" in datos.get("accesorios", ()):
        # Después de los bolsillos y los pliegues de la camisa, para apoyarse
        # sobre ellos (antes, con los demás accesorios, en Nicolás la camisa y
        # sus bolsillos del pecho atravesaban las correas).
        # Ella: más hacia los costados (si no, bajan desde el busto y quedan en el
        # aire). Cortas daban la vuelta a la altura del brazo, que las atravesaba
        # en la pose de la escopeta: van hasta debajo de la axila, como las de él.
        es_ella = any("tank" in o.name for o in bpy.data.objects if o.name.startswith(cuerpo.name + "."))
        _correas_mochila(cuerpo, *datos.get("correas_mochila", (0.125, 0.26) if es_ella else (0.105, 0.27)))
    if "cola_de_caballo" in datos:
        # Antes que las demás tandas: saca la cola de MakeHuman, y sobre ella
        # nacían mechones de los costados que quedaban colgando bajo el atado.
        _cola_de_caballo(cuerpo, **datos["cola_de_caballo"])
    for tanda in datos.get("pelo_tarjetas", []):
        # Peinado y filtro van por nombre: PERSONAJES está antes que las funciones.
        tanda = dict(tanda, peinado=globals()[tanda["peinado"]])
        if "filtro" in tanda:
            tanda["filtro"] = globals()[tanda["filtro"]]
        _pelo_tarjetas(cuerpo, **tanda)
    if "borde_suave" in datos:
        _borde_suave(bpy.data.objects[cuerpo.name + "." + os.path.splitext(os.path.basename(datos["pelo"]))[0]], cuerpo, datos["borde_suave"])
    if "cuero_cabelludo" in datos:
        # Solo el pelo pegado al cráneo: con los mechones y el flequillo, que
        # cuelgan delante de la cara, se pintaba una máscara oscura en la frente
        # y la mejilla.
        pelos = [bpy.data.objects[cuerpo.name + "." + t["nombre"]] for t in datos.get("pelo_tarjetas", []) if t.get("pegado", 0) >= 0.1 and cuerpo.name + "." + t["nombre"] in bpy.data.objects]
        _cuero_cabelludo(cuerpo, pelos, *datos["cuero_cabelludo"])
    # Al final: la oclusión de la ropa cuenta los accesorios y el pelo. (Antes
    # iba _barro_y_polvo: un polvo claro parejo que dejaba el cargo amarillento.)
    _tela(cuerpo)
    _verificar_pesos(cuerpo.find_armature())
    print(quien, sorted(o.name for o in bpy.data.objects))
    return cuerpo, ojos


def _verificar_pesos(esqueleto):
    """Cada vértice de las mallas del personaje tiene que tener peso de algún
    hueso: sin peso, el exportador los cuelga de un "neutral_bone" y en el juego
    quedan quietos (picos en el pantalón). Pasó el 2026-11-22 en la primera
    construcción después de reabrir Blender (el muslo derecho del pantalón, las
    correas y la funda); construyendo otra vez en la misma sesión salió bien."""
    huesos = {b.name for b in esqueleto.data.bones}
    sin_peso = {}
    for o in bpy.data.objects:
        if o.type != "MESH" or o.find_armature() != esqueleto:
            continue
        indices = {g.index for g in o.vertex_groups if g.name in huesos}
        n = sum(1 for v in o.data.vertices if sum(g.weight for g in v.groups if g.group in indices) < 1e-4)
        if n:
            sin_peso[o.name] = n
    if sin_peso:
        raise RuntimeError("Vértices sin peso de ningún hueso (volver a construir): %s" % sin_peso)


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


def _acortar_canas(cuerpo, alto):
    """Caña más baja: lo que está por encima del tobillo (+4 cm) se comprime
    hacia abajo hasta que el borde queda a "alto" metros del suelo, siguiendo
    el eje de la pantorrilla. Va antes de _ajustar_canas, que después ciñe la
    caña a la pierna a su nueva altura (más angosta)."""
    botas = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name)
    esqueleto = cuerpo.find_armature()
    mundo, inversa = botas.matrix_world, botas.matrix_world.inverted()
    puntos = np.array([mundo @ v.co for v in botas.data.vertices])
    nuevos = puntos.copy()
    for lado in (1, -1):
        h = esqueleto.data.bones["calf_l" if lado > 0 else "calf_r"]
        a = np.array(esqueleto.matrix_world @ h.head_local)
        b = np.array(esqueleto.matrix_world @ h.tail_local)

        def eje(z):
            t = np.clip((z - a[2]) / (b[2] - a[2]), 0.0, 1.0)
            return a[:2] + t[:, None] * (b - a)[:2]
        suyos = np.nonzero(puntos[:, 0] * lado > 0.02)[0]
        tope = puntos[suyos, 2].max()
        desde = b[2] + 0.04  # b: la punta del hueso calf, en el tobillo
        if tope <= alto or alto <= desde:
            continue
        p = puntos[suyos]
        arriba = p[:, 2] > desde
        z = np.where(arriba, desde + (p[:, 2] - desde) * (alto - desde) / (tope - desde), p[:, 2])
        nuevos[suyos, :2] = p[:, :2] - eje(p[:, 2]) + eje(z)
        nuevos[suyos, 2] = z
    for v, p in zip(botas.data.vertices, nuevos):
        v.co = inversa @ Vector(p)
    botas.data.update()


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
    principales = [np.bincount(isla[bota[:, 0] * lado > 0.02]).argmax() for lado in (1, -1)]
    cuero = BVHTree.FromPolygons([Vector(p) for p in bota], [p.vertices for p in botas.data.polygons if isla[p.vertices[0]] in principales])
    bota = bota[np.isin(isla, principales)]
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
        # Lo que queda debajo del borde, por dentro del cuero en su mismo ángulo
        # (rayo desde afuera hacia el eje): el radio de arriba es el máximo en
        # ±20°, y atrás, donde la caña se angosta, el bajo asomaba como una punta.
        for k, i in enumerate(suyos):
            q = nuevos[i]
            if q[2] >= borde[k]:
                continue
            centro = Vector((q[0] - d[k][0] * escala[k], q[1] - d[k][1] * escala[k], q[2]))
            hacia = Vector((np.cos(a[k]), np.sin(a[k]), 0.0))
            golpe = cuero.ray_cast(centro + hacia * 0.3, -hacia, 0.3)[3]
            if golpe is None:
                continue
            r_cuero = 0.3 - golpe - 0.006
            r_ahora = float(np.hypot(q[0] - centro.x, q[1] - centro.y))
            if r_ahora > r_cuero > 0.01:
                nuevos[i, :2] = [centro.x + (q[0] - centro.x) * r_cuero / r_ahora, centro.y + (q[1] - centro.y) * r_cuero / r_ahora]
    for v, p in zip(pantalon.data.vertices, nuevos):
        v.co = inversa @ Vector(p)


SALIDA = RAIZ + "assets/modelos/personajes_realistas/"
SUBDIVIDIR = ("pants", "tank", "shirt", "boots", "gloves")
## Bolsillos y funda: cajas biseladas que con dos subdivisiones quedan como
## bolsas de tela o cuero (sin, el bisel de dos segmentos se veía escalonado).
## (La lona de la mochila ya llega subdividida de _mochila.)
REDONDEAR = ("bolsillos", "funda")
## Triángulos: proporción que deja un Decimate (colapso) después de la
## subdivisión, por trozo del nombre de la malla. Sobre una malla subdividida el
## colapso saca sobre todo vértices de zonas planas: con estas proporciones los
## renders de control se ven igual (fase 4, tarea 4.03; objetivo ~110.000 por
## personaje). PERSONAJES[quien]["aligerar"] cambia o agrega entradas.
## "cuerpo" se aplica solo debajo del cuello (grupo "aligerar"): cara, cabeza y
## cuello quedan como están, y la proporción es sobre la malla entera.
## (Con 0.5 en los ojalillos se veían hexágonos: quedan enteros, como el metal
## de la mochila. Botas: sin subdivisión la correa de la hebilla se veía
## inflada y la suela perdía el filo claro; con 0.4 o 0.25 la suela se aclaraba.)
ALIGERAR = {
    "cuerpo": 0.66, "boots": 0.5, "tank": 0.35, "shirt": 0.5, "gloves": 0.35,
    "mochila_lona": 0.25, "bolsillos": 0.2, "funda": 0.25,
}


def _aligerar(esqueleto, cuerpo, mallas, proporciones):
    """Agrega (una sola vez) el Decimate de ALIGERAR al final de cada malla."""
    for o in mallas:
        if o is cuerpo:
            proporcion = proporciones.get("cuerpo")
            if proporcion is not None and "aligerar" not in o.vertex_groups:
                # Peso 1 hasta 9 cm debajo de la base del cuello y 0 desde 3 cm
                # debajo: el cuello y la cabeza no se tocan.
                cuello = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
                grupo = o.vertex_groups.new(name="aligerar")
                for v in o.data.vertices:
                    peso = min(max((cuello - 0.03 - (o.matrix_world @ v.co).z) / 0.06, 0.0), 1.0)
                    if peso > 0:
                        grupo.add([v.index], peso, "REPLACE")
        else:
            proporcion = next((p for k, p in proporciones.items() if k != "cuerpo" and k in o.name), None)
        if proporcion is None or proporcion >= 1.0 or "Aligerar" in o.modifiers:
            continue
        diezmar = o.modifiers.new("Aligerar", "DECIMATE")
        diezmar.ratio = proporcion
        if o is cuerpo:
            diezmar.vertex_group = "aligerar"
            diezmar.use_symmetry = True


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
    quien = esqueleto.name.replace(".rig", "")
    cuerpo = bpy.data.objects.get(quien)
    _aligerar(esqueleto, cuerpo, mallas, {**ALIGERAR, **PERSONAJES.get(quien.lower(), {}).get("aligerar", {})})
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
        export_vertex_color="NAME", export_vertex_color_name="borde_pelo",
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



def _tapar_debajo_del_pantalon(cuerpo, estirar_musculosa=True, metida=False):
    """La ropa de MakeHuman es de pocos polígonos: al doblar las rodillas la piel
    atraviesa el pantalón y el borde de la musculosa asoma sobre la cintura.
    Se esconde la piel de las piernas debajo del pantalón (con una máscara, como
    hace MPFB con cada prenda) y se recorta la musculosa que queda adentro."""
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    alto = [(pantalon.matrix_world @ v.co).z for v in pantalon.data.vertices]
    arriba, abajo = max(alto), min(alto)
    piernas = {cuerpo.vertex_groups[h].index for h in ("pelvis", "thigh_l", "thigh_r", "calf_l", "calf_r") if h in cuerpo.vertex_groups}
    # El borde de arriba en cada sector (adelante está más abajo que atrás).
    tela = [pantalon.matrix_world @ v.co for v in pantalon.data.vertices]
    tela = [p for p in tela if p.z > arriba - 0.12]
    eje = sum(tela, start=Vector()) / len(tela)

    def borde_pantalon(p):
        k = int((np.arctan2(p.y - eje.y, p.x - eje.x) % (2 * np.pi)) / (2 * np.pi) * 24) % 24
        return bordes_pantalon[k]
    bordes_pantalon = _bordes_por_sector(tela, eje, 24, suavizado=2)
    grupo = cuerpo.vertex_groups.new(name="Delete.pantalon")
    escondidos = []
    for v, p in zip(cuerpo.data.vertices, _posiciones(cuerpo)):
        z = p.z
        if abajo + 0.02 < z < min(arriba - 0.04, borde_pantalon(p) - 0.035) and sum(g.weight for g in v.groups if g.group in piernas) > 0.5:
            escondidos.append(v.index)
        # La cintura debajo del borde (con tiro alto, la tela sube sobre la
        # piel del abdomen, que no pesa en la pelvis). Por sector: cortando a
        # la altura del borde de atrás, adelante quedaba un hueco oscuro sobre
        # el cinturón.
        elif arriba - 0.2 < z < borde_pantalon(p) - 0.035 and abs(p.x) < 0.25:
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
            if estirar_musculosa and falta > 0 and p.z < borde + 0.07:
                p.z -= falta * (1 - (p.z - borde) / 0.07)
                v.co = inversa @ p
        # Se mete hacia adentro solo lo que ya tapa el pantalón: arriba de su
        # borde, metida, dejaba ver la piel del cuerpo.
        if metida:
            # Camisa metida: desde 4 cm sobre el borde del pantalón la tela se
            # va acercando al pantalón (medido con un rayo desde el eje en cada
            # punto); lo tapa hasta 2,5 cm debajo del borde (detrás del
            # cinturón) y de ahí abajo queda por dentro. Solo achicar un 12 %
            # dejaba el faldón suelto por encima del cinturón; metida desde el
            # borde, asomaba la cintura dentada del pantalón.
            tela_pantalon = _superficie(pantalon)
            for v, p in zip(musculosa.data.vertices, puntos):
                tope = cintura[sector(p)]
                t = min(max((tope + 0.04 - p.z) / 0.05, 0.0), 1.0)
                if t <= 0:
                    continue
                hacia = Vector((p.x - centro.x, p.y - centro.y, 0.0))
                if hacia.length < 1e-4:
                    continue
                hacia.normalize()
                z = min(p.z, tope - 0.015)
                golpe = tela_pantalon.ray_cast(Vector((centro.x, centro.y, z)), hacia, 0.5)[0]
                if golpe is None:
                    continue
                r_tela = (Vector((golpe.x, golpe.y, 0)) - Vector((centro.x, centro.y, 0))).length
                r_tela += 0.006 if p.z > tope - 0.025 else -0.004
                r = (Vector((p.x, p.y, 0)) - Vector((centro.x, centro.y, 0))).length
                s = t * t * (3 - 2 * t)
                # Arriba se acerca o se aleja hasta tapar la cintura; abajo solo entra.
                objetivo = r + ((r_tela if p.z > tope - 0.025 else min(r, r_tela)) - r) * s
                p.x, p.y = centro.x + hacia.x * objetivo, centro.y + hacia.y * objetivo
                v.co = inversa @ p
        for v, p in zip(musculosa.data.vertices, puntos):
            if metida:
                break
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
        # (una franja dentada de piel justo arriba del pantalón). Con la
        # musculosa corta esa piel es la panza, a la vista.
        if not estirar_musculosa:
            return
        tronco = {cuerpo.vertex_groups[h].index for h in ("pelvis", "spine_01", "spine_02") if h in cuerpo.vertex_groups}
        puntos = [mundo @ v.co for v in musculosa.data.vertices]
        bordes = _suavizar([min((p.z for p in puntos if sector(p) == k), default=0.0) for k in range(sectores)], 2)
        cintura_piel = []
        for v, p in zip(cuerpo.data.vertices, _posiciones(cuerpo)):
            k = sector(p)
            if bordes[k] - 0.01 < p.z < cintura[k] + 0.06 and sum(g.weight for g in v.groups if g.group in tronco) > 0.5:
                cintura_piel.append(v.index)
        grupo.add(cintura_piel, 1.0, "REPLACE")


def _tapar_debajo_del_torso(cuerpo, margen=0.015, hasta=0.04, pendiente=0.0, alineada=0.5, hundido=0.005):
    """En las poses del juego la piel de los hombros y la espalda atravesaba la
    musculosa (y la camisa): se esconde la piel que la prenda tapa, es decir la
    que queda a menos de "hasta" por debajo de la tela, salvo a menos de
    "margen" de los bordes (cuello, sisas, ruedo), donde se vería el hueco y
    se hunde "hundido" debajo de la tela, más "pendiente" por cada metro que se
    aleja del borde (con un margen ancho, 5 mm no alcanzaban al moverse).
    Solo cuenta la piel que mira para el mismo lado que la tela (coseno de más
    de "alineada")."""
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

    def profundidades(semillas):
        """Lo que hay que caminar sobre la tela desde cada vértice hasta la
        semilla más cercana."""
        profundidad = [float("inf")] * len(bm.verts)
        cola = [(0.0, v.index) for v in semillas]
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
        return profundidad

    por_vertice = profundidades([v for v in bm.verts if any(e.is_boundary for e in v.link_edges)])
    caras = [[(v.co.copy(), por_vertice[v.index]) for v in f.verts] for f in bm.faces]

    def hondura_en(cara, punto):
        """Profundidad en el punto de la cara, ponderada por cercanía a sus
        vértices. (Con el mínimo de la cara, la primera fila junto al borde, de
        varios cm en esta malla rala, contaba como borde: esa piel no se hundía
        y asomaba en dientes a los lados del escote.)"""
        pesos = [1.0 / max((co - punto).length, 1e-4) ** 2 for co, _ in caras[cara]]
        return sum(w * h for w, (_, h) in zip(pesos, caras[cara])) / sum(pesos)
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
    hundible = {}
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
        if cerca is None or (v.co - cerca).length > hasta or normal.dot(v.normal) < alineada:
            continue
        afuera = (v.co - cerca).dot(normal)
        if not -hasta < afuera < 0.012:
            continue
        # Solo la piel que la tela tapa de verdad: un rayo por su normal, desde
        # 12 mm adentro (la que ya asoma también cuenta), cruza la tela. Por el
        # punto más cercano solamente, la piel justo afuera del escote se
        # escondía y quedaban huecos en dientes. (Con un rayo hacia atrás desde
        # afuera, chocaba con el ribete del escote y seguían los dientes.)
        if arbol.ray_cast(v.co - v.normal * 0.012, v.normal, hasta + 0.024)[0] is None:
            continue
        hondura = hondura_en(cara, cerca)
        if hondura >= margen:
            tapados.append(i)
            hundible[i] = -normal * (afuera + hundido + pendiente * hondura)
        elif hondura > 0.002 and afuera > -(hundido + pendiente * hondura):
            # Cerca del borde no se puede esconder (se vería el hueco): se hunde
            # por debajo de la tela, que subdividida se achica.
            hundir[i] = -normal * (afuera + hundido + pendiente * hondura)
    piel.free()
    # Esconder un vértice borra todas sus caras, también las que salen afuera
    # del borde de la tela: si tiene un vecino a la vista, se hunde en vez de
    # esconderse. (Junto a los breteles, la piel que asomaba entre los vértices
    # ralos de la musculosa se escondía y quedaban huecos en dientes.)
    cubiertos = set(tapados) | set(hundir)
    vecinos = {}
    for e in cuerpo.data.edges:
        a, b = e.vertices
        vecinos.setdefault(a, []).append(b)
        vecinos.setdefault(b, []).append(a)
    al_borde = [i for i in tapados if any(j not in cubiertos for j in vecinos.get(i, ()))]
    for i in al_borde:
        hundir[i] = hundible[i]
    tapados = [i for i in tapados if i not in set(al_borde)]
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
_MUSCULOS = {}


def _suave(a, b, x):
    """smoothstep: 0 antes de a, 1 después de b."""
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)


def _barba(cuerpo, color=(0.1, 0.078, 0.062), fuerza=0.88, bronceado=(0.95, 0.83, 0.72), color_labios=(0.9, 0.74, 0.72),
           mejilla_rala=0.0, bajar_linea=0.0, borde=(-0.002, 0.005), rala_lateral=0.0, linea_boca=0.0, bigote_labio=0.0035):
    """Barba corta y tupida pintada sobre la textura de la piel, como en la
    referencia: bigote unido a la barba del mentón, mejillas cubiertas por debajo
    de una línea limpia que sube de la comisura a la patilla, y por debajo de la
    mandíbula hasta el ángulo del cuello (con sombra de pocos días más allá).
    "mejilla_rala" aclara la parte alta de la mejilla (0: pareja) y
    "bajar_linea" baja esa línea junto a la patilla (m). "borde" (m, desde
    afuera hacia adentro) es el ancho del degradé del borde; "rala_lateral"
    aclara los costados (mejilla y mandíbula) dejando tupidos el bigote y el
    mentón; "linea_boca" oscurece la línea entre los labios y "bigote_labio"
    es cuánto del labio de arriba tapa el bigote (m).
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
            if abs(p.x) > x_comisura * 0.85 or p.z < z_labio_arriba - bigote_labio:
                return -1.0
            return min(p.z - (z_labio_arriba - bigote_labio), 0.004)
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
        # Los costados, más ralos que el bigote y el mentón.
        lateral = 1.0 - rala_lateral * _suave(x_comisura * 1.05, x_comisura * 1.05 + 0.025, abs(p.x))
        if abs(p.x) < x_comisura:
            return lateral
        return (1.0 - mejilla_rala * _suave(z_labio_abajo, z_labio_arriba + 0.02, p.z)) * lateral

    distancias = [densidad(v, p) for v, p in zip(vs, posiciones)]
    # Adentro, tupida; borde suave de ~6 mm y una sombra de pocos días que se
    # apaga en 2,5 cm (más en el cuello que en la mejilla, como en la referencia).
    valores = [max(_suave(borde[0], borde[1], d) * espesor(p), 0.22 * _suave(-0.025, 0.0, d)) if d > -0.5 else 0.0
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
    if linea_boca:
        # La línea entre los labios, a la altura de las comisuras: sin ella la
        # boca se veía como un óvalo rosado.
        z_linea = comisura.z
        linea = np.zeros((alto, ancho), dtype=np.float32)
        en_linea = [float(np.exp(-((p.z - z_linea) / 0.0018) ** 2)) if en(v, "lips") and abs(p.x) < x_comisura * 1.02 else 0.0
                    for v, p in zip(vs, posiciones)]
        for cara in cuerpo.data.polygons:
            vals = [en_linea[i] for i in cara.vertices]
            if max(vals) <= 0:
                continue
            puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
            for k in range(1, len(puntos) - 1):
                _rellenar_triangulo(linea, puntos[0], puntos[k], puntos[k + 1], (vals[0], vals[k], vals[k + 1]))
        px[..., :3] *= (1 - linea_boca * linea)[..., None]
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


def _ceja_pintada(cuerpo, color, grosor=(0.0065, 0.003), opacidad=0.85, arco=0.0, tono_cerca=False, subir=0.0):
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
    if tono_cerca:
        # Cabeza envuelta: el tono de la frente aclaraba una banda sobre la ceja que en el juego
        # se veía como un arco claro. El de la piel justo encima de la banda, por columna de x,
        # y el borde de la banda más suave.
        cerca = adelante & (np.abs(Z - zc - 0.018) < 0.003) & (ax < x1 + 0.01)
        tono = np.median(px[cerca, :3], axis=0)
        banda = np.exp(-((Z - zc - 0.003) / 0.009) ** 2) * en_x * adelante
    px[..., :3] += (tono - px[..., :3]) * banda[..., None]
    t = np.clip((ax - x0) / (x1 - x0), 0, 1)
    zc = zc + arco * np.sin(np.pi * t / 1.3) + subir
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


def _mapa_de_vertices(cuerpo, valores, z_min=-10.0):
    """Como _mapa_de_posiciones, pero para cualquier valor por vértice
    (valores: N x k) y todos los canales de una pasada. Devuelve la máscara de
    píxeles con piel y un arreglo alto x ancho x k."""
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    ancho, alto = nodo.image.size
    valores = np.asarray(valores, dtype=np.float32)
    mapa = np.zeros((alto, ancho, valores.shape[1]), dtype=np.float32)
    hay = np.zeros((alto, ancho), dtype=bool)
    uv = cuerpo.data.uv_layers.active.data
    posiciones = _posiciones(cuerpo)
    for cara in cuerpo.data.polygons:
        if min(posiciones[i].z for i in cara.vertices) < z_min:
            continue
        indices = list(cara.vertices)
        puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
        for k in range(1, len(puntos) - 1):
            a, b, c = puntos[0], puntos[k], puntos[k + 1]
            x0, x1 = int(max(min(a[0], b[0], c[0]), 0)), int(min(max(a[0], b[0], c[0]) + 1, ancho))
            y0, y1 = int(max(min(a[1], b[1], c[1]), 0)), int(min(max(a[1], b[1], c[1]) + 1, alto))
            d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
            if x1 <= x0 or y1 <= y0 or abs(d) < 1e-9:
                continue
            xs, ys = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
            l1 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / d
            l2 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / d
            adentro = (l1 >= -0.02) & (l2 >= -0.02) & (l1 + l2 <= 1.02)
            v = (l1[..., None] * valores[indices[0]] + l2[..., None] * valores[indices[k]]
                 + (1 - l1 - l2)[..., None] * valores[indices[k + 1]])
            mapa[y0:y1, x0:x1][adentro] = v[adentro]
            hay[y0:y1, x0:x1][adentro] = True
    return hay, mapa


def _bulto(t, phi, t0, ancho_t, phi0, ancho_phi):
    """Un músculo: bulto suave (0 a 1) en coordenadas del hueso, "t" a lo largo
    (0 en la cabeza del hueso, 1 en la cola) y "phi" alrededor (grados)."""
    dphi = (phi - phi0 + 180.0) % 360.0 - 180.0
    q = 1.0 - ((t - t0) / ancho_t) ** 2 - (dphi / ancho_phi) ** 2
    return np.clip(q, 0.0, 1.0) ** 1.5


def _coordenadas_hueso(Q, huesos, hueso):
    """Coordenadas de los puntos Q (..., 3) respecto de un hueso: t a lo largo
    (0 en la cabeza, 1 en la cola), phi alrededor (grados: 0 adelante, 90
    afuera, 180 atrás, -90 hacia el cuerpo) y la distancia al eje."""
    cabeza, cola = (np.array(tuple(x), dtype=np.float32) for x in huesos[hueso])
    eje = cola - cabeza
    largo = float(np.linalg.norm(eje))
    eje /= largo
    frente = np.array([0.0, -1.0, 0.0], dtype=np.float32)
    frente -= eje * frente.dot(eje)
    frente /= np.linalg.norm(frente)
    afuera = np.cross(eje, frente)
    if afuera[0] < 0:
        afuera = -afuera
    r = Q - cabeza
    t = r @ eje / largo
    r = r - (r @ eje)[..., None] * eje
    return t, np.degrees(np.arctan2(r @ afuera, r @ frente)), np.linalg.norm(r, axis=-1)


def _relieve_muscular(Q, huesos, abdominales=1.0, piernas=0.0):
    """Relieve de los músculos (m) en los puntos Q (..., 3), todos del lado
    izquierdo (x >= 0; el cuerpo es simétrico): brazos, por "abdominales" el
    abdomen y por "piernas" muslos, gemelos y la parte de abajo del glúteo.
    Devuelve también las coordenadas del brazo y del antebrazo, con su máscara."""
    t, phi, radio = _coordenadas_hueso(Q, huesos, "upperarm_l")
    brazo = np.clip((0.085 - radio) / 0.02, 0, 1) * (t > -0.35) * (t < 1.1)
    relieve = brazo * (
        0.0038 * _bulto(t, phi, 0.1, 0.36, 95.0, 125.0)     # deltoides, la "V" que baja por afuera
        + 0.0035 * _bulto(t, phi, 0.62, 0.3, -10.0, 55.0)   # bíceps
        + 0.003 * _bulto(t, phi, 0.42, 0.28, 140.0, 40.0)   # tríceps, cabeza lateral
        + 0.003 * _bulto(t, phi, 0.38, 0.32, -150.0, 45.0)  # tríceps, cabeza larga
    )
    t2, phi2, radio2 = _coordenadas_hueso(Q, huesos, "lowerarm_l")
    antebrazo = np.clip((0.07 - radio2) / 0.02, 0, 1) * (t2 > -0.1) * (t2 < 1.0)
    relieve = relieve + antebrazo * (
        0.002 * _bulto(t2, phi2, 0.22, 0.3, 60.0, 50.0)     # braquiorradial
        + 0.002 * _bulto(t2, phi2, 0.25, 0.32, 160.0, 60.0)  # extensores
        + 0.002 * _bulto(t2, phi2, 0.2, 0.3, -60.0, 60.0)    # flexores
    )
    if abdominales:
        relieve = relieve + abdominales * _abdomen(Q, huesos)
    if piernas:
        relieve = relieve + piernas * _piernas(Q, huesos)
    return relieve, (t, phi, brazo), (t2, phi2, antebrazo)


# Glúteo en _piernas: (m, t del centro, ancho en t, ancho en grados). Cuerpo 3: un volumen
# redondo y ancho, centrado abajo. (Cuerpo 2: con 6 mm abajo y 3 mm menos arriba la cara de atrás
# quedaba chata y vertical, con un quiebre abajo, como una caja.) (Con 5 mm a t 0.05 salía 0,067
# atrás del tobillo contra 0,056; con 3 mm el punto más saliente subía a 0,452.)
GLUTEO = (0.0045, 0.13, 0.2, 70.0)
# Gemelo: cabeza interna, externa (m), ancho en grados y surco entre las dos (m). Cuerpo 3: más
# marcadas, más juntas y con el surco; de espaldas casi no se separaban. (Cuerpo 2: 3,5, 3, 40°.)
GEMELO = (0.0065, 0.0055, 30.0, 0.003)


def _piernas(Q, huesos):
    """Músculos de las piernas como en la referencia corporal (cuerpo 2): de
    MakeHuman salen lisas, como tubos. Cuádriceps (recto, vasto lateral y la
    gota del vasto medial sobre la rodilla), isquiotibiales, las dos cabezas
    del gemelo, el tibial y la parte de abajo del glúteo (empuja hacia atrás
    el punto más saliente, que de perfil quedaba alto: 0,446 de la altura
    contra 0,488)."""
    t, phi, radio = _coordenadas_hueso(Q, huesos, "thigh_l")
    muslo = np.clip((0.16 - radio) / 0.03, 0, 1) * (t > -0.15) * (t < 1.05) * np.clip((Q[..., 0] - 0.01) / 0.02, 0, 1)
    relieve = muslo * (
        0.0025 * _bulto(t, phi, 0.45, 0.4, 10.0, 35.0)       # recto anterior
        + 0.0025 * _bulto(t, phi, 0.5, 0.45, 75.0, 40.0)    # vasto lateral
        + 0.003 * _bulto(t, phi, 0.82, 0.16, -40.0, 35.0)   # vasto medial (la gota)
        + 0.002 * _bulto(t, phi, 0.5, 0.4, -175.0, 45.0)    # isquiotibiales
        + GLUTEO[0] * _bulto(t, phi, GLUTEO[1], GLUTEO[2], 178.0, GLUTEO[3])   # glúteo
    )
    t2, phi2, radio2 = _coordenadas_hueso(Q, huesos, "calf_l")
    pierna = np.clip((0.08 - radio2) / 0.02, 0, 1) * (t2 > -0.05) * (t2 < 0.9)
    return relieve + pierna * (
        GEMELO[0] * _bulto(t2, phi2, 0.3, 0.22, -150.0, GEMELO[2])  # gemelo, cabeza interna
        + GEMELO[1] * _bulto(t2, phi2, 0.27, 0.2, 150.0, GEMELO[2])  # gemelo, cabeza externa
        - GEMELO[3] * _bulto(t2, phi2, 0.3, 0.2, 180.0, 14.0)        # surco entre las dos cabezas
        + 0.0015 * _bulto(t2, phi2, 0.3, 0.35, 20.0, 25.0)  # tibial anterior
    )


def _borde(t, phi, t0, ancho_t, phi0, ancho_phi, e=0.6):
    """Como _bulto, pero con el borde marcado (exponente menor que 1): el
    músculo sube rápido desde su contorno, así se lee el corte con el vecino."""
    dphi = (phi - phi0 + 180.0) % 360.0 - 180.0
    q = 1.0 - ((t - t0) / ancho_t) ** 2 - (dphi / ancho_phi) ** 2
    return np.clip(q, 0.0, 1.0) ** e


def _definicion(Q, huesos):
    """Cuerpo 4 (fase 9): la separación entre músculos, en metros, aparte de
    _relieve_muscular (que da el volumen). Devuelve (grueso, fino): grueso son
    formas del ancho de la malla (aristas de 2 a 4 cm en las piernas: la rótula,
    la gota del vasto interno, las cabezas del gemelo, el pico del bíceps), y
    va a la forma; fino son los surcos entre músculos (1 a 2 cm de ancho), que
    la malla no sostiene y van al normal map (_musculos_y_tono)."""
    x, z = Q[..., 0], Q[..., 2]
    t, phi, radio = _coordenadas_hueso(Q, huesos, "upperarm_l")
    brazo = np.clip((0.085 - radio) / 0.02, 0, 1) * (t > -0.35) * (t < 1.1)
    dphi = (phi - 90.0 + 180.0) % 360.0 - 180.0
    borde_v = 0.47 - 0.0022 * np.abs(dphi)     # borde de abajo del deltoides, en V hacia afuera
    grueso = brazo * (
        DEF_BRAZO[2] * _borde(t, phi, 0.15, 0.2, 30.0, 32.0)     # deltoides, cabeza anterior
        + DEF_BRAZO[2] * _borde(t, phi, 0.2, 0.24, 95.0, 34.0)   # cabeza media
        + DEF_BRAZO[2] * _borde(t, phi, 0.17, 0.2, 160.0, 32.0)  # cabeza posterior
        + DEF_BRAZO[2] * _borde(t, phi, 0.64, 0.2, -15.0, 42.0)  # bíceps
        + DEF_BRAZO[2] * _borde(t, phi, 0.5, 0.2, 135.0, 32.0)   # tríceps, cabeza lateral
        + DEF_BRAZO[2] * _borde(t, phi, 0.45, 0.24, -160.0, 35.0)  # tríceps, cabeza larga
    )
    fino = brazo * (
        - DEF_BRAZO[0] * _bulto(t, phi, 0.17, 0.17, 62.0, 12.0)   # surco: cabeza anterior / media
        - DEF_BRAZO[0] * _bulto(t, phi, 0.17, 0.17, 128.0, 12.0)  # surco: cabeza media / posterior
        - DEF_BRAZO[1] * np.exp(-((t - borde_v) / 0.035) ** 2) * (np.abs(dphi) < 95)  # borde del deltoides
        - DEF_BRAZO[0] * _bulto(t, phi, 0.72, 0.18, 95.0, 12.0)   # surco bíceps / tríceps, afuera
        - DEF_BRAZO[0] * _bulto(t, phi, 0.68, 0.2, -95.0, 12.0)   # surco bíceps / tríceps, adentro
        - DEF_BRAZO[0] * _bulto(t, phi, 0.85, 0.12, 175.0, 30.0)  # tendón plano del tríceps
    )
    t, phi, radio = _coordenadas_hueso(Q, huesos, "thigh_l")
    lado = np.clip((x - 0.01) / 0.02, 0, 1)
    muslo = np.clip((0.16 - radio) / 0.03, 0, 1) * (t > -0.15) * (t < 1.05) * lado
    grueso = grueso + muslo * (
        DEF_MUSLO[0] * _borde(t, phi, 0.5, 0.33, 8.0, 24.0)       # recto anterior
        + DEF_MUSLO[0] * _borde(t, phi, 0.55, 0.36, 65.0, 30.0)   # vasto externo
        + DEF_MUSLO[1] * _borde(t, phi, 0.84, 0.12, -45.0, 35.0)  # vasto interno (la gota)
    )
    fino = fino + muslo * (
        - DEF_MUSLO[2] * _bulto(t, phi, 0.62, 0.28, 35.0, 12.0)   # surco recto / vasto externo
        - DEF_MUSLO[2] * _bulto(t, phi, 0.76, 0.16, -20.0, 12.0)  # surco recto / vasto interno
        - 0.6 * DEF_MUSLO[2] * _bulto(t, phi, 0.45, 0.35, -62.0, 12.0)  # sartorio, adentro
    )
    rodilla = np.clip((0.1 - radio) / 0.02, 0, 1) * (t > 0.85) * (t < 1.22) * lado
    grueso = grueso + rodilla * DEF_RODILLA[0] * _borde(t, phi, 1.0, 0.06, 2.0, 35.0)   # rótula
    fino = fino - rodilla * DEF_RODILLA[1] * (
        _bulto(t, phi, 0.92, 0.03, 0.0, 35.0)                    # sobre la rótula (tendón)
        + _bulto(t, phi, 1.09, 0.05, 38.0, 15.0)                 # costados del tendón rotuliano
        + _bulto(t, phi, 1.09, 0.05, -38.0, 15.0)
    )
    # Pliegue del glúteo: sube de adentro hacia afuera, solo atrás. Ancho en la forma
    # (con la cola del glúteo arriba), angosto en el normal map.
    atras = (np.abs((phi + 360.0) % 360.0 - 180.0) < 70) * 1.0
    z_pliegue = PLIEGUE[1] + 0.35 * np.clip(x - 0.03, 0, None)
    hacia_afuera = np.clip((0.15 - x) / 0.04, 0, 1) * np.clip((x - 0.012) / 0.012, 0, 1)
    zona = atras * hacia_afuera * (t > -0.2) * (t < 0.4)
    grueso = grueso + zona * (PLIEGUE[3] * np.exp(-((z - z_pliegue - 0.035) / 0.03) ** 2)
                              - PLIEGUE[0] * np.exp(-((z - z_pliegue) / 0.025) ** 2))
    fino = fino - zona * 0.7 * PLIEGUE[0] * np.exp(-((z - z_pliegue) / PLIEGUE[2]) ** 2)
    t2, phi2, radio2 = _coordenadas_hueso(Q, huesos, "calf_l")
    pierna = np.clip((0.08 - radio2) / 0.02, 0, 1) * (t2 > -0.05) * (t2 < 0.9)
    grueso = grueso + pierna * (
        DEF_GEMELO[0] * _borde(t2, phi2, 0.31, 0.21, -138.0, 42.0)  # cabeza interna, borde marcado
        + DEF_GEMELO[0] * _borde(t2, phi2, 0.27, 0.18, 130.0, 40.0)  # cabeza externa
        + DEF_GEMELO[2] * _borde(t2, phi2, 0.5, 0.2, -110.0, 25.0)  # sóleo, adentro
        + DEF_GEMELO[2] * _borde(t2, phi2, 0.48, 0.2, 105.0, 25.0)  # sóleo, afuera
    )
    fino = fino - pierna * DEF_GEMELO[1] * _bulto(t2, phi2, 0.3, 0.2, 180.0, 12.0)  # surco entre las cabezas
    return grueso, fino


# Cuerpo 4 (_definicion), en metros. Brazo: surcos, borde del deltoides, cabezas del deltoides,
# bíceps y tríceps.
DEF_BRAZO = (0.002, 0.004, 0.004)
# Muslo: recto y vasto externo, gota del vasto interno, surcos.
DEF_MUSLO = (0.004, 0.008, 0.003)
# Rodilla: rótula, hundidos alrededor.
DEF_RODILLA = (0.008, 0.002)
# Pliegue del glúteo: profundidad, altura (m) adentro, medio ancho en el normal map (m),
# la cola del glúteo arriba del pliegue.
PLIEGUE = (0.006, 0.84, 0.012, 0.005)
# Gemelos: cabezas con borde, surco, sóleo a los costados.
DEF_GEMELO = (0.008, 0.003, 0.005)


def _trapecio(Q, huesos):
    """El trapecio de arriba (0 a 1): el bulto entre la base del cuello y el
    hombro, arriba y algo hacia atrás, más alto cerca del cuello (a un tercio
    del camino al hombro). MakeHuman no tiene un target para él: sin esto, del
    cuello al hombro la línea caía recta y el cuello se veía largo y fino."""
    x, y, z = Q[..., 0], Q[..., 1], Q[..., 2]
    cuello, hombro = huesos["neck_01"][0], huesos["upperarm_l"][0]
    s = np.clip((x - 0.035) / (hombro.x - 0.045), 0.0, 1.0)
    a_lo_largo = s ** 0.7 * (1.0 - s) ** 1.3 / 0.274
    # Solo la cara de arriba: por encima de la recta del cuello al hombro.
    linea = cuello.z - 0.01 - (cuello.z - hombro.z) * s
    arriba = np.clip((z - linea) / 0.03, 0.0, 1.0) * np.clip((cuello.z + 0.07 - z) / 0.04, 0.0, 1.0)
    atras = np.exp(-((y - cuello.y - 0.015) / 0.05) ** 2)
    return a_lo_largo * arriba * atras


def _abdomen(Q, huesos):
    """Abdominales como en la referencia corporal: los dos rectos con la línea
    alba en el medio y tres intersecciones tendinosas (en el ombligo y arriba),
    la línea semilunar al costado y los oblicuos sobre la cresta ilíaca."""
    x, y, z = Q[..., 0], Q[..., 1], Q[..., 2]
    abajo = huesos["pelvis"][0].z + 0.04   # sobre el pubis
    arriba = huesos["spine_03"][0].z + 0.04  # debajo de las costillas
    u = (z - abajo) / (arriba - abajo)
    vertical = np.clip(u / 0.15, 0, 1) * np.clip((1.08 - u) / 0.15, 0, 1)
    frente = np.clip((-0.06 - y) / 0.03, 0, 1)
    recto = np.exp(-((x - 0.036) / 0.024) ** 2)
    alba = np.exp(-(x / 0.006) ** 2)
    # Las intersecciones solo del ombligo para arriba (u ~0.45).
    lineas = sum(np.exp(-((u - c) / 0.035) ** 2) for c in (0.45, 0.66, 0.86)) * np.clip((x - 0.004) / 0.01, 0, 1)
    semilunar = np.exp(-((x - 0.078) / 0.008) ** 2)
    oblicuo = np.exp(-((x - 0.105) / 0.022) ** 2) * np.exp(-((u - 0.3) / 0.3) ** 2)
    return frente * vertical * (
        0.002 * recto - 0.0012 * alba - 0.0009 * lineas * (x < 0.065) - 0.001 * semilunar + 0.0015 * oblicuo)


def _deformar_por_puntos(cuerpo, archivo):
    """Deforma la cabeza con el campo de desplazamiento de "archivo" (shape key "Ajuste.puntos"): niveles de
    gaussianas simétricas y tallados de mandíbula, perfil y contorno (tools/campo_puntos.py), calculados contra la
    referencia de puntos del personaje. Corre después del esqueleto y los músculos (los huesos no se mueven) y
    antes de los ojos, el pelo y la ropa, que se ajustan sobre la forma nueva. Los globos de los ojos (grupos
    helper-*-eye) se mueven enteros con el promedio del borde de sus párpados."""
    import importlib.util
    import json
    spec = importlib.util.spec_from_file_location("campo_puntos", os.path.join(RAIZ, "tools/campo_puntos.py"))
    campo = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(campo)
    with open(os.path.join(RAIZ, archivo)) as f:
        datos = json.load(f)
    n = len(cuerpo.data.vertices)

    def grupo(nombre):
        i = cuerpo.vertex_groups[nombre].index
        return np.array([v.index for v in cuerpo.data.vertices if any(g.group == i for g in v.groups)])

    claves = cuerpo.data.shape_keys
    base = np.empty(n * 3, np.float32)
    claves.reference_key.data.foreach_get("co", base)
    base = base.reshape(n, 3)
    mezcla = base.astype(np.float64)
    otra = np.empty(n * 3, np.float32)
    for clave in claves.key_blocks:
        if clave is claves.reference_key or clave.value == 0 or clave.mute:
            continue
        clave.data.foreach_get("co", otra)
        mezcla = mezcla + (otra.reshape(n, 3) - base) * clave.value
    M = np.array(cuerpo.matrix_world, np.float64)
    antes = mezcla @ M[:3, :3].T + M[:3, 3]
    ojos = [grupo("helper-l-eye"), grupo("helper-r-eye")]
    if antes[ojos[0]][:, 0].mean() < 0:      # primero el izquierdo de la persona, que está en x > 0
        ojos.reverse()
    rigidos = [(ojos[0], np.array(datos["parpados"]["I"])), (ojos[1], np.array(datos["parpados"]["D"]))]
    despues = campo.aplicar(antes, datos["niveles"], rigidos, aristas=np.array([tuple(e.vertices) for e in cuerpo.data.edges]),
                            piel=grupo("body"))
    delta = (despues - antes) @ np.linalg.inv(M[:3, :3]).T
    clave = cuerpo.shape_key_add(name="Ajuste.puntos", from_mix=False)
    clave.data.foreach_set("co", (base + delta).astype(np.float32).ravel())
    clave.value = 1.0
    cuerpo.data.update()


def _escalar_cabeza(cuerpo, factor):
    """Agranda la cabeza entera por igual (shape key "Ajuste.cabeza") desde la
    articulación de la cabeza, con una transición suave a lo largo del cuello
    (entre las articulaciones auxiliares joint-neck y joint-head de la malla
    base: corre antes del esqueleto). Los targets head-scale-* no alcanzan, y
    el vertical solo alarga la cara: la cabeza de la hoja de referencia mide
    1/7 de la altura y la de MakeHuman, 1/8."""
    posiciones = _posiciones(cuerpo)

    def centro(nombre):
        grupo = cuerpo.vertex_groups[nombre].index
        puntos = [posiciones[v.index] for v in cuerpo.data.vertices if any(g.group == grupo for g in v.groups)]
        return sum(puntos, Vector()) / len(puntos)
    cabeza, cuello = centro("joint-head"), centro("joint-neck")
    inversa = cuerpo.matrix_world.inverted().to_3x3()
    clave = cuerpo.shape_key_add(name="Ajuste.cabeza", from_mix=False)
    for i, p in enumerate(posiciones):
        if abs(p.x) > 0.15 or p.z <= cuello.z:
            continue
        t = min((p.z - cuello.z) / (cabeza.z - cuello.z), 1.0)
        peso = t * t * (3 - 2 * t)
        clave.data[i].co += inversa @ ((p - cabeza) * (factor - 1.0) * peso)
    clave.value = 1.0


def _subir_busto(cuerpo, metros=0.035, radio=0.13, adelante=0.0):
    """Sube el busto "metros" (shape key "Ajuste.subir_busto"): la piel
    adelante del pecho, alrededor de la punta de cada lado, sube más cuanto
    más cerca está de la punta (caída suave hasta "radio"). Con el target
    breast-trans-up al máximo la punta todavía quedaba unos 3,5 cm más baja
    que en la referencia y el busto se veía caído."""
    posiciones = _posiciones(cuerpo)
    inversa = cuerpo.matrix_world.inverted().to_3x3()
    clave = cuerpo.shape_key_add(name="Ajuste.subir_busto", from_mix=False)
    puntas = [min((p for p in posiciones if p.x * lado > 0.02 and abs(p.x) < 0.16 and 1.05 < p.z < 1.35), key=lambda p: p.y) for lado in (1, -1)]
    for i, p in enumerate(posiciones):
        # Desde la punta más cercana (sin cortar por lado: en la línea del
        # medio quedaba un escalón).
        punta = min(puntas, key=lambda q: (p - q).length)
        d = (p - punta).length
        if d >= radio or p.y > punta.y + 0.12:
            continue
        t = 1 - d / radio
        s = t * t * (3 - 2 * t)
        # Y "adelante" metros hacia adelante (-y), con la misma caída.
        clave.data[i].co += inversa @ Vector((0, -adelante * s, metros * s))
    clave.value = 1.0


def _volumen_busto(cuerpo, radio=0.08, fuerza=1.0, abajo=0.01, borde=1.9, suavizar=4):
    """Busto redondo (shape key "Ajuste.volumen_busto"): cada pecho se rellena
    hacia una esfera de "radio" metros con centro detrás de su punta (y
    "abajo" más bajo). Solo rellena (la piel que ya sale de la esfera queda),
    se desvanece hasta "borde" radios y hacia la espalda, y el desplazamiento
    se suaviza entre vértices vecinos."""
    posiciones = _posiciones(cuerpo)
    inversa = cuerpo.matrix_world.inverted().to_3x3()
    clave = cuerpo.shape_key_add(name="Ajuste.volumen_busto", from_mix=False)
    puntas = [min((p for p in posiciones if p.x * lado > 0.02 and abs(p.x) < 0.16 and 1.05 < p.z < 1.4), key=lambda p: p.y) for lado in (1, -1)]
    desplazamiento = [Vector() for _ in posiciones]
    for i, p in enumerate(posiciones):
        punta = min(puntas, key=lambda q: (p - q).length)
        v = p - (punta + Vector((0, radio, -abajo)))
        d = v.length
        if d >= radio or d < 1e-5 or v.y > 0.02:
            continue
        w = min(1.0, (radio * borde - d) / (radio * (borde - 1)))
        w = w * w * (3 - 2 * w) * min(1.0, max(0.0, (0.02 - v.y) / 0.04))
        desplazamiento[i] = v.normalized() * (radio - d) * w * fuerza
    vecinos = [[] for _ in posiciones]
    for e in cuerpo.data.edges:
        a, b = e.vertices
        vecinos[a].append(b)
        vecinos[b].append(a)
    for _ in range(suavizar):
        desplazamiento = [d * 0.5 + sum((desplazamiento[j] for j in vecinos[i]), Vector()) * (0.5 / len(vecinos[i])) if vecinos[i] else d
                          for i, d in enumerate(desplazamiento)]
    for i, d in enumerate(desplazamiento):
        clave.data[i].co += inversa @ d
    clave.value = 1.0


def _busto_en_u(cuerpo, alto=0.05, ancho=0.07):
    """Pliegue de abajo de cada pecho en U (shape key "Ajuste.busto"): debajo
    de la punta del busto, la piel sube más cuanto más lejos queda de la punta
    hacia los costados (hasta "alto" a "ancho" metros), y se desvanece abajo,
    en las costillas, y hacia afuera. Con la línea horizontal de MakeHuman el
    busto se veía triangular, con el borde de abajo chato. (Recortarlo contra
    una esfera no hacía nada: el busto ya entraba en ella.)"""
    posiciones = _posiciones(cuerpo)
    inversa = cuerpo.matrix_world.inverted().to_3x3()
    clave = cuerpo.shape_key_add(name="Ajuste.busto", from_mix=False)
    for lado in (1, -1):
        punta = min((p for p in posiciones if p.x * lado > 0.02 and abs(p.x) < 0.16 and 1.05 < p.z < 1.35), key=lambda p: p.y)
        for i, p in enumerate(posiciones):
            if p.x * lado <= 0.0 or p.y > punta.y + 0.1:
                continue
            dx, bajo = abs(p.x - punta.x), punta.z - p.z
            if dx > ancho * 1.3 or not 0 < bajo < 0.12:
                continue
            subir = (alto * min(dx / ancho, 1.0) ** 2 * min(bajo / 0.07, 1.0)
                     * min(max((0.12 - bajo) / 0.03, 0.0), 1.0) * min(max((ancho * 1.3 - dx) / (ancho * 0.3), 0.0), 1.0))
            clave.data[i].co += inversa @ Vector((0, 0, subir))
    clave.value = 1.0


def _musculos_en_la_malla(cuerpo, fuerza=1.0, abdominales=0.35):
    """Los mismos músculos que pinta _musculos_y_tono, pero en la forma: una
    shape key ("Ajuste.musculos") que empuja la piel por su normal, así el
    contorno del brazo también tiene deltoides, bíceps y tríceps (pintados
    solos, el perfil del brazo seguía siendo un tubo)."""
    esqueleto = cuerpo.find_armature()
    huesos = {b.name: (esqueleto.matrix_world @ b.head_local, esqueleto.matrix_world @ b.tail_local) for b in esqueleto.data.bones}
    posiciones = _posiciones(cuerpo)
    bm = bmesh.new()
    bm.from_mesh(cuerpo.data)
    bm.verts.ensure_lookup_table()
    for v, p in zip(bm.verts, posiciones):
        v.co = cuerpo.matrix_world.inverted() @ p
    bm.normal_update()
    normales = np.array([tuple(v.normal) for v in bm.verts], dtype=np.float32)
    bm.free()
    P = np.array([tuple(p) for p in posiciones], dtype=np.float32)
    Q = P.copy()
    Q[:, 0] = np.abs(Q[:, 0])
    # (Los abdominales, apenas: si no se marcaban a través de la musculosa.)
    piernas = PERSONAJES.get(cuerpo.name.lower(), {}).get("musculos_piernas", 0.0)
    relieve = _relieve_muscular(Q, huesos, abdominales, piernas)[0] * fuerza
    definicion = PERSONAJES.get(cuerpo.name.lower(), {}).get("definicion", 0.0)
    if definicion:
        grueso, fino = _definicion(Q, huesos)
        relieve = relieve + definicion * (grueso + fino)
    trapecio = PERSONAJES.get(cuerpo.name.lower(), {}).get("trapecio", 0.0)
    if trapecio:
        relieve = relieve + trapecio * _trapecio(Q, huesos)
    clave = cuerpo.shape_key_add(name="Ajuste.musculos", from_mix=False)
    for i in np.nonzero(np.abs(relieve) > 1e-5)[0]:
        clave.data[i].co += Vector(normales[i] * relieve[i])
    clave.value = 1.0


def _envolver_craneo(cuerpo, archivo, linea_pelo=0.7, transicion=0.02, mandibula=0.012, tolerancia=0.03, suavizado=12,
                     cuello_abajo=(1.05, 1.25)):
    """Envuelve el cráneo, la nuca, el cuello y las orejas sobre la cabeza 3D
    ajustada a las 6 vistas (.medir/forma/ref3d/ajustada, 0 de 26 contornos
    fuera), sin tocar la cara: frente, cejas, ojos, nariz, boca, mejillas y
    mandíbula (la cara de esa cabeza es la de Hunyuan). Shape key
    "Ajuste.craneo", después de las formas propias y antes del pelo y la ropa.
      archivo: npz con la malla (v, t, en unidades de Hunyuan, cara hacia -Y)
      y el encuadre de medir_forma (ojo_z, menton_z: la fila de los ojos y la
      del mentón). Se escala por ojos-mentón y se alinea por la frente.
      linea_pelo: altura (fracción de ojos-mentón sobre los ojos) donde la
      frente pasa al cráneo; transicion y mandibula: ancho de la caída (m) en
      la línea del pelo y delante de la oreja, y bajo la mandíbula.
      cuello_abajo: entre estas dos alturas (fracción de ojos-mentón bajo los
      ojos) el envolvimiento se apaga en el cuello.
      tolerancia: un rayo que cae más lejos que esto (m) no se usa (la oreja
      de la cabeza 3D, por ejemplo): el desplazamiento se rellena de los vecinos.
    Las orejas no se proyectan: siguen al cráneo alrededor. La geometría
    auxiliar (sobre la que se ajustan el pelo y la ropa) copia el
    desplazamiento de la piel más cercana."""
    from mathutils.bvhtree import BVHTree
    from mathutils.kdtree import KDTree
    esqueleto = cuerpo.find_armature()
    P = np.array([tuple(p) for p in _posiciones(cuerpo)], dtype=np.float64)
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}

    def grupo(nombre, umbral=0.5):
        i = grupos.get(nombre, -1)
        return np.array([any(g.group == i and g.weight > umbral for g in v.groups) for v in cuerpo.data.vertices])

    piel = grupo("body")
    orejas = grupo("ears", 0.1)
    ojos = grupo("helper-l-eye") | grupo("helper-r-eye")
    oz, oy = P[ojos][:, 2].mean(), P[ojos][:, 1].min()
    B = P[piel]
    medio = B[(np.abs(B[:, 0]) < 0.004) & (B[:, 2] > oz - 0.16) & (B[:, 2] < oz) & (B[:, 1] < oy + 0.03)]
    z_menton = medio[:, 2].min()
    y_menton = medio[np.argmin(medio[:, 2]), 1]
    d = oz - z_menton
    # La cabeza 3D en el mundo: escala por ojos-mentón, x centrada, y por la frente.
    datos = np.load(os.path.join(RAIZ, archivo))
    V, T = datos["v"].astype(np.float64), datos["t"]
    escala = d / float(datos["ojo_z"] - datos["menton_z"])
    cabeza = V[V[:, 2] > datos["menton_z"]]
    V = (V - np.array([(cabeza[:, 0].min() + cabeza[:, 0].max()) / 2, 0.0, float(datos["ojo_z"])])) * escala
    V[:, 2] += oz
    corrimientos = []
    for f in np.linspace(0.25, 0.55, 7):
        z = oz + f * d
        nuestra = B[(np.abs(B[:, 0]) < 0.006) & (np.abs(B[:, 2] - z) < 0.004)]
        suya = V[(np.abs(V[:, 0]) < 0.006) & (np.abs(V[:, 2] - z) < 0.004)]
        if len(nuestra) and len(suya):
            corrimientos.append(nuestra[:, 1].min() - suya[:, 1].min())
    corrimiento_y = float(np.median(corrimientos))
    V[:, 1] += corrimiento_y
    arbol = BVHTree.FromPolygons([tuple(v) for v in V], [tuple(int(i) for i in t) for t in T])

    # Peso: 0 en la cara (delante de la oreja, entre la mandíbula y la línea del pelo), 1 atrás.
    def rampa(u, ancho):
        x = np.clip(u / ancho + 0.5, 0.0, 1.0)
        return x * x * (3 - 2 * x)
    O = P[orejas]
    y_oreja, z_lobulo = O[:, 1].min(), O[:, 2].min()
    z_angulo = z_lobulo - 0.025                   # ángulo de la mandíbula, debajo del lóbulo
    y, z = P[:, 1], P[:, 2]
    z_mandibula = z_menton + (z_angulo - z_menton) * np.clip((y - y_menton) / (y_oreja - y_menton), 0, 1)
    cara = (rampa(oz + linea_pelo * d - z, transicion) * rampa(y_oreja - 0.004 - y, mandibula)
            * rampa(z - z_mandibula + 0.004, mandibula))
    clavicula = (esqueleto.matrix_world @ esqueleto.data.bones["clavicle_l"].head_local).z
    # El cuello: solo hasta su parte más fina (más abajo la cabeza 3D se abre en un cuello de
    # hombre hacia los hombros) y, debajo del lóbulo, solo la mitad de atrás (la nuca): adelante
    # y a los costados el ancho del cuello y de la mandíbula quedan como están.
    abajo = rampa(z - (oz - (cuello_abajo[0] + cuello_abajo[1]) / 2 * d), (cuello_abajo[1] - cuello_abajo[0]) * d)
    atras = np.maximum(rampa(y - O[:, 1].mean(), 0.025), rampa(z - z_lobulo, 0.02))
    peso = (1 - cara) * abajo * atras * (z > clavicula - 0.05)

    # Rayos: del centro del cráneo arriba del lóbulo, horizontales desde el eje del cuello abajo.
    cuello0 = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local))
    cuello1 = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local))
    centro = np.array([0.0, O[:, 1].mean(), oz])
    D = np.zeros_like(P)
    valido = np.zeros(len(P), dtype=bool)
    lejos_oreja = KDTree(len(O))
    for i, v in enumerate(O):
        lejos_oreja.insert(Vector(v), i)
    lejos_oreja.balance()
    for i in np.nonzero(piel & (peso > 1e-4) & ~orejas)[0]:
        p = P[i]
        if lejos_oreja.find(Vector(p))[2] < 0.012:
            continue
        if p[2] > z_lobulo:
            origen = centro
        else:
            a = (p[2] - cuello0[2]) / (cuello1[2] - cuello0[2])
            origen = cuello0 + a * (cuello1 - cuello0)
            origen = np.array([0.0, origen[1], p[2]])
        direccion = p - origen
        if np.linalg.norm(direccion) < 1e-4:
            continue
        golpe = arbol.ray_cast(Vector(origen), Vector(direccion / np.linalg.norm(direccion)), 0.4)[0]
        if golpe is not None and np.linalg.norm(np.array(golpe) - p) < tolerancia:
            D[i] = np.array(golpe) - p
            valido[i] = True
    # Vecinos de la malla: rellenar lo que no tiene rayo (orejas, junto a las orejas) y suavizar.
    aristas = np.array([e.vertices[:] for e in cuerpo.data.edges])
    aristas = aristas[piel[aristas].all(axis=1)]
    zona = piel & (peso > 1e-4)
    def promedio(A):
        suma = np.zeros_like(A); n = np.zeros(len(A))
        np.add.at(suma, aristas[:, 0], A[aristas[:, 1]]); np.add.at(suma, aristas[:, 1], A[aristas[:, 0]])
        np.add.at(n, aristas[:, 0], 1); np.add.at(n, aristas[:, 1], 1)
        return suma / np.maximum(n, 1)[:, None]
    falta = zona & ~valido
    for _ in range(200):
        D[falta] = promedio(D)[falta]
    for _ in range(suavizado):
        D[zona] = 0.5 * D[zona] + 0.5 * promedio(D)[zona]
    D *= peso[:, None]
    # La geometría auxiliar copia a la piel más cercana.
    indices_piel = np.nonzero(piel)[0]
    arbol_piel = KDTree(len(indices_piel))
    for k, i in enumerate(indices_piel):
        arbol_piel.insert(Vector(P[i]), k)
    arbol_piel.balance()
    for i in np.nonzero(~piel & (P[:, 2] > clavicula - 0.05))[0]:
        D[i] = D[indices_piel[arbol_piel.find(Vector(P[i]))[1]]]
    clave = cuerpo.shape_key_add(name="Ajuste.craneo", from_mix=False)
    inversa = cuerpo.matrix_world.inverted().to_3x3()
    for i in np.nonzero(np.abs(D).sum(axis=1) > 1e-6)[0]:
        clave.data[i].co += inversa @ Vector(D[i])
    clave.value = 1.0
    return {"ojos_menton": d, "escala": escala, "corrimiento_y": corrimiento_y, "frente": [float(c) for c in corrimientos],
            "rayos": int(valido.sum()), "sin_rayo": int((zona & ~valido).sum()), "desplazamiento_max": float(np.abs(D).max())}


def _placa_delgada(A, desplazamiento, X, suavidad=1e-6):
    """Spline de placa delgada en 3D (núcleo r, más una parte afín): el
    desplazamiento en los puntos X que lleva cada ancla A al lugar pedido."""
    n = len(A)
    K = np.linalg.norm(A[:, None] - A[None], axis=-1)
    Q = np.hstack([np.ones((n, 1)), A])
    M = np.zeros((n + 4, n + 4)); M[:n, :n] = K + suavidad * np.eye(n); M[:n, n:] = Q; M[n:, :n] = Q.T
    W = np.linalg.solve(M, np.vstack([desplazamiento, np.zeros((4, 3))]))
    salida = np.zeros((len(X), 3))
    for i0 in range(0, len(X), 4000):
        Y = X[i0:i0 + 4000]
        salida[i0:i0 + 4000] = np.linalg.norm(Y[:, None] - A[None], axis=-1) @ W[:n] + np.hstack([np.ones((len(Y), 1)), Y]) @ W[n:]
    return salida


def _menton_y_labio(X, x_medio, coronilla, z_labio):
    """Mentón (borde de abajo, en la línea media) de una cabeza X (n, 3), a partir
    del labio de abajo: lo más bajo de lo que queda delante de la garganta."""
    S = coronilla - z_labio
    medio = X[np.abs(X[:, 0] - x_medio) < 0.06 * S]
    banda = medio[(medio[:, 2] < z_labio - 0.1 * S) & (medio[:, 2] > z_labio - 0.45 * S)]
    y_menton = banda[:, 1].min()
    adelante = medio[(medio[:, 1] < y_menton + 0.15 * S) & (medio[:, 2] < z_labio) & (medio[:, 2] > z_labio - 0.6 * S)]
    return float(adelante[:, 2].min()), float(y_menton)


def _envolver_cabeza(cuerpo, archivo, cuello=(0.03, 0.13), anclas=220, ojo=(0.004, 0.01), pegar_max=0.008, suavizado=3,
                     compensaciones=8, normal_min=0.5, anclas_cara=600):
    """Envuelve la cabeza entera (cráneo, nuca, orejas y cara) sobre la cabeza 3D
    medida contra la referencia (.medir/forma/ref3d/medidas/vueltas_e, la de codex
    después de 13 vueltas). Shape key "Ajuste.cabeza3d", después de las formas
    propias y antes del pelo y la ropa.
      archivo: npz con la malla (v, t; +Z arriba, cara hacia -Y, unidades propias),
      sus puntos de medición (lm_destino) y dónde caen esos mismos puntos en el
      cuerpo (lm_vertices, lm_pesos: triángulo de la malla base y baricéntricas).
    1. Alineación por la coronilla, el mentón y la línea media (no por los ojos):
       escala coronilla-mentón, x centrada, y por el centro del cráneo de adelante
       a atrás (de la frente para arriba).
    2. Deformación suave (spline de placa delgada en 3D) que lleva los puntos de
       la cara (ojos, nariz, boca, orejas) a los suyos, el cráneo y el cuello a
       su superficie (rayos desde el centro) y deja fijo el cuello de abajo.
    3. La piel se pega a la superficie más cercana (hasta pegar_max), salvo junto
       a la abertura de los ojos (ojo: desde y hasta dónde, en m, del borde del
       globo), dentro de la boca y de la nariz (normales opuestas) y en las orejas.
    Los ojos, los dientes, la lengua y las pestañas solo siguen la deformación
    suave (el globo sigue siendo el de Valentina); el resto de la geometría
    auxiliar (pelo, ropa) copia además el pegado de la piel más cercana.
      cuello: entre estas dos distancias bajo el mentón (fracción de
      coronilla-mentón) la deformación se apaga hacia el cuerpo.
      compensaciones: pasadas que corrigen la malla base para que, subdividida
      una vez como en el juego, la piel caiga sobre la superficie."""
    from mathutils.bvhtree import BVHTree
    from mathutils.kdtree import KDTree
    esqueleto = cuerpo.find_armature()
    P = np.array([tuple(p) for p in _posiciones(cuerpo)], dtype=np.float64)
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}

    def grupo(nombre, umbral=0.5):
        i = grupos.get(nombre, -1)
        return np.array([any(g.group == i and g.weight > umbral for g in v.groups) for v in cuerpo.data.vertices])

    piel = grupo("body")
    orejas = grupo("ears", 0.1)
    fijos = np.zeros(len(P), dtype=bool)      # solo la deformación suave
    for nombre in grupos:
        if any(k in nombre for k in ("eye", "teeth", "tongue", "eyelashes")) and nombre.startswith("helper"):
            fijos |= grupo(nombre, 0.1)
    datos = np.load(os.path.join(RAIZ, archivo))
    V, T = datos["v"].astype(np.float64), datos["t"]
    nombres = [str(n) for n in datos["lm_nombres"]]
    L = (P[datos["lm_vertices"]] * datos["lm_pesos"][..., None]).sum(axis=1)
    Ld = datos["lm_destino"].astype(np.float64)
    li = nombres.index("li")
    # 1. Alineación.
    corona_o = P[piel][:, 2].max()
    menton_o, _ = _menton_y_labio(P[piel], 0.0, corona_o, L[li, 2])
    corona_d = float(datos["coronilla"])
    menton_d, _ = _menton_y_labio(V, float(datos["x_medio"]), corona_d, Ld[li, 2])
    H = corona_o - menton_o
    escala = H / (corona_d - menton_d)
    def llevar(X):
        return (X - np.array([float(datos["x_medio"]), 0.0, menton_d])) * escala + np.array([0.0, 0.0, menton_o])
    V, Ld = llevar(V), llevar(Ld)
    def centro_y(X):
        b = X[(X[:, 2] > menton_o + 0.55 * H) & (X[:, 2] < menton_o + 0.85 * H)]
        return (b[:, 1].min() + b[:, 1].max()) / 2
    corrimiento_y = centro_y(P[piel & (P[:, 2] > menton_o - 0.2 * H)]) - centro_y(V)
    V[:, 1] += corrimiento_y
    Ld[:, 1] += corrimiento_y
    arbol = BVHTree.FromPolygons([tuple(v) for v in V], [tuple(int(i) for i in t) for t in T])

    def rampa(u, ancho):
        x = np.clip(u / ancho + 0.5, 0.0, 1.0)
        return x * x * (3 - 2 * x)
    abajo = rampa(P[:, 2] - (menton_o - (cuello[0] + cuello[1]) / 2 * H), (cuello[1] - cuello[0]) * H)
    # 2. Anclas: los puntos de la cara, el cráneo y el cuello a la superficie, y el cuello de abajo fijo.
    origen_ancla, destino_ancla = [L], [Ld]
    cerca_cara = KDTree(len(L))
    for k, p in enumerate(L):
        cerca_cara.insert(Vector(p), k)
    cerca_cara.balance()
    cuello0 = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local))
    cuello1 = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local))
    centro = np.array([0.0, centro_y(P[piel & (P[:, 2] > menton_o - 0.2 * H)]), menton_o + 0.55 * H])
    candidatos = np.nonzero(piel & ~orejas & (abajo > 0.99))[0]
    candidatos = [i for i in candidatos if cerca_cara.find(Vector(P[i]))[2] > 0.03]
    paso = max(1, len(candidatos) // anclas)
    for i in candidatos[::paso]:
        p = P[i]
        if p[2] > menton_o + 0.1 * H:
            o = centro
        else:
            a = (p[2] - cuello0[2]) / (cuello1[2] - cuello0[2])
            o = cuello0 + a * (cuello1 - cuello0)
            o = np.array([0.0, o[1], p[2]])
        d = p - o
        golpe = arbol.ray_cast(Vector(o), Vector(d / np.linalg.norm(d)), 0.5)[0]
        if golpe is not None and np.linalg.norm(np.array(golpe) - p) < 0.03:
            origen_ancla.append(p[None]); destino_ancla.append(np.array(golpe)[None])
    fijas = np.nonzero(piel & (P[:, 2] < menton_o - cuello[1] * H) & (P[:, 2] > menton_o - (cuello[1] + 0.1) * H))[0]
    for i in fijas[::max(1, len(fijas) // 40)]:
        origen_ancla.append(P[i][None]); destino_ancla.append(P[i][None])
    A, B = np.vstack(origen_ancla), np.vstack(destino_ancla)
    n = len(A)
    zona = np.nonzero(abajo > 0)[0]
    U = np.zeros_like(P)
    U[zona] = _placa_delgada(A, B - A, P[zona])
    U *= abajo[:, None]
    P1 = P + U
    # Segunda pasada: toda la cara (no solo los puntos) a la superficie más cercana, como
    # anclas de otra deformación suave (sin esto, entre los puntos quedaban hasta 1,5 cm y
    # el pegado dejaba un escalón en la mejilla).
    bm = bmesh.new(); bm.from_mesh(cuerpo.data); bm.verts.ensure_lookup_table()
    for v, p in zip(bm.verts, P1):
        v.co = cuerpo.matrix_world.inverted() @ Vector(p)
    bm.normal_update()
    normales1 = np.array([tuple((cuerpo.matrix_world.to_3x3() @ v.normal).normalized()) for v in bm.verts])
    bm.free()
    globos1 = [P1[grupo(n_)] for n_ in ("helper-l-eye", "helper-r-eye")]
    lejos1 = np.ones(len(P))
    for g in globos1:
        c = g.mean(axis=0); r = np.linalg.norm(g - c, axis=1).max()
        lejos1 = np.minimum(lejos1, np.linalg.norm(P1 - c, axis=1) - r)
    cara2 = np.nonzero(piel & ~orejas & ~fijos & (abajo > 0.99) & (lejos1 > ojo[1]))[0]
    origen2, destino2 = [], []
    for i in cara2[::max(1, len(cara2) // anclas_cara)]:
        loc, nor, _, dist = arbol.find_nearest(Vector(P1[i]), 0.03)
        if loc is not None and np.dot(nor, normales1[i]) > 0.3:
            origen2.append(P1[i]); destino2.append(np.array(loc))
    for i in fijas[::max(1, len(fijas) // 40)]:
        origen2.append(P1[i]); destino2.append(P1[i])
    A2, B2 = np.array(origen2), np.array(destino2)
    U2 = np.zeros_like(P)
    U2[zona] = _placa_delgada(A2, B2 - A2, P1[zona], suavidad=1e-4)
    U += U2 * abajo[:, None]
    P1 = P + U
    # 3. Pegar la piel a la superficie.
    bm = bmesh.new(); bm.from_mesh(cuerpo.data); bm.verts.ensure_lookup_table()
    inversa = cuerpo.matrix_world.inverted()
    for v, p in zip(bm.verts, P1):
        v.co = inversa @ Vector(p)
    bm.normal_update()
    normales = np.array([tuple((cuerpo.matrix_world.to_3x3() @ v.normal).normalized()) for v in bm.verts])
    bm.free()
    globos = [P1[grupo(n_)] for n_ in ("helper-l-eye", "helper-r-eye")]
    lejos_ojo = np.ones(len(P))
    for g in globos:
        c = g.mean(axis=0); r = np.linalg.norm(g - c, axis=1).max()
        lejos_ojo = np.minimum(lejos_ojo, np.clip((np.linalg.norm(P1 - c, axis=1) - r - ojo[0]) / (ojo[1] - ojo[0]), 0, 1))
    pegar = piel & ~orejas & ~fijos & (abajo > 0)
    Dp = np.zeros_like(P); s = np.zeros(len(P))
    for i in np.nonzero(pegar)[0]:
        loc, nor, _, dist = arbol.find_nearest(Vector(P1[i]), pegar_max)
        if loc is not None and np.dot(nor, normales[i]) > normal_min:
            caida = float(np.clip(2.0 - 2.0 * dist / pegar_max, 0.0, 1.0))
            Dp[i] = (np.array(loc) - P1[i]) * caida; s[i] = caida
    aristas = np.array([e.vertices[:] for e in cuerpo.data.edges])
    aristas = aristas[piel[aristas].all(axis=1)]
    def promedio(X):
        suma = np.zeros_like(X); cuenta = np.zeros(len(X))
        np.add.at(suma, aristas[:, 0], X[aristas[:, 1]]); np.add.at(suma, aristas[:, 1], X[aristas[:, 0]])
        np.add.at(cuenta, aristas[:, 0], 1); np.add.at(cuenta, aristas[:, 1], 1)
        return suma / np.maximum(cuenta, 1)[..., None] if X.ndim > 1 else suma / np.maximum(cuenta, 1)
    # Lo que no se pegó (el lado de adentro de los labios y de la nariz) sigue a sus vecinos
    # pegados: si no, los labios de afuera avanzaban y la boca quedaba entreabierta.
    sin_pegar = pegar & (s == 0)
    for _ in range(40):
        Dp[sin_pegar] = promedio(Dp)[sin_pegar]
    for _ in range(suavizado):
        s = 0.5 * s + 0.5 * promedio(s) * (pegar > 0)
        Dp[pegar] = 0.5 * Dp[pegar] + 0.5 * promedio(Dp)[pegar]
    Dp *= (lejos_ojo * abajo)[:, None]
    # La geometría auxiliar (pelo, ropa), salvo ojos, dientes, lengua y pestañas, copia el pegado.
    indices_piel = np.nonzero(piel)[0]
    kd = KDTree(len(indices_piel))
    for k, i in enumerate(indices_piel):
        kd.insert(Vector(P1[i]), k)
    kd.balance()
    for i in np.nonzero(~piel & ~fijos & (abajo > 0))[0]:
        Dp[i] = Dp[indices_piel[kd.find(Vector(P1[i]))[1]]]
    D = U + Dp
    # 4. La malla del juego va subdividida una vez (Catmull-Clark), que redondea y achica los
    # rasgos chicos (el surco bajo el labio, la unión de los labios): se corrige la malla base
    # para que el vértice subdividido caiga sobre la superficie.
    poligonos = [tuple(f.vertices) for f in cuerpo.data.polygons]
    borde = np.zeros(len(P), dtype=bool)
    cuenta_aristas = {}
    for f in poligonos:
        for a_, b_ in zip(f, f[1:] + f[:1]):
            k = (min(a_, b_), max(a_, b_)); cuenta_aristas[k] = cuenta_aristas.get(k, 0) + 1
    for (a_, b_), c in cuenta_aristas.items():
        if c != 2:
            borde[a_] = borde[b_] = True
    aristas_todas = np.array(list(cuenta_aristas.keys()))
    valencia = np.zeros(len(P)); np.add.at(valencia, aristas_todas[:, 0], 1); np.add.at(valencia, aristas_todas[:, 1], 1)
    caras_planas = [(np.array(f), len(f)) for f in poligonos]
    def subdividido(X):
        F = np.zeros_like(X); nf = np.zeros(len(X))
        for f, k in caras_planas:
            c = X[f].mean(axis=0); F[f] += c; nf[f] += 1
        R = np.zeros_like(X)
        medios = (X[aristas_todas[:, 0]] + X[aristas_todas[:, 1]]) / 2
        np.add.at(R, aristas_todas[:, 0], medios); np.add.at(R, aristas_todas[:, 1], medios)
        n_ = np.maximum(valencia, 1)[:, None]
        return (F / np.maximum(nf, 1)[:, None] + 2 * R / n_ + (n_ - 3) * X) / n_
    compensar = pegar & ~borde & (lejos_ojo * abajo > 0)
    peso_c = (lejos_ojo * abajo)[compensar]
    indices_c = np.nonzero(compensar)[0]
    for _ in range(compensaciones):
        X = P + D
        Sx = subdividido(X)
        correccion = np.zeros_like(P)
        for k, i in enumerate(indices_c):
            loc, nor, _, dist = arbol.find_nearest(Vector(Sx[i]), 0.0025)
            if loc is not None and np.dot(nor, normales[i]) > 0.5:
                correccion[i] = (np.array(loc) - Sx[i]) * peso_c[k]
        # Suavizada: una corrección que cambia de golpe entre vecinos deja un escalón.
        for _ in range(2):
            correccion[compensar] = 0.5 * correccion[compensar] + 0.5 * promedio(correccion)[compensar]
        D += correccion
    clave = cuerpo.shape_key_add(name="Ajuste.cabeza3d", from_mix=False)
    inv3 = cuerpo.matrix_world.inverted().to_3x3()
    for i in np.nonzero(np.abs(D).sum(axis=1) > 1e-7)[0]:
        clave.data[i].co += inv3 @ Vector(D[i])
    clave.value = 1.0
    return {"escala": escala, "H": H, "corrimiento_y": corrimiento_y, "anclas": n, "pegados": int((s > 0).sum()),
            "max_mm": float(np.linalg.norm(D, axis=1).max() * 1000), "puntos_antes_mm": float(np.linalg.norm(L - Ld, axis=1).mean() * 1000)}


def _cara_femenina(cuerpo, archivo, mandibula=0.0, redondear=0.0, radio_mandibula=0.25, menton=0.0, mejilla=0.0, llenar_mejilla=0.0,
                   ceja=0.0, bajar_ceja=0.0, frente=0.0, suavizado=4,
                   alisar=None, pasadas_alisar=20, hueco_max=0.003,
                   orbita=0.0, labio_abajo=0.0, labio_arriba=0.0, labio_bajar=0.0,
                   borde_labio=0.0, hueco_orbita=0.5):
    """Cara menos masculina sobre la cabeza ya envuelta (fase 9, forma en gris,
    2026-11-22): la envoltura copia la cabeza medida, que se leía de varón por la
    mandíbula cuadrada, el hueco bajo el pómulo y el hueso de la ceja.
    Shape key "Ajuste.cara_femenina", después de "Ajuste.cabeza3d" y antes del pelo
    y la ropa. Las medidas van en fracciones de E (línea de los ojos al mentón) o en m:
      mandibula: fracción en que se angostan los costados de la mandíbula (x hacia la
        línea media, entre el mentón y la boca, delante de la oreja).
      redondear: m que la esquina de perfil (el ángulo) se mete hacia adelante y
        arriba, con caída en radio_mandibula E.
      menton: fracción en que se angosta el mentón (x hacia la línea media).
      mejilla: m hacia afuera en el hueco bajo el pómulo; llenar_mejilla: fracción
        del hueco (contra la superficie suavizada) que se rellena ahí.
      ceja: m hacia atrás en el hueso de la ceja y la glabela; bajar_ceja: m hacia
        abajo en la misma zona.
      frente: fracción del detalle chico de la frente que se alisa (sin achicarla).
      alisar: {"mandibula": f, "pomulo": f, "ceja": f}: suavizado laplaciano de la
        posición (pasadas_alisar veces, f por pasada) solo en esas zonas, para ablandar
        las aristas (el borde de la mandíbula, el pómulo y el hueso de la ceja).
      hueco_max: lo más que cuenta un hueco para rellenar (m).
      orbita: m hacia afuera en el surco bajo la ceja y el párpado de arriba (los ojos
        menos hundidos); el borde del párpado no se mueve.
      labio_abajo, labio_arriba: m hacia adelante de cada labio (más en su parte
        carnosa que en la unión); labio_bajar: m que baja el borde de abajo del labio
        inferior (labio más grueso).
      borde_labio: m hacia afuera en el borde del grupo "lips" (el borde marcado);
      hueco_orbita: fracción del hueco de la órbita que se rellena además de "orbita".
    No se mueven los ojos, la nariz, la boca, el cráneo ni las orejas: cada zona
    tiene su caída y se apaga cerca del globo, de la nariz, de la boca y de la oreja.
    La geometría auxiliar (salvo ojos, dientes, lengua y pestañas) copia la piel
    más cercana."""
    from mathutils.kdtree import KDTree
    puntos, P = _puntos_de_cabeza(cuerpo, archivo)
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}

    def grupo(nombre, umbral=0.5):
        i = grupos.get(nombre, -1)
        return np.array([any(g.group == i and g.weight > umbral for g in v.groups) for v in cuerpo.data.vertices])

    piel = grupo("body")
    orejas = grupo("ears", 0.1)
    fijos = np.zeros(len(P), dtype=bool)
    for nombre in grupos:
        if any(k in nombre for k in ("eye", "teeth", "tongue", "eyelashes")) and nombre.startswith("helper"):
            fijos |= grupo(nombre, 0.1)
    bm = bmesh.new(); bm.from_mesh(cuerpo.data); bm.verts.ensure_lookup_table()
    inversa = cuerpo.matrix_world.inverted()
    for v, p in zip(bm.verts, P):
        v.co = inversa @ Vector(p)
    bm.normal_update()
    N = np.array([tuple((cuerpo.matrix_world.to_3x3() @ v.normal).normalized()) for v in bm.verts])
    bm.free()
    z_ojos = float(np.mean([puntos[k][2] for k in ("ps_i", "pi_i", "ps_d", "pi_d")]))
    corona = P[piel][:, 2].max()
    z_menton, y_menton = _menton_y_labio(P[piel], 0.0, corona, puntos["li"][2])
    E = z_ojos - z_menton

    def campana(X, centro, radios):
        r = np.sqrt((((X - centro) / np.array(radios)) ** 2).sum(axis=1))
        return np.where(r < 1, 0.5 * (1 + np.cos(np.pi * np.clip(r, 0, 1))), 0.0)

    # Protecciones: globos, nariz, boca y orejas.
    libre = np.ones(len(P))
    for n_ in ("helper-l-eye", "helper-r-eye"):
        g = P[grupo(n_)]; c = g.mean(axis=0); r = np.linalg.norm(g - c, axis=1).max()
        libre *= np.clip((np.linalg.norm(P - c, axis=1) - r - 0.003) / 0.012, 0, 1)
    nariz = np.array([0.0, (puntos["d1_i"][1] + puntos["nr_i_int"][1]) / 2, (puntos["en_i"][2] + puntos["al_i"][2]) / 2])
    libre *= 1 - campana(P, nariz, (abs(puntos["al_i"][0]) + 0.012, 0.045, (puntos["en_i"][2] - puntos["al_i"][2]) / 2 + 0.012))
    boca = np.array([0.0, puntos["ls"][1], (puntos["ls"][2] + puntos["li"][2]) / 2])
    libre *= 1 - campana(P, boca, (abs(puntos["ch_i"][0]) + 0.008, 0.04, 0.022))
    indices_oreja = np.nonzero(orejas)[0]
    kd_oreja = KDTree(len(indices_oreja))
    for k, i in enumerate(indices_oreja):
        kd_oreja.insert(Vector(P[i]), k)
    kd_oreja.balance()
    lejos_oreja = np.array([kd_oreja.find(Vector(p))[2] for p in P])
    libre *= np.clip(lejos_oreja / 0.015, 0, 1)
    mover = piel & ~orejas & ~fijos
    libre *= mover

    aristas = np.array([tuple(e.vertices) for e in cuerpo.data.edges])
    grado = np.maximum(np.bincount(aristas.ravel(), minlength=len(P)), 1).astype(np.float64)

    def promedio(X):
        suma = np.zeros_like(X)
        np.add.at(suma, aristas[:, 0], X[aristas[:, 1]]); np.add.at(suma, aristas[:, 1], X[aristas[:, 0]])
        return suma / (grado[:, None] if X.ndim > 1 else grado)

    # Normales suavizadas: con las de cada vértice, uno con la normal dada vuelta (junto a
    # la oreja) salía como una púa.
    for _ in range(6):
        N = promedio(N)
    N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]
    suave = P.copy()
    for _ in range(30):
        suave = promedio(suave)
    hueco = np.einsum("ij,ij->i", suave - P, N)          # + hundido, - saliente
    # Detalle chico (lo que se aparta de su entorno de unos 2 cm): para alisar sin achicar.
    detalle = hueco.copy()
    for _ in range(12):
        detalle = promedio(detalle)
    detalle = hueco - detalle
    D = np.zeros_like(P)
    lados = (-1.0, 1.0)
    # 1. Mandíbula: los costados de la mandíbula hacia la línea media (x por una
    #    fracción pareja desde debajo del mentón hasta el lóbulo, para que la esquina
    #    de frente quede: angostando más abajo que arriba la esquina desaparecía y el
    #    ángulo medido saltaba de 0,37 a 0,59 E); y la esquina de perfil (el ángulo,
    #    atrás y abajo) hacia adentro de su bisectriz, adelante y arriba.
    lobulo = puntos["oreja_abajo"]
    if mandibula:
        sube = np.clip((z_menton + 0.9 * E - P[:, 2]) / (0.25 * E), 0, 1)
        baja = np.clip((P[:, 2] - (z_menton - 0.05 * E)) / (0.2 * E), 0, 1)
        atras = np.clip((lobulo[1] + 0.3 * E - P[:, 1]) / (0.2 * E), 0, 1)
        w = sube * sube * (3 - 2 * sube) * baja * baja * (3 - 2 * baja) * atras * atras * (3 - 2 * atras)
        D[:, 0] -= mandibula * w * P[:, 0]
    if redondear:
        for s in lados:
            objetivo = np.array([s * abs(lobulo[0]), lobulo[1] - 0.12 * E, z_menton + 0.36 * E])
            costado = mover & (P[:, 0] * s > 0.25 * E) & (np.abs(P[:, 2] - objetivo[2]) < 0.06 * E) & (np.abs(P[:, 1] - objetivo[1]) < 0.15 * E)
            i_g = np.nonzero(costado)[0][np.argmax(np.abs(P[costado][:, 0]))]
            # La esquina de perfil: lo más atrás y abajo de la mandíbula en ese costado.
            g = P[i_g]
            esquina = mover & (P[:, 0] * s > 0.3 * E) & (P[:, 2] > z_menton) & (P[:, 2] < g[2] + 0.1 * E) & (P[:, 1] < lobulo[1] + 0.05 * E) & (N[:, 2] < -0.2)
            k = np.nonzero(esquina)[0]
            c = P[k[np.argmax(P[k][:, 1] - P[k][:, 2])]]
            w = campana(P, c, (radio_mandibula * E,) * 3)
            D += (redondear * w)[:, None] * np.array([0.0, -0.6, 0.8])
    # 2. Mentón más fino: x hacia la línea media.
    if menton:
        c = np.array([0.0, y_menton, z_menton + 0.12 * E])
        w = campana(P, c, (0.45 * E, 0.35 * E, 0.3 * E))
        D[:, 0] -= menton * w * P[:, 0]
    # 3. Mejilla: rellenar el hueco bajo el pómulo.
    if mejilla or llenar_mejilla:
        for s in lados:
            objetivo_z = z_ojos - 0.36 * E
            banda = mover & (P[:, 0] * s > 0.4 * E) & (P[:, 0] * s < 0.6 * E) & (np.abs(P[:, 2] - objetivo_z) < 0.04 * E) & (N[:, 1] < -0.2)
            i_c = np.nonzero(banda)[0][np.argmin(P[banda][:, 1])]
            w = campana(P, P[i_c], (0.38 * E, 0.38 * E, 0.32 * E))
            D += ((mejilla + llenar_mejilla * np.clip(hueco, 0, hueco_max)) * w)[:, None] * N
    # 4. Hueso de la ceja: atrás y abajo, solo lo que sobresale.
    if ceja or bajar_ceja:
        c = np.array([0.0, puntos["ps_i"][1], z_ojos + 0.2 * E])
        w = campana(P, c, (0.55 * E, 0.4 * E, 0.16 * E)) * (N[:, 1] < -0.1)
        D -= (ceja * w * np.clip(-hueco / 0.002, 0, 1))[:, None] * N
        D[:, 2] -= bajar_ceja * w
    # 5. Frente más lisa.
    if frente:
        c = np.array([0.0, puntos["ps_i"][1], z_ojos + 0.55 * E])
        w = campana(P, c, (0.6 * E, 0.5 * E, 0.35 * E)) * (N[:, 1] < -0.1)
        D += (frente * w * np.clip(detalle, -0.002, 0.002))[:, None] * N
    # 6. Aristas más blandas: suavizado de la posición, por zonas.
    if alisar:
        w = np.zeros(len(P))
        if alisar.get("mandibula"):
            lob = puntos["oreja_abajo"]
            banda = np.clip((P[:, 2] - (z_menton - 0.2 * E)) / (0.1 * E), 0, 1) * np.clip((z_menton + 0.55 * E - P[:, 2]) / (0.1 * E), 0, 1)
            # Sin la esquina (detrás de lob - 0,3 E): suavizada, la esquina de frente
            # desaparecía y el ángulo medido saltaba de 0,37 a 0,59 E.
            banda *= np.clip((np.abs(P[:, 0]) - 0.12 * E) / (0.1 * E), 0, 1) * np.clip((lob[1] - 0.3 * E - P[:, 1]) / (0.15 * E), 0, 1)
            w = np.maximum(w, alisar["mandibula"] * banda)
        if alisar.get("pomulo"):
            for k_ in ("pom_i", "pom_d"):
                w = np.maximum(w, alisar["pomulo"] * campana(P, puntos[k_] + np.array([np.sign(puntos[k_][0]) * 0.08 * E, 0.05 * E, 0.0]), (0.4 * E, 0.4 * E, 0.32 * E)))
        if alisar.get("ceja"):
            c = np.array([0.0, puntos["ps_i"][1], z_ojos + 0.2 * E])
            w = np.maximum(w, alisar["ceja"] * campana(P, c, (0.6 * E, 0.45 * E, 0.2 * E)))
        w *= libre
        Q = P + D
        # Taubin (un paso que suaviza y otro que infla): el laplaciano solo encogía la
        # mandíbula y el mentón (quijada -9,5 puntos) y borraba la esquina de frente.
        for _ in range(pasadas_alisar):
            Q = Q + (w * 0.5)[:, None] * (promedio(Q) - Q)
            Q = Q - (w * 0.53)[:, None] * (promedio(Q) - Q)
        D = Q - P
    D *= libre[:, None]
    for _ in range(suavizado):
        D[mover] = 0.5 * D[mover] + 0.5 * promedio(D)[mover]
    D *= libre[:, None] > 0
    # Sin púas: ningún vértice se aparta más de 0,3 mm del promedio de sus vecinos.
    for _ in range(6):
        prom = promedio(D)
        desvio = np.linalg.norm(D - prom, axis=1)
        exceso = mover & (desvio > 0.0003)
        D[exceso] = prom[exceso] + (D - prom)[exceso] * (0.0003 / desvio[exceso])[:, None]
    # 7. Ojos y boca (versión 3): fuera de las protecciones de arriba, con las suyas.
    if orbita or labio_abajo or labio_arriba or labio_bajar or borde_labio:
        D2 = np.zeros_like(P)
        if orbita:
            for k_ in ("i", "d"):
                c = np.array([(puntos["en_" + k_][0] + puntos["ex_" + k_][0]) / 2, puntos["ps_" + k_][1], puntos["ps_" + k_][2] + 0.09 * E])
                w = campana(P, c, (0.2 * E, 0.2 * E, 0.11 * E))
                w *= np.clip((P[:, 2] - (puntos["ps_" + k_][2] + 0.01 * E)) / (0.03 * E), 0, 1)   # el borde del párpado queda
                D2 += ((orbita + hueco_orbita * np.clip(hueco, 0, 0.006)) * w)[:, None] * N
        z_sto = (puntos["ch_i"][2] + puntos["ch_d"][2]) / 2
        ancho = (abs(puntos["ch_i"][0]) + abs(puntos["ch_d"][0])) / 2
        if labio_abajo or labio_bajar:
            c = np.array([0.0, puntos["li"][1], puntos["li"][2]])
            w = campana(P, c, (ancho * 1.05, 0.03, 0.12 * E)) * (P[:, 2] < z_sto)
            lejos = np.clip((z_sto - P[:, 2]) / (0.05 * E), 0, 1)      # nada en la unión de los labios
            D2 += (labio_abajo * w * lejos)[:, None] * np.array([0.0, -1.0, 0.0])
            D2[:, 2] -= labio_bajar * w * lejos
        if labio_arriba:
            c = np.array([0.0, puntos["ls"][1], puntos["ls"][2]])
            w = campana(P, c, (ancho * 1.05, 0.03, 0.1 * E)) * (P[:, 2] > z_sto)
            lejos = np.clip((P[:, 2] - z_sto) / (0.04 * E), 0, 1)
            D2 += (labio_arriba * w * lejos)[:, None] * np.array([0.0, -1.0, 0.0])
        if borde_labio:
            labios = grupo("lips", 0.5).astype(np.float64)
            borde = labios * (promedio(labios) < 0.999)
            borde = np.maximum(borde, promedio(borde))
            c = np.array([0.0, puntos["ls"][1], (puntos["ls"][2] + puntos["li"][2]) / 2])
            D2 += (borde_labio * borde * campana(P, c, (ancho * 1.4, 0.04, 0.3 * E)))[:, None] * N
        # Sin la protección del globo: la piel del párpado está a 1-4 mm de él y la apagaba
        # entera; como todo empuja hacia afuera, no lo atraviesa.
        D2 *= mover[:, None]
        for _ in range(3):
            D2[mover] = 0.5 * D2[mover] + 0.5 * promedio(D2)[mover]
        D += D2 * mover[:, None]
    # La geometría auxiliar copia la piel más cercana.
    indices_piel = np.nonzero(piel)[0]
    kd = KDTree(len(indices_piel))
    for k, i in enumerate(indices_piel):
        kd.insert(Vector(P[i]), k)
    kd.balance()
    for i in np.nonzero(~piel & ~fijos & (P[:, 2] > z_menton - 0.5 * E))[0]:
        D[i] = D[indices_piel[kd.find(Vector(P[i]))[1]]]
    clave = cuerpo.shape_key_add(name="Ajuste.cara_femenina", from_mix=False)
    inv3 = cuerpo.matrix_world.inverted().to_3x3()
    for i in np.nonzero(np.abs(D).sum(axis=1) > 1e-7)[0]:
        clave.data[i].co += inv3 @ Vector(D[i])
    clave.value = 1.0
    return {"E": E, "max_mm": float(np.linalg.norm(D, axis=1).max() * 1000)}


def _formas_propias(cuerpo, formas):
    """Formas escritas a mano donde los targets de MPFB no alcanzan (fase 9,
    forma en gris): cada forma empuja la piel dentro de un elipsoide con caída
    suave. Una shape key ("Ajuste.formas"), después de los músculos y antes de
    la ropa, el pelo y las cejas (que se ajustan sobre ella). Cada forma:
      hueso, desde: centro = cabeza del hueso + desde (m, en el mundo);
      radio: (rx, ry, rz) del elipsoide (m); cantidad: m en el centro;
      direccion: (dx, dy, dz) o "normal"; mirando (opcional): solo la piel
      cuya normal apunta hacia ahí (peso = el coseno, de 0 a 1);
      simetrico: también del otro lado (x y dirección en espejo);
      suavizar: n pasadas de suavizado laplaciano dentro del elipsoide en lugar
      de un empuje (fuerza: cuánto se mezcla por pasada, 0.5 por defecto)."""
    esqueleto = cuerpo.find_armature()
    posiciones = _posiciones(cuerpo)
    bm = bmesh.new()
    bm.from_mesh(cuerpo.data)
    bm.verts.ensure_lookup_table()
    for v, p in zip(bm.verts, posiciones):
        v.co = cuerpo.matrix_world.inverted() @ p
    bm.normal_update()
    normales = np.array([tuple(v.normal) for v in bm.verts], dtype=np.float32)
    bm.free()
    P = np.array([tuple(p) for p in posiciones], dtype=np.float32)
    # Solo la piel: ni la geometría auxiliar (con la que se ajusta la ropa) ni las
    # orejas (fase 9, vuelta 10: el suavizado movía 16 mm los vértices auxiliares).
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}
    piel = np.array([any(g.group == grupos["body"] and g.weight > 0.5 for g in v.groups)
                     and not any(g.group == grupos.get("ears", -1) and g.weight > 0.1 for g in v.groups)
                     for v in cuerpo.data.vertices], dtype=np.float32)
    desplazamiento = np.zeros_like(P)
    # Proyectar: llevar la piel hacia una superficie de referencia (los puntos objetivo,
    # precalculados por vértice y guardados en tools/datos, relativos a la cabeza del
    # hueso). Peso: el máximo de las zonas (elipsoides con caída) por su fuerza; nada
    # en los grupos excluidos ni cerca de los ojos.
    for forma in formas:
        if not forma.get("proyectar"):
            continue
        datos = np.load(os.path.join(RAIZ, forma["proyectar"]))
        indices, objetivo = datos["indices"], datos["objetivo"]
        base = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones[forma["hueso"]].head_local), dtype=np.float32)
        peso = np.zeros(len(P), dtype=np.float32)
        for zona in forma["zonas"]:
            for lado in ((1, -1) if zona.get("simetrico") else (1,)):
                centro = base + np.array(zona["desde"], dtype=np.float32) * np.array((lado, 1, 1), dtype=np.float32)
                r = np.sqrt((((P - centro) / np.array(zona["radio"], dtype=np.float32)) ** 2).sum(axis=1))
                peso = np.maximum(peso, zona["fuerza"] * np.where(r < 1, 0.5 * (1 + np.cos(np.pi * np.clip(r, 0, 1))), 0.0))
        for zona in forma.get("sin", ()):
            # Zonas donde no se proyecta, con caída suave (la boca entera, no solo los labios).
            centro = base + np.array(zona["desde"], dtype=np.float32)
            r = np.sqrt((((P - centro) / np.array(zona["radio"], dtype=np.float32)) ** 2).sum(axis=1))
            peso *= 1 - np.where(r < 1, 0.5 * (1 + np.cos(np.pi * np.clip(r, 0, 1))), 0.0)
        for nombre in forma.get("excluir", ()):
            if nombre in grupos:
                w = np.zeros(len(P), dtype=np.float32)
                for v in cuerpo.data.vertices:
                    for g in v.groups:
                        if g.group == grupos[nombre]:
                            w[v.index] = g.weight
                peso *= 1 - np.clip(w * 2, 0, 1)
        if forma.get("lejos_de_los_ojos"):
            r0, r1 = forma["lejos_de_los_ojos"]
            for nombre in ("helper-l-eye", "helper-r-eye"):
                ojo = np.array([any(g.group == grupos[nombre] and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices])
                centro = P[ojo].mean(axis=0)
                peso *= np.clip((np.linalg.norm(P - centro, axis=1) - r0) / (r1 - r0), 0, 1)
        peso *= piel
        desplazamiento[indices] += (peso[indices] * forma.get("fuerza", 1.0))[:, None] * (base + objetivo - P[indices])
    for forma in formas:
        if forma.get("suavizar") or forma.get("proyectar"):
            continue
        base = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones[forma["hueso"]].head_local), dtype=np.float32)
        lados = (1, -1) if forma.get("simetrico") else (1,)
        for lado in lados:
            espejo = np.array((lado, 1, 1), dtype=np.float32)
            centro = base + np.array(forma["desde"], dtype=np.float32) * espejo
            r = np.sqrt((((P - centro) / np.array(forma["radio"], dtype=np.float32)) ** 2).sum(axis=1))
            # nucleo: fracción del radio que se mueve entera (para correr el ojo sin deformarlo).
            n0 = forma.get("nucleo", 0.0)
            peso = np.where(r < 1, 0.5 * (1 + np.cos(np.pi * np.clip((r - n0) / (1 - n0), 0, 1))), 0.0)
            if "mirando" in forma:
                peso *= np.clip(normales @ (np.array(forma["mirando"], dtype=np.float32) * espejo), 0, 1)
            if forma.get("direccion", "normal") == "normal":
                d = normales
            else:
                d = np.array(forma["direccion"], dtype=np.float32) * espejo
            # con_ayudas: también el globo del ojo y las pestañas (geometría auxiliar),
            # para correr el ojo entero y no solo los párpados.
            mascara = 1.0 if forma.get("con_ayudas") else piel
            desplazamiento += (peso * mascara * forma["cantidad"])[:, None] * d
    # Suavizado: las entradas con "suavizar" (pasadas) relajan la piel dentro de su
    # elipsoide (laplaciano, mezclado por la misma caída), después de todos los
    # empujes: reparten el giro que dejan los elipsoides en lugar de un pliegue.
    suaves = [f for f in formas if f.get("suavizar") and not f.get("proyectar")]
    if suaves:
        vecinos = [[] for _ in range(len(P))]
        for e in cuerpo.data.edges:
            a_, b_ = e.vertices
            vecinos[a_].append(b_)
            vecinos[b_].append(a_)
        largo = np.array([len(v) for v in vecinos], dtype=np.float32)
        filas = np.repeat(np.arange(len(P)), largo.astype(int))
        cols = np.concatenate([np.array(v, dtype=np.int64) for v in vecinos if v])
        Q = P + desplazamiento
        for forma in suaves:
            base = np.array(tuple(esqueleto.matrix_world @ esqueleto.data.bones[forma["hueso"]].head_local), dtype=np.float32)
            peso = np.zeros(len(P), dtype=np.float32)
            for lado in ((1, -1) if forma.get("simetrico") else (1,)):
                centro = base + np.array(forma["desde"], dtype=np.float32) * np.array((lado, 1, 1), dtype=np.float32)
                r = np.sqrt((((P - centro) / np.array(forma["radio"], dtype=np.float32)) ** 2).sum(axis=1))
                peso = np.maximum(peso, np.where(r < 1, 0.5 * (1 + np.cos(np.pi * np.clip(r, 0, 1))), 0.0))
            peso *= forma.get("fuerza", 0.5) * piel
            for _ in range(int(forma["suavizar"])):
                suma = np.zeros_like(Q)
                np.add.at(suma, filas, Q[cols])
                media = suma / np.maximum(largo, 1)[:, None]
                Q = Q + (media - Q) * peso[:, None]
        desplazamiento = Q - P
    clave = cuerpo.shape_key_add(name="Ajuste.formas", from_mix=False)
    for i in np.nonzero(np.abs(desplazamiento).max(axis=1) > 1e-6)[0]:
        clave.data[i].co += Vector(cuerpo.matrix_world.inverted().to_3x3() @ Vector(desplazamiento[i]))
    clave.value = 1.0


def _musculos_y_tono(cuerpo, musculos=1.0, sol=1.0, codos=1.0, pecas_hombros=0.0):
    """Brazos definidos y piel con variación de tono, como en la referencia
    (lisa y pareja, la piel de MakeHuman se veía de plástico y los brazos como
    tubos). Los músculos son bultos en coordenadas de cada hueso (deltoides,
    bíceps, tríceps y antebrazo): su relieve, en metros, va al normal map
    (_poros) y oscurece apenas los surcos. El tono: más tostado y rojizo
    donde da el sol (hombros, espalda alta, arriba de los brazos), codos más
    rojizos, el interior de los brazos más claro y pecas en los hombros."""
    esqueleto = cuerpo.find_armature()
    huesos = {b.name: (esqueleto.matrix_world @ b.head_local, esqueleto.matrix_world @ b.tail_local) for b in esqueleto.data.bones}
    posiciones = _posiciones(cuerpo)
    bm = bmesh.new()
    bm.from_mesh(cuerpo.data)
    bm.verts.ensure_lookup_table()
    for v, p in zip(bm.verts, posiciones):
        v.co = cuerpo.matrix_world.inverted() @ p
    bm.normal_update()
    normales = np.array([tuple((cuerpo.matrix_world.to_3x3() @ v.normal).normalized()) for v in bm.verts])
    bm.free()
    hay, mapa = _mapa_de_vertices(cuerpo, np.column_stack([np.array([tuple(p) for p in posiciones]), normales]))
    P, N = mapa[..., :3], mapa[..., 3:]
    alto, ancho = hay.shape
    # Todo del lado izquierdo (+x): el cuerpo es simétrico.
    Q = P * np.array([1.0, 1.0, 1.0], dtype=np.float32)
    Q[..., 0] = np.abs(Q[..., 0])
    Nq = N.copy()
    Nq[..., 0] *= np.sign(P[..., 0] + 1e-9)

    relieve, (t, phi, brazo), (t2, phi2, antebrazo) = _relieve_muscular(Q, huesos)
    relieve *= musculos * hay
    # Cuerpo 4: los surcos entre músculos que la malla no sostiene (_definicion, fino).
    definicion = PERSONAJES.get(cuerpo.name.lower(), {}).get("definicion", 0.0)
    if definicion:
        relieve = relieve + definicion * _definicion(Q, huesos)[1] * hay
    _MUSCULOS[cuerpo.name] = (relieve, P, hay)

    def suavizar(a, pasos, d=1):
        for _ in range(pasos):
            a = (a + np.roll(a, d, 0) + np.roll(a, -d, 0) + np.roll(a, d, 1) + np.roll(a, -d, 1)) / 5
        return a

    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    # Surcos un poco más oscuros (el normal map solo, con luz de frente, no se ve).
    surco = np.clip((suavizar(relieve, 6, 4) - relieve) / 0.002, -1.0, 1.0)
    px[..., :3] *= (1.0 - 0.07 * surco)[..., None]
    # Sol: hombros, espalda alta y lo de arriba de los brazos, más tostado y rojizo.
    arriba = np.clip((N[..., 2] - 0.15) / 0.6, 0, 1) * np.clip((P[..., 2] - 1.05) / 0.15, 0, 1)
    espalda = np.clip(N[..., 1] / 0.7, 0, 1) * np.clip((P[..., 2] - 1.2) / 0.15, 0, 1)
    # (Sin la cara: su tono ya está medido contra el recuadro ROSTRO.)
    cuello = np.clip((1.49 - P[..., 2]) / 0.04, 0, 1)
    asoleado = suavizar(np.clip(arriba + 0.5 * espalda, 0, 1) * cuello * hay, 4, 3) * sol
    px[..., :3] *= (1.0 - asoleado[..., None] * np.array([0.06, 0.1, 0.13], dtype=np.float32))
    # Codos: rojizos y algo más oscuros, atrás de la articulación.
    codo = np.array(tuple(huesos["lowerarm_l"][0]), dtype=np.float32)
    cerca = np.exp(-(np.linalg.norm(Q - codo, axis=-1) / 0.03) ** 2) * np.clip((phi2 - 90) / 40, 0, 1) * hay
    px[..., :3] *= (1.0 - codos * cerca[..., None] * np.array([0.04, 0.12, 0.13], dtype=np.float32))
    # El interior de los brazos, más claro (le da menos el sol).
    adentro = (brazo * _bulto(t, phi, 0.5, 0.6, -90.0, 60.0) + antebrazo * _bulto(t2, phi2, 0.5, 0.7, -90.0, 70.0)) * hay
    px[..., :3] *= (1.0 + 0.06 * suavizar(adentro, 3, 3))[..., None]
    if pecas_hombros:
        azar = np.random.default_rng(11)
        puntos = suavizar((azar.random((alto, ancho)) < 0.004).astype(np.float32), 2)
        hombros = asoleado * np.clip((P[..., 2] - 1.25) / 0.1, 0, 1)
        px[..., :3] *= (1.0 - np.clip(puntos * 4.0, 0, 1) * hombros * pecas_hombros * azar.uniform(0.4, 1.0, (alto, ancho)))[..., None]
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


def _normales_y_pliegues(cuerpo, pasos=40):
    """Por vértice (en reposo): posición, normal y cuánto sobresale (+) o se
    hunde (-) respecto de la superficie suavizada "pasos" veces (m): los
    pómulos, el puente de la nariz y el mentón salen; las cuencas, los costados
    de la nariz y debajo de los pómulos se hunden."""
    posiciones = np.array([tuple(p) for p in _posiciones(cuerpo)], dtype=np.float32)
    bm = bmesh.new()
    bm.from_mesh(cuerpo.data)
    bm.verts.ensure_lookup_table()
    inversa = cuerpo.matrix_world.inverted()
    for v, p in zip(bm.verts, posiciones):
        v.co = inversa @ Vector(p)
    bm.normal_update()
    normales = np.array([tuple((cuerpo.matrix_world.to_3x3() @ v.normal).normalized()) for v in bm.verts], dtype=np.float32)
    bm.free()
    aristas = np.array([tuple(e.vertices) for e in cuerpo.data.edges])
    grado = np.bincount(aristas.ravel(), minlength=len(posiciones)).astype(np.float32)[:, None]
    suave = posiciones.copy()
    for _ in range(pasos):
        suma = np.zeros_like(suave)
        np.add.at(suma, aristas[:, 0], suave[aristas[:, 1]])
        np.add.at(suma, aristas[:, 1], suave[aristas[:, 0]])
        suave = np.where(grado > 0, suma / np.maximum(grado, 1), suave)
    return posiciones, normales, np.einsum("ij,ij->i", posiciones - suave, normales)


def _modelado_cara(cuerpo, fuerza=1.0, z_cuello=1.49, sombra_max=1.0):
    """Luces y sombras de la cara en la textura, como en el recuadro ROSTRO:
    con la piel pareja de MakeHuman la cara se veía plana, de muñeca. Lo que
    sobresale (pómulos, puente de la nariz, frente, mentón) se aclara; lo
    hundido (debajo de los pómulos, costados de la nariz, sienes, debajo del
    labio) y lo que mira hacia abajo (debajo de la mandíbula y de la nariz) se
    oscurece. Más suave en el cuello y nada debajo de "z_cuello" - 0.1.
    "sombra_max" limita cuánto oscurece (fracción): en las cuencas hondas, sin
    límite, quedaba un antifaz."""
    posiciones, normales, pliegue = _normales_y_pliegues(cuerpo)
    hay, mapa = _mapa_de_vertices(cuerpo, np.column_stack([posiciones, normales, pliegue]), z_cuello - 0.12)
    P, N, H = mapa[..., :3], mapa[..., 3:6], mapa[..., 6]
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    alto, ancho = hay.shape
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    # 1 en la cabeza, 0.5 en el cuello, nada en el pecho.
    zona = (0.5 * np.clip((P[..., 2] - z_cuello + 0.1) / 0.05, 0, 1) + 0.5 * np.clip((P[..., 2] - z_cuello) / 0.05, 0, 1)) * hay
    forma = np.clip(H / 0.004, -1.0, 1.0)
    luz = np.where(forma > 0, 0.06 * forma, 0.13 * forma)
    abajo = np.clip((-N[..., 2] - 0.25) / 0.5, 0, 1)
    luz -= 0.08 * abajo
    px[..., :3] *= np.maximum(1.0 + fuerza * luz * zona, 1.0 - sombra_max)[..., None]
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


_BRILLO_LABIOS = {}


def _puntos_de_cabeza(cuerpo, archivo, posiciones=None):
    """Los puntos de medición de la cabeza (ojos, nariz, boca) sobre la malla de
    ahora, con las baricéntricas guardadas en el npz de cabeza_ref3d."""
    datos = np.load(os.path.join(RAIZ, archivo))
    P = np.array([tuple(p) for p in (posiciones or _posiciones(cuerpo))], dtype=np.float64)
    L = (P[datos["lm_vertices"]] * datos["lm_pesos"][..., None]).sum(axis=1)
    return {str(n): L[i] for i, n in enumerate(datos["lm_nombres"])}, P


def _labios_de_referencia(cuerpo, archivo, referencia, borde=0.0015, adentro=0.45, fuerza=1.0, intensidad=1.0,
                          llenar=0.0, tinte=(1.0, 1.0, 1.0), brillo=0.0, saturar=1.0, tono_ref=False, llenar_arriba=None,
                          mate_borde=0.0, relacion_fija=None):
    """Pinta los labios donde están en la referencia en color, sobre la cara de
    ahora (la cabeza envuelta tiene el labio de arriba más fino que los labios
    pintados de MakeHuman, que quedaban como un bigote). Toda la zona de la
    boca se repinta: la piel de alrededor (su color medio) por la relación
    labio/piel de la referencia, en lineal, con su forma, sus dos tonos y la
    línea entre los labios. Lo de adentro de la boca (que se veía como una raya
    roja) queda oscuro ("adentro": fracción del labio de arriba).
    La referencia se lleva a la cara por la línea de los ojos (mitad de los
    párpados), la unión de los labios (la parte más honda del perfil entre
    los labios) y el ancho de la boca (las comisuras)."""
    puntos, P = _puntos_de_cabeza(cuerpo, archivo)
    z_ojos = (puntos["ps_i"][2] + puntos["pi_i"][2] + puntos["ps_d"][2] + puntos["pi_d"][2]) / 4
    x_comisura = (abs(puntos["ch_i"][0]) + abs(puntos["ch_d"][0])) / 2
    medio = P[(np.abs(P[:, 0]) < 0.002) & (P[:, 2] < puntos["ls"][2]) & (P[:, 2] > puntos["li"][2]) & (P[:, 1] < puntos["ls"][1] + 0.012)]
    z_union = float(medio[np.argmax(medio[:, 1]), 2])
    y_union = float(medio[:, 1].max())
    # Referencia, de frente, en el cuadro de 1024 de medir_cabeza (E = 250 px de ojos a mentón).
    imagen = bpy.data.images.load(os.path.join(RAIZ, referencia), check_existing=True)
    imagen.colorspace_settings.name = "Non-Color"
    w_, h_ = imagen.size
    todo = np.array(imagen.pixels[:], dtype=np.float32).reshape(h_, w_, 4)[::-1, :, :3]   # fila 0 arriba
    celda = todo[:w_ // 3, :w_ // 3]
    ref = np.repeat(np.repeat(celda, 1024 // celda.shape[0], axis=0), 1024 // celda.shape[1], axis=1) ** 2.2
    REF_OJOS, REF_UNION, REF_COMISURAS, REF_MEDIO = 340.5, 497.5, (508.0, 621.5), 565.0
    ventana = ref[455:560, 470:665]
    rg = ventana[..., 0] / (ventana[..., 1] + 1e-4)
    piel_ref = np.median(np.concatenate([ventana[:10].reshape(-1, 3), ventana[-12:].reshape(-1, 3)]), axis=0)
    rg_piel = np.median(np.concatenate([rg[:10].ravel(), rg[-12:].ravel()]))
    mascara = np.clip((rg - rg_piel - 0.12) / 0.25, 0, 1)
    mascara[:13] = 0     # la nariz, arriba
    relacion = ventana / piel_ref
    for _ in range(2):   # suavizado leve (con más, la línea entre los labios se ensanchaba a 4 mm)
        relacion = (relacion + np.roll(relacion, 1, 0) + np.roll(relacion, -1, 0) + np.roll(relacion, 1, 1) + np.roll(relacion, -1, 1)) / 5
        mascara = (mascara + np.roll(mascara, 1, 0) + np.roll(mascara, -1, 0) + np.roll(mascara, 1, 1) + np.roll(mascara, -1, 1)) / 5
    escala_z = (REF_UNION - REF_OJOS) / (z_ojos - z_union)                     # px por m, en alto
    escala_x = (REF_COMISURAS[1] - REF_COMISURAS[0]) / (2 * x_comisura)        # px por m, en ancho
    bm = bmesh.new(); bm.from_mesh(cuerpo.data); bm.verts.ensure_lookup_table()
    inversa = cuerpo.matrix_world.inverted()
    for v, p in zip(bm.verts, P):
        v.co = inversa @ Vector(p)
    bm.normal_update()
    normales = np.array([tuple((cuerpo.matrix_world.to_3x3() @ v.normal).normalized()) for v in bm.verts])
    bm.free()
    hay, mapa = _mapa_de_vertices(cuerpo, np.column_stack([P, normales]), z_union - 0.06)
    X, Y, Z, NY = mapa[..., 0], mapa[..., 1], mapa[..., 2], mapa[..., 4]
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    alto, ancho = hay.shape
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    lineal = px[..., :3] ** 2.2
    # Zona de la boca (elipse en x, z), con caída; la piel de alrededor da el tono.
    ex = X / (x_comisura + 0.012)
    ez = (Z - z_union) / np.where(Z > z_union, 0.016, 0.018)
    r = np.sqrt(ex ** 2 + ez ** 2)
    zona = hay & (r < 1.0)
    # Tono de la piel en cada punto, interpolado desde afuera de la zona (convolución
    # normalizada en la textura): con un solo tono medio quedaba un óvalo más claro.
    fuera = (hay & (r > 1.0)).astype(np.float32)
    suma, cuenta = lineal * fuera[..., None], fuera.copy()
    for _ in range(25):
        suma = (suma + np.roll(suma, 2, 0) + np.roll(suma, -2, 0) + np.roll(suma, 2, 1) + np.roll(suma, -2, 1)) / 5
        cuenta = (cuenta + np.roll(cuenta, 2, 0) + np.roll(cuenta, -2, 0) + np.roll(cuenta, 2, 1) + np.roll(cuenta, -2, 1)) / 5
    piel = suma / np.maximum(cuenta, 1e-6)[..., None]
    # Acotado al tono medio de un anillo de piel de frente alrededor de la boca: junto a la unión
    # de los labios la textura vecina es oscura y la estimación daba casi negro.
    anillo = hay & (r > 1.1) & (r < 1.6) & (NY < -0.5)
    medio_anillo = np.median(lineal[anillo], axis=0)
    piel = np.clip(piel, medio_anillo * 0.8, medio_anillo * 1.15)
    peso = np.clip((1.0 - r) / 0.4, 0, 1) * zona
    # "llenar" (m): los labios se pintan más altos (arriba) y más bajos (abajo) que en la referencia.
    arriba_ll = llenar if llenar_arriba is None else llenar_arriba
    z_ref = np.where(Z > z_union, z_union + (Z - z_union) / (1 + arriba_ll / 0.009), z_union + (Z - z_union) / (1 + llenar / 0.011))
    fila = np.clip(np.round(REF_OJOS + (z_ojos - z_ref) * escala_z).astype(np.int32) - 455, 0, ventana.shape[0] - 1)
    columna = np.clip(np.round(REF_MEDIO + X * escala_x).astype(np.int32) - 470, 0, ventana.shape[1] - 1)
    m = mascara[fila, columna] * fuerza
    rel = relacion[fila, columna]
    # Sin los brillos de la referencia (luz de la foto): el labio no más claro que la piel.
    luz = rel.mean(axis=-1, keepdims=True)
    rel = rel / np.maximum(luz / np.minimum(luz, 1.0), 1.0)
    # La referencia se proyecta de frente: lo que no mira adelante (la cara de arriba del labio
    # de abajo, que mira arriba) tomaba toda la línea oscura entre los labios. Ahí va el tono medio.
    # (Textura 2: con un solo tono medio el labio de arriba, que mira abajo, quedaba gris.)
    # Un tono parejo por labio (la mediana de la referencia), y de la referencia solo lo más
    # oscuro (la línea entre los labios, los bordes): sus brillos dejaban el labio blanquecino.
    def mediana_de(f0, f1):
        sel = mascara[f0:f1] > 0.6
        return np.median(relacion[f0:f1][sel], axis=0)
    rel_medio = np.where((Z > z_union)[..., None], mediana_de(13, 42), mediana_de(46, 90))
    de_frente = np.clip((-NY - 0.3) / 0.4, 0, 1)[..., None]
    # En las comisuras, sin lo oscuro de la referencia (caían oscuras en el juego).
    centro = np.clip((0.85 * x_comisura - np.abs(X)) / (0.2 * x_comisura), 0, 1)[..., None]
    rel = (np.minimum(rel, rel_medio) * centro + rel_medio * (1 - centro)) * de_frente + rel_medio * (1 - de_frente)
    rel = rel ** intensidad      # con la luz del juego, la relación de la referencia quedaba pálida
    rel = rel * (1 + m[..., None] * (np.array(tinte, dtype=np.float32) - 1))   # hacia el terracota de la referencia
    rel = np.maximum(rel, 0.35)   # la línea entre los labios, oscura pero no negra
    if relacion_fija:
        # Textura 3: color fijo por labio, como relación con la piel en sRGB ((arriba), (abajo)):
        # con el tono de la referencia saturado quedaban naranjas; con más azul que verde, rosados.
        arriba_f, abajo_f = (np.array(c, dtype=np.float32) ** 2.2 for c in relacion_fija)
        objetivo = np.where((Z > z_union)[..., None], arriba_f, abajo_f)
        lum = np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
        detalle = np.clip((rel @ lum) / (rel_medio @ lum), 0.45, 1.0)[..., None]   # solo lo que oscurece
        color = piel * (1 + m[..., None] * (objetivo * detalle - 1))
    elif tono_ref:
        # El color del labio de la referencia (su tono), con la luminancia de nuestra piel: por la
        # relación, el labio heredaba el naranja de la piel. (Textura 2.)
        lum = np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
        labio_ref = rel * piel_ref
        labio = labio_ref * ((piel @ lum) / float(piel_ref @ lum))[..., None]
        color = piel * (1 - m[..., None]) + labio * m[..., None]
    else:
        color = piel * (1 + m[..., None] * (rel - 1))
    if saturar != 1.0:
        # Más color en el labio, sin oscurecerlo (con la relación a una potencia quedaba marrón).
        gris = (color @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32))[..., None]
        color = gris + (color - gris) * (1 + (saturar - 1) * m[..., None])
    lineal = lineal * (1 - peso[..., None]) + color * peso[..., None]
    if brillo:
        # El labio de abajo, húmedo: más brillo (lo usa _rugosidad_piel).
        # Solo una franja al medio del labio de abajo (en todo el labio se veía gris con la luz).
        franja = np.exp(-(X / (0.5 * x_comisura)) ** 2) * np.exp(-((Z - z_union + 0.0045) / 0.0022) ** 2)
        _BRILLO_LABIOS[cuerpo.name] = brillo * m * peso * franja * np.clip((-NY - 0.2) / 0.4, 0, 1)
    if mate_borde:
        # El borde del labio de arriba, mate: su brillo se leía como una línea clara de bigote.
        borde_arriba = peso * (Z > z_union + 0.002) * np.clip((z_union + 0.014 - Z) / 0.003, 0, 1)
        _BRILLO_LABIOS[cuerpo.name] = _BRILLO_LABIOS.get(cuerpo.name, 0) - mate_borde * borde_arriba
    # La boca por dentro (su propia isla en la textura, que va más allá de la zona): toda
    # oscura, del tono del labio; entre los labios entreabiertos se veía roja.
    # Por dentro: los vértices que tienen piel delante (a menos de 2,5 mm en x y z y más de
    # 4 mm más adelante); se pintan sus caras enteras en la textura, estén en la isla que estén
    # (el borde de adentro de los labios usa la isla de la boca).
    cerca_boca = np.nonzero((np.abs(P[:, 0]) < x_comisura + 0.006) & (np.abs(P[:, 2] - z_union) < 0.015)
                            & (P[:, 1] < puntos["ch_i"][1] + 0.03))[0]
    Q = P[cerca_boca]
    dxz = np.hypot(Q[:, None, 0] - Q[None, :, 0], Q[:, None, 2] - Q[None, :, 2])
    tapado = ((dxz < 0.0025) & (Q[None, :, 1] < Q[:, None, 1] - 0.004)).any(axis=1)
    adentro_v = np.zeros(len(P), dtype=bool); adentro_v[cerca_boca[tapado]] = True
    cavidad = np.zeros((alto, ancho), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    # Islas de la textura (caras unidas por esquinas con el mismo vértice y la misma uv):
    # se pinta la isla entera si la mayoría de sus caras cerca de la boca está tapada.
    padre = list(range(len(cuerpo.data.polygons)))
    def raiz(i):
        while padre[i] != i:
            padre[i] = padre[padre[i]]; i = padre[i]
        return i
    esquinas = {}
    for cara in cuerpo.data.polygons:
        for l in cara.loop_indices:
            clave = (cuerpo.data.loops[l].vertex_index, round(uv[l].uv.x, 5), round(uv[l].uv.y, 5))
            if clave in esquinas:
                padre[raiz(cara.index)] = raiz(esquinas[clave])
            else:
                esquinas[clave] = cara.index
    en_boca = {}
    for cara in cuerpo.data.polygons:
        vs = list(cara.vertices)
        if all(abs(P[i, 2] - z_union) < 0.015 and abs(P[i, 0]) < x_comisura + 0.006 for i in vs):
            r_ = raiz(cara.index); t, n_ = en_boca.get(r_, (0, 0))
            en_boca[r_] = (t + (sum(adentro_v[i] for i in vs) * 2 >= len(vs)), n_ + 1)
    islas = {r_ for r_, (t, n_) in en_boca.items() if t >= 0.3 * n_ and n_ >= 4}
    for cara in cuerpo.data.polygons:
        if raiz(cara.index) in islas and all(abs(P[i, 2] - z_union) < 0.035 for i in cara.vertices):
            puntos_uv = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
            centro_uv = np.mean(puntos_uv, axis=0)
            puntos_uv = [tuple(centro_uv + (np.array(q) - centro_uv) * 1.35) for q in puntos_uv]
            for k in range(1, len(puntos_uv) - 1):
                _rellenar_triangulo(cavidad, puntos_uv[0], puntos_uv[k], puntos_uv[k + 1])
    for _ in range(2):
        cavidad = (cavidad + np.roll(cavidad, 1, 0) + np.roll(cavidad, -1, 0) + np.roll(cavidad, 1, 1) + np.roll(cavidad, -1, 1)) / 5
    # Del tono del labio de abajo, más oscuro, como la línea entre los labios de la referencia.
    # (Casi negra se leía abierta; con normales hacia atrás también se oscurecía el labio de abajo.)
    labio_abajo = (mascara[:, :, None] * relacion)[60:95].reshape(-1, 3).sum(axis=0) / (mascara[60:95].sum() + 1e-6)
    oscuro = np.median(piel[zona], axis=0) * np.array([0.3, 0.17, 0.16], dtype=np.float32) * adentro / 0.45
    lineal = lineal * (1 - cavidad[..., None]) + oscuro * cavidad[..., None]
    # Las caras de la unión de los labios son casi líneas en la textura: no cubren el centro de
    # ningún píxel y quedaban con el negro original, que el juego sí muestra. Se extiende lo
    # pintado a los píxeles vacíos de alrededor.
    escrito = (peso > 0) | (cavidad > 0.5)
    for _ in range(6):
        vecinos = [np.roll(escrito, d, e) for e in (0, 1) for d in (1, -1)]
        nuevo = ~hay & ~escrito & np.any(vecinos, axis=0)
        if not nuevo.any():
            break
        suma = sum(np.roll(lineal * escrito[..., None], d, e) for e in (0, 1) for d in (1, -1))
        n_ = sum(v.astype(np.float32) for v in vecinos)
        lineal[nuevo] = suma[nuevo] / np.maximum(n_[nuevo], 1)[..., None]
        escrito |= nuevo
    px[..., :3] = np.clip(lineal, 0, 1) ** (1 / 2.2)
    nodo.image.pixels = px.ravel()
    nodo.image.save()


def _ablandar_mejillas(cuerpo, archivo, luz=0.05, relleno=0.6, naranja=0.0):
    """La cabeza envuelta tiene el hueco bajo el pómulo y el borde de la
    mandíbula marcados, y con la luz del juego la cara se leía chupada y
    masculina. Sin tocar la forma: aclara lo hundido de la mejilla y lo que
    mira abajo bajo la mandíbula ("luz", fracción) y suma al relieve del
    normal map lo contrario del hueco ("relleno": fracción del hueco, en m), así
    la luz lo marca menos."""
    puntos, _ = _puntos_de_cabeza(cuerpo, archivo)
    posiciones, normales, pliegue = _normales_y_pliegues(cuerpo)
    z_pomulo = (puntos["pom_i"][2] + puntos["pom_d"][2]) / 2
    x_comisura = (abs(puntos["ch_i"][0]) + abs(puntos["ch_d"][0])) / 2
    z_boca = (puntos["ch_i"][2] + puntos["ch_d"][2]) / 2
    hay, mapa = _mapa_de_vertices(cuerpo, np.column_stack([posiciones, normales, pliegue]), z_boca - 0.1)
    P, N, H = mapa[..., :3], mapa[..., 3:6], mapa[..., 6]
    ax, z = np.abs(P[..., 0]), P[..., 2]
    # Mejilla: entre el pómulo y la mandíbula, al costado de la boca; mandíbula: lo que mira abajo.
    mejilla = np.clip((z_pomulo - 0.008 - z) / 0.01, 0, 1) * np.clip((z - (z_boca - 0.045)) / 0.015, 0, 1) \
        * np.clip((ax - x_comisura * 0.8) / 0.01, 0, 1) * (N[..., 1] < 0.3)
    mandibula = np.clip((-N[..., 2] - 0.2) / 0.4, 0, 1) * np.clip((z - (z_boca - 0.09)) / 0.02, 0, 1) \
        * np.clip((z_boca - 0.01 - z) / 0.01, 0, 1)
    zona = np.clip(mejilla + mandibula, 0, 1) * hay
    hueco = np.clip(-H / 0.004, 0, 1)
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    alto, ancho = hay.shape
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    px[..., :3] *= (1.0 + luz * zona * np.maximum(hueco, mandibula))[..., None]
    if naranja:
        # Nariz y frente menos naranjas (textura 2): hacia el gris de la misma luminancia.
        z_ojos = (puntos["ps_i"][2] + puntos["pi_i"][2]) / 2
        z_alas = (puntos["al_i"][2] + puntos["al_d"][2]) / 2
        adelante = N[..., 1] < -0.3
        nariz = np.exp(-(P[..., 0] / 0.012) ** 2) * np.clip((P[..., 2] - z_alas + 0.006) / 0.006, 0, 1) * np.clip((z_ojos + 0.012 - P[..., 2]) / 0.008, 0, 1)
        frente = np.exp(-(P[..., 0] / 0.045) ** 2) * np.clip((P[..., 2] - z_ojos - 0.025) / 0.01, 0, 1) * np.clip((z_ojos + 0.075 - P[..., 2]) / 0.015, 0, 1)
        a = (np.clip(nariz + frente, 0, 1) * adelante * hay * naranja)[..., None]
        gris = (px[..., :3] @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32))[..., None]
        px[..., :3] = px[..., :3] * (1 - a) + gris * a
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()
    if cuerpo.name in _MUSCULOS:
        relieve, Pm, haym = _MUSCULOS[cuerpo.name]
        _MUSCULOS[cuerpo.name] = (relieve - relleno * np.minimum(H, 0.0) * zona, Pm, haym)


def _contorno_ojos(cuerpo, oscuro=0.45, ancho=0.0018, abajo=0.2, pliegue=0.1, alto_pliegue=0.0065, parpado=0.0):
    """Los ojos de la cabeza envuelta se leían muy abiertos, con blanco
    alrededor: pinta la línea de las pestañas sobre el borde del párpado de
    arriba ("oscuro", en "ancho" m), una más suave abajo ("abajo") y la sombra
    del pliegue a "alto_pliegue" m sobre el borde ("pliegue"). El borde es el
    del agujero del ojo en la malla del cuerpo."""
    posiciones = np.array([tuple(p) for p in _posiciones(cuerpo)], dtype=np.float64)
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}
    cuenta = {}
    for cara in cuerpo.data.polygons:
        vs = list(cara.vertices)
        for a, b in zip(vs, vs[1:] + vs[:1]):
            k = (min(a, b), max(a, b)); cuenta[k] = cuenta.get(k, 0) + 1
    borde = np.zeros(len(posiciones), dtype=bool)
    for (a, b), c in cuenta.items():
        if c == 1:
            borde[a] = borde[b] = True
    hay, mapa = _mapa_de_vertices(cuerpo, posiciones, posiciones[:, 2].max() - 0.25)
    P = mapa
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    alto_img, ancho_img = hay.shape
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto_img, ancho_img, 4)
    factor = np.ones((alto_img, ancho_img), dtype=np.float32)
    for nombre in ("helper-l-eye", "helper-r-eye"):
        ojo = np.array([any(g.group == grupos[nombre] and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices])
        centro = posiciones[ojo].mean(axis=0)
        aro = posiciones[borde & (np.linalg.norm(posiciones - centro, axis=1) < 0.025) & (posiciones[:, 1] < centro[1])]
        if len(aro) < 6:
            continue
        cerca = hay & (np.linalg.norm(P - centro, axis=-1) < 0.03)
        idx = np.nonzero(cerca)
        Q = P[idx]
        d = np.linalg.norm(Q[:, None] - aro[None], axis=-1)
        k = d.argmin(axis=1); dist = d.min(axis=1)
        arriba = aro[k, 2] > centro[2]
        f = np.where(arriba, 1 - oscuro * np.exp(-(dist / ancho) ** 2) - pliegue * np.exp(-((dist - alto_pliegue) / 0.0025) ** 2)
                     - parpado * np.clip((alto_pliegue - dist) / 0.002, 0, 1),
                     1 - abajo * np.exp(-(dist / (ancho * 0.6)) ** 2))
        factor[idx] = np.minimum(factor[idx], f)
    px[..., :3] *= factor[..., None]
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


def _oscurecer_cejas(cuerpo, factor=0.5):
    """La malla de las cejas trae pelitos claros alrededor de la ceja, que con la
    cabeza envuelta se leían como un arco claro encima. Una copia de su textura
    con el color multiplicado por "factor" (la de MakeHuman no se toca)."""
    ceja = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".eyebrow"))
    for material in ceja.data.materials:
        for nodo in material.node_tree.nodes:
            if nodo.type == "TEX_IMAGE" and nodo.image and nodo.name.lower().startswith("diffuse"):
                original = nodo.image
                copia = bpy.data.images.new(cuerpo.name.lower() + "_cejas.png", *original.size, alpha=True)
                px = np.array(original.pixels[:], dtype=np.float32).reshape(-1, 4)
                px[:, :3] *= factor
                copia.pixels = px.ravel()
                copia.filepath_raw = os.path.join(bpy.app.tempdir, copia.name)
                copia.file_format = "PNG"
                copia.save()
                nodo.image = copia


def _rubor(cuerpo, fuerza=1.0):
    """Rubor en las mejillas y la punta de la nariz, como en la referencia en
    color: ahí la piel es más rosada que en la frente (verde/rojo 0,64 contra
    0,72). Baja el verde y el azul con una mancha suave en 3D; "fuerza" 1
    los baja 11 % y 13 % en el centro de la mejilla."""
    posiciones = _posiciones(cuerpo)
    grupos = {g.name: g.index for g in cuerpo.vertex_groups}
    puntos = [p for v, p in zip(cuerpo.data.vertices, posiciones)
              if any(g.group == grupos["joint-l-eye"] and g.weight > 0.5 for g in v.groups)]
    ojo = sum(puntos, Vector()) / len(puntos)
    ojo_x, ojo_z = abs(ojo.x), ojo.z
    nodo, hay, X, Y, Z = _mapa_de_posiciones(cuerpo, posiciones, ojo_z - 0.12)
    tam_x, tam_y = nodo.image.size
    adelante = hay & (Y < Y[hay].min() + 0.06)
    m = np.zeros(X.shape, dtype=np.float32)
    for s in (-1, 1):
        m = np.maximum(m, np.exp(-(((X - s * (ojo_x + 0.006)) / 0.022) ** 2 + ((Z - ojo_z + 0.032) / 0.018) ** 2)))
    # La punta y las alas de la nariz, más suave.
    m = np.maximum(m, 0.7 * np.exp(-((X / 0.014) ** 2 + ((Z - ojo_z + 0.045) / 0.012) ** 2)))
    m *= adelante * fuerza
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(tam_y, tam_x, 4)
    px[..., 1] *= 1 - 0.11 * m
    px[..., 2] *= 1 - 0.13 * m
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


def _ruido_3d(P, longitudes, semilla):
    """Ruido parejo en el espacio (sin costuras entre las islas de la textura):
    valores al azar en una grilla de cada una de las "longitudes" (m),
    interpolados suave. Media 0, desvío 1. (Con sumas de ondas salían rayas.)"""
    azar = np.random.default_rng(semilla)
    total = np.zeros(P.shape[:-1], dtype=np.float32)
    minimo = P.reshape(-1, 3).min(axis=0) - 0.01
    for largo in longitudes:
        g = (P - minimo) / largo + azar.uniform(0, 1, 3).astype(np.float32)
        i0 = np.floor(g).astype(np.int32)
        f = g - i0
        f = f * f * (3 - 2 * f)
        grilla = azar.random(tuple(i0.reshape(-1, 3).max(axis=0) + 2)).astype(np.float32)
        capa = np.zeros_like(total)
        for dx in (0, 1):
            for dy in (0, 1):
                for dz in (0, 1):
                    peso = ((f[..., 0] if dx else 1 - f[..., 0]) * (f[..., 1] if dy else 1 - f[..., 1])
                            * (f[..., 2] if dz else 1 - f[..., 2]))
                    capa += peso * grilla[i0[..., 0] + dx, i0[..., 1] + dy, i0[..., 2] + dz]
        total += capa * largo ** 0.5
    return (total - total.mean()) / (total.std() + 1e-6)


def _tierra_y_raspones(cuerpo, tierra=1.0, raspones=12, semilla=21, z_cuello=1.49):
    """Como en la referencia: piel con tierra y polvo en manchas (más en los
    antebrazos, los codos y los hombros; apenas en la cara) y raspones finos
    en los brazos. Todo en 3D: las manchas no se cortan en las costuras."""
    esqueleto = cuerpo.find_armature()
    huesos = {b.name: (esqueleto.matrix_world @ b.head_local, esqueleto.matrix_world @ b.tail_local) for b in esqueleto.data.bones}
    posiciones = np.array([tuple(p) for p in _posiciones(cuerpo)], dtype=np.float32)
    hay, P = _mapa_de_vertices(cuerpo, posiciones)
    Q = P.copy()
    Q[..., 0] = np.abs(Q[..., 0])
    _, (t, phi, brazo), (t2, phi2, antebrazo) = _relieve_muscular(Q, huesos)
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    alto, ancho = hay.shape
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    cara = np.clip((P[..., 2] - z_cuello) / 0.03, 0, 1)
    donde = 0.4 + 0.4 * brazo + 0.9 * antebrazo - 0.2 * cara
    codo = np.array(tuple(huesos["lowerarm_l"][0]), dtype=np.float32)
    donde += 0.5 * np.exp(-(np.linalg.norm(Q - codo, axis=-1) / 0.05) ** 2)
    # Manchas sueltas (un cuarto de la piel): pareja, la tierra se veía como bronceado.
    manchas = np.clip((_ruido_3d(P, (0.02, 0.05, 0.12), semilla) - 0.6) / 0.7, 0, 1)
    polvo = np.clip(_ruido_3d(P, (0.01, 0.025), semilla + 1) * 0.5 + 0.5, 0, 1)
    cantidad = np.clip(tierra * np.minimum(donde, 1.2) * (0.55 * manchas + 0.08 * polvo), 0, 0.6) * hay
    color = np.array((0.36, 0.27, 0.19), dtype=np.float32)
    # Multiplica (oscurece y lleva al marrón), sin tapar la piel.
    px[..., :3] *= (1.0 - cantidad[..., None] * (1.0 - color / 0.62))
    # Raspones: rayas finas rojizas en los brazos, con algo de largo y curva.
    azar = np.random.default_rng(semilla + 2)
    granos = 0.6 + 0.4 * np.clip(_ruido_3d(P, (0.004,), semilla + 3) * 0.5 + 0.5, 0, 1)
    for _ in range(raspones):
        hueso = azar.choice(["upperarm_l", "lowerarm_l", "upperarm_r", "lowerarm_r"])
        cabeza, cola = (np.array(tuple(x), dtype=np.float32) for x in huesos[hueso])
        lado = 1.0 if hueso.endswith("_l") else -1.0
        tt, ff, rr = _coordenadas_hueso(Q, huesos, hueso.replace("_r", "_l"))
        # Solo sobre ese brazo (lejos del eje, el ángulo alrededor no tiene sentido).
        mios = hay & (P[..., 0] * lado > 0.05) & (rr < 0.07) & (tt > 0.05) & (tt < 0.95)
        t0, f0 = azar.uniform(0.25, 0.85), azar.uniform(20, 200)
        largo, angulo = azar.uniform(0.015, 0.045), np.radians(azar.uniform(-50, 50))
        # En el plano (a lo largo del hueso, alrededor), en metros.
        largo_hueso = float(np.linalg.norm(cola - cabeza))
        u = (tt - t0) * largo_hueso
        v = np.radians((ff - f0 + 180) % 360 - 180) * np.maximum(rr, 0.02)
        a = u * np.cos(angulo) + v * np.sin(angulo)
        b = -u * np.sin(angulo) + v * np.cos(angulo) + 2.0 * (a / largo) ** 2 * 0.004
        ancho_raya = azar.uniform(0.0008, 0.0016)
        raya = np.exp(-(b / ancho_raya) ** 2) * np.clip(1 - (2 * a / largo) ** 2, 0, 1) * mios
        raya *= granos
        halo = np.exp(-(b / (ancho_raya * 4)) ** 2) * np.clip(1 - (2 * a / largo) ** 2, 0, 1) * mios
        px[..., :3] *= (1.0 - 0.1 * halo[..., None] * np.array((0.2, 0.6, 0.6), dtype=np.float32))
        px[..., :3] = px[..., :3] * (1 - 0.7 * raya[..., None]) + np.array((0.36, 0.13, 0.1), dtype=np.float32) * 0.7 * raya[..., None]
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


def _cuero_cabelludo(cuerpo, pelos, color, fuerza=0.85, suavizar=4, crecer=2):
    """Pinta del color del pelo la piel que tapan las mallas de pelo ("pelos"): entre
    las tarjetas de pelo se veía la piel clara del cráneo. Un vértice está
    tapado si el rayo por su normal pega en alguna a menos de 3 cm (el pelo
    base de Valentina es solo la cola: el casquete se borró); el
    tapado crece "crecer" anillos de vecinos (baja la línea del pelo sobre la
    frente, que quedaba muy atrás) y el borde se suaviza con los vecinos
    ("suavizar" pasadas)."""
    posiciones = _posiciones(cuerpo)
    bm = bmesh.new()
    bm.from_mesh(cuerpo.data)
    bm.verts.ensure_lookup_table()
    for v, p in zip(bm.verts, posiciones):
        v.co = cuerpo.matrix_world.inverted() @ p
    bm.normal_update()
    normales = [cuerpo.matrix_world.to_3x3() @ v.normal for v in bm.verts]
    vecinos = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]
    bm.free()
    arboles = [_superficie(o, 0) for o in pelos]
    cuello = (cuerpo.find_armature().matrix_world @ cuerpo.find_armature().data.bones["head"].head_local).z
    peso = np.zeros(len(posiciones), dtype=np.float32)
    for i, p in enumerate(posiciones):
        # Solo de las orejas para arriba: debajo, el pelo de la nuca y los
        # costados pintaba puntos oscuros en el cuello, bajo la mandíbula.
        if p.z > cuello + 0.05 and any(a.ray_cast(p + normales[i] * 0.001, normales[i].normalized(), 0.03)[0] is not None for a in arboles):
            peso[i] = 1.0
    for _ in range(crecer):
        peso = np.array([max([peso[i]] + [peso[j] for j in vs]) for i, vs in enumerate(vecinos)], dtype=np.float32)
    for _ in range(suavizar):
        peso = np.array([(peso[i] * 2 + sum(peso[j] for j in vs)) / (2 + len(vs)) if vs else peso[i] for i, vs in enumerate(vecinos)], dtype=np.float32)
    hay, mapa = _mapa_de_vertices(cuerpo, peso[:, None])
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    alto, ancho = hay.shape
    px = np.array(nodo.image.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    a = np.clip(mapa[..., 0] * fuerza, 0, 1)[..., None] * hay[..., None]
    px[..., :3] = px[..., :3] * (1 - a) + np.array(color, dtype=np.float32) * a
    nodo.image.pixels = np.clip(px, 0, 1).ravel()
    nodo.image.save()


def _zona_cara(cuerpo, ancho=0.045, alto=0.03, bajar=0.025):
    """Peso por vértice (0..1) de nariz y mejillas: una mancha elíptica delante
    de los ojos, centrada "bajar" metros debajo de ellos."""
    posiciones = np.array([tuple(p) for p in _posiciones(cuerpo)], dtype=np.float32)
    ojos = [cuerpo.vertex_groups[g].index for g in ("helper-l-eye", "helper-r-eye") if g in cuerpo.vertex_groups]
    en_ojos = [v.index for v in cuerpo.data.vertices if any(g.group in ojos and g.weight > 0.5 for g in v.groups)]
    ojo = posiciones[en_ojos].mean(axis=0)
    x, y, z = posiciones[:, 0], posiciones[:, 1], posiciones[:, 2]
    peso = np.exp(-((x / ancho) ** 2 + ((z - (ojo[2] - bajar)) / alto) ** 2))
    # Solo la cara (delante de los ojos), no la nuca ni las orejas.
    return (peso * np.clip((ojo[1] + 0.02 - y) / 0.02, 0, 1)).astype(np.float32)


def _poros(cuerpo, pecas=0.0, relieve_poros=0.22, pecas_cara=0.0, apagar_cara=0.0):
    """Piel menos lisa: un normal map de poros finos ("relieve_poros" es su
    fuerza) y un leve moteado (con pecas si "pecas" > 0) sobre la textura de
    color, como en la referencia. "pecas_cara" suma pecas solo en nariz y
    mejillas, y "apagar_cara" (0..1) le quita saturación a la piel de la cara
    (con 0, lo de siempre)."""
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
    if pecas_cara or apagar_cara:
        hay, zona = _mapa_de_vertices(cuerpo, _zona_cara(cuerpo)[:, None])
        zona = zona[..., 0] * hay
    if pecas or pecas_cara:
        puntos = suavizar((azar.random((alto, ancho)) < 0.0015).astype(np.float32), 2)
        cuanto = pecas + pecas_cara * zona if pecas_cara else pecas
        px[..., :3] *= (1.0 - np.clip(puntos * 4.0, 0, 1) * cuanto)[..., None]
    if apagar_cara:
        # Hacia el gris de la misma luminancia, en una zona más ancha que la de las pecas.
        _, ancha = _mapa_de_vertices(cuerpo, _zona_cara(cuerpo, 0.08, 0.07, 0.03)[:, None])
        a = np.clip(ancha[..., 0] * hay * apagar_cara, 0, 1)[..., None]
        gris = (px[..., :3] @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32))[..., None]
        px[..., :3] = px[..., :3] * (1 - a) + gris * a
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
    dx = (np.roll(relieve, -1, 1) - np.roll(relieve, 1, 1)) * relieve_poros
    dy = (np.roll(relieve, -1, 0) - np.roll(relieve, 1, 0)) * relieve_poros
    if cuerpo.name in _MUSCULOS:
        # El relieve de los músculos está en metros: su pendiente, con la
        # distancia real entre píxeles vecinos (cero en los bordes de las islas).
        musculos, P, hay = _MUSCULOS[cuerpo.name]
        for eje, d in ((1, dx), (0, dy)):
            sigue, antes = np.roll(musculos, -1, eje), np.roll(musculos, 1, eje)
            paso = np.linalg.norm(np.roll(P, -1, eje) - np.roll(P, 1, eje), axis=-1)
            valido = hay & np.roll(hay, -1, eje) & np.roll(hay, 1, eje) & (paso > 1e-5) & (paso < 0.02)
            d += np.where(valido, (sigue - antes) / np.maximum(paso, 1e-5), 0.0)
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


def _rugosidad_piel(cuerpo, base=0.55, zona_t=1.0):
    """Rugosidad por zonas, como la piel real: zona T (frente y nariz),
    pómulos y labios más brillantes; la barba y las cejas, mates; y un poco de
    ruido de poros. Va como textura de rugosidad (el exportador la pasa al
    canal verde de metallicRoughness, que Godot sí lee). "zona_t" escala cuánto
    más brillan la frente, la nariz y los pómulos."""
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
    rug -= zona_t * 0.08 * np.exp(-(X / 0.03) ** 2) * np.clip((Z - ceja + 0.005) / 0.01, 0, 1) * np.clip((ceja + 0.06 - Z) / 0.015, 0, 1) * adelante
    # Nariz: el puente y la punta.
    rug -= zona_t * 0.1 * np.exp(-(X / 0.012) ** 2) * np.clip((Z - ojo_z + 0.05) / 0.01, 0, 1) * np.clip((ojo_z + 0.012 - Z) / 0.01, 0, 1) * adelante
    # Pómulos.
    for s in (-1, 1):
        rug -= zona_t * 0.08 * np.exp(-(((X - s * (ojo_x + 0.006)) / 0.016) ** 2 + ((Z - ojo_z + 0.028) / 0.012) ** 2)) * adelante
    # Labios (apenas húmedos: más, parecían con brillo labial).
    labios = np.zeros((tam_y, tam_x), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    for cara in cuerpo.data.polygons:
        if all(en(vs[i], "lips") for i in cara.vertices):
            esquinas = [(uv[l].uv.x * tam_x, uv[l].uv.y * tam_y) for l in cara.loop_indices]
            for k in range(1, len(esquinas) - 1):
                _rellenar_triangulo(labios, esquinas[0], esquinas[k], esquinas[k + 1])
    rug -= 0.05 * labios
    if cuerpo.name in _BRILLO_LABIOS:
        rug -= _BRILLO_LABIOS[cuerpo.name]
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


def _igualar_piel(cuerpo, fuerza=1.0):
    """El atlas de piel de MakeHuman trae la cabeza más morena que el resto
    del cuerpo, que es rosado y claro: al broncear todo por igual, la cara
    quedaba como una máscara oscura sobre brazos rosados. Lleva el color del
    cuerpo al de la cara (la mediana de la piel de la cabeza sin barba sobre
    la del cuerpo), gradual en el cuello según el peso del hueso "head"."""
    material = cuerpo.data.materials[0]
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    imagen = nodo.image
    ancho, alto = imagen.size
    grupo = cuerpo.vertex_groups["head"].index
    pesos = [max((g.weight for g in v.groups if g.group == grupo), default=0.0) for v in cuerpo.data.vertices]
    cabeza = np.zeros((alto, ancho), dtype=np.float32)
    usada = np.zeros((alto, ancho), dtype=np.float32)
    uv = cuerpo.data.uv_layers.active.data
    for cara in cuerpo.data.polygons:
        puntos = [(uv[l].uv.x * ancho, uv[l].uv.y * alto) for l in cara.loop_indices]
        vals = [pesos[i] for i in cara.vertices]
        for k in range(1, len(puntos) - 1):
            _rellenar_triangulo(usada, puntos[0], puntos[k], puntos[k + 1])
            if max(vals) > 0:
                _rellenar_triangulo(cabeza, puntos[0], puntos[k], puntos[k + 1], (vals[0], vals[k], vals[k + 1]))
    px = np.array(imagen.pixels[:], dtype=np.float32).reshape(alto, ancho, 4)
    barba = _BARBAS.get(cuerpo.name, (np.zeros((alto, ancho), dtype=np.float32),))[0]
    de_cabeza = (usada > 0.5) & (cabeza > 0.95) & (barba < 0.05)
    de_cuerpo = (usada > 0.5) & (cabeza < 0.05)
    razon = np.clip(np.median(px[de_cabeza][:, :3], axis=0) / np.maximum(np.median(px[de_cuerpo][:, :3], axis=0), 1e-3), 0.6, 1.2)
    # Fuera de los polígonos (el margen de las islas), lo mismo que al lado.
    for _ in range(4):
        cabeza = np.maximum.reduce([cabeza, np.roll(cabeza, 1, 0), np.roll(cabeza, -1, 0), np.roll(cabeza, 1, 1), np.roll(cabeza, -1, 1)])
    px[..., :3] *= razon[None, None, :] ** (fuerza * (1.0 - np.clip(cabeza, 0, 1)))[..., None]
    imagen.pixels = np.clip(px, 0, 1).ravel()
    imagen.save()
    return razon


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


PBR = RAIZ + "assets/texturas/Isla_del_Gorila_PBR_4K/"


# --- Textura de color de la ropa (trama, pliegues, desgaste y suciedad) --------
## Cómo se gasta y se ensucia cada prenda (_tela). "escala": la de DETALLE en
## modelo_humano.gd (veces que se repite la baldosa de DETALLE), para que la
## trama del color calce con la del relieve. "arrugas": (metros que cubre la
## baldosa de arrugas_tela.png, fuerza). Los demás valen de 0 a 1.
TELA = {
    # (Con arrugas de 0,5 m y "gastado" 0,3 la tela se veía en manchones grandes, de camuflaje.)
    # "oclusion": cuánto oscurece la sombra horneada (0.65 si no se dice). En la
    # musculosa, con 0.65 quedaba una sombra oscura bajo el busto.
    # (Con escala 1.0 y trama 0.6 parecía tela de toalla al
    # lado del jersey liso de la referencia.)
    "tank": {"escala": 2.5, "trama": 0.35, "arrugas": (0.28, 0.6), "gastado": 0.12, "sudor": 0.2, "polvo": 0.25, "oclusion": 0.35},
    "shirt": {"escala": 2.0, "trama": 0.6, "arrugas": (0.35, 0.8), "gastado": 0.1, "sudor": 0.4, "polvo": 0.3},
    "pants": {"escala": 4.0, "trama": 0.6, "arrugas": (0.4, 0.65), "gastado": 0.12, "rodillas": 1.0, "polvo": 0.55},
    "boots": {"escala": 1.0, "trama": 0.7, "arrugas": (0.22, 0.5), "gastado": 0.25, "polvo": 0.6, "roce": 0.7},
    "gloves": {"escala": 1.0, "trama": 0.7, "arrugas": (0.12, 0.4), "gastado": 0.2, "roce": 0.4},
}
## Para hornear posiciones y UVs como colores sin valores negativos.
CORRIDO = 100.0


def _px(ruta, tamano=None):
    """Una imagen del disco como arreglo (alto, ancho, 4), achicada a "tamano"."""
    imagen = bpy.data.images.load(ruta, check_existing=False)
    if tamano and tuple(imagen.size) != (tamano, tamano):
        imagen.scale(tamano, tamano)
    ancho, alto = imagen.size
    px = np.empty(ancho * alto * 4, dtype=np.float32)
    imagen.pixels.foreach_get(px)
    bpy.data.images.remove(imagen)
    return px.reshape(alto, ancho, 4)


def _mascara_pack(nombre):
    """Una máscara del pack de la isla en 1024, llevada a 0-1 entre sus
    percentiles 10 y 95 (cada una usa un rango distinto)."""
    m = _px(PBR + nombre, 1024)[..., :1]
    bajo, alto = np.percentile(m, (10, 95))
    return np.clip((m - bajo) / max(alto - bajo, 1e-3), 0.0, 1.0)


def _muestrear(imagen, uv):
    """Lee "imagen" (alto, ancho, c) en las coordenadas uv (..., 2), repetida
    como baldosa, con interpolación bilineal."""
    alto, ancho = imagen.shape[:2]
    x = (uv[..., 0] % 1.0) * ancho - 0.5
    y = (uv[..., 1] % 1.0) * alto - 0.5
    x0, y0 = np.floor(x).astype(np.int32), np.floor(y).astype(np.int32)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    x0, y0 = x0 % ancho, y0 % alto
    x1, y1 = (x0 + 1) % ancho, (y0 + 1) % alto
    arriba = imagen[y0, x0] * (1 - fx) + imagen[y0, x1] * fx
    abajo = imagen[y1, x0] * (1 - fx) + imagen[y1, x1] * fx
    return arriba * (1 - fy) + abajo * fy


def _achicar(imagen, veces):
    """Promedia de a 2x2, "veces" veces: un nivel de mipmap, para leer una trama
    más fina que el píxel de destino sin moiré."""
    for _ in range(veces):
        alto, ancho = imagen.shape[:2]
        if min(alto, ancho) < 8:
            break
        imagen = imagen[: alto // 2 * 2, : ancho // 2 * 2].reshape(alto // 2, 2, ancho // 2, 2, -1).mean(axis=(1, 3))
    return imagen


def _difuminar(imagen, pasos=1):
    for _ in range(pasos):
        imagen = (imagen * 2 + np.roll(imagen, 1, 0) + np.roll(imagen, -1, 0) + np.roll(imagen, 1, 1) + np.roll(imagen, -1, 1)) / 6
    return imagen


def _emision(que):
    """Para _hornear: emite la posición o la normal de la geometría ("Position",
    "Normal") o una capa de UV (por nombre), corridas en CORRIDO."""
    def entrada(arbol, color):
        if que in ("Position", "Normal"):
            fuente = arbol.nodes.new("ShaderNodeNewGeometry")
            dato = fuente.outputs[que]
        else:
            fuente = arbol.nodes.new("ShaderNodeUVMap")
            fuente.uv_map = que
            dato = fuente.outputs["UV"]
        suma = arbol.nodes.new("ShaderNodeVectorMath")
        suma.operation = "ADD"
        suma.inputs[1].default_value = (CORRIDO,) * 3
        arbol.links.new(dato, suma.inputs[0])
        arbol.links.new(suma.outputs[0], color)
        return [fuente, suma]
    return entrada


def _hornear(objeto, ancho, alto, tipo, entrada=None, distancia=0.1, muestras=1, margen=8):
    """Hornea con Cycles, sobre la primera UV del objeto, la oclusión ("AO") o
    lo que emita "entrada" ("EMIT"). Devuelve (alto, ancho, 4); el alfa queda
    en 0 donde no hay prenda (ni margen)."""
    escena = bpy.context.scene
    imagen = bpy.data.images.new("_horno", ancho, alto, alpha=True, float_buffer=True)
    imagen.colorspace_settings.name = "Non-Color"
    imagen.pixels.foreach_set(np.zeros(ancho * alto * 4, dtype=np.float32))
    arbol = objeto.data.materials[0].node_tree
    destino = arbol.nodes.new("ShaderNodeTexImage")
    destino.image = imagen
    arbol.nodes.active = destino
    salida = next(n for n in arbol.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output)
    previo = salida.inputs["Surface"].links[0].from_socket if salida.inputs["Surface"].is_linked else None
    nuevos = [destino]
    if tipo == "EMIT":
        emision = arbol.nodes.new("ShaderNodeEmission")
        nuevos += [emision] + entrada(arbol, emision.inputs["Color"])
        arbol.links.new(emision.outputs[0], salida.inputs["Surface"])
    escena.cycles.samples = muestras
    escena.world.light_settings.distance = distancia
    bpy.ops.object.select_all(action="DESELECT")
    objeto.select_set(True)
    bpy.context.view_layer.objects.active = objeto
    bpy.ops.object.bake(type=tipo, margin=margen, use_clear=False)
    px = np.empty(ancho * alto * 4, dtype=np.float32)
    imagen.pixels.foreach_get(px)
    if previo is not None:
        arbol.links.new(previo, salida.inputs["Surface"])
    for n in nuevos:
        arbol.nodes.remove(n)
    bpy.data.images.remove(imagen)
    return px.reshape(alto, ancho, 4)


def _uv_solapada(objeto, n=256):
    """Fracción de lo cubierto por la primera UV que comparten dos o más caras."""
    capa = objeto.data.uv_layers[0].data
    veces = np.zeros((n, n), dtype=np.int32)
    for cara in objeto.data.polygons:
        puntos = [(capa[l].uv.x * n, capa[l].uv.y * n) for l in cara.loop_indices]
        una = np.zeros((n, n), dtype=np.float32)
        for k in range(1, len(puntos) - 1):
            _rellenar_triangulo(una, puntos[0], puntos[k], puntos[k + 1])
        veces += una > 0.5
    return (veces > 1).sum() / max((veces > 0).sum(), 1)


def _separar_lados(objeto):
    """La UV de MakeHuman pone las dos piernas (o los dos pies, o las dos manos)
    en los mismos píxeles: el lado derecho del personaje (-X) pasa a la mitad
    derecha de una textura el doble de ancha, el izquierdo a la otra."""
    capa = objeto.data.uv_layers[0].data
    mundo = objeto.matrix_world
    for cara in objeto.data.polygons:
        corrido = 0.5 if (mundo @ cara.center).x < 0 else 0.0
        for l in cara.loop_indices:
            capa[l].uv = (capa[l].uv.x * 0.5 + corrido, capa[l].uv.y)


def _metros_por_texel(objeto, ancho, alto):
    """Lado medio de un píxel de la textura sobre la prenda, en metros."""
    capa = objeto.data.uv_layers[0].data
    mundo = objeto.matrix_world
    area, area_uv = 0.0, 0.0
    for cara in objeto.data.polygons:
        area += cara.area * abs(mundo.determinant()) ** (2 / 3)
        uv = [capa[l].uv for l in cara.loop_indices]
        area_uv += abs(sum(uv[i].x * uv[i - 1].y - uv[i - 1].x * uv[i].y for i in range(len(uv)))) / 2
    return float(np.sqrt(area / max(area_uv * ancho * alto, 1e-12)))


def _tela(cuerpo):
    """La textura de color de cada prenda deja de ser el tono liso del atlas de
    MakeHuman teñido: suma la trama de la tela del pack (por la UV de detalle, a
    escala real), la sombra de los pliegues y de lo que la tapa (oclusión
    horneada con Cycles), costuras más oscuras, tela gastada en manchas grandes,
    y suciedad donde se ensucia: rodillas, botamangas y punteras, polvo abajo y
    sudor en el torso. Cada personaje escribe la suya (<quien>_<prenda>_tela.png):
    el atlas teñido lo comparten los dos. Va al final de crear(): la oclusión
    cuenta el cinturón, los bolsillos, la mochila y el pelo."""
    esqueleto = cuerpo.find_armature()

    def hueso(nombre):
        return np.array(esqueleto.matrix_world @ esqueleto.data.bones[nombre].head_local, dtype=np.float32)

    escena = bpy.context.scene
    motor = escena.render.engine
    if escena.world is None:
        escena.world = bpy.data.worlds.new("World")
    distancia = escena.world.light_settings.distance
    escena.render.engine = "CYCLES"
    # La GPU (Metal) hornea en segundos; sin ella, Cycles usa la CPU.
    preferencias = bpy.context.preferences.addons["cycles"].preferences
    try:
        preferencias.compute_device_type = "METAL"
        preferencias.get_devices()
        for d in preferencias.devices:
            d.use = True
        escena.cycles.device = "GPU"
    except TypeError:
        pass
    mascaras = {"manchas": _mascara_pack("manchas_suciedad_mask.png"), "polvo": _mascara_pack("polvo_mask.png")}
    # Relieve de arrugas de tela pedido a ChatGPT (gris, se repite sin cortes):
    # centrado en 0 y en desvíos (valles negativos).
    arrugas = _px(TENIDAS + "arrugas_tela.png")[..., :1]
    mascaras["arrugas"] = (arrugas - arrugas.mean()) / max(float(arrugas.std()), 1e-3)
    medianas = {}
    try:
        for objeto in [o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and o.type == "MESH"]:
            clave = next((k for k in TELA if k in objeto.name), None)
            if clave is not None and "detalle" in objeto.data.uv_layers:
                medianas[clave] = _tela_prenda(objeto, clave, hueso, mascaras)
        _ensuciar_piezas(cuerpo, medianas, mascaras)
    finally:
        escena.render.engine = motor
        escena.world.light_settings.distance = distancia


def _tela_prenda(objeto, clave, hueso, mascaras):
    ajustes = TELA[clave]
    nodo = next(n for n in objeto.data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE" and n.name.lower().startswith("diffuse"))
    w0, h0 = nodo.image.size
    base = np.empty(w0 * h0 * 4, dtype=np.float32)
    nodo.image.pixels.foreach_get(base)
    base = base.reshape(h0, w0, 4)
    lados = _uv_solapada(objeto) > 0.5
    if lados:
        _separar_lados(objeto)
        base = np.concatenate([base, base], axis=1)
    # Al menos 2048 de alto (la camisa venía en 1024).
    alto = max(h0, 2048)
    ancho = alto * (2 if lados else 1)
    if base.shape[:2] != (alto, ancho):
        v, u = np.mgrid[0:alto, 0:ancho].astype(np.float32)
        base = _muestrear(base, np.dstack([(u + 0.5) / ancho, (v + 0.5) / alto]))
    hecho = _hornear(objeto, ancho, alto, "EMIT", _emision("Position"))
    cubre = _hornear(objeto, ancho, alto, "EMIT", _emision("Position"), margen=0)[..., 3] > 0.5
    pos = hecho[..., :3] - CORRIDO
    hecho = hecho[..., 3] > 0.5
    nor = _hornear(objeto, ancho, alto, "EMIT", _emision("Normal"))[..., :3] - CORRIDO
    uv2 = _hornear(objeto, ancho, alto, "EMIT", _emision("detalle"))[..., :2] - CORRIDO
    cerca = _difuminar(_hornear(objeto, ancho, alto, "AO", distancia=0.04, muestras=64)[..., 0], 2)
    lejos = _difuminar(_hornear(objeto, ancho, alto, "AO", distancia=0.25, muestras=64)[..., 0], 2)
    textura, baldosa = DETALLE[clave]
    rgb = base[..., :3].copy()

    def mezclar(color, cuanto):
        nonlocal rgb
        cuanto = np.clip(cuanto, 0.0, 1.0)[..., None]
        rgb = rgb * (1 - cuanto) + np.asarray(color, dtype=np.float32) * cuanto

    # Trama: la tela del pack a la escala del relieve que pone Godot, achicada
    # al tamaño del píxel de la prenda (más fina, solo queda su variación).
    tela = _px(TENIDAS + textura + "_diff.png")[..., :3]
    fina = baldosa / ajustes["escala"] / tela.shape[1]
    tela = _achicar(tela, int(max(0, round(np.log2(_metros_por_texel(objeto, ancho, alto) / fina)))))
    rgb *= 1 + ajustes["trama"] * (_muestrear(tela, uv2 * ajustes["escala"]) / tela.reshape(-1, 3).mean(axis=0) - 1)
    # Manchas de suciedad y de polvo del pack a escala real (no por la UV).
    manchas = _muestrear(mascaras["manchas"], uv2 * baldosa / 0.45)[..., 0]
    polvo = _muestrear(mascaras["polvo"], uv2 * baldosa / 0.7)[..., 0]
    # Tela gastada: manchones grandes más claros y apagados (sin amarillear).
    gris = rgb.mean(axis=-1, keepdims=True)
    gastada = (rgb * 0.5 + gris * 0.5) * 1.3
    cuanto = (ajustes["gastado"] * polvo)[..., None]
    rgb = rgb * (1 - cuanto) + gastada * cuanto
    # Sombra de los pliegues (oclusión cercana) y de lo que tapa la prenda.
    oclusion = np.clip(cerca, 0, 1) * np.sqrt(np.clip(lejos, 0, 1))
    rgb *= (1 - ajustes.get("oclusion", 0.65) * (1 - oclusion))[..., None]
    # Arrugas de uso: la malla de MakeHuman es lisa (y la oclusión casi no
    # encuentra pliegues). Los valles quedan oscuros y juntan la suciedad.
    # (Con 0,22 por desvío el cargo parecía de camuflaje.)
    metros, fuerza = ajustes["arrugas"]
    arrugas = _muestrear(mascaras["arrugas"], uv2 * baldosa / metros)[..., 0]
    rgb *= np.clip(1 + 0.11 * fuerza * arrugas, 0.7, 1.25)[..., None]
    manchas = np.clip(manchas + 0.25 * np.clip(-arrugas, 0, 2), 0, 1)
    # Costuras: el borde de cada isla de la UV, con la suciedad metida.
    adentro = cubre.copy()
    costura = np.zeros(cubre.shape, dtype=np.float32)
    paso = max(1, alto // 1024)
    for k in range(4):
        for _ in range(paso):
            adentro = adentro & np.roll(adentro, 1, 0) & np.roll(adentro, -1, 0) & np.roll(adentro, 1, 1) & np.roll(adentro, -1, 1)
        costura += (cubre & ~adentro) * 0.25
    rgb *= (1 - 0.35 * np.clip(costura, 0, 1) * (0.5 + 0.5 * manchas))[..., None]
    z = pos[..., 2]
    frente = np.clip(-nor[..., 1], 0, 1)  # MakeHuman mira hacia -Y
    rodilla = hueso("calf_l")[2]
    oscuro = np.array((0.085, 0.07, 0.05), dtype=np.float32)
    # (Con (0.46, 0.41, 0.33) el cargo se veía amarillento.)
    polvo_claro = np.array((0.4, 0.38, 0.33), dtype=np.float32)
    if "rodillas" in ajustes:
        d = np.minimum(*[np.linalg.norm(pos - hueso(h), axis=-1) for h in ("calf_l", "calf_r")])
        mezclar(oscuro, ajustes["rodillas"] * np.clip(1 - d / 0.18, 0, 1) ** 0.7 * (0.3 + 0.7 * frente) * (0.3 + 0.7 * manchas))
        # Espinillas embarradas, adelante, entre la rodilla y la caña de la bota.
        espinilla = frente * np.clip((rodilla - z) / 0.12, 0, 1) * np.clip((z - 0.2) / 0.1, 0, 1)
        mezclar(oscuro, 0.6 * ajustes["rodillas"] * espinilla * manchas)
    if "polvo" in ajustes:
        if clave in ("pants", "boots"):
            # Más cerca del suelo, más polvo (botamangas y botas).
            abajo = np.clip((rodilla + 0.05 - z) / 0.5, 0, 1)
        else:
            abajo = 0.4 + 0.6 * frente
        mezclar(polvo_claro, ajustes["polvo"] * abajo * (0.25 + 0.75 * manchas) * (0.5 + 0.5 * polvo))
    if "sudor" in ajustes:
        pecho = hueso("spine_03")
        puntos = [(pecho + np.array((0, -0.1, -0.02), dtype=np.float32), 0.11), (pecho + np.array((0, 0.1, 0.0), dtype=np.float32), 0.14)]
        puntos += [(hueso("upperarm_" + l) - np.array((0, 0, 0.09), dtype=np.float32), 0.08) for l in ("l", "r")]
        puntos.append((hueso("neck_01"), 0.09))  # el cuello, con la mugre del roce
        sudor = np.max([np.exp(-(np.linalg.norm(pos - p, axis=-1) / r) ** 2) for p, r in puntos], axis=0)
        # Mojado: más oscuro y algo más saturado.
        rgb *= (1 - ajustes["sudor"] * sudor * (0.5 + 0.5 * manchas))[..., None]
    if "roce" in ajustes:
        # Cuero gastado donde roza: lo expuesto (oclusión cercana alta) y las
        # punteras, más claro y apagado.
        expuesto = np.clip((cerca - 0.85) / 0.15, 0, 1)
        if clave == "boots":
            d = np.minimum(*[np.linalg.norm(pos - hueso(h), axis=-1) for h in ("ball_l", "ball_r")])
            expuesto = np.maximum(expuesto * 0.5, np.clip(1 - d / 0.07, 0, 1) * frente)
        gris = rgb.mean(axis=-1, keepdims=True)
        claro = (rgb * 0.5 + gris * 0.5) * 1.8
        cuanto = (ajustes["roce"] * expuesto * (0.3 + 0.7 * manchas))[..., None]
        rgb = rgb * (1 - cuanto) + claro * cuanto
    px = base.copy()
    px[..., :3] = np.where(hecho[..., None], np.clip(rgb, 0, 1), base[..., :3])
    nombre = objeto.name.replace(".", "_", 1).lower() + "_tela.png"
    if nombre in bpy.data.images:
        bpy.data.images.remove(bpy.data.images[nombre])
    imagen = bpy.data.images.new(nombre, ancho, alto, alpha=True)
    imagen.pixels.foreach_set(px.astype(np.float32).ravel())
    imagen.filepath_raw = TENIDAS + nombre
    imagen.file_format = "PNG"
    imagen.save()
    nodo.image = imagen
    # Color medio de lo que se ve (sin lo tapado: el pantalón metido en la bota).
    visible = hecho & cubre & (oclusion > 0.5)
    return np.median(np.clip(rgb, 0, 1)[visible][::53], axis=0)


def _ensuciar_piezas(cuerpo, medianas, mascaras):
    """Las piezas hechas con la tela del pack que copian el color de una
    prenda (bolsillos, dobladillos: _tela_del_color) pasan al color final de
    la prenda, con su sombra y su mugre (con el del atlas teñido quedaban más
    claras), y llevan manchas y arrugas en su baldosa (0,25 m, _pieza)."""
    hechos = set()
    for objeto in [o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and o.type == "MESH" and o.data.materials]:
        material = objeto.data.materials[0]
        for tela, clave in (("cargo_sarga", "pants"), ("camisa_oliva", "shirt")):
            if material is None or material.name != tela + "_" + cuerpo.name.lower() or clave not in medianas or material.name in hechos:
                continue
            hechos.add(material.name)
            nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and n.image.name.startswith(material.name + "_diff"))
            origen = _px(TENIDAS + tela + "_diff.png")
            alto, ancho = origen.shape[:2]
            luz = origen[..., :3] @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
            rgb = medianas[clave] * np.clip(luz / np.median(luz), 0.5, 1.6)[..., None]
            # Máscaras a la misma baldosa que la textura: se repiten sin cortes.
            v, u = np.mgrid[0:alto, 0:ancho].astype(np.float32)
            uv = np.dstack([(u + 0.5) / ancho, (v + 0.5) / alto])
            metros, fuerza = TELA[clave]["arrugas"]
            rgb *= np.clip(1 + 0.11 * fuerza * _muestrear(mascaras["arrugas"], uv)[..., 0], 0.7, 1.25)[..., None]
            cuanto = (0.4 * _muestrear(mascaras["manchas"], uv)[..., 0])[..., None]
            rgb = rgb * (1 - cuanto) + np.array((0.085, 0.07, 0.05), dtype=np.float32) * cuanto
            origen[..., :3] = np.clip(rgb, 0, 1)
            origen[..., 3] = 1.0
            nodo.image.scale(ancho, alto)
            nodo.image.pixels.foreach_set(origen.astype(np.float32).ravel())
            nodo.image.save()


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


def _tubo(bm, puntos, radio, n=8, referencia=None):
    """Caño fino que sigue una línea de puntos (el guardamonte). Con
    "referencia", el costado del caño sale de cruzarla con el avance (para
    caminos que también corren a lo largo de X, como el ribete de la tapa)."""
    anillos = []
    for i, p in enumerate(puntos):
        adelante = (puntos[min(i + 1, len(puntos) - 1)] - puntos[max(i - 1, 0)]).normalized()
        lado = adelante.cross(referencia).normalized() if referencia else Vector((1, 0, 0))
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


def _accesorios(cuerpo, cuales, caida_collar=0.05, cuero_negro=False, estilo_collar=None):
    """cuero_negro: cinturón, correas del muslo, funda y cartucheras negras
    (como las de Valentina en la referencia) en vez de marrones."""
    estilo = estilo_collar or {}
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    pp = [pantalon.matrix_world @ v.co for v in pantalon.data.vertices]
    arriba = max(p.z for p in pp)
    # El tono multiplica la textura (lineal): lleva su color medio a casi negro,
    # sRGB (0.07, 0.065, 0.055) el cuero y (0.09, 0.08, 0.065) las cartucheras.
    cuero = _material_pbr("cuero_cinturon", tono=(0.088, 0.196, 0.374), como="cuero_cinturon_negro") if cuero_negro else _material_pbr("cuero_cinturon")
    cartucheras = _material_pbr("cuero_botas", tono=(0.195, 0.36, 0.6), como="cuero_cartucheras_negro") if cuero_negro else _material_pbr("cuero_botas")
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
        # (Con el percentil 85, y aun con el 95, quedaba 1-3 cm por debajo del
        # borde y la cintura ondulada del cargo asomaba por encima del cinturón.)
        crudos = [max(zs) if zs else arriba - 0.03 for zs in por_angulo]
        # La envolvente de arriba (máximo de los vecinos) y después suavizada:
        # promediando, la bragueta (más baja) bajaba todo el frente.
        bordes = _suavizar([max(crudos[(k + j) % n] for j in range(-2, 3)) for k in range(n)], 2)

        def borde(t):
            return bordes[int(t / (2 * np.pi) * n) % n] - 0.008

        ancho = PERSONAJES[cuerpo.name.lower()].get("ancho_cinturon", 0.045)

        def debajo(t):
            return borde(t) - ancho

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
        marco = PERSONAJES[cuerpo.name.lower()].get("hebilla_marco")
        if marco:
            # Hebilla de marco rectangular (ancho x alto, en metros) con su
            # pasador: maciza, se veía como una placa cuadrada.
            ancho_h, alto_h = marco
            barra = 0.007
            for dx, dz, w, h in ((0, (alto_h - barra) / 2, ancho_h, barra), (0, -(alto_h - barra) / 2, ancho_h, barra),
                                 ((ancho_h - barra) / 2, 0, barra, alto_h), (-(ancho_h - barra) / 2, 0, barra, alto_h),
                                 (0, 0, barra * 0.7, alto_h - barra)):
                lado = Vector((np.cos(t + np.pi / 2), np.sin(t + np.pi / 2), 0.0))
                _caja(bm, sitio + lado * dx + Vector((0, 0, dz)), w, h, 0.006, angulo=t + np.pi / 2, bisel=0.0015)
        else:
            _caja(bm, sitio, 0.05, 0.042, 0.008, angulo=t + np.pi / 2, bisel=0.003)
        _copiar_pesos(_pieza(cuerpo, "hebilla", bm, "pelvis", metal, 0.1), pantalon)
        bm = bmesh.new()
        con_tapa = PERSONAJES[cuerpo.name.lower()].get("tapas_bolsillos", False)
        for grados in PERSONAJES[cuerpo.name.lower()].get("cartucheras", (215, 325, 160, 20)):
            sitio, t = en_la_cintura(grados, 0.024)
            _caja(bm, sitio - Vector((0, 0, 0.03)), 0.08, 0.095, 0.04, angulo=t + np.pi / 2)
            if con_tapa:
                # Tapa: una lámina algo más ancha arriba y adelante de la bolsa.
                hacia = Vector((np.cos(t), np.sin(t), 0.0))
                _caja(bm, sitio + hacia * 0.021 + Vector((0, 0, 0.0)), 0.086, 0.04, 0.008, angulo=t + np.pi / 2, bisel=0.003)
        # Cartucheras de cuero oscuro, como en la referencia.
        _copiar_pesos(_pieza(cuerpo, "bolsillos", bm, "pelvis", cartucheras, 0.3), pantalon)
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
            # A 4 mm: con 2 mm, sobre el cargo holgado la tela asomaba por el
            # borde de abajo de la correa (la pierna se ensancha hacia abajo).
            _banda(bm, centro, radios, z - 0.019, z + 0.019, 0.004, 0.004)
        _copiar_pesos(_pieza(cuerpo, "correas_muslo", bm, "thigh_r", cuero, 0.2), pantalon)
        funda = PERSONAJES[cuerpo.name.lower()].get("funda", {})
        z = entrepierna - 0.11 + funda.get("subir", 0.0)
        tramo = [p for p in pierna if abs(p.z - z) < 0.03]
        centro = sum(tramo, start=Vector()) / len(tramo)
        radios = _contorno_rayos(tela, centro, z, 32, _contorno(tramo, centro, z - 0.02, z + 0.02, 32))
        # Adelante y afuera del muslo (a 240°, girada 60° hacia adelante), como
        # en la referencia: de frente se ve la cara ancha de la funda, no el canto.
        giro = np.radians(60)
        hacia = Vector((-np.cos(giro), -np.sin(giro), 0.0))
        afuera = centro + hacia * (radios[21] + funda.get("separacion", 0.024))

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
        # Como en la referencia: correa negra de 2,3 cm y caja negra de 4,2 cm
        # (con 3,4 cm y la correa marrón casi no se veía).
        bm = bmesh.new()
        _anillo(bm, sitio, radio + 0.002, radio + 0.002, 0.023, 0.004, eje=eje, segmentos=20)
        _pieza(cuerpo, "reloj_malla", bm, "lowerarm_l", _material_pbr("cuero_reloj", tono=(0.12, 0.12, 0.12), como="cuero_reloj_negro"), 0.1)
        # Esfera del reloj: arriba de la muñeca (en pose A, hacia afuera y arriba).
        arriba_muneca = (Vector((0, 0, 1)) - eje * eje.z).normalized()
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=20, radius1=0.021, radius2=0.021, depth=0.01,
                              matrix=Matrix.Translation(sitio + arriba_muneca * (radio + 0.009)) @ arriba_muneca.to_track_quat("Z", "Y").to_matrix().to_4x4())
        _pieza(cuerpo, "reloj", bm, "lowerarm_l", metal, 0.05)
    # (Las correas de la mochila se arman en crear(), después de los bolsillos
    # y los pliegues de la camisa.)
    if "collar" in cuales:
        cuello = esqueleto.data.bones["neck_01"]
        base = esqueleto.matrix_world @ cuello.head_local
        centro, _, _ = _corte(piel, base.z + 0.02, banda=0.01)
        # Cadena fina apoyada en la piel: en la nuca a la altura de la base del
        # cuello y adelante "caida_collar" más abajo, sobre el pecho. Cada punto sale de un
        # rayo desde el eje del cuello (con un anillo elíptico fijo, al cambiar
        # el ancho de hombros los costados se metían en el trapecio). La piel
        # va entera, sin las máscaras de la ropa, que la agujerean.
        grupo = cuerpo.vertex_groups["body"].index
        en_cuerpo = [any(g.group == grupo and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices]
        arbol = BVHTree.FromPolygons(piel, [tuple(p.vertices) for p in cuerpo.data.polygons if all(en_cuerpo[i] for i in p.vertices)])
        puntos = []
        for t in np.linspace(0, 2 * np.pi, 48, endpoint=False):
            adelante = (1 - np.sin(t)) / 2  # 1 adelante (-y), 0 en la nuca
            z = base.z - 0.005 - caida_collar * adelante ** estilo.get("forma", 2)
            golpe, normal, _, _ = arbol.ray_cast(Vector((centro.x, centro.y, z)), Vector((np.cos(t), np.sin(t), 0)), 0.3)
            puntos.append(golpe + normal * 0.003)
        puntos = [(puntos[k - 1] + puntos[k] * 2 + puntos[(k + 1) % len(puntos)]) / 4 for k in range(len(puntos))]
        bm = bmesh.new()
        anillos = []
        for k, p in enumerate(puntos):
            tangente = (puntos[(k + 1) % len(puntos)] - puntos[k - 1]).normalized()
            afuera = (p - Vector((centro.x, centro.y, p.z))).normalized()
            arriba = tangente.cross(afuera).normalized()
            anillos.append([bm.verts.new(p + (afuera * np.cos(a) + arriba * np.sin(a)) * estilo.get("grosor", 0.0018)) for a in np.linspace(0, 2 * np.pi, 6, endpoint=False)])
        for a, b in zip(anillos, anillos[1:] + anillos[:1]):
            for k in range(6):
                bm.faces.new((a[k], a[(k + 1) % 6], b[(k + 1) % 6], b[k]))
        frente = puntos[36]  # t = 3π/2: adelante y al centro
        # Con "cordon" (color) el collar es un cordón de ese color y la medalla
        # va aparte, de metal (como en la referencia de Valentina).
        medalla = bmesh.new() if "cordon" in estilo else bm
        radio = estilo.get("medalla", 0.009)
        bmesh.ops.create_cone(medalla, cap_ends=True, segments=16, radius1=radio, radius2=radio, depth=0.003,
                              matrix=Matrix.Translation(frente + Vector((0, -0.006, -radio - 0.002))) @ Matrix.Rotation(np.pi / 2 - 0.35, 4, "X"))
        if "cordon" in estilo:
            _pieza(cuerpo, "collar", bm, "spine_03", _material_liso("cordon_collar", estilo["cordon"], 0.8), 0.05)
            _pieza(cuerpo, "collar_medalla", medalla, "spine_03", metal, 0.05)
        else:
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


def _escote_redondo(cuerpo, profundidad=0.19, curva=5.0, curva4=600.0, banda=0.12):
    """Musculosa con el escote redondo y bajo de la referencia: el borde de
    adelante baja hasta "profundidad" debajo del cuello y sube hacia los
    breteles como z = fondo + curva * x² + curva4 * x⁴ (en U; con x² solo
    quedaba en V). En vez de cortar la tela (se perdía
    el ribete del borde), sus vértices se deslizan hacia abajo sobre la misma
    superficie, comprimiendo la franja de "banda" metros debajo del escote, y
    la piel que queda a la vista se destapa."""
    musculosa = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "tank" in o.name)
    esqueleto = cuerpo.find_armature()
    fondo = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z - profundidad
    mundo = musculosa.matrix_world
    bm = bmesh.new()
    bm.from_mesh(musculosa.data)
    bm.transform(mundo)
    arbol = BVHTree.FromBMesh(bm)
    borde = sorted((v.co.x, v.co.z) for v in bm.verts if v.is_boundary and v.co.y < -0.02 and abs(v.co.x) < 0.115 and v.co.z > fondo)
    bx, bz = np.array([b[0] for b in borde]), np.array([b[1] for b in borde])

    def alturas(x):
        """(borde de ahora, borde nuevo) a la altura x."""
        actual = float(np.interp(x, bx, bz))
        return actual, min(actual, fondo + curva * x * x + curva4 * x ** 4)

    piel = _arbol_de_la_piel(cuerpo)
    movidos = []
    for v in bm.verts:
        p = v.co
        if p.y > 0:
            continue
        actual, nuevo = alturas(p.x)
        abajo = nuevo - banda
        if actual - nuevo < 1e-4 or p.z <= abajo:
            continue
        # El borde, justo sobre la curva: el de MakeHuman tiene muescas que,
        # bajadas al medio del pecho, se veían como dientes.
        z = nuevo if v.is_boundary else abajo + (p.z - abajo) * (nuevo - abajo) / (actual - abajo)
        golpe, _, _, _ = arbol.ray_cast(Vector((p.x, -0.5, z)), Vector((0, 1, 0)))
        y = golpe.y if golpe else p.y
        # Siempre delante de la piel: junto a los breteles el rayo pasaba por la
        # abertura y pegaba en la espalda de la prenda; la tela quedaba detrás de
        # la piel, plegada, y se veía en dientes oscuros a los lados del escote.
        sobre_piel, _, _, _ = piel.ray_cast(Vector((p.x, -0.5, z)), Vector((0, 1, 0)))
        if sobre_piel:
            y = min(y, sobre_piel.y - 0.004)
        movidos.append((v.index, Vector((p.x, y, z))))
    bm.free()
    inversa = mundo.inverted()
    for i, p in movidos:
        musculosa.data.vertices[i].co = inversa @ p
    musculosa.data.update()
    # Los vértices que bajaron se doblan como la piel de donde quedaron (con
    # los pesos del cuello, el escote se iba para arriba al mover los brazos).
    _pesos_del_cuerpo(musculosa, [i for i, _ in movidos], cuerpo)
    # La piel del escote, a la vista: se saca de la máscara de MakeHuman, un
    # poco más ancha (junto a los breteles quedaban huecos con la forma del
    # borde viejo) y en el medio hasta 3 cm por debajo del borde (ahí la tela
    # pasa lejos de la piel, de pecho a pecho, y justo en el borde quedaba una
    # ranura oscura). A los costados, apenas debajo del borde: más abajo la
    # piel atravesaba la tela al trotar.
    destapar = []
    for i, p in enumerate(_posiciones(cuerpo)):
        if p.y < 0 and abs(p.x) < 0.15:
            actual, nuevo = alturas(p.x)
            debajo = 0.03 if abs(p.x) < 0.025 else 0.005
            if nuevo - debajo < p.z < actual + 0.05:
                destapar.append(i)
    tapada = cuerpo.vertex_groups.get("Delete." + musculosa.name.split(".", 1)[1])
    if tapada:
        tapada.remove(destapar)
    return len(movidos)


def _pesos_del_cuerpo(prenda, indices, cuerpo):
    """Los vértices "indices" de la prenda toman los pesos de la piel que tienen
    debajo (para los que se movieron lejos de donde los dejó MakeHuman)."""
    antes = {g.name for g in prenda.vertex_groups}
    huesos = {h.name for h in cuerpo.find_armature().data.bones}
    grupo = prenda.vertex_groups.new(name="pesos_movidos")
    grupo.add(list(indices), 1.0, "REPLACE")
    transferir = prenda.modifiers.new("Pesos", "DATA_TRANSFER")
    transferir.object = cuerpo
    transferir.use_vert_data = True
    transferir.data_types_verts = {"VGROUP_WEIGHTS"}
    transferir.vert_mapping = "POLYINTERP_NEAREST"
    transferir.vertex_group = grupo.name
    with bpy.context.temp_override(object=prenda, active_object=prenda):
        bpy.ops.object.datalayout_transfer(modifier=transferir.name)
        bpy.ops.object.modifier_move_to_index(modifier=transferir.name, index=0)
        bpy.ops.object.modifier_apply(modifier=transferir.name)
    # Se pasan todos los grupos del cuerpo; quedan solo los de los huesos.
    for g in list(prenda.vertex_groups):
        if g.name not in antes and g.name not in huesos or g.name == grupo.name:
            prenda.vertex_groups.remove(g)


def _arbol_de_la_piel(cuerpo):
    """BVH de la piel entera en su forma real (sin las máscaras de la ropa)."""
    grupo = cuerpo.vertex_groups["body"].index
    en_cuerpo = [any(g.group == grupo and g.weight > 0.5 for g in v.groups) for v in cuerpo.data.vertices]
    return BVHTree.FromPolygons(_posiciones(cuerpo), [tuple(p.vertices) for p in cuerpo.data.polygons if all(en_cuerpo[i] for i in p.vertices)])


def _bordes_por_sector(puntos, centro, sectores, maximo=True, suavizado=3):
    """El borde de arriba (maximo) o de abajo de una prenda en cada sector
    angular alrededor de "centro". Los sectores sin vértices (la malla de
    MakeHuman es rala) se interpolan de los vecinos: con un valor fijo, el
    sector de adelante tomaba la altura de atrás."""
    valores = [[] for _ in range(sectores)]
    for p in puntos:
        valores[int((np.arctan2(p.y - centro.y, p.x - centro.x) % (2 * np.pi)) / (2 * np.pi) * sectores) % sectores].append(p.z)
    llenos = [k for k in range(sectores) if valores[k]]
    medidos = [max(valores[k]) if maximo else min(valores[k]) for k in llenos]
    todos = np.interp(np.arange(sectores), llenos, medidos, period=sectores)
    return _suavizar([float(v) for v in todos], suavizado)


def _ombligo(cuerpo):
    """Altura del ombligo: la cabeza de spine_02 en el esqueleto game_engine."""
    esqueleto = cuerpo.find_armature()
    return (esqueleto.matrix_world @ esqueleto.data.bones["spine_02"].head_local).z


def _subir_pantalon(cuerpo, sobre_ombligo=0.0, banda=0.1, sectores=48):
    """Pantalón de tiro alto, como en la referencia (el cargo de MakeHuman es
    de tiro bajo: con el cinturón sobre la cadera el torso se veía largo). La
    franja de "banda" metros de arriba se estira hacia arriba hasta que el
    borde de adelante queda "sobre_ombligo" por encima del ombligo, y cada
    vértice conserva su distancia a la piel, medida con un rayo desde el eje
    del cuerpo (así la tela abraza la cintura más fina). El cinturón sigue el
    borde nuevo solo (_accesorios)."""
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    mundo, inversa = pantalon.matrix_world, pantalon.matrix_world.inverted()
    puntos = [mundo @ v.co for v in pantalon.data.vertices]
    arriba = max(p.z for p in puntos)
    cintura = [p for p in puntos if p.z > arriba - 0.12]
    centro = sum(cintura, start=Vector()) / len(cintura)

    def angulo(p):
        return float(np.arctan2(p.y - centro.y, p.x - centro.x) % (2 * np.pi))

    def sector(p):
        return int(angulo(p) / (2 * np.pi) * sectores) % sectores
    bordes = _bordes_por_sector(cintura, centro, sectores)
    subida = _ombligo(cuerpo) + sobre_ombligo - bordes[int(0.75 * sectores)]  # adelante: -y, 270°
    if subida <= 0:
        return 0
    piel = _arbol_de_la_piel(cuerpo)

    def radio_piel(t, z):
        golpe, _, _, _ = piel.ray_cast(Vector((centro.x, centro.y, z)), Vector((np.cos(t), np.sin(t), 0.0)), 0.4)
        return (golpe - Vector((centro.x, centro.y, z))).length if golpe else None
    movidos = []
    for i, p in enumerate(puntos):
        borde = bordes[sector(p)]
        abajo = borde - banda
        if p.z <= abajo:
            continue
        t = angulo(p)
        z = abajo + (p.z - abajo) * (borde + subida - abajo) / (borde - abajo)
        antes, despues = radio_piel(t, p.z), radio_piel(t, z)
        if antes is None or despues is None:
            continue
        r = (Vector((p.x, p.y, 0.0)) - Vector((centro.x, centro.y, 0.0))).length
        nuevo = despues + max(r - antes, 0.006)
        movidos.append((i, Vector((centro.x + np.cos(t) * nuevo, centro.y + np.sin(t) * nuevo, z))))
    for i, p in movidos:
        pantalon.data.vertices[i].co = inversa @ p
    pantalon.data.update()
    _pesos_del_cuerpo(pantalon, [i for i, _ in movidos], cuerpo)
    return len(movidos)


def _cenir_pantalon(cuerpo, holgura=0.012, resto=0.35):
    """Piernas del pantalón más ceñidas, como el cargo de la referencia, que se
    angosta hacia los borcegos (el de MakeHuman es holgado: a la altura de la
    rodilla la pierna se veía una vez y media más ancha). La tela que pasa
    "holgura" metros de la piel se acerca, dejando "resto" del exceso;
    la distancia a la piel se mide con un rayo desde el eje del muslo o de la
    pantorrilla. Se desvanece hacia la entrepierna y hacia la caña de las
    botas (de ahí abajo se ocupa _meter_en_las_botas)."""
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    botas = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name), None)
    esqueleto = cuerpo.find_armature()
    mundo, inversa = pantalon.matrix_world, pantalon.matrix_world.inverted()
    piel = _arbol_de_la_piel(cuerpo)
    tope_botas = max((botas.matrix_world @ v.co).z for v in botas.data.vertices) if botas else 0.0
    movidos = 0
    for lado, sufijo in ((1, "_l"), (-1, "_r")):
        huesos = [(esqueleto.matrix_world @ esqueleto.data.bones[h + sufijo].head_local,
                   esqueleto.matrix_world @ esqueleto.data.bones[h + sufijo].tail_local) for h in ("thigh", "calf")]
        entrepierna = huesos[0][0].z - 0.06
        for v in pantalon.data.vertices:
            p = mundo @ v.co
            if p.x * lado <= 0.0 or not tope_botas + 0.1 < p.z < entrepierna:
                continue
            # El punto más cercano sobre el eje de la pierna.
            mejor = None
            for a, b in huesos:
                eje = b - a
                t = min(max((p - a).dot(eje) / eje.length_squared, 0.0), 1.0)
                q = a + eje * t
                if mejor is None or (p - q).length < (p - mejor[0]).length:
                    mejor = (q, eje.normalized())
            q, eje = mejor
            radial = p - q
            radial -= eje * radial.dot(eje)
            if radial.length < 1e-4:
                continue
            golpe, _, _, _ = piel.ray_cast(q, radial.normalized(), 0.3)
            if golpe is None:
                continue
            exceso = radial.length - (golpe - q).length - holgura
            if exceso <= 0:
                continue
            peso = min((entrepierna - p.z) / 0.08, (p.z - tope_botas - 0.1) / 0.08, 1.0)
            v.co = inversa @ (p - radial.normalized() * exceso * (1 - resto) * peso)
            movidos += 1
    pantalon.data.update()
    return movidos


def _holgar_pantalon(cuerpo, holgura=0.03):
    """Lo contrario de _cenir_pantalon: el cargo holgado y recto de la
    referencia. La tela que queda a menos de "holgura" metros de la piel (medida
    con un rayo desde el eje del muslo o de la pantorrilla) se aleja hasta esa
    distancia; se desvanece hacia la entrepierna y hacia la caña de las botas."""
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    botas = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "boots" in o.name), None)
    esqueleto = cuerpo.find_armature()
    mundo, inversa = pantalon.matrix_world, pantalon.matrix_world.inverted()
    piel = _arbol_de_la_piel(cuerpo)
    tope_botas = max((botas.matrix_world @ v.co).z for v in botas.data.vertices) if botas else 0.0
    nuevos = {}
    for lado, sufijo in ((1, "_l"), (-1, "_r")):
        huesos = [(esqueleto.matrix_world @ esqueleto.data.bones[h + sufijo].head_local,
                   esqueleto.matrix_world @ esqueleto.data.bones[h + sufijo].tail_local) for h in ("thigh", "calf")]
        entrepierna = huesos[0][0].z - 0.06
        for v in pantalon.data.vertices:
            p = mundo @ v.co
            if p.x * lado <= 0.0 or not tope_botas + 0.06 < p.z < entrepierna:
                continue
            mejor = None
            for a, b in huesos:
                eje = b - a
                t = min(max((p - a).dot(eje) / eje.length_squared, 0.0), 1.0)
                q = a + eje * t
                if mejor is None or (p - q).length < (p - mejor[0]).length:
                    mejor = (q, eje.normalized())
            q, eje = mejor
            radial = p - q
            radial -= eje * radial.dot(eje)
            if radial.length < 1e-4:
                continue
            golpe, _, _, _ = piel.ray_cast(q, radial.normalized(), 0.3)
            if golpe is None:
                continue
            falta = (golpe - q).length + holgura - radial.length
            if falta <= 0:
                continue
            peso = max(0.0, min((entrepierna - p.z) / 0.1, (p.z - tope_botas - 0.06) / 0.1, 1.0))
            nuevos[v.index] = p + radial.normalized() * falta * peso
    for i, p in nuevos.items():
        pantalon.data.vertices[i].co = inversa @ p
    pantalon.data.update()
    return len(nuevos)


def _acortar_musculosa(cuerpo, sobre_ombligo=0.045, banda=0.08, sectores=48):
    """Musculosa corta, como en la referencia (se ve la panza entre el ruedo y
    el cinturón): el ruedo sube hasta "sobre_ombligo" por encima del ombligo
    deslizando los vértices sobre la misma tela (se comprime la franja de
    "banda" metros de arriba y el ribete del ruedo se conserva), y la piel
    que queda a la vista se saca de la máscara de MakeHuman."""
    musculosa = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "tank" in o.name)
    mundo, inversa = musculosa.matrix_world, musculosa.matrix_world.inverted()
    bm = bmesh.new()
    bm.from_mesh(musculosa.data)
    bm.transform(mundo)
    arbol = BVHTree.FromBMesh(bm)
    puntos = [v.co.copy() for v in bm.verts]
    bm.free()
    centro = sum(puntos, start=Vector()) / len(puntos)

    def sector(p):
        return int((np.arctan2(p.y - centro.y, p.x - centro.x) % (2 * np.pi)) / (2 * np.pi) * sectores) % sectores
    ruedos = _bordes_por_sector(puntos, centro, sectores, maximo=False)
    nuevo = _ombligo(cuerpo) + sobre_ombligo
    movidos = []
    for i, p in enumerate(puntos):
        ruedo = ruedos[sector(p)]
        arriba = nuevo + banda
        if ruedo >= nuevo or p.z >= arriba:
            continue
        z = arriba - (arriba - p.z) * (arriba - nuevo) / (arriba - ruedo)
        # Sobre la misma tela: un rayo horizontal desde afuera hacia el eje.
        direccion = Vector((p.x - centro.x, p.y - centro.y, 0.0)).normalized()
        origen = Vector((centro.x, centro.y, z)) + direccion * 0.5
        golpe, _, _, _ = arbol.ray_cast(origen, -direccion, 0.6)
        movidos.append((i, golpe if golpe else Vector((p.x, p.y, z))))
    for i, p in movidos:
        musculosa.data.vertices[i].co = inversa @ p
    musculosa.data.update()
    _pesos_del_cuerpo(musculosa, [i for i, _ in movidos], cuerpo)
    # La panza, a la vista: fuera de la máscara de la prenda (hasta apenas
    # debajo del ruedo nuevo; el borde lo resuelve _tapar_debajo_del_torso).
    tapada = cuerpo.vertex_groups.get("Delete." + musculosa.name.split(".", 1)[1])
    if tapada:
        tapada.remove([i for i, p in enumerate(_posiciones(cuerpo)) if p.z < nuevo - 0.01 and abs(p.x) < 0.25])
    return len(movidos)


def _cenir_musculosa(cuerpo, holgura=0.005, resto=0.2, maximo=0.03):
    """Musculosa ajustada al cuerpo: la tela que pasa a más de "holgura" de la
    piel se acerca, dejando "resto" del exceso. La distancia se mide con un
    rayo horizontal desde el eje del torso (columna) que pasa por el vértice:
    así debajo del busto la tela vuelve hacia las costillas y entre los pechos
    baja un poco, en vez de caer recta desde la punta del busto."""
    musculosa = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "tank" in o.name)
    # Primero una subdivisión: los vértices ya estaban a 3-6 mm de la piel,
    # pero las caras de la malla rala iban derecho de la punta del busto a las
    # costillas. (bmesh interpola las UV y los pesos de los vértices nuevos.)
    bm = bmesh.new()
    bm.from_mesh(musculosa.data)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=1, use_grid_fill=True)
    bm.to_mesh(musculosa.data)
    bm.free()
    esqueleto = cuerpo.find_armature()
    eje = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
    piel = _arbol_de_la_piel(cuerpo)
    mundo, inversa = musculosa.matrix_world, musculosa.matrix_world.inverted()
    # La punta del busto: la piel más adelantada del pecho.
    busto = min((p for p in _posiciones(cuerpo) if abs(p.x) < 0.15 and 1.0 < p.z < 1.5), key=lambda p: p.y).z
    desplazamiento = [Vector() for _ in musculosa.data.vertices]
    for v in musculosa.data.vertices:
        p = mundo @ v.co
        # Puente entre los pechos, como en la referencia: adelante y desde
        # debajo del busto hacia arriba, cerca de la línea media la tela casi no
        # se acerca (ceñida pareja se hundía hasta el esternón en el centro).
        puente = 1.0
        if p.y < eje.y - 0.05 and p.z > busto - 0.1:
            puente = min(max((abs(p.x) - 0.02) / 0.07, 0.0), 1.0) ** 2
        # (Debajo del busto se ceñía al 30 % y la tela caía en recta: el busto
        # se veía triangular, con el borde de abajo chato. El pliegue en W que
        # se buscaba evitar era la piel que atravesaba la tela; eso lo arregla
        # _tela_sobre_la_piel.)
        centro = Vector((eje.x, eje.y, p.z))
        radial = p - centro
        if radial.length < 0.02:
            continue
        golpe, _, _, _ = piel.ray_cast(centro, radial.normalized(), 0.4)
        if golpe is None:
            continue
        exceso = radial.length - (golpe - centro).length - holgura
        if exceso <= 0:
            continue
        # Como mucho "maximo": sin tope, la tela se metía hasta el esternón
        # entre los pechos y debajo del busto, la piel quedaba 2-3 cm por
        # fuera y la oclusión horneada la marcaba como una mancha oscura.
        # (Con tope 1,2 cm la tela quedaba 3 cm delante de la piel bajo el
        # busto y el borde de abajo se veía chato; el esternón lo cuida el
        # puente.)
        desplazamiento[v.index] = -radial.normalized() * min(exceso * (1 - resto), maximo) * puente
    # Suavizado entre vecinos: movidos cada uno por su cuenta, en el escote y
    # debajo del busto la tela se plegaba (caras dadas vuelta, que la oclusión
    # horneada marcaba como manchas oscuras).
    vecinos = [[] for _ in musculosa.data.vertices]
    for e in musculosa.data.edges:
        a, b = e.vertices
        vecinos[a].append(b)
        vecinos[b].append(a)
    for _ in range(8):
        desplazamiento = [d * 0.5 + sum((desplazamiento[j] for j in vecinos[i]), Vector()) * (0.5 / len(vecinos[i])) if vecinos[i] else d
                          for i, d in enumerate(desplazamiento)]
    for v, d in zip(musculosa.data.vertices, desplazamiento):
        v.co = inversa @ (mundo @ v.co + d)
    # Puente entre los pechos: la musculosa de MakeHuman sigue la piel y se
    # metía en el hueco del medio (el centro se veía hundido). Adelante, a la
    # altura del busto, la tela del medio sale hasta casi la línea que une la
    # parte más adelantada de cada pecho a esa altura, como en la referencia.
    puntos = [mundo @ v.co for v in musculosa.data.vertices]
    for v, p in zip(musculosa.data.vertices, puntos):
        if p.y > eje.y - 0.05 or not busto - 0.12 < p.z < busto + 0.08 or abs(p.x) > 0.08:
            continue
        pechos = [q.y for q in puntos if 0.04 < abs(q.x) < 0.12 and abs(q.z - p.z) < 0.01 and q.y < eje.y - 0.05]
        if not pechos:
            continue
        # Apenas detrás de la punta: tela tirante, no plana. (Con 0.012 el
        # centro todavía se veía algo hundido.)
        meta = min(pechos) + 0.008
        if p.y > meta:
            t = 1 - abs(p.x) / 0.08
            t = t * t * (3 - 2 * t)
            v.co = inversa @ Vector((p.x, p.y + (meta - p.y) * t, p.z))
    # (Se probó una "caída" bajo el busto, la tela en recta desde la punta del
    # pecho hacia el abdomen al 50-70 %: aplanaba el borde de abajo y el busto
    # se veía triangular y caído.)
    # Alisado de la tela del pecho (sin el borde del escote): quedaban caras
    # encimadas en el centro y bajo el busto, que la oclusión horneada pintaba
    # como astillas oscuras en W. Achica un poco las curvas; después
    # _tela_sobre_la_piel la vuelve a sacar por encima de la piel.
    bm = bmesh.new()
    bm.from_mesh(musculosa.data)
    bm.verts.ensure_lookup_table()
    pecho = [v for v in bm.verts if not v.is_boundary
             and (lambda p: p.y < eje.y - 0.05 and abs(p.z - busto) < 0.16 and abs(p.x) < 0.15)(mundo @ v.co)]
    for _ in range(6):
        nuevas = {v: v.co * 0.5 + sum((e.other_vert(v).co for e in v.link_edges), Vector()) * (0.5 / len(v.link_edges)) for v in pecho}
        for v, co in nuevas.items():
            v.co = co
    bm.to_mesh(musculosa.data)
    bm.free()
    musculosa.data.update()
    return sum(1 for d in desplazamiento if d.length > 1e-4)


def _tela_tensa_bajo_busto(cuerpo, pendiente=0.6):
    """Musculosa tensa debajo del busto, como en la referencia. Va después de
    _tela_sobre_la_piel: esa empuja la tela por la normal de la cara de abajo
    del pecho (que mira al suelo) y la volvía a meter debajo."""
    musculosa = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "tank" in o.name)
    esqueleto = cuerpo.find_armature()
    eje = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
    busto = min((p for p in _posiciones(cuerpo) if abs(p.x) < 0.15 and 1.0 < p.z < 1.5), key=lambda p: p.y).z
    mundo = musculosa.matrix_world
    bm = bmesh.new()
    bm.from_mesh(musculosa.data)
    # Tela tensa bajo el busto: se rellenan solo los huecos (cada vértice puede
    # ir hacia el promedio de sus vecinos únicamente si eso lo lleva hacia
    # adelante). La tela se metía en el pliegue de abajo de cada pecho y hacía
    # un ángulo cóncavo en W con sombra (geometría: con la musculosa lisa y
    # sin mapas de normales se veía igual). El busto no se achica: lo convexo
    # no se toca.
    debajo = [v for v in bm.verts if not v.is_boundary
              and (lambda p: p.y < eje.y - 0.05 and busto - 0.15 < p.z < busto + 0.01 and abs(p.x) < 0.16)(mundo @ v.co)]
    originales = {v: v.co.copy() for v in debajo}
    for _ in range(30):
        for v in debajo:
            promedio = sum((e.other_vert(v).co for e in v.link_edges), Vector()) / len(v.link_edges)
            if (mundo @ promedio).y < (mundo @ v.co).y:
                v.co = promedio
    # Y sin parte de abajo del busto mirando al suelo: era eso, más que un
    # hueco, lo que de frente se veía como una W oscura (rellenar huecos casi
    # no la cambió). De arriba hacia abajo, la tela puede retroceder hacia las
    # costillas como mucho "pendiente" metros por metro que baja: tensa en
    # diagonal desde el pecho, como en la referencia. Arriba, donde la tela
    # avanza hacia la punta del busto, no se toca.
    hechos = []
    for v in sorted(debajo, key=lambda v: -(mundo @ v.co).z):
        p = mundo @ v.co
        limite = min((q.y + pendiente * (q.z - p.z) for q in hechos if abs(q.x - p.x) < 0.012 and 0 < q.z - p.z < 0.12), default=None)
        if limite is not None and p.y > limite:
            p.y = limite
            v.co = mundo.inverted() @ p
        hechos.append(p)
    # Hacia los costados vuelve de a poco a donde estaba (entre 10 y 16 cm del
    # centro): con el corte de golpe en 16 cm, debajo del costado del busto la
    # tela quedaba en una lengüeta y de perfil se veía la piel.
    for v, co in originales.items():
        w = min(1.0, max(0.0, (0.16 - abs((mundo @ co).x)) / 0.06))
        v.co = co.lerp(v.co, w)
    bm.to_mesh(musculosa.data)
    bm.free()
    musculosa.data.update()


def _tela_sobre_la_piel(cuerpo, clave, holgura=0.003, alineada=0.5):
    """La prenda, al menos "holgura" por fuera de la piel que tiene debajo.
    Junto al borde interno de los breteles la musculosa quedaba 1-5 mm
    adentro de la piel: _tapar_debajo_del_torso escondía esa piel y por el
    hueco se veía el revés de la tela, en dientes oscuros a los lados del
    escote. Cada vértice de la tela sale por la normal de la piel más cercana
    (solo si miran para el mismo lado: en la axila, la piel del brazo no)."""
    prenda = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and clave in o.name)
    piel = _arbol_de_la_piel(cuerpo)
    mundo, inversa = prenda.matrix_world, prenda.matrix_world.inverted()
    bm = bmesh.new()
    bm.from_mesh(prenda.data)
    bm.transform(mundo)
    bm.normal_update()
    movidos = 0
    for v in bm.verts:
        cerca, normal, _, _ = piel.find_nearest(v.co)
        if cerca is None or normal.dot(v.normal) < alineada:
            continue
        d = (v.co - cerca).dot(normal)
        # Hasta 5 cm adentro: con el busto más grande la punta del pecho pasaba
        # 2 cm por fuera de la tela (con -0.02 no se corregía), esa piel se
        # escondía y la tela cortaba el pecho en un pliegue en W.
        if -0.05 < d < holgura:
            prenda.data.vertices[v.index].co = inversa @ (v.co + normal * (holgura - d))
            movidos += 1
    bm.free()
    prenda.data.update()
    return movidos


def _mascara_lejos_del_borde(cuerpo, clave, distancia):
    """La máscara de MakeHuman de la prenda corta la piel por los polígonos del
    cuerpo, en zigzag: junto a los bordes (a menos de "distancia") se saca, y
    ahí decide _tapar_debajo_del_torso, que hunde la piel debajo de la tela con
    un borde parejo. Más adentro queda (sin ella, la piel del interior de los
    pechos, torcida respecto de la tela, la atravesaba al trotar)."""
    from mathutils.kdtree import KDTree
    prenda = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and clave in o.name)
    grupo = cuerpo.vertex_groups["Delete." + prenda.name.split(".", 1)[1]]
    bm = bmesh.new()
    bm.from_mesh(prenda.data)
    bm.transform(prenda.matrix_world)
    bordes = [v.co.copy() for v in bm.verts if v.is_boundary]
    tela = BVHTree.FromBMesh(bm)
    bm.free()
    arbol = KDTree(len(bordes))
    for i, p in enumerate(bordes):
        arbol.insert(p, i)
    arbol.balance()
    # Solo la piel que _tapar_debajo_del_torso puede hundir: la que mira para
    # el mismo lado que la tela (la del interior de los pechos, de costado,
    # la saltea y quedaba a la vista).
    piel = bmesh.new()
    vertices = [piel.verts.new(p) for p in _posiciones(cuerpo)]
    for cara in cuerpo.data.polygons:
        piel.faces.new([vertices[i] for i in cara.vertices])
    piel.normal_update()
    sacar = []
    for i, v in enumerate(vertices):
        if arbol.find(v.co)[2] < distancia:
            normal = tela.find_nearest(v.co)[1]
            if normal is not None and normal.dot(v.normal) >= 0.5:
                sacar.append(i)
    piel.free()
    grupo.remove(sacar)


def _alisar_bordes(cuerpo, clave="tank", pasadas=6):
    """Bordes de la prenda sin muescas: la musculosa de MakeHuman tiene el
    cuello y las sisas dentados (rasgados), que con el brazo levantado se veían
    como dientes y huecos en el hombro. Cada vértice del borde se acerca al
    promedio de sus dos vecinos sobre el borde, varias pasadas."""
    prenda = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and clave in o.name)
    bm = bmesh.new()
    bm.from_mesh(prenda.data)
    vecinos = {}
    for e in bm.edges:
        if e.is_boundary:
            a, b = e.verts
            vecinos.setdefault(a, []).append(b)
            vecinos.setdefault(b, []).append(a)
    for _ in range(pasadas):
        nuevas = {v: v.co * 0.5 + (w[0].co + w[1].co) * 0.25 for v, w in vecinos.items() if len(w) == 2}
        for v, co in nuevas.items():
            v.co = co
    bm.to_mesh(prenda.data)
    bm.free()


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


def _pelo_tarjetas(cuerpo, clave_base, color, cantidad, largo, ancho, volumen, ondas, peinado, semilla=1, filtro=None, nombre="pelo_tarjetas", pegado=0.035, amplitud=0.011, mechones=None, bajar=0.0):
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
    del atlas usar (índices de MECHONES_ATLAS; por defecto, todos); "bajar"
    corre las raíces esos metros hacia abajo sobre la piel (la línea del pelo
    del pelo base de MakeHuman queda muy atrás)."""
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
    if bajar:
        piel = _arbol_de_la_piel(cuerpo)
        corridas = []
        for r, n in raices:
            lugar, normal_piel, _, _ = piel.find_nearest(r - Vector((0, 0, bajar)))
            corridas.append((lugar + normal_piel * 0.002, n) if lugar is not None else (r, n))
        raices = corridas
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
    # Atrás termina a media nuca, sobre el cuello de la camisa, como en la
    # referencia. (Con largo 0.75 bajaba hasta los hombros: de espaldas
    # parecía un mullet.)
    return Vector((lado * 0.35, 0.6, -1.0)), 0.8, 1.6, 0.55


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


def _peinado_atras(raiz, centro):
    """De la frente y la coronilla hacia el atado de la cola, abriéndose desde
    la raya (apenas a su izquierda) y con algo de volumen arriba, hasta el
    atado y no más (las cortas hacia atrás dejaban las puntas paradas)."""
    atado = centro + Vector((0.0, 0.1, 0.0))
    lado = 1.0 if raiz.x + 0.006 * np.sin(raiz.y * 300) > 0.012 else -1.0
    adelante = min(1.0, max(0.0, (centro.y + 0.02 - raiz.y) / 0.08))
    direccion = (atado - raiz).normalized() + Vector((lado * 0.35 * adelante, 0.0, 0.0))
    return direccion, 0.05, 0.6, min(1.0, max((atado - raiz).length - 0.015, 0.03) / 0.2)


def _raices_raya(raiz, centro):
    """Adelante, a los dos lados de la raya (apenas a su izquierda)."""
    return raiz.y < centro.y - 0.04 and raiz.z > centro.z + 0.03 and 0.0 < abs(raiz.x - 0.012) < 0.045


def _peinado_cortina(raiz, centro):
    """Desde la raya hacia el costado y atrás, sobre la sien. (Hacia abajo,
    los mechones finos cruzaban la frente como dos líneas.)"""
    lado = 1.0 if raiz.x > 0.012 else -1.0
    return Vector((lado * 1.0, 0.25, -0.3)), 0.85


def _peinado_mechones(raiz, centro):
    """Caen junto a la cara, hacia afuera (hacia adelante cruzaban la cara)."""
    return Vector((0.4 if raiz.x > 0 else -0.4, 0.05, -1.0)), 0.95


def _peinado_enmarcar(raiz, centro):
    """Caen junto a la cara desde las sienes, bien hacia afuera de los ojos."""
    # (Con 0.8 hacia afuera y gravedad 0.8 salían horizontales, como alas.)
    return Vector((0.45 if raiz.x > 0 else -0.45, 0.1, -1.0)), 0.95


def _raices_linea_frente(raiz, centro):
    """El borde de adelante del pelo base, sobre la frente."""
    return raiz.y < centro.y - 0.06 and raiz.z > centro.z - 0.01 and abs(raiz.x) < 0.07


def _raices_costados(raiz, centro):
    """Sienes, costados y nuca, debajo de la coronilla y fuera de la cola
    (sin tarjetas se veía el pelo base liso, como un casco)."""
    return raiz.z < centro.z + 0.03 and raiz.y > centro.y - 0.06 and not _raices_cola(raiz, centro)


def _peinado_recogido(raiz, centro):
    """Tirante hacia el atado de la cola, arriba y atrás de la cabeza, sin
    pasarse (los que seguían de largo se enrulaban en un nudo sobre el atado)."""
    atado = centro + Vector((0.0, 0.1, 0.0))
    return (atado - raiz).normalized(), 0.05, 1.0, min(1.0, max((atado - raiz).length - 0.015, 0.02) / 0.12)


def _raices_nuca(raiz, centro):
    """La nuca, debajo del atado y detrás de las orejas."""
    return raiz.y > centro.y + 0.01 and raiz.z < centro.z - 0.06


def _borde_suave(base, cuerpo, ancho):
    """Desvanece el borde de abajo del pelo base atrás (nuca y detrás de las
    orejas) en "ancho" metros, con el alpha del color por vértice "borde_pelo"
    (Godot lo multiplica por el de la textura)."""
    esqueleto = cuerpo.find_armature()
    centro = np.array(esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0.01, 0.09)))
    p = np.array([tuple(base.matrix_world @ v.co) for v in base.data.vertices]) - centro
    angulo = np.degrees(np.arctan2(p[:, 0], p[:, 1]))  # 0 atrás, ±90 las orejas
    # El borde: la altura más baja del pelo en cada dirección, suavizada.
    bordes = np.arange(-180, 181, 10)
    borde = np.array([p[np.abs(angulo - a) < 10, 2].min() if (np.abs(angulo - a) < 10).any() else 0.0 for a in bordes])
    borde = np.convolve(np.pad(borde, 1, mode="edge"), [0.25, 0.5, 0.25], mode="valid")
    altura = p[:, 2] - np.interp(angulo, bordes, borde)
    # Solo atrás: adelante el borde es la frente, que ya era suave.
    atras = np.clip((120 - np.abs(angulo)) / 20, 0.0, 1.0)
    t = np.clip(altura / ancho, 0.0, 1.0)
    alfa = 1 - atras * (1 - t * t * (3 - 2 * t))
    colores = base.data.color_attributes.new("borde_pelo", "FLOAT_COLOR", "POINT")
    colores.data.foreach_set("color", np.column_stack([np.ones((len(alfa), 3)), alfa]).ravel().astype(np.float32))


def _raices_cola(raiz, centro):
    """La cola de caballo: lo que cuelga detrás del atado (la nuca no: sus
    mechones colgaban por el cuello en vez de subir al atado)."""
    return raiz.z < centro.z + 0.04 and (raiz.y > centro.y + 0.105 or (raiz.z < centro.z - 0.15 and abs(raiz.x) < 0.035))


def _cola_de_caballo(cuerpo, color, cantidad, largo, ancho, radio, ondas, amplitud, semilla=8, mechones=None, clave_base="ponytail01", nombre="cola"):
    """La cola de caballo: tarjetas que nacen todas del atado, salen hacia atrás
    y caen abriéndose en mechones ondulados, como en DETALLE ESPALDA (las que
    nacían sobre la cola de MakeHuman quedaban pegadas a ella: de atrás, una
    cinta angosta y plana). Saca la cola de MakeHuman (colgaba junto al
    cuello, debajo de la nueva) y pone una gomita oscura en el atado. "radio"
    es cuánto se abre la cola; "largo", (mínimo, máximo) de cada mechón."""
    base = bpy.data.objects[cuerpo.name + "." + clave_base]
    esqueleto = cuerpo.find_armature()
    centro = esqueleto.matrix_world @ esqueleto.data.bones["head"].head_local + Vector((0, 0.01, 0.09))
    atado = centro + Vector((0.0, 0.1, 0.0))
    _sacar_cola_base(base, centro)
    arbol = _bvh_del_cuerpo(cuerpo)
    material, franjas = _atlas_pelo(cuerpo.name.lower() + "_pelo_tarjetas", color)
    if mechones:
        franjas = [franjas[i] for i in mechones]
    azar = np.random.default_rng(semilla)
    # Sale hacia atrás y apenas hacia arriba, y la gravedad la dobla hacia abajo.
    salida = Vector((0.0, 0.85, 0.12)).normalized()
    abajo = Vector((0.0, 0.0, -1.0))
    lado = Vector((1.0, 0.0, 0.0))
    radio_atado = 0.013
    segmentos = 16
    # Los mechones: cada uno con su lugar alrededor del eje, su largo y su onda;
    # las tarjetas de un mechón van juntas (sueltas, la cola era una nube pareja).
    # Algunos se abren más en las puntas, como en la referencia.
    cantidad_mechones = max(1, cantidad // 6)
    grupos = [(azar.uniform(0, 2 * np.pi), np.sqrt(azar.uniform(0.05, 1.0)), azar.uniform(*largo), azar.uniform(0, 2 * np.pi),
               azar.uniform(0.0, 0.6)) for _ in range(cantidad_mechones)]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    for i in range(cantidad):
        angulo0, rho0, largo0, fase, abre = grupos[i % cantidad_mechones]
        angulo = angulo0 + azar.normal(0, 0.15)
        rho = float(np.clip(rho0 + azar.normal(0, 0.08), 0.05, 1.0))
        mi_largo = largo0 * azar.uniform(0.85, 1.05)
        paso = mi_largo / segmentos
        eje = atado - salida * 0.004
        camino, radiales = [], []
        for k in range(segmentos + 1):
            t = k / segmentos
            # Cae más a medida que se aleja del atado.
            g = min(1.0, (t * mi_largo / 0.09) ** 1.3)
            d = (salida * (1 - g) + abajo * g).normalized()
            costado = lado
            frente = d.cross(costado).normalized()
            # Se abre rápido después del atado y se angosta un poco en las puntas;
            # más ancha que gruesa, como de atrás en la referencia.
            r = radio_atado + (radio - radio_atado) * np.sin(min(1.0, t * 1.8) * np.pi / 2) * (1 - 0.3 * t ** 3 + abre * t ** 2)
            radial = costado * np.cos(angulo) + frente * np.sin(angulo) * 0.7
            onda = radial.normalized().cross(d).normalized() * np.sin(fase + t * np.pi * ondas) * amplitud * t
            camino.append(eje + radial * rho * r + onda)
            radiales.append(radial.normalized())
            eje = eje + d * paso
        camino = _fuera_del_cuerpo(arbol, camino, 0.014)
        for _ in range(2):
            camino = [camino[0]] + [(a + b * 2 + c) / 4 for a, b, c in zip(camino, camino[1:], camino[2:])] + [camino[-1]]
        camino = _fuera_del_cuerpo(arbol, camino, 0.012)
        u0, u1, punta = franjas[azar.integers(len(franjas))]
        giro = azar.uniform(-0.4, 0.4)
        filas, anterior = [], None
        for k, q in enumerate(camino):
            t = k / segmentos
            avance = (camino[min(k + 1, segmentos)] - camino[max(k - 1, 0)]).normalized()
            # El ancho rodea el eje: de atrás y de costado se ve la cara de la tarjeta.
            ancho_dir = avance.cross(radiales[k])
            if ancho_dir.length < 1e-4:
                ancho_dir = anterior if anterior is not None else avance.orthogonal()
            ancho_dir.normalize()
            ancho_dir = (ancho_dir * np.cos(giro) + radiales[k] * np.sin(giro)).normalized()
            if anterior is not None and ancho_dir.dot(anterior) < 0:
                ancho_dir = -ancho_dir
            anterior = ancho_dir
            # Angosta en el atado (todas se juntan ahí) y llena enseguida.
            mi_ancho = ancho * (0.4 + 0.6 * min(1.0, t * 4))
            a, b = bm.verts.new(q - ancho_dir * mi_ancho / 2), bm.verts.new(q + ancho_dir * mi_ancho / 2)
            filas.append((a, b, 0.99 - (0.99 - punta) * t))
        for (a, b, va), (c, d2, vc) in zip(filas, filas[1:]):
            cara = bm.faces.new((a, b, d2, c))
            for bucle, coord in zip(cara.loops, ((u0, va), (u1, va), (u1, vc), (u0, vc))):
                bucle[uv].uv = coord
    objeto = _malla_de_la_cabeza(cuerpo, nombre, bm, material)
    _gomita(cuerpo, atado, salida, radio_atado + 0.003)
    return objeto


def _sacar_cola_base(base, centro):
    """Borra del pelo de MakeHuman las islas de la cola (todas detrás de la
    nuca), y deja el casquete."""
    bm = bmesh.new()
    bm.from_mesh(base.data)
    bm.verts.ensure_lookup_table()
    mundo = base.matrix_world
    vistos, borrar = set(), []
    for v in bm.verts:
        if v.index in vistos:
            continue
        isla, pila = [], [v]
        vistos.add(v.index)
        while pila:
            a = pila.pop()
            isla.append(a)
            for e in a.link_edges:
                b = e.other_vert(a)
                if b.index not in vistos:
                    vistos.add(b.index)
                    pila.append(b)
        if min((mundo @ a.co).y for a in isla) > centro.y + 0.06:
            borrar.extend(isla)
    bmesh.ops.delete(bm, geom=borrar, context="VERTS")
    bm.to_mesh(base.data)
    bm.free()


def _bvh_del_cuerpo(cuerpo):
    """El cuerpo entero (sin las máscaras que lo ocultan bajo la ropa) y lo que
    lleva encima, menos el pelo y la cara: para que la cola no los atraviese."""
    mascaras = [m for m in cuerpo.modifiers if m.type == "MASK" and m.show_viewport]
    for m in mascaras:
        m.show_viewport = False
    grafo = bpy.context.evaluated_depsgraph_get()
    bm = bmesh.new()
    for o in bpy.data.objects:
        if o.type != "MESH" or not (o == cuerpo or o.name.startswith(cuerpo.name + ".")):
            continue
        if any(k in o.name for k in ("ponytail", "short02", "eyebrow", "eyelash", "high-poly", "cola", "copete", "costados", "mechones", "flequillo", "pelo")):
            continue
        malla = o.evaluated_get(grafo).to_mesh()
        malla.transform(o.matrix_world)
        bm.from_mesh(malla)
        o.evaluated_get(grafo).to_mesh_clear()
    for m in mascaras:
        m.show_viewport = True
    arbol = BVHTree.FromBMesh(bm)
    bm.free()
    return arbol


def _fuera_del_cuerpo(arbol, camino, margen):
    """Empuja hacia afuera los puntos que quedan dentro del cuerpo o a menos de
    "margen" de él (la raíz queda donde está)."""
    nuevo = [camino[0]]
    for p in camino[1:]:
        cerca, normal, _, distancia = arbol.find_nearest(p)
        if cerca is not None and distancia < margen + 0.05:
            encima = (p - cerca).dot(normal)
            if encima < margen:
                p = p + normal * (margen - encima)
        nuevo.append(p)
    return nuevo


def _malla_de_la_cabeza(cuerpo, nombre, bm, material):
    """Una malla del bmesh, pegada al hueso de la cabeza."""
    esqueleto = cuerpo.find_armature()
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


def _gomita(cuerpo, atado, eje, radio):
    """La gomita del atado: un anillo oscuro de tela elástica, como en la referencia."""
    material = bpy.data.materials.get("gomita") or bpy.data.materials.new("gomita")
    material.use_nodes = True
    bsdf = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (0.025, 0.022, 0.02, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.75
    eje = eje.normalized()
    u = eje.cross(Vector((1.0, 0.0, 0.0))).normalized()
    v = eje.cross(u).normalized()
    bm = bmesh.new()
    vueltas, tubo, grueso = 20, 8, 0.0045
    anillos = []
    for i in range(vueltas):
        a = 2 * np.pi * i / vueltas
        radial = u * np.cos(a) + v * np.sin(a)
        anillos.append([bm.verts.new(atado + radial * (radio + grueso * np.cos(b)) + eje * (grueso * 1.4 * np.sin(b)))
                        for b in (2 * np.pi * j / tubo for j in range(tubo))])
    for i in range(vueltas):
        for j in range(tubo):
            a, b = anillos[i], anillos[(i + 1) % vueltas]
            bm.faces.new((a[j], b[j], b[(j + 1) % tubo], a[(j + 1) % tubo]))
    return _malla_de_la_cabeza(cuerpo, "gomita", bm, material)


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


def _dobladillo_mangas(cuerpo, radio=0.006, grosor=None, subir=0.5):
    """Dobladillo con grosor en el borde de las mangas cortas: un tubo que
    recorre el borde cortado de cada manga, de la tela de la camisa. Con
    "grosor" distinto de "radio" es un puño enrollado: "radio" a lo largo del
    brazo, "grosor" hacia afuera, y "subir" de su alto queda por encima del
    borde (hacia el hombro), tapando el corte."""
    grosor = radio if grosor is None else grosor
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
            centro = p + n * (0.002 + max(grosor - radio, 0.0) * 0.5) - w * radio * subir
            anillos.append([bm.verts.new(centro + u * np.cos(t) * grosor + w * np.sin(t) * radio) for t in np.linspace(0, 2 * np.pi, 8, endpoint=False)])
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


## Como en la ficha de ChatGPT (arte-concepto/mochila_*.png): lona marrón
## oliva oscura y gastada, cintas de nylon gris carbón.
## Son factores sobre las texturas gastadas de _gastado(), que son grises con
## promedio 0,5 sRGB (0,21 lineal): el color final es 0,21 x tono, en lineal.
## Lona ~(0,28, 0,235, 0,19) sRGB y cinta ~(0,19, 0,18, 0,17), medidos en la
## ficha. (Sobre las texturas verdosas originales, el mismo tono salía
## anaranjado o caqui según el desgaste. Con (0,3, 0,21, 0,14), el promedio
## daba igual que en la ficha pero se veía cartón: allá la base es más oscura.)
## Más clara y cálida, como en la foto de los dos de espaldas
## (mochila_pareja.png, lona ~(0,36, 0,28, 0,21) sRGB): con (0,24, 0,17,
## 0,115), la del juego daba un 40 % más oscura en lineal.
COLOR_LONA = (0.37, 0.235, 0.135)
COLOR_CINTA_MOCHILA = (0.14, 0.13, 0.115)
## Alto, ancho y fondo (m): la misma mochila para los dos, como en la foto
## de ChatGPT de los dos de espaldas. Arriba queda justo debajo del hombro; a
## él le llega al cinturón y a ella, más baja, un poco más abajo.
## Angosta y alta como en la foto de los dos (con 41 x 31 cm se veía ancha y
## petisa: con los bolsillos tapaba toda la espalda).
TAMANO_MOCHILA = (0.46, 0.28, 0.16)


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


def _gastado(material, nombre, oscuro=0.86, claro=0.32, semilla=7, trama=0.35):
    """Cambia la textura de color de "material" por una copia con manchas de
    desgaste: zonas oscuras y parches claros ocres, como la lona de la ficha
    (sRGB del 10 al 90 %: 0,2 a 0,38; la lona lisa iba de 0,24 a 0,3). El ruido
    es periódico (filtrado en Fourier), así la baldosa sigue sin costuras."""
    nodo = next(n for n in material.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and n.image.name.startswith(nombre + "_") and "diff" in n.image.name)
    original = bpy.data.images.load(TENIDAS + nombre + "_diff.png", check_existing=False)
    lado = original.size[0]
    px = np.array(original.pixels[:], dtype=np.float32).reshape(lado, lado, 4)
    bpy.data.images.remove(original)
    azar = np.random.default_rng(semilla)
    frecuencia = np.hypot(*np.meshgrid(np.fft.fftfreq(lado), np.fft.fftfreq(lado))) * lado
    ruido = np.zeros((lado, lado))
    # Manchas de 4 a 6 cm (en la baldosa de 15 cm de la lona) con raspones
    # más chicos encima. (Con manchas de 2 a
    # 3 cm y bordes duros parecía camuflaje; con manchas de 10 cm, sombras.)
    # (Con puntitos de 5 mm de peso 0,3, parecía corcho.)
    for corte, peso in ((2, 1.0), (5, 0.4), (30, 0.06)):
        filtro = np.exp(-(frecuencia / corte) ** 2)
        ruido += peso * np.real(np.fft.ifft2(np.fft.fft2(azar.standard_normal((lado, lado))) * filtro))
    ruido = (ruido - np.percentile(ruido, 5)) / (np.percentile(ruido, 95) - np.percentile(ruido, 5))
    # Suave y sin umbral: el factor va sobre valores sRGB y en el juego se
    # amplifica en lineal (de 0,85 a 1,75 en sRGB es de 0,7 a 3,4: parecía
    # camuflaje; con umbral, piel de leopardo).
    n = np.clip(ruido, 0, 1)
    factor = oscuro + claro * n
    # En gris, con promedio 0,5 sRGB: el tono del material da el color tal
    # cual. (Sobre la textura verdosa, el tono que la llevaba a marrón la
    # dejaba caqui u oliva en cuanto cambiaba el desgaste.)
    gris = px[..., :3] @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
    gris *= 0.5 / gris.mean()
    # La trama, a un tercio: en la foto de los dos la lona es lisa, como
    # encerada, y con la trama entera parecía arpillera.
    gris = 0.5 + (gris - 0.5) * trama
    px[..., 0] = gris * factor * (1 + 0.06 * n)
    px[..., 1] = gris * factor
    px[..., 2] = gris * factor * (1 - 0.08 * n)
    px[..., :3] = np.clip(px[..., :3], 0, 1)
    destino = TENIDAS + nombre + "_gastada_diff.png"
    salida = bpy.data.images.new(os.path.basename(destino), lado, lado)
    salida.pixels = px.ravel()
    salida.filepath_raw = destino
    salida.file_format = "PNG"
    salida.save()
    bpy.data.images.remove(salida)
    viejo = nodo.image
    nodo.image = bpy.data.images.load(destino, check_existing=True)
    nodo.image.reload()
    if not viejo.users:
        bpy.data.images.remove(viejo)


def _hebilla(bm, centro, ancho, alto, grosor=0.005, barra=0.005):
    """Hebilla de marco rectangular de frente (+y), con el pasador en el medio:
    un bloque macizo no se distinguía de la cinta."""
    for dx, dz, a, h in ((0, (alto - barra) / 2, ancho, barra), (0, -(alto - barra) / 2, ancho, barra),
                         ((ancho - barra) / 2, 0, barra, alto), (-(ancho - barra) / 2, 0, barra, alto),
                         (0, 0, ancho - barra, barra * 0.8)):
        _caja(bm, centro + Vector((dx, 0, dz)), a, h, grosor, bisel=0.0012)


def _remache(bm, centro):
    """Remache de metal: un botón chico y redondeado."""
    _caja(bm, centro, 0.009, 0.009, 0.004, bisel=0.0025)


def _mochila(cuerpo):
    """Mochila de lona como la de la ficha (arte-concepto/mochila_*.png):
    bolsa redondeada, un poco vencida hacia abajo, con tapa y manija, dos
    cintas verticales con dos hebillas cada una, una cinta horizontal en el
    tercio de abajo, bolsillo frontal y bolsillos laterales con tapa y
    botón; las medidas y la altura, de la foto de los dos de espaldas
    (mochila_pareja.png). Va contra la espalda, del hombro hasta el
    cinturón. La lona se arruga y se subdivide acá mismo."""
    alto, ancho, fondo = TAMANO_MOCHILA
    # Cambios por personaje (PERSONAJES[...]["mochila"]): fondo, panza (factor
    # de lo que se llena abajo), color de la lona y ancho de las cintas.
    propia = PERSONAJES[cuerpo.name.lower()].get("mochila", {})
    fondo = propia.get("fondo", fondo)
    panza = propia.get("panza", 1.0)
    esqueleto = cuerpo.find_armature()
    pecho = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
    hombro = esqueleto.matrix_world @ esqueleto.data.bones["upperarm_l"].head_local
    # Apoyada contra la prenda del torso (o la piel), 1 cm separada.
    torso = next((o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("shirt" in o.name or "tank" in o.name)), None)
    golpe = _superficie(torso).ray_cast(pecho, Vector((0, 1, 0)), 0.4)[0] if torso else None
    espalda = golpe.y if golpe else pecho.y + 0.1
    # Abajo llega al borde del pantalón, como en la foto de los dos. Pero
    # arriba no pasa de 4 cm sobre la articulación del hombro: Valentina tiene
    # 33 cm del hombro al cinturón contra 44 de Nicolás, y con la misma
    # mochila le tocaría la nuca; a ella le cuelga más abajo.
    pantalon = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "pants" in o.name)
    cintura = max((pantalon.matrix_world @ v.co).z for v in pantalon.data.vertices if abs(v.co.x) < 0.05)
    # Arriba, 2 cm debajo de la articulación del hombro: así, de espaldas, las
    # correas se ven subir por encima de la bolsa hasta el trapecio, como en
    # la foto de los dos. (A 4 cm sobre el hombro la bolsa las tapaba.) Abajo
    # no pasa de 12 cm bajo el borde del pantalón (que atrás sube sobre el
    # cinturón): a ella, con 33 cm del hombro al cinturón, la mochila entera
    # le queda en escala (un 93 %). (Con 6 cm quedaba al 83 % y terminaba
    # arriba del cinturón, más chica que en la foto de los dos.)
    arriba = hombro.z - 0.02
    escala = min(1.0, (arriba - cintura + 0.12) / alto)
    centro = Vector((0.0, espalda + 0.012 + fondo * escala / 2, arriba - alto * escala / 2))
    lona = (_material_pbr("lona_mochila", tono=propia["color_lona"], como="lona_mochila_" + cuerpo.name.lower())
            if "color_lona" in propia else _material_pbr("lona_mochila", tono=COLOR_LONA))
    cinta = (_material_pbr("cinta_nylon", tono=propia["color_cinta"], como="cinta_mochila_" + cuerpo.name.lower())
             if "color_cinta" in propia else _material_pbr("cinta_nylon", tono=COLOR_CINTA_MOCHILA, como="cinta_mochila"))
    metal = _material_pbr("metal_gastado", metal=True)
    # Manchas suaves: en la foto de los dos la lona es pareja y lo que se ve
    # son pliegues (con más manchas parecía fieltro).
    _gastado(lona, "lona_mochila", oscuro=0.93, claro=0.14)
    _gastado(cinta, "cinta_nylon", oscuro=0.9, claro=0.22, semilla=11)
    piezas = {"lona": bmesh.new(), "cinta": bmesh.new(), "metal": bmesh.new()}
    a2, f2 = ancho / 2, fondo / 2
    # La bolsa: redondeada, más llena abajo (el peso la vence hacia adelante)
    # y angosta arriba, donde la cierra la tapa.
    # Sin estrechar hacia abajo: la panza dejaba una cara mirando al piso, que
    # en el juego se veía como una franja negra sobre la base de cuero.
    _loft(piezas["lona"], [
        # Abajo, 1 cm más de panza: en la foto de los dos va cargada.
        (-alto / 2, 0, 0.016 * panza, a2 + 0.002 * panza, f2 + 0.014 * panza), (-alto / 2 + 0.04, 0, 0.018 * panza, a2 + 0.006 * panza, f2 + 0.02 * panza),
        (-alto / 2 + 0.14, 0, 0.018 * panza, a2 + 0.008 * panza, f2 + 0.022 * panza), (alto / 2 - 0.09, 0, 0.004 * panza, a2, f2 + 0.004 * panza),
        (alto / 2 - 0.03, 0, -0.004, a2 - 0.012, f2 - 0.008), (alto / 2, 0, -0.008, a2 - 0.03, f2 - 0.02),
    ], n=28, redondez=3.0)
    # Tapa: cubre la parte de arriba y baja un tercio por el frente. Separada
    # 7 mm y de 1 cm de espesor, para que su borde haga sombra (a 4 mm y 8 mm
    # no se distinguía de la bolsa).
    hasta_tapa = alto / 2 - alto * 0.36
    _tira(piezas["lona"], _camino_tapa(fondo, alto, hasta_tapa, 0.007, radio=0.035), ancho - 0.01, 0.01)
    # Dos bolsillos al frente, de lado a lado, cada uno con su tapa, como en la
    # foto de los dos (medidos desde abajo: el de arriba del 20 al 42 % con la
    # tapa del 39 al 47 %; el de abajo del 5 al 19 % con la tapa del 16 al 23 %).
    # (Antes había uno solo, chico, y una cinta horizontal: se veía una caja lisa.)
    frente = f2 + 0.022

    def altura(fraccion):
        return -alto / 2 + alto * fraccion

    # Hondos y redondeados, como llenos (de 2 cm y bisel de 5 mm el frente se
    # veía plano).
    for desde, hasta, tapa, hondo in ((0.2, 0.42, 0.47, 0.034), (0.05, 0.19, 0.23, 0.036)):
        _caja(piezas["lona"], Vector((0, frente + hondo / 2 - 0.004, altura((desde + hasta) / 2))), ancho * 0.84, alto * (hasta - desde), hondo, bisel=0.011)
        _tira(piezas["lona"], [Vector((0, frente + 0.002, altura(tapa))), Vector((0, frente + hondo + 0.004, altura(tapa))),
                               Vector((0, frente + hondo + 0.004, altura(tapa - 0.08)))], ancho * 0.86, 0.005)
    # Bolsillos laterales chatos y bajos, pegados a la bolsa, con tapa y un
    # botón (en la foto de los dos: del 14 al 50 % de la altura, unos 4 cm de
    # grueso). (Gordos y a media altura sobresalían como bultos redondos.)
    for lado in (-1, 1):
        x = lado * (a2 + 0.015)
        y = fondo * 0.05
        _caja(piezas["lona"], Vector((x - lado * 0.002, y, altura(0.32))), 0.036, alto * 0.36, fondo * 0.7, bisel=0.006)
        # Tapa del bolsillo: una placa arriba y otra que cuelga por afuera (una
        # caja sola de 5 x 3 cm se veía como un rollo).
        z_tapa = altura(0.5)
        _caja(piezas["lona"], Vector((x - lado * 0.001, y, z_tapa + 0.003)), 0.04, 0.007, fondo * 0.74, bisel=0.003)
        _caja(piezas["lona"], Vector((x + lado * 0.019, y, z_tapa - 0.026)), 0.006, 0.058, fondo * 0.74, bisel=0.003)
        _remache(piezas["metal"], Vector((x + lado * 0.023, y, z_tapa - 0.045)))
    # Las cintas y las hebillas van pegadas a la lona tal como llega al juego:
    # dos subdivisiones la achican en las esquinas. (Con un camino fijo 2 cm
    # afuera de la bolsa, las cintas se arqueaban despegadas por arriba de la
    # tapa y las hebillas flotaban.)
    temporal = bpy.data.objects.new("lona_temporal", bpy.data.meshes.new("lona_temporal"))
    copia = piezas["lona"].copy()
    for v in copia.verts:
        v.co = v.co * escala + centro
    copia.to_mesh(temporal.data)
    bpy.context.scene.collection.objects.link(temporal)
    superficie = _superficie(temporal, 2)
    bpy.data.objects.remove(temporal)

    def pegar(p, separacion):
        # La superficie está en escala; los caminos, en medidas de la ficha.
        lugar, normal, _, _ = superficie.find_nearest(p * escala + centro)
        if normal.dot(lugar - centro) < 0:
            normal = -normal
        return (lugar + normal * separacion - centro) / escala

    def cada(camino, paso=0.012):
        """El camino con un punto cada "paso" (para que siga la panza de la bolsa)."""
        puntos = [camino[0]]
        for a, b in zip(camino, camino[1:]):
            n = max(1, int((b - a).length / paso))
            puntos += [a.lerp(b, (i + 1) / n) for i in range(n)]
        return puntos

    # Ribete en el borde de la tapa (abajo y a los costados del frente), de la
    # misma lona: en la foto de los dos el borde gastado se ve más claro (de
    # cinta oscura no se parecía).
    ribete = []
    for lado in (-1, 1):
        borde = [p + Vector((lado * (ancho - 0.01) / 2, 0, 0)) for p in _camino_tapa(fondo, alto, hasta_tapa, 0.012, radio=0.035)]
        ribete.append([pegar(p, 0.003) for p in cada(borde[1:], 0.015)])
    _tubo(piezas["lona"], list(reversed(ribete[0])) + [pegar(Vector((x, f2 + 0.02, hasta_tapa)), 0.003) for x in np.linspace(-(ancho - 0.01) / 2 + 0.01, (ancho - 0.01) / 2 - 0.01, 15)] + ribete[1], 0.004, n=6, referencia=Vector((1, 1, 1)).normalized())
    # Parche de cuero en rombo en el medio de la tapa, con un remache (el
    # emblema de la foto de los dos, al 60 % de la tapa).
    piezas["cuero"] = bmesh.new()
    lugar = pegar(Vector((0, f2 + 0.03, alto / 2 - alto * 0.22)), 0.004)
    antes = set(piezas["cuero"].verts)
    _caja(piezas["cuero"], Vector(), 0.034, 0.034, 0.003, bisel=0.002)
    bmesh.ops.transform(piezas["cuero"], matrix=Matrix.Translation(lugar) @ Matrix.Rotation(np.pi / 4, 4, "Y"),
                        verts=[v for v in piezas["cuero"].verts if v not in antes])
    _remache(piezas["metal"], lugar + Vector((0, 0.003, 0)))
    # Cintas verticales sobre la tapa y el bolsillo, con dos hebillas cada una
    # (como en la ficha: justo debajo de la tapa y arriba de la cinta horizontal)
    # y un remache donde la cinta se cose arriba.
    # Van por toda la mochila: de la espalda, por arriba y el frente hasta
    # abajo, y doblan por debajo. El camino va 6 cm afuera, así lo más cercano
    # es la cara de afuera. (A 2 cm quedaba dentro del bolsillo frontal y la
    # cinta se pegaba a la bolsa por debajo de él: se cortaba en la cinta
    # horizontal.)
    for x in (-ancho * 0.24, ancho * 0.24):
        # (8 cm afuera: los bolsillos ahora sobresalen 5 cm.)
        camino = _camino_tapa(fondo, alto, -alto / 2 - 0.02, 0.08, radio=0.06)
        camino += [Vector((0, f2 - 0.03, -alto / 2 - 0.06)), Vector((0, 0, -alto / 2 - 0.06))]
        camino = [p + Vector((x, 0, 0)) for p in camino]
        _tira(piezas["cinta"], [pegar(p, 0.005) for p in cada(camino)], propia.get("ancho_cinta", 0.03), 0.004)
        # Tres hebillas por cinta, más grandes: bajo el borde de la tapa y
        # sobre cada bolsillo, como en la foto de los dos (con dos de 38 x 34 mm
        # casi no se veían).
        for z in (hasta_tapa - 0.02, altura(0.36), altura(0.14)):
            _hebilla(piezas["metal"], pegar(Vector((x, f2 + 0.08, z)), 0.012), 0.044, 0.04, grosor=0.006, barra=0.006)
        _remache(piezas["metal"], pegar(Vector((x, 0, alto / 2 + 0.05)), 0.01))
        # Remaches donde la cinta cruza el borde de la tapa y la tapa del
        # bolsillo de arriba (en la foto de los dos tiene varios).
        for z in (hasta_tapa + 0.012, altura(0.45)):
            _remache(piezas["metal"], pegar(Vector((x, f2 + 0.08, z)), 0.01))
    # Una cinta con hebilla cerrando cada bolsillo lateral, por la cara de
    # afuera: de espaldas y de tres cuartos se ven más correas, como en la foto.
    for lado in (-1, 1):
        y = fondo * 0.05
        camino = [pegar(Vector((lado * (a2 + 0.09), y, z)), 0.004) for z in np.linspace(altura(0.53), altura(0.12), 14)]
        bordes = [(piezas["cinta"].verts.new(p - Vector((0, 0.011, 0))), piezas["cinta"].verts.new(p + Vector((0, 0.011, 0)))) for p in camino]
        caras = [piezas["cinta"].faces.new((a, b, d, c)) for (a, b), (c, d) in zip(bordes, bordes[1:])]
        bmesh.ops.recalc_face_normals(piezas["cinta"], faces=caras)
        bmesh.ops.solidify(piezas["cinta"], geom=caras, thickness=0.004)
        lugar = pegar(Vector((lado * (a2 + 0.09), y, altura(0.3))), 0.01)
        antes = set(piezas["metal"].verts)
        _hebilla(piezas["metal"], Vector(), 0.032, 0.03, grosor=0.005, barra=0.005)
        bmesh.ops.transform(piezas["metal"], matrix=Matrix.Translation(lugar) @ Matrix.Rotation(-lado * np.pi / 2, 4, "Z"),
                            verts=[v for v in piezas["metal"].verts if v not in antes])
    # Manija de cuero arriba, de lado a lado (14 cm), como en la foto de los
    # dos. (La de cinta iba de adelante hacia atrás y casi no se veía.)
    manija = [Vector((0.065 * t, 0, alto / 2 + 0.045 * np.sqrt(max(0.0, 1 - t * t)))) for t in np.linspace(-1, 1, 13)]
    manija[0], manija[-1] = pegar(manija[0], 0.004), pegar(manija[-1], 0.004)
    _tubo(piezas["cuero"], manija, 0.007, n=8, referencia=Vector((0, 1, 0)))
    for nombre, bm in piezas.items():
        material = {"lona": lona, "cinta": cinta, "metal": metal, "cuero": _material_pbr("cuero_cinturon")}[nombre]
        for v in bm.verts:
            v.co = v.co * escala + centro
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
            # Pliegues anchos y suaves encima, como la lona cargada de la foto
            # de los dos (con las arrugas chicas sola se veía lisa o moteada).
            pliegues = bpy.data.textures.new("pliegues_mochila_" + cuerpo.name.lower(), "CLOUDS")
            pliegues.noise_scale = 0.09
            pliegues.noise_depth = 1
            plegar = objeto.modifiers.new("Pliegues", "DISPLACE")
            plegar.texture = pliegues
            plegar.texture_coords = "LOCAL"
            plegar.strength = 0.012
            plegar.mid_level = 0.5
            objeto.modifiers.move(len(objeto.modifiers) - 1, 1)
            # Subdividida acá y con las UV proyectadas sobre las caras finales.
            # (Subdividida al exportar, cada esquina redondeada heredaba la
            # proyección de su cara biselada, casi paralela a la superficie
            # curva, y la textura salía estirada en rayos.)
            sub = objeto.modifiers.new("Redondear", "SUBSURF")
            sub.levels = sub.render_levels = 2
            objeto.modifiers.move(len(objeto.modifiers) - 1, 2)
            with bpy.context.temp_override(object=objeto, active_object=objeto):
                for modificador in ("Arrugas", "Pliegues", "Redondear"):
                    bpy.ops.object.modifier_apply(modifier=modificador)
            bm = bmesh.new()
            bm.from_mesh(objeto.data)
            uv = bm.loops.layers.uv.verify()
            for cara in bm.faces:
                eje = max(range(3), key=lambda i: abs(cara.normal[i]))
                a, b = [i for i in range(3) if i != eje]
                for bucle in cara.loops:
                    # Baldosa de 15 cm: con 30, la trama se veía de arpillera.
                    bucle[uv].uv = (bucle.vert.co[a] / 0.15, bucle.vert.co[b] / 0.15)
            bm.to_mesh(objeto.data)
            bm.free()


def _cordones(cuerpo, separacion=0.016, paso=0.022, color=(0.42, 0.33, 0.2)):
    """Borcegos con cordones (como en la referencia): ojalillos de bronce a los
    dos lados del frente de la caña y el cordón cruzado en X entre ellos. Los
    pesos del esqueleto se copian de la bota, así se doblan con el tobillo."""
    # Un material por color: _material_liso reusa por nombre, y en la escena
    # puede estar el otro personaje con el suyo.
    nombre_cordon = "cordon" if tuple(color) == (0.42, 0.33, 0.2) else "cordon_oscuro"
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
        ("cordones", cordon, _material_liso(nombre_cordon, color, 0.85)),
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


def _sin_brazos(objeto, debajo_de=None):
    """Las correas de la mochila heredan de la prenda pesos del brazo y del
    cuello: el brazo arrastraba el tramo de debajo de la axila (se cruzaba por
    delante del brazo) y girar la cabeza torcía la cinta sobre el trapecio. Ese
    peso pasa a la clavícula de su lado y al pecho. Con "debajo_de" (una
    altura), el del brazo pasa solo debajo de ella: arriba, sobre el pectoral,
    la camisa sí sigue al brazo, y sin ese peso en la pose Idle la camisa
    tapaba la correa."""
    if debajo_de is None:
        _pasar_pesos(objeto, {"upperarm_l": "clavicle_l", "upperarm_r": "clavicle_r", "neck_01": "spine_03"})
        return
    _pasar_pesos(objeto, {"neck_01": "spine_03"})
    grupos = objeto.vertex_groups
    for origen, destino in (("upperarm_l", "clavicle_l"), ("upperarm_r", "clavicle_r")):
        if origen not in grupos:
            continue
        de, a = grupos[origen], grupos.get(destino) or grupos.new(name=destino)
        # Pasa de a poco en 8 cm (con un corte de golpe, en la pose Idle la
        # correa se doblaba en punta a esa altura).
        for v in objeto.data.vertices:
            pasa = min(1.0, max(0.0, (debajo_de + 0.04 - (objeto.matrix_world @ v.co).z) / 0.08))
            peso = next((g.weight for g in v.groups if g.group == de.index), 0.0)
            if peso > 0 and pasa > 0:
                a.add([v.index], peso * pasa, "ADD")
                de.add([v.index], peso * (1 - pasa), "REPLACE")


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


def _cada_tanto(camino, paso):
    """El mismo camino con un punto cada "paso" metros."""
    puntos = [camino[0]]
    for a, b in zip(camino, camino[1:]):
        n = max(1, int(round((b - a).length / paso)))
        puntos += [a.lerp(b, (k + 1) / n) for k in range(n)]
    return puntos


def _correas_mochila(cuerpo, separacion=0.105, largo=0.3):
    """Las correas de la mochila: desde arriba del hombro bajan por el pecho,
    apoyadas sobre la remera (o la piel), y abajo doblan por el costado hacia
    la espalda (por debajo del brazo), donde se engancha la mochila. Llevan una
    hebilla a la altura del pecho y se doblan con la prenda del torso."""
    torso = next(o for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and ("shirt" in o.name or "tank" in o.name))
    esqueleto = cuerpo.find_armature()
    cuello = (esqueleto.matrix_world @ esqueleto.data.bones["neck_01"].head_local).z
    puntos = [torso.matrix_world @ v.co for v in torso.data.vertices] + [p for p in _posiciones(cuerpo) if p.z < cuello]
    # La tela incluye los bolsillos del pecho de la camisa (con la camisa
    # sola, en Nicolás los bolsillos atravesaban la correa).
    telas = [_superficie(torso)] + [_superficie(o, 2) for o in bpy.data.objects if o.name.startswith(cuerpo.name + ".") and "bolsillos_pecho" in o.name]
    piel = _arbol_de_la_piel(cuerpo)

    def apoyar(p, separacion=0.004):
        """El punto de la tela (o de la piel, donde no hay tela encima) más
        cercano a p, "separacion" afuera, y la normal hacia afuera. La tela
        gana si no está mucho más lejos que la piel: debajo de la axila, la
        piel más cercana puede ser la del brazo."""
        lugar, normal, _, distancia = piel.find_nearest(p)
        # Solo la prenda: los bolsillos se salvan después, levantando la
        # correa (apoyada en las cajas de los bolsillos, sus bordes la
        # retorcían en pedazos).
        sobre_tela = telas[0].find_nearest(p)
        # Debajo del ruedo, la piel: lo más cercano de la tela era el borde del
        # ruedo, y en Valentina (musculosa corta) la vuelta hacia la mochila
        # corría pegada al ruedo y bajaba de golpe 5 cm hasta la bolsa.
        debajo_del_ruedo = sobre_tela[0] is not None and sobre_tela[0].z - p.z > 0.008 and distancia < sobre_tela[3]
        if sobre_tela[0] is not None and sobre_tela[3] < distancia + 0.025 and not debajo_del_ruedo:
            lugar, normal = sobre_tela[0], sobre_tela[1]
        if normal.dot(p - lugar) < 0:
            normal = -normal
        return lugar + normal * separacion, normal

    bm = bmesh.new()
    hebillas = bmesh.new()
    # "separacion" puede ser (arriba, abajo): la correa baja en diagonal, de
    # cerca del cuello hacia el costado del torso (como la de Valentina en la
    # referencia, que pasa por fuera del busto).
    sep_arriba, sep_abajo = separacion if isinstance(separacion, tuple) else (separacion, separacion)
    # Cuánto pasa la correa sobre la prenda del torso (metros): en el pecho y
    # por encima del hombro. (En Valentina, con 4 mm y 1,2 cm, en la pose Idle
    # la musculosa la atravesaba en dientes y le tapaba el hombro.)
    holgura_tela, holgura_hombro = PERSONAJES[cuerpo.name.lower()].get("holgura_correas", (0.004, 0.012))
    # Medio ancho de la cinta (metros).
    medio_ancho = PERSONAJES[cuerpo.name.lower()].get("ancho_correas", 0.02)
    # Los pares de vértices (borde de un lado, del otro) de cada correa, en orden.
    pares_por_correa = []
    for lado in (1, -1):
        x0 = sep_arriba * lado
        franja = [p for p in puntos if abs(p.x - x0) < 0.012]
        arriba = max(p.z for p in franja)
        camino = []
        # Por delante, de arriba hacia abajo: lo más adelante (-y) de cada altura.
        for z in np.arange(arriba - 0.03, arriba - 0.03 - largo, -0.02):
            xz = lado * (sep_arriba + (sep_abajo - sep_arriba) * (arriba - 0.03 - z) / largo)
            capa = [p for p in puntos if abs(p.x - xz) < 0.012 and abs(p.z - z) < 0.012]
            if capa:
                camino.append(Vector((xz, min(p.y for p in capa) - 0.006, z)))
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
                # A 1,2 cm: con 6 mm la musculosa atravesaba la correa en el
                # hombro y se veían manchas oscuras.
                hombro.append(Vector((x0, y, max(p.z for p in capa) + holgura_hombro)))
        if len(hombro) > 2:
            curva = np.polyfit([p.y for p in hombro], [p.z for p in hombro], 2)
            for p in hombro:
                p.z = float(np.polyval(curva, p.y))
        n_hombro = len(hombro)
        camino += hombro
        pecho = camino[2 + len(vuelta):len(camino) - n_hombro]
        medio = pecho[len(pecho) // 2].copy()
        # Dónde empieza el pecho (abajo): más adelante el camino se vuelve a
        # muestrear cada centímetro y los índices cambian.
        comienzo_pecho = pecho[0].copy()
        # Detrás del hombro baja hasta arriba de la mochila, como en la foto
        # de los dos, donde de espaldas se ven subir por encima de la bolsa.
        # (Terminaba en el aire detrás del hombro y de espaldas no se veía.)
        arriba = Vector((lado * 0.1, min(p.y for p in caja) + 0.02, max(p.z for p in caja) - 0.05))
        camino += [(camino[-1] + arriba) / 2, arriba]
        # Sin esquinas: donde la cinta pasa del pecho a la vuelta por el costado
        # quedaba un codo en ángulo recto.
        # ("suavizar_correas" pasadas; en Valentina, con la correa en diagonal
        # por el costado del busto, con 4 la curva era tan cerrada que el borde
        # de adentro de la cinta se doblaba sobre sí mismo y se veía roto.)
        for _ in range(PERSONAJES[cuerpo.name.lower()].get("suavizar_correas", 4)):
            camino = [camino[0]] + [(camino[i - 1] + camino[i] * 2 + camino[i + 1]) / 4 for i in range(1, len(camino) - 1)] + [camino[-1]]
        # Apoyada sobre el cuerpo: un punto cada centímetro, llevado a la tela o
        # a la piel (4 mm afuera) y suavizado, tres veces. Los dos primeros y
        # el último (los enganches en la mochila) quedan donde están. (Tirante por lo más
        # adelantado del pecho, en ella flotaba varios centímetros delante.)
        camino = camino[:2] + _cada_tanto(camino[2:], 0.01)
        normales = [None] * len(camino)
        # En la vuelta por el costado (antes del pecho), más separada: pegada a
        # 4 mm, en la pose Idle la musculosa la atravesaba y se veía en pedazos
        # debajo del busto.
        k_pecho = min(range(len(camino)), key=lambda k: (camino[k] - comienzo_pecho).length)
        holgura_vuelta = PERSONAJES[cuerpo.name.lower()].get("holgura_vuelta", 0.004)
        for vuelta_apoyo in range(3):
            for i in range(2, len(camino) - 1):
                # En rampa a lo largo de 8 cm después de la vuelta (de golpe, la
                # musculosa asomaba por la correa en la esquina).
                t = min(max((i - k_pecho) / 8.0, 0.0), 1.0)
                camino[i], normales[i] = apoyar(camino[i], holgura_vuelta + (0.004 - holgura_vuelta) * t)
            if vuelta_apoyo < 2:
                camino = camino[:3] + [(camino[i - 1] + camino[i] * 2 + camino[i + 1]) / 4 for i in range(3, len(camino) - 1)] + [camino[-1]]
        # Normales hacia afuera del torso: las que apuntan claro hacia adentro
        # (respecto del pecho, spine_03) se dan vuelta. Solo con la regla de
        # abajo, si la primera quedaba hacia adentro quedaban todas, y en
        # Valentina una correa entera se apoyó por debajo de la musculosa.
        torso_centro = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
        for i in range(2, len(camino) - 1):
            hacia = (camino[i] - torso_centro).normalized()
            if normales[i] is not None and normales[i].dot(hacia) < -0.3:
                normales[i] = -normales[i]
        # Normales parejas a lo largo: una sola dada vuelta (en el borde de un
        # pliegue de la camisa) cruzaba la cinta sobre sí misma en una punta.
        for i in range(3, len(camino) - 1):
            if normales[i].dot(normales[i - 1]) < 0:
                normales[i] = -normales[i]
        # Y suavizadas a lo largo: en la vuelta por el costado saltaban entre la
        # tela y la piel del brazo, y el ancho de la cinta iba y venía en zigzag.
        for _ in range(PERSONAJES[cuerpo.name.lower()].get("suavizar_normales_correas", 0)):
            normales = normales[:3] + [(normales[i - 1] + normales[i] * 2 + normales[i + 1]).normalized() for i in range(3, len(camino) - 2)] + normales[len(camino) - 2:]
        # Por encima de los bolsillos del pecho: lo que sobresalen bajo el
        # centro y los dos bordes de la correa, más 6 mm, y en rampa suave a
        # lo largo (los bolsillos pasaban por delante de la correa).
        indice_pecho = min(range(len(camino)), key=lambda k: (camino[k] - comienzo_pecho).length)
        alzar = [0.0] * len(camino)
        for i in range(2, len(camino) - 1):
            normal = normales[i]
            costado = (camino[i + 1] - camino[i - 1]).cross(normal).normalized()
            for corrido in (-0.02, -0.01, 0.0, 0.01, 0.02):
                base = camino[i] + costado * corrido
                # También la prenda del torso, en los bordes de la cinta: plana
                # sobre el busto más grande de Valentina, la musculosa asomaba
                # por los dos bordes y se veían dentados.
                for k, bolsillo in enumerate(telas):
                    if k == 0 and i < indice_pecho:
                        # No en la vuelta bajo la axila: levantada ahí se
                        # despegaba del costado en pedazos.
                        continue
                    # Desde afuera hacia adentro: lo primero es la cara de adelante.
                    golpe = bolsillo.ray_cast(base + normal * 0.05, -normal, 0.06)[0]
                    if golpe is not None:
                        alzar[i] = max(alzar[i], (golpe - base).dot(normal) + (0.006 if k else holgura_tela))
        # Rampa de unos 6 cm a cada lado (con 3, al bajar del bolsillo quedaba
        # un pliegue en punta).
        alzar = [max(alzar[max(0, i - 4):i + 5]) for i in range(len(alzar))]
        for _ in range(3):
            alzar = [sum(alzar[max(0, i - 3):i + 4]) / len(alzar[max(0, i - 3):i + 4]) for i in range(len(alzar))]
        for i in range(2, len(camino) - 1):
            camino[i] = camino[i] + normales[i] * alzar[i]
        # Cinta de 4 cm, plana sobre el cuerpo: el ancho va de costado respecto
        # del avance y de la normal de la superficie. La punta del hombro es
        # redonda (cortada en recto se veía una esquina dura).
        largo_total, hasta_la_punta = 0.0, [0.0] * len(camino)
        for i in range(len(camino) - 2, -1, -1):
            largo_total += (camino[i + 1] - camino[i]).length
            hasta_la_punta[i] = largo_total
        # Con "correas_cortas" la cinta termina adelante, debajo del busto, con
        # la punta redonda: la vuelta bajo la axila hacia la mochila seguía al
        # brazo en la pose Idle y se veía rota, en pedazos.
        # (4 cm más arriba que el comienzo del pecho: ahí la curva venía
        # suavizada con la vuelta y la punta doblaba hacia el costado. El
        # camino tiene un punto por centímetro.)
        inicio = indice_pecho + 4 if PERSONAJES[cuerpo.name.lower()].get("correas_cortas") else 0
        desde_el_inicio = [0.0] * len(camino)
        for i in range(inicio + 1, len(camino)):
            desde_el_inicio[i] = desde_el_inicio[i - 1] + (camino[i] - camino[i - 1]).length
        bordes = []
        for i, p in enumerate(camino):
            if i < inicio:
                continue
            # (Con el punto de antes del corte la punta salía torcida, como una lengüeta.)
            avance = (camino[min(i + 1, len(camino) - 1)] - camino[max(i - 1, inicio)]).normalized()
            afuera = normales[i] or Vector((p.x - centro.x, p.y - centro.y, 0)).normalized()
            redondeo = np.sqrt(max(0.06, 1 - ((0.02 - hasta_la_punta[i]) / 0.02) ** 2)) if hasta_la_punta[i] < 0.02 else 1.0
            if inicio and desde_el_inicio[i] < 0.02:
                redondeo = min(redondeo, np.sqrt(max(0.06, 1 - ((0.02 - desde_el_inicio[i]) / 0.02) ** 2)))
            ancho = avance.cross(afuera).normalized() * medio_ancho * redondeo
            bordes.append((bm.verts.new(p - ancho), bm.verts.new(p + ancho)))
        for (a, b), (c, d) in zip(bordes, bordes[1:]):
            bm.faces.new((a, b, d, c))
        pares_por_correa.append(bordes)
        # Hebilla a mitad del pecho, de plano sobre la cinta (una caja recta
        # sobresalía con las esquinas al aire donde el pecho se inclina).
        i = min(range(2, len(camino)), key=lambda k: (camino[k] - medio).length)
        normal = normales[i]
        avance = (camino[min(i + 1, len(camino) - 1)] - camino[i - 1])
        avance = (avance - normal * avance.dot(normal)).normalized()
        giro = Matrix((avance.cross(normal), normal, avance)).transposed().to_4x4()
        antes = set(hebillas.verts)
        # Chica, como en la referencia (de 4,8 x 3 cm parecía un parche).
        _caja(hebillas, Vector(), 0.034, 0.022, 0.004, bisel=0.0015)
        bmesh.ops.transform(hebillas, matrix=Matrix.Translation(camino[i] + normal * 0.006) @ giro, verts=[v for v in hebillas.verts if v not in antes])
    # Adelante, siempre por fuera de la prenda del torso: un rayo horizontal
    # desde afuera hacia el eje del cuerpo; si pega en la tela antes que en
    # la correa, la correa (y su hebilla) sale hasta la tela más la holgura.
    # (En Valentina, con el busto grande, la correa de su izquierda quedaba
    # 2 cm por debajo de la musculosa y no se veía.)
    eje_torso = esqueleto.matrix_world @ esqueleto.data.bones["spine_03"].head_local
    def cuanto_sale(p):
        """(dirección hacia afuera, metros que hay que sacar p) o None."""
        afuera = Vector((p.x - eje_torso.x, p.y - eje_torso.y, 0.0))
        if p.y > eje_torso.y - 0.03 or afuera.length < 0.02:
            return None
        afuera.normalize()
        golpe = telas[0].ray_cast(p + afuera * 0.08, -afuera, 0.08)[0]
        falta = (golpe - p).dot(afuera) + holgura_tela if golpe is not None else 0.0
        return (afuera, falta) if falta > 0 else None

    # Por tramo entero (los dos bordes juntos) y en rampa a lo largo: movido
    # cada vértice por su cuenta, un borde salía más que el otro y la cinta se
    # veía doblada, de dos tonos y con los bordes rotos.
    for bordes in pares_por_correa:
        salidas = []
        for a, b in bordes:
            s = [x for x in (cuanto_sale(a.co), cuanto_sale(b.co)) if x]
            if s:
                direccion = sum((x[0] for x in s), start=Vector()).normalized()
                salidas.append((direccion, max(x[1] for x in s)))
            else:
                salidas.append((None, 0.0))
        faltas = [x[1] for x in salidas]
        faltas = [max(faltas[max(0, i - 2):i + 3]) for i in range(len(faltas))]
        for _ in range(2):
            faltas = [sum(faltas[max(0, i - 2):i + 3]) / len(faltas[max(0, i - 2):i + 3]) for i in range(len(faltas))]
        for i, (a, b) in enumerate(bordes):
            if faltas[i] <= 0:
                continue
            # La dirección del tramo más cercano que la tenga.
            direccion = next((salidas[j][0] for j in sorted(range(len(salidas)), key=lambda j: abs(j - i)) if salidas[j][0] is not None), None)
            if direccion is not None:
                a.co = a.co + direccion * faltas[i]
                b.co = b.co + direccion * faltas[i]
    # Las hebillas, enteras (por vértice se aplastaban contra la tela).
    hebillas.verts.ensure_lookup_table()
    vistos = set()
    for v in hebillas.verts:
        if v.index in vistos:
            continue
        isla, pila = [], [v]
        while pila:
            w = pila.pop()
            if w.index in vistos:
                continue
            vistos.add(w.index)
            isla.append(w)
            pila.extend(e.other_vert(w) for e in w.link_edges)
        salidas = [s for s in (cuanto_sale(w.co) for w in isla) if s]
        if salidas:
            direccion, falta = max(salidas, key=lambda s: s[1])
            for w in isla:
                w.co = w.co + direccion * (falta + 0.003)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.004)
    # El peso del brazo pasa a la clavícula solo debajo de la axila (ver _sin_brazos).
    axila = (esqueleto.matrix_world @ esqueleto.data.bones["upperarm_l"].head_local).z - 0.1
    _sin_brazos(_copiar_pesos(_pieza(cuerpo, "hebillas_mochila", hebillas, "spine_03", _material_pbr("metal_gastado", metal=True), 0.1), torso), axila)
    if PERSONAJES[cuerpo.name.lower()].get("correas_cuero"):
        tono = PERSONAJES[cuerpo.name.lower()].get("tono_correas")
        material = _material_pbr("cuero_cinturon", tono=tono, como="cuero_correas_oscuro") if tono else _material_pbr("cuero_cinturon")
    else:
        # La misma cinta gris carbón de la mochila (con el tono claro sobre la
        # textura verdosa, las correas de ella se veían verde oliva).
        material = _material_pbr("cinta_nylon", tono=COLOR_CINTA_MOCHILA, como="cinta_mochila")
    _sin_brazos(_copiar_pesos(_pieza(cuerpo, "correas_mochila", bm, "spine_03", material, 0.2), torso), axila)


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
