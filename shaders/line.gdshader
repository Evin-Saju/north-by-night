shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 line_color : source_color = vec3(0.45, 0.75, 1.0);
uniform float intensity = 1.6;
uniform float alpha = 1.0;

void fragment() {
	ALBEDO = line_color * intensity;
	ALPHA = alpha * 0.85;
}
