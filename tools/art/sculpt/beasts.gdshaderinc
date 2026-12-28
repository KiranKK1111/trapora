// Small creatures. All of them look to the right.

float eye_ball(vec3 p, float r) { return ball(p, r); }
Skin eye_skin(vec3 p, float r, vec3 iris, float slit, vec2 look) {
	// p is relative to the middle of the eye, and the pupil faces the viewer.
	vec2 at = p.xy / r - look;
	float d = length(at);
	vec3 c = mix(iris * 1.5, iris * 0.35, smoothstep(0.1, 0.78, d + 0.12 * vnoise(vec3(atan(at.y, at.x) * 5.0, d * 2.0, 1.0))));
	c = mix(c, vec3(0.75, 0.72, 0.66), smoothstep(0.78, 0.86, d));
	c *= smoothstep(0.0, 0.06, length(at * vec2(slit, 1.0)) - 0.34);
	return mat(c, 0.08);
}

#ifdef BEETLE
// pose.x: moment of the walk, 0 to 1.
vec2 map(vec3 p) {
	vec3 s = p - vec3(-0.12, 0.62, 0.0);
	float shell = max(egg(s, vec3(0.92, 0.72, 0.72)), -(s.y + 0.22 + 0.12 * s.x));
	float seam = abs(p.z - 0.05) - 0.012;
	shell = smax(shell, -max(seam, -s.y - 0.0), 0.05);
	shell += 0.018 * smoothstep(0.25, 0.0, abs(sin(s.x * 9.0 + s.z * 2.0))) * smoothstep(0.0, 0.4, s.y);
	vec2 best = vec2(shell, 1.0);
	float body = egg(p - vec3(-0.05, 0.42, 0.0), vec3(0.88, 0.24, 0.55));
	body = smin(body, egg(p - vec3(0.86, 0.5, 0.0), vec3(0.3, 0.27, 0.36)), 0.08);
	body = smin(body, egg(p - vec3(0.68, 0.62, 0.0), vec3(0.24, 0.34, 0.5)), 0.05);
	for (int i = 0; i < 3; i++) {
		for (int k = 0; k < 2; k++) {
			float side = k == 0 ? 1.0 : -1.0;
			float t = (pose.x + (((i + k) % 2 == 0) ? 0.5 : 0.0)) * 6.2831;
			float x = (float(i) - 1.0) * 0.5 + 0.08;
			vec3 foot = vec3(x * 1.5 + 0.2 * cos(t), 0.03 + 0.17 * max(sin(t), 0.0), side * 0.78);
			vec3 knee = vec3(x * 1.35 + 0.1 * cos(t), 0.5 + 0.1 * max(sin(t), 0.0), side * 0.72);
			body = min(body, rod(p, vec3(x, 0.4, side * 0.35), knee, 0.075, 0.05));
			body = min(body, rod(p, knee, foot, 0.055, 0.025));
		}
	}
	float wave = 0.06 * sin(pose.x * 12.566);
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		body = min(body, bend(p, vec3(1.0, 0.68, side * 0.12), vec3(1.2, 1.1 + wave, side * 0.2), vec3(1.55, 1.12 + wave * side, side * 0.3), 0.035, 0.018).x);
		body = min(body, bend(p, vec3(1.08, 0.4, side * 0.1), vec3(1.32, 0.42, side * 0.18), vec3(1.4, 0.28, side * 0.03), 0.06, 0.015).x);
	}
	best = join(best, vec2(body, 2.0));
	best = join(best, vec2(ball(p - vec3(0.99, 0.6, 0.26), 0.095), 3.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return tinted(0.02, 0.0, 0.0, 0.05); }
	if (id > 1.5) { return tinted(0.16 + 0.04 * vnoise(p * 30.0), 0.0, 0.0, 0.35); }
	vec3 s = p - vec3(-0.12, 0.62, 0.0);
	float spot = 1e5;
	spot = min(spot, length((s - vec3(0.38, 0.38, 0.45)) * vec3(1.0, 1.0, 0.8)) - 0.19);
	spot = min(spot, length((s - vec3(-0.22, 0.5, 0.42)) * vec3(1.0, 1.0, 0.8)) - 0.21);
	spot = min(spot, length((s - vec3(-0.62, 0.16, 0.42)) * vec3(1.0, 1.0, 0.8)) - 0.18);
	spot = min(spot, length((s - vec3(0.12, 0.08, 0.7)) * vec3(1.0, 1.0, 0.8)) - 0.17);
	float red = smoothstep(-0.02, 0.02, spot) * smoothstep(0.012, 0.03, abs(p.z - 0.05));
	return tinted(mix(0.13, 0.62, red), red, 0.0, 0.16);
}
#endif

