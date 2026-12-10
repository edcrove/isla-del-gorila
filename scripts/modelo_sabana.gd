class_name ModeloSabana
extends ModeloAnimal
## Hiena, leona, león e hipopótamo de la sabana: modelos hechos con Tripo
## desde las vistas de arte-concepto/nivel-3/tripo/, con el esqueleto
## cuadrúpedo de Tripo y escalados a su alto real (ver PLAN_NIVEL_3.md).
## No traen animaciones (las de Tripo para cuatro patas no sirven: ver la
## nota del gorila): andan por código. Cada pata balancea su primer hueso
## hacia adelante y atrás y dobla el siguiente al levantar el pie; caminando
## van de a una (atrás izquierda, adelante izquierda, atrás derecha, adelante
## derecha) y corriendo al trote (en diagonal). La cabeza cabecea con el paso
## y la cola se mece. Avisar, atacar, el destello y la caída al morir son los
## de ModeloAnimal.

const ARCHIVOS_SABANA := {
	"hiena": "res://assets/modelos/animales/hiena/hiena.glb",
	"leona": "res://assets/modelos/animales/leona/leona.glb",
	"leon": "res://assets/modelos/animales/leon/leon.glb",
	"hipopotamo": "res://assets/modelos/animales/hipopotamo/hipopotamo.glb",
	# Nivel 4, el desierto (PLAN_NIVEL_4.md).
	"caracal": "res://assets/modelos/animales/caracal/caracal.glb",
	"escorpion": "res://assets/modelos/animales/escorpion/escorpion.glb",
	"rinoceronte": "res://assets/modelos/animales/rinoceronte/rinoceronte.glb",
	# Nivel 5, el bosque (PLAN_NIVEL_5.md).
	"jabali": "res://assets/modelos/animales/jabali/jabali.glb",
	"alce": "res://assets/modelos/animales/alce/alce.glb",
	"oso": "res://assets/modelos/animales/oso/oso.glb",
	# Nivel 6, el Ártico (PLAN_NIVEL_6.md); el perro tira del trineo.
	"zorro": "res://assets/modelos/animales/zorro/zorro.glb",
	"buey": "res://assets/modelos/animales/buey/buey.glb",
	"morsa": "res://assets/modelos/animales/morsa/morsa.glb",
	"perro": "res://assets/modelos/animales/perro/perro.glb",
	# Niveles 7 y 8 (PLAN_NIVEL_7.md y PLAN_NIVEL_8.md).
	"macaco": "res://assets/modelos/animales/macaco/macaco.glb",
	"komodo": "res://assets/modelos/animales/komodo/komodo.glb",
	"mono": "res://assets/modelos/animales/mono/mono.glb",
	"nutria": "res://assets/modelos/animales/nutria/nutria.glb",
	"jaguar": "res://assets/modelos/animales/jaguar/jaguar.glb",
}
## Por especie: metros que avanza en un ciclo de pasos caminando y corriendo,
## desde qué rapidez trota, cuánto balancea las patas (radianes), cuánto
## dobla la rodilla, cuánto cabecea y cuánto mece la cola. "ojos": a cuántos
## metros detrás de la punta del hocico están, a qué fracción del alto de la
## cabeza (desde abajo) y el radio.
const ANDAR_CODIGO := {
	"hiena":
	{
		"paso": 1.1, "paso_correr": 2.2, "trote": 3.0, "patas": 0.42, "rodilla": 0.7,
		"cabeza": 0.07, "cola": 0.35, "ojos": [0.13, 0.72, 0.016],
		# Como una hiena manchada (Spoor y Belterman 1986, filmadas a 64
		# cuadros por segundo): nunca trota. Camina de a una, la de adelante
		# 0,15 de ciclo después de la de atrás del mismo lado, con las de
		# adelante más tiempo apoyadas; desde unos 2 m/s pasa de golpe a un
		# galope lento (atrás izquierda, atrás derecha, adelante izquierda,
		# adelante derecha) con la espalda y el cuello rígidos.
		"marcha":
		{
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.15, "1_Right": 0.5, "0_Right": 0.65},
			"fases_galope": {"1_Left": 0.0, "1_Right": 0.21, "0_Left": 0.25, "0_Right": 0.52},
			# Parte del ciclo apoyada: [adelante, atrás] caminando, galope lento
			# (2,5 m/s) y galope a 7 m/s.
			"apoyo_caminar": [0.72, 0.64], "apoyo_galope": [0.52, 0.42], "apoyo_rapido": [0.3, 0.26],
			"galopa_desde": 2.1,
			# Metros por ciclo: caminando, paso + paso_por_ms * rapidez; al
			# galope 1,33 m a 2,5 m/s (0,53 s) y crece con la rapidez.
			"paso": 0.45, "paso_por_ms": 0.28, "galope": 1.15, "galope_por_ms": 0.22,
			# Cómo se dobla cada pata para acortarse: rodilla, garrón y pie, o
			# codo y muñeca (negativo: la parte de abajo va para atrás; el codo
			# doblado lleva la mano para adelante y arriba).
			"dobla_atras": [-0.65, 1.05, -0.4], "dobla_adelante": [0.9, -0.9],
			# Cuánto levanta el pie (metros, [adelante, atrás]), cuánto puede
			# bajar el cuerpo para que lleguen las patas, cuánto se hamaca al
			# galope (radianes) y cuánto corre el hombro la paleta.
			"alza_caminar": [0.07, 0.05], "alza_galope": [0.16, 0.12],
			"baja_max": 0.08, "hamaca": 0.06, "paleta": 0.1,
		},
	},
	# Leona y león, como los felinos grandes: caminan de a una (la de adelante
	# un cuarto de ciclo después de la de atrás del mismo lado), trotan en
	# diagonal y galopan en rotación (atrás izquierda, atrás derecha, adelante
	# derecha, adelante izquierda). Pasos medidos para que la pata alcance:
	# el león camina a 1,2 m/s con 0,9 zancadas por segundo.
	"leona":
	{
		"paso": 1.3, "paso_correr": 2.8, "trote": 3.5, "patas": 0.4, "rodilla": 0.7,
		"cabeza": 0.05, "cola": 0.3, "ojos": [0.14, 0.7, 0.018],
		"marcha":
		{
			# El primer hueso de las de adelante ya es el hombro.
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.22, "1_Right": 0.5, "0_Right": 0.72},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "1_Right": 0.12, "0_Right": 0.48, "0_Left": 0.6},
			"apoyo_caminar": [0.68, 0.66], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.36, 0.33], "apoyo_rapido": [0.26, 0.24],
			"trota_desde": 1.7, "galopa_desde": 4.6, "rapido": [5.0, 12.0],
			"paso": 0.5, "paso_por_ms": 0.38, "trote_paso": 0.95, "trote_por_ms": 0.15,
			"galope": 1.6, "galope_por_ms": 0.18,
			"dobla_atras": [0.6, 0.9, 0.3], "dobla_adelante": [0.9, -0.5],
			"alza_caminar": [0.07, 0.05], "alza_trote": [0.1, 0.08], "alza_galope": [0.17, 0.13],
			"baja_max": 0.1, "hamaca": 0.07, "paleta": 0.1,
		},
	},
	"leon":
	{
		"paso": 1.4, "paso_correr": 3.0, "trote": 3.5, "patas": 0.38, "rodilla": 0.65,
		"cabeza": 0.05, "cola": 0.3, "ojos": [0.16, 0.66, 0.02],
		"marcha":
		{
			# Las de adelante cuelgan de la cabeza: giran desde el hueso del
			# hombro (el padre) y solo doblan la muñeca.
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.22, "1_Right": 0.5, "0_Right": 0.72},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "1_Right": 0.12, "0_Right": 0.48, "0_Left": 0.6},
			"apoyo_caminar": [0.68, 0.66], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.36, 0.33], "apoyo_rapido": [0.26, 0.24],
			"trota_desde": 1.8, "galopa_desde": 5.2, "rapido": [5.5, 12.0],
			"paso": 0.6, "paso_por_ms": 0.5, "trote_paso": 1.1, "trote_por_ms": 0.15,
			"galope": 1.95, "galope_por_ms": 0.215,
			"dobla_atras": [-0.8, 0.8], "dobla_adelante": [0.9],
			"alza_caminar": [0.08, 0.06], "alza_trote": [0.12, 0.09], "alza_galope": [0.2, 0.15],
			"baja_max": 0.12, "hamaca": 0.07, "paleta": 0.14,
		},
	},
	# Nivel 4. El caracal anda como la leona, más liviano y de paso corto.
	"caracal":
	{
		"paso": 0.9, "paso_correr": 2.0, "trote": 3.0, "patas": 0.45, "rodilla": 0.75,
		"cabeza": 0.06, "cola": 0.35, "ojos": [0.07, 0.42, 0.009],
		"marcha":
		{
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.22, "1_Right": 0.5, "0_Right": 0.72},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "1_Right": 0.12, "0_Right": 0.48, "0_Left": 0.6},
			"apoyo_caminar": [0.68, 0.66], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.36, 0.33], "apoyo_rapido": [0.26, 0.24],
			"trota_desde": 1.4, "galopa_desde": 3.8, "rapido": [4.0, 9.0],
			"paso": 0.35, "paso_por_ms": 0.28, "trote_paso": 0.65, "trote_por_ms": 0.12,
			"galope": 1.1, "galope_por_ms": 0.15,
			"dobla_atras": [0.6, 0.9, 0.3], "dobla_adelante": [0.9, -0.5],
			"alza_caminar": [0.05, 0.04], "alza_trote": [0.07, 0.06], "alza_galope": [0.12, 0.09],
			"baja_max": 0.06, "hamaca": 0.07, "paleta": 0.06,
		},
	},
	# Nivel 5. El jabalí: patas cortas, trota y galopa corto como la hiena.
	"jabali":
	{
		"paso": 0.8, "paso_correr": 1.8, "trote": 3.0, "patas": 0.45, "rodilla": 0.6,
		"cabeza": 0.06, "cola": 0.4, "ojos": [0.2, 0.62, 0.012],
		"marcha":
		{
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.2, "1_Right": 0.5, "0_Right": 0.7},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "1_Right": 0.15, "0_Left": 0.45, "0_Right": 0.6},
			"apoyo_caminar": [0.68, 0.66], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.38, 0.35], "apoyo_rapido": [0.28, 0.26],
			"trota_desde": 1.4, "galopa_desde": 4.0, "rapido": [4.5, 11.0],
			"paso": 0.4, "paso_por_ms": 0.3, "trote_paso": 0.75, "trote_por_ms": 0.12,
			"galope": 1.2, "galope_por_ms": 0.15,
			"dobla_atras": [-0.6, 0.9], "dobla_adelante": [0.9, -0.5],
			"alza_caminar": [0.05, 0.04], "alza_trote": [0.08, 0.06], "alza_galope": [0.13, 0.1],
			"baja_max": 0.07, "hamaca": 0.05, "paleta": 0.06,
		},
	},
	# El alce: patas largas, paso largo; trota y no galopa.
	"alce":
	{
		"paso": 1.6, "paso_correr": 3.0, "trote": 3.0, "patas": 0.4, "rodilla": 0.7,
		"cabeza": 0.05, "cola": 0.2, "ojos": [0.28, 0.62, 0.02],
		"marcha":
		{
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.2, "1_Right": 0.5, "0_Right": 0.7},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"apoyo_caminar": [0.7, 0.68], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.42, 0.4], "apoyo_rapido": [0.38, 0.36],
			"trota_desde": 1.8, "galopa_desde": 99.0,
			"paso": 1.0, "paso_por_ms": 0.55, "trote_paso": 1.8, "trote_por_ms": 0.18,
			"galope": 2.4, "galope_por_ms": 0.12,
			"dobla_atras": [-0.6, 0.9], "dobla_adelante": [0.9, -0.5],
			"alza_caminar": [0.09, 0.07], "alza_trote": [0.14, 0.11], "alza_galope": [0.16, 0.12],
			"baja_max": 0.12, "hamaca": 0.03, "paleta": 0.1,
		},
	},
	# El oso (jefe del bosque, ver Jefe): pesado, trota y galopa corto.
	"oso":
	{
		"paso": 1.2, "paso_correr": 2.6, "trote": 3.0, "patas": 0.38, "rodilla": 0.55,
		"cabeza": 0.05, "cola": 0.1, "ojos": [0.16, 0.6, 0.018],
		"marcha":
		{
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.22, "1_Right": 0.5, "0_Right": 0.72},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "1_Right": 0.15, "0_Left": 0.45, "0_Right": 0.6},
			"apoyo_caminar": [0.7, 0.68], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.4, 0.38], "apoyo_rapido": [0.32, 0.3],
			"trota_desde": 1.6, "galopa_desde": 5.5, "rapido": [6.0, 12.0],
			"paso": 0.8, "paso_por_ms": 0.45, "trote_paso": 1.4, "trote_por_ms": 0.15,
			"galope": 2.0, "galope_por_ms": 0.14,
			"dobla_atras": [-0.6, 0.9], "dobla_adelante": [0.9, -0.5],
			"alza_caminar": [0.07, 0.05], "alza_trote": [0.11, 0.08], "alza_galope": [0.16, 0.12],
			"baja_max": 0.1, "hamaca": 0.05, "paleta": 0.1,
		},
	},
	# Nivel 6. El zorro y el perro andan como la hiena (de a una, galope
	# corto); el buey, como el alce; la morsa se arrastra (patas cortas, sin
	# galope).
	"zorro": {"copia": "jabali", "ojos": [0.06, 0.62, 0.008]},
	"perro": {"copia": "jabali", "ojos": [0.07, 0.62, 0.009]},
	"buey": {"copia": "alce", "ojos": [0.22, 0.6, 0.018]},
	"macaco": {"copia": "jabali", "ojos": [0.05, 0.62, 0.008]},
	"mono": {"copia": "jabali", "ojos": [0.06, 0.62, 0.009]},
	"nutria": {"copia": "jabali", "ojos": [0.05, 0.62, 0.008]},
	"jaguar": {"copia": "caracal", "ojos": [0.1, 0.5, 0.014]},
	# El Komodo: patas cortas y abiertas, anda de a una y la cola se mece mucho.
	"komodo":
	{
		"paso": 0.9, "paso_correr": 1.8, "trote": 9.0, "patas": 0.5, "rodilla": 0.5,
		"cabeza": 0.08, "cola": 0.6, "ojos": [0.1, 0.7, 0.012],
	},
	"morsa":
	{
		"paso": 0.6, "paso_correr": 1.2, "trote": 9.0, "patas": 0.25, "rodilla": 0.3,
		"cabeza": 0.06, "cola": 0.2, "ojos": [0.25, 0.75, 0.02],
	},
	# El escorpión: ocho patas de a cuatro (las alternadas de cada lado van
	# juntas), pasitos cortos y la cola (de la raíz) que se mece arriba.
	"escorpion":
	{
		"paso": 0.18, "paso_correr": 0.3, "trote": 9.0, "patas": 0.35, "rodilla": 0.5,
		"cabeza": 0.0, "cola": 0.18, "ojos": [0.04, 0.8, 0.008],
		"fases": {
			"0_Left": 0.0, "1_Right": 0.0, "2_Left": 0.0, "3_Right": 0.0,
			"0_Right": 0.5, "1_Left": 0.5, "2_Right": 0.5, "3_Left": 0.5,
		},
	},
	# El jefe del desierto (ver Jefe): pesado como el hipopótamo pero de patas
	# más largas; trota y no galopa.
	"rinoceronte":
	{
		"paso": 1.3, "paso_correr": 2.4, "trote": 3.0, "patas": 0.34, "rodilla": 0.5,
		"cabeza": 0.04, "cola": 0.5, "ojos": [0.62, 0.5, 0.022],
		"amenaza": {"levanta": 0.4, "sacude": 0.2, "agacha": 0.1},
		"marcha":
		{
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.2, "1_Right": 0.5, "0_Right": 0.7},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"apoyo_caminar": [0.7, 0.68], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.4, 0.38], "apoyo_rapido": [0.36, 0.34],
			"trota_desde": 1.6, "galopa_desde": 99.0,
			"paso": 0.9, "paso_por_ms": 0.5, "trote_paso": 1.5, "trote_por_ms": 0.16,
			"galope": 2.2, "galope_por_ms": 0.12,
			"dobla_atras": [-0.6, 0.9], "dobla_adelante": [0.9, -0.4],
			"alza_caminar": [0.07, 0.05], "alza_trote": [0.12, 0.09], "alza_galope": [0.14, 0.1],
			"baja_max": 0.12, "hamaca": 0.03, "paleta": 0.1,
		},
	},
	# Hipopótamo: pesado, patas cortas; camina de a una y más rápido solo
	# trota (no galopa), con pasos cortos y seguidos. Para amenazar no se
	# agacha: levanta la cabeza y la sacude ("amenaza": cuánto levanta,
	# cuánto sacude y cuánto se agacha el cuerpo).
	"hipopotamo":
	{
		"paso": 1.0, "paso_correr": 1.8, "trote": 3.0, "patas": 0.32, "rodilla": 0.45,
		"cabeza": 0.04, "cola": 0.5, "ojos": [0.45, 0.93, 0.035],
		"amenaza": {"levanta": 0.6, "sacude": 0.18, "agacha": 0.0},
		"marcha":
		{
			"hombro_padre": false,
			"fases_caminar": {"1_Left": 0.0, "0_Left": 0.2, "1_Right": 0.5, "0_Right": 0.7},
			"fases_trote": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"fases_galope": {"1_Left": 0.0, "0_Right": 0.0, "1_Right": 0.5, "0_Left": 0.5},
			"apoyo_caminar": [0.72, 0.7], "apoyo_trote": [0.5, 0.48],
			"apoyo_galope": [0.42, 0.4], "apoyo_rapido": [0.42, 0.4],
			"trota_desde": 1.4, "galopa_desde": 99.0,
			"paso": 0.7, "paso_por_ms": 0.45, "trote_paso": 1.2, "trote_por_ms": 0.12,
			"galope": 2.0, "galope_por_ms": 0.1,
			"dobla_atras": [-0.6, 0.9], "dobla_adelante": [0.9, -0.4],
			"alza_caminar": [0.05, 0.04], "alza_trote": [0.08, 0.06], "alza_galope": [0.08, 0.06],
			"baja_max": 0.1, "hamaca": 0.0, "paleta": 0.08,
		},
	},
}
## En qué parte del ciclo pisa cada pata, caminando y trotando.
const FASES_CAMINAR := {"1_Left": 0.0, "0_Left": 0.25, "1_Right": 0.5, "0_Right": 0.75}
const FASES_TROTE := {"0_Left": 0.0, "1_Right": 0.0, "0_Right": 0.5, "1_Left": 0.5}

