// Things people made, and food.

float cloth(vec3 p) { return 0.006 * sin(p.x * 90.0) * sin(p.y * 90.0); }

#ifdef COIL
// A steel spring, 1 wide and pose.x high, standing on y = 0.
vec2 map(vec3 p) {
	float a = atan(p.z, p.x) / 6.2831853;
	float pitch = pose.x / 6.0;
	float y = p.y / pitch - a;
	y = (y - clamp(round(y), 0.0, 5.0)) * pitch;
	return vec2(length(vec2(length(p.xz) - 0.4, y)) * 0.8 - 0.06, 1.0);
}
Skin skin(vec3 p, vec3 n, float id) { return metal(mix(rgb(0xc8ccd4), rgb(0x7a5a44), smoothstep(0.1, 0.6, vnoise(p * 4.0)) * 0.5), 0.24); }
#endif

#ifdef PLATE
// variant 0: the plate of a spring, with a leather cushion; 1: its brass foot. 2 wide.
vec2 map(vec3 p) {
	if (variant == 0) {
		vec2 best = vec2(drum(p, 0.97, 0.05, 0.03), 1.0);
		best = join(best, vec2(ring(p - vec3(0.0, 0.02, 0.0), 0.96, 0.05), 1.0));
		float a = atan(p.z, p.x);
		best = join(best, vec2(egg(p - vec3(0.0, 0.08, 0.0), vec3(0.88, 0.13, 0.88)) + 0.012 * abs(sin(a * 6.0)), 2.0));
		return join(best, vec2(egg(p - vec3(0.0, 0.2, 0.0), vec3(0.1, 0.04, 0.1)), 1.0));
	}
	vec2 best = vec2(drum(p, 0.98, 0.1, 0.05), 1.0);
	best = join(best, vec2(ring(p - vec3(0.0, 0.09, 0.0), 0.9, 0.05), 1.0));
	vec3 q = fan_y(p, 12.0);
	return join(best, vec2(ball(q - vec3(0.98, 0.0, 0.0), 0.05), 3.0));
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return metal(rgb(0x5a4a3a), 0.4); }
	if (id > 1.5) { return mat(rgb(0x9a2418) * (0.8 + 0.4 * vnoise(p * 9.0)) * (0.85 + 0.2 * vnoise(p * 40.0)), 0.38); }
	return metal(mix(rgb(0xd8a448), rgb(0x6a4a24), smoothstep(0.0, 0.5, vnoise(p * 5.0)) * 0.6), 0.28);
}
#endif

