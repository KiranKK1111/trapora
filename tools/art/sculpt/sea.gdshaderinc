// Everything that hunts under water. All look to the right.

float tri(vec2 p, vec2 a, vec2 b, vec2 c) {
	vec2 e0 = b - a; vec2 e1 = c - b; vec2 e2 = a - c;
	vec2 v0 = p - a; vec2 v1 = p - b; vec2 v2 = p - c;
	vec2 q0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
	vec2 q1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
	vec2 q2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
	float s = sign(e0.x * e2.y - e0.y * e2.x);
	vec2 d = min(min(vec2(dot(q0, q0), s * (v0.x * e0.y - v0.y * e0.x)), vec2(dot(q1, q1), s * (v1.x * e1.y - v1.y * e1.x))), vec2(dot(q2, q2), s * (v2.x * e2.y - v2.y * e2.x)));
	return -sqrt(d.x) * sign(d.y);
}
// A thin fin in the plane of the picture with a soft edge.
float fin(vec3 p, vec2 a, vec2 b, vec2 c, float thick, float soft_) { return smax(tri(p.xy, a, b, c) - soft_, abs(p.z) - thick, 0.03); }

#ifdef BEASTS
// 0 shark, 1 puffer, 2 puffer full of water, 3 moray, 4 clam, 5 jellyfish, 6 pike, and with open jaws: 7 shark, 8 pike, 9 moray.
bool is_shark() { return variant == 0 || variant == 7; }
bool is_pike() { return variant == 6 || variant == 8; }
bool is_eel() { return variant == 3 || variant == 9; }
float opening() { return variant == 7 ? 0.44 : variant == 8 ? 0.42 : variant == 9 ? 0.46 : 0.03; }
vec3 local(vec3 p) {
	if (variant == 4) { return turn_x(p, 0.42); }
	if (is_shark() || is_pike()) { return turn_x(turn_y(p, 0.16), 0.06); }
	return p;
}
// Height of the middle, half height and half width of a body at x.
vec3 shape(float x) {
	if (is_shark()) {
		float t = clamp((x + 1.6) / 3.36, 0.0, 1.0);
		float r = 0.045 * (1.0 - t) + 0.86 * pow(t, 0.95) * pow(1.0 - t, 0.52);
		return vec3(0.12 - 0.1 * smoothstep(0.6, 1.0, t), r, r * 0.88);
	}
	if (is_pike()) {
		float t = clamp((x + 1.45) / 3.22, 0.0, 1.0);
		float r = 0.09 * (1.0 - t) + 0.62 * pow(t, 0.6) * pow(1.0 - t, 0.62);
		r *= 1.0 - 0.28 * smoothstep(0.74, 0.92, t);
		float bill = sqrt(clamp((1.77 - x) / 0.16, 0.0, 1.0));
		return vec3(0.02 - 0.05 * smoothstep(1.0, 1.7, x), smax(r, 0.095 * bill, 0.05), smax(r * 0.72, 0.15 * bill, 0.05));
	}
	float t = clamp((1.84 - x) / 0.7, 0.0, 1.0);
	return vec3(0.02 + 0.03 * sin(x * 2.0), 0.29 * pow(t, 0.42) * (0.9 + 0.2 * exp(-pow((x - 1.0) / 0.28, 2.0))), 0.24 * pow(t, 0.42));
}
vec3 hinge() { return is_shark() ? vec3(0.98, -0.17, 0.0) : is_pike() ? vec3(1.02, -0.02, 0.0) : vec3(1.12, -0.03, 0.0); }
float lip(float x) { return hinge().y + (is_shark() ? 0.03 * sin((x - 0.98) * 6.0) - 0.06 : is_pike() ? 0.03 : 0.0) * smoothstep(0.0, 0.5, x - hinge().x); }
float body(vec3 p) {
	vec3 s = shape(p.x);
	float front = is_shark() ? 1.76 : is_pike() ? 1.77 : 1.84;
	float back = is_eel() ? -9.0 : is_shark() ? -1.66 : -1.5;
	float ry = max(s.y, 0.012);
	float rz = max(s.z, 0.012);
	vec2 q = vec2((p.y - s.x) / ry, p.z / rz);
	float k = length(q);
	float d = (k - 1.0) * min(ry, rz) * 0.85;
	return max(d, max(p.x - front, back - p.x));
}
// Head and lower jaw are the same body, cut along the lips. The jaw turns around its joint.
vec2 jawed(vec3 p, float teeth, float long_) {
	vec3 h = hinge();
	float open = opening();
	vec3 q = turn_z(p - h, -open) + h;
	vec3 u = turn_z(p - h, open * 0.32) + h;
	bool ahead = p.x > h.x - 0.5;
	float whole = body(p);
	if (!ahead) { return vec2(whole, 1.0); }
	float bend_ = smoothstep(-0.35, 0.1, p.x - h.x);
	float up = body(mix(p, u, bend_));
	float head = smax(up, min(u.x - h.x, lip(u.x) - u.y), 0.03);
	float low = smax(smax(body(q), q.y - lip(q.x) + 0.008, 0.02), h.x - 0.3 - q.x, 0.1);
	if (is_shark()) {
		vec3 chin = q - vec3(1.12, -0.265, 0.0);
		low = smin(low, smax(egg(chin + vec3(0.06, -0.01, 0.0), vec3(0.37, 0.1, 0.25 * (1.0 - 0.5 * clamp(chin.x / 0.4, 0.0, 1.0)))), q.y - lip(q.x) + 0.008, 0.02), 0.08);
	}
	vec2 best = vec2(smin(head, low, mix(0.012, 0.09, smoothstep(0.1, -0.1, p.x - h.x))), 1.0);
	best = head < low ? vec2(best.x, 1.0) : vec2(best.x, 1.2);
	// The dark inside where both halves meet.
	best = join(best, vec2(egg(p - h - vec3(0.02, -0.03, 0.0), vec3(0.16, 0.04 + (is_shark() ? 0.06 : 0.12) * open, 0.12)), 1.4));
	vec3 au = vec3(u.xy, abs(u.z));
	vec3 aq = vec3(q.xy, abs(q.z));
	float span = (is_shark() ? 1.44 : is_pike() ? 1.7 : 1.76) - h.x;
	// With the mouth shut the teeth lie behind the lips, and only their points show.
	long_ *= open > 0.1 ? 1.0 : is_shark() ? 0.35 : 0.22;
	float base = is_shark() ? 0.03 : 0.014;
	for (int i = 0; i < 11; i++) {
		float x = h.x + 0.05 + span * (float(i) + 0.5) / 11.0;
		float own = 0.65 + 0.7 * hash11(float(i) * 3.7 + teeth);
		vec3 s = shape(x);
		float wide = s.z * sqrt(max(1.0 - pow((lip(x) - s.x) / max(s.y, 0.01), 2.0), 0.02)) * 0.88;
		if (is_shark()) { wide = min(wide, 0.22 * sqrt(max(1.0 - pow((x - 1.1) / 0.5, 2.0), 0.0))); }
		vec3 a = vec3(x, lip(x) + 0.015, wide);
		best = join(best, vec2(spike(au, a, a + vec3(-0.025, -long_ * own, 0.0), base), 2.0));
		vec3 b = vec3(x + 0.02, lip(x) - 0.025, wide * 0.92);
		best = join(best, vec2(spike(aq, b, b + vec3(-0.025, long_ * own * 0.8, 0.0), base * 0.9), 2.0));
	}
	return best;
}
vec2 puffer(vec3 p) {
	bool full = variant == 2;
	vec3 c = vec3(full ? -0.02 : -0.05, 0.0, 0.0);
	vec3 q = p - c;
	float d = full ? egg(q, vec3(0.86, 0.84, 0.8)) : egg(q - vec3(0.05, 0.0, 0.0), vec3(0.5, 0.29, 0.3));
	if (d < 0.35) {
		vec3 way = normalize(q / (full ? vec3(1.0) : vec3(0.5, 0.29, 0.3)));
		vec3 k = cells(way * (full ? 9.0 : 10.0));
		float bare = smoothstep(0.5, 0.75, way.x);
		d -= (full ? 0.15 : 0.02) * pow(smoothstep(0.34, 0.0, k.x), 2.6) * (1.0 - bare);
	}
	float s = full ? 1.0 : 0.62;
	d = smin(d, egg(q - vec3(full ? 0.86 : 0.56, 0.0, 0.0), vec3(0.13, 0.11, 0.12) * s), 0.09);
	vec2 best = vec2(d * 0.5, 1.0);
	vec3 a = vec3(q.xy, abs(q.z));
	best = join(best, vec2(egg(q - vec3(full ? 0.97 : 0.63, 0.01, 0.0), vec3(0.055, 0.05, 0.07) * s), 2.0));
	best = join(best, vec2(ball(a - (full ? vec3(0.52, 0.3, 0.6) : vec3(0.33, 0.1, 0.215)), 0.095 * s), 4.0));
	float x = full ? -0.8 : -0.42;
	float rays = 0.012 * sin(atan(q.y, q.x - x + 0.25) * 34.0);
	best = join(best, vec2(fin(q, vec2(x, 0.03), vec2(x - 0.4 * s, 0.32 * s), vec2(x - 0.4 * s, -0.32 * s), 0.018, 0.02) + rays * 0.5, 3.0));
	vec3 g = q - (full ? vec3(-0.05, -0.05, 0.78) : vec3(0.02, -0.02, 0.29));
	g = turn_y(g, 0.5);
	best = join(best, vec2(fin(g, vec2(0.05, 0.0) * s, vec2(-0.32, 0.24) * s, vec2(-0.32, -0.22) * s, 0.016, 0.03) + 0.5 * rays, 3.0));
	best = join(best, vec2(fin(q, vec2(x + 0.2 * s, full ? 0.72 : 0.24), vec2(x - 0.02 * s, full ? 0.88 : 0.4), vec2(x + 0.02 * s, full ? 0.5 : 0.16), 0.014, 0.02), 3.0));
	return best;
}
float shell(vec3 q, float up) {
	float a = atan(q.z, q.x);
	float rib = 0.5 + 0.5 * cos(a * 14.0);
	float d = egg(q, vec3(0.93, 0.6, 0.62)) - 0.045 * rib * smoothstep(0.0, 0.25, length(q.xz)) - 0.012 * sin(length(q) * 46.0);
	float rim = 0.05 + 0.07 * cos(a * 14.0);
	d = smax(d, up * q.y + (up > 0.0 ? -rim : rim) * up * up, 0.04);
	return smax(d, -egg(q, vec3(0.84, 0.5, 0.54)), 0.03) * 0.6;
}
vec2 clam(vec3 p) {
	if (p.x < 0.0) {
		vec3 q = p - vec3(-1.0, 0.1, 0.0);
		vec2 best = vec2(shell(q, 1.0), 1.0);
		float a = atan(q.z, q.x);
		vec3 m = q - vec3(0.0, -0.02 + 0.05 * sin(a * 7.0) * smoothstep(0.3, 0.8, length(q.xz)), 0.0);
		best = join(best, vec2((egg(m, vec3(0.85, 0.12, 0.55)) - 0.02 * vnoise(q * 9.0)) * 0.6, 5.0));
		return best;
	}
	vec3 q = p - vec3(1.0, -0.22, 0.0);
	return vec2(shell(q, -1.0), 1.0);
}
vec2 jelly(vec3 p) {
	vec3 q = p - vec3(0.0, 0.18, 0.0);
	float a = atan(q.z, q.x);
	float d = egg(q, vec3(0.64, 0.62, 0.62));
	d = smax(d, -egg(q + vec3(0.0, 0.12, 0.0), vec3(0.57, 0.52, 0.55)), 0.04);
	d = smax(d, -0.13 - 0.05 * cos(a * 12.0) - q.y, 0.04) - 0.012 * cos(a * 24.0) * smoothstep(0.5, -0.1, q.y);
	vec2 best = vec2(d * 0.7, 1.0);
	for (int i = 0; i < 14; i++) {
		float k = float(i);
		float w = k * 2.4;
		vec3 from = vec3(cos(w) * 0.55, 0.06, sin(w) * 0.5);
		vec2 t = bend(p, from, from + vec3(0.12 * sin(k * 3.0), -0.5, 0.0), from * vec3(0.8, 0.0, 0.8) + vec3(0.14 * sin(k * 5.0), -0.6 - 0.36 * hash11(k), 0.0), 0.016, 0.005);
		best = join(best, vec2(t.x, 6.0));
	}
	for (int i = 0; i < 4; i++) {
		float k = float(i);
		vec3 from = vec3(-0.18 + 0.12 * k, 0.12, 0.1 * sin(k * 4.0));
		vec2 t = bend(p, from, from + vec3(0.1 * sin(k * 2.0 + 1.0), -0.45, 0.0), from + vec3(0.12 * sin(k * 3.0), -0.95, 0.0), 0.1, 0.02);
		t.x += 0.022 * sin(p.y * 20.0 + k * 2.0 + p.x * 16.0) + 0.012 * sin(p.y * 47.0 - p.x * 30.0 + k);
		best = join(best, vec2(t.x * 0.45, 7.0));
	}
	return best;
}
vec2 map(vec3 p) {
	p = local(p);
	if (variant == 1 || variant == 2) { return puffer(p); }
	if (variant == 4) { return clam(p); }
	if (variant == 5) { return jelly(p); }
	vec3 a = vec3(p.xy, abs(p.z));
	vec2 best = jawed(p, is_shark() ? 1.0 : 5.0, is_shark() ? 0.075 : is_pike() ? 0.05 : 0.06);
	vec3 u = p.x > hinge().x - 0.3 ? turn_z(p - hinge(), opening() * 0.32) + hinge() : p;
	vec3 au = vec3(u.xy, abs(u.z));
	if (is_shark()) {
		best.x = smax(best.x, -(abs(a.x + 0.12 * (a.y - 0.1) - 0.5 - 0.07 * clamp(round((a.x - 0.5) / 0.07), -2.0, 2.0)) - 0.006 + 1.6 * max(abs(a.y - 0.08) - 0.16, 0.0) + 2.0 * max(0.2 - a.z, 0.0)), 0.02);
		best = join(best, vec2(ball(au - vec3(1.2, 0.1, 0.225), 0.042), 4.0));
		vec3 up_ = p + vec3(0.9 * pow(max(p.y - 0.4, 0.0), 2.0) - 0.05, 0.0, 0.0);
		best = blend(best, vec2(fin(up_, vec2(0.14, 0.4), vec2(-0.22, 0.9), vec2(-0.34, 0.36), 0.024, 0.035), 1.0), 0.09);
		best = blend(best, vec2(fin(p, vec2(-1.0, 0.18), vec2(-1.2, 0.38), vec2(-1.25, 0.14), 0.016, 0.015), 1.0), 0.05);
		best = blend(best, vec2(fin(p, vec2(-0.95, 0.02), vec2(-1.17, -0.17), vec2(-1.2, 0.05), 0.016, 0.015), 1.0), 0.05);
		vec3 t_ = p + vec3(0.22 * (p.y - 0.1) * (p.y - 0.1) - 0.04, 0.0, 0.0);
		best = blend(best, vec2(min(fin(t_, vec2(-1.42, 0.08), vec2(-1.76, 0.88), vec2(-1.72, 0.12), 0.022, 0.03), fin(t_, vec2(-1.44, 0.14), vec2(-1.76, -0.44), vec2(-1.7, 0.1), 0.022, 0.025)), 1.0), 0.09);
		vec3 g = turn_x(a - vec3(0.4, -0.12, 0.26), -0.75);
		g.x += 0.45 * g.y * g.y;
		best = blend(best, vec2(fin(g, vec2(0.16, 0.02), vec2(-0.3, -0.56), vec2(-0.2, 0.0), 0.024, 0.03), 1.0), 0.07);
	} else if (is_pike()) {
		if (best.y < 1.3 && best.x < 0.1) { best.x -= 0.007 * smoothstep(0.1, 0.5, cells(vec3(p.x * 15.0 - p.y * 5.0, p.y * 17.0, p.z * 15.0)).y) * smoothstep(0.85, 0.6, p.x); }
		best.x = smax(best.x, -(abs(length((p.xy - vec2(0.5, 0.0)) * vec2(1.0, 0.8)) - 0.2) - 0.005 + 1.5 * max(0.56 - p.x, 0.0) + 2.0 * max(0.12 - a.z, 0.0)), 0.02);
		best = join(best, vec2(ball(au - vec3(1.12, 0.13, 0.13), 0.05), 4.0));
		float rays = 0.0012 * sin(p.x * 70.0 + p.y * 24.0);
		best = blend(best, vec2(min(fin(p, vec2(-0.62, 0.22), vec2(-1.05, 0.72), vec2(-1.12, 0.12), 0.014, 0.04), fin(p, vec2(-0.7, -0.1), vec2(-1.02, -0.56), vec2(-1.14, -0.04), 0.014, 0.04)) + rays, 3.0), 0.02);
		best = blend(best, vec2(min(fin(p, vec2(-1.38, 0.06), vec2(-1.9, 0.6), vec2(-1.66, 0.02), 0.014, 0.03), fin(p, vec2(-1.38, -0.02), vec2(-1.9, -0.56), vec2(-1.66, 0.02), 0.014, 0.03)) + rays, 3.0), 0.02);
		vec3 g = turn_x(a - vec3(0.45, -0.22, 0.12), -0.5);
		best = join(best, vec2(fin(g, vec2(0.06, 0.02), vec2(-0.3, -0.3), vec2(-0.12, 0.02), 0.012, 0.03) + rays, 3.0));
		best = join(best, vec2(fin(g + vec3(0.72, -0.02, 0.0), vec2(0.06, 0.02), vec2(-0.24, -0.24), vec2(-0.12, 0.02), 0.012, 0.03) + rays, 3.0));
	} else {
		best = join(best, vec2(ball(au - vec3(1.42, 0.13, 0.155), 0.05), 4.0));
		float h = 0.17 * smoothstep(1.1, 0.4, p.x) * (0.95 + 0.05 * sin(p.x * 4.0));
		float ribbon = max(abs(p.z + 0.015 * sin(p.x * 5.0)) - 0.02 * smoothstep(0.5, 0.2, p.y - 0.1 - h), max(p.y - 0.27 - h, 0.1 - p.y));
		best = blend(best, vec2(max(ribbon * 0.8, p.x - 1.0), 3.0), 0.03);
		best.x = smax(best.x, -egg(a - vec3(0.86, -0.02, 0.27), vec3(0.05, 0.04, 0.07)), 0.03);
	}
	return best;
}
Skin eye_skin(vec3 q, vec3 iris, float size) {
	float r = length(q.xy) / size;
	vec3 c = mix(rgb(0x050505), iris * (0.6 + 0.6 * vnoise(vec3(atan(q.y, q.x) * 7.0, r * 3.0, 1.0))), smoothstep(0.36, 0.44, r));
	return mat(mix(c, rgb(0x0a0a0a), smoothstep(0.8, 0.95, r)), 0.04);
}
Skin skin(vec3 world, vec3 n, float id) {
	vec3 p = local(world);
	n = local(n);
	vec3 a = vec3(p.xy, abs(p.z));
	if (variant == 5) {
		float a_ = atan(p.z, p.x);
		Skin s;
		if (id > 6.5) { s = flesh(mix(rgb(0xe86ac8), rgb(0xffd8f4), 0.5 + 0.5 * vnoise(p * 12.0)), 0.2, 1.0); s.alpha = 0.78; s.glow = vec3(0.14, 0.03, 0.12); return s; }
		if (id > 5.5) { s = flesh(rgb(0xf8b8e8), 0.3, 1.0); s.alpha = 0.7; s.glow = vec3(0.12, 0.04, 0.12); return s; }
		float stripe = pow(0.5 + 0.5 * cos(a_ * 8.0), 6.0);
		float edge = 1.0 - abs(n.z);
		s = flesh(mix(rgb(0xb84ac8), rgb(0xffd0f8), clamp(stripe * 0.6 + pow(edge, 2.0) * 0.8, 0.0, 1.0)), 0.08, 1.0);
		s.alpha = clamp(0.5 + 0.5 * pow(edge, 1.5) + 0.2 * stripe, 0.0, 0.95);
		s.glow = vec3(0.12, 0.03, 0.16);
		return s;
	}
	if (variant == 4) {
		if (id > 4.5) {
			// The mantle of a giant clam: deep blue green, with a net of darker lines and rows of small bright dots.
			float v = vnoise(p * vec3(4.0, 2.0, 4.0));
			vec3 c = mix(rgb(0x0c2f44), rgb(0x1a7a72), smoothstep(-0.3, 0.5, v));
			vec3 k = cells(vec3(p.x * 11.0, 1.0, p.z * 11.0) + 0.4 * vnoise(p * 6.0));
			c = mix(c, rgb(0x071a26), 0.7 * smoothstep(0.1, 0.0, k.y - k.x));
			c = mix(c, rgb(0x6fd8c4), 0.8 * smoothstep(0.13, 0.05, cells(vec3(p.x * 26.0, 2.0, p.z * 26.0)).x));
			c = mix(c, rgb(0x2a1a3a), 0.5 * smoothstep(0.62, 0.8, length((p.xz - vec2(-1.0, 0.0)) / vec2(0.85, 0.55))));
			Skin s = flesh(c, 0.2, 0.6);
			s.glow = c * 0.05;
			return s;
		}
		float grow = 0.5 + 0.5 * sin(length(p - vec3(p.x < 0.0 ? -1.0 : 1.0, 0.0, 0.0)) * 40.0 + 2.0 * vnoise(p * 5.0));
		vec3 c = mix(rgb(0x7a6a5e), rgb(0xe8dcc8), 0.35 + 0.35 * grow + 0.3 * vnoise(p * 7.0));
		c = mix(c, rgb(0x5a6a3a), 0.6 * smoothstep(0.1, 0.6, vnoise(p * 3.5 + 7.0)));
		return mat(c, 0.55);
	}
	if (variant == 1 || variant == 2) {
		vec3 q = p + vec3(0.02, 0.0, 0.0);
		if (id > 3.5) { return eye_skin(variant == 2 ? a - vec3(0.5, 0.3, 0.6) : a - vec3(0.28, 0.1, 0.215), rgb(0x7a6a34), variant == 2 ? 0.095 : 0.059); }
		if (id > 2.5) { Skin fin_ = flesh(mix(rgb(0xa8843e), rgb(0xd9bf80), 0.5 + 0.18 * sin(atan(p.y, p.x + 0.4) * 34.0) + 0.3 * vnoise(p * 5.0)), 0.35, 0.9); fin_.alpha = 0.9; return fin_; }
		if (id > 1.5) { return flesh(rgb(0xf0e0c8), 0.2, 0.3); }
		float up = p.y / (variant == 2 ? 0.8 : 0.3);
		float blotch = smoothstep(0.05, 0.3, fbm2(p * (variant == 2 ? 5.0 : 9.0)) + 0.25 * up - 0.1);
		vec3 c = mix(rgb(0xb59a5a), rgb(0x4a3a20), blotch * smoothstep(-0.1, 0.3, up));
		// Small dark dots all over the back, as a porcupine fish has them.
		c = mix(c, rgb(0x241a0e), 0.7 * smoothstep(0.16, 0.06, cells(p * (variant == 2 ? 9.0 : 16.0) + 2.0).x) * smoothstep(-0.2, 0.2, up));
		c = mix(rgb(0xe9e2cf), c, smoothstep(-0.3, 0.1, up + 0.12 * vnoise(p * 8.0)));
		return flesh(c, 0.25, 0.4);
	}
	if (id > 3.5) {
		vec3 h = hinge();
		vec3 u = turn_z(p - h, opening() * 0.32) + h;
		vec3 at = is_shark() ? vec3(1.2, 0.1, 0.0) : is_pike() ? vec3(1.12, 0.13, 0.0) : vec3(1.42, 0.13, 0.0);
		if (is_shark()) { return mat(rgb(0x060708), 0.03); }
		return eye_skin(u - at, is_pike() ? rgb(0xe8b030) : rgb(0xc89a40), 0.05);
	}
	if (id > 2.5) {
		if (is_pike()) {
			// Fins of a pike: olive brown turning rusty towards the edge, with dark blotches and fine rays.
			vec3 f = mix(rgb(0x4a4420), rgb(0x8a5226), clamp(0.4 + 0.6 * vnoise(p * 3.0) + 0.3 * abs(p.y), 0.0, 1.0));
			f = mix(f, rgb(0x1c180c), 0.75 * smoothstep(0.12, 0.4, vnoise(p * vec3(9.0, 7.0, 3.0) + 4.0)));
			f *= 0.9 + 0.1 * sin(p.x * 70.0 + p.y * 24.0);
			Skin fin_ = flesh(f, 0.45, 0.8);
			fin_.alpha = 0.94;
			return fin_;
		}
		vec3 f = mix(rgb(0x2a1e10), rgb(0x4a3a1c), 0.5 + 0.5 * vnoise(p * vec3(6.0, 6.0, 6.0)));
		f = mix(f, rgb(0xb09a58), 0.7 * smoothstep(0.2, 0.08, cells(vec3(p.x * 13.0, p.y * 13.0, 1.0)).x));
		return flesh(mix(f, rgb(0xc8b478), 0.5 * smoothstep(0.06, 0.0, 0.27 + 0.17 * smoothstep(1.1, 0.4, p.x) - p.y)), 0.3, 0.7);
	}
	if (id > 1.9) { return flesh(rgb(0xf6f0e2), 0.12, 0.35); }
	if (id > 1.35) { return flesh(rgb(0x4a0a14), 0.2, 0.3); }
	vec3 s_ = shape(p.x);
	float up = (p.y - s_.x) / max(s_.y, 0.02);
	vec3 c;
	float rough = 0.42;
	if (is_shark()) {
		float edge = up + 0.1 + 0.14 * fbm2(vec3(p.x * 5.0, p.y * 9.0, 2.0)) - 0.12 * smoothstep(0.9, 1.6, p.x);
		c = mix(rgb(0xd9dad4), mix(rgb(0x5a6a72), rgb(0x232d33), smoothstep(0.0, 1.0, up)), smoothstep(-0.14, 0.1, edge + 0.07 * vnoise(p * vec3(11.0, 5.0, 3.0))));
		c *= 0.82 + 0.16 * vnoise(p * vec3(14.0, 30.0, 14.0)) + 0.4 * fbm2(p * vec3(2.0, 4.0, 3.0));
		c = mix(c, rgb(0x9ab0bc), 0.5 * smoothstep(0.012, 0.0, abs(p.y - 0.3 - 0.5 * (p.x - 0.75))) * smoothstep(0.1, 0.06, abs(p.x - 0.75)));
	} else if (is_pike()) {
		c = mix(rgb(0x7c8440), rgb(0x1e2a14), smoothstep(-0.1, 0.9, up));
		c *= 0.75 + 0.55 * fbm2(p * vec3(3.0, 5.0, 3.0)) + 0.25;
		vec3 k = cells(vec3(p.x * 7.0 + 0.6 * vnoise(p * 4.0), p.y * 16.0 + 0.8 * vnoise(p * 3.0), 1.0));
		c = mix(c, rgb(0xc8c078), 0.6 * smoothstep(0.42, 0.2, k.x) * smoothstep(0.85, 0.6, p.x) * smoothstep(0.85, 0.4, abs(up + 0.1)));
		c = mix(c, rgb(0xe2d8b0), smoothstep(-0.4, -0.85, up + 0.15 * vnoise(p * 7.0)));
		vec3 scale_ = cells(vec3(p.x * 26.0, p.y * 30.0, p.z * 20.0));
		c *= 0.86 + 0.24 * smoothstep(0.05, 0.4, scale_.y - scale_.x);
		c = mix(c, rgb(0x2a3418), 0.55 * smoothstep(0.03, 0.0, abs(a.y - 0.12 - 0.12 * (1.12 - a.x)) ) * step(0.7, p.x) * step(p.x, 1.6));
		rough = 0.34;
	} else {
		// A moray: dark chocolate, sprinkled all over with small pale spots that crowd together on the head, and a pale throat.
		vec3 k = cells(vec3(p.x * 13.0, p.y * 13.0, p.z * 13.0) + 0.5 * vnoise(p * 4.0));
		vec3 k2 = cells(p * 27.0 + 3.0);
		c = mix(rgb(0x24180c), rgb(0x3e2c16), 0.5 + 0.5 * fbm2(p * 3.0));
		c = mix(c, rgb(0xbfa55c), 0.85 * smoothstep(0.24, 0.1, k.x) * step(0.25, k.z));
		c = mix(c, rgb(0xa88c48), 0.6 * smoothstep(0.2, 0.08, k2.x) * step(0.55, k2.z));
		c = mix(c, rgb(0x9c8450), 0.5 * smoothstep(-0.35, -1.0, up));
		rough = 0.24;
	}
	// Flesh inside the mouth.
	vec3 h = hinge();
	if (opening() > 0.1 && p.x > h.x + 0.02) {
		vec3 q = turn_z(p - h, -opening()) + h;
		vec3 u = turn_z(p - h, opening() * 0.32) + h;
		float inner = id > 1.1 ? smoothstep(0.03, 0.0, abs(q.y - lip(q.x))) : smoothstep(0.03, 0.0, abs(u.y - lip(u.x)));
		inner *= smoothstep(0.3, 0.7, abs(n.y));
		c = mix(c, rgb(0xb84a50) * (0.8 + 0.4 * vnoise(p * vec3(9.0, 9.0, 24.0))), inner);
	}
	return flesh(c, rough, 0.2);
}
#endif