## Las cuatro patas: nombre ("0_Left"...), huesos (del hombro o la cadera al
## pie), su giro en reposo y el eje de costado en el espacio de cada uno.
var _patas: Array[Dictionary] = []
var _cabeza := -1
var _cabeza_reposo := Quaternion.IDENTITY
var _cabeza_costado := Vector3.RIGHT
var _cabeza_arriba := Vector3.UP
var _cola: Array[int] = []
var _cola_reposo: Array[Quaternion] = []
var _cola_arriba: Array[Vector3] = []
var _cola_costado: Array[Vector3] = []
var _datos := {}
var _ciclo := 0.0
var _trotando := 0.0
var _agachado := 0.0
## Con "marcha": cuánto galopa (0 camina, 1 galopa) y, entre el pivote y la
## malla, el nodo que sube, baja y hamaca el cuerpo.
var _galopa := 0.0
## Con "trota_desde": cuánto trota (0 camina, 1 trota).
var _trota := 0.0
var _cuerpo: Node3D
var _caida_adelante := 0.0
var _caida_atras := 0.0
var _entre_patas := 0.0


func armar(nombre: String, largo: float) -> void:
	especie = nombre
	_datos = ANDAR_CODIGO[nombre]
	# "copia": anda como otra especie, con sus propios ojos.
	if _datos.has("copia"):
		var propios := _datos
		_datos = ANDAR_CODIGO[propios["copia"]].duplicate()
		for clave in propios:
			if clave != "copia":
				_datos[clave] = propios[clave]
	_pivote = Node3D.new()
	add_child(_pivote)
	_cuerpo = Node3D.new()
	_pivote.add_child(_cuerpo)
	_modelo = load(ARCHIVOS_SABANA[nombre]).instantiate()
	_cuerpo.add_child(_modelo)
	_esqueleto = _modelo.find_children("*", "Skeleton3D", true, false)[0]
	# Mira hacia -Z: de la raíz a la cabeza.
	var adelante := _hueso_terminado("Head_0") - _hueso_terminado("Root")
	_modelo.rotation.y = -atan2(-adelante.x, -adelante.z)
	# Ya viene del alto real; "largo" (si no es 0) lo lleva a ese largo.
	var caja := _caja_de_la_malla()
	if largo > 0.0:
		_modelo.scale *= largo / caja.size.z
		caja = _caja_de_la_malla()
	_escala = _modelo.scale.x
	_modelo.position += Vector3(-caja.get_center().x, -caja.position.y, -caja.get_center().z)
	_armar_ojos()
	_armar_destello()
	_preparar_andar()
	if _datos.has("marcha"):
		_medir_patas()


