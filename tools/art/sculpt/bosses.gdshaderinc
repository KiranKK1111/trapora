// The rulers of the other worlds. All of them look to the right.

Skin iris_skin(vec3 p, float r, vec3 iris, float slit, vec2 look, float shine) {
	vec2 at = p.xy / r - look;
	float d = length(at);
	vec3 c = mix(iris * 1.5, iris * 0.3, smoothstep(0.1, 0.86, d + 0.14 * vnoise(vec3(atan(at.y, at.x) * 6.0, d * 2.0, 1.0))));
	c = mix(c, vec3(0.05, 0.03, 0.02), smoothstep(0.86, 0.93, d));
	c *= smoothstep(0.0, 0.05, length(at * vec2(1.0, slit)) - 0.4);
	Skin s = mat(c, 0.06);
	s.glow = c * shine;
	return s;
}

#ifdef TOAD
// The grumpy king: a huge old toad. pose.x: moment of the run (0 stands), pose.y: 1 dizzy, 2 hurt. pose.z: spikes of the crown.
vec3 toad_eye(float k) { return vec3(0.6, 1.34, k * 0.42); }
float limbs(vec3 p) {
	float d = 1e5;
	float run = pose.x;
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		float step_ = run * side * 0.32;
		vec3 hip = vec3(-0.55, 0.62, side * 0.62);
		vec3 knee = vec3(-0.18 + step_, 0.72 + 0.1 * abs(run), side * 1.02);
		vec3 heel = vec3(-0.75 + step_ * 1.4, 0.16 + max(-step_, 0.0) * 0.6, side * 0.95);
		vec3 toe = heel + vec3(0.62, -0.08, side * 0.1);
		d = min(d, smin(rod(p, hip, knee, 0.4, 0.24), rod(p, knee, heel, 0.24, 0.13), 0.12));
		d = smin(d, rod(p, heel, toe, 0.13, 0.08), 0.08);
		vec3 elbow = vec3(0.72 - step_, 0.42, side * 0.86);
		vec3 palm = vec3(0.86 - step_ * 1.5, 0.1 + max(step_, 0.0) * 0.5, side * 0.72);
		d = smin(d, smin(rod(p, vec3(0.45, 0.72, side * 0.62), elbow, 0.24, 0.17), rod(p, elbow, palm, 0.17, 0.11), 0.08), 0.1);
		for (int f = 0; f < 4; f++) {
			float s = (float(f) - 1.5) * 0.13;
			d = smin(d, rod(p, toe, toe + vec3(0.26, -0.03, s * 1.4), 0.06, 0.045), 0.05);
			d = smin(d, rod(p, palm, palm + vec3(0.24, -0.03, s), 0.055, 0.045), 0.05);
		}
	}
	return d;
}
float crown(vec3 p, out float part) {
	vec3 c = turn_z(p - vec3(0.12, 1.62, 0.0), -0.12);
	float r = length(c.xz);
	float a = atan(c.z, c.x);
	float peaks = 0.17 + 0.17 * pow(abs(cos(a * 4.0)), 1.4);
	float band = max(abs(r - 0.5 - 0.12 * c.y) - 0.022, max(-c.y - 0.12, c.y - peaks));
	band = min(band * 0.7, ring(c + vec3(0.0, 0.1, 0.0), 0.5, 0.045));
	band = min(band, ring(c - vec3(0.0, 0.08, 0.0), 0.515, 0.03));
	part = 1.0;
	vec3 q = fan_y(c, 8.0);
	float pearl = ball(q - vec3(0.55, 0.36, 0.0), 0.05);
	vec3 g = fan_y(turn_y(c, 0.3927), 8.0);
	float gem = egg(g - vec3(0.53, -0.01, 0.0), vec3(0.04, 0.07, 0.07));
	if (gem < band) { part = 2.0; }
	band = min(min(band, pearl), gem);
	if (pose.z > 0.01) {
		float iron = spike(q, vec3(0.46, 0.0, 0.0), vec3(0.62, 0.2 + 0.62 * pose.z, 0.0), 0.075);
		if (iron < band) { part = 3.0; }
		band = min(band, iron);
	}
	return band;
}
vec2 map(vec3 p) {
	float slump = pose.y > 0.5 ? 0.12 : 0.0;
	vec3 b = p - vec3(0.0, 0.86 - slump, 0.0);
	float body = egg(b, vec3(1.14, 0.78, 0.92));
	body = smin(body, egg(b - vec3(0.52, 0.12, 0.0), vec3(0.72, 0.56, 0.8)), 0.2);
	body = smin(body, egg(b - vec3(0.55, -0.32, 0.0), vec3(0.6, 0.4, 0.66)), 0.18);
	for (int k = 0; k < 2; k++) { float side = k == 0 ? 1.0 : -1.0; body = smin(body, ball(p + vec3(0.0, slump, 0.0) - toad_eye(side), 0.3), 0.14); }
	// The mouth: a long sour line. Hurt or dizzy it falls open.
	float open = pose.y > 0.5 ? 0.13 : 0.012;
	vec3 m = b - vec3(0.95, 0.04 - 0.28 * open, 0.0);
	float line = max(abs(m.y + 0.18 * b.z * b.z - 0.1 * (b.x - 0.8)) - open * smoothstep(0.2, 0.9, b.x), 0.35 - b.x);
	body = smax(body, -line, 0.05);
	body = smin(body, limbs(p + vec3(0.0, 0.0, 0.0)), 0.12);
	vec3 w = cells(p * 5.2 + vec3(0.0, slump * 5.2, 0.0));
	float back = smoothstep(-0.1, 0.5, b.y - 0.25 * b.x);
	body -= (0.075 * smoothstep(0.42, 0.05, w.x) * step(0.35, w.z)) * back + 0.01 * vnoise(p * 14.0) + 0.012 * smoothstep(0.4, 0.1, cells(p * 11.0).x) * (0.3 + 0.7 * back);
	vec2 best = vec2(body * 0.85, 1.0);
	for (int k = 0; k < 2; k++) { float side = k == 0 ? 1.0 : -1.0; best = join(best, vec2(ball(p + vec3(-0.06, slump, 0.0) - toad_eye(side) - vec3(0.03, 0.02, side * 0.05), 0.25), k == 0 ? 2.0 : 3.0)); }
	// Heavy lids.
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		vec3 e = p + vec3(-0.06, slump, 0.0) - toad_eye(side) - vec3(0.03, 0.02, side * 0.05);
		float lid = abs(ball(e, 0.285)) - 0.02;
		float cut = turn_z(e, pose.y > 1.5 ? 0.0 : -0.32).y - (pose.y > 1.5 ? -0.12 : (pose.y > 0.5 ? 0.02 : 0.06));
		best = join(best, vec2(smax(lid, -cut, 0.03), 1.0));
	}
	float part;
	float gold = crown(p + vec3(0.0, slump * 1.1, 0.0), part);
	best = join(best, vec2(gold, 4.0 + part));
	// A cloak of heavy velvet with a fur edge.
	vec3 c = p - vec3(-0.35, 0.95 - slump, 0.0);
	float fold = 0.045 * sin(atan(c.z, -c.x) * 13.0 + c.y * 2.0) * smoothstep(0.4, -0.6, c.y);
	float cloth = abs(egg(c, vec3(1.02 - 0.15 * c.y, 0.92, 1.12 - 0.12 * c.y)) + fold) - 0.03;
	float front = c.x + 0.12 + 0.55 * max(c.y - 0.1, 0.0) * 0.4;
	float cut = max(front, -c.y - 0.74 - 0.05 * sin(c.z * 9.0));
	cloth = smax(cloth, cut, 0.03);
	best = join(best, vec2(cloth * 0.75, 8.0));
	float fur = length(vec2(egg(c, vec3(1.02 - 0.15 * c.y, 0.92, 1.12 - 0.12 * c.y)), front)) - 0.1 - 0.035 * vnoise(p * 16.0) - 0.02 * vnoise(p * 34.0);
	fur = max(fur, -c.y - 0.78);
	best = join(best, vec2(fur * 0.75, 9.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	float slump = pose.y > 0.5 ? 0.12 : 0.0;
	if (id > 8.5) {
		float tail = smoothstep(0.36, 0.22, cells(p * 4.0).x);
		return flesh(mix(rgb(0xe8e0cf), rgb(0x1c1614), tail) * (0.8 + 0.3 * vnoise(p * 26.0)), 0.95, 0.3);
	}
	if (id > 7.5) {
		float inside = smoothstep(0.0, -0.4, dot(n, normalize(p - vec3(-0.35, 0.95, 0.0))));
		Skin v = flesh(mix(rgb(0x7e1228), rgb(0x3a0a18), inside) * (0.85 + 0.2 * vnoise(p * 40.0)), 0.75, 0.2);
		v.color += rgb(0xc04060) * pow(1.0 - abs(n.z), 2.0) * 0.35;
		return v;
	}
	if (id > 6.5) { return metal(rgb(0x6d6a72), 0.3); }
	if (id > 5.5) { return mat(rgb(0xb01038), 0.05); }
	if (id > 4.5) { return metal(rgb(0xe8b04a) * (0.85 + 0.2 * vnoise(p * 9.0)), 0.24 + 0.08 * vnoise(p * 20.0)); }
	vec3 b = p - vec3(0.0, 0.86 - slump, 0.0);
	if (id > 1.5) {
		float side = id < 2.5 ? 1.0 : -1.0;
		vec3 e = p + vec3(-0.06, slump, 0.0) - toad_eye(side) - vec3(0.03, 0.02, side * 0.05);
		return iris_skin(e, 0.25, pose.y > 0.5 ? rgb(0xa89050) : rgb(0xe8a01c), 2.0, pose.y > 0.5 ? vec2(-0.1 * side, 0.12) : vec2(0.3, -0.12), 0.12);
	}
	vec3 w = cells(p * 5.2 + vec3(0.0, slump * 5.2, 0.0));
	float back = smoothstep(-0.62, 0.0, b.y - 0.12 * b.x + 0.18 * vnoise(p * 3.0));
	vec3 c = mix(rgb(0xb8a878), mix(rgb(0x3f4c22), rgb(0x73803c), 0.5 + 0.6 * vnoise(p * 3.2)), back);
	c = mix(c, rgb(0x2c2f1a), smoothstep(0.22, 0.42, vnoise(p * 2.6 + 4.0)) * back * 0.8);
	c = mix(c, rgb(0xa88a4c), smoothstep(0.34, 0.08, w.x) * step(0.35, w.z) * back * 0.7);
	c *= 0.88 + 0.16 * vnoise(p * 22.0);
	float open = pose.y > 0.5 ? 0.13 : 0.012;
	float line = max(abs(b.y - 0.04 + 0.28 * open + 0.18 * b.z * b.z - 0.1 * (b.x - 0.8)) - open, 0.35 - b.x);
	c = mix(c, pose.y > 0.5 ? rgb(0x7a2a30) : c * 0.4, smoothstep(0.03, 0.0, line) * step(0.4, b.x));
	return flesh(c, 0.38 + 0.12 * vnoise(p * 17.0), 0.18);
}
#endif

#ifdef OWL
// An eagle owl seen from the front. pose.x: height of the wings, -1 to 1. pose.y: 1 folds them for the dive. pose.z: 1 has its eyes shut.
vec3 owl_wing(vec3 p) {
	p.x = abs(p.x);
	p -= vec3(0.52, 0.26, -0.12);
	return turn_z(p, pose.y > 0.5 ? -1.05 : pose.x * 0.62 + 0.1);
}
vec2 feathers(vec3 q, float index) {
	// Long flight feathers in a fan. Returns the distance and the place along the feather.
	float a = mix(-1.35, 0.34, index / 8.0);
	float size = mix(0.82, 1.62, smoothstep(0.0, 7.0, index)) * (index > 7.5 ? 0.92 : 1.0);
	vec3 r = turn_z(q - vec3(0.12 * index * 0.55, 0.0, -0.01 * index), a);
	float t = clamp(r.x / size, 0.0, 1.0);
	float wide = 0.17 * smoothstep(0.0, 0.25, t) * smoothstep(1.0, 0.82, t) + 0.02;
	float barb = 0.012 * sin((r.x + abs(r.y) * 1.2) * 60.0) * smoothstep(0.02, 0.05, abs(r.y));
	float d = max(max(abs(r.z + 0.06 * r.x * r.x + 0.35 * r.y * r.y) - 0.016, abs(r.y) - wide + barb), max(-r.x, r.x - size));
	return vec2(min(d * 0.7, rod(r, vec3(0.0, 0.0, 0.02), vec3(size * 0.95, 0.0, 0.02 - 0.05 * size * size), 0.02, 0.006)), t);
}
vec2 map(vec3 p) {
	float body = egg(p - vec3(0.0, -0.12, 0.0), vec3(0.66, 0.86, 0.58));
	float head = egg(p - vec3(0.0, 0.62, 0.1), vec3(0.62, 0.48, 0.5));
	float d = smin(body, head, 0.16);
	vec3 e = vec3(abs(p.x), p.yz) - vec3(0.4, 1.02, 0.12);
	d = smin(d, max(egg(turn_z(e, 0.5), vec3(0.24, 0.12, 0.12)), -1.0), 0.09);
	// Rows of feathers like shingles.
	vec3 s = vec3(atan(p.x, p.z + 0.1) * 5.0, p.y * 9.0 + 0.9 * vnoise(p * 3.0), 0.0);
	float row = floor(s.y);
	float x = s.x + 0.5 * mod(row, 2.0);
	float scale = length(vec2(fract(x) - 0.5, fract(s.y) - 0.1)) - 0.6;
	float is_body = smoothstep(0.45, 0.2, p.y);
	// Soft plumage: the rows of feathers show only faintly, and their barbs are fine.
	d -= 0.011 * smoothstep(0.1, -0.25, scale) * is_body + 0.005 * strands(p, normalize(vec3(p.x * 0.4, -1.0, 0.2)), 24.0, 6.0);
	// The face is a flat disc around both eyes.
	vec3 f = vec3(abs(p.x) - 0.24, p.y - 0.62, p.z);
	float disc = length(f.xy) - 0.3;
	d += 0.09 * smoothstep(0.02, -0.12, disc) * step(0.0, p.z);
	vec2 best = vec2(d * 0.85, 1.0);
	vec3 q = owl_wing(p);
	if (length(q) < 2.4) {
		for (int i = 0; i < 9; i++) { best = join(best, vec2(feathers(q, float(i)).x, 10.0 + float(i))); }
		float arm = bend(q, vec3(-0.12, 0.0, 0.06), vec3(0.42, 0.24, 0.07), vec3(0.98, 0.06, 0.03), 0.23, 0.08).x;
		arm -= 0.03 * smoothstep(0.1, -0.25, length(vec2(fract(q.x * 6.0 + 0.5 * mod(floor(q.y * 7.0), 2.0)) - 0.5, fract(q.y * 7.0) - 0.1)) - 0.6);
		best = join(best, vec2(arm * 0.85, 4.0));
	}
	vec3 eye = vec3(abs(p.x) - 0.225, p.y - 0.63, p.z - 0.5);
	best = join(best, vec2(ball(eye, 0.165), 2.0));
	float lid = max(abs(ball(eye, 0.18)) - 0.014, mix(0.075, -0.2, pose.z) - (eye.y - 0.4 * eye.x * (1.0 - pose.z)));
	best = join(best, vec2(lid, 5.0));
	vec3 k = p - vec3(0.0, 0.5, 0.6);
	best = join(best, vec2(bend(k, vec3(0.0, 0.08, -0.06), vec3(0.0, 0.04, 0.12), vec3(0.0, -0.2, 0.05), 0.08, 0.012).x, 3.0));
	// Claws.
	for (int i = 0; i < 6; i++) {
		float side = i < 3 ? -1.0 : 1.0;
		float t = float(i % 3) - 1.0;
		vec3 root = vec3(side * 0.24 + t * 0.09, -0.95, 0.22);
		best = join(best, vec2(rod(p, root + vec3(0.0, 0.12, -0.05), root + vec3(t * 0.03, -0.04, 0.06), 0.06, 0.045), 6.0));
		best = join(best, vec2(bend(p, root + vec3(t * 0.03, -0.04, 0.06), root + vec3(t * 0.05, -0.12, 0.14), root + vec3(t * 0.05, -0.24, 0.06), 0.04, 0.006).x, 3.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	vec3 dark = rgb(0x3a2a1c);
	vec3 warm = rgb(0xb0813c);
	vec3 pale = rgb(0xe6d2a4);
	if (id > 9.5) {
		vec3 q = owl_wing(p);
		float t = feathers(q, id - 10.0).y;
		float bars = 0.5 + 0.5 * sin(t * 24.0 + 1.6 * vnoise(p * 5.0) + (id - 10.0) * 0.35);
		bars = mix(bars, 0.35, smoothstep(0.75, 1.0, t)) * (0.55 + 0.45 * t);
		return flesh(mix(dark, mix(warm, pale, 0.2), bars * 0.75) * (0.8 + 0.3 * vnoise(p * vec3(30.0, 30.0, 8.0))), 0.8, 0.3);
	}
	if (id > 5.5) { return flesh(pale * (0.8 + 0.25 * vnoise(p * 26.0)), 0.9, 0.2); }
	if (id > 4.5) { return flesh(warm * 0.6, 0.8, 0.2); }
	if (id > 3.5) { vec3 q = owl_wing(p); return flesh(mix(dark, warm, smoothstep(0.1, 0.5, 0.5 + 0.6 * vnoise(p * 10.0)) * 0.8) * (0.85 + 0.2 * vnoise(q * 34.0)), 0.88, 0.25); }
	if (id > 2.5) { return mat(vec3(0.02, 0.018, 0.022), 0.18); }
	if (id > 1.5) { return iris_skin(vec3(abs(p.x) - 0.225, p.y - 0.63, 0.0), 0.165, rgb(0xff8a10), 1.0, vec2(0.0, -0.08), 0.35); }
	float streak = smoothstep(0.1, 0.4, vnoise(vec3(p.x * 9.0, p.y * 2.6, p.z * 9.0)));
	vec3 c = mix(mix(warm, pale, 0.3), dark, streak * 0.85);
	c = mix(c, warm, 0.25 + 0.25 * vnoise(p * 5.0));
	vec3 f = vec3(abs(p.x) - 0.24, p.y - 0.62, p.z);
	float disc = length(f.xy);
	if (p.z > 0.1) {
		c = mix(c, mix(pale, warm, 0.35 + 0.35 * sin(atan(f.y, f.x) * 30.0)), smoothstep(0.32, 0.28, disc));
		c = mix(c, dark * 0.6, smoothstep(0.03, 0.0, abs(disc - 0.31)));
		c = mix(c, pale, smoothstep(0.13, 0.05, length((p.xy - vec2(0.0, 0.42)) * vec2(1.0, 0.8))));
	}
	c = mix(c, dark, smoothstep(1.0, 1.12, p.y));
	return flesh(c * (0.86 + 0.25 * strands(p, vec3(0.0, 1.0, 0.0), 24.0, 5.0)), 0.92, 0.3);
}
#endif

#ifdef KETTLE
// A copper steam kettle. variant 0: the body, 1: the lid, 2: a cannon ball, 3: a glowing ball. pose.x: heat.
vec2 body_map(vec3 p) {
	vec3 b = p - vec3(0.0, 0.92, 0.0);
	float d = egg(b, vec3(1.08, 0.72, 0.98));
	d = smin(d, drum(b - vec3(0.0, -0.42, 0.0), 0.86, 0.16, 0.06), 0.12);
	d = smax(d, -egg(b - vec3(0.0, 0.86, 0.0), vec3(0.6, 0.3, 0.6)), 0.03);
	d += 0.01 * vnoise(p * 4.0);
	vec2 best = vec2(d, 1.0);
	best = join(best, vec2(ring(b - vec3(0.0, 0.6, 0.0), 0.62, 0.05), 2.0));
	best = join(best, vec2(ring(b - vec3(0.0, -0.05, 0.0), 1.055, 0.045) , 2.0));
	vec3 q = fan_y(b, 22.0);
	best = join(best, vec2(ball(q - vec3(1.08, -0.05, 0.0), 0.045), 2.0));
	// Fire behind a grate, and two valves above it.
	vec3 g = turn_y(b, 1.05);
	float door_ = box(g - vec3(0.9, -0.3, 0.0), vec3(0.12, 0.2, 0.4), 0.06);
	float hole = box(g - vec3(1.0, -0.3, 0.0), vec3(0.2, 0.13, 0.33), 0.04);
	best = join(best, vec2(smax(door_, -hole, 0.02), 3.0));
	best.x = smax(best.x, -box(g - vec3(1.0, -0.3, 0.0), vec3(0.24, 0.13, 0.33), 0.04), 0.01);
	best = join(best, vec2(egg(g - vec3(0.8, -0.3, 0.0), vec3(0.1, 0.14, 0.34)) + 0.03 * vnoise(p * 11.0), 4.0));
	for (int i = 0; i < 6; i++) { best = join(best, vec2(rod(g, vec3(1.0, -0.46, (float(i) - 2.5) * 0.11), vec3(1.0, -0.16, (float(i) - 2.5) * 0.11), 0.02, 0.02), 3.0)); }
	for (int k = 0; k < 2; k++) {
		vec3 v = turn_z(turn_y(b, k == 0 ? 0.68 : 1.42), 0.24) - vec3(1.0, 0.04, 0.0);
		vec3 face = v.yxz;
		best = join(best, vec2(max(drum(face, 0.2, 0.11, 0.03), -drum(face - vec3(0.0, 0.1, 0.0), 0.145, 0.08, 0.01)), 2.0));
		best = join(best, vec2(egg(v - vec3(0.03, 0.0, 0.0), vec3(0.05, 0.14, 0.14)), 5.0));
		best = join(best, vec2(box(turn_x(v - vec3(0.12, 0.11, 0.0), k == 0 ? -0.35 : 0.35), vec3(0.04, 0.05, 0.22), 0.02), 3.0));
	}
	// Spout and handle.
	vec2 spout = bend(p, vec3(0.85, 0.72, 0.0), vec3(1.5, 0.8, 0.0), vec3(1.62, 1.5, 0.0), 0.3, 0.17);
	float pipe = max(spout.x, -bend(p, vec3(1.3, 1.0, 0.0), vec3(1.56, 1.1, 0.0), vec3(1.64, 1.62, 0.0), 0.12, 0.13).x);
	best = blend(best, vec2(pipe, 1.0), 0.06);
	best = join(best, vec2(ring(turn_z(p - vec3(1.62, 1.47, 0.0), 0.12), 0.18, 0.04), 2.0));
	vec2 handle = bend(p, vec3(-0.8, 1.35, 0.0), vec3(-2.25, 1.45, 0.0), vec3(-0.98, 0.55, 0.0), 0.075, 0.075);
	best = join(best, vec2(handle.x - 0.045 * smoothstep(0.22, 0.3, handle.y) * smoothstep(0.78, 0.7, handle.y), handle.y > 0.24 && handle.y < 0.76 ? 6.0 : 3.0));
	for (int i = 0; i < 4; i++) {
		vec3 root = vec3(i < 2 ? -0.52 : 0.52, 0.34, i % 2 == 0 ? 0.5 : -0.5);
		vec3 foot = root * vec3(1.45, 0.0, 1.3) + vec3(0.0, 0.07, 0.0);
		best = join(best, vec2(min(bend(p, root, root * vec3(1.7, 0.9, 1.4), foot, 0.13, 0.08).x, egg(p - foot - vec3(0.06, 0.0, 0.0), vec3(0.19, 0.08, 0.15))), 3.0));
	}
	return best;
}
vec2 map(vec3 p) {
	if (variant == 1) {
		vec2 best = vec2(max(egg(p, vec3(0.66, 0.24, 0.66)), -p.y - 0.02), 1.0);
		best = join(best, vec2(ring(p, 0.64, 0.05), 2.0));
		best = join(best, vec2(cone(p - vec3(0.0, 0.18, 0.0), 0.1, 0.05, 0.12), 2.0));
		return join(best, vec2(ball(p - vec3(0.0, 0.4, 0.0), 0.13), 6.0));
	}
	if (variant >= 2) {
		float d = ball(p, 0.86) + 0.02 * vnoise(p * 3.0) + 0.012 * vnoise(p * 9.0);
		return vec2(min(d, ring(turn_x(p, 0.5), 0.86, 0.03)), 7.0);
	}
	return body_map(p);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 6.5) {
		Skin s = metal(rgb(0x3c3f48) * (0.8 + 0.4 * vnoise(p * 6.0)), 0.42 + 0.15 * vnoise(p * 9.0));
		if (variant == 3) { float hot = pow(1.0 - abs(vnoise(p * 3.2)), 5.0); s.glow = vec3(3.2, 0.75, 0.08) * (0.18 + hot); s.metal = 0.4; }
		return s;
	}
	if (id > 5.5) { return mat(wood_color(p.yxz * 0.6, rgb(0x8a5a34), rgb(0x3a2012)), 0.4); }
	if (id > 4.5) { Skin s = mat(vec3(0.1, 0.02, 0.01), 0.1); s.glow = mix(vec3(1.7, 0.75, 0.12), vec3(4.0, 0.9, 0.08), pose.x); return s; }
	if (id > 3.5) {
		Skin s = mat(vec3(0.05), 1.0);
		float fire = 0.5 + 0.7 * vnoise(p * vec3(7.0, 5.0, 7.0));
		s.glow = mix(vec3(0.9, 0.12, 0.01), vec3(4.4, 2.0, 0.4), clamp(fire + 0.4 * pose.x, 0.0, 1.0)) * (0.7 + pose.x);
		return s;
	}
	float dirt = smoothstep(0.0, 0.5, vnoise(p * 3.0) + 0.5 * vnoise(p * 11.0));
	if (id > 2.5) { return metal(mix(rgb(0x34333a), rgb(0x5a4334), dirt * 0.6), 0.5); }
	if (id > 1.5) { return metal(mix(rgb(0xd8a448), rgb(0x7a5426), dirt * 0.6), 0.3); }
	vec3 c = mix(rgb(0xd07a4a), rgb(0x8a4026), dirt * 0.7);
	float green = smoothstep(0.25, 0.6, vnoise(p * 4.5 + 7.0) - 0.4 * n.y) * 0.6;
	Skin s = metal(mix(c, rgb(0x5a9a80), green), 0.26 + 0.3 * dirt * 0.5 + 0.3 * green);
	s.metal = 1.0 - 0.75 * green;
	s.glow = vec3(1.0, 0.13, 0.01) * pose.x * smoothstep(1.0, 0.35, p.y) * 0.8;
	return s;
}
#endif

#ifdef GHOST
// An old shroud that somebody still wears. pose.x: 1 hides its face, pose.y: moment of the waving hem.
float hood(vec3 p) {
	float d = egg(p - vec3(0.0, 0.42, 0.0), vec3(0.56, 0.6, 0.52));
	d = smin(d, cone(p - vec3(-0.05 - 0.18 * (0.3 - p.y) * (0.3 - p.y), -0.95, 0.0), 0.66, 0.5, 1.35), 0.2);
	return d;
}
vec2 map(vec3 p) {
	float a = atan(p.z, p.x);
	float low = smoothstep(0.5, -0.9, p.y);
	float fold = low * (0.075 * sin(a * 7.0 + pose.y + p.y * 2.0) + 0.04 * sin(a * 15.0 - pose.y * 1.3)) + 0.02 * vnoise(p * vec3(6.0, 2.0, 6.0));
	float d = abs(hood(p) + fold) - 0.028;
	float hem = -0.85 + 0.12 * sin(a * 5.0 + 1.0) + 0.1 * vnoise(vec3(a * 6.0, 1.0, pose.y * 0.2)) + 0.05 * sin(a * 23.0);
	d = max(d, hem - p.y);
	// The opening of the hood.
	vec3 f = p - vec3(0.34, 0.46, 0.4);
	d = smax(d, -egg(turn_y(f, 0.85), vec3(0.4, 0.36, 0.3)), 0.06);
	// Small holes.
	vec3 w = cells(p * 2.2 + 3.0);
	d = max(d, w.z > 0.7 ? 0.14 - w.x : -1.0);
	vec2 best = vec2(d * 0.7, 1.0);
	best = join(best, vec2(egg(p - vec3(0.16, 0.44, 0.17), vec3(0.4, 0.44, 0.36)), 2.0));
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		vec3 raised = vec3(0.62 + 0.1 * side, 0.12 + 0.05 * side, 0.1 + 0.5 * side);
		vec3 hiding = vec3(0.6 - 0.1 * side, 0.42, 0.34 + 0.22 * side);
		vec3 hand = mix(raised, hiding, pose.x);
		vec3 shoulder = vec3(0.1, -0.02, side * 0.46);
		vec3 elbow = mix(vec3(0.42, -0.24, side * 0.62), vec3(0.62, -0.2, side * 0.5), pose.x);
		float sleeve = bend(p, shoulder, elbow, mix(elbow, hand, 0.62), 0.17, 0.15).x + 0.02 * sin(p.y * 24.0);
		best = blend(best, vec2(sleeve * 0.8, 1.0), 0.08);
		vec3 up = mix(vec3(0.12, 0.22, 0.0), vec3(0.02, 0.24, 0.0), pose.x);
		float bone = rod(p, mix(elbow, hand, 0.55), hand, 0.05, 0.055);
		for (int f2 = 0; f2 < 4; f2++) {
			vec3 s = vec3(-0.03, 0.0, 0.06) * (float(f2) - 1.5);
			bone = smin(bone, min(rod(p, hand + s, hand + s * 1.7 + up * 0.55, 0.026, 0.02), rod(p, hand + s * 1.7 + up * 0.55, hand + s * 1.8 + up + vec3(0.04, 0.0, 0.0), 0.02, 0.012)), 0.02);
		}
		best = join(best, vec2(bone, 3.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { Skin b = flesh(rgb(0xcfd8e0), 0.5, 0.5); b.glow = rgb(0x5a80b0) * 0.18; return b; }
	if (id > 1.5) {
		Skin s = mat(vec3(0.004, 0.006, 0.014), 1.0);
		s.metal = 1.0;
		vec3 q = p - vec3(0.16, 0.44, 0.17);
		q = turn_y(q, 0.75);
		vec2 e = vec2(abs(q.z) - 0.145, q.y - 0.05 - 0.04 * pose.x);
		float light = smoothstep(0.085, 0.02, length(e * vec2(1.0, 0.8)));
		s.glow = (vec3(1.6, 2.6, 4.2) * light * light + vec3(0.04, 0.08, 0.2) * smoothstep(0.13, 0.0, length(e))) * step(0.0, q.x) * (1.0 - 0.75 * pose.x);
		return s;
	}
	vec3 c = mix(rgb(0xd5dbe6), rgb(0x7f8aa6), smoothstep(0.4, -0.9, p.y + 0.2 * vnoise(p * 3.0)));
	c *= 0.86 + 0.18 * vnoise(p * vec3(50.0, 50.0, 50.0)) + 0.2 * vnoise(p * 4.0);
	Skin s = flesh(c, 0.95, 0.65);
	s.glow = rgb(0x5a78b8) * 0.12;
	s.alpha = mix(1.0, 0.35, smoothstep(-0.55, -1.0, p.y));
	return s;
}
#endif
