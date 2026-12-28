// Buildings and other landmarks in the distance. All are tinted by the world: the second colour is for roofs, sails
// and moss, the accent for windows, gold and trims. Every model stands on y = 0.

float seam(float x, float wide) { return smoothstep(wide, wide * 0.3, abs(fract(x + 0.5) - 0.5)); }
float bricks(vec2 u, float wide) { u.x += 0.5 * mod(floor(u.y), 2.0); return max(seam(u.y, wide), seam(u.x, wide * 0.55)); }
vec2 wall(vec3 p, vec3 n) { return abs(n.x) > abs(n.z) ? vec2(p.z, p.y) : vec2(p.x, p.y); }
vec2 round_wall(vec3 p, float r) { return vec2(atan(p.z, p.x) * r, p.y); }
Skin masonry(vec2 u, vec3 p, float size, float light) {
	vec2 g = u * size;
	float row = floor(g.y);
	float own = hash13(vec3(floor(g.x + 0.5 * mod(row, 2.0)), row, 3.0));
	float worn = 0.5 + 0.5 * fbm2(p * 2.3);
	return tinted(light * (0.72 + 0.35 * own + 0.25 * worn) * (1.0 - 0.6 * bricks(g, 0.09)), 0.0, 0.0, 0.9);
}
Skin shingles(vec2 u, vec3 p, float size, float light) {
	vec2 g = u * vec2(size, size * 0.75);
	float row = floor(g.y);
	float x = g.x + 0.5 * mod(row, 2.0);
	float own = hash13(vec3(floor(x), row, 7.0));
	return tinted(light * (0.6 + 0.5 * own) * (0.55 + 0.55 * (1.0 - fract(g.y))) * (1.0 - 0.6 * seam(x, 0.09)), 1.0, 0.0, 0.7);
}
Skin lit(float power) { Skin s = tinted(0.9, 0.0, 1.0, 0.4); s.glow = vec3(power); return s; }
Skin gold() { Skin s = tinted(0.75, 0.0, 1.0, 0.25); return s; }
// A window with a frame and bars. Returns 0 outside, 1 on the frame, 2 on the glass.
float window_at(vec2 u, vec2 half_size) {
	float arch = u.y > half_size.y - half_size.x ? length(u - vec2(0.0, half_size.y - half_size.x)) - half_size.x : max(abs(u.x) - half_size.x, -u.y - half_size.y);
	if (arch > 0.25 * half_size.x) { return 0.0; }
	if (arch > 0.0 || abs(u.x) < half_size.x * 0.1 || abs(u.y) < half_size.x * 0.1) { return 1.0; }
	return 2.0;
}

#ifdef PYRAMID
const float H = 2.0;
vec2 map(vec3 p) {
	float worn = 0.05 * fbm2(p * 1.7) + 0.016 * vnoise(p * 9.0);
	float q = max(abs(p.x), abs(p.z));
	float row = 22.0 / H;
	float smooth_ = step(1.62, p.y);
	float y = mix(floor(p.y * row) / row + 0.5 * smoothstep(0.75, 1.0, fract(p.y * row)) / row, p.y, smooth_);
	return vec2(max((q + (y - H) * 0.95) * 0.6 + worn * (1.0 - smooth_), -p.y - 0.2) * 0.8, smooth_);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 0.5) { Skin s = gold(); s.color *= 0.85 + 0.2 * vnoise(p * 9.0); return s; }
	vec2 u = (abs(p.x) > abs(p.z) ? p.zy : p.xy) * vec2(6.0, 11.0);
	float own = hash13(vec3(floor(u.x + 0.5 * mod(floor(u.y), 2.0)), floor(u.y), 1.0));
	float sand = smoothstep(0.3, 0.9, n.y + 0.4 * vnoise(p * 3.0));
	return tinted((0.45 + 0.25 * own + 0.2 * sand + 0.14 * fbm2(p * 4.0)) * (1.0 - 0.45 * seam(u.x + 0.5 * mod(floor(u.y), 2.0), 0.05)), 0.0, 0.0, 0.95);
}
#endif

#ifdef PAGODA
float roof(vec3 p, float r, float h) {
	vec3 a = abs(p);
	float q = max(a.x, a.z);
	float c = min(a.x, a.z) / r;
	float t = clamp(1.0 - q / r, 0.0, 1.0);
	float ribs = 0.012 * cos((a.x > a.z ? p.z : p.x) * 60.0);
	float y = h * pow(t, 1.45) + 0.2 * r * c * c * c * c * (1.0 - t);
	return max(abs(p.y - y) - 0.035 - ribs, q - r) * 0.55;
}
vec2 map(vec3 p) {
	vec2 best = vec2(box(p - vec3(0.0, 0.06, 0.0), vec3(0.95, 0.14, 0.95), 0.02), 0.0);
	for (int i = 0; i < 5; i++) {
		float k = float(i);
		float r = 0.62 - 0.085 * k;
		float y = 0.2 + 0.72 * k * (1.0 - 0.025 * k);
		vec3 q = p - vec3(0.0, y, 0.0);
		if (abs(q.y - 0.35) > 0.9) { continue; }
		best = join(best, vec2(box(q - vec3(0.0, 0.24, 0.0), vec3(r, 0.3, r), 0.01), 1.0));
		vec3 a = vec3(abs(q.x), q.y, abs(q.z));
		best = join(best, vec2(rod(a, vec3(r, 0.0, r), vec3(r, 0.5, r), 0.035, 0.035), 2.0));
		best = join(best, vec2(box(q - vec3(0.0, 0.5, 0.0), vec3(r * 1.12, 0.035, r * 1.12), 0.01), 2.0));
		// A gallery with a rail.
		if (i > 0) {
			best = join(best, vec2(box(q - vec3(0.0, -0.02, 0.0), vec3(r * 1.22, 0.02, r * 1.22), 0.005), 2.0));
			float rail = max(abs(max(a.x, a.z) - r * 1.2) - 0.012, min(abs(q.y - 0.12) - 0.012, max(abs(q.y - 0.05) - 0.07, abs(fract((a.x > a.z ? a.z : a.x) * 7.0) - 0.5) / 7.0 - 0.012)));
			best = join(best, vec2(rail * 0.8, 2.0));
		}
		best = join(best, vec2(roof(q - vec3(0.0, 0.54, 0.0), r * 1.75, 0.34), 3.0));
	}
	vec3 t = p - vec3(0.0, 3.92, 0.0);
	best = join(best, vec2(rod(t, vec3(0.0, -0.4, 0.0), vec3(0.0, 0.75, 0.0), 0.035, 0.01), 4.0));
	if (t.y > -0.2) { for (int i = 0; i < 5; i++) { best = join(best, vec2(ring(t - vec3(0.0, 0.1 * float(i), 0.0), 0.12 - 0.016 * float(i), 0.018), 4.0)); } }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return gold(); }
	if (id > 2.5) { float x = abs(p.x) > abs(p.z) ? p.z : p.x; return tinted(0.42 + 0.16 * cos(x * 60.0) + 0.12 * vnoise(p * 7.0), 1.0, 0.0, 0.5); }
	if (id > 1.5) { return tinted(0.26 + 0.08 * vnoise(p * 9.0), 1.0, 0.0, 0.7); }
	if (id < 0.5) { return masonry(wall(p, n), p, 8.0, 0.6); }
	float level = floor((p.y - 0.2) / 0.69);
	vec2 u = wall(p, n);
	float x = abs(abs(u.x) - 0.0);
	float r = 0.62 - 0.085 * level;
	vec2 w = vec2(mod(u.x + r / 3.0, r / 1.5) - r / 3.0, u.y - 0.2 - 0.69 * level - 0.24);
	float side = max(abs(w.x) - r * 0.23, abs(w.y) - 0.15);
	if (side < 0.0 && abs(u.x) < r * 0.95) {
		float bars = max(seam(w.x * 14.0, 0.14), seam(w.y * 14.0, 0.14));
		return bars > 0.5 ? tinted(0.2, 1.0, 0.0, 0.8) : lit(0.7);
	}
	return tinted(0.6 + 0.12 * vnoise(p * 5.0), 0.0, 0.0, 0.9);
}
#endif

