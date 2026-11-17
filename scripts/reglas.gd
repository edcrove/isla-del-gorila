class_name Reglas
extends RefCounted
## Números del juego acordados con Nicolás y Valentina (ver Notion).
## El daño se cuenta en "medios tiros": un tiro de escopeta = 2, un machetazo = 1.

const DANIO_TIRO := 2
const DANIO_MACHETE := 1
## Segundos que un tiro que no mata atrasa la próxima mordida del animal.
const ATRASO_POR_TIRO := 0.5

const VIDA_SERPIENTE := 1
const VIDA_PANTERA := 4
const VIDA_COCODRILO := 4
const VIDA_GORILA := 40

const CORAZONES_MAX := 3
const BALAS_INICIALES := 5
const BALAS_MAX := 15

## Puntos por cada animal que se vence.
const PUNTOS := {"serpiente": 2, "cocodrilo": 5, "pantera": 10, "gorila": 100}

# Capas de física (valores de bit).
const CAPA_MUNDO := 1
const CAPA_JUGADOR := 2
const CAPA_ANIMALES := 4
const CAPA_RECOLECTABLES := 8
const CAPA_FOLLAJE := 16
