// Small things that stand on the ground, in natural colours. Every model stands on y = 0 and is about 1.8 high at most.

float seam_(float x) { return smoothstep(0.06, 0.02, abs(fract(x + 0.5) - 0.5)); }
float hexagon(vec2 p, float r) { p = abs(p); return max(p.x * 0.866 + p.y * 0.5, p.y) - r; }
vec3 stone_color(vec3 p, vec3 n) {
	vec3 c = mix(rgb(0x4a4844), rgb(0x8a867e), 0.5 + 0.6 * fbm(p * 4.0));
	return mix(c, mix(rgb(0x44552a), rgb(0x7a8f48), 0.5 + 0.5 * vnoise(p * 19.0)), 0.8 * smoothstep(0.35, 0.8, 0.5 * n.y + 0.6 * vnoise(p * 2.2 + 4.0) + 0.2 * vnoise(p * 9.0)));
}
Skin iron(vec3 p, int hex) { Skin s = metal(rgb(hex) * (0.8 + 0.35 * vnoise(p * 9.0)), 0.42); s.metal = 0.7; return s; }
Skin shiny(int hex, float power) { Skin s = mat(rgb(hex), 0.4); s.glow = rgb(hex) * power; return s; }
float rocky(vec3 p) { return 0.014 * fbm2(p * 4.0) + 0.004 * vnoise(p * 24.0); }
float flame(vec3 p, float size) { p /= size; if (p.y > 1.12) { return length(p - vec3(0.0, 1.1, 0.0)) * size; } p.x += 0.12 * sin(p.y * 4.0) * smoothstep(0.0, 1.0, p.y); return (length(vec2(length(p.xz), min(p.y, 0.0))) - 0.3 * (1.0 - smoothstep(0.0, 1.15, p.y)) - 0.02 * p.y) * 0.5 * size; }
Skin burning(vec3 p, float size) { Skin s = mat(vec3(0.0), 1.0); s.glow = mix(vec3(3.4, 2.1, 0.7), vec3(2.6, 0.5, 0.05), smoothstep(0.2, 0.95, p.y / size)); return s; }

#ifdef STONEWORK
// 0 a stone lantern, 1 a gravestone, 2 an idol, 3 urns, 4 the ribs of something big.
vec2 map(vec3 p) {
	if (variant == 0) {
		float d = min(box(p - vec3(0.0, 0.07, 0.0), vec3(0.38, 0.1, 0.38), 0.03), box(p - vec3(0.0, 0.22, 0.0), vec3(0.27, 0.07, 0.27), 0.03));
		d = min(d, cone(p - vec3(0.0, 0.2, 0.0), 0.15, 0.12, 0.5));
		d = min(d, box(p - vec3(0.0, 0.75, 0.0), vec3(0.34, 0.06, 0.34), 0.03));
		vec3 a = vec3(abs(p.x), p.y, abs(p.z));
		d = min(d, max(box(p - vec3(0.0, 0.98, 0.0), vec3(0.26, 0.2, 0.26), 0.02), -min(box(p - vec3(0.0, 0.98, 0.0), vec3(0.15, 0.13, 0.5), 0.02), box(p - vec3(0.0, 0.98, 0.0), vec3(0.5, 0.13, 0.15), 0.02))));
		float q = max(a.x, a.z);
		float c = min(a.x, a.z);
		d = min(d, max(abs(p.y - 1.2 - 0.26 * pow(clamp(1.0 - q / 0.56, 0.0, 1.0), 1.4) - 0.6 * c * c * c) - 0.05, q - 0.55) * 0.6);
		d = min(d, egg(p - vec3(0.0, 1.56, 0.0), vec3(0.09, 0.13, 0.09)));
		return join(vec2(d + 0.7 * rocky(p), 1.0), vec2(egg(p - vec3(0.0, 0.95, 0.0), vec3(0.1, 0.13, 0.1)), 2.0));
	}
	if (variant == 1) {
		vec3 q = turn_z(p, 0.07);
		float d = max(q.y > 0.78 ? length(q.xy - vec2(0.0, 0.78)) - 0.42 : max(abs(q.x) - 0.42, -q.y - 0.1), abs(q.z) - 0.11) - 0.02;
		d = max(d, -(max(abs((q.y > 0.78 ? length(q.xy - vec2(0.0, 0.78)) : abs(q.x)) - 0.35) - 0.012, 0.1 - q.z)));
		// A chipped corner, a crack and lines that nobody can read any more.
		d = smax(d, dot(q.xy - vec2(0.36, 1.0), normalize(vec2(1.0, 0.8))) + 0.05 * vnoise(p * 9.0), 0.03);
		d = max(d, -max(abs(q.x + 0.1 - 0.1 * vnoise(vec3(q.y * 4.0, 1.0, 1.0)) - 0.2 * (q.y - 0.7)) - 0.008, 0.08 - q.z));
		for (int i = 0; i < 4; i++) { float y = 0.85 - 0.13 * float(i); d = max(d, -max(max(abs(q.y - y) - 0.017, abs(q.x) - 0.24 + 0.05 * float(i)), max(0.115 - q.z, 0.05 - fract(q.x * 9.0 + float(i) * 0.4) * 0.2))); }
		d = min(d, egg(p - vec3(0.0, -0.05, 0.1), vec3(0.75, 0.16, 0.4)) + 0.05 * vnoise(p * 8.0));
		return vec2((d + rocky(p)) * 0.8, 1.0);
	}
	if (variant == 2) {
		float d = box(p - vec3(0.0, 0.08, 0.0), vec3(0.5, 0.12, 0.4), 0.03);
		d = min(d, smax(box(p - vec3(0.0, 0.75, 0.0), vec3(0.36 + 0.06 * p.y, 0.7, 0.32), 0.1), -1.0, 0.1));
		vec3 a = vec3(abs(p.x), p.yz);
		d = smin(d, box(p - vec3(0.0, 1.08, 0.33), vec3(0.36, 0.06, 0.08), 0.04), 0.05);
		d = smin(d, box(p - vec3(0.0, 0.8, 0.36), vec3(0.075, 0.24, 0.1), 0.05), 0.06);
		d = smax(d, -egg(a - vec3(0.2, 0.93, 0.36), vec3(0.11, 0.08, 0.1)), 0.03);
		d = max(d, -box(p - vec3(0.0, 0.42, 0.36), vec3(0.2, 0.045, 0.1), 0.02));
		d = min(d, box(a - vec3(0.47, 0.75, 0.05), vec3(0.05, 0.3, 0.1), 0.03));
		d = min(d, box(p - vec3(0.0, 1.5, 0.0), vec3(0.44, 0.09, 0.37), 0.03));
		return vec2((d + 1.3 * rocky(p)) * 0.8, 1.0);
	}
	if (variant == 3) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 2; i++) {
			vec3 q = (p - (i == 0 ? vec3(-0.28, 0.0, 0.0) : vec3(0.42, 0.0, 0.2))) / (i == 0 ? 1.0 : 0.62);
			float r = length(q.xz);
			float shape = 0.17 + 0.27 * sin(clamp(q.y / 0.92, 0.0, 1.0) * 2.75 + 0.1) + 0.1 * smoothstep(0.98, 1.12, q.y);
			float d = max(abs(r - shape) - 0.03, max(-q.y, q.y - 1.12)) * 0.7;
			d = min(d, max(r - shape, max(-q.y, q.y - 0.8)) * 0.7);
			vec3 h = vec3(abs(q.x), q.yz);
			d = min(d, length(vec2(length(h.xy - vec2(0.3, 0.86)) - 0.12, h.z)) - 0.03);
			best = join(best, vec2(d * (i == 0 ? 1.0 : 0.62), 3.0 + float(i)));
		}
		return best;
	}
	float d = rod(p, vec3(-0.95, 0.0, 0.0), vec3(0.95, 0.06, 0.0), 0.07, 0.05) - 0.025 * abs(sin(p.x * 14.0));
	for (int i = 0; i < 6; i++) {
		float x = -0.78 + 0.3 * float(i);
		float high = 1.05 - 0.55 * abs(x + 0.15);
		d = smin(d, bend(p, vec3(x, 0.0, 0.05), vec3(x - 0.3, high * 0.85, 0.42), vec3(x + 0.16, high * 1.05, 0.5), 0.062, 0.014).x, 0.05);
	}
	return vec2(d + 0.01 * vnoise(p * 9.0), 5.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 4.5) { return flesh(mix(rgb(0x9a8a6a), rgb(0xe8dcc0), smoothstep(-0.4, 0.5, fbm(p * 5.0) + 0.5 * n.y)), 0.6, 0.2); }
	if (id > 2.5) {
		vec3 q = id < 3.5 ? p - vec3(-0.28, 0.0, 0.0) : (p - vec3(0.42, 0.0, 0.2)) / 0.62;
		vec3 c = mix(rgb(0x9a4a2a), rgb(0xc87848), 0.5 + 0.5 * vnoise(vec3(p.x, p.y * 12.0, p.z)));
		float a = atan(q.z, q.x);
		float zig = abs(fract(a * 2.6) - 0.5) * 0.24;
		float band = min(abs(q.y - 0.74), abs(q.y - 0.3)) < 0.03 ? 1.0 : (abs(q.y - 0.46 - zig) < 0.03 ? 1.0 : 0.0);
		c = mix(c, id < 3.5 ? rgb(0x2a4a5a) : rgb(0xe8d8b0), band * 0.85);
		return mat(c * (0.8 + 0.25 * vnoise(p * 7.0)), 0.6);
	}
	if (id > 1.5) { return shiny(0xffc060, 2.2); }
	Skin s = mat(stone_color(p, n), 0.95);
	if (variant == 0) { s.glow = vec3(0.9, 0.42, 0.1) * smoothstep(0.28, 0.12, length(p - vec3(0.0, 0.95, 0.0))); }
	if (variant == 2) { vec3 a = vec3(abs(p.x), p.yz); s.color *= 1.0 - 0.8 * smoothstep(0.12, 0.05, length((a - vec3(0.2, 0.93, 0.3)).xy)); }
	return s;
}
#endif