## Alto, ancho y largo de la malla en reposo (en el espacio del pivote).
func medida() -> Vector3:
	return _caja_de_la_malla().size


func _caja_de_la_malla() -> AABB:
	var caja := AABB()
	var primera := true
	var al_pivote := _pivote.global_transform.affine_inverse()
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var suya := al_pivote * malla.global_transform * malla.get_aabb()
		caja = suya if primera else caja.merge(suya)
		primera = false
	return caja


func _hueso_terminado(sufijo: String) -> Vector3:
	var i := _buscar_sufijo(sufijo)
	if i == -1:
		push_error("%s: no hay hueso %s" % [especie, sufijo])
		return Vector3.ZERO
	return _esqueleto.global_transform * _esqueleto.get_bone_global_pose(i).origin


## Ojos que brillan (y se ponen rojos antes de atacar), sobre la malla: a
## unos centímetros detrás de la punta del hocico, a los dos costados de la
## cabeza, pegados al último hueso de la cabeza.
func _armar_ojos() -> void:
	_ojos = Fabrica.material(COLOR_OJOS, 4.0)
	var atras: float = _datos["ojos"][0]
	var altura: float = _datos["ojos"][1]
	var radio: float = _datos["ojos"][2]
	var puntos := _puntos_de_la_malla()
	var punta := INF
	for p in puntos:
		punta = minf(punta, p.z)
	# Corte de la cabeza a esa distancia de la punta: ancho y alto ahí.
	var z := punta + atras
	var arriba := -INF
	var abajo := INF
	var costado := 0.0
	for p in puntos:
		if absf(p.z - z) < 0.025:
			arriba = maxf(arriba, p.y)
			abajo = minf(abajo, p.y)
			costado = maxf(costado, absf(p.x))
	if arriba == -INF:
		arriba = 0.5
		abajo = 0.4
		costado = 0.05
	var y := lerpf(abajo, arriba, altura)
	var sujecion := BoneAttachment3D.new()
	sujecion.bone_name = _esqueleto.get_bone_name(_ultimo_de_la_cabeza())
	_esqueleto.add_child(sujecion)
	for lado in [-1.0, 1.0]:
		var ojo := Fabrica.esfera(radio, COLOR_OJOS)
		ojo.material_override = _ojos
		sujecion.add_child(ojo)
		ojo.global_position = _pivote.to_global(Vector3(lado * costado * 0.72, y, z))


