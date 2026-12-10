shader_type spatial;
// Agua de noche: olas suaves con ruido y reflejo de la luna.
// Mar: espuma contra la arena. Río: corre hacia el este, sin espuma.

uniform vec3 color_hondo : source_color = vec3(0.01, 0.04, 0.07);
uniform vec3 color_orilla : source_color = vec3(0.03, 0.12, 0.13);
uniform float radio_isla = 70.0;
uniform float ancho_orilla = 6.0;
uniform bool es_rio = false;
uniform vec3 color_destello : source_color = vec3(0.14, 0.22, 0.36);
uniform float umbral_destello = 0.22;
// El cielo reflejado, más fuerte de costado (de noche el agua se veía negra
// como el vacío). Negro: sin reflejo, como antes.
uniform vec3 reflejo_cielo : source_color = vec3(0.0);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform sampler2D ruido_relieve : hint_normal, filter_linear_mipmap, repeat_enable;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = mundo.xz;
	float t = TIME;
	if (es_rio) {
		p.x -= t * 1.2;
	}
	vec3 n1 = texture(ruido_relieve, p * 0.04 + vec2(t * 0.012, t * 0.008)).rgb;
	vec3 n2 = texture(ruido_relieve, p * 0.07 - vec2(t * 0.01, -t * 0.014)).rgb;
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = 0.6;

	float distancia = length(p) - radio_isla;
	float cerca = es_rio ? 0.0 : 1.0 - smoothstep(0.0, ancho_orilla, distancia);
	vec3 color = mix(color_hondo, color_orilla, cerca);

	// Espuma: franjas que van y vienen contra la arena.
	float ola = sin(distancia * 2.2 - t * 1.6) * 0.5 + 0.5;
	float grumos = texture(ruido, p * 0.15 + vec2(t * 0.03)).r;
	float espuma = smoothstep(0.6, 1.0, ola * grumos + cerca * 0.5) * cerca;
	color = mix(color, vec3(0.4, 0.46, 0.46), espuma * 0.45);

	ALBEDO = color;
	ROUGHNESS = mix(0.08, 0.6, espuma);
	SPECULAR = 0.6;
	// Destellos de luna que se mueven con el agua: sin cielo que reflejar, el
	// río era una franja negra pareja.
	// Alargados a lo ancho y de borde suave. (Redondos y de borde duro
	// parecían un estampado de manchas.)
	vec2 q = p * vec2(0.35, 1.3);
	float destello = texture(ruido, q + t * vec2(0.08, 0.03)).r * texture(ruido, q * 0.7 - t * vec2(0.05, 0.06)).r;
	EMISSION = color_destello * smoothstep(umbral_destello, umbral_destello + 0.3, destello);
	float rasante = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	EMISSION += reflejo_cielo * (0.35 + 0.65 * rasante);
}