#ifdef MOTH
// Seen from the front, a little from above. pose.x: height of the wings, -1 to 1. pose.y: it looks to this side.
vec3 wing_place(vec3 p) { p.x = abs(p.x); p -= vec3(0.1, 0.1, -0.1); p = turn_z(p, pose.x * 0.75 + 0.12); return p; }
float wing_edge(vec2 q) {
	float up = length((q - vec2(0.62, 0.27)) * mat2(vec2(0.88, -0.42), vec2(0.42, 0.88)) / vec2(0.72, 0.42)) - 1.0;
	float low = length((q - vec2(0.42, -0.3)) / vec2(0.44, 0.4)) - 1.0;
	return min(up * 0.42, low * 0.4) + 0.018 * sin(atan(q.y, q.x) * 26.0);
}
vec2 map(vec3 p) {
	vec3 q = wing_place(p);
	float curve = 0.16 * q.x * q.x;
	float d = max(wing_edge(q.xy), abs(q.z + curve) - 0.012 - 0.006 * vnoise(vec3(q.xy * 14.0, 0.0)));
	vec2 best = vec2(d * 0.8, 1.0);
	vec3 b = p - vec3(pose.y * 0.03, -0.02, 0.05);
	float body = egg(b - vec3(0.0, 0.16, 0.06), vec3(0.19, 0.22, 0.2));
	body = smin(body, egg(b - vec3(-pose.y * 0.05, -0.28, 0.0), vec3(0.145, 0.38, 0.14)), 0.06);
	body = smin(body, egg(b - vec3(pose.y * 0.05, 0.38, 0.12), vec3(0.145, 0.13, 0.14)), 0.04);
	body -= 0.03 * strands(b, normalize(vec3(b.x, -0.7, 0.3)), 26.0, 4.0) + 0.012 * sin(b.y * 42.0) * smoothstep(0.0, -0.2, b.y);
	best = join(best, vec2(body, 2.0));
	vec3 e = b - vec3(pose.y * 0.07, 0.4, 0.2);
	e.x = abs(e.x) - 0.085;
	best = join(best, vec2(ball(e, 0.058), 3.0));
	vec3 a = b - vec3(pose.y * 0.05, 0.47, 0.12);
	a.x = abs(a.x);
	vec2 comb = bend(a, vec3(0.04, 0.0, 0.0), vec3(0.12, 0.26, 0.05), vec3(0.36, 0.33, 0.05), 0.012, 0.006);
	float teeth = 0.032 * sin(comb.y * 3.14) * (0.5 + 0.5 * sin(comb.y * 90.0));
	best = join(best, vec2(comb.x - teeth * 0.6, 4.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return mat(rgb(0x3a2a20), 0.8); }
	if (id > 2.5) { return mat(vec3(0.012, 0.008, 0.01), 0.06); }
	if (id > 1.5) { return flesh(mix(rgb(0x4a2c1c), rgb(0xd8a878), 0.5 + 0.7 * strands(p, vec3(0.0, 1.0, 0.0), 22.0, 4.0)), 0.95, 0.3); }
	vec3 q = wing_place(p);
	float r = length(q.xy);
	float edge = wing_edge(q.xy);
	float vein = smoothstep(0.86, 1.0, abs(sin(atan(q.y, q.x) * 11.0 + 0.5 * vnoise(vec3(q.xy * 3.0, 0.0)))));
	vec3 c = mix(rgb(0xb5642c), rgb(0xe8b06a), smoothstep(0.15, 0.75, r + 0.15 * vnoise(vec3(q.xy * 6.0, 1.0))));
	c = mix(c, rgb(0x5a2616), smoothstep(-0.13, -0.04, edge + 0.03 * vnoise(vec3(q.xy * 12.0, 2.0))));
	c = mix(c, rgb(0xf0dcae), smoothstep(0.02, 0.0, abs(edge + 0.13 + 0.02 * sin(q.x * 30.0))) * 0.7);
	c = mix(c, c * 0.55, vein * 0.5);
	for (int i = 0; i < 2; i++) {
		float o = length(q.xy - (i == 0 ? vec2(0.74, 0.34) : vec2(0.5, -0.36))) / (i == 0 ? 0.16 : 0.12);
		c = mix(c, rgb(0x2a1410), smoothstep(1.0, 0.92, o));
		c = mix(c, rgb(0xf2c24a), smoothstep(0.76, 0.7, o));
		c = mix(c, rgb(0x1c1830), smoothstep(0.55, 0.5, o));
		c = mix(c, rgb(0x8fb8e8), smoothstep(0.24, 0.16, length(q.xy - (i == 0 ? vec2(0.71, 0.38) : vec2(0.48, -0.33))) / (i == 0 ? 0.16 : 0.12)));
	}
	c *= 0.85 + 0.25 * vnoise(vec3(q.xy * 40.0, 3.0));
	return flesh(c, 0.85, 0.55);
}
#endif

#ifdef FROG
// A poison dart frog. pose.x: 0 sits, 1 stretches in the air. pose.y: how low it crouches. pose.z: puffed throat.
vec2 map(vec3 p) {
	float up = pose.x;
	float low = pose.y * 0.14;
	vec3 b = p - vec3(0.0, 0.55 - low, 0.0);
	b = turn_z(b, 0.42 - 0.12 * up - pose.y * 0.2);
	float body = egg(b, vec3(0.72, 0.42, 0.44));
	body = smin(body, egg(b - vec3(0.55, 0.05, 0.0), vec3(0.42, 0.31, 0.4)), 0.16);
	body = smin(body, egg(b - vec3(0.45, -0.24, 0.0), vec3(0.28, 0.2 + 0.1 * pose.z, 0.28)), 0.12);
	for (int k = 0; k < 2; k++) { float side = k == 0 ? 1.0 : -1.0; body = smin(body, ball(b - vec3(0.62, 0.25, side * 0.22), 0.165), 0.06); }
	float mouth = max(abs(b.y + 0.04 + 0.1 * (b.x - 0.6)) - 0.009, 0.45 - b.x);
	body = smax(body, -mouth, 0.03);
	body -= 0.012 * vnoise(p * 13.0);
	vec2 best = vec2(body, 1.0);
	float leg = 1e5;
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		vec3 hip = vec3(-0.45, 0.4 - low, side * 0.28);
		vec3 knee = mix(vec3(0.12, 0.42 - low, side * 0.62), vec3(-0.85, 0.12, side * 0.42), up);
		vec3 heel = mix(vec3(-0.52, 0.09, side * 0.6), vec3(-1.2, -0.12, side * 0.4), up);
		vec3 toe = mix(vec3(0.02, 0.04, side * 0.74), vec3(-1.62, -0.34, side * 0.44), up);
		leg = min(leg, smin(rod(p, hip, knee, 0.19, 0.12), rod(p, knee, heel, 0.12, 0.06), 0.08));
		leg = smin(leg, rod(p, heel, toe, 0.06, 0.04), 0.04);
		vec3 elbow = mix(vec3(0.52, 0.28 - low, side * 0.46), vec3(0.75, 0.35, side * 0.45), up);
		vec3 palm = mix(vec3(0.68, 0.05, side * 0.5), vec3(0.98, 0.12, side * 0.42), up);
		leg = smin(leg, smin(rod(p, vec3(0.32, 0.5 - low, side * 0.3), elbow, 0.12, 0.08), rod(p, elbow, palm, 0.08, 0.05), 0.05), 0.04);
		for (int f = 0; f < 3; f++) {
			float s = (float(f) - 1.0) * 0.12;
			vec3 way = mix(vec3(0.17, -0.01, s * 1.2), vec3(-0.16, -0.12, s), up);
			leg = min(leg, min(rod(p, toe, toe + way, 0.028, 0.022), ball(p - toe - way, 0.045)));
			vec3 reach = vec3(0.15, -0.02 - 0.06 * up, s);
			leg = min(leg, min(rod(p, palm, palm + reach, 0.025, 0.02), ball(p - palm - reach, 0.042)));
		}
	}
	best = blend(best, vec2(leg, 2.0), 0.06);
	for (int k = 0; k < 2; k++) { float side = k == 0 ? 1.0 : -1.0; best = join(best, vec2(ball(b - vec3(0.675, 0.3, side * 0.265), 0.135), 3.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) {
		vec3 b = turn_z(p - vec3(0.0, 0.55 - pose.y * 0.14, 0.0), 0.42 - 0.12 * pose.x - pose.y * 0.2) - vec3(0.675, 0.3, 0.265);
		return eye_skin(b, 0.135, rgb(0xd89a2a), 0.55, vec2(0.22, 0.02));
	}
	float blot = smoothstep(0.18, 0.26, vnoise(p * 4.2 + 3.0) + 0.1 * vnoise(p * 14.0));
	vec3 red = mix(rgb(0xb01a14), rgb(0xf0502a), 0.5 + 0.4 * vnoise(p * 6.0) + 0.3 * n.y);
	vec3 c = mix(red, vec3(0.018, 0.02, 0.03), blot);
	c = mix(c, mix(rgb(0x1e3f8a), rgb(0x3f74d0), 0.5 + 0.5 * vnoise(p * 7.0)), id > 1.5 ? smoothstep(0.42, 0.24, p.y) * (1.0 - 0.6 * blot) : 0.0);
	c = mix(c, rgb(0xf0b080), smoothstep(-0.2, -0.75, n.y) * 0.45);
	return flesh(c, 0.24 + 0.1 * vnoise(p * 25.0), 0.25);
}
#endif

#ifdef SNAPPER
// A flytrap that spits to the left. pose.x: how far its cheeks swell, pose.y: how wide it gapes.
const vec3 TRAP = vec3(0.46, 1.22, 0.0);
vec3 lobe_place(vec3 p, float side) {
	vec3 h = turn_z(p - TRAP, -0.12);
	h = turn_z(h, -side * (0.1 + 0.62 * pose.y));
	h.y *= side;
	return h - vec3(-0.6, 0.0, 0.0);
}
vec3 lobe_size() { return vec3(0.62, 0.46 + 0.16 * pose.x, 0.56 + 0.08 * pose.x); }
vec2 map(vec3 p) {
	float green = bend(p, vec3(0.05, 0.0, 0.0), vec3(0.72, 0.42, 0.0), TRAP + vec3(-0.02, 0.0, 0.0), 0.11, 0.09).x - 0.012 * vnoise(p * 12.0);
	for (int i = 0; i < 5; i++) {
		vec3 q = turn_y(p, -(float(i) * 1.257 + 0.5));
		float reach = q.x;
		float rise = 0.6 * reach * (1.25 - reach) - 0.02;
		float blade = max(max(abs(q.y - rise + 0.35 * q.z * q.z) - 0.022, abs(q.z) - 0.22 * sin(clamp(reach / 1.15, 0.0, 1.0) * 3.1416)), max(-reach, reach - 1.15));
		green = min(green, blade * 0.62);
	}
	vec2 best = vec2(green, 1.0);
	for (int k = 0; k < 2; k++) {
		vec3 q = lobe_place(p, k == 0 ? 1.0 : -1.0);
		float shell = egg(q, lobe_size());
		shell = max(abs(shell + 0.035) - 0.035, -q.y);
		shell += 0.012 * sin(q.z * 26.0) * smoothstep(0.1, 0.4, q.y);
		best = blend(best, vec2(shell * 0.85, k == 0 ? 2.0 : 3.0), 0.03);
		if (q.x < 0.42) {
			vec3 t = fan_y(q / vec3(1.0, 1.0, lobe_size().z / lobe_size().x), 22.0);
			best = join(best, vec2(bend(t, vec3(0.57, 0.02, 0.0), vec3(0.74, 0.0, 0.0), vec3(0.74, -0.24, 0.0), 0.038, 0.006).x * 0.85, 4.0));
		}
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return tinted(0.72, 0.15, 0.85, 0.3); }
	if (id > 1.5) {
		vec3 q = lobe_place(p, id < 2.5 ? 1.0 : -1.0);
		float inside = smoothstep(0.0, -0.05, egg(q, lobe_size()) + 0.03);
		float rim = smoothstep(0.24, 0.02, q.y);
		float freckle = smoothstep(0.25, 0.4, vnoise(p * 13.0));
		float light = mix(0.36 + 0.1 * vnoise(p * vec3(5.0, 9.0, 5.0)), 0.5 - 0.22 * freckle, inside);
		return tinted(light * mix(1.0, 0.35, inside * smoothstep(0.0, 0.4, q.x)), max(rim * 0.85, inside), 0.0, 0.28);
	}
	return tinted(0.34 + 0.1 * vnoise(p * vec3(7.0, 3.0, 7.0)) + 0.05 * vnoise(p * 21.0), 0.0, 0.0, 0.5);
}
#endif

#ifdef BURR
// A spiky seed. pose.x is a turn, so that light stays above.
vec2 map(vec3 p) {
	p = turn_z(p, pose.x);
	float d = ball(p, 0.52) - 0.03 * vnoise(p * 6.0);
	vec2 best = vec2(d, 1.0);
	vec3 u = normalize(p);
	for (int i = 0; i < 26; i++) {
		float y = 1.0 - 2.0 * (float(i) + 0.5) / 26.0;
		float a = 2.39996 * float(i);
		vec3 way = vec3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y));
		if (dot(way, u) > 0.72) { best = join(best, vec2(rod(p, way * 0.44, way * 0.93, 0.1, 0.004), 2.0)); }
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 1.5) { return tinted(mix(0.35, 0.85, smoothstep(0.5, 0.85, length(p))), smoothstep(0.42, 0.7, length(p)), 0.0, 0.35); }
	return tinted(0.3 + 0.1 * vnoise(p * 9.0), 0.25, 0.0, 0.7);
}
#endif

