class_name Reglas
extends RefCounted
## Números del juego acordados con Nicolás y Valentina (ver Notion).
## El daño se cuenta en "medios tiros": un tiro de escopeta = 2, un machetazo = 1.

const DANIO_TIRO := 2
const DANIO_MACHETE := 1

const VIDA_SERPIENTE := 1
const VIDA_PANTERA := 4
const VIDA_COCODRILO := 4
const VIDA_GORILA := 40

const CORAZONES_MAX := 3
const BALAS_INICIALES := 5
const BALAS_MAX := 15

# Capas de física (valores de bit).
const CAPA_MUNDO := 1
const CAPA_JUGADOR := 2
const CAPA_ANIMALES := 4
const CAPA_RECOLECTABLES := 8
const CAPA_FOLLAJE := 16
