// The picture on the home screen: a golden star, and thorny roots around it. 0 is the front, 1 the night behind it.

float star_at(vec3 p) {
	vec3 f = fan(turn_z(p, 1.5708), 5.0);
	float d = f.x * 0.392 + abs(f.y) * 0.92 - 0.215 + 0.62 * abs(p.z);
	return smax(d * 0.74, length(p) - 0.62, 0.1) - 0.075;
}
float leaf_at(vec3 p, float a, float turn, float size) {
	vec3 q = turn_z(turn_z(p, a) - vec3(1.06, 0.0, 0.16), turn);
	float t = clamp(q.x / size, 0.0, 1.0);
	float vein = 0.012 * abs(q.y) * sin((q.x - abs(q.y) * 0.8) * 60.0);
	return max(max(abs(q.z - 0.22 * q.x + 0.9 * q.x * q.x / size * 0.4 + 0.5 * abs(q.y) * (1.0 - t)) - 0.014 - vein, abs(q.y) - size * 0.34 * pow(max(sin(pow(t, 0.8) * 3.1416), 0.0), 0.8)), max(-q.x, q.x - size)) * 0.55;
}
vec2 map(vec3 p) {
	if (variant == 1) { return vec2(p.z, 9.0); }
	vec2 best = vec2(star_at(p - vec3(0.0, 0.0, 0.05)), 1.0);
	float a = atan(p.y, p.x);
	vec2 q = vec2(length(p.xy) - 1.0, p.z);
	float wood = 1e5;
	for (int i = 0; i < 3; i++) {
		float w = 4.0 * a + 2.0944 * float(i);
		float r = 0.115 + 0.022 * sin(3.0 * a + float(i) * 2.0);
		vec2 c = 0.135 * vec2(cos(w), sin(w));
		wood = smin(wood, length(q - c) - r, 0.035);
	}
	if (wood < 0.2) { wood -= 0.02 * vnoise(vec3(a * 5.0, q * 12.0)) + 0.012 * vnoise(vec3(a * 14.0, q * 30.0)); }
	best = join(best, vec2(wood * 0.7, 2.0));
	// Thorns, all pointing at whoever reaches for the star.
	vec3 f = fan(turn_z(p, 0.18), 11.0);
	float own = hash11(floor((atan(p.y, p.x) - 0.18) / (6.2831853 / 11.0) + 0.5) + 20.0);
	float reach = 0.34 + 0.12 * own;
	vec2 t = bend(f, vec3(0.93, 0.0, 0.1), vec3(0.93 - reach * 0.5, 0.05, 0.3), vec3(0.93 - reach, -0.02, 0.24), 0.085, 0.006);
	best = join(best, vec2(t.x * 0.85, 3.0 + 0.9 * t.y));
	vec3 g = fan(turn_z(p, 0.45), 7.0);
	vec2 u = bend(g, vec3(1.08, 0.0, 0.08), vec3(1.2, 0.05, 0.16), vec3(1.33, -0.05, 0.12), 0.06, 0.006);
	best = join(best, vec2(u.x * 0.85, 3.0 + 0.9 * u.y));
	best = join(best, vec2(min(leaf_at(p, 1.95, 0.75, 0.5), min(leaf_at(p, 2.25, 0.1, 0.42), leaf_at(p, 1.72, 1.3, 0.36))), 4.0));
	best = join(best, vec2(min(leaf_at(p, -0.9, -0.2, 0.44), leaf_at(p, -0.68, 0.55, 0.34)), 4.0));
	return best;
}
float grown(vec2 p, float x, float wide, float top) {
	float w = wide * (1.0 + 0.7 * smoothstep(0.0, -1.9, p.y)) + 0.05 * sin(p.y * 3.0 + x * 9.0);
	return smoothstep(0.02, -0.02, abs(p.x - x - 0.08 * sin(p.y * 1.4 + x * 5.0)) - w) * step(p.y, top);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 8.5) {
		// Dusk between old trees, and the light of the star on the mist.
		vec2 q = p.xy;
		float r = length(q);
		vec3 c = mix(rgb(0x3a1c78), rgb(0x0e0a30), smoothstep(-1.0, 2.0, q.y));
		c = mix(c, rgb(0x146a78), smoothstep(-0.3, -2.3, q.y) * 0.7);
		c += rgb(0xff8a20) * 0.75 * exp(-r * r * 1.7) + rgb(0xb03a68) * 0.32 * exp(-r * r * 0.5);
		float mist = 0.5 + 0.5 * fbm(vec3(q * vec2(0.7, 1.5), 3.0));
		c *= 0.8 + 0.45 * mist;
		float far = max(grown(q, -1.25, 0.12, 9.0), max(grown(q, 1.12, 0.1, 9.0), grown(q, 0.25, 0.07, 9.0)));
		c = mix(c, c * 0.45 + rgb(0x1a1040) * 0.3, far * 0.7);
		float near = max(grown(q, -1.95, 0.3, 9.0), grown(q, 1.9, 0.34, 9.0));
		c = mix(c, rgb(0x07051a), near * 0.88);
		for (int i = 0; i < 26; i++) {
			vec2 at = (vec2(hash11(float(i) * 3.1), hash11(float(i) * 7.7)) * 2.0 - 1.0) * 2.1;
			float size = 0.012 + 0.03 * hash11(float(i) * 1.7);
			c += vec3(1.0, 0.75, 0.3) * 0.9 * exp(-pow(length(q - at) / size, 2.0) * 0.6) * smoothstep(0.7, 1.3, length(at));
		}
		Skin s = mat(vec3(0.0), 1.0);
		s.glow = c * 0.8;
		return s;
	}
	vec3 warm = vec3(1.0, 0.55, 0.12) * 0.75 * exp(-pow(max(length(p.xy) - 0.45, 0.0), 2.0) * 9.0);
	if (id > 3.95) {
		Skin s = flesh(mix(rgb(0x1e5a1c), rgb(0x8cc83c), 0.5 + 0.5 * vnoise(p * 5.0)), 0.3, 0.6);
		return s;
	}
	if (id > 2.95) {
		float t = (id - 3.0) / 0.9;
		Skin s = flesh(mix(rgb(0x4a0a1c), rgb(0xff5060), smoothstep(0.1, 0.95, t)), 0.16, 0.25);
		s.glow = s.color * warm * 0.8;
		return s;
	}
	if (id > 1.5) {
		float a = atan(p.y, p.x);
		vec3 c = mix(rgb(0x2c1a14), rgb(0x9a6c48), 0.5 + 0.55 * vnoise(vec3(a * 14.0, length(p.xy) * 26.0, p.z * 26.0)));
		c = mix(c, rgb(0x5a8a34), 0.75 * smoothstep(0.35, 0.8, n.y * 0.7 + 0.5 * vnoise(p * 4.0)));
		Skin s = mat(c, 0.7);
		s.glow = c * warm * 1.5;
		return s;
	}
	Skin s = metal(rgb(0xffa010), 0.2);
	s.glow = vec3(1.0, 0.38, 0.0) * (0.42 + 0.25 * smoothstep(0.7, 0.0, length(p.xy)));
	return s;
}
