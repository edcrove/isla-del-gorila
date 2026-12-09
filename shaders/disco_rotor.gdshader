shader_type spatial;
// El disco borroso de un rotor a toda velocidad (ver Helicoptero): un velo
// apenas visible con una estela por aspa, más oscura en el borde que va
// adelante y que se desvanece hacia atrás, como una foto con movimiento.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

uniform int aspas = 3;
// Ángulo del dibujo (lo avanza Helicoptero) y cuánto se ve (0 a 1).
uniform float giro = 0.0;
uniform float opacidad = 1.0;
uniform vec3 color : source_color = vec3(0.08, 0.08, 0.09);

void fragment() {
	vec2 desde_centro = UV * 2.0 - 1.0;
	float radio = length(desde_centro);
	// Mismo sentido que gira el pivote (positivo sobre el eje: X va hacia -Z).
	float angulo = atan(desde_centro.y, desde_centro.x) + giro;
	float fase = fract(angulo * float(aspas) / TAU);
	// Estela corta detrás del aspa (fase 0) y una subida suave delante (fase
	// cerca de 1), sin corte entre las dos.
	float estela = max(exp(-fase * 6.0), smoothstep(0.93, 1.0, fase));
	float borde = smoothstep(1.0, 0.95, radio) * smoothstep(0.06, 0.16, radio);
	// La punta, un poco más marcada (un anillo apenas visible).
	float punta = smoothstep(0.86, 0.95, radio) * smoothstep(1.0, 0.95, radio) * 0.15;
	ALBEDO = color;
	float alfa = borde * (0.17 + 0.36 * estela + punta);
	// Visto de canto, la luz cruza más disco: como una lámina con espesor, se
	// ve más oscuro (si no, de costado el rotor desaparece).
	float de_frente = max(abs(dot(NORMAL, VIEW)), 0.2);
	ALPHA = opacidad * (1.0 - pow(1.0 - min(alfa, 0.95), 1.0 / de_frente));
}