#ifdef WOODWORK
// 0 a fence, 1 barrels, 2 a bale of hay, 3 toy blocks, 4 books, 5 a banner.
vec3 block_at(int i) { return i == 0 ? vec3(-0.35, 0.3, 0.0) : i == 1 ? vec3(0.33, 0.3, 0.1) : vec3(-0.02, 0.9, 0.02); }
float turn_at(int i) { return i == 0 ? 0.25 : i == 1 ? -0.3 : 0.55; }
vec2 map(vec3 p) {
	if (variant == 0) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 4; i++) {
			float k = float(i) - 1.5;
			vec3 q = turn_z(p - vec3(k * 0.5, 0.0, 0.0), 0.06 * sin(k * 9.0));
			float d = max(box(q - vec3(0.0, 0.32, 0.06), vec3(0.085, 0.42, 0.03), 0.01), (abs(q.x) + q.y) * 0.7 - 0.52);
			best = join(best, vec2(d, 1.0 + 0.1 * float(i)));
		}
		for (int i = 0; i < 2; i++) { best = join(best, vec2(box(turn_z(p - vec3(0.0, 0.22 + 0.27 * float(i), 0.0), i == 0 ? 0.03 : -0.02), vec3(0.95, 0.05, 0.025), 0.01), 1.6)); }
		return best;
	}
	if (variant == 1) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 2; i++) {
			vec3 q = (p - (i == 0 ? vec3(-0.28, 0.0, 0.0) : vec3(0.45, 0.0, 0.2))) / (i == 0 ? 1.0 : 0.72);
			float r = length(q.xz);
			float a = atan(q.z, q.x);
			float shape = 0.29 + 0.1 * sin(clamp(q.y / 0.95, 0.0, 1.0) * 3.1416);
			float d = max(r - shape + 0.012 * seam_(a * 2.3), abs(q.y - 0.47) - 0.48);
			d = max(d, -max(r - shape + 0.04, 0.91 - q.y));
			float hoop = max(abs(r - shape) - 0.018, min(abs(abs(q.y - 0.47) - 0.18), abs(abs(q.y - 0.47) - 0.42)) - 0.03);
			float s = i == 0 ? 1.0 : 0.72;
			best = join(best, vec2(d * 0.8 * s, 2.0));
			best = join(best, vec2(hoop * 0.8 * s, 3.0));
		}
		return best;
	}
	if (variant == 2) {
		vec3 q = p - vec3(0.0, 0.48, 0.0);
		float r = length(q.xy);
		float a = atan(q.y, q.x);
		float d = max(r - 0.48, abs(q.z) - 0.36) - 0.02;
		d -= 0.012 * strands(q, normalize(vec3(-q.y, q.x, 0.01)), 34.0, 9.0) + 0.012 * sin(r * 48.0 - a);
		return vec2(d * 0.7, 4.0);
	}
	if (variant == 3) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 3; i++) {
			vec3 q = turn_y(p - block_at(i), turn_at(i));
			vec3 a = abs(q);
			float top = max(a.x, max(a.y, a.z));
			vec2 u = a.z >= top ? q.xy : (a.x >= top ? q.zy : q.xz);
			best = join(best, vec2((box(q, vec3(0.3), 0.035) + 0.018 * smoothstep(0.235, 0.225, max(abs(u.x), abs(u.y)))) * 0.85, 5.0 + float(i)));
		}
		return best;
	}
	if (variant == 4) {
		vec2 best = vec2(1e5, 0.0);
		float y = 0.0;
		for (int i = 0; i < 5; i++) {
			float k = float(i);
			float high = 0.075 + 0.035 * hash11(k + 2.0);
			vec3 q = turn_y(p - vec3(0.06 * sin(k * 5.0), y + high, 0.0), 0.35 * sin(k * 3.1) + 0.2);
			vec3 size = vec3(0.5 - 0.05 * k * hash11(k), high, 0.34);
			float cover = max(box(q, size, 0.02), -box(q - vec3(0.06, 0.0, 0.03), size - vec3(0.02, 0.022, -0.02), 0.0));
			best = join(best, vec2(cover, 10.0 + k));
			best = join(best, vec2(box(q - vec3(0.02, 0.0, 0.0), size - vec3(0.05, 0.02, 0.03), 0.0), 9.0));
			y += 2.0 * high;
		}
		return best;
	}
	vec2 best = vec2(rod(p, vec3(0.0, -0.1, 0.0), vec3(0.0, 1.72, 0.0), 0.04, 0.035), 1.0);
	best = join(best, vec2(ball(p - vec3(0.0, 1.76, 0.0), 0.07), 3.5));
	best = join(best, vec2(rod(p, vec3(-0.06, 1.6, 0.0), vec3(0.62, 1.6, 0.0), 0.025, 0.025), 1.0));
	vec3 q = p - vec3(0.31, 1.1, 0.0);
	q.z += 0.05 * sin(q.x * 9.0 + q.y * 2.0) * smoothstep(0.5, -0.3, q.y);
	float low = -0.45 - 0.16 * abs(abs(q.x) - 0.0) * 1.6 + 0.12;
	best = join(best, vec2(max(max(abs(q.x) - 0.26, abs(q.z) - 0.012), max(q.y - 0.5, low - q.y)) * 0.7, 20.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 19.5) {
		vec2 q = p.xy - vec2(0.31, 1.1);
		vec3 c = rgb(0x9a1c28) * (0.9 + 0.15 * vnoise(p * vec3(60.0, 60.0, 1.0)));
		float gold_ = max(smoothstep(0.02, 0.012, abs(abs(q.x) - 0.215)), smoothstep(0.02, 0.012, abs(q.y - 0.42)));
		// A crown.
		vec2 k = vec2(abs(q.x), q.y - 0.02);
		float crown = max(k.x - 0.13, max(-k.y, k.y - 0.07 - 0.11 * abs(cos(k.x * 24.0))));
		gold_ = max(gold_, max(smoothstep(0.008, 0.0, crown), smoothstep(0.008, 0.0, max(k.x - 0.13, abs(k.y + 0.05) - 0.018))));
		return flesh(mix(c, rgb(0xd8a848), gold_), 0.75, 0.35);
	}
	if (id > 9.5) {
		float i = floor(id - 9.5);
		vec3 c = i < 0.5 ? rgb(0x6a2424) : i < 1.5 ? rgb(0x22465a) : i < 2.5 ? rgb(0x4a5a2a) : i < 3.5 ? rgb(0x7a5424) : rgb(0x43305a);
		float gilt = step(0.8, abs(sin(p.x * 9.0 + i))) * step(0.3, n.z);
		return mat(mix(c * (0.8 + 0.3 * fbm2(p * 9.0)), rgb(0xc89a48), gilt * 0.7), 0.5);
	}
	if (id > 8.5) { return mat(rgb(0xe8dcc0) * (0.82 + 0.18 * sin(p.y * 260.0)), 0.9); }
	if (id > 4.5) {
		int i = int(id - 4.5);
		vec3 q = turn_y(p - block_at(i), turn_at(i));
		vec3 a = abs(q);
		float top = max(a.x, max(a.y, a.z));
		vec2 u = a.z >= top ? q.xy : (a.x >= top ? q.zy : q.xz);
		vec3 paint = i == 0 ? rgb(0xc03028) : i == 1 ? rgb(0x2a68b0) : rgb(0xe0a020);
		float mark = i == 0 ? abs(length(u) - 0.11) - 0.035 : i == 1 ? min(max(abs(u.x) - 0.04, abs(u.y) - 0.15), max(abs(u.y) - 0.04, abs(u.x) - 0.15)) : max(abs(u.x) * 0.87 + u.y * 0.5 - 0.09, -u.y - 0.1);
		float painted = max(smoothstep(0.22, 0.24, max(abs(u.x), abs(u.y))), smoothstep(0.01, 0.0, mark));
		return mat(mix(wood_color(vec3(q.x, q.y * 0.6, q.z), rgb(0xdcb888), rgb(0xb88a58)), paint, painted), mix(0.7, 0.3, painted));
	}
	if (id > 3.8) { return mat(mix(rgb(0x5a3e14), rgb(0xc89a48), 0.5 + 0.5 * strands(p - vec3(0.0, 0.48, 0.0), normalize(vec3(-(p.y - 0.48), p.x, 0.01)), 40.0, 8.0)), 0.95); }
	if (id > 3.2) { return metal(rgb(0xe0b050), 0.3); }
	if (id > 2.5) { return iron(p, 0x5a544e); }
	if (id > 1.8) { float a = atan(p.z, p.x + 0.28); return mat(mix(rgb(0x4a2c16), rgb(0x9a6a3c), 0.5 + 0.5 * vnoise(vec3(floor(a * 2.3) * 3.0 + p.x * 8.0, p.y * 2.0, p.z * 8.0))) * (1.0 - 0.4 * smoothstep(0.88, 0.95, p.y)), 0.75); }
	return mat(wood_color(vec3(p.y * 0.3, p.x * 0.7 + id, p.z), rgb(0xb09878), rgb(0x6a543c)), 0.9);
}
#endif

