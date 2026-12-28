shader_type canvas_item;
render_mode unshaded;
// Molten rock, cut open: a white-hot skin, and dark crust below that drifts and shows the glow through its cracks.

/// 0 at rest, 1 while it boils.
uniform float unrest = 0.0;

varying vec2 at;
varying float world_x;

float hash(vec2 p) {
	uvec2 u = uvec2(ivec2(p) + 32768);
	uint h = (u.x * 1597334677u) ^ (u.y * 3812015801u);
	h ^= h >> 15u;
	h *= 2246822519u;
	h ^= h >> 13u;
	return float(h & 65535u) / 65535.0;
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = VERTEX;
	world_x = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x;
}

void fragment() {
	float swell = 5.0 + 7.0 * unrest;
	float wave = swell * (sin(world_x * 0.011 + TIME * 1.7) + 0.4 * sin(world_x * 0.027 - TIME * 2.6)) + 3.0 * noise(vec2(world_x * 0.05 + TIME * 0.6, TIME * 0.7));
	float down = at.y - 24.0 - wave;
	vec2 p = vec2(world_x * 0.0085 + TIME * 0.07, down * 0.017);
	vec2 bent = p + 0.75 * vec2(noise(p * 1.3 + vec2(0.0, TIME * 0.12)), noise(p * 1.3 + vec2(17.0, -TIME * 0.1)));
	// Cracks run where two levels of noise meet their middle.
	float wide = 1.0 - abs(noise(bent * 1.6) * 2.0 - 1.0);
	float fine = 1.0 - abs(noise(bent * 4.1 + 9.0) * 2.0 - 1.0);
	float share = clamp(down / 330.0, 0.0, 1.0);
	float skin = exp(-max(down, 0.0) / (26.0 + 22.0 * unrest));
	float heat = pow(wide, 5.0) * 0.75 + pow(fine, 6.0) * 0.3 + 0.24 * noise(bent * 2.3 + 31.0) + 0.12 * unrest;
	heat = clamp(heat * (1.0 - 0.45 * share) + 0.95 * skin, 0.0, 1.0);
	float grain = 0.75 + 0.5 * noise(vec2(world_x, down) * 0.11);
	vec3 color = mix(vec3(0.2, 0.035, 0.025) * grain, vec3(0.78, 0.13, 0.02), smoothstep(0.08, 0.42, heat));
	color = mix(color, vec3(1.0, 0.48, 0.05), smoothstep(0.35, 0.7, heat));
	color = mix(color, vec3(1.0, 0.86, 0.42), smoothstep(0.68, 1.0, heat));
	COLOR = vec4(color, smoothstep(-1.0, 1.5, down));
}