#ifdef GLOVE
// A worn leather boxing glove that points to the right.
vec2 map(vec3 p) {
	float d = egg(p - vec3(0.3, 0.08, 0.0), vec3(0.72, 0.56, 0.5));
	d = smin(d, egg(p - vec3(0.42, -0.2, 0.0), vec3(0.52, 0.34, 0.46)), 0.12);
	d = smin(d, rod(p, vec3(-0.42, 0.0, 0.0), vec3(0.0, 0.0, 0.0), 0.36, 0.42), 0.15);
	float thumb = bend(p, vec3(-0.12, -0.02, 0.4), vec3(0.2, -0.2, 0.62), vec3(0.56, -0.08, 0.5), 0.2, 0.15).x;
	d = min(d, thumb);
	d += 0.012 * vnoise(p * 7.0) + 0.018 * smoothstep(0.03, 0.0, abs(p.y - 0.06 - 0.08 * sin(p.x * 3.0))) * step(0.0, 0.3 - p.z);
	vec2 best = vec2(d, 1.0);
	float cuff = max(rod(p, vec3(-0.85, 0.0, 0.0), vec3(-0.3, 0.0, 0.0), 0.42, 0.4), max(-p.x - 0.82, p.x + 0.36)) - 0.02;
	best = join(best, vec2(cuff + 0.015 * abs(sin(p.x * 24.0)), 2.0));
	for (int i = 0; i < 4; i++) { best = join(best, vec2(rod(p, vec3(-0.76 + 0.12 * float(i), 0.12, 0.42), vec3(-0.66 + 0.12 * float(i), -0.12, 0.43), 0.025, 0.025), 3.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return mat(rgb(0x3a2418), 0.7); }
	if (id > 1.5) { return mat(rgb(0xd8c8a8) * (0.85 + 0.2 * vnoise(p * 12.0)), 0.7); }
	float worn = smoothstep(0.1, 0.6, fbm(p * 4.0) + 0.3 * p.x);
	return mat(mix(rgb(0xa01818), rgb(0x7a2a1c), worn) * (0.88 + 0.2 * vnoise(p * 30.0)), 0.3 + 0.2 * worn);
}
#endif

#ifdef CLOCK
// A brass alarm clock. variant 0: asleep, 1: awake, 2: one of its feet, a brass claw.
vec2 map(vec3 p) {
	if (variant == 2) {
		float d = rod(p, vec3(-0.25, 0.55, 0.0), vec3(-0.12, 0.05, 0.0), 0.1, 0.08);
		d = smin(d, egg(p - vec3(0.02, -0.06, 0.0), vec3(0.22, 0.11, 0.16)), 0.08);
		for (int i = 0; i < 3; i++) { d = smin(d, bend(p, vec3(0.1, -0.04, 0.1 * (float(i) - 1.0)), vec3(0.32, 0.04, 0.16 * (float(i) - 1.0)), vec3(0.46, -0.14, 0.18 * (float(i) - 1.0)), 0.06, 0.01).x, 0.03); }
		return vec2(d, 1.0);
	}
	vec3 q = p.xzy;
	float body = drum(q, 0.9, 0.3, 0.1);
	body = smax(body, -drum(q - vec3(0.0, 0.32, 0.0), 0.74, 0.12, 0.02), 0.02);
	vec2 best = vec2(body, 1.0);
	best = join(best, vec2(ring(q - vec3(0.0, 0.3, 0.0), 0.79, 0.055), 1.0));
	best = join(best, vec2(drum(q - vec3(0.0, 0.14, 0.0), 0.76, 0.08, 0.01), 2.0));
	best = join(best, vec2(drum(q - vec3(0.0, 0.25, 0.0), 0.05, 0.05, 0.01), 1.0));
	for (int k = 0; k < 2; k++) {
		float w = k == 0 ? 1.0 : -1.0;
		vec3 b = turn_z(p - vec3(w * 0.56, 0.96, 0.0), -w * 0.52);
		float bell = max(abs(egg(b, vec3(0.4, 0.34, 0.4))) - 0.03, -b.y);
		best = join(best, vec2(bell, 1.0));
		best = join(best, vec2(ball(b - vec3(0.0, 0.36, 0.0), 0.06), 3.0));
		best = join(best, vec2(rod(p, vec3(w * 0.42, 0.72, 0.0), vec3(w * 0.56, 0.98, 0.0), 0.05, 0.05), 3.0));
	}
	best = join(best, vec2(rod(p, vec3(0.0, 0.85, 0.0), vec3(variant == 1 ? 0.13 : 0.0, 1.22, 0.0), 0.035, 0.035), 3.0));
	best = join(best, vec2(ball(p - vec3(variant == 1 ? 0.14 : 0.0, 1.24, 0.0), 0.085), 3.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return metal(rgb(0x3f3a38), 0.35); }
	if (id > 1.5) {
		float r = length(p.xy);
		float a = atan(p.x, p.y);
		vec3 c = rgb(0xe8dcc0) * (0.88 + 0.16 * fbm(p * 3.0));
		c = mix(c, rgb(0x8a6a44), smoothstep(0.5, 0.75, r) * 0.35);
		float tick = smoothstep(0.985, 0.995, cos(a * 12.0)) * smoothstep(0.55, 0.57, r) * smoothstep(0.7, 0.68, r);
		float fine = smoothstep(0.96, 0.99, cos(a * 60.0)) * smoothstep(0.65, 0.66, r) * smoothstep(0.7, 0.69, r);
		c = mix(c, vec3(0.02), max(tick, fine));
		Skin s = mat(c, 0.35);
		if (variant == 1) { s.glow = vec3(1.0, 0.28, 0.1) * 0.35 * smoothstep(0.75, 0.1, r); }
		return s;
	}
	float dirt = smoothstep(0.0, 0.5, vnoise(p * 3.5) + 0.4 * vnoise(p * 13.0));
	vec3 c = variant == 2 ? rgb(0xc08a3a) : mix(rgb(0xc8893a), rgb(0xb4502c), smoothstep(0.86, 0.9, length(p.xy)) * step(p.y, 0.9) * 0.6);
	return metal(mix(c, rgb(0x5a3a1c), dirt * 0.6), 0.24 + 0.2 * dirt);
}
#endif

#ifdef MAGE
// A small wizard in a heavy robe. Nobody sees his face. variant 0 waits, 1 casts, 2 is the trickster, 3 the trickster after a hit.
float robe(vec3 p, float wide) {
	float a = atan(p.z, p.x);
	float low = smoothstep(1.5, 0.0, p.y);
	float r = mix(0.3, wide, pow(low, 1.25)) + low * (0.045 * sin(a * 8.0 + p.y * 1.5) + 0.02 * sin(a * 17.0));
	return max(max(length(p.xz * vec2(1.0, 1.1)) - r, -p.y), p.y - 1.55) * 0.75;
}
vec2 wizard(vec3 p) {
	float cast = float(variant);
	vec2 best = vec2(robe(p, 0.72), 1.0);
	float cape = max(abs(length((p - vec3(-0.08, 0.0, -0.05)).xz) - mix(0.42, 0.82, smoothstep(1.5, 0.0, p.y)) - 0.05 * sin(atan(p.z, p.x) * 9.0)) - 0.025, max(p.x * 0.9 + p.z * 0.35 - 0.1, max(-p.y - 0.0, p.y - 1.45)));
	best = join(best, vec2(cape * 0.7, 2.0));
	// The face stays in the dark below the brim.
	best = join(best, vec2(egg(p - vec3(0.02, 1.62, 0.0), vec3(0.3, 0.32, 0.3)), 3.0));
	float beard = cone(vec3(p.x - 0.24 - 0.05 * sin(p.y * 4.0), 1.55 - p.y, p.z - 0.1) , 0.27, 0.02, 0.85) - 0.03 * strands(p, vec3(0.0, 1.0, 0.0), 16.0, 5.0);
	best = join(best, vec2(beard * 0.8, 4.0));
	vec3 h = turn_z(p - vec3(-0.02, 1.82, 0.0), 0.08);
	float brim = egg(h - vec3(0.0, -0.03 + 0.12 * h.x * h.x, 0.0), vec3(0.62, 0.05, 0.6));
	float t = clamp(h.y / 1.15, 0.0, 1.0);
	vec3 tip = h - vec3(-0.34 * t * t, 0.0, 0.0);
	float hat = max(length(tip.xz) - mix(0.34, 0.02, t) + 0.025 * sin(h.y * 16.0) * t, max(-h.y, h.y - 1.15)) * 0.8;
	best = join(best, vec2(smin(brim, hat, 0.08), 2.0));
	best = join(best, vec2(ring(h - vec3(0.0, 0.07, 0.0), 0.33, 0.045), 5.0));
	best = join(best, vec2(box(h - vec3(0.24, 0.08, 0.25), vec3(0.06, 0.07, 0.04), 0.02), 6.0));
	vec3 hand = mix(vec3(0.62, 0.95, 0.3), vec3(0.6, 1.4, 0.35), cast);
	best = blend(best, vec2(bend(p, vec3(0.12, 1.36, 0.2), vec3(0.4, 0.95, 0.42), hand - vec3(0.12, 0.03, 0.0), 0.14, 0.15).x * 0.9, 1.0), 0.05);
	best = join(best, vec2(egg(p - hand, vec3(0.13, 0.11, 0.1)), 7.0));
	vec3 lean = vec3(0.1 - 0.18 * cast, 1.0, 0.0);
	best = join(best, vec2(rod(p, hand - lean * (0.92 - 0.1 * cast), hand + lean * 0.75, 0.035, 0.045), 8.0));
	vec3 top = hand + lean * 0.86;
	best = join(best, vec2(ball(p - top, 0.12), 9.0));
	for (int i = 0; i < 3; i++) { vec3 w = turn_y(vec3(0.15, 0.0, 0.0), 2.09 * float(i)); best = join(best, vec2(bend(p, hand + lean * 0.68, top + w * 1.25 - vec3(0.0, 0.05, 0.0), top + w * 0.5 + vec3(0.0, 0.17, 0.0), 0.035, 0.012).x, 8.0)); }
	vec3 other = mix(vec3(0.5, 0.92, -0.3), vec3(0.72, 1.35, -0.28), cast);
	best = blend(best, vec2(bend(p, vec3(0.1, 1.36, -0.2), vec3(0.32, 0.95, -0.4), other - vec3(0.12, 0.0, 0.0), 0.14, 0.14).x * 0.9, 1.0), 0.05);
	best = join(best, vec2(egg(p - other, vec3(0.13, 0.1, 0.1)), 7.0));
	return best;
}
vec2 jester(vec3 p) {
	float hurt = variant == 3 ? 1.0 : 0.0;
	vec3 s = vec3(abs(p.x), p.yz);
	// Legs in long pointed shoes.
	float legs = rod(s, vec3(0.14, 0.95, 0.0), vec3(0.2, 0.12, 0.0), 0.15, 0.085);
	vec2 best = vec2(legs, 1.0);
	best = join(best, vec2(bend(s, vec3(0.18, 0.07, 0.02), vec3(0.5, 0.0, 0.16), vec3(0.62, 0.26, 0.16), 0.105, 0.02).x, 2.0));
	best = join(best, vec2(ball(s - vec3(0.62, 0.29, 0.16), 0.055), 3.0));
	// A quilted doublet with a skirt of points.
	float torso = smin(egg(p - vec3(0.0, 1.28, 0.0), vec3(0.32, 0.42, 0.25)), egg(p - vec3(0.0, 0.94, 0.0), vec3(0.27, 0.22, 0.23)), 0.1);
	best = join(best, vec2(torso - 0.008 * sin(p.x * 22.0 + p.y * 22.0) * sin(p.x * 22.0 - p.y * 22.0), 1.0));
	vec3 k = fan_y(p - vec3(0.0, 0.92, 0.0), 10.0);
	float point_ = max(max(abs(k.x - 0.32 + 0.3 * k.y) - 0.02, abs(k.z) - 0.11 * smoothstep(-0.26, 0.0, k.y)), max(k.y - 0.02, -k.y - 0.26));
	best = join(best, vec2(point_ * 0.7, 2.0));
	vec3 collar = fan_y(p - vec3(0.0, 1.62, 0.0), 11.0);
	best = join(best, vec2(max(abs(collar.y + 0.4 * (collar.x - 0.2)) - 0.022, max(collar.x - 0.46, abs(collar.z) - 0.42 * (0.5 - collar.x))) * 0.7, 4.0));
	// Arms wide open.
	vec3 hand = mix(vec3(0.94, 1.46, 0.12), vec3(0.72, 1.9, 0.1), hurt);
	best = join(best, vec2(smin(rod(s, vec3(0.26, 1.5, 0.0), vec3(0.6, 1.22, 0.1), 0.12, 0.1), rod(s, vec3(0.6, 1.22, 0.1), hand, 0.1, 0.07), 0.05), 1.0));
	best = join(best, vec2(ring(turn_z(s - mix(vec3(0.84, 1.4, 0.12), vec3(0.7, 1.76, 0.1), hurt), hurt > 0.5 ? 0.0 : -1.0), 0.085, 0.035), 4.0));
	float glove = egg(s - hand, vec3(0.09, 0.09, 0.05));
	for (int f = 0; f < 4; f++) { float w = (float(f) - 1.5) * 0.42 + (hurt > 0.5 ? 1.45 : 0.6); glove = smin(glove, rod(s, hand, hand + vec3(cos(w), sin(w), 0.05) * 0.18, 0.035, 0.02), 0.02); }
	best = join(best, vec2(glove, 4.0));
	// Mask and hood with three horns.
	vec3 m = p - vec3(0.0, 1.98, 0.06);
	float mask = egg(m, vec3(0.255, 0.31, 0.24));
	mask = smin(mask, rod(m, vec3(0.0, 0.06, 0.2), vec3(0.0, -0.08, 0.31), 0.03, 0.045), 0.06);
	mask = smin(mask, egg(vec3(abs(m.x) - 0.13, m.y + 0.06, m.z - 0.16), vec3(0.09, 0.07, 0.07)), 0.05);
	mask = smin(mask, egg(m - vec3(0.0, -0.27, 0.16), vec3(0.08, 0.07, 0.07)), 0.05);
	vec3 e = vec3(abs(m.x) - 0.105, m.y - 0.06, m.z - 0.22);
	mask = smax(mask, -egg(turn_z(e, 0.25), vec3(0.075, 0.042, 0.1)), 0.015);
	float grin = abs(m.y + 0.155 - 1.5 * m.x * m.x) - 0.013;
	mask = smax(mask, -max(max(grin, abs(m.x) - 0.15), 0.1 - m.z), 0.01);
	best = join(best, vec2(mask, 5.0));
	best = join(best, vec2(ball(m, 0.19), 6.0));
	float hood_ = max(egg(p - vec3(0.0, 2.02, -0.04), vec3(0.33, 0.37, 0.31)), 0.4 * abs(m.x) - (m.y - 0.13) * 0.9 + 1.4 * max(m.z, -0.1) - 0.14 - 1.2 * smoothstep(0.24, 0.3, abs(m.x)));
	best = join(best, vec2(hood_ * 0.8, 1.0));
	best = join(best, vec2(bend(s, vec3(0.16, 2.22, -0.02), vec3(0.58, 2.62, 0.0), vec3(0.74, 2.06, 0.04), 0.17, 0.03).x, 1.0));
	best = join(best, vec2(bend(p, vec3(0.0, 2.26, -0.04), vec3(-0.06, 2.85, -0.02), vec3(0.24, 2.72, 0.06), 0.16, 0.03).x, 2.0));
	best = join(best, vec2(min(ball(s - vec3(0.745, 2.0, 0.04), 0.065), ball(p - vec3(0.28, 2.7, 0.07), 0.065)), 3.0));
	return best;
}
vec2 map(vec3 p) { return variant < 2 ? wizard(p) : jester(p); }
Skin skin(vec3 p, vec3 n, float id) {
	if (variant < 2) {
		if (id > 8.5) { Skin s = mat(rgb(0x3a2a80), 0.08); s.glow = vec3(0.7, 0.4, 2.4) * (0.5 + 1.1 * float(variant)) * (0.7 + 0.6 * vnoise(p * 12.0)); return s; }
		if (id > 7.5) { return mat(wood_color(p.yxz, rgb(0x7a5634), rgb(0x2e1c10)), 0.6); }
		if (id > 6.5) { return flesh(rgb(0xb98a68), 0.55, 0.3); }
		if (id > 5.5) { return metal(rgb(0xe0b050), 0.25); }
		if (id > 4.5) { return mat(rgb(0x5a3a20), 0.6); }
		if (id > 3.5) { return flesh(rgb(0xd8d6d0) * (0.72 + 0.4 * strands(p, vec3(0.0, 1.0, 0.0), 18.0, 5.0)), 0.9, 0.4); }
		if (id > 2.5) {
			Skin s = mat(vec3(0.008), 1.0);
			vec3 q = turn_y(p - vec3(0.02, 1.62, 0.0), 0.35);
			s.glow = vec3(1.3, 1.9, 3.6) * smoothstep(0.055, 0.015, length(vec2(abs(q.z) - 0.105, q.y - 0.03))) * step(0.0, q.x);
			return s;
		}
		vec3 c = id > 1.5 ? rgb(0x2c2460) : rgb(0x44307c);
		float hem = id < 1.5 ? smoothstep(0.02, 0.0, abs(p.y - 0.13) - 0.035) : 0.0;
		c *= 0.8 + 0.25 * vnoise(p * 34.0) + 0.2 * fbm(p * 3.0);
		c = mix(c, rgb(0xc89a48), hem * (0.55 + 0.45 * step(0.0, sin(atan(p.z, p.x) * 44.0))));
		Skin s = flesh(c, 0.85, 0.25);
		s.color += rgb(0x8a78d0) * pow(1.0 - abs(n.z), 3.0) * 0.3;
		return s;
	}
	if (id > 5.5) { Skin s = mat(vec3(0.006), 1.0); s.glow = vec3(1.6, 0.2, 0.05) * smoothstep(0.04, 0.01, length(vec2(abs(p.x) - 0.105, p.y - 2.04))); return s; }
	if (id > 4.5) {
		vec3 m = p - vec3(0.0, 1.98, 0.06);
		vec3 c = rgb(0xe9e2d4) * (0.95 + 0.08 * vnoise(p * 12.0));
		vec2 e = vec2(abs(m.x) - 0.105, m.y - 0.06);
		c = mix(c, m.x > 0.0 ? rgb(0x1c2c70) : rgb(0x8a1424), smoothstep(0.012, 0.0, abs(e.x) * 1.0 + abs(e.y) * 0.62 - 0.1));
		c = mix(c, rgb(0x9a1420), smoothstep(0.02, 0.006, abs(m.y + 0.155 - 1.5 * m.x * m.x) - 0.02) * step(abs(m.x), 0.15));
		c = mix(c, rgb(0x3a3430), smoothstep(0.012, 0.0, abs(m.x + 0.12 - 0.05 * sin(m.y * 26.0))) * step(0.12, m.y) * 0.8);
		return mat(c, 0.16);
	}
	if (id > 3.5) { return flesh(rgb(0xe2dac8) * (0.9 + 0.15 * vnoise(p * 20.0)), 0.8, 0.3); }
	if (id > 2.5) { return metal(rgb(0xe8b850), 0.2); }
	bool is_red = (p.x < 0.0) != (id > 1.5);
	vec3 c = is_red ? rgb(0xa0182c) : rgb(0x1e2c7a);
	vec2 q = vec2(p.x + p.y, p.x - p.y) * 5.6;
	float line = smoothstep(0.1, 0.06, min(abs(fract(q.x) - 0.5), abs(fract(q.y) - 0.5)));
	c = mix(c, rgb(0xd8a848), line * 0.75 * step(0.8, p.y) * step(id, 1.5));
	Skin s = flesh(c * (0.82 + 0.2 * vnoise(p * 30.0)), 0.5, 0.2);
	s.color += c * pow(1.0 - abs(n.z), 2.0) * 0.8;
	return s;
}
#endif

#ifdef SIGN
// variant 0: a board, 6 wide and 1 high; 1: a post.
vec2 map(vec3 p) {
	if (variant == 1) {
		float d = box(p, vec3(0.13, 1.6, 0.12), 0.04) + 0.02 * vnoise(p * vec3(6.0, 1.5, 6.0)) + 0.012 * vnoise(p * vec3(30.0, 2.0, 30.0));
		return vec2(d, 1.0);
	}
	float d = 1e5;
	for (int i = 0; i < 2; i++) {
		vec3 q = p - vec3(i == 0 ? 0.03 : -0.04, i == 0 ? 0.235 : -0.24, 0.0);
		float ends = 0.07 * vnoise(vec3(p.x > 0.0 ? 4.0 : 9.0, q.y * 7.0, float(i))) + 0.03 * vnoise(vec3(1.0, q.y * 30.0, float(i)));
		d = min(d, box(q, vec3(2.88 + ends, 0.225 + 0.012 * sin(p.x * 2.0 + float(i)), 0.08), 0.025));
	}
	d += 0.012 * vnoise(p * vec3(1.6, 26.0, 10.0));
	vec2 best = vec2(d * 0.9, 1.0);
	for (int i = 0; i < 4; i++) { best = join(best, vec2(egg(p - vec3(i < 2 ? -2.6 : 2.6, i % 2 == 0 ? 0.23 : -0.23, 0.08), vec3(0.05, 0.05, 0.03)), 2.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 1.5) { return metal(rgb(0x4a3a34), 0.45); }
	vec3 q = variant == 1 ? p.yxz : p;
	float grain = 0.5 + 0.5 * vnoise(q * vec3(1.6, 26.0, 10.0));
	float rings = 0.5 + 0.5 * sin(q.y * 30.0 + 7.0 * vnoise(q * vec3(0.7, 3.0, 1.0)) + (p.y > 0.0 ? 3.0 : 0.0));
	vec3 c = mix(rgb(0x8a6440), rgb(0xd0a872), clamp(0.25 * rings + 0.75 * grain, 0.0, 1.0));
	c = mix(c, rgb(0x9a948a), 0.28);
	if (variant == 1) { c *= 0.55; }
	return mat(c, 0.8);
}
#endif

#ifdef CHEST
// An old chest. variant 0: shut; 1 and 2: a hermit crab lives in it; 3: a gold coin.
vec2 chest(vec3 p, float gap) {
	float low = box(p - vec3(0.0, 0.32, 0.0), vec3(0.72, 0.32, 0.46), 0.03) + 0.008 * vnoise(p * vec3(2.0, 24.0, 12.0));
	low += 0.018 * smoothstep(0.025, 0.0, abs(fract(p.y * 4.7) - 0.5) / 4.7) * step(0.0, p.z);
	vec2 best = vec2(low, 1.0);
	vec3 l = turn_x(p - vec3(0.0, 0.66, -0.46), gap) - vec3(0.0, 0.0, 0.46);
	float lid = max(length(vec2(l.y * 1.15, l.z)) - 0.46, max(-l.y, abs(l.x) - 0.72)) + 0.008 * vnoise(p * vec3(2.0, 20.0, 20.0));
	best = join(best, vec2(lid, 1.0));
	for (int i = 0; i < 3; i++) {
		float x = (float(i) - 1.0) * 0.5;
		best = join(best, vec2(box(p - vec3(x, 0.32, 0.0), vec3(0.06, 0.335, 0.48), 0.015), 2.0));
		best = join(best, vec2(max(abs(length(vec2(l.y * 1.15, l.z)) - 0.47) - 0.02, max(-l.y, abs(l.x - x) - 0.06)), 2.0));
	}
	best = join(best, vec2(box(p - vec3(0.0, 0.035, 0.0), vec3(0.75, 0.04, 0.49), 0.015), 2.0));
	best = join(best, vec2(box(p - vec3(0.0, 0.61, 0.0), vec3(0.75, 0.035, 0.49), 0.015), 2.0));
	best = join(best, vec2(box(p - vec3(0.0, 0.54, 0.5), vec3(0.12, 0.15, 0.035), 0.03), 3.0));
	vec3 r = fan(vec3(p.xy, 0.0) - vec3(0.0, 0.32, 0.0), 4.0);
	best = join(best, vec2(ball(vec3(abs(p.x) - 0.5, abs(p.y - 0.32) - 0.2, p.z - 0.48), 0.035), 3.0));
	return best;
}
vec2 map(vec3 p) {
	if (variant == 3) {
		vec3 q = p.xzy;
		vec2 best = vec2(drum(q, 0.9, 0.09, 0.03), 5.0);
		best.x = smax(best.x, -(drum(vec3(q.x, abs(q.y) - 0.1, q.z), 0.72, 0.035, 0.01)), 0.02);
		vec3 f = fan(p, 5.0);
		best.x = min(best.x, max(f.x * 0.392 + abs(f.y) * 0.92 - 0.22, abs(p.z) - 0.09));
		return best;
	}
	if (variant == 0) { return chest(p, 0.0); }
	vec3 c = turn_z(p - vec3(-0.08, 0.32, 0.0), 0.12);
	vec2 best = chest(c, -0.42);
	best = join(best, vec2(box(c - vec3(0.0, 0.6, 0.0), vec3(0.66, 0.06, 0.4), 0.02), 6.0));
	float step_ = variant == 1 ? 0.0 : 3.1416;
	for (int i = 0; i < 6; i++) {
		float side = i < 3 ? 1.0 : -0.6;
		float k = float(i % 3) - 1.0;
		float t = step_ + (i % 2 == 0 ? 0.0 : 3.1416);
		vec3 root = vec3(k * 0.42 + 0.1, 0.36, side * 0.42);
		vec3 foot = vec3(k * 0.72 + 0.14 + 0.14 * cos(t), 0.03 + 0.1 * max(sin(t + 1.57), 0.0), side * 0.72);
		vec3 knee = mix(root, foot, 0.5) + vec3(k * 0.12, 0.26, side * 0.16);
		best = join(best, vec2(min(rod(p, root, knee, 0.085, 0.07), rod(p, knee, foot, 0.07, 0.015)) - 0.01 * vnoise(p * 26.0), 4.0));
	}
	// Claws and eyes on stalks in front.
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -0.5;
		vec3 wrist = vec3(1.0, 0.42 + 0.06 * side, 0.32 * side);
		float claw = rod(p, vec3(0.62, 0.3, 0.3 * side), wrist, 0.09, 0.1);
		claw = smin(claw, egg(p - wrist - vec3(0.12, 0.04, 0.0), vec3(0.2, 0.15, 0.11)), 0.05);
		claw = smin(claw, bend(p, wrist + vec3(0.2, 0.1, 0.0), wrist + vec3(0.42, 0.18, 0.0), wrist + vec3(0.46, 0.02, 0.0), 0.075, 0.015).x, 0.03);
		claw = smin(claw, bend(p, wrist + vec3(0.2, -0.02, 0.0), wrist + vec3(0.36, -0.08, 0.0), wrist + vec3(0.45, -0.01, 0.0), 0.05, 0.012).x, 0.03);
		best = join(best, vec2(claw - 0.012 * vnoise(p * 24.0), 4.0));
		best = join(best, vec2(bend(p, vec3(0.62, 0.42, 0.14 * side), vec3(0.8, 0.6, 0.16 * side), vec3(0.86, 0.86, 0.2 * side), 0.035, 0.03).x, 4.0));
		best = join(best, vec2(ball(p - vec3(0.87, 0.9, 0.2 * side), 0.07), 7.0));
	}
	best = join(best, vec2(egg(p - vec3(0.62, 0.32, 0.05), vec3(0.24, 0.18, 0.28)) - 0.012 * vnoise(p * 22.0), 4.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 6.5) { return mat(vec3(0.01), 0.05); }
	if (id > 5.5) { Skin s = metal(rgb(0xffcc50), 0.2); s.glow = vec3(1.5, 0.8, 0.12) * (0.5 + 0.6 * vnoise(p * 14.0)); return s; }
	if (id > 4.5) { return metal(rgb(0xf2bc48) * (0.92 + 0.12 * vnoise(p * 6.0)), 0.2 + 0.1 * vnoise(p * 14.0)); }
	if (id > 3.5) { float s = vnoise(p * 9.0); return flesh(mix(mix(rgb(0xb8401c), rgb(0xe8803a), 0.5 + 0.7 * s), rgb(0xf0d0a8), smoothstep(-0.2, -0.8, n.y) * 0.6), 0.3, 0.25); }
	if (id > 2.5) { return metal(rgb(0xd8a040), 0.25); }
	if (id > 1.5) { float rust = smoothstep(0.0, 0.5, vnoise(p * 7.0)); return metal(mix(rgb(0x3c3c3e), rgb(0x5a3826), rust * 0.6), 0.4 + 0.2 * rust); }
	float grain = 0.5 + 0.5 * vnoise(p * vec3(2.0, 24.0, 16.0)) + 0.2 * vnoise(p * 3.0);
	return mat(mix(rgb(0x4a2a16), rgb(0x9a6236), clamp(grain, 0.0, 1.0)), 0.6);
}
#endif

#ifdef GIFT
// variant 0: a wrapped box in grey paper, 1: only its ribbon in gold, 2: the empty box, grey.
vec2 map(vec3 p) {
	float d = box(p, vec3(0.9, 0.9, 0.6), 0.06) + 0.012 * fbm(p * 3.0);
	d = min(d, box(p - vec3(0.0, 0.66, 0.0), vec3(0.95, 0.22, 0.65), 0.05) + 0.01 * fbm(p * 4.0));
	float band = min(box(p, vec3(0.17, 0.96, 0.67), 0.04), box(p - vec3(0.0, 0.0, 0.0), vec3(0.96, 0.15, 0.67), 0.04));
	vec3 s = vec3(abs(p.x), p.yz);
	for (int i = 0; i < 2; i++) {
		vec3 q = turn_z(s - vec3(0.36, 1.06 + 0.02 * float(i), 0.1 - 0.3 * float(i)), 0.42);
		float loop_ = max(abs(egg(q, vec3(0.38, 0.2, 0.2))) - 0.02, abs(q.z) - 0.15);
		band = min(band, loop_ * 0.8);
	}
	band = min(band, egg(p - vec3(0.0, 0.98, 0.1), vec3(0.14, 0.11, 0.16)));
	band = min(band, max(abs(bend(s, vec3(0.05, 0.95, 0.5), vec3(0.4, 0.95, 0.75), vec3(0.62, 0.62, 0.7), 0.09, 0.08).x) - 0.012, 0.6 - p.z) * 0.8);
	if (variant == 1) { return d < band ? vec2(d, 0.0) : vec2(band, 2.0); }
	if (variant == 2) { return vec2(min(d, 1e5) + 0.02 * vnoise(p * 7.0), 1.0); }
	return d < band ? vec2(d, 1.0) : vec2(band, 3.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id < 0.5 || id > 2.5) { Skin s = mat(vec3(0.0), 1.0); s.alpha = 0.0; return s; }
	if (id > 1.5) { Skin s = flesh(rgb(0xe8b040) * (0.9 + 0.12 * sin(p.x * 60.0 + p.y * 60.0)), 0.28, 0.3); s.metal = 0.35; return s; }
	if (variant == 2) { return mat(vec3(0.36 + 0.1 * vnoise(p * vec3(3.0, 40.0, 3.0))), 0.9); }
	vec2 q = fract(p.xy * 2.6 + vec2(0.5 * mod(floor(p.y * 2.6), 2.0), 0.0)) - 0.5;
	float star = smoothstep(0.14, 0.1, length(q) * (1.0 + 0.4 * cos(atan(q.y, q.x) * 5.0)));
	return mat(vec3(0.6 + 0.3 * star), 0.22);
}
#endif

#ifdef CAKE
// variant 0: the cake, 1: its candle.
vec2 map(vec3 p) {
	if (variant == 1) { return vec2(drum(p, 0.16, 0.92, 0.03) + 0.0, 5.0); }
	vec2 best = vec2(drum(p - vec3(0.0, 0.03, 0.0), 1.18, 0.05, 0.04), 1.0);
	float d = drum(p - vec3(0.0, 0.42, 0.0), 0.94, 0.34, 0.06);
	d = min(d, drum(p - vec3(0.0, 1.0, 0.0), 0.68, 0.28, 0.06));
	best = join(best, vec2(d + 0.012 * vnoise(p * 9.0), 2.0));
	float a = atan(p.z, p.x);
	for (int i = 0; i < 2; i++) {
		float r = i == 0 ? 0.95 : 0.69;
		float top = i == 0 ? 0.77 : 1.29;
		float drip = 0.13 + 0.11 * sin(a * (i == 0 ? 13.0 : 9.0) + float(i)) + 0.06 * sin(a * 5.0);
		vec3 q = p - vec3(0.0, top, 0.0);
		float ice = max(length(vec2(max(length(q.xz) - r + 0.02, 0.0), max(max(q.y - 0.0, -q.y - drip), 0.0))) - 0.05, -100.0);
		best = blend(best, vec2(ice * 0.8, 3.0), 0.01);
		vec3 k = fan_y(q, i == 0 ? 14.0 : 10.0);
		best = join(best, vec2(egg(k - vec3(r - 0.1, 0.1, 0.0), vec3(0.11, 0.1, 0.11)) + 0.02 * sin(atan(k.z, k.x - r + 0.1) * 6.0 + k.y * 20.0), 3.0));
		vec3 b = fan_y(turn_y(q, 0.22), i == 0 ? 7.0 : 5.0);
		best = join(best, vec2(ball(b - vec3(r - 0.12, 0.16, 0.0), 0.1), 4.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 4.5) { return flesh(mix(rgb(0xf4f0e8), rgb(0x3a7ac0), smoothstep(-0.1, 0.1, sin(p.y * 12.0 + atan(p.z, p.x) * 2.0))), 0.3, 0.6); }
	if (id > 3.5) { return flesh(rgb(0xb01024), 0.12, 0.35); }
	if (id > 2.5) { return flesh(rgb(0xf6e8d8), 0.4, 0.6); }
	if (id > 1.5) { float layer = smoothstep(0.03, 0.015, abs(p.y - 0.36)) + smoothstep(0.03, 0.015, abs(p.y - 0.92)); return mat(mix(rgb(0x7a4220) * (0.75 + 0.6 * vnoise(p * 24.0)), rgb(0xf0dcc0), layer), 0.95); }
	return mat(rgb(0xd8dce4), 0.12);
}
#endif

#ifdef BALLOON
// variant 0: grey latex, 1.0 around. variant 1: a hanging bench of planks, 2.4 wide.
vec2 map(vec3 p) {
	if (variant == 1) {
		vec2 best = vec2(box(p, vec3(1.18, 0.07, 0.3), 0.03) + 0.01 * vnoise(p * vec3(2.0, 20.0, 14.0)), 2.0);
		return join(best, vec2(min(ring(turn_z(vec3(abs(p.x) - 0.95, p.yz), 1.5708), 0.12, 0.03), ring(turn_z(vec3(abs(p.x) - 0.88, p.yz), 1.5708), 0.12, 0.03)), 3.0));
	}
	float d = egg(p, vec3(0.92, 0.92, 0.92));
	d = smin(d, cone(-(p - vec3(0.0, -0.82, 0.0)), 0.26, 0.05, 0.16), 0.1);
	d = min(d, cone(-(p - vec3(0.0, -0.98, 0.0)), 0.035, 0.1, 0.08));
	return vec2(d, 1.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return mat(rgb(0xb89a6a), 0.9); }
	if (id > 1.5) { return mat(mix(rgb(0x6a4224), rgb(0xc08a52), 0.5 + 0.5 * vnoise(p * vec3(2.0, 20.0, 14.0))), 0.65); }
	return flesh(vec3(0.62), 0.07, 0.75);
}
#endif

#ifdef FOOD
// 0 fruit, 1 berries, 2 star, 3 cupcake, 4 honey, 5 glimmer. Then, in the dark of a door or on a fruit: 6 and 7, eyes and teeth; 8 and 9 only teeth.
float leaf_at(vec3 p, vec3 root, float turn, float size) {
	vec3 q = turn_z(p - root, turn);
	float t = q.x / size;
	return max(max(abs(q.z + 0.5 * q.y * q.y - 0.2 * q.x * q.x) - 0.012, abs(q.y) - size * 0.26 * sin(clamp(t, 0.0, 1.0) * 3.1416)), max(-q.x, q.x - size)) * 0.7;
}
vec2 maw(vec3 p, float open, bool has_eyes) {
	vec2 best = vec2(1e5, 0.0);
	float gap = 0.1 + 0.3 * open;
	vec3 m = p - vec3(0.0, has_eyes ? -0.42 : 0.0, 0.0);
	best = join(best, vec2(egg(m, vec3(0.72, gap + 0.1, 0.12)), 21.0));
	for (int i = 0; i < 9; i++) {
		float x = (float(i) - 4.0) * 0.155;
		float arc = sqrt(max(1.0 - x * x / 0.5, 0.0));
		float size = (i % 2 == 0 ? 0.3 : 0.2) * (0.55 + 0.6 * open);
		best = join(best, vec2(bend(m, vec3(x, (gap + 0.05) * arc, 0.08), vec3(x, gap * arc * 0.5, 0.2), vec3(x * 0.94, gap * arc - size, 0.13), 0.065, 0.006).x, 20.0));
		best = join(best, vec2(bend(m, vec3(x + 0.07, -(gap + 0.05) * arc, 0.08), vec3(x + 0.07, -gap * arc * 0.5, 0.18), vec3(x * 0.94 + 0.07, -gap * arc + size * 0.85, 0.12), 0.055, 0.006).x, 20.0));
	}
	if (has_eyes) { best = join(best, vec2(egg(vec3(abs(p.x) - 0.42, p.y - 0.42, p.z), vec3(0.24, 0.2, 0.1)), 22.0)); }
	return best;
}
vec2 map(vec3 p) {
	if (variant >= 8) { return maw(p, variant == 8 ? 0.2 : 1.0, false); }
	if (variant >= 6) { return maw(p, variant == 6 ? 0.1 : 0.8, true); }
	if (variant == 0) {
		// An apple.
		float r = length(p.xz);
		float d = length(vec2(max(r - 0.22, 0.0) , p.y * 1.02 + 0.05)) - 0.62;
		d = length(vec2(r - 0.3, p.y + 0.06)) - 0.56 + 0.06 * smoothstep(0.2, -0.7, p.y);
		d = min(d, r < 0.3 ? abs(p.y + 0.06) - 0.36 - 0.6 * r * r * 2.0 : 1e5);
		vec2 best = vec2(d * 0.85, 1.0);
		best = join(best, vec2(bend(p, vec3(0.0, 0.3, 0.0), vec3(0.02, 0.6, 0.0), vec3(0.12, 0.86, 0.0), 0.04, 0.05).x, 2.0));
		return join(best, vec2(leaf_at(p, vec3(0.04, 0.62, 0.02), 0.35, 0.7), 3.0));
	}
	if (variant == 1) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 3; i++) {
			vec3 c = i == 0 ? vec3(-0.38, -0.24, 0.0) : (i == 1 ? vec3(0.38, -0.24, 0.05) : vec3(0.0, 0.26, 0.2));
			float b = ball(p - c, 0.46);
			vec3 q = p - c - vec3(0.06, 0.08, 0.42);
			b = smax(b, -(length(q * vec3(1.0, 1.0, 1.4)) - 0.13 * (1.0 + 0.3 * cos(atan(q.y, q.x) * 5.0))), 0.03);
			best = join(best, vec2(b, 4.0));
		}
		best = join(best, vec2(min(leaf_at(p, vec3(0.0, 0.52, 0.0), 0.5, 0.72), leaf_at(p, vec3(0.0, 0.52, 0.0), 2.6, 0.72)), 3.0));
		return best;
	}
	if (variant == 2) {
		vec3 f = fan(turn_z(p, -1.5708), 5.0);
		float d = f.x * 0.392 + abs(f.y) * 0.92 - 0.33 + 0.75 * abs(p.z);
		return vec2(smax(d * 0.72, length(p) - 0.88, 0.1) - 0.09, 5.0);
	}
	if (variant == 3) {
		vec3 q = p - vec3(0.0, -0.48, 0.0);
		float a = atan(q.z, q.x);
		float cup = max(length(q.xz) - mix(0.44, 0.62, (q.y + 0.36) / 0.72) - 0.025 * sin(a * 28.0), abs(q.y) - 0.36) * 0.8;
		vec2 best = vec2(cup, 6.0);
		float swirl = 1e5;
		for (int i = 0; i < 4; i++) {
			float k = float(i);
			vec3 c = p - vec3(0.0, -0.08 + 0.24 * k + 0.035 * a, 0.0);
			float r = 0.5 - 0.145 * k - 0.02 * a;
			swirl = smin(swirl, length(vec2(length(c.xz) - r, c.y)) - 0.17 + 0.012 * k, 0.05);
		}
		swirl = smin(swirl, cone(p - vec3(0.0, -0.1, 0.0), 0.5, 0.05, 0.86), 0.05);
		best = join(best, vec2(swirl * 0.85, 7.0));
		return join(best, vec2(ball(p - vec3(0.02, 0.82, 0.0), 0.17), 8.0));
	}
	if (variant == 4) {
		float jar = smax(egg(p - vec3(0.0, -0.16, 0.0), vec3(0.8, 0.8, 0.8)), abs(p.y + 0.16) - 0.62, 0.12);
		vec2 best = vec2(jar, 9.0);
		best = join(best, vec2(drum(p - vec3(0.0, 0.52, 0.0), 0.56, 0.13, 0.05), 10.0));
		best = join(best, vec2(ring(p - vec3(0.0, 0.4, 0.0), 0.56, 0.05), 11.0));
		vec3 k = fan_y(p - vec3(0.0, 0.5, 0.0), 20.0);
		best = join(best, vec2(max(abs(k.x - 0.6 - 0.25 * (0.02 - k.y)) - 0.02 - 0.015 * sin(k.z * 40.0), max(k.y - 0.02, -k.y - 0.2)) * 0.7, 10.0));
		return best;
	}
	vec3 g = vec3(abs(p.x), abs(p.y), p.z);
	float d = (g.x + g.y + 2.2 * abs(g.z) + 2.4 * sqrt(g.x * g.y) - 0.82) * 0.36;
	return vec2(d - 0.02, 12.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 21.5) {
		vec2 at = vec2(abs(p.x) - 0.4, p.y - 0.42);
		float d = length(at * vec2(1.0, 1.2)) / 0.19;
		Skin s = mat(vec3(0.0), 0.1);
		s.glow = (vec3(4.2, 2.0, 0.2) * smoothstep(1.0, 0.2, d) + vec3(0.7, 0.12, 0.0) * smoothstep(1.1, 0.8, d)) * smoothstep(0.2, 0.5, length(at * vec2(7.0, 1.6) / 0.19) - 0.5);
		s.alpha = smoothstep(1.25, 0.9, d);
		return s;
	}
	if (id > 20.5) { Skin s = mat(rgb(0x2a0608), 0.4); s.alpha = 0.95; return s; }
	if (id > 19.5) { return mat(mix(rgb(0xf2ead6), rgb(0xa88a5a), smoothstep(0.05, 0.4, abs(p.y + (variant < 8 ? 0.42 : 0.0)))), 0.2); }
	if (id > 11.5) { Skin s = metal(rgb(0xffc850), 0.12); s.glow = vec3(0.9, 0.5, 0.1) * 0.5; return s; }
	if (id > 10.5) { return mat(rgb(0xb08a50), 0.9); }
	if (id > 9.5) { float check = step(0.0, sin(p.x * 22.0) * sin(p.z * 22.0)); return mat(mix(rgb(0xf0e6d4), rgb(0xb03a30), check), 0.9); }
	if (id > 8.5) {
		float label = smoothstep(0.02, 0.0, max(abs(p.x) - 0.36, abs(p.y + 0.2) - 0.26)) * step(0.0, p.z);
		vec2 h = p.xy - vec2(0.0, -0.2);
		float hex = max(abs(h.x) * 0.866 + abs(h.y) * 0.5, abs(h.y));
		vec3 c = mix(rgb(0xf0e2c0), rgb(0xd88a18), smoothstep(0.17, 0.16, hex) * (1.0 - smoothstep(0.1, 0.09, hex) * 0.5));
		Skin s = mat(mix(rgb(0xd87a08), c, label), mix(0.05, 0.7, label));
		s.glow = vec3(1.0, 0.36, 0.02) * (1.0 - label) * (0.35 + 0.35 * smoothstep(0.6, -0.6, p.y)) * smoothstep(0.42, 0.3, p.y);
		return s;
	}
	if (id > 7.5) { return flesh(rgb(0xb00c20), 0.08, 0.3); }
	if (id > 6.5) { return flesh(mix(rgb(0xf8e0e4), rgb(0xf0a0b8), 0.4 + 0.4 * vnoise(p * 3.0)), 0.35, 0.65); }
	if (id > 5.5) { return mat(mix(rgb(0x2a5aa0), rgb(0x9ac4e8), smoothstep(-0.3, 0.5, sin(atan(p.z, p.x) * 28.0))), 0.5); }
	if (id > 4.5) { Skin s = metal(rgb(0xffb838), 0.16); s.glow = vec3(1.0, 0.5, 0.05) * 0.45; return s; }
	if (id > 3.5) {
		vec3 c = mix(rgb(0x2a2f78), rgb(0x6a7cc0), smoothstep(-0.3, 0.7, vnoise(p * 5.0) + 0.7 * n.y));
		return flesh(c, 0.4, 0.3);
	}
	if (id > 2.5) { return flesh(mix(rgb(0x2f6a24), rgb(0x7fb04a), 0.5 + 0.5 * vnoise(p * 8.0)), 0.4, 0.6); }
	if (id > 1.5) { return mat(rgb(0x5a3a20), 0.8); }
	float a = atan(p.z, p.x);
	float streak = 0.5 + 0.5 * vnoise(vec3(a * 9.0, p.y * 1.6, 2.0)) ;
	vec3 c = mix(rgb(0xb01418), rgb(0xe8a838), smoothstep(0.45, 1.0, streak * 0.6 + 0.55 * smoothstep(0.0, 0.5, p.y) * smoothstep(0.6, 0.1, length(p.xz))));
	c = mix(c, rgb(0xf0d8a0), smoothstep(0.42, 0.5, vnoise(p * 17.0)) * 0.6);
	return flesh(c, 0.14, 0.3);
}
#endif

#ifdef PEEL
vec2 map(vec3 p) {
	vec2 best = vec2(1e5, 0.0);
	for (int i = 0; i < 4; i++) {
		float a = i == 0 ? 0.25 : (i == 1 ? 2.75 : (i == 2 ? 1.35 : -1.2));
		vec3 way = vec3(cos(a), 0.0, sin(a) * 0.8);
		vec2 b = bend(p, vec3(0.0, 0.62, 0.0), way * 0.52 + vec3(0.0, 0.92, 0.0), way * 1.12 + vec3(0.0, 0.06, 0.0), 0.0, 0.0);
		float wide = 0.2 * sin(clamp(b.y * 0.86 + 0.16, 0.0, 1.0) * 3.1416) + 0.02;
		// Flat strips: thin along the direction away from the middle line.
		vec3 q = p - mix(mix(vec3(0.0, 0.62, 0.0), way * 0.52 + vec3(0.0, 0.92, 0.0), b.y), mix(way * 0.52 + vec3(0.0, 0.92, 0.0), way * 1.12 + vec3(0.0, 0.06, 0.0), b.y), b.y);
		vec3 across = normalize(vec3(-way.z, 0.0, way.x));
		float u = dot(q, across);
		float v = length(q - across * u);
		float d = length(vec2(max(abs(u) - wide, 0.0), max(v - 0.03, 0.0))) - 0.02;
		best = join(best, vec2(d * 0.6, 1.0));
	}
	best = blend(best, vec2(bend(p, vec3(0.0, 0.5, 0.0), vec3(0.0, 0.8, 0.0), vec3(0.16, 1.06, 0.0), 0.16, 0.06).x, 1.0), 0.1);
	return join(best, vec2(ball(p - vec3(0.18, 1.09, 0.0), 0.075), 2.0));
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 1.5) { return mat(rgb(0x3a2614), 0.8); }
	float inside = smoothstep(0.15, -0.2, dot(n, normalize(p - vec3(0.0, 0.1, 0.0))));
	vec3 c = mix(rgb(0xe8b41c), rgb(0xf2e4b8), inside);
	c = mix(c, rgb(0x5a3414), smoothstep(0.32, 0.46, vnoise(p * 11.0)) * 0.8 * (1.0 - inside));
	return flesh(c, 0.4, 0.4);
}
#endif

#ifdef LANTERN
// A wrought iron post with a lamp that hangs to the right. variant 0: dark, 1: lit. One unit is 40 pixels.
vec2 map(vec3 p) {
	float d = rod(p, vec3(0.0, 0.0, 0.0), vec3(0.0, 2.95, 0.0), 0.085, 0.06);
	d = min(d, cone(p, 0.24, 0.1, 0.22));
	d = min(d, egg(p - vec3(0.0, 0.3, 0.0), vec3(0.14, 0.07, 0.14)));
	d = min(d, egg(p - vec3(0.0, 1.5, 0.0), vec3(0.12, 0.1, 0.12)));
	d = min(d, bend(p, vec3(0.0, 2.75, 0.0), vec3(0.2, 3.25, 0.0), vec3(0.66, 2.8, 0.0), 0.055, 0.04).x);
	d = min(d, bend(p, vec3(0.0, 2.3, 0.0), vec3(0.42, 2.4, 0.0), vec3(0.4, 2.86, 0.0), 0.04, 0.025).x);
	d = min(d, ball(p - vec3(0.0, 3.0, 0.0), 0.09));
	d = min(d, rod(p, vec3(0.65, 2.82, 0.0), vec3(0.65, 2.62, 0.0), 0.02, 0.02));
	vec3 l = p - vec3(0.65, 2.1, 0.0);
	d = min(d, cone(l - vec3(0.0, 0.36, 0.0), 0.36, 0.06, 0.18));
	d = min(d, drum(l - vec3(0.0, -0.42, 0.0), 0.3, 0.05, 0.02));
	d = min(d, ball(l - vec3(0.0, -0.52, 0.0), 0.06));
	for (int i = 0; i < 6; i++) { vec3 w = turn_y(vec3(0.0, 0.0, 0.0) + vec3(1.0, 0.0, 0.0), 1.0472 * float(i) + 0.4); d = min(d, rod(l, w * 0.27 + vec3(0.0, -0.4, 0.0), w * 0.33 + vec3(0.0, 0.36, 0.0), 0.022, 0.022)); }
	d += 0.004 * vnoise(p * 22.0);
	vec2 best = vec2(d, 1.0);
	best = join(best, vec2(cone(l - vec3(0.0, -0.38, 0.0), 0.24, 0.3, 0.74), 2.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 1.5) {
		vec3 l = p - vec3(0.65, 2.1, 0.0);
		Skin s = mat(rgb(0x2a3038), 0.06);
		if (variant == 1) {
			float d = length(l.xy * vec2(1.4, 0.85) - vec2(0.0, -0.1));
			s.glow = vec3(4.2, 2.3, 0.7) * smoothstep(0.3, 0.02, d) + vec3(1.3, 0.55, 0.1) * (1.0 - 0.6 * smoothstep(0.1, 0.4, d));
		}
		return s;
	}
	float old = smoothstep(0.0, 0.5, vnoise(p * 5.0) + 0.4 * vnoise(p * 17.0));
	Skin s = metal(mix(rgb(0x3a3c42), rgb(0x5a7a64), old * 0.45), 0.42 + 0.2 * old);
	s.metal = 1.0 - 0.5 * old;
	return s;
}
#endif

#ifdef PIANO
// A small grand piano, 3 wide.
vec2 map(vec3 p) {
	float back = 0.9 - 0.5 * smoothstep(-0.2, 1.4, p.x);
	float body = max(max(abs(p.y - 0.62) - 0.24, max(abs(p.x) - 1.42, p.z - 0.62)), -p.z - back);
	body = smax(body, -1.0, 0.01) - 0.02;
	vec2 best = vec2(body, 1.0);
	best = join(best, vec2(box(p - vec3(0.0, 0.52, 0.86), vec3(1.42, 0.09, 0.3), 0.02), 1.0));
	best = join(best, vec2(box(vec3(abs(p.x) - 1.36, p.y - 0.64, p.z - 0.84), vec3(0.07, 0.17, 0.3), 0.04), 1.0));
	best = join(best, vec2(box(p - vec3(0.0, 0.63, 0.86), vec3(1.28, 0.035, 0.27), 0.01), 2.0));
	float x = p.x * 7.6;
	float slot = mod(floor(x), 7.0);
	if (slot != 2.0 && slot != 6.0) { best = join(best, vec2(box(vec3((fract(x) - 0.98) / 7.6, p.y - 0.69, p.z - 0.74), vec3(0.036, 0.05, 0.15), 0.01), 3.0)); }
	vec3 l = turn_x(p - vec3(0.0, 0.9, -0.5), 0.62);
	best = join(best, vec2(box(l - vec3(-0.1, 0.0, 0.62), vec3(1.3 - 0.2 * smoothstep(0.0, 1.2, l.x), 0.02, 0.62), 0.015), 1.0));
	best = join(best, vec2(rod(p, vec3(1.0, 0.85, 0.2), vec3(0.9, 1.42, 0.3), 0.025, 0.025), 4.0));
	best = join(best, vec2(box(p - vec3(-0.1, 0.87, 0.0), vec3(1.15, 0.02, 0.45), 0.01), 5.0));
	best = join(best, vec2(box(turn_x(p - vec3(0.0, 1.02, 0.42), -0.3), vec3(0.5, 0.2, 0.02), 0.01), 1.0));
	for (int i = 0; i < 3; i++) {
		vec3 q = p - (i == 2 ? vec3(0.3, 0.0, -0.4) : vec3(i == 0 ? -1.2 : 1.2, 0.0, 0.8));
		float leg = max(length(q.xz) - 0.09 - 0.05 * sin(q.y * 9.0) * smoothstep(0.4, 0.0, q.y), max(-q.y, q.y - 0.42));
		best = join(best, vec2(leg * 0.8, 1.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 4.5) { Skin s = metal(rgb(0xd8a040), 0.3); s.color *= 0.6 + 0.5 * step(0.0, sin(p.x * 70.0)); return s; }
	if (id > 3.5) { return metal(rgb(0xd8a848), 0.25); }
	if (id > 2.5) { return mat(vec3(0.012), 0.15); }
	if (id > 1.5) { return mat(rgb(0xf2ecdc) * (1.0 - 0.85 * smoothstep(0.06, 0.02, abs(fract(p.x * 7.6) - 0.5) - 0.44 < 0.0 ? 1.0 : 0.0)), 0.2); }
	return mat(mix(rgb(0x1c0d0a), rgb(0x3f1c12), 0.5 + 0.5 * vnoise(p * vec3(1.6, 14.0, 9.0))), 0.09);
}
#endif

#ifdef RAFT
// variant 0: a raft of logs, 6 wide and 1 high, seen from the side; 1: a glowing crystal in light grey.
vec2 map(vec3 p) {
	if (variant == 1) {
		vec3 q = p;
		float d = 1e5;
		for (int i = 0; i < 4; i++) {
			float k = float(i);
			vec3 c = turn_z(q - vec3((k - 1.5) * 0.22, 0.7, 0.1 * sin(k * 3.0)), (k - 1.5) * 0.26);
			vec3 f = fan_y(c, 6.0);
			float size = i == 1 ? 1.5 : 0.95 + 0.15 * k;
			d = min(d, max(f.x - 0.17 - 0.03 * sin(k), max(c.y, dot(vec2(f.x, -c.y - size), normalize(vec2(1.5, 1.0))))));
		}
		return vec2(d * 0.8, 3.0);
	}
	float d = 1e5;
	for (int i = 0; i < 3; i++) {
		float k = float(i);
		vec3 q = p - vec3(0.0, 0.18 - 0.02 * k, 0.34 - 0.36 * k);
		d = min(d, max(length(q.yz) - 0.27 - 0.02 * sin(q.x * 1.7 + k * 2.0), abs(p.x) - 2.9 + 0.09 * k));
	}
	for (int i = 0; i < 9; i++) {
		vec3 q = p - vec3((float(i) - 4.0) * 0.66, -0.24, 0.0);
		d = min(d, max(length(vec2(q.x, q.y * 1.1)) - 0.2, abs(p.z) - 0.62 + 0.03 * sin(float(i) * 3.0)));
	}
	d += 0.02 * vnoise(p * vec3(1.6, 12.0, 12.0)) + 0.01 * vnoise(p * vec3(4.0, 34.0, 34.0));
	vec2 best = vec2(d * 0.85, 1.0);
	for (int i = 0; i < 4; i++) {
		float x = i < 2 ? (float(i) - 0.5) * 0.22 - 2.4 : (float(i) - 2.5) * 0.22 + 2.4;
		vec3 q = p - vec3(x, 0.02, 0.0);
		float rope = length(vec2(box(vec3(0.0, q.yz), vec3(1.0, 0.44, 0.68), 0.2), q.x)) - 0.05;
		best = join(best, vec2(rope - 0.012 * sin((q.y + q.z) * 40.0 + q.x * 30.0), 2.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { Skin s = flesh(vec3(0.62 + 0.3 * smoothstep(0.7, -0.8, p.y)), 0.1, 0.8); s.glow = vec3(0.28) + 0.3 * pow(1.0 - abs(n.z), 2.0); return s; }
	if (id > 1.5) { return mat(rgb(0xc0a070), 0.95); }
	vec3 bark = mix(rgb(0x3a2818), rgb(0x86643f), clamp(0.5 + 0.5 * vnoise(p * vec3(1.6, 12.0, 12.0)) + 0.25 * vnoise(p * vec3(4.0, 34.0, 34.0)), 0.0, 1.0));
	if (p.y < -0.03 && p.z > 0.5) {
		vec2 q = vec2((fract(p.x / 0.66 + 0.5) - 0.5) * 0.66, p.y + 0.24);
		bark = mix(rgb(0xc09a64), rgb(0x8a6438), 0.5 + 0.5 * sin(length(q) * 95.0 + vnoise(p * 9.0)));
	}
	return mat(bark, 0.85);
}
#endif