#ifdef SWEETWORK
// 0 a lollipop, 1 a cane, 2 a jar of honey, 3 a honeycomb, 4 candles, 5 an inkpot with a quill.
vec2 map(vec3 p) {
	if (variant == 0) {
		vec3 q = p - vec3(0.0, 1.35, 0.0);
		float d = length(vec2(max(length(q.xy) - 0.3, 0.0), q.z)) - 0.1;
		return join(vec2(d, 1.0), vec2(rod(p, vec3(0.0, -0.1, 0.0), vec3(0.0, 1.2, 0.0), 0.035, 0.035), 2.0));
	}
	if (variant == 1) {
		vec3 q = p - vec3(0.24, 1.2, 0.0);
		if (p.y > 1.2) { return vec2(length(vec2(length(q.xy) - 0.24, q.z)) - 0.095, 3.0); }
		return vec2(min(rod(p, vec3(0.0, -0.1, 0.0), vec3(0.0, 1.2, 0.0), 0.095, 0.095), rod(p, vec3(0.48, 1.02, 0.0), vec3(0.48, 1.2, 0.0), 0.095, 0.095)), 3.0);
	}
	if (variant == 2) {
		float d = smax(egg(p - vec3(0.0, 0.42, 0.0), vec3(0.47, 0.5, 0.47)), p.y - 0.78, 0.1);
		d = smin(d, drum(p - vec3(0.0, 0.8, 0.0), 0.33, 0.07, 0.02), 0.04);
		vec2 best = vec2(max(d, -p.y), 4.0);
		best = join(best, vec2(drum(p - vec3(0.0, 0.93, 0.0), 0.36, 0.07, 0.025), 5.0));
		return join(best, vec2(bend(p, vec3(0.2, 0.95, 0.1), vec3(0.34, 1.3, 0.1), vec3(0.42, 1.5, 0.1), 0.03, 0.03).x, 2.0));
	}
	if (variant == 3) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 8; i++) {
			vec2 c = i < 3 ? vec2(float(i) - 1.0, 0.0) : i < 5 ? vec2(float(i) - 3.5, 1.0) : i < 7 ? vec2(float(i) - 6.0 + 0.0, 2.0) : vec2(-0.5, 3.0);
			vec3 q = p - vec3(c.x * 0.36, 0.18 + c.y * 0.312, 0.0);
			float h = hexagon(q.yx, 0.17);
			best = join(best, vec2(max(abs(h + 0.012) - 0.02, abs(q.z) - 0.16), 6.0));
			float full = i % 3 == 1 ? 0.0 : 1.0;
			best = join(best, vec2(max(h + 0.02, abs(q.z) - (full > 0.45 ? 0.15 - 0.03 * length(q.xy) / 0.17 : 0.03)), full > 0.45 ? 4.0 : 7.0));
		}
		return best;
	}
	if (variant == 4) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 3; i++) {
			vec3 q = p - vec3(float(i) * 0.36 - 0.36, 0.0, i == 1 ? 0.12 : -0.05);
			float high = i == 0 ? 0.62 : i == 1 ? 0.95 : 0.42;
			float a = atan(q.z, q.x);
			float r = length(q.xz);
			float melt = 0.025 * smoothstep(high - 0.45, high, q.y) * max(sin(a * 5.0 + float(i)), 0.0);
			float d = max(r - 0.12 - melt - 0.1 * smoothstep(0.1, 0.0, q.y), max(-q.y, q.y - high - 0.02 * sin(a * 2.0) + 0.15 * max(0.07 - r, 0.0)));
			best = join(best, vec2(d * 0.8, 8.0 + 0.1 * float(i)));
			best = join(best, vec2(rod(q, vec3(0.0, high - 0.03, 0.0), vec3(0.01, high + 0.07, 0.0), 0.012, 0.01), 7.0));
			best = join(best, vec2(flame(q - vec3(0.0, high + 0.09, 0.0), 0.24), 9.0 + 0.1 * float(i)));
		}
		return best;
	}
	float d = smax(cone(p, 0.42, 0.3, 0.42), -1.0, 0.1);
	d = smin(d, drum(p - vec3(0.0, 0.46, 0.0), 0.17, 0.08, 0.02), 0.05);
	d = min(d, ring(p - vec3(0.0, 0.54, 0.0), 0.17, 0.035));
	vec2 best = vec2(d, 10.0);
	vec2 b = bend(p, vec3(0.0, 0.5, 0.05), vec3(0.22, 1.05, 0.05), vec3(0.62, 1.68, 0.05), 0.014, 0.006);
	best = join(best, vec2(b.x, 2.0));
	vec3 c = mix(mix(vec3(0.0, 0.5, 0.05), vec3(0.22, 1.05, 0.05), b.y), mix(vec3(0.22, 1.05, 0.05), vec3(0.62, 1.68, 0.05), b.y), b.y);
	float wide = 0.15 * smoothstep(0.25, 0.45, b.y) * smoothstep(1.02, 0.75, b.y);
	vec2 off = p.xy - c.xy;
	float cut = 0.03 * smoothstep(0.1, 0.0, abs(fract(b.y * 6.0) - 0.5));
	return join(best, vec2(max(length(off) - wide + cut, abs(p.z - 0.05 + 1.2 * dot(off, off)) - 0.008) * 0.6, 11.0));
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 10.5) { float b = dot(p.xy, vec2(0.5, 0.86)); return flesh(mix(rgb(0xb8c0cc), rgb(0xffffff), 0.5 + 0.5 * vnoise(vec3((p.x * 0.86 - p.y * 0.5) * 9.0 + b * 40.0, b * 2.0, 1.0))), 0.8, 0.5); }
	if (id > 9.8) { Skin s = mat(p.y > 0.43 ? rgb(0xc89a48) : rgb(0x0c1830), 0.05); s.metal = p.y > 0.43 ? 0.9 : 0.0; return s; }
	if (id > 8.8) { int i = int((id - 9.0) * 10.0 + 0.5); return burning(vec3(0.0, p.y - (i == 0 ? 0.62 : i == 1 ? 0.95 : 0.42) - 0.09, 0.0), 0.24); }
	if (id > 7.8) { int i = int((id - 8.0) * 10.0 + 0.5); float high = i == 0 ? 0.62 : i == 1 ? 0.95 : 0.42; Skin s = flesh(rgb(0xecdcba), 0.35, 0.7); s.glow = vec3(0.75, 0.34, 0.1) * smoothstep(high - 0.3, high, p.y); return s; }
	if (id > 6.5) { return mat(rgb(0x3a1c08), 0.9); }
	if (id > 5.5) { return flesh(mix(rgb(0xa86410), rgb(0xe8a83c), 0.5 + 0.5 * vnoise(p * 9.0)), 0.45, 0.5); }
	if (id > 4.5) { float check = step(0.0, sin(p.x * 24.0) * sin(p.z * 24.0 + p.y * 24.0)); return mat(mix(rgb(0xf0e6d4), rgb(0xb83a30), check), 0.9); }
	if (id > 3.5) {
		if (variant == 2 && abs(p.x) < 0.24 && abs(p.y - 0.4) < 0.17 && p.z > 0.0) {
			vec2 h = p.xy - vec2(0.0, 0.4);
			return mat(abs(hexagon(h, 0.09)) < 0.014 || max(abs(h.x) - 0.215, abs(h.y) - 0.145) > 0.0 ? rgb(0xa86a14) : rgb(0xf2e6c8), 0.8);
		}
		Skin s = mat(rgb(0xb85a04), 0.04);
		s.glow = vec3(0.6, 0.2, 0.01) * (0.2 + 0.5 * smoothstep(0.8, 0.0, p.y));
		return s;
	}
	if (id > 2.5) {
		float t = p.y > 1.2 ? 1.2 + 0.24 * atan(p.y - 1.2, 0.24 - p.x) : p.y;
		return flesh(fract(t * 2.9 - 0.8 * p.x + 0.4 * p.z) < 0.5 ? rgb(0xc81830) : rgb(0xf8f0ee), 0.08, 0.35);
	}
	if (id > 1.5) { return mat(rgb(0xe8dcc8), 0.7); }
	vec3 q = p - vec3(0.0, 1.35, 0.0);
	float part = fract(atan(q.y, q.x) / 6.2831853 * 6.0 + length(q.xy) * 2.6);
	return flesh(part < 0.33 ? rgb(0xe03068) : part < 0.66 ? rgb(0xf8f0ee) : rgb(0x38a0c8), 0.06, 0.4);
}
#endif