## Vértices de la malla en reposo, en el espacio del pivote (uno de cada
## cuatro alcanza).
func _puntos_de_la_malla() -> PackedVector3Array:
	var puntos := PackedVector3Array()
	var al_pivote := _pivote.global_transform.affine_inverse()
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		var a_pivote := al_pivote * malla.global_transform
		for superficie in malla.mesh.get_surface_count():
			var vertices: PackedVector3Array = malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
			for k in range(0, vertices.size(), 4):
				puntos.append(a_pivote * vertices[k])
	return puntos


## El último hueso de la cadena de la cabeza (Head_2 o Head_3).
func _ultimo_de_la_cabeza() -> int:
	var mejor := -1
	for n in range(0, 6):
		var i := _buscar_sufijo("Head_%d" % n)
		if i != -1:
			mejor = i
	return mejor


func _preparar_andar() -> void:
	var a_esqueleto := _esqueleto.global_basis.inverse()
	var costado := (a_esqueleto * _pivote.global_basis.x).normalized()
	var arriba := (a_esqueleto * _pivote.global_basis.y).normalized()
	for pata: String in _datos.get("fases", FASES_CAMINAR):
		var huesos: Array[int] = []
		for n in range(0, 6):
			var i := _buscar_sufijo("%s_Limb_%d" % [pata, n])
			if i != -1:
				huesos.append(i)
		if huesos.is_empty():
			continue
		# Con "marcha", las de adelante giran desde el hombro (el hueso padre
		# del primero; el primero es el codo).
		if _datos.has("marcha") and _datos["marcha"].get("hombro_padre", true) and pata.begins_with("0"):
			huesos.push_front(_esqueleto.get_bone_parent(huesos[0]))
		var reposo: Array[Quaternion] = []
		var ejes: Array[Vector3] = []
		for i in huesos:
			reposo.append(_esqueleto.get_bone_rest(i).basis.get_rotation_quaternion())
			ejes.append(_eje_del_hueso(i, costado))
		# Largo de la pata: alto del hombro o la cadera sobre el piso.
		var alto := _pivote.to_local(_esqueleto.global_transform * _esqueleto.get_bone_global_pose(huesos[0]).origin).y
		_patas.append({
			"nombre": pata, "huesos": huesos, "reposo": reposo, "ejes": ejes,
			"adelante": pata.begins_with("0"), "largo": alto, "fase": 0.0,
		})
	# La cabeza cabecea con el segundo hueso (en el león el primero sostiene
	# también las patas de adelante).
	_cabeza = _buscar_sufijo("Head_1")
	if _cabeza != -1:
		_cabeza_reposo = _esqueleto.get_bone_rest(_cabeza).basis.get_rotation_quaternion()
		_cabeza_costado = _eje_del_hueso(_cabeza, costado)
		_cabeza_arriba = _eje_del_hueso(_cabeza, arriba)
	# La cola: la cadena que sale de la raíz y no es una pata ni la columna.
	var raiz := _buscar_sufijo("Root")
	for i in _esqueleto.get_bone_count():
		var nombre := _esqueleto.get_bone_name(i)
		if _esqueleto.get_bone_parent(i) == raiz and not ("Limb" in nombre or "Spine" in nombre):
			var hueso := i
			while hueso != -1:
				_cola.append(hueso)
				_cola_reposo.append(_esqueleto.get_bone_rest(hueso).basis.get_rotation_quaternion())
				_cola_arriba.append(_eje_del_hueso(hueso, arriba))
				_cola_costado.append(_eje_del_hueso(hueso, costado))
				var hijos := _esqueleto.get_bone_children(hueso)
				hueso = hijos[0] if hijos.size() > 0 else -1
			break


