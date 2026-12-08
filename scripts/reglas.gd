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

const CORAZONES_MAX := 3
const BALAS_INICIALES := 5
const BALAS_MAX := 15

## Puntos por cada animal que se vence.
const PUNTOS := {
	"serpiente": 2, "cocodrilo": 5, "pantera": 10, "gorila": 100, "lobo": 5, "cabra": 10, "aguila": 2, "yeti": 100,
	"hiena": 5, "leona": 10, "leon": 10, "hipopotamo": 10, "elefante": 100,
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
