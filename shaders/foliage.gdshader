shader_type spatial;
render_mode cull_disabled;
global uniform float wind_strength;
uniform vec3 base_color : source_color = vec3(0.12, 0.2, 0.05);
uniform vec3 tip_color : source_color = vec3(0.45, 0.55, 0.18);
uniform float fade_start = 18.0;
uniform float fade_end = 28.0;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float keep = 1.0 - smoothstep(fade_start, max(fade_end, fade_start + 0.1), distance(origin, CAMERA_POSITION_WORLD));
	float bend = 1.0 - UV.y; // UV.y = 0 at the tip
	float sway = sin(TIME * 2.0 + origin.x * 0.6 + origin.z * 0.4);
	VERTEX.x += sway * bend * bend * wind_strength * 0.18;
	VERTEX *= keep;
}

void fragment() {
	ALBEDO = mix(tip_color, base_color, UV.y);
	ROUGHNESS = 0.9;
}
