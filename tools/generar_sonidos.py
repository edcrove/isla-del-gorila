"""Genera los sonidos provisorios del juego (efectos y música) en assets/sonidos.

Son sonidos sintetizados, hechos para este proyecto (sin licencias de terceros).
Uso: python3 tools/generar_sonidos.py   (requiere numpy)
"""

from pathlib import Path
import wave

import numpy as np

FRECUENCIA = 22050
CARPETA = Path(__file__).resolve().parent.parent / "assets" / "sonidos"
azar = np.random.default_rng(7)


def tiempo(segundos):
    return np.arange(int(segundos * FRECUENCIA)) / FRECUENCIA


def ruido(segundos):
    return azar.uniform(-1.0, 1.0, int(segundos * FRECUENCIA))


def caida(t, rapidez):
    return np.exp(-t * rapidez)


def suavizar(senal, ventana):
    """Filtro pasa-bajos simple (promedio móvil)."""
    nucleo = np.ones(ventana) / ventana
    return np.convolve(senal, nucleo, mode="same")


def tono(frecuencias, t):
    """Seno con frecuencia que cambia en el tiempo (array o número)."""
    fase = 2 * np.pi * np.cumsum(np.broadcast_to(frecuencias, t.shape)) / FRECUENCIA
    return np.sin(fase)


def bordes(senal, entrada=0.005, salida=0.03):
    n_in = max(1, int(entrada * FRECUENCIA))
    n_out = max(1, int(salida * FRECUENCIA))
    senal = senal.copy()
    senal[:n_in] *= np.linspace(0, 1, n_in)
    senal[-n_out:] *= np.linspace(1, 0, n_out)
    return senal


def guardar(nombre, senal, volumen=0.8):
    senal = bordes(senal)
    pico = np.max(np.abs(senal)) or 1.0
    datos = (senal / pico * volumen * 32767).astype(np.int16)
    with wave.open(str(CARPETA / f"{nombre}.wav"), "wb") as archivo:
        archivo.setnchannels(1)
        archivo.setsampwidth(2)
        archivo.setframerate(FRECUENCIA)
        archivo.writeframes(datos.tobytes())


def notas(frecuencias, duracion, forma=np.sin):
    partes = []
    for f in frecuencias:
        t = tiempo(duracion)
        partes.append(forma(2 * np.pi * f * t) * caida(t, 4.0))
    return np.concatenate(partes)