#ifdef METALWORK
// 0 gears, 1 pipes, 2 a lamp, 3 a model of the planets, 4 an anchor, 5 a sign with an arrow, 6 a hydrant, 7 a coil, 8 a torch.
float cog(vec3 p, float r, float teeth) {
	float l = length(p.xy);
	vec3 f = fan(p, teeth);
	float d = min(l - r * 0.86, max(abs(f.y) - r * 1.5 / teeth, f.x - r));
	d = max(d, -(l - r * 0.62));
	vec3 s = fan(p, 5.0);
	d = min(d, max(abs(s.y) - r * 0.08, s.x - r * 0.7));
	d = min(d, abs(l - r * 0.17) - r * 0.07);
	return max(d, abs(p.z) - 0.055) - 0.01;
}
vec2 map(vec3 p) {
	if (variant == 0) {
		float d = min(cog(turn_z(turn_y(p - vec3(-0.25, 0.42, 0.0), 0.2), 0.1), 0.55, 14.0), cog(turn_z(turn_y(p - vec3(0.5, 0.28, 0.14), -0.25), 0.3), 0.34, 10.0));
		return vec2(max(d, -p.y - 0.05), 1.0);
	}
	if (variant == 1) {
		vec2 best = vec2(1e5, 0.0);
		for (int i = 0; i < 2; i++) {
			vec3 q = p - (i == 0 ? vec3(-0.25, 0.0, 0.0) : vec3(0.28, 0.0, 0.1));
			float high = i == 0 ? 1.1 : 0.66;
			best = join(best, vec2(max(abs(length(q.xz) - 0.15) - 0.02, abs(q.y - high * 0.5) - high * 0.5 - 0.02), 2.0));
			float f = min(abs(q.y - high), min(abs(q.y - high * 0.45), abs(q.y - 0.04)));
			best = join(best, vec2(max(max(length(q.xz) - 0.225, 0.13 - length(q.xz)), f - 0.035) - 0.008, 2.0));
			vec3 b = fan_y(vec3(q.x, f, q.z), 8.0);
			best = join(best, vec2(ball(b - vec3(0.195, 0.045, 0.0), 0.022), 3.0));
		}
		vec3 w = p - vec3(-0.25, 0.75, 0.24);
		best = join(best, vec2(length(vec2(length(w.xy) - 0.13, w.z)) - 0.022, 4.0));
		best = join(best, vec2(min(rod(w, vec3(-0.13, 0.0, 0.0), vec3(0.13, 0.0, 0.0), 0.014, 0.014), min(rod(w, vec3(0.0, -0.13, 0.0), vec3(0.0, 0.13, 0.0), 0.014, 0.014), rod(w, vec3(0.0, 0.0, -0.12), vec3(0.0), 0.02, 0.02))), 4.0));
		return best;
	}
	if (variant == 2) {
		float d = min(cone(p, 0.16, 0.05, 0.22), rod(p, vec3(0.0, 0.1, 0.0), vec3(0.0, 1.2, 0.0), 0.042, 0.035));
		d = min(d, min(ring(p - vec3(0.0, 0.28, 0.0), 0.045, 0.03), ring(p - vec3(0.0, 1.12, 0.0), 0.045, 0.03)));
		d = min(d, drum(p - vec3(0.0, 1.23, 0.0), 0.12, 0.03, 0.01));
		d = min(d, cone(p - vec3(0.0, 1.6, 0.0), 0.16, 0.02, 0.14));
		return join(vec2(d, 5.0), vec2(egg(p - vec3(0.0, 1.43, 0.0), vec3(0.17, 0.2, 0.17)), 6.0));
	}
	if (variant == 3) {
		float d = min(cone(p, 0.22, 0.05, 0.2), rod(p, vec3(0.0, 0.1, 0.0), vec3(0.0, 0.85, 0.0), 0.03, 0.025));
		vec3 q = turn_x(turn_z(p - vec3(0.0, 1.12, 0.0), 0.35), 0.32);
		vec2 best = vec2(min(d, min(ring(q, 0.48, 0.016), ring(q, 0.34, 0.012))), 4.0);
		best = join(best, vec2(ball(q, 0.18), 7.0));
		best = join(best, vec2(ball(q - vec3(0.4, 0.0, 0.26), 0.07), 8.0));
		return join(best, vec2(ball(q - vec3(-0.32, 0.0, 0.12), 0.05), 9.0));
	}
	if (variant == 4) {
		vec3 q = turn_z(p - vec3(0.0, 0.1, 0.0), -0.16);
		float d = rod(q, vec3(0.0, 0.0, 0.0), vec3(0.0, 1.18, 0.0), 0.065, 0.05);
		vec3 a = vec3(abs(q.x), q.yz);
		float arc = q.y < 0.36 ? length(vec2(length(q.xy - vec2(0.0, 0.5)) - 0.52, q.z)) - 0.065 : length(a - vec3(0.5, 0.36, 0.0)) - 0.065;
		d = smin(d, arc, 0.05);
		vec3 f = turn_z(a - vec3(0.52, 0.42, 0.0), 0.35);
		d = min(d, max(max(abs(f.x) * 0.8 + f.y * 0.6 - 0.1, -f.y - 0.12), abs(f.z) - 0.035) - 0.01);
		d = min(d, rod(a, vec3(0.0, 0.98, 0.0), vec3(0.3, 0.98, 0.0), 0.045, 0.035));
		d = min(d, length(vec2(length(q.xy - vec2(0.0, 1.32)) - 0.12, q.z)) - 0.03);
		vec2 best = vec2(max(d, -p.y - 0.05), 10.0);
		// A rope that somebody left.
		vec2 r = bend(p, vec3(0.2, 1.42, 0.05), vec3(0.55, 0.5, 0.3), vec3(0.95, 0.03, 0.1), 0.035, 0.035);
		return join(best, vec2(r.x - 0.008 * sin(r.y * 130.0 + atan(p.z, p.x) * 2.0), 11.0));
	}
	if (variant == 5) {
		float d = min(rod(p, vec3(0.0, -0.1, 0.0), vec3(0.0, 0.9, -0.05), 0.04, 0.035), box(p - vec3(0.0, 1.25, 0.0), vec3(0.52, 0.38, 0.06), 0.03));
		vec2 best = vec2(d, 5.0);
		vec3 q = p - vec3(0.0, 1.25, 0.085);
		best = join(best, vec2(abs(box(vec3(q.xy, 0.0), vec3(0.44, 0.3, 1.0), 0.06)) < 0.2 ? length(vec2(box(vec3(q.xy, 0.0), vec3(0.44, 0.3, 1.0), 0.06), q.z)) - 0.016 : 1e5, 12.0));
		float arrow = min(rod(q, vec3(-0.24, 0.0, 0.0), vec3(0.22, 0.0, 0.0), 0.022, 0.022), min(rod(q, vec3(0.24, 0.0, 0.0), vec3(0.06, 0.16, 0.0), 0.022, 0.022), rod(q, vec3(0.24, 0.0, 0.0), vec3(0.06, -0.16, 0.0), 0.022, 0.022)));
		return join(best, vec2(arrow, 13.0));
	}
	if (variant == 6) {
		float d = min(drum(p - vec3(0.0, 0.05, 0.0), 0.26, 0.05, 0.015), drum(p - vec3(0.0, 0.36, 0.0), 0.17, 0.32, 0.015));
		d = min(d, min(drum(p - vec3(0.0, 0.68, 0.0), 0.22, 0.03, 0.01), max(egg(p - vec3(0.0, 0.7, 0.0), vec3(0.18, 0.17, 0.18)), 0.7 - p.y)));
		d = min(d, drum(p - vec3(0.0, 0.9, 0.0), 0.05, 0.05, 0.01));
		vec3 s = vec3(abs(p.x) - 0.2, p.y - 0.48, p.z);
		d = min(d, min(drum(s.yxz, 0.08, 0.07, 0.01), drum(s.yxz - vec3(0.0, 0.07, 0.0), 0.1, 0.02, 0.01)));
		vec3 f = (p - vec3(0.0, 0.46, 0.2)).xzy;
		d = min(d, min(drum(f, 0.1, 0.06, 0.01), drum(f - vec3(0.0, 0.05, 0.0), 0.125, 0.022, 0.01)));
		return join(vec2(d, 14.0), vec2(ball(p - vec3(0.0, 0.46, 0.27), 0.04), 3.0));
	}
	if (variant == 7) {
		vec2 best = vec2(box(p - vec3(0.0, 0.07, 0.0), vec3(0.32, 0.09, 0.28), 0.02), 5.0);
		best = join(best, vec2(drum(p - vec3(0.0, 0.7, 0.0), 0.15, 0.55, 0.01), 15.0));
		vec3 h = p - vec3(0.0, 0.7, 0.0);
		float turns = length(vec2(length(h.xz) - 0.165, (fract(h.y * 15.0 + atan(h.z, h.x) / 6.2831853) - 0.5) / 15.0)) - 0.024;
		best = join(best, vec2(max(turns, abs(h.y) - 0.5) * 0.7, 16.0));
		best = join(best, vec2(ring(p - vec3(0.0, 1.38, 0.0), 0.2, 0.1), 3.0));
		vec3 z = p - vec3(0.0, 1.45, 0.0);
		for (int i = 0; i < 2; i++) {
			float s = i == 0 ? 1.0 : -1.0;
			float spark = min(rod(z, vec3(s * 0.25, 0.0, 0.05), vec3(s * 0.36, 0.13, 0.05), 0.012, 0.01), min(rod(z, vec3(s * 0.36, 0.13, 0.05), vec3(s * 0.4, 0.04, 0.05), 0.01, 0.009), rod(z, vec3(s * 0.4, 0.04, 0.05), vec3(s * 0.58, 0.2, 0.05), 0.009, 0.004)));
			best = join(best, vec2(spark, 17.0));
		}
		return best;
	}
	float d = rod(p, vec3(0.0, -0.1, 0.0), vec3(0.0, 0.95, 0.0), 0.045, 0.06);
	vec2 best = vec2(d, 18.0);
	vec3 c = p - vec3(0.0, 0.92, 0.0);
	best = join(best, vec2(max(abs(length(c.xz) - 0.09 - 0.4 * c.y) - 0.012, abs(c.y - 0.12) - 0.13) * 0.8, 5.0));
	best = join(best, vec2(ring(c - vec3(0.0, 0.25, 0.0), 0.19, 0.018), 5.0));
	return join(best, vec2(flame(p - vec3(0.0, 1.14, 0.0), 0.56), 19.0));
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 18.5) { return burning(p - vec3(0.0, 1.14, 0.0), 0.56); }
	if (id > 17.5) { return mat(wood_color(vec3(p.y * 0.4, p.x, p.z), rgb(0x9a744c), rgb(0x4a3018)), 0.9); }
	if (id > 16.5) { return shiny(0xa0d8ff, 3.4); }
	if (id > 15.5) { return metal(rgb(0xc8703a), 0.25); }
	if (id > 14.5) { return mat(rgb(0x2a2422), 0.6); }
	if (id > 13.5) { return mat(mix(rgb(0xb02018), rgb(0x5a3020), smoothstep(0.25, 0.6, fbm(p * 6.0))), 0.35); }
	if (id > 12.5) { return shiny(0x40e8ff, 2.6); }
	if (id > 11.5) { return shiny(0xff3c98, 2.4); }
	if (id > 10.5) { return mat(rgb(0xb09468), 0.95); }
	if (id > 9.5) { return mat(mix(rgb(0x2c3036), rgb(0x8a4a28), smoothstep(-0.05, 0.5, fbm(p * 5.0))), 0.7); }
	if (id > 8.5) { return mat(rgb(0xc86848), 0.5); }
	if (id > 7.5) { return mat(mix(rgb(0x3a78b8), rgb(0xe8f0f8), smoothstep(0.1, 0.5, fbm(p * 9.0))), 0.4); }
	if (id > 6.5) { Skin s = shiny(0xffb040, 0.9); s.glow *= 0.8 + 0.5 * vnoise(p * 14.0); return s; }
	if (id > 5.5) { return shiny(0xfff0c8, 1.2); }
	if (id > 4.5) { return iron(p, 0x3a3c42); }
	if (id > 3.5) { return variant == 1 ? iron(p, 0xa82c20) : metal(rgb(0xd8a848), 0.25); }
	if (id > 2.5) { return metal(rgb(0xc8ccd4), 0.2); }
	if (id > 1.5) { return metal(mix(rgb(0xb06a3c), rgb(0x3a8070), 0.8 * smoothstep(0.1, 0.55, fbm(p * 5.0))), 0.38); }
	return metal(mix(rgb(0xc89a4c), rgb(0x6a4a2a), smoothstep(0.0, 0.6, fbm(p * 6.0))), 0.32);
}
#endif

