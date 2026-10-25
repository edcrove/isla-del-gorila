shader_type spatial;
// Ropa del explorador con otro color: las partes verdes de la textura (camisa y
// pantalón) se tiñen con "tinte"; el cuero, los cinturones y las botas quedan
// como están.

uniform sampler2D textura : source_color, filter_linear_mipmap;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap;
uniform vec3 tinte : source_color = vec3(0.5, 0.45, 0.3);

void fragment() {
	vec3 color = texture(textura, UV).rgb;
	// La textura llega en valores lineales: para medir "qué tan verde" y el
	// brillo se pasa a valores de pantalla (aprox. sRGB).
	vec3 pantalla = pow(color, vec3(1.0 / 2.2));
	float verde = smoothstep(0.08, 0.22, (pantalla.g - max(pantalla.r, pantalla.b)) / max(pantalla.g, 0.001));
	float luz = dot(pantalla, vec3(0.299, 0.587, 0.114));
	vec3 tenido = tinte * clamp(luz / 0.38, 0.3, 1.5);
	ALBEDO = mix(color, tenido, verde);
	NORMAL_MAP = texture(relieve, UV).rgb;
	vec3 o = texture(orm, UV).rgb;
	AO = o.r;
	ROUGHNESS = o.g;
	METALLIC = o.b;
}