#ifdef FLUFF
// The creature with the cold: thick fur, a large damp nose and a knitted scarf.
// pose.x: how much it has breathed in, pose.y: it sneezes, pose.z: its eyes are shut.
const vec3 EYE_NEAR = vec3(0.5, 1.47, 0.66);
const vec3 EYE_FAR = vec3(0.86, 1.43, 0.3);
vec3 coat(vec3 p) { return normalize(vec3(p.x * 0.5 - 0.35, -0.75, p.z * 0.6 + 0.2)); }
vec2 map(vec3 p) {
	vec3 b = p - vec3(-0.08, 0.92, 0.0);
	float d = egg(b, vec3(0.94, 0.88, 0.8));
	d = smin(d, egg(p - vec3(0.34, 1.12, 0.12), vec3(0.62, 0.55, 0.56)), 0.25);
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		vec3 e = turn_x(turn_z(p - vec3(-0.18, 1.66, side * 0.62), 0.25), side * 0.5);
		d = smin(d, max(egg(e, vec3(0.24, 0.3, 0.13)), -egg(e - vec3(0.12, 0.02, 0.0), vec3(0.1, 0.2, 0.1))), 0.07);
	}
	float bare = smoothstep(0.16, 0.34, min(length(p - EYE_NEAR), length(p - EYE_FAR)));
	if (d < 0.35) { d -= (0.1 * strands(p, coat(b), 7.0, 4.5) + 0.05 * strands(p, coat(b), 20.0, 5.0) + 0.05) * bare; }
	vec2 best = vec2(d, 1.0);
	float feet = 1e5;
	for (int k = 0; k < 4; k++) {
		vec3 at = vec3(k < 2 ? -0.48 : 0.4, 0.13, k % 2 == 0 ? 0.42 : -0.3);
		feet = min(feet, egg(p - at, vec3(0.24, 0.15, 0.2)));
		for (int c = 0; c < 3; c++) { feet = min(feet, rod(p, at + vec3(0.16, -0.04, (float(c) - 1.0) * 0.1), at + vec3(0.32, -0.1, (float(c) - 1.0) * 0.11), 0.045, 0.012)); }
	}
	best = join(best, vec2(feet, 2.0));
	// Nose: leathery, with two nostrils.
	vec3 n = p - vec3(0.92 + 0.08 * pose.x, 1.05 + 0.1 * pose.x - 0.08 * pose.y, 0.28);
	float big = 1.0 + 0.22 * pose.x;
	float nose = egg(n, vec3(0.3, 0.23, 0.29) * big);
	for (int k = 0; k < 2; k++) { nose = smax(nose, -egg(n - vec3(0.2, -0.05, (k == 0 ? 0.13 : -0.13) + 0.03) * big, vec3(0.13, 0.06, 0.065) * big), 0.04); }
	best = join(best, vec2(nose - 0.008 * vnoise(p * 26.0), 3.0));
	// Mouth.
	float open = max(0.6 * pose.x, pose.y);
	vec3 m = p - vec3(0.82, 0.68 - 0.03 * open, 0.4);
	float hole = egg(m, vec3(0.17 + 0.05 * open, 0.03 + 0.16 * open, 0.3));
	best.x = smax(best.x, -hole, 0.05);
	best = join(best, vec2(egg(m - vec3(-0.08, -0.07 * open - 0.02, -0.12), vec3(0.14, 0.05, 0.14)), 4.0));
	for (int k = 0; k < 2; k++) {
		vec3 e = p - (k == 0 ? EYE_NEAR : EYE_FAR);
		best = join(best, vec2(ball(e, 0.115), k == 0 ? 5.0 : 6.0));
		float lid = ball(e, 0.142);
		lid = smax(lid, -(turn_z(e, 0.2).y - mix(0.045, -0.2, pose.z)) , 0.015);
		best = join(best, vec2(lid, 7.0));
	}
	// Scarf: ribs of wool.
	vec3 s = turn_z(p - vec3(-0.02, 0.56, 0.0), -0.12);
	float a = atan(s.z, s.x);
	float knit = 0.018 * sin(a * 60.0 + abs(fract(s.y * 11.0) - 0.5) * 6.0) + 0.012 * sin(s.y * 70.0);
	float wool = length(vec2(length(s.xz / vec2(1.03, 0.93)) - 0.95, s.y * 0.72)) - 0.12 - knit;
	vec3 flap = turn_z(p - vec3(-0.62, 0.5, 0.72), -0.5 - 0.9 * pose.y);
	wool = smin(wool, box(flap + vec3(0.0, 0.3, 0.0), vec3(0.15, 0.33, 0.045), 0.04) - 0.014 * sin(flap.y * 46.0) - 0.008 * sin(flap.x * 60.0), 0.05);
	best = join(best, vec2(wool * 0.8, 8.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	vec3 b = p - vec3(-0.08, 0.92, 0.0);
	if (id > 7.5) {
		vec3 s = turn_z(p - vec3(-0.02, 0.56, 0.0), -0.12);
		vec3 flap = turn_z(p - vec3(-0.62, 0.5, 0.72), -0.5 - 0.9 * pose.y);
		bool is_flap = p.x < -0.4 && p.z > 0.6 && flap.y < 0.02 && abs(flap.x) < 0.22;
		float stripe = is_flap ? fract(flap.y * 3.2) : fract(atan(s.z, s.x) * 1.6);
		vec3 c = stripe > 0.62 ? rgb(0xa8402a) : rgb(0xd8a24a);
		return flesh(c * (0.85 + 0.3 * vnoise(p * 30.0)), 0.97, 0.2);
	}
	if (id > 6.5) { return flesh(rgb(0x55687c), 0.7, 0.2); }
	if (id > 4.5) { return eye_skin(p - (id < 5.5 ? EYE_NEAR : EYE_FAR), 0.115, rgb(0x5a3a1c), 1.0, vec2(0.25, -0.05)); }
	if (id > 3.5) { return flesh(rgb(0xc04a52), 0.25, 0.4); }
	if (id > 2.5) { return flesh(mix(rgb(0x9a4a44), rgb(0xd0776a), 0.5 + 0.5 * vnoise(p * 9.0)) * (0.85 + 0.2 * vnoise(p * 40.0)), 0.22, 0.4); }
	if (id > 1.5) { return mat(mix(rgb(0x2c2f38), rgb(0x565b66), 0.5 + 0.5 * vnoise(p * 9.0)), 0.6); }
	float hair = 0.5 + 0.5 * strands(p, coat(b), 13.0, 5.0);
	vec3 c = mix(rgb(0x465566), rgb(0xb2c2cf), hair * 0.75 + 0.25 * smoothstep(0.2, 1.9, p.y));
	c = mix(c, mix(rgb(0x9a9588), rgb(0xe8e2d2), hair), smoothstep(0.75, 0.25, length((p - vec3(0.72, 0.82, 0.55)) * vec3(1.0, 1.15, 0.6))));
	vec3 m = p - vec3(0.82, 0.68, 0.4);
	float open = max(0.6 * pose.x, pose.y);
	c *= mix(1.0, 0.08, smoothstep(0.1, -0.02, egg(m, vec3(0.2 + 0.05 * open, 0.05 + 0.17 * open, 0.5))) * step(0.02, open));
	return flesh(c, 0.95, 0.35);
}
#endif
