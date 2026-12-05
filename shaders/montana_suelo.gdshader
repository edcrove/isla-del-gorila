shader_type spatial;
// Suelo de la montaña: nieve en lo plano y roca en lo empinado, según la
// pendiente. El color del vértice marca lo demás: rojo, la huella del sendero
// (nieve pisada); verde, roca a la vista aunque no sea empinada (los escalones
// y la pared); azul, el hielo del río del fondo de la quebrada.
// Las mallas sin color de vértice (las rocas sueltas y las trepables) usan
// "marcas" en su lugar.
// Las texturas (Poly Haven, CC0) se ven desde los tres ejes y se mezclan según
// hacia dónde mira la cara: no hace falta preparar coordenadas UV.

uniform vec3 tinte_nieve : source_color = vec3(0.7, 0.77, 0.9);
uniform vec3 tinte_huella : source_color = vec3(0.55, 0.62, 0.77);
uniform vec3 tinte_roca : source_color = vec3(0.6, 0.62, 0.7);
uniform bool usar_color_del_vertice = true;
uniform vec3 marcas = vec3(0.0, 1.0, 0.0);
// Cuántos metros mide cada repetición de la textura.
uniform float metros_nieve = 6.0;
// Desde qué inclinación se agarra la nieve (lo que mira para arriba): en el
// suelo, solo en lo casi plano; en las rocas que se trepan, también en las
// caras de los bloques que miran un poco para arriba (como en la referencia).
uniform float nieve_desde = 0.74;
uniform float nieve_hasta = 0.86;
// Cuánto varía eso de un lugar a otro (manchas de nieve en vez de una línea).
uniform float nieve_manchas = 0.0;
uniform float metros_roca = 6.0;
// Cuánto de la textura se ve: 0, un color parejo; 1, la textura tal cual.
uniform float contraste_nieve = 0.3;
uniform float color_de_la_roca = 0.4;
uniform float contraste_roca = 1.6;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform sampler2D nieve_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nieve_relieve : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nieve_rugosidad : filter_linear_mipmap_anisotropic, repeat_enable;
// La cara de roca va en lo vertical; las rocas vistas desde el aire, arriba.
uniform sampler2D roca_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roca_relieve : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roca_rugosidad : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roca_arriba_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roca_arriba_relieve : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roca_arriba_rugosidad : filter_linear_mipmap_anisotropic, repeat_enable;
// El hielo del río (ambientCG, CC0): solo se ve desde arriba, es plano.
uniform sampler2D hielo_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hielo_relieve : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hielo_rugosidad : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tinte_hielo : source_color = vec3(0.75, 0.85, 0.95);
uniform float metros_hielo = 5.0;

varying vec3 lugar;
varying vec3 normal_mundo;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// El ruido visto desde los tres ejes.
float ruido_en(vec3 punto, vec3 peso) {
	return texture(ruido, punto.zy).r * peso.x + texture(ruido, punto.xz).r * peso.y
			+ texture(ruido, punto.xy).r * peso.z;
}

// Una textura vista desde los tres ejes. "arriba" reemplaza a la de los
// costados en la proyección desde el cielo.
vec4 tres_ejes(sampler2D costados, sampler2D arriba, vec3 punto, vec3 peso) {
	return texture(costados, punto.zy) * peso.x + texture(arriba, punto.xz) * peso.y
			+ texture(costados, punto.xy) * peso.z;
}

// El relieve de un mapa de normales (de él se usan el rojo y el verde).
vec3 relieve(vec4 muestra) {
	vec2 xy = muestra.rg * 2.0 - 1.0;
	return vec3(xy, sqrt(max(1.0 - dot(xy, xy), 0.0)));
}

// La normal con relieve, en el mundo: cada proyección inclina la normal en sus
// dos ejes (mezcla "whiteout").
vec3 normal_tres_ejes(sampler2D costados, sampler2D arriba, vec3 punto, vec3 peso, vec3 n) {
	vec3 rx = relieve(texture(costados, punto.zy));
	vec3 ry = relieve(texture(arriba, punto.xz));
	vec3 rz = relieve(texture(costados, punto.xy));
	rx = vec3(rx.xy + n.zy, abs(rx.z) * n.x);
	ry = vec3(ry.xy + n.xz, abs(ry.z) * n.y);
	rz = vec3(rz.xy + n.xy, abs(rz.z) * n.z);
	return normalize(rx.zyx * peso.x + ry.xzy * peso.y + rz.xyz * peso.z);
}

