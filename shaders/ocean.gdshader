shader_type spatial;
uniform sampler2D noise : hint_default_black, repeat_enable;
uniform sampler2D wave_normal : hint_normal, repeat_enable;
uniform float shore_radius = 57.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(wp.x * 0.15 + TIME) * 0.12 + sin(wp.z * 0.22 + TIME * 1.3) * 0.08;
}

void fragment() {
	vec3 n1 = texture(wave_normal, wp.xz * 0.04 + TIME * 0.015).rgb;
	vec3 n2 = texture(wave_normal, wp.xz * 0.09 - TIME * 0.02).rgb;
	NORMAL_MAP = mix(n1, n2, 0.5);
	float d = length(wp.xz) - shore_radius;
	float n = texture(noise, wp.xz * 0.08 + TIME * 0.02).r;
	float foam = clamp(1.0 - smoothstep(0.0, 4.0, d + (n - 0.5) * 3.0 + sin(TIME + n * 6.0) * 0.8), 0.0, 1.0);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 water = mix(vec3(0.04, 0.2, 0.22), vec3(0.01, 0.07, 0.1), smoothstep(0.0, 14.0, d));
	ALBEDO = mix(mix(water, vec3(0.25, 0.35, 0.42), fres), vec3(0.8), foam);
	ROUGHNESS = mix(0.08, 0.8, foam);
	SPECULAR = 0.6;
}
