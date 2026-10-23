"""Prepara los sonidos grabados del juego a partir de las descargas originales.

Uso: python3 tools/preparar_sonidos.py <carpeta-de-descargas>

Los .ogg y los temas de música se copian tal cual. Los .mp3/.wav/.flac de
efectos se pasan a .wav con afconvert (macOS) y, si son largos, se recorta
la parte más fuerte, con fundido al entrar y al salir.
De dónde sale cada archivo y su licencia: CREDITOS.md.
"""
import array
import os
import shutil
import subprocess
import sys
import tempfile
import wave

DESTINO = os.path.join(os.path.dirname(__file__), "..", "assets", "sonidos")

# (archivo de salida, archivo de origen, segundos a recortar o None = entero)
EFECTOS = [
    ("disparo_1.wav", "freesound_previews/fs427595_michorvath_20gauge_shotgun.mp3", 1.2),
    ("disparo_2.wav", "freesound_previews/fs473846_LilMati_shotgun_shot_03.mp3", 1.2),
    ("sin_balas.ogg", "kenney/kenney_rpg-audio/Audio/metalClick.ogg", None),
    ("machete_1.wav", "sfx_packs/x_swishes/swishes/swish-1.wav", None),
    ("machete_2.wav", "sfx_packs/x_swishes/swishes/swish-2.wav", None),
    ("machete_3.wav", "sfx_packs/x_swishes/swishes/swish-3.wav", None),
    ("golpe_1.ogg", "kenney/kenney_impact-sounds/Audio/impactPunch_medium_001.ogg", None),
    ("golpe_2.ogg", "kenney/kenney_impact-sounds/Audio/impactPunch_medium_002.ogg", None),
    ("golpe_3.ogg", "kenney/kenney_impact-sounds/Audio/impactPunch_medium_003.ogg", None),
    ("dano_1.ogg", "kenney/kenney_impact-sounds/Audio/impactPunch_heavy_001.ogg", None),
    ("dano_2.ogg", "kenney/kenney_impact-sounds/Audio/impactPunch_heavy_002.ogg", None),
    ("bala.ogg", "kenney/kenney_rpg-audio/Audio/metalLatch.ogg", None),
    ("corazon.ogg", "sfx_packs/x_80-CC0-RPG-SFX/item_gem_01.ogg", None),
    ("serpiente_1.wav", "freesound_previews/fs553374_xoiziox_snake_hiss.mp3", 1.6),
    ("serpiente_2.wav", "freesound_previews/fs540162_schreibsel_snake_hissing.mp3", 1.6),
    ("pantera_1.wav", "freesound_previews/fs437978_craigsmith_tiger_hiss_growl.mp3", 2.0),
    ("cocodrilo_1.wav", "sfx_packs/crocodile_preview.mp3", 2.0),
    ("rugido.ogg", "sfx_packs/x_gorilla/ogg/gorilla_roar.ogg", None),
    ("pecho.wav", "freesound_previews/fs367821_shutup_outcast_chest_banging.mp3", 2.5),
    ("golpe_suelo.wav", "freesound_previews/fs457531_Breviceps_dinosaur_falls.mp3", 1.3),
    ("tiro_coco.wav", "freesound_previews/fs463763_hz37_throw_swish_x12.mp3", 0.6),
    ("coco_1.ogg", "sfx_packs/x_100-CC0-SFX/wooden_01.ogg", None),
    ("coco_2.ogg", "sfx_packs/x_100-CC0-SFX/wooden_02.ogg", None),
    ("coco_3.ogg", "sfx_packs/x_100-CC0-SFX/wooden_03.ogg", None),
    ("muerte.ogg", "sfx_packs/x_80-CC0-RPG-SFX/creature_die_01.ogg", None),
    ("cofre.wav", "sfx_packs/open_chest_oiboo.wav", None),
    ("monedas.ogg", "sfx_packs/x_80-CC0-RPG-SFX/item_coins_01.ogg", None),
    ("victoria.mp3", "music/mac_discovery_hit.mp3", None),
    ("derrota.mp3", "music/mac_der_kleber_sting.mp3", None),
]
MUSICA = [
    ("musica_menu.mp3", "music/mac_rite_of_passage.mp3"),
    ("musica_selva.mp3", "music/mac_expeditionary.mp3"),
    ("musica_gorila.mp3", "music/mac_exotic_battle.mp3"),
    ("ambiente_selva.mp3", "freesound_previews/fs578056_szegvari_forest_jungle_dark_atmo.mp3"),
]
FUNDIDO = 0.05


def a_wav(origen, salida):
    subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16", origen, salida], check=True)


def recortar(archivo, segundos):
    with wave.open(archivo) as w:
        canales, ancho, frecuencia = w.getnchannels(), w.getsampwidth(), w.getframerate()
        muestras = array.array("h", w.readframes(w.getnframes()))
    largo = int(segundos * frecuencia) * canales
    if len(muestras) > largo:
        # La ventana con más energía (paso de 50 ms).
        paso = int(0.05 * frecuencia) * canales
        mejor, mejor_energia = 0, -1
        for inicio in range(0, len(muestras) - largo, paso):
            energia = sum(abs(m) for m in muestras[inicio:inicio + largo:canales * 8])
            if energia > mejor_energia:
                mejor, mejor_energia = inicio, energia
        muestras = muestras[mejor:mejor + largo]
    fundido = int(FUNDIDO * frecuencia) * canales
    for i in range(min(fundido, len(muestras) // 2)):
        factor = i / fundido
        muestras[i] = int(muestras[i] * factor)
        muestras[-1 - i] = int(muestras[-1 - i] * factor)
    with wave.open(archivo, "wb") as w:
        w.setnchannels(canales)
        w.setsampwidth(ancho)
        w.setframerate(frecuencia)
        w.writeframes(muestras.tobytes())


def main():
    descargas = sys.argv[1]
    os.makedirs(DESTINO, exist_ok=True)
    with tempfile.TemporaryDirectory() as temporal:
        for salida, origen, segundos in EFECTOS:
            ruta = os.path.join(descargas, origen)
            destino = os.path.join(DESTINO, salida)
            if salida.endswith(".wav"):
                intermedio = os.path.join(temporal, salida)
                a_wav(ruta, intermedio)
                if segundos:
                    recortar(intermedio, segundos)
                shutil.copy(intermedio, destino)
            else:
                shutil.copy(ruta, destino)
            print("efecto", salida)
    for salida, origen in MUSICA:
        shutil.copy(os.path.join(descargas, origen), os.path.join(DESTINO, salida))
        print("música", salida)


if __name__ == "__main__":
    main()
