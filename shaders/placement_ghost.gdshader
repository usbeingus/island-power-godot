shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
instance uniform float valid : hint_range(0.0, 1.0) = 1.0;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 g = abs(fract(wp.xz) - 0.5);
	float line = step(0.46, max(g.x, g.y));
	ALBEDO = mix(vec3(0.9, 0.1, 0.08), vec3(0.1, 0.9, 0.35), valid);
	ALPHA = 0.22 + line * 0.5;
}
