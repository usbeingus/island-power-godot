shader_type sky;
uniform float day : hint_range(0.0, 1.0) = 1.0;
uniform float cloud : hint_range(0.0, 1.0) = 0.2;
uniform float cloud_time = 0.0; // set by day_night.gd; TIME would rebuild reflections every frame
uniform sampler2D noise : hint_default_black, repeat_enable;

float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }

void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 top = mix(vec3(0.002, 0.004, 0.012), vec3(0.12, 0.3, 0.6), day);
	vec3 low = mix(vec3(0.008, 0.012, 0.028), vec3(0.5, 0.63, 0.75), day);
	vec3 col = mix(low, top, pow(h, 0.45));
	col = mix(col, vec3(0.45, 0.48, 0.52) * (0.04 + day), cloud * 0.6);
	col += step(0.997, hash(floor(EYEDIR * 220.0))) * (1.0 - day) * (1.0 - cloud) * h * 0.6;
	if (LIGHT0_ENABLED) {
		float d = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
		float disc = smoothstep(0.99985, 0.99993, d) * 5.0 + pow(d, 32.0) * 0.15;
		col += LIGHT0_COLOR * LIGHT0_ENERGY * disc * (1.0 - cloud * 0.95);
	}
	vec2 uv = EYEDIR.xz / (h + 0.25) * 0.35 + vec2(cloud_time);
	float c = smoothstep(0.75 - cloud * 0.6, 0.95 - cloud * 0.4, texture(noise, uv).r);
	col = mix(col, vec3(0.62, 0.65, 0.7) * (0.04 + day), c * smoothstep(0.0, 0.15, EYEDIR.y));
	COLOR = col;
}
