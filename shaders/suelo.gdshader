shader_type spatial;
// Suelo de toda la isla en una sola malla: hojarasca en la selva, barro en el
// sendero, el caminito de las ruinas y el claro del gorila, y arena en la
// playa. Los bordes entre uno y otro son irregulares (ruido), y en el barro
// hay charcos que reflejan la luna.
// (Antes el sendero y el claro eran cajas y discos apoyados encima: se veían
// los bordes rectos y la línea donde empezaba cada pieza.)

uniform sampler2D hojarasca_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hojarasca_relieve : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hojarasca_rugosidad : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D barro_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D barro_relieve : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D barro_rugosidad : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D arena_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arena_relieve : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arena_rugosidad : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform vec3 tinte_hojarasca : source_color = vec3(0.75, 0.8, 0.7);
uniform vec3 tinte_barro : source_color = vec3(1.0);
uniform vec3 tinte_arena : source_color = vec3(1.0, 0.9, 0.72);
// Repeticiones de cada textura por metro.
uniform float escala_hojarasca = 0.3;
uniform float escala_barro = 0.35;
uniform float escala_arena = 0.5;

// Sendero principal: x = amplitud * sin((z_inicio - z) * frecuencia), entre
// z_fin y z_inicio.
uniform float sendero_amplitud = 9.0;
uniform float sendero_frecuencia = 0.06;
uniform float sendero_z_inicio = 78.0;
uniform float sendero_z_fin = -46.0;
uniform float sendero_ancho = 3.0;
// Caminito recto a las ruinas (dos puntos, en x y z) y su ancho.
uniform vec2 ruinas_desde = vec2(0.0);
uniform vec2 ruinas_hasta = vec2(0.0);
uniform float ruinas_ancho = 2.2;
// Claro del gorila.
uniform vec2 claro_centro = vec2(0.0, -62.0);
uniform float claro_radio = 18.0;
// Hasta dónde llega la selva; más afuera, arena.
uniform float radio_selva = 84.0;
// Cuánto se desordena el borde (metros) y cuántos charcos hay (0 a 1).
uniform float desorden = 1.3;
uniform float charcos = 0.27;

varying vec3 mundo;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), u.x),
			mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), u.x), u.y);
}

// Dos octavas: manchas grandes con detalle chico.
float manchas(vec2 p) {
	return ruido(p) * 0.65 + ruido(p * 2.7 + 13.0) * 0.35;
}

float a_segmento(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	float t = clamp(dot(p - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
	return length(p - a - ab * t);
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// El suelo es plano: el relieve de las texturas se orienta con el mundo.
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, -1.0);
}

void fragment() {
	vec2 p = mundo.xz;
	// Distancia al borde del barro (negativa adentro).
	float fase = (sendero_z_inicio - p.y) * sendero_frecuencia;
	float pendiente = sendero_amplitud * sendero_frecuencia * cos(fase);
	float al_sendero = abs(p.x - sendero_amplitud * sin(fase)) / sqrt(1.0 + pendiente * pendiente);
	float fuera_de_tramo = max(p.y - sendero_z_inicio - 1.5, sendero_z_fin - p.y);
	al_sendero = max(al_sendero - sendero_ancho * 0.5, fuera_de_tramo);
	float a_ruinas = a_segmento(p, ruinas_desde, ruinas_hasta) - ruinas_ancho * 0.5;
	float al_claro = length(p - claro_centro) - claro_radio;
	float al_barro = min(min(al_sendero, a_ruinas), al_claro);

	float borde = (manchas(p * 0.45) - 0.5) * desorden * 2.0;
	float barro = 1.0 - smoothstep(-0.45, 0.45, al_barro + borde);
	float arena = smoothstep(-1.5, 1.5, length(p) - radio_selva + (manchas(p * 0.2 + 40.0) - 0.5) * 6.0);

	vec3 color_h = texture(hojarasca_color, p * escala_hojarasca).rgb * tinte_hojarasca;
	vec3 color_b = texture(barro_color, p * escala_barro).rgb;
	// La textura de barro trae hojitas verdes: se apagan para que el camino
	// se lea como tierra oscura y no como pasto.
	float gris_b = dot(color_b, vec3(0.3, 0.5, 0.2));
	color_b = mix(color_b, vec3(gris_b) * vec3(1.08, 0.95, 0.85), 0.6) * tinte_barro;
	vec3 color_a = texture(arena_color, p * escala_arena).rgb * tinte_arena;
	vec3 relieve_h = texture(hojarasca_relieve, p * escala_hojarasca).rgb;
	vec3 relieve_b = texture(barro_relieve, p * escala_barro).rgb;
	vec3 relieve_a = texture(arena_relieve, p * escala_arena).rgb;
	float rugosidad_h = texture(hojarasca_rugosidad, p * escala_hojarasca).r;
	float rugosidad_b = texture(barro_rugosidad, p * escala_barro).r;
	float rugosidad_a = texture(arena_rugosidad, p * escala_arena).r;

	// Manchas grandes más claras y más oscuras, para que no se vea parejo.
	float variacion = mix(0.7, 1.12, manchas(p * 0.11 + 7.0));
	// En el barro también: manchas más oscuras (más mojadas) y parches de
	// hojarasca caída, para que el claro no sea una explanada pareja.
	float mojado = manchas(p * 0.23 + 55.0);
	// (Con 0,6 a 1,1 las manchas oscuras del claro parecían sombras duras.)
	color_b *= mix(0.82, 1.08, mojado);
	float hojas_caidas = barro * smoothstep(0.62, 0.78, manchas(p * 0.33 + 23.0)) * 0.75;
	barro -= hojas_caidas;
	vec3 color = mix(color_h * variacion, color_b, barro);
	vec3 relieve = mix(relieve_h, relieve_b, barro);
	// Todo mojado: la hojarasca un poco, el barro bastante.
	float rugosidad = mix(rugosidad_h * 0.82, rugosidad_b * mix(0.4, 0.7, mojado), barro);
	color = mix(color, color_a, arena);
	relieve = mix(relieve, relieve_a, arena);
	rugosidad = mix(rugosidad, rugosidad_a, arena);

	// Charcos: solo en el barro, donde el ruido es alto.
	// (Más grandes, más oscuros y más lisos se veían como manchas negras con
	// un borde blanco de reflejo.)
	float charco = barro * (1.0 - arena) * smoothstep(1.0 - charcos, 1.0 - charcos + 0.12, manchas(p * 1.5 + 91.0));
	color *= mix(1.0, 0.55, charco);
	rugosidad = mix(rugosidad, 0.25, charco);
	relieve = mix(relieve, vec3(0.5, 0.5, 1.0), charco);

	ALBEDO = color;
	ROUGHNESS = rugosidad;
	NORMAL_MAP = relieve;
	SPECULAR = 0.5;
	// Los charcos devuelven algo del azul del cielo aunque no les dé una luz.
	EMISSION = vec3(0.005, 0.009, 0.018) * charco;
}