void fragment() {
	vec3 n = normalize(normal_mundo);
	vec3 peso = pow(abs(n), vec3(4.0));
	peso /= peso.x + peso.y + peso.z;
	vec3 marca = usar_color_del_vertice ? COLOR.rgb : marcas;
	// El hielo es solo el del fondo, que es plano: las paredes de la quebrada
	// son de piedra.
	marca.b *= smoothstep(0.75, 0.9, n.y);
	float grande = texture(ruido, lugar.xz * 0.02).r;
	float fino = ruido_en(lugar * 0.23, peso);
	// Cuánta nieve aguanta: toda en lo plano, nada en las paredes.
	// Las paredes quedan de piedra: la nieve se agarra recién donde la ladera
	// es suave, sin chorrear por la cara.
	float nieve = smoothstep(nieve_desde, nieve_hasta, n.y + (grande - 0.5) * 0.2 + (fino - 0.5) * nieve_manchas);
	// En la roca marcada queda nieve solo en manchas.
	nieve *= 1.0 - marca.g * smoothstep(0.3, 0.55, fino * 0.6 + grande * 0.4);

	vec3 en_nieve = lugar / metros_nieve;
	vec3 en_roca = lugar / metros_roca;
	vec3 blanco = tres_ejes(nieve_color, nieve_color, en_nieve, peso).rgb;
	// La textura trae pisadas oscuras que repetidas parecen gusanos: se dejan
	// apenas insinuadas.
	blanco = mix(vec3(0.82), blanco, contraste_nieve);
	blanco *= mix(tinte_nieve, tinte_huella, marca.r * (0.6 + 0.4 * fino));
	vec3 roca = tres_ejes(roca_color, roca_arriba_color, en_roca, peso).rgb;
	// Las texturas son de roca parda: en la montaña, gris azulada.
	float luz_roca = dot(roca, vec3(0.3, 0.59, 0.11));
	roca = mix(vec3(luz_roca), roca, color_de_la_roca);
	// Más contraste: grietas oscuras y caras claras, que se lean como piedra.
	roca = max(vec3(0.0), (roca - 0.35) * contraste_roca + 0.35) * tinte_roca;
	// Manchas grandes, para que la roca no se vea igual en toda la pared.
	roca *= 0.8 + 0.4 * grande;
	vec3 color = mix(roca, blanco, nieve);
	vec2 en_hielo = lugar.xz / metros_hielo;
	vec3 hielo = texture(hielo_color, en_hielo).rgb * tinte_hielo;
	ALBEDO = mix(color, hielo, marca.b);

	float rugosidad_nieve = tres_ejes(nieve_rugosidad, nieve_rugosidad, en_nieve, peso).r;
	float rugosidad_roca = tres_ejes(roca_rugosidad, roca_arriba_rugosidad, en_roca, peso).r;
	float rugosidad_hielo = texture(hielo_rugosidad, en_hielo).r * 0.6;
	ROUGHNESS = mix(mix(rugosidad_roca, rugosidad_nieve, nieve), rugosidad_hielo, marca.b);

	vec3 con_nieve = normal_tres_ejes(nieve_relieve, nieve_relieve, en_nieve, peso, n);
	vec3 con_roca = normal_tres_ejes(roca_relieve, roca_arriba_relieve, en_roca, peso, n);
	vec3 r_hielo = relieve(texture(hielo_relieve, en_hielo));
	vec3 con_hielo = normalize(vec3(r_hielo.x, r_hielo.z, r_hielo.y) * 0.5 + n * 0.5);
	vec3 normal_final = normalize(mix(mix(con_roca, con_nieve, nieve), con_hielo, marca.b));
	NORMAL = normalize((VIEW_MATRIX * vec4(normal_final, 0.0)).xyz);
}
