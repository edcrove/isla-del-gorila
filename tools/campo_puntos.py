"""Campo de desplazamiento suave para deformar una cabeza hacia puntos de referencia (solo numpy). Lo usa
blender_mpfb._deformar_por_puntos con el campo guardado en tools/datos/<quien>_campo_puntos.json. El campo se
calcula y se mide con los scripts de .medir/puntos/ (este archivo es una copia de .medir/puntos/campo.py).

Un campo es una lista de niveles que se aplican uno tras otro. Cada nivel: centros C (m, 3), coeficientes A (m, 3)
y un radio s. El desplazamiento de un punto x es la suma de gaussianas de radio s centradas en cada centro y en su
espejo respecto del plano x = 0 (con el coeficiente espejado), así la cabeza queda simétrica. Se multiplica por
una máscara que vale 0 debajo de z0 y 1 encima de z1, medidos sobre un eje inclinado (el cuerpo no se mueve).
Los grupos rígidos son pares (vértices que se mueven enteros, vértices de muestra): cada globo del ojo se mueve
con el promedio del desplazamiento del borde de sus párpados, para que no asome ni se hunda.
"""
import numpy as np

ESPEJO = np.array((-1.0, 1.0, 1.0))


def altura(X, incl=0.0):
    """Altura medida sobre un eje inclinado "incl" grados hacia adelante (la cara mira a -Y): así el mentón, que
    cuelga por delante del cuello, queda "más alto" que la nuca y que la base del cuello."""
    r = np.radians(incl); return X[:, 2] * np.cos(r) - X[:, 1] * np.sin(r)