#ifdef FAIRWORK
// 0 a trimmed tree, 1 a pumpkin, 2 a carved one, 3 a ball, 4 a pinwheel, 5 a lantern of paper on a post, 6 a drum.
vec2 map(vec3 p) {
	if (variant == 0) {
		vec2 best = vec2(min(cone(p, 0.2, 0.27, 0.34), ring(p - vec3(0.0, 0.34, 0.0), 0.27, 0.035)), 1.0);
		best = join(best, vec2(rod(p, vec3(0.0, 0.2, 0.0), vec3(0.0, 1.5, 0.0), 0.04, 0.03), 2.0));
		for (int i = 0; i < 3; i++) {
			vec3 q = p - vec3(0.0, i == 0 ? 0.72 : i == 1 ? 1.19 : 1.55, 0.0);
			float r = i == 0 ? 0.33 : i == 1 ? 0.24 : 0.16;
			float d = ball(q, r);
			if (d < 0.1) { vec3 c = cells(q * 17.0); d -= 0.035 * (1.0 - c.x) + 0.015 * vnoise(q * 7.0); }
			best = join(best, vec2(d * 0.6, 3.0));
		}
		return best;
	}
	if (variant < 3) {
		vec3 q = p - vec3(0.0, 0.42, 0.0);
		float a = atan(q.z, q.x);
		float r = length(q.xz);
		float rib = 0.075 * pow(abs(sin(a * 5.0)), 0.6) * smoothstep(0.0, 0.3, r);
		float d = length(vec2(r - 0.2, q.y * 1.12)) - 0.36 - rib + 0.075;
		d = min(d, r < 0.2 ? abs(q.y * 1.12) - 0.3 : 1e5);
		vec2 best;
		if (variant == 2) {
			vec3 s = vec3(abs(q.x), q.yz);
			float cut = max(abs(s.x - 0.19) * 0.85 + (q.y - 0.02) * 0.55 - 0.07, -q.y + 0.02);
			cut = min(cut, max(max(abs(q.y + 0.15 - 0.55 * q.x * q.x) - 0.055 - 0.02 * sign(sin(q.x * 26.0)), abs(q.x) - 0.32), -1.0));
			cut = max(cut, -q.z);
			d = max(max(d, -cut), -(d + 0.07));
			best = vec2(d * 0.7, 4.0);
			best = join(best, vec2(egg(q, vec3(0.42, 0.24, 0.36)), 5.0));
		} else { best = vec2(d * 0.8, 4.0); }
		best = join(best, vec2(bend(p, vec3(0.0, 0.66, 0.0), vec3(0.0, 0.86, 0.0), vec3(0.14, 0.98, 0.03), 0.065, 0.045).x - 0.01 * sin(atan(p.z, p.x) * 6.0), 6.0));
		return best;
	}
	if (variant == 3) { return vec2(ball(p - vec3(0.0, 0.38, 0.0), 0.38), 7.0); }
	if (variant == 4) {
		vec2 best = vec2(rod(p, vec3(0.0, -0.1, -0.05), vec3(0.0, 1.2, -0.05), 0.026, 0.024), 2.0);
		vec3 q = turn_z(p - vec3(0.0, 1.2, 0.05), 0.35);
		float a = floor(atan(q.y, q.x) / 1.5708) * 1.5708;
		vec3 s = turn_z(q, a);
		// A folded sail: one corner is bent to the middle.
		float shape = max(max(s.x + s.y * 0.25 - 0.5, s.y - s.x * 0.95 - 0.02), -s.y);
		float fold = 0.13 * smoothstep(0.0, 0.5, s.y + 0.35 * s.x) ;
		best = join(best, vec2(max(shape, abs(s.z - fold) - 0.01) * 0.6, 8.0));
		return join(best, vec2(ball(q - vec3(0.0, 0.0, 0.06), 0.05), 9.0));
	}
	if (variant == 5) {
		float d = min(rod(p, vec3(-0.3, -0.1, 0.0), vec3(-0.3, 1.62, 0.0), 0.035, 0.03), rod(p, vec3(-0.36, 1.55, 0.0), vec3(0.3, 1.55, 0.0), 0.028, 0.022));
		d = min(d, rod(p, vec3(-0.3, 1.25, 0.0), vec3(0.0, 1.55, 0.0), 0.02, 0.02));
		vec3 q = p - vec3(0.24, 1.08, 0.0);
		d = min(d, rod(q, vec3(0.0, 0.3, 0.0), vec3(0.0, 0.46, 0.0), 0.008, 0.008));
		d = min(d, min(drum(q - vec3(0.0, 0.3, 0.0), 0.11, 0.025, 0.008), drum(q + vec3(0.0, 0.3, 0.0), 0.11, 0.025, 0.008)));
		vec2 best = vec2(d, 2.0);
		best = join(best, vec2(rod(q, vec3(0.0, -0.33, 0.0), vec3(0.0, -0.55, 0.0), 0.02, 0.035), 9.0));
		return join(best, vec2((egg(q, vec3(0.26, 0.31, 0.26)) - 0.01 * abs(cos(q.y * 34.0))) * 0.8, 10.0));
	}
	vec2 best = vec2(drum(p - vec3(0.0, 0.28, 0.0), 0.44, 0.25, 0.01), 11.0);
	best = join(best, vec2(min(ring(p - vec3(0.0, 0.05, 0.0), 0.45, 0.038), ring(p - vec3(0.0, 0.52, 0.0), 0.45, 0.038)), 9.0));
	best = join(best, vec2(drum(p - vec3(0.0, 0.53, 0.0), 0.43, 0.015, 0.01), 12.0));
	float a = atan(p.z, p.x) * 10.0 / 6.2831853;
	float zig = abs(fract(a) - 0.5) * 2.0;
	best = join(best, vec2(length(vec2(length(p.xz) - 0.455, (p.y - 0.07 - 0.43 * zig) * 0.55)) - 0.012, 12.0));
	best = join(best, vec2(min(rod(p, vec3(-0.25, 0.57, 0.25), vec3(0.3, 0.72, -0.05), 0.018, 0.024), ball(p - vec3(-0.25, 0.58, 0.25), 0.04)), 13.0));
	return join(best, vec2(min(rod(p, vec3(0.28, 0.57, 0.28), vec3(-0.18, 0.76, 0.0), 0.018, 0.024), ball(p - vec3(0.28, 0.58, 0.28), 0.04)), 13.0));
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 12.5) { return mat(rgb(0xc8a070), 0.5); }
	if (id > 11.5) { return flesh(rgb(0xece0c8) * (0.92 + 0.1 * vnoise(p * 6.0)), 0.6, 0.4); }
	if (id > 10.5) { return mat(rgb(0xa82030), 0.25); }
	if (id > 9.5) { float warm = smoothstep(0.33, 0.0, length(p.xy - vec2(0.24, 1.02))); Skin s = flesh(rgb(0xc83020), 0.8, 0.6); s.glow = vec3(1.3, 0.34, 0.08) * (0.35 + 1.1 * warm) * (0.8 + 0.2 * cos(p.y * 34.0)); return s; }
	if (id > 8.5) { return metal(rgb(0xd8a848), 0.25); }
	if (id > 7.5) {
		vec3 q = turn_z(p - vec3(0.0, 1.2, 0.05), 0.35);
		float k = floor(atan(q.y, q.x) / 1.5708) + 2.0;
		return flesh((k < 0.5 ? rgb(0xd83038) : k < 1.5 ? rgb(0xf0b428) : k < 2.5 ? rgb(0x2a88c8) : rgb(0x4aa848)), 0.45, 0.4);
	}
	if (id > 6.5) {
		vec3 q = turn_x(turn_z(p - vec3(0.0, 0.38, 0.0), 0.45), 0.35);
		float k = floor(fract(atan(q.z, q.x) / 6.2831853) * 6.0);
		vec3 c = mod(k, 2.0) > 0.5 ? rgb(0xf4eee4) : (k < 1.0 ? rgb(0xd03038) : k < 3.0 ? rgb(0x2a78c0) : rgb(0xe8b020));
		if (abs(q.y) > 0.36) { c = rgb(0xf4eee4); }
		return mat(c, 0.1);
	}
	if (id > 5.5) { return mat(mix(rgb(0x4a5a24), rgb(0x8a8a48), 0.5 + 0.5 * vnoise(p * vec3(14.0, 3.0, 14.0))), 0.8); }
	if (id > 4.5) { return shiny(0xffb030, 1.7); }
	if (id > 3.5) {
		vec3 q = p - vec3(0.0, 0.42, 0.0);
		float rib = pow(abs(sin(atan(q.z, q.x) * 5.0)), 0.6);
		Skin s = flesh(mix(rgb(0x7a2804), rgb(0xd8640c), 0.35 * rib + 0.4 + 0.25 * vnoise(p * vec3(9.0, 2.0, 9.0))), 0.4, 0.25);
		if (variant == 2 && length(vec2(length(q.xz) - 0.2, q.y * 1.12)) < 0.32) { s.glow = vec3(1.6, 0.6, 0.06); }
		return s;
	}
	if (id > 2.5) { return flesh(mix(rgb(0x1c4418), rgb(0x6a9a38), clamp(0.45 + 0.4 * vnoise(p * 15.0) + 0.25 * n.y, 0.0, 1.0)), 0.7, 0.35); }
	if (id > 1.5) { return mat(wood_color(vec3(p.y * 0.4, p.x, p.z), rgb(0x9a7450), rgb(0x4a321c)), 0.8); }
	return mat(rgb(0xa85a38) * (0.85 + 0.2 * vnoise(p * 7.0)), 0.8);
}
#endif
