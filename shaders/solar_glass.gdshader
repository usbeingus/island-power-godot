shader_type spatial;
uniform sampler2D cells : source_color, hint_default_black;
uniform sampler2D noise : hint_default_black, repeat_enable;
instance uniform float dirt : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float n = texture(noise, UV * 2.0).r;
	float grime = smoothstep(1.0 - dirt, 1.15 - dirt, n) * step(0.001, dirt);
	ALBEDO = mix(texture(cells, UV).rgb, vec3(0.23, 0.18, 0.12), grime * 0.85);
	ROUGHNESS = mix(0.08, 0.85, grime);
	METALLIC = mix(0.35, 0.0, grime);
	SPECULAR = mix(0.7, 0.2, grime);
}