## Un eje del espacio del esqueleto, visto desde el hueso en reposo.
func _eje_del_hueso(hueso: int, eje: Vector3) -> Vector3:
	return (_esqueleto.get_bone_global_rest(hueso).basis.orthonormalized().inverse() * eje).normalized()


func preparar(si: bool, tiempo := 0.5) -> void:
	super.preparar(si, tiempo)


func morir() -> void:
	super.morir()


func _process(delta: float) -> void:
	if _muerto or _esqueleto == null:
		return
	var camara := get_viewport().get_camera_3d()
	if camara and camara.global_position.distance_to(global_position) > DISTANCIA_ANIMAR * 1.5:
		return
	if _datos.has("marcha"):
		_marchar(delta)
		return
	var rapidez := absf(_rapidez)
	var corriendo: bool = rapidez > _datos["trote"]
	_trotando = move_toward(_trotando, 1.0 if corriendo else 0.0, delta * 3.0)
	var paso: float = lerpf(_datos["paso"], _datos["paso_correr"], _trotando)
	_ciclo = fposmod(_ciclo + signf(_rapidez) * rapidez * delta / paso, 1.0)
	var fuerza := clampf(rapidez / 1.2, 0.0, 1.0)
	_agachado = move_toward(_agachado, 1.0 if _preparando else 0.0, delta * 4.0)
	for pata in _patas:
		var nombre: String = pata["nombre"]
		var fases: Dictionary = _datos.get("fases", {})
		var fase: float = fases[nombre] if fases.has(nombre) else lerpf(FASES_CAMINAR[nombre], FASES_TROTE[nombre], _trotando)
		var angulo := TAU * (_ciclo + fase)
		var balanceo: float = _datos["patas"] * (1.0 + _trotando * 0.3) * fuerza * sin(angulo)
		# El pie se levanta mientras la pata va hacia adelante.
		var levanta: float = _datos["rodilla"] * fuerza * maxf(cos(angulo), 0.0)
		var huesos: Array = pata["huesos"]
		var adelante := nombre.begins_with("0")
		for k in huesos.size():
			var giro := 0.0
			if k == 0:
				giro = balanceo
			elif k == 1:
				giro = -levanta if adelante else levanta * 0.6
			elif k == 2:
				giro = levanta * 0.5 if adelante else -levanta
			_esqueleto.set_bone_pose_rotation(huesos[k], pata["reposo"][k] * Quaternion(pata["ejes"][k], giro))
	var t := Time.get_ticks_msec() / 1000.0
	if _cabeza != -1:
		var cabeceo: float = _datos["cabeza"] * fuerza * sin(TAU * _ciclo * 2.0) - 0.35 * _agachado
		_esqueleto.set_bone_pose_rotation(_cabeza, _cabeza_reposo * Quaternion(_cabeza_costado, cabeceo))
	for k in _cola.size():
		var meneo: float = _datos["cola"] * (0.4 + fuerza * 0.6) * sin(t * 2.2 + TAU * _ciclo - k * 0.6) * (0.4 + 0.25 * k)
		_esqueleto.set_bone_pose_rotation(_cola[k], _cola_reposo[k] * Quaternion(_cola_arriba[k], meneo / maxf(_cola.size(), 1.0) * 2.0))
	# Agazapado: el cuerpo baja un poco.
	_pivote.position.y = -0.1 * _agachado


