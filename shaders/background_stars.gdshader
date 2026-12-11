shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float horizon_y = 1.6;

varying float world_y;

void vertex() {
	POINT_SIZE = 1.5 + COLOR.a * 2.5;
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float twinkle = 0.7 + 0.3 * sin(TIME * (1.0 + COLOR.r * 3.0) + COLOR.g * 50.0);
	float above = smoothstep(horizon_y - 0.1, horizon_y + 0.5, world_y);
	ALBEDO = vec3(0.85, 0.9, 1.0) * (0.4 + COLOR.b) * twinkle;
	ALPHA = clamp(COLOR.b * 1.3, 0.0, 1.0) * above;
}