#ifdef HOUSE
// Two old houses that lean, one to each side.
vec3 warp(vec3 p) { float s = variant == 0 ? 1.0 : -1.0; p.x -= s * (0.05 * p.y * p.y + 0.06 * sin(p.y * 1.7)); return p; }
const float EAVE = 1.7;
vec2 map(vec3 p) {
	p = warp(p);
	float wide = 0.62 + 0.09 * p.y;
	vec2 best = vec2(box(p - vec3(0.0, 0.8, 0.0), vec3(wide, 0.95, 0.62), 0.02) * 0.8 - 0.006 * seam(p.y * 7.0, 0.12), 1.0);
	float gable = max(max(abs(p.x) * 0.86 + (p.y - EAVE) * 0.5 - 0.62, EAVE - 0.05 - p.y), abs(p.z) - 0.62);
	best = join(best, vec2(gable, 1.0));
	vec3 a = vec3(abs(p.x), p.y - EAVE + 0.02 * sin(p.z * 5.0), p.z);
	vec3 r = turn_z(a - vec3(0.46, 0.68, 0.0), -1.035);
	best = join(best, vec2(box(r, vec3(0.86, 0.045 + 0.02 * fract(r.x * 6.0), 0.8), 0.01) * 0.8, 3.0));
	best = join(best, vec2(box(a - vec3(0.0, 1.42, 0.0), vec3(0.06, 0.05, 0.84), 0.02), 2.0));
	// Corner posts, beams, a crooked chimney.
	best = join(best, vec2(box(vec3(abs(p.x) - wide, p.y - 0.8, abs(p.z) - 0.62), vec3(0.05, 0.95, 0.05), 0.01) * 0.8, 2.0));
	best = join(best, vec2(box(p - vec3(0.0, EAVE - 0.05, 0.0), vec3(0.82, 0.05, 0.66), 0.01), 2.0));
	best = join(best, vec2(box(p - vec3(0.0, 0.9, 0.0), vec3(wide + 0.03, 0.04, 0.65), 0.01) * 0.8, 2.0));
	vec3 c = turn_z(p - vec3(0.48, 2.75, -0.2), -0.09);
	best = join(best, vec2(min(box(c, vec3(0.14, 0.62, 0.14), 0.01), box(c - vec3(0.0, 0.58, 0.0), vec3(0.18, 0.05, 0.18), 0.01)), 4.0));
	// A small dormer and a stair.
	vec3 d = p - vec3(-0.42, 2.25, 0.42);
	best = join(best, vec2(max(max(abs(d.x) - 0.17, abs(d.z) - 0.32), max(abs(d.x) * 0.75 + d.y * 0.66 - 0.24, -d.y - 0.5)), 1.0));
	best = join(best, vec2(max(abs(abs(d.x) * 0.75 + d.y * 0.66 - 0.27) - 0.025, max(abs(d.x) - 0.26, abs(d.z) - 0.38)), 3.0));
	for (int i = 0; i < 3; i++) { best = join(best, vec2(box(p - vec3(0.0, 0.02 + 0.09 * float(i), 0.98 - 0.12 * float(i)), vec3(0.34, 0.05, 0.12), 0.01), 4.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	p = warp(p);
	if (id > 3.5) { return masonry(wall(p, n), p, 9.0, 0.5); }
	if (id > 2.5) { vec3 r = turn_z(vec3(abs(p.x), p.y - EAVE, p.z) - vec3(0.46, 0.68, 0.0), -1.035); return shingles(vec2(p.z, r.x), p, 8.0, 0.62); }
	if (id > 1.5) { return tinted(0.24 + 0.08 * vnoise(p * vec3(18.0, 3.0, 18.0)), 0.0, 0.0, 0.9); }
	vec2 u = wall(p, n);
	float w = 0.0;
	if (abs(n.z) > 0.6) {
		w = max(window_at(u - vec2(-0.38, 1.3), vec2(0.13, 0.21)), window_at(u - vec2(0.38, 1.3), vec2(0.13, 0.21)));
		w = max(w, window_at(u - vec2(0.0, 2.25), vec2(0.13, 0.2)));
		w = max(w, window_at(u - vec2(-0.42, 2.2), vec2(0.08, 0.12)));
		vec2 door = u - vec2(0.0, 0.52);
		if (max(abs(door.x) - 0.19, abs(door.y) - 0.34) < 0.0) { return tinted(0.2 - 0.12 * seam(u.x * 11.0, 0.1), 1.0, 0.0, 0.8); }
	} else {
		w = max(window_at(vec2(mod(u.x, 0.6) - 0.3, u.y - 1.3), vec2(0.13, 0.21)), window_at(u - vec2(0.0, 0.5), vec2(0.15, 0.2)));
	}
	if (w > 1.5) { return lit(0.9); }
	if (w > 0.5) { return tinted(0.2, 0.0, 0.0, 0.8); }
	return tinted((0.5 + 0.18 * hash11(floor(u.y * 7.0)) + 0.14 * vnoise(vec3(u.x * 3.0, u.y * 40.0, 1.0))) * (1.0 - 0.5 * seam(u.y * 7.0, 0.1)), 0.0, 0.0, 0.9);
}
#endif

#ifdef TOWER
// 0 a block with setbacks, 1 a slim glass tower, 2 a round one.
vec2 map(vec3 p) {
	vec2 best;
	if (variant == 0) {
		best = vec2(min(box(p - vec3(0.0, 1.3, 0.0), vec3(0.62, 1.3, 0.55), 0.01), min(box(p - vec3(0.0, 2.8, 0.0), vec3(0.46, 0.5, 0.42), 0.01), box(p - vec3(0.0, 3.4, 0.0), vec3(0.28, 0.25, 0.26), 0.01))), 1.0);
		best = join(best, vec2(min(box(p - vec3(0.0, 2.62, 0.0), vec3(0.66, 0.04, 0.59), 0.01), box(p - vec3(0.0, 3.3, 0.0), vec3(0.5, 0.03, 0.46), 0.01)), 0.0));
		best = join(best, vec2(rod(p, vec3(0.0, 3.6, 0.0), vec3(0.0, 4.35, 0.0), 0.035, 0.008), 0.0));
		best = join(best, vec2(ball(p - vec3(0.0, 4.36, 0.0), 0.045), 3.0));
		best = join(best, vec2(drum(p - vec3(-0.45, 2.8, 0.1), 0.1, 0.18, 0.02), 0.0));
	} else if (variant == 1) {
		float cut = 0.0;
		best = vec2(max(box(p - vec3(0.0, 2.0, 0.0), vec3(0.44, 2.2, 0.4), 0.01), (p.y - 3.9 + 1.1 * p.x) * 0.67), 1.0);
		best = join(best, vec2(box(p - vec3(0.47, 1.7, 0.36), vec3(0.03, 1.45, 0.03), 0.02), 2.0));
		best = join(best, vec2(box(p - vec3(-0.47, 1.9, 0.36), vec3(0.03, 1.75, 0.03), 0.02), 3.0));
		best = join(best, vec2(box(p - vec3(0.0, 0.3, 0.0), vec3(0.62, 0.32, 0.55), 0.01), 0.0));
	} else {
		best = vec2(drum(p - vec3(0.0, 1.7, 0.0), 0.5, 1.7, 0.02), 1.0);
		best = join(best, vec2(drum(p - vec3(0.0, 3.5, 0.0), 0.68, 0.16, 0.06), 1.0));
		best = join(best, vec2(ring(p - vec3(0.0, 3.36, 0.0), 0.69, 0.025), 2.0));
		best = join(best, vec2(max(egg(p - vec3(0.0, 3.64, 0.0), vec3(0.5, 0.34, 0.5)), 3.6 - p.y), 0.0));
		best = join(best, vec2(rod(p, vec3(0.0, 3.9, 0.0), vec3(0.0, 4.35, 0.0), 0.03, 0.008), 0.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { Skin s = lit(2.2); return s; }
	if (id > 1.5) { Skin s = tinted(0.9, 1.0, 0.0, 0.3); s.glow = vec3(2.2); return s; }
	if (id < 0.5 || n.y > 0.6) { return tinted(0.3 + 0.1 * vnoise(p * 9.0), 0.0, 0.0, 0.6); }
	vec2 u = variant == 2 ? round_wall(p, 0.5) : wall(p, n);
	vec2 g = u * (variant == 1 ? vec2(9.0, 7.0) : vec2(7.5, 6.0));
	vec2 c = floor(g);
	vec2 f = fract(g) - 0.5;
	float own = hash13(vec3(c, abs(n.x) > abs(n.z) ? 5.0 : 9.0));
	if (max(abs(f.x) - 0.33, abs(f.y) - 0.3) > 0.0) { return tinted(0.34 + 0.08 * vnoise(p * 6.0), 0.0, 0.0, 0.7); }
	if (own < 0.64) { Skin s = tinted(0.13 + 0.12 * own, 0.0, 0.0, 0.08); return s; }
	Skin s = tinted(0.9, own > 0.85 ? 1.0 : 0.0, own > 0.85 ? 0.0 : 1.0, 0.4);
	s.glow = vec3((0.1 + 0.55 * fract(own * 17.0)) * (0.7 + 0.5 * f.y));
	return s;
}
#endif

#ifdef RUIN
// 0 a stepped temple, 1 broken columns.
float column(vec3 p, float high) {
	float a = atan(p.z, p.x);
	float r = 0.21 - 0.012 * p.y + 0.012 * sin(a * 14.0);
	float d = max(length(p.xz) - r, abs(p.y - high * 0.5) - high * 0.5) * 0.85;
	return d + 0.012 * seam(p.y * 2.3, 0.06) + 0.02 * vnoise(p * 5.0);
}
vec2 map(vec3 p) {
	float rough_ = 0.035 * fbm2(p * 3.0) + 0.01 * vnoise(p * 15.0);
	if (variant == 0) {
		float d = 1e5;
		for (int i = 0; i < 5; i++) {
			float k = float(i);
			float r = 1.75 - 0.29 * k;
			d = min(d, box(p - vec3(0.0, 0.18 + 0.42 * k, 0.0), vec3(r, 0.22, r), 0.03));
			d = min(d, box(p - vec3(0.0, 0.38 + 0.42 * k, 0.0), vec3(r + 0.05, 0.035, r + 0.05), 0.01));
		}
		vec3 h = p - vec3(0.0, 2.42, 0.0);
		d = min(d, max(box(h, vec3(0.46, 0.36, 0.46), 0.03), -box(h - vec3(0.0, -0.1, 0.4), vec3(0.15, 0.24, 0.35), 0.01)));
		d = min(d, box(h - vec3(0.0, 0.38, 0.0), vec3(0.56, 0.06, 0.56), 0.02));
		d = min(d, box(h - vec3(0.0, 0.52, 0.0), vec3(0.34, 0.12, 0.2), 0.03));
		// The stair.
		float slope_ = (p.z - 2.05 + p.y * 0.78);
		float st = max(max(abs(p.x) - 0.32, (p.z - 2.12 + floor(p.y * 8.0) / 8.0 * 0.74) * 0.6), p.y - 2.08);
		d = min(d, max(st, 0.2 - p.z));
		vec3 s = vec3(abs(p.x) - 0.38, p.y, p.z);
		d = min(d, max(max(abs(s.x) - 0.07, slope_ * 0.78 - 0.13), max(p.y - 2.1, 0.2 - p.z)));
		return vec2((d + rough_) * 0.8, 0.0);
	}
	vec3 q = p;
	float d = min(column(p - vec3(-1.15, 0.2, 0.0), 2.35), column(p - vec3(0.0, 0.2, 0.0), 2.35));
	float broken = max(column(p - vec3(1.15, 0.2, 0.0), 1.55), (p.y - 1.55 + 0.5 * (p.x - 1.15) + 0.14 * vnoise(p * 5.0)) * 0.7);
	d = min(d, broken);
	d = min(d, min(box(p - vec3(-1.15, 2.62, 0.0), vec3(0.31, 0.08, 0.31), 0.02), box(p - vec3(0.0, 2.62, 0.0), vec3(0.31, 0.08, 0.31), 0.02)));
	d = min(d, max(box(p - vec3(-0.5, 2.86, 0.0), vec3(1.05, 0.17, 0.26), 0.03), (p.x - 0.42 + 0.3 * (p.y - 2.86) + 0.12 * vnoise(p * 6.0)) * 0.7));
	d = min(d, box(p - vec3(0.0, 0.06, 0.0), vec3(1.65, 0.14, 0.5), 0.03));
	d = min(d, box(turn_z(p - vec3(1.72, 0.24, 0.45), 0.35), vec3(0.3, 0.17, 0.2), 0.04));
	vec3 l = (p - vec3(0.62, 0.38, 0.6)).yxz;
	d = min(d, max(length(l.xz) - 0.19 - 0.012 * sin(atan(l.z, l.x) * 14.0), abs(l.y) - 0.42));
	return vec2((d + rough_) * 0.8, 0.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (variant == 0) {
		vec3 h = p - vec3(0.0, 2.32, 0.4);
		if (abs(h.x) < 0.16 && abs(h.y) < 0.25 && p.z < 0.44 && p.z > -0.2 && n.z > 0.3) { Skin s = lit(0.5 * smoothstep(0.3, -0.3, h.y)); s.color *= 0.3; return s; }
	}
	float moss = smoothstep(0.25, 0.75, 0.6 * n.y + 0.55 * fbm2(p * 2.2 + 3.0) + 0.25 * vnoise(p * 9.0));
	Skin s = masonry(wall(p, n), p, variant == 0 ? 4.6 : 1.2, 0.62);
	if (variant == 1) { s = tinted(0.62 + 0.25 * fbm2(p * 4.0), 0.0, 0.0, 0.95); }
	Skin m = tinted(0.42 + 0.28 * vnoise(p * 21.0), 1.0, 0.0, 1.0);
	s.color = mix(s.color, m.color, moss);
	s.tint = mix(s.tint, m.tint, moss);
	return s;
}
#endif

#ifdef CASTLE
float merlons(vec3 p, float r, float n_) { return max(max(abs(length(p.xz) - r) - 0.035, abs(p.y) - 0.07), (abs(fract(atan(p.z, p.x) * n_ / 6.2831853) - 0.5) - 0.27) * 6.2831853 * r / n_) * 0.8; }
vec2 keep(vec3 p, float r, float high, float top) {
	if (length(p.xz) > r * 2.4) { return vec2(length(p.xz) - r * 1.9, 1.0); }
	vec2 best = vec2(cone(p, r * 1.06, r, high), 1.0);
	best = join(best, vec2(cone(p - vec3(0.0, high - 0.12, 0.0), r, r * 1.26, 0.13), 1.0));
	best = join(best, vec2(drum(p - vec3(0.0, high + 0.04, 0.0), r * 1.26, 0.05, 0.005), 1.0));
	best = join(best, vec2(merlons(p - vec3(0.0, high + 0.14, 0.0), r * 1.22, 9.0), 1.0));
	vec3 c = p - vec3(0.0, high + 0.1, 0.0);
	float bow = 0.05 * r * sin(clamp(c.y / top, 0.0, 1.0) * 3.1416);
	best = join(best, vec2((cone(c, r * 1.06, 0.01, top) + bow * 1.6) * 0.85, 2.0));
	best = join(best, vec2(rod(c, vec3(0.0, top - 0.04, 0.0), vec3(0.0, top + 0.32, 0.0), 0.012, 0.008), 1.0));
	vec3 f = c - vec3(0.13, top + 0.24 + 0.02 * sin(c.x * 22.0), 0.02 * sin(c.x * 26.0));
	best = join(best, vec2(max(box(f, vec3(0.13, 0.07 * (1.0 - 0.55 * (f.x + 0.13) / 0.26), 0.008), 0.002), -1.0) * 0.7, 3.0));
	return best;
}
vec2 map(vec3 p) {
	vec2 best = keep(p - vec3(0.0, 0.0, -0.35), 0.34, 2.75, 0.95);
	best = join(best, keep(p - vec3(-0.75, 0.0, -0.1), 0.26, 2.0, 0.75));
	best = join(best, keep(p - vec3(0.72, 0.0, -0.25), 0.24, 2.3, 0.8));
	best = join(best, keep(p - vec3(-1.4, 0.0, 0.3), 0.28, 1.35, 0.7));
	best = join(best, keep(p - vec3(1.4, 0.0, 0.3), 0.28, 1.5, 0.7));
	// The wall and its gate.
	vec3 w = p - vec3(0.0, 0.0, 0.3);
	float wall_ = box(w - vec3(0.0, 0.5, 0.0), vec3(1.4, 0.56, 0.14), 0.01);
	float gate = max(min(length(w.xy - vec2(0.0, 0.42)) - 0.21, box(w - vec3(0.0, 0.18, 0.0), vec3(0.21, 0.26, 1.0), 0.0)), -0.1 - w.z);
	best = join(best, vec2(max(wall_, -gate), 1.0));
	best = join(best, vec2(max(box(w - vec3(0.0, 1.12, 0.1), vec3(1.2, 0.07, 0.04), 0.0), (abs(fract(w.x * 5.0) - 0.5) - 0.28) / 5.0), 1.0));
	best = join(best, vec2(box(p - vec3(0.0, 0.8, -0.5), vec3(0.85, 0.95, 0.35), 0.01), 1.0));
	for (int i = 0; i < 2; i++) { vec3 g = p - vec3(i == 0 ? -0.36 : 0.36, 0.0, 0.42); best = join(best, keep(g, 0.13, 1.25, 0.42)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return gold(); }
	if (id > 1.5) { return shingles(vec2(atan(n.z, n.x) * 0.9, p.y), p, 9.0, 0.6); }
	vec2 u = wall(p, n);
	if (abs(p.x) < 0.22 && p.y < 0.65 && p.z > 0.0 && p.z < 0.36) { return tinted(0.07 + 0.1 * max(seam(p.x * 16.0, 0.12), seam(p.y * 16.0, 0.12)), 0.0, 0.0, 0.9); }
	float slit = 0.0;
	for (int i = 0; i < 5; i++) {
		vec3 c = i == 0 ? vec3(0.0, 2.35, -0.35) : i == 1 ? vec3(-0.75, 1.65, -0.1) : i == 2 ? vec3(0.72, 1.95, -0.25) : i == 3 ? vec3(-1.4, 1.0, 0.3) : vec3(1.4, 1.12, 0.3);
		if (length(p.xz - c.xz) < 0.42 && p.z > c.z) { slit = max(slit, window_at(vec2(p.x - c.x, p.y - c.y), vec2(0.055, 0.13))); if (i < 3) { slit = max(slit, window_at(vec2(p.x - c.x, p.y - c.y + 0.6), vec2(0.045, 0.11))); } }
	}
	if (slit > 1.5) { return lit(0.8); }
	if (slit > 0.5) { return tinted(0.3, 0.0, 0.0, 0.9); }
	return masonry(abs(n.y) > 0.7 ? p.xz : vec2(atan(n.z, n.x) * 0.35 + u.x * 0.7, u.y), p, 11.0, 0.72);
}
#endif

#ifdef WINDMILL
vec2 map(vec3 p) {
	vec3 f = fan_y(p, 8.0);
	float r = 0.62 - 0.14 * p.y + 0.012 * p.y * p.y;
	vec2 best = vec2(max(f.x - r, abs(p.y - 1.1) - 1.15) * 0.9, 1.0);
	best = join(best, vec2(drum(p - vec3(0.0, 0.85, 0.0), 0.86, 0.03, 0.01), 2.0));
	float rail = max(abs(length(p.xz) - 0.84) - 0.012, min(abs(p.y - 1.06) - 0.014, max(abs(p.y - 0.96) - 0.1, (abs(fract(atan(p.z, p.x) * 3.0) - 0.5) - 0.04) * 0.3)));
	best = join(best, vec2(rail * 0.8, 2.0));
	vec3 c = p - vec3(0.0, 2.22, 0.0);
	best = join(best, vec2(max(egg(c, vec3(0.46, 0.44, 0.52)), -c.y), 3.0));
	best = join(best, vec2(rod(p, vec3(0.0, 2.36, 0.3), vec3(0.0, 2.38, 0.86), 0.06, 0.05), 2.0));
	vec3 s = turn_z(p - vec3(0.0, 2.38, 0.8), 0.42);
	best = join(best, vec2(ball(s, 0.1), 2.0));
	s = fan(s, 4.0);
	best = join(best, vec2(box(s - vec3(0.75, 0.0, 0.0), vec3(0.75, 0.022, 0.022), 0.005), 2.0));
	vec2 g = s.xy - vec2(0.86, 0.15);
	float frame = max(max(abs(g.x) - 0.6, abs(g.y) - 0.15), abs(s.z) - 0.012);
	float bars = min(abs(fract(g.x * 6.0 + 0.4) - 0.5) / 6.0 - 0.011, abs(abs(g.y) - 0.075 * step(abs(g.y), 0.11) - 0.145 * step(0.11, abs(g.y))) - 0.009);
	best = join(best, vec2(max(frame, bars), 2.0));
	best = join(best, vec2(max(max(abs(g.x + 0.04) - 0.52, abs(g.y - 0.02) - 0.12), abs(s.z + 0.02 - 0.03 * sin(g.x * 5.0)) - 0.006), 4.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return tinted(0.75 - 0.1 * seam(p.x * 8.0, 0.1), 0.0, 1.0, 0.9); }
	if (id > 2.5) { return shingles(vec2(atan(p.z, p.x) * 0.5, p.y), p, 9.0, 0.62); }
	if (id > 1.5) { return tinted(0.2 + 0.07 * vnoise(p * 12.0), 0.0, 0.0, 0.9); }
	vec2 u = vec2(p.x, p.y);
	float w = p.z > 0.0 ? max(window_at(u - vec2(0.0, 1.62), vec2(0.09, 0.14)), window_at(u - vec2(0.0, 1.24), vec2(0.07, 0.1))) : 0.0;
	if (p.z > 0.0 && max(abs(p.x) - 0.15, abs(p.y - 0.28) - 0.32) < 0.0) { return tinted(0.2 - 0.1 * seam(p.x * 14.0, 0.12), 1.0, 0.0, 0.8); }
	if (w > 1.5) { return lit(0.5); }
	if (w > 0.5) { return tinted(0.25, 0.0, 0.0, 0.9); }
	return masonry(vec2(atan(p.z, p.x) * 0.55, p.y), p, 12.0, 0.72);
}
#endif

#ifdef BLOCKS
// Wooden building blocks. The first number of the pose says how many stand on each other.
float letter(vec2 u, float kind) {
	if (kind < 0.33) { return abs(length(u) - 0.24) - 0.07; }
	if (kind < 0.66) { return max(abs(u.x), abs(u.y)) < 1.0 ? min(max(abs(u.x) - 0.08, abs(u.y) - 0.3), max(abs(u.y) - 0.08, abs(u.x) - 0.3)) : 1.0; }
	vec2 q = vec2(abs(u.x), u.y + 0.08);
	return max(q.x * 0.87 + q.y * 0.5 - 0.17, -q.y - 0.18);
}
vec3 local(vec3 p, int i) {
	float k = float(i) + pose.y;
	return turn_z(turn_y(p - vec3(0.24 * sin(k * 2.4), 0.5 + 1.0 * float(i), 0.0), 0.5 * sin(k * 3.7)), 0.05 * sin(k * 5.0) * step(0.5, float(i)));
}
vec2 map(vec3 p) {
	vec2 best = vec2(1e5, 0.0);
	for (int i = 0; i < 3; i++) {
		if (float(i) >= pose.x) { break; }
		vec3 q = local(p, i);
		float d = box(q, vec3(0.5), 0.05);
		vec3 a = abs(q);
		float top = max(a.x, max(a.y, a.z));
		vec2 u = a.z >= top ? q.xy : (a.x >= top ? q.zy : q.xz);
		float frame = max(abs(u.x), abs(u.y));
		d += 0.03 * smoothstep(0.4, 0.38, frame) - 0.03 * smoothstep(0.02, 0.0, letter(u, fract(float(i) * 0.37 + pose.y * 0.21)));
		best = join(best, vec2(d * 0.8, float(i)));
	}
	if (pose.x < 2.5) { best = join(best, vec2(ball(p - vec3(0.98, 0.36, 0.3), 0.36), 9.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 8.5) {
		vec3 q = turn_z(p - vec3(0.98, 0.36, 0.3), 0.5);
		float part = fract(atan(q.z, q.x) * 3.0 / 6.2831853);
		Skin s = tinted(0.62, step(part, 0.5), 0.0, 0.12);
		if (abs(q.y) > 0.31) { s = tinted(0.8, 0.0, 1.0, 0.12); }
		return s;
	}
	vec3 q = local(p, int(id + 0.5));
	vec3 a = abs(q);
	float top = max(a.x, max(a.y, a.z));
	vec2 u = a.z >= top ? q.xy : (a.x >= top ? q.zy : q.xz);
	float is_painted = max(smoothstep(0.375, 0.4, max(abs(u.x), abs(u.y))), smoothstep(0.02, 0.0, letter(u, fract(id * 0.37 + pose.y * 0.21))));
	float which = mod(id + pose.y, 3.0);
	float grain = 0.86 + 0.14 * vnoise(vec3(u.x * 4.0, u.y * 30.0, id));
	if (is_painted > 0.5) { return tinted(0.6 * grain, which > 0.5 && which < 1.5 ? 1.0 : 0.0, which > 1.5 ? 1.0 : 0.0, 0.3); }
	Skin s = tinted(1.1 * grain, which > 0.5 && which < 1.5 ? 0.35 : 0.1, 0.45, 0.6);
	return s;
}
#endif

#ifdef BOOKS
float wide_of(float i) { return 0.15 + 0.08 * hash11(i * 3.0 + pose.y); }
float high_of(float i) { return 2.0 + 0.75 * hash11(i * 7.0 + 2.0 + pose.y); }
vec2 book(vec3 p, float wide, float high, float i) {
	// The spine is round and has bands.
	float bow = 0.09 * (1.0 - (p.x / wide) * (p.x / wide));
	float d = box(p - vec3(0.0, high * 0.5, 0.0), vec3(wide - 0.008, high * 0.5, 0.62 ), 0.03);
	d = max(d, (p.z - 0.55 - bow) * 0.8);
	vec2 best = vec2(d, 10.0 + i);
	float y = abs(p.y - high * 0.5) / high;
	float band = min(abs(y - 0.4), min(abs(y - 0.34), abs(y - 0.16))) * high - 0.022;
	best = join(best, vec2(max(max(d - 0.018, band), 0.45 - p.z) * 0.8, 1.0));
	return best;
}
vec2 map(vec3 p) {
	vec2 best = vec2(1e5, 0.0);
	float x = -1.55;
	for (int i = 0; i < 7; i++) {
		float k = float(i);
		float w = wide_of(k);
		x += w;
		if (abs(p.x - x) < 0.8) { best = join(best, book(p - vec3(x, 0.0, -0.12 * hash11(k * 5.0)), w, high_of(k), k)); }
		x += w + 0.012;
	}
	vec3 l = turn_z(p - vec3(x + 0.62, 0.0, 0.0), 0.2);
	return join(best, book(l, 0.17, 2.15, 7.0));
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id < 5.0) { return gold(); }
	float i = id - 10.0;
	float own = hash11(floor(i + 0.5) * 11.0 + pose.y * 3.0);
	float high = floor(i + 0.5) > 6.5 ? 2.15 : high_of(floor(i + 0.5));
	float worn = 0.4 + 0.16 * fbm2(p * 6.0) + 0.1 * vnoise(p * 30.0);
	if (n.y > 0.7) { return tinted(0.8 - 0.25 * seam(p.x * 40.0, 0.2), 0.0, 0.5, 0.9); }
	// A golden ornament and a title.
	float y = p.y / high;
	float x = -1.55;
	for (int k = 0; k < 7; k++) { if (float(k) > i - 0.5) { break; } x += 2.0 * wide_of(float(k)) + 0.012; }
	float w = wide_of(floor(i + 0.5));
	float across = i < 6.5 ? (p.x - x - w) / w : 9.0;
	float mark = abs(abs(across) + abs(y - 0.72) * 9.0 - 0.5) < 0.1 || (abs(y - 0.5) < 0.13 && abs(across) < 0.4 * step(0.35, fract(y * 34.0)) * (0.5 + 0.5 * hash11(floor(y * 34.0) + i))) ? 1.0 : 0.0;
	if (mark > 0.5 && n.z > 0.3) { return gold(); }
	return tinted(worn * (0.7 + 0.6 * own), step(0.5, fract(own * 7.0)), 0.0, 0.55);
}
#endif

#ifdef SHIP
float hull(vec3 p) {
	float x = p.x / 1.9;
	float sheer = 0.72 + 0.34 * x * x + 0.16 * smoothstep(-0.55, -0.7, x) + 0.06 * smoothstep(0.55, 0.7, x);
	float side = 0.5 * sqrt(max(1.0 - pow(abs(x), 3.5), 0.0)) * sqrt(clamp((p.y + 0.35) / 1.0, 0.0, 1.2));
	float d = max(max(abs(p.z) - side, p.y - sheer), -p.y - 0.3);
	d = max(d, abs(p.x) - 1.75 - 0.3 * p.y * sign(p.x));
	return d * 0.55;
}
float sail(vec3 p, vec3 at, float w, float h) {
	vec3 q = p - at;
	float t = clamp(0.5 - q.y / h, 0.0, 1.0);
	float bow = 0.34 * h * sin(t * 2.6 + 0.15) * (1.0 - 0.6 * (q.z / w) * (q.z / w));
	return max(max(abs(q.x - bow) - 0.012, abs(q.y) - h * 0.5 + 0.06 * h * (1.0 - (q.z / w) * (q.z / w)) * step(q.y, 0.0)), abs(q.z) - w * (0.84 + 0.2 * t)) * 0.65;
}
vec2 map(vec3 p) {
	vec2 best = vec2(hull(p), 1.0);
	best = join(best, vec2(max(abs(hull(p)) - 0.03, min(abs(p.y - 0.66 - 0.09 * p.x * p.x) - 0.03, abs(p.y - 0.34 - 0.07 * p.x * p.x) - 0.022)), 2.0));
	for (int i = 0; i < 3; i++) {
		float k = float(i) - 1.0;
		float high = i == 1 ? 3.7 : 3.05;
		vec3 m = vec3(k * 0.95 - 0.02, 0.0, 0.0);
		best = join(best, vec2(rod(p, m + vec3(0.0, 0.4, 0.0), m + vec3(-0.05, high, 0.0), 0.055, 0.02), 2.0));
		float s = i == 1 ? 1.0 : 0.82;
		best = join(best, vec2(sail(p, m + vec3(0.04, 1.62 * s + 0.12, 0.0), 0.78 * s, 0.95 * s), 3.0));
		best = join(best, vec2(sail(p, m + vec3(0.02, 2.62 * s + 0.1, 0.0), 0.6 * s, 0.85 * s), 3.0));
		best = join(best, vec2(sail(p, m + vec3(0.0, 3.34 * s + 0.06, 0.0), 0.4 * s, 0.42 * s), 3.0));
		vec3 a = vec3(p.x, p.y, abs(p.z));
		best = join(best, vec2(rod(a, m + vec3(0.02, 2.12 * s + 0.12, 0.0), m + vec3(0.02, 2.12 * s + 0.12, 0.72 * s), 0.028, 0.016), 2.0));
		best = join(best, vec2(rod(a, m + vec3(0.0, 3.06 * s + 0.1, 0.0), m + vec3(0.0, 3.06 * s + 0.1, 0.55 * s), 0.024, 0.014), 2.0));
		best = join(best, vec2(rod(a, m + vec3(-0.22, 0.78, 0.46), m + vec3(-0.04, high * 0.8, 0.02), 0.011, 0.009), 2.0));
		best = join(best, vec2(rod(a, m + vec3(0.1, 0.78, 0.46), m + vec3(-0.04, high * 0.8, 0.02), 0.011, 0.009), 2.0));
		vec3 f = p - m - vec3(0.17, high - 0.06 + 0.03 * sin(p.x * 13.0), 0.0);
		best = join(best, vec2(box(f, vec3(0.2, 0.08, 0.01), 0.002) * 0.7, 4.0));
	}
	best = join(best, vec2(rod(p, vec3(1.8, 0.95, 0.0), vec3(2.65, 1.4, 0.0), 0.05, 0.02), 2.0));
	best = join(best, vec2(rod(p, vec3(2.62, 1.38, 0.0), vec3(0.9, 2.9, 0.0), 0.01, 0.009), 2.0));
	best = join(best, vec2(rod(p, vec3(-1.75, 1.1, 0.0), vec3(-0.95, 2.9, 0.0), 0.01, 0.009), 2.0));
	// A jib between the bowsprit and the first mast.
	vec3 j = p - vec3(1.75, 1.85, 0.05);
	best = join(best, vec2(max(max(abs(j.z - 0.12 * sin(j.x * 3.0 + 1.0)) - 0.01, (j.x * 0.66 + j.y * 0.75) - 0.12), max(-j.y - 0.42 - 0.1 * j.x, -j.x - 0.5)) * 0.7, 3.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return gold(); }
	if (id > 2.5) {
		float sew = max(seam(p.z * 5.0, 0.03), seam(p.y * 2.7, 0.03));
		Skin s = tinted((0.86 + 0.12 * fbm2(p * 3.0)) * (1.0 - 0.22 * sew), 1.0, 0.0, 0.9); s.soft = 0.6; return s;
	}
	if (id > 1.5) { return tinted(0.2 + 0.06 * vnoise(p * 9.0), 0.0, 0.0, 0.8); }
	float y = p.y - 0.08 * p.x * p.x;
	vec2 port = vec2(mod(p.x, 0.42) - 0.21, y - 0.48);
	if (abs(p.x) < 1.5 && max(abs(port.x), abs(port.y)) < 0.055) { return lit(0.9); }
	return tinted((0.42 + 0.14 * hash11(floor(y * 11.0)) + 0.1 * vnoise(vec3(p.x * 3.0, y * 40.0, 1.0))) * (1.0 - 0.55 * seam(y * 11.0, 0.1)), 0.0, 0.0, 0.75);
}
#endif

#ifdef FALL
float rock(vec3 p) {
	vec3 q = p + 0.16 * vec3(vnoise(p * 0.9), 0.0, vnoise(p * 0.9 + 7.0));
	return 0.24 * ridged(q * vec3(0.95, 0.4, 0.95)) + 0.09 * abs(vnoise(q * vec3(3.2, 1.5, 3.2))) + 0.03 * vnoise(q * 9.0) + 0.03 * seam(q.y * 1.35 + 0.6 * vnoise(q * 0.6), 0.18);
}
vec2 map(vec3 p) {
	float edge = 1.5 - 0.1 * p.y;
	float d = smax(length(vec2(max(abs(p.x) - edge + 0.7, 0.0), max(abs(p.z) - 0.5, 0.0))) - 0.7, p.y - 3.5 - 0.12 * vnoise(p * 1.5), 0.2);
	// The water has cut a channel.
	float cut = smoothstep(0.62, 0.3, abs(p.x + 0.12 * sin(p.y * 1.4)));
	d += 0.3 * cut * step(0.0, p.z) + 0.06 * cut;
	if (d < 0.7) { d -= rock(p) * (1.0 - 0.6 * cut) - 0.1; }
	vec2 best = vec2(d * 0.7, 1.0);
	float w = p.x + 0.12 * sin(p.y * 1.4);
	float wide = 0.33 + 0.035 * (3.5 - p.y);
	float front = 0.98 + 0.1 * smoothstep(3.4, 0.4, p.y) + 0.035 * vnoise(vec3(w * 9.0, p.y * 0.6, 1.0)) + 0.02 * vnoise(vec3(w * 24.0, p.y * 1.4, 4.0));
	float water = max(max(abs(p.z - front + 0.09) - 0.09, abs(w) - wide), p.y - 3.4);
	water = min(water, max(max(abs(p.y - 3.36) - 0.05, abs(w) - wide), abs(p.z - 0.2) - 0.8));
	best = join(best, vec2(water * 0.7, 2.0));
	for (int i = 0; i < 5; i++) { float k = float(i) - 2.0; best = blend(best, vec2(ball(p - vec3(k * 0.24, 0.02, 1.15), 0.2 + 0.07 * hash11(k + 9.0)) - 0.05 * vnoise(p * 6.0), 2.0), 0.15); }
	// Bushes along the edge.
	for (int i = 0; i < 7; i++) {
		float k = float(i);
		float x = -1.3 + 0.43 * k;
		if (abs(x) < 0.4) { continue; }
		vec3 at = vec3(x, 3.42 + 0.1 * hash11(k), 0.45 + 0.3 * hash11(k * 3.0));
		best = join(best, vec2((egg(p - at, vec3(0.32, 0.22 + 0.12 * hash11(k * 5.0), 0.32)) - 0.09 * vnoise(p * 8.0) - 0.04 * vnoise(p * 20.0)) * 0.6, 3.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { Skin s = tinted(0.45 + 0.3 * vnoise(p * 17.0) + 0.15 * n.y, 1.0, 0.0, 0.9); s.soft = 0.3; return s; }
	if (id > 1.5) {
		float w = p.x + 0.12 * sin(p.y * 1.4);
		float streak = 0.5 + 0.5 * vnoise(vec3(w * 17.0, p.y * 0.8, 1.0));
		float foam = smoothstep(0.5, 0.0, p.y) + smoothstep(3.0, 3.4, p.y) * 0.4;
		Skin s = tinted(0.26 + 0.6 * streak * streak + 0.4 * foam, 0.0, 1.0, 0.35); s.soft = 0.4; s.glow = vec3(0.3 * foam * streak); return s;
	}
	float moss = smoothstep(0.3, 0.75, 0.75 * n.y + 0.5 * fbm2(p * 1.7) + 0.16 * vnoise(p * 9.0) + 0.1 * (p.y - 3.0));
	float layers = 0.5 + 0.5 * vnoise(vec3(p.x * 0.7, p.y * 5.0, p.z * 0.7));
	return tinted(mix(0.34 + 0.22 * layers + 0.2 * fbm2(p * 5.0), 0.4 + 0.25 * vnoise(p * 23.0), moss), moss, 0.0, 0.9);
}
#endif

#ifdef HIVE
float skep(float y) { float t = clamp(y / 2.9, 0.0, 1.0); return 1.12 * pow(max(1.0 - pow(t, 2.6), 0.0), 0.55) * (0.86 + 0.14 * smoothstep(0.0, 0.25, t)); }
vec2 map(vec3 p) {
	float r = length(p.xz);
	float row = p.y * 5.6;
	float rope = 0.055 * sqrt(max(1.0 - pow(fract(row) * 2.0 - 1.0, 2.0), 0.0));
	float a = atan(p.z, p.x);
	float d = max((r - skep(p.y) - rope - 0.008 * sin(a * 70.0 + row * 6.0)) * 0.6, max(-p.y - 0.1, p.y - 2.95));
	vec3 e = p - vec3(0.0, 0.62, 1.0);
	d = max(d, -(length(e.xy) - 0.3));
	vec2 best = vec2(d, 1.0);
	best = join(best, vec2(length(vec2(length(e.xy) - 0.34, e.z - 0.12)) - 0.07, 2.0));
	best = join(best, vec2(egg(p - vec3(0.0, 0.62, 0.35), vec3(0.45, 0.45, 0.4)), 4.0));
	// Honey runs down from under a ring.
	for (int i = 0; i < 6; i++) {
		float k = float(i);
		float b = 0.75 + 0.27 * k;
		float long_ = 0.3 + 0.55 * hash11(k * 3.0 + 1.0);
		float top = 1.85;
		float low = top - long_;
		vec3 from = vec3(cos(b) * (skep(top) + 0.05), top, sin(b) * (skep(top) + 0.05));
		vec3 to = vec3(cos(b) * (skep(low) + 0.07), low, sin(b) * (skep(low) + 0.07));
		best = blend(best, vec2(min(rod(p, from, to, 0.055, 0.045), ball(p - to, 0.08)), 3.0), 0.03);
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return lit(0.75); }
	if (id > 2.5) { Skin s = tinted(0.75, 0.0, 1.0, 0.05); s.glow = vec3(0.25); return s; }
	if (id > 1.5) { return tinted(0.3 + 0.1 * vnoise(p * 15.0), 1.0, 0.0, 0.8); }
	float row = p.y * 5.6;
	float a = atan(p.z, p.x);
	float straw = 0.5 + 0.5 * sin(a * 70.0 + row * 6.0);
	return tinted((0.45 + 0.3 * straw + 0.12 * fbm2(p * 4.0)) * (0.5 + 0.5 * smoothstep(0.0, 0.3, 0.5 - abs(fract(row) - 0.5))), 0.5 + 0.5 * step(0.5, fract(floor(row) * 0.5)), 0.0, 0.9);
}
#endif

#ifdef TENT
vec2 map(vec3 p) {
	float a = atan(p.z, p.x);
	float r = length(p.xz);
	float fold = 0.02 * abs(sin(a * 8.0));
	vec2 best = vec2(max(r - 1.42 + 0.03 * p.y - 0.035 * sin(a * 24.0), abs(p.y - 0.55) - 0.6) * 0.85, 1.0);
	// A roof that hangs between its poles.
	float t = clamp((p.y - 1.1) / 1.75, 0.0, 1.0);
	float shape = mix(1.62, 0.06, pow(t, 0.62)) - fold * (1.0 - t) * 2.0;
	best = join(best, vec2(max((r - shape) * 0.55, max(1.1 - p.y, p.y - 2.86)), 2.0));
	float drop = 0.17 + 0.09 * abs(cos(a * 8.0));
	best = join(best, vec2(max(abs(r - 1.63) - 0.018, max(p.y - 1.13, 1.13 - drop - p.y)) * 0.8, 2.0));
	best = join(best, vec2(ring(p - vec3(0.0, 1.13, 0.0), 1.635, 0.028), 3.0));
	best = join(best, vec2(rod(p, vec3(0.0, 2.7, 0.0), vec3(0.0, 3.35, 0.0), 0.03, 0.02), 3.0));
	best = join(best, vec2(ball(p - vec3(0.0, 2.86, 0.0), 0.09), 3.0));
	vec3 f = p - vec3(0.24, 3.2 + 0.03 * sin(p.x * 12.0), 0.03 * sin(p.x * 14.0));
	best = join(best, vec2(box(f, vec3(0.24, 0.12 * (1.0 - 0.6 * (f.x + 0.24) / 0.48), 0.01), 0.002) * 0.7, 3.0));
	vec3 b = fan_y(p - vec3(0.0, 1.16, 0.0), 16.0);
	best = join(best, vec2(ball(b - vec3(1.66, 0.0, 0.0), 0.042), 4.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 3.5) { return lit(2.0); }
	if (id > 2.5) { return gold(); }
	float a = atan(p.z, p.x) - 1.5708;
	float stripe = step(0.5, fract(a * 8.0 / 6.2831853 + 0.25));
	if (id < 1.5 && p.z > 0.0) {
		float door = abs(p.x) - 0.36 * (1.0 - 0.75 * smoothstep(0.1, 1.05, p.y));
		if (door < 0.0) { Skin s = tinted(0.06, 0.0, 0.0, 1.0); s.glow = vec3(0.16) * smoothstep(0.0, -0.3, door) * smoothstep(0.9, 0.0, p.y); s.tint.y = 0.7; return s; }
	}
	Skin s = tinted((stripe > 0.5 ? 0.85 : 0.55) * (0.92 + 0.1 * vnoise(p * 4.0)) * (id < 1.5 ? 0.8 : 1.0), stripe, 0.0, 0.8);
	s.soft = 0.35;
	return s;
}
#endif

#ifdef GEAR
// 0 with spokes, 1 a solid one with holes.
vec2 map(vec3 p) {
	float teeth = variant == 0 ? 20.0 : 12.0;
	float r = length(p.xy);
	vec3 f = fan(p, teeth);
	float width_ = variant == 0 ? 0.075 : 0.115;
	float tooth = max(abs(f.y) - width_ * (1.0 - 0.9 * (f.x - 0.86)), f.x - 1.0);
	float rim = smax(min(r - 0.88, tooth), 0.0 - (r - (variant == 0 ? 0.68 : 0.2)), 0.02);
	float d = max(rim, abs(p.z) - 0.11) - 0.012;
	if (variant == 0) {
		vec3 s = fan(p, 6.0);
		d = min(d, max(box(s - vec3(0.4, 0.0, 0.0), vec3(0.34, 0.075 - 0.03 * s.x, 0.07), 0.02), -1.0));
		d = min(d, max(abs(r - 0.72) - 0.05, abs(p.z) - 0.14) - 0.01);
	} else {
		d = min(d, max(r - 0.8, abs(p.z) - 0.06));
		vec3 s = fan(p, 5.0);
		d = max(d, -(length(s.xy - vec2(0.48, 0.0)) - 0.15));
		d = min(d, max(abs(length(s.xy - vec2(0.48, 0.0)) - 0.17) - 0.02, abs(p.z) - 0.09));
	}
	d = min(d, max(abs(r - 0.17) - 0.07, abs(p.z) - 0.17) - 0.012);
	vec2 best = vec2(d * 0.9, 1.0);
	vec3 b = fan(turn_z(p, 0.26), variant == 0 ? 12.0 : 8.0);
	best = join(best, vec2(egg(b - vec3(variant == 0 ? 0.79 : 0.75, 0.0, 0.12), vec3(0.028, 0.028, 0.03)), 2.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	float worn = smoothstep(-0.2, 0.7, fbm(p * 4.0) + 0.3 * vnoise(p * 19.0));
	float scratch = 0.5 + 0.5 * vnoise(vec3(length(p.xy) * 60.0, atan(p.y, p.x) * 2.0, 1.0));
	if (id > 1.5) { return tinted(0.7, 0.0, 0.0, 0.3); }
	float high = 0.4 + 0.6 * smoothstep(0.04, 0.15, p.z) - 0.25 * smoothstep(0.03, 0.0, abs(length(p.xy) - 0.79));
	return tinted((0.36 + 0.2 * worn + 0.12 * scratch) * high, 0.25 * worn, 0.0, 0.45);
}
#endif

#ifdef CITY
// Brick houses of an old factory town: 0 a clock tower, 1 a hall with a dome, 2 a house with chimneys.
vec2 map(vec3 p) {
	vec2 best;
	if (variant == 0) {
		best = vec2(box(p - vec3(0.0, 1.4, 0.0), vec3(0.56, 1.5, 0.56), 0.01), 1.0);
		best = join(best, vec2(box(vec3(abs(p.x) - 0.54, p.y - 1.4, abs(p.z) - 0.54), vec3(0.08, 1.5, 0.08), 0.01), 2.0));
		best = join(best, vec2(min(box(p - vec3(0.0, 2.92, 0.0), vec3(0.7, 0.06, 0.7), 0.01), box(p - vec3(0.0, 1.72, 0.0), vec3(0.64, 0.04, 0.64), 0.01)), 2.0));
		vec3 q = p - vec3(0.0, 2.98, 0.0);
		float r = max(abs(q.x), abs(q.z));
		best = join(best, vec2(max((r - 0.66 * pow(clamp(1.0 - q.y / 1.15, 0.0, 1.0), 1.5)) * 0.6, max(-q.y, q.y - 1.12)), 3.0));
		best = join(best, vec2(rod(q, vec3(0.0, 0.9, 0.0), vec3(0.0, 1.5, 0.0), 0.04, 0.008), 2.0));
		best = join(best, vec2(ball(q - vec3(0.0, 1.16, 0.0), 0.06), 4.0));
		vec3 c = p - vec3(0.0, 2.32, 0.6);
		best = join(best, vec2(length(vec2(length(c.xy) - 0.4, c.z)) - 0.045, 4.0));
		best = join(best, vec2(max(length(c.xy) - 0.4, abs(c.z) - 0.02), 5.0));
		best = join(best, vec2(min(rod(c, vec3(0.0, 0.0, 0.05), vec3(0.0, 0.31, 0.05), 0.022, 0.012), rod(c, vec3(0.0, 0.0, 0.05), vec3(0.19, -0.08, 0.05), 0.026, 0.014)), 2.0));
	} else if (variant == 1) {
		best = vec2(box(p - vec3(0.0, 1.0, 0.0), vec3(1.0, 1.1, 0.6), 0.01), 1.0);
		best = join(best, vec2(box(p - vec3(0.0, 2.1, 0.0), vec3(1.08, 0.06, 0.68), 0.01), 2.0));
		best = join(best, vec2(drum(p - vec3(0.0, 2.35, 0.0), 0.56, 0.25, 0.01), 1.0));
		best = join(best, vec2(ring(p - vec3(0.0, 2.6, 0.0), 0.58, 0.04), 2.0));
		vec3 q = p - vec3(0.0, 2.6, 0.0);
		best = join(best, vec2(max(egg(q, vec3(0.57, 0.62, 0.57)) - 0.02 * abs(cos(atan(q.z, q.x) * 6.0)), -q.y) * 0.9, 3.0));
		best = join(best, vec2(drum(q - vec3(0.0, 0.7, 0.0), 0.12, 0.13, 0.01), 5.0));
		best = join(best, vec2(cone(q - vec3(0.0, 0.82, 0.0), 0.16, 0.01, 0.42), 3.0));
		vec3 g = vec3(mod(p.x + 0.25, 0.5) - 0.25, p.y - 1.0, p.z - 0.6);
		best = join(best, vec2(max(box(g, vec3(0.05, 1.06, 0.06), 0.01), abs(p.x) - 1.06), 2.0));
	} else {
		best = vec2(box(p - vec3(0.0, 1.1, 0.0), vec3(0.78, 1.2, 0.6), 0.01), 1.0);
		best = join(best, vec2(box(p - vec3(0.0, 2.3, 0.0), vec3(0.85, 0.05, 0.67), 0.01), 2.0));
		float r = max(max(abs(p.z) * 0.62 + (p.y - 2.35) * 0.78 - 0.42, abs(p.x) - 0.82), 2.33 - p.y);
		best = join(best, vec2(r, 3.0));
		for (int i = 0; i < 2; i++) {
			vec3 c = p - vec3(i == 0 ? -0.45 : 0.4, 2.3, i == 0 ? 0.1 : -0.15);
			float high = i == 0 ? 1.35 : 1.0;
			best = join(best, vec2(cone(c, 0.17, 0.12, high), 1.0));
			best = join(best, vec2(min(ring(c - vec3(0.0, high, 0.0), 0.13, 0.035), ring(c - vec3(0.0, high - 0.16, 0.0), 0.135, 0.02)), 2.0));
		}
		best = join(best, vec2(bend(p, vec3(0.62, -0.2, 0.66), vec3(0.62, 1.0, 0.66), vec3(0.62, 2.25, 0.66), 0.045, 0.045).x, 2.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 4.5) {
		vec2 c = p.xy - vec2(0.0, 2.32);
		float hours = abs(fract(atan(c.y, c.x) * 12.0 / 6.2831853 + 0.5) - 0.5) < 0.1 && length(c) > 0.28 && length(c) < 0.36 ? 1.0 : 0.0;
		if (hours > 0.5 && variant == 0) { return tinted(0.12, 0.0, 0.0, 0.8); }
		return lit(0.9);
	}
	if (id > 3.5) { return tinted(0.6, 0.0, 0.55, 0.3); }
	if (id > 2.5) { return tinted((0.3 + 0.1 * vnoise(p * 6.0)) * (1.0 - 0.3 * seam(p.y * 9.0, 0.1)), 0.3, 0.0, 0.35); }
	if (id > 1.5) { return tinted(0.5 + 0.1 * vnoise(p * 9.0), 0.0, 0.0, 0.7); }
	vec2 u = wall(p, n);
	vec2 w = vec2(mod(u.x + 0.25, 0.5) - 0.25, mod(u.y, 0.62) - 0.3);
	float own = hash13(vec3(floor((u.x + 0.25) / 0.5), floor(u.y / 0.62), abs(n.x) > 0.5 ? 3.0 : 8.0));
	float limit = variant == 0 ? 1.65 : (variant == 1 ? 2.0 : 2.2);
	float g = abs(n.y) < 0.5 && u.y < limit && u.y > 0.05 && abs(u.x) < 0.75 ? window_at(w, vec2(0.1, 0.18)) : 0.0;
	if (g > 1.5) { return own < 0.62 ? lit(0.35 + 0.7 * own) : tinted(0.1, 0.0, 0.0, 0.1); }
	if (g > 0.5) { return tinted(0.4, 0.0, 0.0, 0.8); }
	return masonry(u, p, 13.0, 0.5);
}
#endif

#ifdef SWEETS
// 0 a giant lollipop, 1 a cane, 2 a hill of ice cream.
vec2 map(vec3 p) {
	if (variant == 0) {
		vec2 best = vec2(rod(p, vec3(0.0, -0.1, 0.0), vec3(0.0, 1.9, 0.0), 0.055, 0.05), 3.0);
		vec3 q = p - vec3(0.0, 2.2, 0.0);
		float a = atan(q.y, q.x);
		float r = length(q.xy);
		float swirl = fract(a / 6.2831853 * 2.0 + r * 1.35);
		float d = length(vec2(max(r - 0.56, 0.0), q.z)) - 0.17 + 0.02 * smoothstep(0.1, 0.0, min(swirl, 1.0 - swirl));
		return join(best, vec2(d * 0.8, 1.0));
	}
	if (variant == 1) {
		float d;
		vec3 q = p - vec3(0.42, 2.25, 0.0);
		if (p.y > 2.25) { d = length(vec2(length(q.xy) - 0.42, q.z)) - 0.15; }
		else { d = min(rod(p, vec3(0.0, -0.2, 0.0), vec3(0.0, 2.25, 0.0), 0.15, 0.15), rod(p, vec3(0.84, 1.95, 0.0), vec3(0.84, 2.25, 0.0), 0.15, 0.15)); }
		return vec2(d, 2.0);
	}
	float base = egg(p - vec3(0.0, -0.75, 0.0), vec3(2.0, 2.2, 1.3)) - 0.05 * fbm2(p * 2.0);
	float a = atan(p.x, 0.6);
	float drip = 0.72 + 0.16 * sin(p.x * 5.2 + 0.7) + 0.12 * sin(p.x * 9.1 + 2.0);
	float cream = smax(base - 0.09, (drip - p.y) * 0.6, 0.12);
	vec2 best = vec2(base * 0.9, 4.0);
	best = join(best, vec2(cream * 0.8, 5.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 4.5) {
		// Sugar sprinkles.
		vec2 g = p.xy * 5.0;
		vec2 c = floor(g);
		vec2 f = fract(g) - 0.5 - 0.3 * (vec2(hash13(vec3(c, 1.0)), hash13(vec3(c, 2.0))) - 0.5);
		float t = hash13(vec3(c, 3.0)) * 3.14;
		f = rot(t) * f;
		if (length(vec2(max(abs(f.x) - 0.16, 0.0), f.y)) < 0.055 && hash13(vec3(c, 4.0)) < 0.75) { return tinted(0.6, 1.0, 0.0, 0.3); }
		Skin s = tinted(0.95, 0.0, 1.0, 0.22); s.soft = 0.5; return s;
	}
	if (id > 3.5) { Skin s = tinted(0.62 + 0.1 * fbm2(p * 5.0), 0.0, 0.0, 0.6); s.soft = 0.4; return s; }
	if (id > 2.5) { return tinted(0.85, 0.0, 1.0, 0.6); }
	if (id > 1.5) {
		float t = p.y > 2.25 ? 2.25 + 0.42 * atan(p.y - 2.25, 0.42 - p.x) : p.y;
		float s = step(0.5, fract(t * 1.6 - 0.35 * p.x + 0.12 * p.z));
		Skin k = tinted(s > 0.5 ? 0.6 : 0.95, s, 1.0 - s, 0.1); k.soft = 0.4; return k;
	}
	vec3 q = p - vec3(0.0, 2.2, 0.0);
	float swirl = fract(atan(q.y, q.x) / 6.2831853 * 2.0 + length(q.xy) * 1.35);
	float white = step(0.5, swirl);
	Skin s = tinted(mix(0.6, 0.95, white), 0.0, white, 0.07);
	s.soft = 0.45;
	return s;
}
#endif

#ifdef FLOATS
// 0 and 1 balloons that carry a basket, 2 and 3 lanterns of paper, 4 and 5 kites.
vec2 map(vec3 p) {
	if (variant < 2) {
		vec3 q = p - vec3(0.0, 0.42, 0.0);
		float a = atan(q.z, q.x);
		float r = length(q.xz);
		float low = smoothstep(0.1, -1.0, q.y);
		float skin_ = length(vec3(q.x, q.y * (1.0 - 0.18 * low), q.z)) - 0.92 + 0.0;
		float neck = r - mix(0.9, 0.17, smoothstep(-0.1, -1.12, q.y));
		float d = max(max(skin_, neck * 0.8), -q.y - 1.1) - 0.022 * abs(cos(a * 8.0));
		vec2 best = vec2(d * 0.8, 1.0);
		vec3 b = p - vec3(0.0, -1.12, 0.0);
		best = join(best, vec2(max(box(b, vec3(0.17 + 0.03 * b.y, 0.13, 0.17), 0.03), -box(b - vec3(0.0, 0.08, 0.0), vec3(0.14, 0.12, 0.14), 0.01)), 2.0));
		vec3 s = vec3(abs(b.x), b.y, abs(b.z));
		best = join(best, vec2(rod(s, vec3(0.15, 0.12, 0.15), vec3(0.12, 0.5, 0.12), 0.01, 0.01), 2.0));
		best = join(best, vec2(ring(p - vec3(0.0, -0.68, 0.0), 0.18, 0.025), 3.0));
		return best;
	}
	if (variant < 4) {
		float r = length(p.xz);
		if (variant == 2) {
			// A sky lantern: thin paper over a light.
			float w = 0.62 - 0.17 * smoothstep(0.0, -0.95, p.y) + 0.012 * cos(atan(p.z, p.x) * 6.0);
			float d = smax(r - w, abs(p.y) - 0.86, 0.3) + 0.008 * vnoise(p * 7.0);
			return join(vec2(d, 4.0), vec2(ring(p - vec3(0.0, -0.86, 0.0), 0.43, 0.025), 3.0));
		}
		float rib = 0.03 * abs(cos(p.y * 15.0));
		vec2 best = vec2((egg(p, vec3(0.72, 0.62, 0.72)) - rib) * 0.8, 4.0);
		best = join(best, vec2(min(drum(p - vec3(0.0, 0.62, 0.0), 0.27, 0.06, 0.02), drum(p + vec3(0.0, 0.62, 0.0), 0.27, 0.06, 0.02)), 3.0));
		best = join(best, vec2(rod(p, vec3(0.0, 0.6, 0.0), vec3(0.0, 0.98, 0.0), 0.012, 0.012), 3.0));
		best = join(best, vec2(rod(p, vec3(0.0, -0.7, 0.0), vec3(0.0, -0.98, 0.0), 0.05, 0.075), 3.0));
		return best;
	}
	vec3 q = turn_z(p - vec3(0.1, 0.42, 0.0), variant == 4 ? -0.35 : 0.3);
	q.z += 0.12 * q.x * q.x + 0.05 * q.y * q.y;
	float up = q.y > 0.0 ? abs(q.x) * 0.72 + q.y * 0.9 - 0.36 : abs(q.x) * 0.87 - q.y * 0.45 - 0.42;
	vec2 best = vec2(max(up, abs(q.z) - 0.01) * 0.8, 1.0);
	best = join(best, vec2(max(min(abs(q.x), abs(q.y)) - 0.016, max(up, abs(q.z - 0.016) - 0.016)), 3.0));
	vec3 t = q - vec3(0.0, -0.9, 0.0);
	t.x += 0.1 * sin(t.y * 6.0) * smoothstep(0.0, -0.3, t.y);
	best = join(best, vec2(rod(t, vec3(0.0), vec3(0.0, -0.75, 0.0), 0.012, 0.01) * 0.7, 3.0));
	for (int i = 0; i < 3; i++) {
		vec3 b = t - vec3(0.0, -0.2 - 0.24 * float(i), 0.0);
		best = join(best, vec2(max(max(abs(b.y) - 0.09 * abs(b.x) / 0.13 - 0.012, abs(b.x) - 0.13), abs(b.z) - 0.015) * 0.7, 5.0));
	}
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	bool other = variant == 1 || variant == 3 || variant == 5;
	if (id > 4.5) { return tinted(0.6, other ? 0.0 : 1.0, 0.0, 0.8); }
	if (id > 3.5) {
		// Bright at the bottom, where the flame is.
		float warm = smoothstep(0.75, -0.75, p.y);
		Skin s = tinted(0.55, other ? 1.0 : 0.0, 0.55 * warm * warm, 0.9);
		s.glow = vec3(0.14 + 1.15 * warm * warm) * (0.75 + 0.35 * dot(n, vec3(0.0, 0.0, 1.0)));
		return s;
	}
	if (id > 2.5) { return tinted(0.18, 0.0, 0.0, 0.8); }
	if (id > 1.5) { return tinted((0.32 + 0.12 * sin(p.x * 70.0) * sin(p.y * 70.0)), 0.4, 0.0, 0.9); }
	if (variant < 2) {
		float a = atan(p.z, p.x);
		float gore = step(0.5, fract(a * 4.0 / 6.2831853 + 0.375));
		float belt = step(abs(p.y - 0.38), 0.12);
		float white = mix(gore, 1.0 - gore, belt);
		Skin s = tinted(mix(0.58, 0.92, white), other ? 1.0 - white : 0.0, white, 0.5); s.soft = 0.4; return s;
	}
	vec3 q = turn_z(p - vec3(0.1, 0.42, 0.0), variant == 4 ? -0.35 : 0.3);
	float half_ = step(0.0, q.x * (q.y > 0.0 ? 1.0 : -1.0));
	Skin s = tinted(mix(0.55, 0.8, half_), half_ > 0.5 ? (other ? 0.0 : 1.0) : (other ? 1.0 : 0.0), 0.0, 0.7);
	s.soft = 0.5;
	return s;
}
#endif
