shader_type spatial;
// Suelo de los niveles 4 a 8 (ver NivelAbierto): tres capas de textura
// (Poly Haven, CC0) proyectadas desde arriba, con un tinte cada una. El color
// del vértice dice cuál: rojo, el camino; azul, la tercera (sal, barro, hielo,
// ceniza o lodo, según el nivel). Sin marca, el fondo (arena, hojas, nieve).

uniform sampler2D fondo_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D fondo_relieve : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D camino_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D camino_relieve : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D extra_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 tinte_fondo : source_color = vec3(1.0);
uniform vec3 tinte_fondo_2 : source_color = vec3(0.85);
uniform vec3 tinte_camino : source_color = vec3(1.0);
uniform vec3 tinte_extra : source_color = vec3(1.0);
uniform float metros_fondo = 4.0;
uniform float metros_camino = 3.0;
uniform float metros_extra = 3.0;
uniform float rugosidad_fondo = 0.95;
uniform float rugosidad_extra = 0.9;
// Grietas (el salar, la ceniza): líneas oscuras por ruido en la tercera capa.
uniform float grietas = 0.0;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float grande = texture(ruido, mundo.xz * 0.013).r;
	float chico = texture(ruido, mundo.xz * 0.09).r;
	vec2 uv_fondo = mundo.xz / metros_fondo;
	vec3 fondo = texture(fondo_color, uv_fondo).rgb;
	fondo *= mix(tinte_fondo_2, tinte_fondo, smoothstep(0.3, 0.7, grande)) * (0.85 + 0.3 * (chico - 0.5));
	vec2 uv_camino = mundo.xz / metros_camino;
	vec3 camino = texture(camino_color, uv_camino).rgb * tinte_camino;
	vec2 uv_extra = mundo.xz / metros_extra;
	vec3 extra = texture(extra_color, uv_extra).rgb * tinte_extra;
	if (grietas > 0.0) {
		float g = texture(ruido, mundo.xz * 0.35).r;
		float linea = 1.0 - smoothstep(0.0, 0.035, abs(g - 0.5));
		extra *= 1.0 - linea * grietas;
	}
	float es_camino = clamp(COLOR.r, 0.0, 1.0);
	float es_extra = clamp(COLOR.b, 0.0, 1.0);
	vec3 color = mix(fondo, camino, es_camino);
	color = mix(color, extra, es_extra);
	ALBEDO = color;
	ROUGHNESS = mix(rugosidad_fondo, rugosidad_extra, es_extra);
	NORMAL_MAP = mix(texture(fondo_relieve, uv_fondo).rgb, texture(camino_relieve, uv_camino).rgb, es_camino);
	NORMAL_MAP_DEPTH = 0.8;
}
