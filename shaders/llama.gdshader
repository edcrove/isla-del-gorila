shader_type spatial;
// Llama de antorcha, toda procedural: un cuadro vertical que mira a la cámara
// (gira solo en el eje vertical) con fuego, chispas y humo dibujados encima.
// La llama nace en y = 0; el cuadro empieza un poco más abajo (DEBAJO).
// El viento (metros por segundo, en el mundo) lo inclina: más arriba, más.
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform, depth_draw_never;

// Lo comparten todas las antorchas: lo cambia la nevada de la montaña.
uniform vec3 viento = vec3(0.0);
// Una por antorcha, para que no titilen todas juntas (Antorcha.gd usa la
// misma cuenta para la luz).
instance uniform float semilla = 0.0;

varying vec2 punto;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x),
		mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * ruido(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}

// Igual que Antorcha.titilar(): entre 0 y 1, suave.
float titilar(float t, float s) {
	return 0.5 + 0.5 * (0.5 * sin(t * 7.3 + s) + 0.3 * sin(t * 12.7 + s * 2.0) + 0.2 * sin(t * 3.1 + s * 3.0));
}

void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 a_camara = INV_VIEW_MATRIX[3].xyz - base;
	a_camara.y = 0.0;
	a_camara = length(a_camara) > 0.001 ? normalize(a_camara) : vec3(0.0, 0.0, 1.0);
	vec3 derecha = vec3(a_camara.z, 0.0, -a_camara.x);
	punto = VERTEX.xy;
	// Abajo de la base (y < 0) el cuadro sigue un poco, tapado por la cabeza,
	// para que el resplandor no termine en un corte recto.
	float h = max(VERTEX.y, 0.0);
	vec3 mundo = base + derecha * VERTEX.x + vec3(0.0, VERTEX.y, 0.0);
	// El viento la tumba hacia donde sopla (el humo, mucho más).
	mundo += vec3(viento.x, 0.0, viento.z) * 0.05 * pow(h, 1.4);
	// Sin viento, igual se mece apenas.
	mundo += derecha * sin(TIME * 1.9 + semilla) * 0.03 * h * h;
	VERTEX = (VIEW_MATRIX * vec4(mundo, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(a_camara, 0.0)).xyz);
}

void fragment() {
	float t = TIME;
	float s = semilla;
	float rafaga = clamp(length(viento.xz) / 9.0, 0.0, 1.0);
	float tit = titilar(t, s);
	float alto = 0.62 * (0.85 + 0.3 * tit) * (1.0 - 0.3 * rafaga);
	vec2 p = punto;
	float yn = p.y / alto;

	// Fuego: una gota que se angosta hacia arriba, comida por ruido que sube.
	float n1 = fbm(vec2(p.x * 9.0, p.y * 5.0 - t * (4.0 + 3.0 * rafaga)) + s);
	float n2 = fbm(vec2(p.x * 18.0 + 3.0, p.y * 10.0 - t * 7.0) + s * 1.3);
	float x = p.x + (n1 - 0.5) * 0.22 * clamp(yn, 0.0, 1.5);
	float ancho = 0.14 * pow(clamp(1.0 - yn, 0.0, 1.0), 0.75) * (0.55 + 0.45 * smoothstep(-0.1, 0.18, yn));
	float i = 1.0 - abs(x) / max(ancho, 0.001);
	i -= (n2 - 0.35) * 0.9 * smoothstep(0.1, 1.0, yn);
	i *= smoothstep(-0.1, 0.02, p.y);
	// Sin esto, arriba de la punta quedaba una línea finita hasta el cielo.
	i *= smoothstep(1.05, 0.8, yn);
	i = clamp(i, 0.0, 1.0);
	// Rojo en los bordes, naranja, y el centro casi blanco (pasa del 1: brilla).
	vec3 fuego = mix(vec3(0.75, 0.09, 0.02) * 2.0, vec3(1.0, 0.42, 0.06) * 3.5, smoothstep(0.05, 0.45, i));
	fuego = mix(fuego, vec3(1.0, 0.88, 0.55) * 5.0, smoothstep(0.55, 0.9, i));
	float a_fuego = smoothstep(0.0, 0.18, i);

	// Chispas: seis puntitos que suben y se apagan, cada uno a su ritmo.
	float chispas = 0.0;
	for (int k = 0; k < 6; k++) {
		float fk = float(k);
		float periodo = 0.9 + azar(vec2(s, fk)) * 0.9;
		float fase = t / periodo + azar(vec2(fk, s));
		float vida = fract(fase);
		float vuelta = floor(fase);
		float x0 = (azar(vec2(vuelta, fk + s)) - 0.5) * 0.14 + sin(vida * 9.0 + fk * 2.0) * 0.04 * vida;
		float y0 = alto * 0.5 + vida * (0.7 + azar(vec2(fk, vuelta)) * 0.6);
		float d = length(p - vec2(x0, y0));
		// No todas las vueltas sale chispa.
		chispas += smoothstep(0.016, 0.004, d) * (1.0 - vida) * step(azar(vec2(vuelta * 1.3, fk + s)), 0.65);
	}
	chispas = clamp(chispas, 0.0, 1.0);

	// Humo: una columna que se abre al subir y se deshace.
	float y_humo = p.y - alto * 0.75;
	float nh = fbm(vec2(p.x * 4.0, p.y * 2.5 - t * (1.1 + rafaga)) + s * 0.7);
	float ancho_humo = 0.05 + 0.22 * max(y_humo, 0.0);
	float humo = smoothstep(1.0, 0.2, abs(p.x + (nh - 0.5) * 0.3) / ancho_humo);
	humo *= smoothstep(0.0, 0.25, y_humo) * smoothstep(1.3, 0.5, y_humo);
	humo *= smoothstep(0.35, 0.7, nh) * 0.5;
	// Abajo lo alumbra el fuego; arriba es gris oscuro.
	vec3 color_humo = mix(vec3(0.4, 0.22, 0.12), vec3(0.1, 0.095, 0.09), smoothstep(0.0, 0.5, y_humo));

	// Resplandor alrededor del fuego: de lejos la llama es chica y esto la hace leer.
	float r = length((p - vec2(0.0, alto * 0.38)) / vec2(0.32, 0.42));
	float resplandor = exp(-r * r * 2.5) * (0.22 + 0.08 * tit) * smoothstep(-0.3, -0.05, p.y);

	vec3 color = mix(vec3(1.0, 0.45, 0.12) * 2.5, color_humo, clamp(humo / max(humo + resplandor, 0.001), 0.0, 1.0));
	color = mix(color, fuego, a_fuego);
	color = mix(color, vec3(1.0, 0.6, 0.2) * 4.0, chispas);
	ALBEDO = color;
	ALPHA = clamp(max(max(a_fuego, max(humo, resplandor)), chispas), 0.0, 1.0);
}