## Andar con pie clavado: cada pie va a un punto (apoyado, quieto en el piso
## mientras el cuerpo avanza; en el aire, de atrás para adelante en arco) y la
## pata lo alcanza girando la cadera (o el hombro) y doblándose lo que haga
## falta para acortarse. Caminando y al galope, con las fases de "marcha".
func _marchar(delta: float) -> void:
	var m: Dictionary = _datos["marcha"]
	var rapidez := absf(_rapidez)
	if _galopa < 0.5 and _rapidez > m["galopa_desde"] + 0.15:
		_galopa = maxf(_galopa, 0.01)
	var galopando: bool = _galopa > 0.0 and _rapidez > m["galopa_desde"] - 0.25
	_galopa = move_toward(_galopa, 1.0 if galopando else 0.0, delta * 6.0)
	if m.has("trota_desde"):
		var trotando: bool = _rapidez > m["trota_desde"] + (-0.2 if _trota > 0.5 else 0.15)
		_trota = move_toward(_trota, 1.0 if trotando else 0.0, delta * 5.0)
	var desde_hasta: Array = m.get("rapido", [2.5, 7.0])
	var rapido := smoothstep(desde_hasta[0], desde_hasta[1], rapidez)
	var paso_caminar := maxf(m["paso"] + m["paso_por_ms"] * rapidez, 0.6)
	if _trota > 0.0:
		paso_caminar = lerpf(paso_caminar, m["trote_paso"] + m["trote_por_ms"] * rapidez, _trota)
	var paso: float = lerpf(
		paso_caminar,
		maxf(m["galope"] + m["galope_por_ms"] * (rapidez - 2.5), 1.1),
		_galopa
	)
	_ciclo = fposmod(_ciclo + signf(_rapidez) * rapidez * delta / paso, 1.0)
	var fuerza := clampf(rapidez / 0.6, 0.0, 1.0)
	_agachado = move_toward(_agachado, 1.0 if _preparando else 0.0, delta * 4.0)
	# Primero dónde va cada pie: apoyado, quieto en el piso mientras el
	# cuerpo avanza; en el aire, de atrás para adelante en arco.
	var baja := [0.0, 0.0]
	for pata in _patas:
		var adelante: bool = pata["adelante"]
		var par := 0 if adelante else 1
		var nombre: String = pata["nombre"]
		var a_galope: float = lerpf(m["apoyo_galope"][par], m["apoyo_rapido"][par], rapido)
		var apoyo_caminar: float = m["apoyo_caminar"][par]
		var pisa_en: float = m["fases_caminar"][nombre]
		var alza: float = m["alza_caminar"][par]
		if _trota > 0.0:
			apoyo_caminar = lerpf(apoyo_caminar, m["apoyo_trote"][par], _trota)
			pisa_en = _mezclar_fase(pisa_en, m["fases_trote"][nombre], _trota)
			alza = lerpf(alza, m["alza_trote"][par], _trota)
		var apoyo: float = lerpf(apoyo_caminar, a_galope, _galopa)
		pisa_en = _mezclar_fase(pisa_en, m["fases_galope"][nombre], _galopa)
		var fase := fposmod(_ciclo - pisa_en, 1.0)
		var largo_paso := paso * apoyo * fuerza
		var x: float
		var alto := 0.0
		if fase < apoyo:
			x = largo_paso * (0.5 - fase / apoyo)
		else:
			var s := (fase - apoyo) / (1.0 - apoyo)
			x = largo_paso * (-0.5 + s * s * (3.0 - 2.0 * s))
			alto = sin(PI * s) * fuerza * lerpf(alza, m["alza_galope"][par], _galopa)
		pata["fase"] = fase
		pata["apoyo"] = apoyo
		pata["x"] = x
		pata["alto"] = alto
		# El hombro se corre con la paleta (la pata de adelante llega más lejos).
		pata["paleta"] = clampf(x * 0.4, -m["paleta"], m["paleta"]) if adelante else 0.0
		# Apoyada e inclinada no llega al piso: el hombro o la cadera baja.
		if fase < apoyo:
			var cadera: Vector3 = pata["cadera"]
			var pie: Vector3 = pata["pie"]
			var lejos: float = pata["centro"] - x - (cadera.z - pata["paleta"])
			var llega: float = pata["largos"][0] * 0.995
			var alto_cadera := cadera.y - pie.y
			baja[par] = maxf(baja[par], alto_cadera - sqrt(maxf(llega * llega - lejos * lejos, 0.0)))
	var suave := minf(delta * 25.0, 1.0)
	_caida_adelante = lerpf(_caida_adelante, minf(baja[0], m["baja_max"]), suave)
	_caida_atras = lerpf(_caida_atras, minf(baja[1], m["baja_max"]), suave)
	# El cuerpo baja con los hombros y las caderas y cabecea entre ellos; al
	# galope además se hamaca (levanta el pecho mientras pisan las de atrás y
	# la grupa mientras pisan las de adelante).
	var hamaca: float = m["hamaca"] * _galopa * fuerza * cos(TAU * (_ciclo - 0.31))
	_cuerpo.position.y = -(_caida_adelante + _caida_atras) * 0.5
	_cuerpo.rotation.x = -atan2(_caida_adelante - _caida_atras, _cuerpo_largo()) + hamaca
	var al_cuerpo := _cuerpo.transform.affine_inverse()
	for pata in _patas:
		# Dónde tiene que estar el pie (en el cuerpo) y desde la cadera.
		var pie: Vector3 = pata["pie"]
		var destino := al_cuerpo * Vector3(pie.x, pie.y + pata["alto"], pata["centro"] - pata["x"])
		var cadera: Vector3 = pata["cadera"]
		var hacia: Vector3 = destino - (cadera + Vector3(0.0, 0.0, -float(pata["paleta"])))
		var falta := Vector2(hacia.z, hacia.y).length()
		# Cuánto doblarla para que mida eso (si no llega, va estirada).
		var largos: PackedFloat32Array = pata["largos"]
		var dobla := 0.0
		if falta < largos[0]:
			dobla = (largos.size() - 1) * PASO_TABLA
			for k in range(1, largos.size()):
				if largos[k] <= falta:
					dobla = (k - 1 + (largos[k - 1] - falta) / maxf(largos[k - 1] - largos[k], 0.0001)) * PASO_TABLA
					break
		var angulos: PackedFloat32Array = pata["angulos"]
		var j := clampf(dobla / PASO_TABLA, 0.0, angulos.size() - 1.001)
		var angulo_doblada := lerpf(angulos[int(j)], angulos[int(j) + 1], j - int(j))
		var giro_cadera := _angulo(hacia) - angulo_doblada
		var huesos: Array = pata["huesos"]
		var dobleces: Array = pata["dobleces"]
		for k in huesos.size():
			var giro: float = giro_cadera if k == 0 else dobleces[k] * dobla
			_esqueleto.set_bone_pose_rotation(huesos[k], pata["reposo"][k] * Quaternion(pata["ejes"][k], giro))
		if pata["adelante"]:
			_esqueleto.set_bone_pose_position(huesos[0], pata["posicion"] + pata["hacia_adelante"] * pata["paleta"])
	var t := Time.get_ticks_msec() / 1000.0
	if _cabeza != -1:
		# Caminando cabecea dos veces por ciclo; al galope el cuello va rígido
		# y la cabeza compensa la mitad del hamaqueo.
		var cabeceo: float = (
			_datos["cabeza"] * fuerza * sin(TAU * _ciclo * 2.0) * (1.0 - _galopa) * (1.0 - 0.6 * _trota)
			- 0.5 * _cuerpo.rotation.x * _galopa
			+ float(_amenaza()["levanta"]) * _agachado
		)
		var sacude: float = _amenaza()["sacude"] * _agachado * sin(t * 9.0)
		_esqueleto.set_bone_pose_rotation(_cabeza, _cabeza_reposo * Quaternion(_cabeza_costado, cabeceo) * Quaternion(_cabeza_arriba, sacude))
	for k in _cola.size():
		var meneo: float = _datos["cola"] * (0.4 + fuerza * 0.6) * (1.0 - 0.6 * _galopa) * sin(t * 2.2 + TAU * _ciclo - k * 0.6) * (0.4 + 0.25 * k)
		# Al galope la cola va más levantada.
		var alzada := -0.25 * _galopa * fuerza if k < 2 else 0.0
		_esqueleto.set_bone_pose_rotation(_cola[k], _cola_reposo[k] * Quaternion(_cola_arriba[k], meneo / maxf(_cola.size(), 1.0) * 2.0) * Quaternion(_cola_costado[k], alzada))
	_pivote.position.y = -float(_amenaza()["agacha"]) * _agachado


