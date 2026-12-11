shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 star_color : source_color = vec3(1.0, 0.96, 0.88);
uniform float brightness = 2.5;
uniform float phase = 0.0;
uniform float highlight = 0.0;
uniform vec3 highlight_color : source_color = vec3(0.45, 0.95, 1.0);

void fragment() {
	float twinkle = 0.82 + 0.18 * sin(TIME * 3.1 + phase) * sin(TIME * 1.7 + phase * 2.3);
	vec3 col = mix(star_color, highlight_color, highlight);
	ALBEDO = col * brightness * twinkle * (1.0 + highlight * 1.5);
}
