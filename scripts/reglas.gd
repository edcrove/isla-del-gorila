class_name Reglas
extends RefCounted
## Números del juego acordados con Nicolás y Valentina (ver Notion).
## El daño se cuenta en "medios tiros": un tiro de escopeta = 2, un machetazo = 1.

const DANIO_TIRO := 2
const DANIO_MACHETE := 1
## Metros que un tiro que le pega empuja a cada animal, en la dirección del
## tiro: los más chicos salen más lejos. Lo que tarda en volver a acercarse
## atrasa su ataque, como mucho medio segundo (serpiente 1,6 m a 3,6 m/s =
## 0,44 s). El machete empuja la mitad.
## (Antes cada tiro sumaba medio segundo fijo a la mordida, le pegara o no al
## cuerpo en ese momento: con balas, ningún animal llegaba a morder.)
const EMPUJE_TIRO := {
	"serpiente": 1.6, "pantera": 1.2, "cocodrilo": 0.8, "gorila": 0.4, "lobo": 1.0, "cabra": 1.2,
	"hiena": 1.0, "leona": 0.9, "leon": 0.7, "hipopotamo": 0.3,
	"caracal": 1.0, "escorpion": 1.0, "jabali": 0.9, "alce": 0.5,
	"zorro": 1.5, "buey": 0.4, "macaco": 1.4, "cobra": 1.2, "pirana": 1.6, "mono": 0.0, "nutria": 1.1,
}
const EMPUJE_MACHETE := 0.5

const VIDA_SERPIENTE := 1
const VIDA_PANTERA := 4
const VIDA_COCODRILO := 4
const VIDA_GORILA := 40
const VIDA_YETI := 50
## Nivel 2: el lobo toma el lugar del cocodrilo (misma vida y puntos).
const VIDA_LOBO := 4
## La cabra montés toma el lugar de la pantera.
const VIDA_CABRA := 4
## El águila real cae con un tiro y da lo que la serpiente.
const VIDA_AGUILA := 1
## Nivel 3 (la sabana): hiena, leones e hipopótamo con 2 tiros, como pidió
## Ed; el elefante aguanta más que el yeti (ver PLAN_NIVEL_3.md).
const VIDA_HIENA := 4
const VIDA_LEON := 4
const VIDA_HIPOPOTAMO := 4
const VIDA_ELEFANTE := 70
## Nivel 4 (el desierto): caracal con 3 tiros, escorpión y buitre con 2
## (más grandes y fuertes, decisión de Ed del 17/12); el rinoceronte aguanta
## más que el elefante (PLAN_NIVEL_4.md).
const VIDA_CARACAL := 6
const VIDA_ESCORPION := 4
const VIDA_BUITRE := 4
const VIDA_RINOCERONTE := 80
## Nivel 5 (el bosque): jabalí con 2 tiros, alce con 3, búho con 1; el oso
## aguanta 90 (PLAN_NIVEL_5.md).
const VIDA_JABALI := 4
const VIDA_ALCE := 6
const VIDA_BUHO := 1
const VIDA_OSO := 90
## Nivel 6 (el Ártico): zorro y págalo con 1 tiro, buey con 3; la morsa 100.
const VIDA_ZORRO := 2
const VIDA_BUEY := 6
const VIDA_PAGALO := 1
const VIDA_MORSA := 100
## Nivel 7 (la isla volcánica): macaco y zorro volador con 1 tiro, cobra con
## 2; el dragón 110 (antes el Komodo). Nivel 8 (el Amazonas): piraña con 1, mono aullador con 1,
## nutria con 2; el jaguar 120 (PLAN_NIVEL_7.md y PLAN_NIVEL_8.md).
const VIDA_MACACO := 2
const VIDA_COBRA := 4
const VIDA_ZORRO_VOLADOR := 1
const VIDA_KOMODO := 110
const VIDA_DRAGON := 110
const VIDA_PIRANA := 2
const VIDA_MONO := 2
const VIDA_NUTRIA := 4
const VIDA_JAGUAR := 120

const CORAZONES_MAX := 3
const BALAS_INICIALES := 5
const BALAS_MAX := 15

## Puntos por cada animal que se vence.
const PUNTOS := {
	"serpiente": 2, "cocodrilo": 5, "pantera": 10, "gorila": 100, "lobo": 5, "cabra": 10, "aguila": 2, "yeti": 100,
	"hiena": 5, "leona": 10, "leon": 10, "hipopotamo": 10, "elefante": 100,
	"caracal": 10, "escorpion": 2, "buitre": 2, "rinoceronte": 100,
	"jabali": 5, "alce": 10, "buho": 2, "oso": 100,
	"zorro": 5, "buey": 10, "pagalo": 3, "morsa": 100,
	"macaco": 5, "cobra": 5, "zorro_volador": 2, "komodo": 100, "dragon": 120,
	"pirana": 2, "mono": 5, "nutria": 5, "jaguar": 150,
}

# Capas de física (valores de bit).
const CAPA_MUNDO := 1
const CAPA_JUGADOR := 2
const CAPA_ANIMALES := 4
const CAPA_RECOLECTABLES := 8
const CAPA_FOLLAJE := 16
## Límites que frenan solo al jugador (el que salta): las paredes bajas del río
## son altas para él y los tiros siguen pasando por arriba.
const CAPA_BARRERA := 32
