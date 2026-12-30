shader_type spatial;
uniform sampler2D soil : source_color, repeat_enable;
uniform sampler2D grass : source_color, repeat_enable;
uniform sampler2D noise : hint_default_black, repeat_enable;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float n = texture(noise, wp.xz * 0.03).r;
	float g = smoothstep(0.35, 0.65, COLOR.r + (n - 0.5) * 0.7); // red paint = grass
	ALBEDO = mix(texture(soil, wp.xz * 0.25).rgb, texture(grass, wp.xz * 0.35).rgb, g);
	ROUGHNESS = 0.95;
}