def efectos():
    t = tiempo(0.6)
    golpe_grave = tono(np.linspace(120, 40, t.size), t) * caida(t, 9)
    guardar("disparo", suavizar(ruido(0.6), 3) * caida(t, 11) + golpe_grave)

    t = tiempo(0.12)
    guardar("sin_balas", tono(1800, t) * caida(t, 60) + ruido(0.12) * caida(t, 80) * 0.5, 0.5)

    t = tiempo(0.28)
    barrido = suavizar(ruido(0.28), 4) * np.sin(np.pi * t / 0.28)
    guardar("machete", barrido, 0.6)

    t = tiempo(0.18)
    guardar("golpe", tono(np.linspace(220, 70, t.size), t) * caida(t, 18) + suavizar(ruido(0.18), 8) * caida(t, 25))

    t = tiempo(0.4)
    guardar("dano", tono(np.linspace(520, 180, t.size), t) * caida(t, 5) * (1 + 0.5 * np.sign(np.sin(2 * np.pi * 30 * t))))

    guardar("bala", notas([880, 1320], 0.07), 0.5)
    guardar("corazon", notas([523, 659, 784, 1047], 0.08), 0.6)

    t = tiempo(0.8)
    guardar("serpiente", (ruido(0.8) - suavizar(ruido(0.8), 6)) * np.sin(np.pi * t / 0.8) ** 0.5, 0.5)

    t = tiempo(0.7)
    gruñido = tono(140 + 20 * np.sin(2 * np.pi * 7 * t), t) * (0.6 + 0.4 * np.sin(2 * np.pi * 23 * t))
    guardar("pantera", (gruñido + suavizar(ruido(0.7), 20) * 0.6) * np.sin(np.pi * t / 0.7), 0.7)

    t = tiempo(0.6)
    chasquido = ruido(0.6) * caida(t, 40)
    guardar("cocodrilo", chasquido + suavizar(ruido(0.6), 30) * np.sin(np.pi * t / 0.6) * 0.8, 0.7)

    t = tiempo(1.8)
    base = 75 + 15 * np.sin(2 * np.pi * 1.3 * t)
    sierra = sum(tono(base * k, t) / k for k in range(1, 8))
    rugido = sierra * (0.7 + 0.3 * suavizar(ruido(1.8), 200) * 5) + suavizar(ruido(1.8), 12) * 0.8
    guardar("rugido", rugido * np.sin(np.pi * t / 1.8) ** 0.6, 0.9)

    t = tiempo(0.2)
    guardar("coco", tono(np.linspace(300, 120, t.size), t) * caida(t, 20) + suavizar(ruido(0.2), 5) * caida(t, 30), 0.7)

    guardar("cofre", notas([784, 988, 1175, 1568, 1976], 0.09), 0.6)

    fanfarria = notas([523, 659, 784], 0.16)
    t = tiempo(1.2)
    acorde = sum(tono(f, t) for f in (523, 659, 784, 1047)) * caida(t, 2.0)
    guardar("victoria", np.concatenate([fanfarria, acorde]))

    t = tiempo(0.45)
    triste = [tono(f, t) * caida(t, 3.0) for f in (392, 349, 311)]
    t2 = tiempo(1.0)
    guardar("derrota", np.concatenate(triste + [tono(262, t2) * caida(t2, 2.0)]), 0.7)


def musica_selva(duracion=32.0):
    """Selva misteriosa: colchón grave en La menor, tambor lento, insectos y pájaros."""
    t = tiempo(duracion)
    lento = 0.5 + 0.5 * np.sin(2 * np.pi * t / 16.0)
    colchon = sum(tono(f, t) * (0.6 + 0.4 * np.sin(2 * np.pi * t / p)) for f, p in ((55, 8.0), (82.4, 11.0), (110, 13.0), (130.8, 7.0)))
    colchon *= 0.25 + 0.15 * lento

    tambor = np.zeros_like(t)
    golpe_t = tiempo(0.5)
    golpe = tono(np.linspace(90, 50, golpe_t.size), golpe_t) * caida(golpe_t, 8)
    patron = [0.0, 0.75, 2.0, 2.5, 3.25]
    for compas in np.arange(0, duracion, 4.0):
        for paso in patron:
            inicio = int((compas + paso) * FRECUENCIA)
            fin = min(inicio + golpe.size, t.size)
            tambor[inicio:fin] += golpe[: fin - inicio] * (0.9 if paso == 0.0 else 0.5)

    insectos = (ruido(duracion) - suavizar(ruido(duracion), 3)) * 0.04
    insectos *= 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 9 * t))

    pajaros = np.zeros_like(t)
    for _ in range(14):
        inicio = azar.uniform(0, duracion - 1)
        canto_t = tiempo(azar.uniform(0.15, 0.4))
        base = azar.uniform(1800, 3200)
        canto = tono(base + 600 * np.sin(2 * np.pi * azar.uniform(8, 20) * canto_t), canto_t)
        canto *= np.sin(np.pi * canto_t / canto_t[-1]) * 0.12
        i = int(inicio * FRECUENCIA)
        pajaros[i : i + canto.size] += canto

    mezcla = colchon + tambor * 0.5 + insectos + pajaros
    # Fundido corto en las puntas para que el bucle no haga "click".
    guardar("musica_selva", mezcla, 0.6)


if __name__ == "__main__":
    CARPETA.mkdir(parents=True, exist_ok=True)
    efectos()
    musica_selva()
    print("Sonidos generados en", CARPETA)