def mascara(X, z0, z1, incl=0.0):
    t = np.clip((altura(X, incl) - z0) / (z1 - z0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def bases(X, C, s, z0, z1, rigidos=(), incl=0.0, con_mascara=True):
    """Matrices (n, m): peso de cada centro, y de su espejo, en cada punto de X (con máscara y grupos rígidos)."""
    def g(Cc):
        d2 = ((X[:, None, :] - Cc[None, :, :]) ** 2).sum(-1)
        return np.exp(-d2 / (2 * s * s))
    m = mascara(X, z0, z1, incl)[:, None] if con_mascara else 1.0
    F, G = g(C) * m, g(C * ESPEJO) * m
    for mover, muestra in rigidos:
        F[mover] = F[muestra].mean(0); G[mover] = G[muestra].mean(0)
    return F, G


def desplazar(X, nivel, rigidos=()):
    C, A = np.array(nivel["C"], float), np.array(nivel["A"], float)
    D = np.zeros_like(X)
    for i in range(0, len(X), 4000):                      # por tandas, para no armar una matriz enorme
        ii = np.arange(i, min(i + 4000, len(X)))
        d2 = ((X[ii, None, :] - C[None]) ** 2).sum(-1); d2m = ((X[ii, None, :] - (C * ESPEJO)[None]) ** 2).sum(-1)
        s2 = 2 * nivel["s"] ** 2
        D[ii] = np.exp(-d2 / s2) @ A + np.exp(-d2m / s2) @ (A * ESPEJO)
    D *= mascara(X, nivel["z0"], nivel["z1"], nivel.get("incl", 0.0))[:, None]
    for mover, muestra in rigidos:
        D[mover] = D[muestra].mean(0)
    return D


def _suave(t):
    t = np.clip(t, 0.0, 1.0); return t * t * (3 - 2 * t)


def tallar_mandibula(X, nv, aristas=None):
    """Nivel de tipo "mandibula": mete hacia la línea media (solo de costado, sin subir ni bajar la piel) lo que
    sobra respecto de la línea de la mandíbula de la referencia. Coordenadas normalizadas con O y E del nivel:
    costado x, profundidad z (+ adelante), altura y (+ abajo). La línea da, para cada profundidad, el medio ancho
    y la altura del borde. Por encima de la línea (hasta "b" de alto) la cara se afina hacia ese ancho; por debajo,
    la piel retrocede con "pendiente" hasta el ancho del cuello a esa profundidad. Donde el cuello es tan ancho
    como la mandíbula no cambia nada."""
    O = np.array(nv["O"]); E = nv["E"]
    x = np.abs(X[:, 0] - O[0]) / E; z = -(X[:, 1] - O[1]) / E; y = -(X[:, 2] - O[2]) / E
    zl = -np.array(nv["linea_z"]); xl = np.interp(-z, zl, nv["linea_x"]); yl = np.interp(-z, zl, nv["linea_y"])
    xc = np.interp(-z, -np.array(nv["cuello_z"]), nv["cuello_x"])
    xt = np.maximum(xl, xc); s = y - yl
    xb = np.interp(-z, -np.array(nv["borde_z"]), nv["borde_x"])           # medio ancho de la cara del modelo a esa profundidad
    b = np.interp(-z, [zl[0], zl[-1]], [nv["b_adelante"], nv["b_atras"]])
    # límite de ancho a cada altura: por encima de la línea baja de a poco desde el ancho actual hasta el de la línea;
    # por debajo retrocede con "pendiente" hasta el piso (el ancho del cuello, o una fracción del de la línea)
    lim = np.where(s <= 0, xb - _suave(1 + s / b) * np.maximum(0.0, xb - xt), np.maximum(xt - nv["pendiente"] * s, np.maximum(xc, nv["piso"] * xt)))
    # la franja de afuera (de "k" veces el límite hasta el ancho actual) se comprime hasta el límite: nada se amontona
    x0 = nv["k"] * lim; c = np.clip((lim - x0) / np.maximum(xb - x0, 1e-6), 0.0, 1.0)
    xn = np.where((x > x0) & (xb > lim), np.minimum(x, x0 + (x - x0) * c), x)
    g = _suave((z - nv["z_atras"][0]) / (nv["z_atras"][1] - nv["z_atras"][0])) * (1 - _suave((y - nv["y_abajo"][0]) / (nv["y_abajo"][1] - nv["y_abajo"][0])))
    if "z_adelante" in nv: g = g * (1 - _suave((z - nv["z_adelante"][0]) / (nv["z_adelante"][1] - nv["z_adelante"][0])))      # el mentón no se toca
    dx = (xn - x) * g * nv.get("fuerza", 1.0)
    if aristas is not None:
        toca = np.nonzero(np.abs(dx) > 0)[0]
        if len(toca):
            a = aristas[np.isin(aristas[:, 0], toca) | np.isin(aristas[:, 1], toca)]
            for _ in range(int(nv.get("suavizar", 0))):
                suma = np.zeros(len(X)); cuenta = np.zeros(len(X))
                np.add.at(suma, a[:, 0], dx[a[:, 1]]); np.add.at(suma, a[:, 1], dx[a[:, 0]]); np.add.at(cuenta, a[:, 0], 1); np.add.at(cuenta, a[:, 1], 1)
                dx = np.where(cuenta > 0, 0.5 * dx + 0.5 * suma / np.maximum(cuenta, 1), dx)
    dx = np.maximum(dx, -0.5 * x)                         # nunca más de la mitad del camino a la línea media (si no, el suavizado cruza piel de lado)
    D = np.zeros_like(X); D[:, 0] = dx * E * np.sign(X[:, 0] - O[0])
    return D


def tallar_perfil(X, nv):
    """Nivel de tipo "perfil": mueve la piel hacia adelante o atrás lo que le falta a la curva del perfil a cada
    altura ("h", "falta", normalizados), con todo el peso en la línea media y cayendo hacia los costados con un ancho
    que depende de la altura ("ancho_h", "ancho"); no toca lo que está más atrás que "fondo"."""
    O = np.array(nv["O"]); E = nv["E"]
    x = np.abs(X[:, 0] - O[0]) / E; z = -(X[:, 1] - O[1]) / E; y = -(X[:, 2] - O[2]) / E
    f = np.interp(y, nv["h"], nv["falta"], left=0.0, right=0.0); a = np.interp(y, nv["ancho_h"], nv["ancho"])
    w = np.exp(-x * x / (2 * a * a)) * _suave((z + nv["fondo"]) / 0.15)
    D = np.zeros_like(X); D[:, 1] = -f * w * E * nv.get("fuerza", 1.0)
    return D


def _suavizar(D, aristas, veces):
    """Promedia el desplazamiento de cada vértice con el de sus vecinos, en la zona que se mueve y su borde."""
    toca = np.nonzero(np.abs(D).max(1) > 0)[0]
    if aristas is None or not len(toca) or veces <= 0: return D
    a = aristas[np.isin(aristas[:, 0], toca) | np.isin(aristas[:, 1], toca)]
    cuenta = np.zeros(len(D)); np.add.at(cuenta, a[:, 0], 1); np.add.at(cuenta, a[:, 1], 1)
    for _ in range(int(veces)):
        suma = np.zeros_like(D); np.add.at(suma, a[:, 0], D[a[:, 1]]); np.add.at(suma, a[:, 1], D[a[:, 0]])
        D = np.where(cuenta[:, None] > 0, 0.5 * D + 0.5 * suma / np.maximum(cuenta, 1)[:, None], D)
    return D


def tallar_contorno(X, nv, piel=None, aristas=None):
    """Nivel de tipo "contorno": a cada altura mueve hacia afuera (o adentro) la piel que forma el borde de la
    figura vista desde "az" grados (0 = frente), lo que le falta ("h", "falta", normalizados). Pesa más lo que está
    en el borde y cae con la distancia al borde en esa dirección ("sigma"). Se hace igual, espejado, del otro lado;
    cerca de la línea media no mueve nada si la vista no es de frente."""
    O = np.array(nv["O"]); E = nv["E"]; r = np.radians(nv["az"]); u = np.array((np.cos(r), -np.sin(r), 0.0))
    y = -(X[:, 2] - O[2]) / E; lado = np.where(X[:, 0] >= O[0], 1.0, -1.0)
    q = (X - O) / E; p = np.abs(q[:, 0]) * u[0] + q[:, 1] * u[1]                # proyección, con el lado espejado
    f = np.interp(y, nv["h"], nv["falta"], left=0.0, right=0.0)
    cuenta = np.zeros(len(X), bool); cuenta[piel if piel is not None else slice(None)] = True
    cuenta &= (f != 0)
    D = np.zeros_like(X)
    if not cuenta.any(): return D
    cajas = np.round(y / 0.02).astype(int); pmax = np.full(len(X), -1e9)
    orden = {}
    for c in np.unique(cajas[cuenta]):
        orden[c] = p[cuenta & (np.abs(cajas - c) <= 1)].max()                 # el borde a esa altura (con las cajas vecinas, para que no salte)
    pmax = np.array([orden.get(c, -1e9) for c in cajas])
    w = np.exp(-np.clip(pmax - p, 0, None) ** 2 / (2 * nv["sigma"] ** 2)) * (pmax > -1e8)
    if abs(nv["az"]) > 1: w = w * _suave(np.abs(q[:, 0]) / 0.10)
    paso = f * w * E * nv.get("fuerza", 1.0)
    D[:, 0] = paso * u[0] * lado; D[:, 1] = paso * u[1]
    return _suavizar(D, aristas, nv.get("suavizar", 0))


def aplicar(X, niveles, rigidos=(), aristas=None, piel=None):
    X = np.array(X, float)
    for nv in niveles:
        if nv.get("tipo") == "mandibula": X = X + tallar_mandibula(X, nv, aristas); continue
        if nv.get("tipo") in ("perfil", "contorno"):
            D = tallar_perfil(X, nv) if nv["tipo"] == "perfil" else tallar_contorno(X, nv, piel, aristas)
            for mover, muestra in rigidos: D[mover] = D[muestra].mean(0)
            X = X + D; continue
        X = X + desplazar(X, nv, rigidos)
    return X
