shader_type sky;
// Cielo de la montaña: noche con estrellas, la luna donde está la luz y dos
// filas de picos nevados en el horizonte (pintados: no son geometría).

uniform vec3 color_cenit : source_color = vec3(0.008, 0.016, 0.05);
uniform vec3 color_horizonte : source_color = vec3(0.045, 0.08, 0.16);
uniform vec3 color_pico : source_color = vec3(0.05, 0.075, 0.13);
uniform vec3 color_pico_nevado : source_color = vec3(0.3, 0.38, 0.52);

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Onda en punta entre 0 y 1.
float pico(float x) {
	return 1.0 - abs(fract(x) - 0.5) * 2.0;
}

void sky() {
	vec3 mira = normalize(EYEDIR);
	float altura = mira.y;
	float rumbo = atan(mira.x, mira.z);
	vec3 color = mix(color_horizonte, color_cenit, smoothstep(0.0, 0.55, altura));

	// Estrellas: un punto en algunas celdas de una grilla fina.
	vec2 grilla = vec2(rumbo, asin(clamp(altura, -1.0, 1.0))) * 220.0;
	vec2 celda = floor(grilla);
	float suerte = azar(celda);
	float punto = smoothstep(0.3, 0.0, length(fract(grilla) - 0.5));
	color += vec3(0.8, 0.85, 1.0) * punto * step(0.985, suerte) * azar(celda + 3.0)
			* smoothstep(0.03, 0.25, altura);

	if (LIGHT0_ENABLED) {
		float hacia_la_luna = dot(mira, LIGHT0_DIRECTION);
		float disco = smoothstep(0.9992, 0.9996, hacia_la_luna);
		float halo = pow(max(hacia_la_luna, 0.0), 300.0) * 0.4 + pow(max(hacia_la_luna, 0.0), 24.0) * 0.07;
		color += vec3(0.95, 0.97, 1.0) * disco * 1.6 + vec3(0.4, 0.5, 0.75) * halo;
	}

	// Picos lejanos, en dos filas: nieve arriba, roca en sombra abajo. Las
	// crestas son ondas en punta; con vueltas enteras no hay costura.
	float vuelta = rumbo / TAU;
	float lejos = 0.03 + 0.2 * (0.5 * pico(vuelta * 5.0 + 0.1) + 0.32 * pico(vuelta * 11.0 + 0.37)
			+ 0.18 * pico(vuelta * 29.0 + 0.7));
	if (altura < lejos) {
		float nevado = smoothstep(lejos * 0.35, lejos * 0.9, altura);
		color = mix(color_pico, color_pico_nevado, nevado);
	}
	float cerca = 0.01 + 0.11 * (0.5 * pico(vuelta * 7.0 + 0.55) + 0.3 * pico(vuelta * 17.0 + 0.2)
			+ 0.2 * pico(vuelta * 41.0 + 0.9));
	if (altura < cerca) {
		float nevado = smoothstep(cerca * 0.3, cerca * 0.9, altura);
		color = mix(color_pico * 0.55, color_pico_nevado * 0.6, nevado);
	}
	// Bruma del valle, del horizonte para abajo.
	color = mix(color, color_horizonte * 1.2, smoothstep(0.05, -0.06, altura) * 0.9);
	COLOR = color;
}