## Cómo se prepara para atacar: el felino y la hiena bajan la cabeza y el
## cuerpo; el hipopótamo levanta la cabeza y la sacude.
func _amenaza() -> Dictionary:
	return _datos.get("amenaza", {"levanta": -0.35, "sacude": 0.0, "agacha": 0.1})


## Cada cuánto (radianes) se mide la pata doblada en la tabla.
const PASO_TABLA := 0.05


## Con "marcha": de cada pata, la cadera y el pie en reposo (en el cuerpo), y
## una tabla de cuánto mide y hacia dónde apunta doblándola de a poco: rodilla
## y garrón (o codo y muñeca) según "dobla_atras" o "dobla_adelante".
func _medir_patas() -> void:
	var m: Dictionary = _datos["marcha"]
	var al_pivote := _pivote.global_transform.affine_inverse()
	for pata in _patas:
		var huesos: Array = pata["huesos"]
		var dobleces: Array = [0.0] + (m["dobla_adelante"] if pata["adelante"] else m["dobla_atras"])
		# Una pata con más huesos que dobleces deja quietos los de abajo.
		while dobleces.size() < huesos.size():
			dobleces.append(0.0)
		pata["dobleces"] = dobleces
		var cadera := al_pivote * _esqueleto.global_transform * _esqueleto.get_bone_global_pose(huesos[0]).origin
		var punta: int = huesos[huesos.size() - 1]
		pata["cadera"] = cadera
		# Para correr el hombro: su posición en reposo y un metro hacia
		# adelante, en el espacio del hueso padre.
		pata["posicion"] = _esqueleto.get_bone_rest(huesos[0]).origin
		var padre := _esqueleto.get_bone_parent(huesos[0])
		var metro := _esqueleto.global_basis.inverse() * (-_pivote.global_basis.z)
		pata["hacia_adelante"] = _esqueleto.get_bone_global_rest(padre).basis.inverse() * metro if padre != -1 else metro
		pata["pie"] = al_pivote * _esqueleto.global_transform * _esqueleto.get_bone_global_pose(punta).origin
		# El pie apoyado va de adelante para atrás centrado casi debajo de la
		# cadera (en reposo el de atrás queda más atrás).
		pata["centro"] = lerpf(cadera.z, pata["pie"].z, 0.3)
		var largos := PackedFloat32Array()
		var angulos := PackedFloat32Array()
		# Si doblarla así la alarga (el rig de Tripo puso el hueso al revés),
		# se dobla para el otro lado (animales de los niveles 4 a 8).
		for intento in 2:
			largos = PackedFloat32Array()
			angulos = PackedFloat32Array()
			for n in 31:
				var d := n * PASO_TABLA
				for k in range(1, huesos.size()):
					_esqueleto.set_bone_pose_rotation(huesos[k], pata["reposo"][k] * Quaternion(pata["ejes"][k], dobleces[k] * d))
				var pie := al_pivote * _esqueleto.global_transform * _esqueleto.get_bone_global_pose(punta).origin
				var hacia := pie - cadera
				var largo := Vector2(hacia.z, hacia.y).length()
				# Se corta donde deja de acortarse.
				if n > 0 and largo >= largos[n - 1]:
					break
				largos.append(largo)
				angulos.append(_angulo(hacia))
			if largos.size() >= 3:
				break
			for k in range(1, dobleces.size()):
				dobleces[k] = -dobleces[k]
		for k in range(1, huesos.size()):
			_esqueleto.set_bone_pose_rotation(huesos[k], pata["reposo"][k])
		# Si ni así se acorta, queda rígida (una tabla de dos para no fallar).
		if largos.size() < 2:
			largos.append(largos[0] * 0.999)
			angulos.append(angulos[0])
		pata["largos"] = largos
		pata["angulos"] = angulos


## De una fase a otra (del ciclo, de 0 a 1) por el camino corto.
func _mezclar_fase(desde: float, hasta: float, cuanto: float) -> float:
	return fposmod(desde + wrapf(hasta - desde, -0.5, 0.5) * cuanto, 1.0)


## Hacia dónde apunta la pata, de costado: 0 derecho para abajo, positivo
## hacia adelante (como gira la cadera con un giro positivo).
func _angulo(hacia: Vector3) -> float:
	return atan2(-hacia.z, -hacia.y)


## Metros entre hombros y caderas (para cabecear el cuerpo).
func _cuerpo_largo() -> float:
	if _entre_patas == 0.0:
		var z := [0.0, 0.0]
		for pata in _patas:
			z[0 if pata["adelante"] else 1] += pata["cadera"].z * 0.5
		_entre_patas = maxf(absf(z[1] - z[0]), 0.3)
	return _entre_patas
