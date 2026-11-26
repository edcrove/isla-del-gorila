shader_type spatial;
// Suelo de la montaña: nieve en lo plano y roca en lo empinado, según la
// pendiente. El color del vértice marca lo demás: rojo, la huella del sendero
// (nieve pisada); verde, roca a la vista aunque no sea empinada (los escalones
// y la pared); azul, el hielo del río del fondo de la quebrada.

uniform vec3 color_nieve : source_color = vec3(0.6, 0.66, 0.76);
uniform vec3 color_huella : source_color = vec3(0.47, 0.53, 0.65);
uniform vec3 color_roca_clara : source_color = vec3(0.3, 0.31, 0.36);
uniform vec3 color_roca_oscura : source_color = vec3(0.1, 0.11, 0.14);
uniform vec3 color_hielo : source_color = vec3(0.42, 0.6, 0.72);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;

varying vec3 lugar;
varying vec3 normal_mundo;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// El ruido visto desde los tres ejes y mezclado según hacia dónde mira la
// cara: no se estira en las paredes.
float ruido_en(vec3 punto, vec3 peso) {
	return texture(ruido, punto.zy).r * peso.x + texture(ruido, punto.xz).r * peso.y
			+ texture(ruido, punto.xy).r * peso.z;
}

void fragment() {
	vec3 peso = abs(normal_mundo);
	peso /= peso.x + peso.y + peso.z;
	float grande = texture(ruido, lugar.xz * 0.02).r;
	float fino = ruido_en(lugar * 0.23, peso);
	// Las vetas de la roca: anchas a lo largo y finas en altura, como estratos.
	float veta = ruido_en(lugar * vec3(0.05, 0.45, 0.05), peso);
	// Cuánta nieve aguanta: toda en lo plano, nada en las paredes.
	float nieve = smoothstep(0.6, 0.8, normal_mundo.y + (grande - 0.5) * 0.3);
	// En la roca marcada queda nieve solo en manchas.
	nieve *= 1.0 - COLOR.g * smoothstep(0.3, 0.55, fino * 0.6 + grande * 0.4);
	vec3 roca = mix(color_roca_oscura, color_roca_clara, clamp(veta * 0.7 + fino * 0.5, 0.0, 1.0));
	vec3 blanco = mix(color_nieve, color_huella, COLOR.r * (0.6 + 0.4 * fino));
	blanco *= 0.92 + 0.16 * fino;
	vec3 color = mix(roca, blanco, nieve);
	ALBEDO = mix(color, color_hielo * (0.85 + 0.3 * fino), COLOR.b);
	ROUGHNESS = mix(mix(0.95, 0.8, nieve), 0.25, COLOR.b);
}
