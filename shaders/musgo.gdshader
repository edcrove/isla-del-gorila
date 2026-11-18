shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Capa de musgo que se dibuja encima de la piedra de las ruinas (va como
// "next_pass" del material de piedra): manchas verdes en lo que mira hacia
// arriba y cerca del piso, donde se junta la humedad.

uniform vec3 color_musgo : source_color = vec3(0.07, 0.13, 0.04);
uniform vec3 color_claro : source_color = vec3(0.16, 0.24, 0.07);
// Cuánto musgo hay (0 nada, 1 casi todo cubierto).
uniform float cantidad = 0.55;

varying vec3 mundo;
varying vec3 normal_mundo;

float azar(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float ruido(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(azar(i), azar(i + vec3(1, 0, 0)), u.x), mix(azar(i + vec3(0, 1, 0)), azar(i + vec3(1, 1, 0)), u.x), u.y),
		mix(mix(azar(i + vec3(0, 0, 1)), azar(i + vec3(1, 0, 1)), u.x), mix(azar(i + vec3(0, 1, 1)), azar(i + vec3(1, 1, 1)), u.x), u.y),
		u.z);
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float manchas = ruido(mundo * 1.3) * 0.6 + ruido(mundo * 4.1 + 9.0) * 0.4;
	// Más arriba de las cosas (tapas, bordes) y en la base; menos en las paredes.
	float arriba = smoothstep(0.2, 0.9, normal_mundo.y);
	float base = 1.0 - smoothstep(0.1, 1.1, mundo.y);
	float donde = clamp(0.25 + arriba * 0.55 + base * 0.45, 0.0, 1.0);
	float musgo = smoothstep(1.0 - cantidad * donde - 0.12, 1.0 - cantidad * donde + 0.08, manchas);
	ALBEDO = mix(color_musgo, color_claro, ruido(mundo * 9.0));
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	ALPHA = musgo * 0.92;
}
