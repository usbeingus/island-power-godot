shader_type spatial;
instance uniform float powered : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float stripe = step(0.5, fract(UV.x * 2.0 + UV.y - TIME * powered));
	ALBEDO = mix(vec3(0.015), vec3(0.02, 0.15, 0.6), stripe);
	EMISSION = vec3(0.02, 0.2, 0.8) * stripe * (0.15 + powered * 0.35);
	ROUGHNESS = 0.45;
}
