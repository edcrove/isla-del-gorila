shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Matas de pasto seco de la sabana: cada mata son dos láminas cruzadas, y
// las hojas se dibujan acá (sin textura): finas, de alto distinto, más
// claras en la punta. Se mecen con el viento, más arriba que abajo.

uniform vec3 color_base : source_color = vec3(0.42, 0.34, 0.16);
uniform vec3 color_punta : source_color = vec3(0.88, 0.74, 0.44);
uniform float hojas = 24.0;
uniform float viento = 0.12;

float azar(float n) {
	return fract(sin(n * 91.345) * 47453.5453);
}

void vertex() {
	float alto = 1.0 - UV.y;
	vec3 lugar = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float ola = sin(TIME * 1.6 + lugar.x * 0.35 + lugar.z * 0.21) + 0.5 * sin(TIME * 2.7 + lugar.z * 0.6);
	VERTEX.x += ola * viento * alto * alto;
	VERTEX.z += ola * viento * 0.5 * alto * alto;
}

void fragment() {
	float columna = floor(UV.x * hojas);
	float dentro = fract(UV.x * hojas);
	float alto_hoja = 0.45 + 0.55 * azar(columna + 3.0);
	float alto = 1.0 - UV.y;
	// La hoja se afina hacia la punta y se inclina un poco hacia un costado.
	float inclinada = dentro + (azar(columna + 7.0) - 0.5) * alto * 0.8;
	// Finas: con hojas anchas, de cerca parecían triángulos de cartón.
	float ancho = 0.16 * (1.0 - alto / alto_hoja) + 0.04;
	float hoja = step(abs(inclinada - 0.5), ancho) * step(alto, alto_hoja);
	if (hoja < 0.5) {
		discard;
	}
	float tono = azar(columna + 11.0);
	ALBEDO = mix(color_base, color_punta, clamp(alto / alto_hoja, 0.0, 1.0)) * (0.8 + 0.35 * tono);
	ROUGHNESS = 0.9;
	BACKLIGHT = vec3(0.35, 0.28, 0.12);
}
