shader_type spatial;
// Suelo de la sabana: pasto seco con manchas de tierra roja, y tierra roja
// pareja en el sendero, la pista y la arena del elefante. El color del
// vértice lo marca: rojo, tierra; azul, barro de la aguada.
// Las texturas (Poly Haven, CC0) se proyectan desde arriba: el suelo es casi
// plano.

uniform sampler2D tierra_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tierra_relieve : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D barro_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
// Tierra roja con piedritas (Poly Haven, CC0) para el sendero, la arena y las
// peladas. Sin ella, la textura de arriba teñida de rojo.
uniform sampler2D laterita_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D laterita_relieve : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool con_laterita = false;
uniform float metros_laterita = 3.0;
uniform vec3 tinte_tierra : source_color = vec3(0.72, 0.36, 0.2);
uniform vec3 tinte_pasto : source_color = vec3(0.74, 0.6, 0.3);
uniform vec3 tinte_pasto_viejo : source_color = vec3(0.5, 0.45, 0.24);
uniform vec3 tinte_barro : source_color = vec3(0.3, 0.21, 0.13);
// Cuántos metros mide cada repetición de la textura.
uniform float metros = 4.0;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = mundo.xz / metros;
	vec3 textura = texture(tierra_color, uv).rgb;
	float luz = dot(textura, vec3(0.333));
	float grande = texture(ruido, mundo.xz * 0.013).r;
	float chico = texture(ruido, mundo.xz * 0.09).r;
	vec3 pasto = mix(tinte_pasto_viejo, tinte_pasto, smoothstep(0.3, 0.7, grande));
	pasto *= 0.7 + 0.6 * luz + 0.15 * (chico - 0.5);
	vec3 tierra = tinte_tierra * (0.55 + 0.9 * luz);
	vec2 uv_laterita = mundo.xz / metros_laterita;
	if (con_laterita) {
		tierra = texture(laterita_color, uv_laterita).rgb * vec3(1.5, 1.08, 0.78);
	}
	// Manchas de tierra pelada entre el pasto, suaves.
	float peladas = smoothstep(0.6, 0.8, chico) * 0.5;
	float es_tierra = clamp(COLOR.r + peladas, 0.0, 1.0);
	vec3 color = mix(pasto, tierra, es_tierra);
	vec3 barro = tinte_barro * (0.6 + 0.8 * texture(barro_color, uv * 0.7).r);
	color = mix(color, barro, COLOR.b);
	ALBEDO = color;
	ROUGHNESS = mix(0.95, 0.55, COLOR.b);
	NORMAL_MAP = texture(tierra_relieve, uv).rgb;
	if (con_laterita) {
		NORMAL_MAP = mix(NORMAL_MAP, texture(laterita_relieve, uv_laterita).rgb, es_tierra);
	}
	NORMAL_MAP_DEPTH = 0.8;
}
