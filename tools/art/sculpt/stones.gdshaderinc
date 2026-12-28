// Stone and iron. Grey pictures take the colour of the world in the game.

// A light deep in a stone eye, with a slit that looks at somebody.
vec3 ember_eye(vec2 at, float r, vec3 hot, vec3 low) {
	float d = length(at) / r;
	float slit = smoothstep(0.1, 0.3, length(at / r * vec2(3.2, 0.95)) - 0.45);
	return (hot * pow(max(1.0 - d, 0.0), 1.3) * 1.3 + low * smoothstep(1.1, 0.6, d)) * (0.06 + 0.94 * slit) * (0.8 + 0.5 * vnoise(vec3(at / r * 5.0, 2.0)));
}
vec3 rock_color(vec3 p, vec3 n) {
	float c = 0.42 + 0.16 * fbm(p * 2.2) + 0.14 * vnoise(p * 17.0) + 0.1 * vnoise(p * 41.0);
	c *= 1.0 - 0.3 * smoothstep(0.1, 0.5, vnoise(p * vec3(1.4, 3.0, 1.4) + 8.0));
	return vec3(c) * mix(vec3(1.0), vec3(1.06, 1.0, 0.9), 0.5 + 0.5 * vnoise(p * 3.0));
}
float chisel(vec3 p) { return 0.022 * fbm(p * 3.2) + 0.008 * vnoise(p * 15.0) + 0.016 * smoothstep(0.35, 0.1, cells(p * 4.0).x); }

#ifdef WHEEL
// A heavy cart wheel of iron and old oak, with spikes around the rim. The outer radius is 1.
vec2 map(vec3 p) {
	vec3 q = p.xzy;
	float r = length(p.xy);
	float rim = length(vec2(max(abs(r - 0.72) - 0.045, 0.0), max(abs(p.z) - 0.1, 0.0))) - 0.02;
	vec2 best = vec2(rim + 0.004 * vnoise(p * 14.0), 1.0);
	vec3 f = fan(p, 14.0);
	best = join(best, vec2(cone((f - vec3(0.76, 0.0, 0.0)).yxz, 0.085, 0.004, 0.245) * 0.9, 2.0));
	best = join(best, vec2(cone((f - vec3(0.755, 0.0, 0.0)).yxz, 0.11, 0.085, 0.04), 1.0));
	vec3 b = fan(turn_z(p, 0.2244), 14.0);
	best = join(best, vec2(ball(b - vec3(0.72, 0.0, 0.115), 0.03), 3.0));
	vec3 s = fan(turn_z(p, 0.3), 8.0);
	float beam = box(s - vec3(0.4, 0.0, -0.01), vec3(0.32, 0.062, 0.055), 0.015) + 0.006 * vnoise(s * vec3(5.0, 40.0, 20.0));
	best = join(best, vec2(beam, 4.0));
	best = join(best, vec2(min(box(s - vec3(0.6, 0.0, 0.0), vec3(0.025, 0.075, 0.07), 0.01), ball(s - vec3(0.6, 0.0, 0.07), 0.025)), 1.0));
	best = join(best, vec2(drum(q, 0.2, 0.13, 0.03), 1.0));
	best = join(best, vec2(ring(q - vec3(0.0, 0.12, 0.0), 0.15, 0.022), 3.0));
	best = join(best, vec2(egg(p - vec3(0.0, 0.0, 0.12), vec3(0.1, 0.1, 0.07)), 3.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	float rust = smoothstep(-0.25, 0.5, fbm(p * 6.0) + 0.35 * vnoise(p * 17.0) + 0.2 * vnoise(p * 40.0));
	if (id > 3.5) { vec3 s = fan(turn_z(p, 0.3), 8.0); return mat(mix(rgb(0x2e1c10), rgb(0x7a5230), clamp(0.5 + 0.5 * vnoise(s * vec3(4.0, 46.0, 20.0)) + 0.2 * vnoise(p * 5.0), 0.0, 1.0)), 0.75); }
	if (id > 2.5) { return metal(mix(rgb(0xa8a4a0), rgb(0x6a3f26), rust * 0.6), 0.35); }
	if (id > 1.5) { Skin s = metal(mix(rgb(0x9a9a9c), rgb(0x6a3820), rust * smoothstep(1.0, 0.8, length(p.xy)) * 0.9), 0.25 + 0.4 * rust); s.metal = 1.0 - 0.5 * rust; return s; }
	Skin s = metal(mix(rgb(0x32302e), rgb(0x54301e), rust * 0.9), 0.42 + 0.4 * rust);
	s.metal = 1.0 - 0.75 * rust;
	return s;
}
#endif

#ifdef ENGINE_WHEEL
// The crushing wheel of a factory engine, seen from the side: a heavy flywheel of cast iron with holes in its web, a
// rim with worn warning stripes, and sixteen teeth of hardened steel bolted onto it, which lean the way it rolls.
// The outer radius is 1.
vec2 map(vec3 p) {
	vec3 q = p.xzy;
	float r = length(p.xy);
	float rim = length(vec2(max(abs(r - 0.71) - 0.085, 0.0), max(abs(p.z) - 0.14, 0.0))) - 0.02;
	vec2 best = vec2(rim + 0.003 * vnoise(p * 20.0), 1.0);
	// A band of steel around the rim carries the teeth.
	best = join(best, vec2(length(vec2(max(abs(r - 0.812) - 0.012, 0.0), max(abs(p.z) - 0.16, 0.0))) - 0.008, 2.0));
	// The web between hub and rim, with six holes, and a rib between every two of them.
	float web = max(abs(p.z) - 0.05, r - 0.65);
	vec3 h = fan(p, 6.0);
	web = smax(web, 0.125 - length(h.xy - vec2(0.42, 0.0)), 0.02);
	best = join(best, vec2(web, 1.0));
	vec3 b = fan(turn_z(p, 0.5236), 6.0);
	best = blend(best, vec2(box(b - vec3(0.42, 0.0, 0.0), vec3(0.22, 0.032, 0.095), 0.02), 1.0), 0.04);
	// The teeth: broad picks like those of a rock crusher, each on a foot with two bolts.
	vec3 g = fan(p, 16.0);
	vec3 f = g;
	f.y += 0.34 * (f.x - 0.8);
	best = join(best, vec2(box(f - vec3(0.835, 0.0, 0.0), vec3(0.022, 0.088, 0.135), 0.008), 2.0));
	vec3 t = f - vec3(0.85, 0.0, 0.0);
	best = join(best, vec2(cone(vec3(t.y, t.x, t.z * 0.6), 0.078, 0.007, 0.152) * 0.75, 2.0));
	best = join(best, vec2(ball(vec3(g.x - 0.74, abs(g.y) - 0.04, g.z - 0.158), 0.02), 3.0));
	// The hub, the end of the shaft, and the bolts around it.
	best = join(best, vec2(drum(q, 0.2, 0.2, 0.03), 1.0));
	best = join(best, vec2(drum(q - vec3(0.0, 0.2, 0.0), 0.09, 0.05, 0.012), 3.0));
	best = join(best, vec2(ball(fan(p, 8.0) - vec3(0.148, 0.0, 0.2), 0.022), 3.0));
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	float r = length(p.xy);
	float rust = smoothstep(-0.2, 0.55, fbm(p * 6.0) + 0.35 * vnoise(p * 17.0) + 0.2 * vnoise(p * 40.0));
	if (id > 2.5) { Skin k = metal(mix(rgb(0x6f6e6b), rgb(0x5a3521), rust * 0.5), 0.55); k.metal = 0.5; return k; }
	if (id > 1.5) {
		// Hardened steel, dark with oil at the foot and worn bright towards the point, with scratches.
		float worn = smoothstep(0.86, 0.97, r) * (0.7 + 0.3 * vnoise(p * 30.0));
		vec3 c = mix(rgb(0x2c2e32), rgb(0x8f9194), worn);
		c *= 0.85 + 0.3 * vnoise(vec3(atan(p.y, p.x) * 40.0, r * 12.0, p.z * 8.0));
		c = mix(c, rgb(0x5a3521), rust * 0.4 * (1.0 - worn));
		Skin s = metal(c, mix(0.6, 0.38, worn));
		s.metal = mix(0.4, 0.7, worn);
		return s;
	}
	// Cast iron, black with oil and dust. The face of the rim carries warning stripes, chipped and worn.
	vec3 c = mix(rgb(0x18191c), rgb(0x2d2e32), 0.5 + 0.5 * vnoise(p * 9.0));
	c = mix(c, rgb(0x4a382b), 0.3 * smoothstep(0.3, 0.7, r) * (0.5 + 0.5 * vnoise(p * 4.0)));
	float face = smoothstep(0.5, 0.8, n.z) * smoothstep(0.63, 0.65, r) * smoothstep(0.79, 0.77, r);
	float stripe = step(0.5, fract(atan(p.y, p.x) * 3.8197 + (r - 0.71) * 9.0));
	float kept = smoothstep(0.62, 0.3, rust + 0.5 * vnoise(p * 3.0)) * 0.9;
	c = mix(c, mix(rgb(0x121214), rgb(0xb98a16), stripe) * (0.75 + 0.3 * vnoise(p * 12.0)), face * kept);
	c = mix(c, rgb(0x5e3320), rust * 0.5 * smoothstep(0.15, 0.6, vnoise(p * 23.0)));
	Skin s = metal(c, 0.55 + 0.2 * rust);
	s.metal = 0.4 - 0.3 * rust;
	return s;
}
#endif

#ifdef BOULDER
// variant 0 to 3: round to rough. A boulder of radius 1, and three pieces.
vec2 map(vec3 p) {
	if (variant == 0) {
		float d = ball(p, 0.96);
		vec3 c = cells(p * 1.7 + 2.0);
		d += 0.07 * smoothstep(0.16, 0.0, c.y - c.x) + 0.05 * fbm(p * 1.8) - 0.04 * smoothstep(0.5, 0.0, c.x) + chisel(p) * 1.4;
		return vec2(d * 0.75, 1.0);
	}
	float k = float(variant);
	float d = box(turn_y(turn_x(p, 0.5 * k), 0.8 * k), vec3(0.7, 0.55, 0.6), 0.2);
	vec3 c = cells(p * 1.3 + k * 7.0);
	d += 0.16 * smoothstep(0.3, 0.0, c.y - c.x) + 0.1 * fbm(p * 1.6 + k * 3.0) + chisel(p);
	return vec2(d * 0.7, 1.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	vec3 c = rock_color(p * 0.8, n) * 1.15;
	vec3 e = cells(p * (variant == 0 ? 1.7 : 1.3) + (variant == 0 ? 2.0 : float(variant) * 7.0));
	c *= 0.55 + 0.45 * smoothstep(0.0, 0.14, e.y - e.x);
	return mat(c, 0.85);
}
#endif

#ifdef IDOL
// A carved temple block, 1.0 wide and 1.0 high each way from the middle. variant 0 sleeps, 1 is awake, 2 shows its tongue.
vec2 map(vec3 p) {
	float open = variant == 0 ? 0.0 : 1.0;
	float d = box(p, vec3(0.97, 0.96, 0.42), 0.07);
	// A border with steps, and corners broken by time.
	float edge = max(abs(p.x), abs(p.y));
	d += 0.05 * smoothstep(0.0, 0.03, 0.045 - abs(edge - 0.8)) * step(0.0, p.z);
	d += 0.14 * smoothstep(1.62, 1.9, abs(p.x) + abs(p.y) + 0.2 * vnoise(p * 3.0));
	vec3 s = vec3(abs(p.x), p.yz);
	vec3 f = s - vec3(0.0, 0.0, 0.4);
	// Brow, eyes, nose, cheeks, mouth.
	float brow = rod(f, vec3(0.1, 0.24 - 0.06 * open, 0.05), vec3(0.62, 0.4 + 0.12 * open, 0.0), 0.12, 0.09);
	d = smin(d, brow, 0.06);
	float nose = min(rod(f, vec3(0.0, 0.26, 0.02), vec3(0.0, -0.08, 0.14), 0.08, 0.13), ball(f - vec3(0.1, -0.1, 0.08), 0.09));
	d = smin(d, nose, 0.07);
	d = smin(d, egg(f - vec3(0.5, -0.12, -0.02), vec3(0.22, 0.2, 0.12)), 0.1);
	vec3 e = f - vec3(0.37, 0.14, 0.03);
	d = smax(d, -egg(e, vec3(0.22, 0.13 + 0.03 * open, 0.12)), 0.04);
	vec2 best = vec2(d, 1.0);
	float lid = egg(e - vec3(0.0, 0.0, -0.06), vec3(0.19, 0.12, 0.12));
	if (variant == 0) { best.x = smin(best.x, smax(lid, -max(abs(e.y + 0.05 + 0.1 * e.x * e.x) - 0.012, -1.0), 0.02), 0.03); } else { best = join(best, vec2(ball(e - vec3(0.0, 0.0, -0.06), 0.105), 2.0)); }
	vec3 m = f - vec3(0.0, -0.48, 0.04);
	float gape = variant == 0 ? 0.05 : 0.14;
	best.x = smin(best.x, max(egg(m, vec3(0.62, gape + 0.13, 0.12)), -1.0), 0.05);
	best.x = smax(best.x, -egg(m - vec3(0.0, 0.0, 0.05), vec3(0.5, gape, 0.24)), 0.03);
	if (variant == 1) {
		for (int i = 0; i < 3; i++) {
			best.x = min(best.x, box(m - vec3(0.09 + 0.17 * float(i), 0.075 - 0.02 * float(i), 0.01), vec3(0.07, 0.07, 0.06), 0.02));
			best.x = min(best.x, box(m - vec3(0.09 + 0.17 * float(i), -0.085 + 0.02 * float(i), 0.01), vec3(0.07, 0.06, 0.06), 0.02));
		}
	}
	if (variant == 2) { best = blend(best, vec2(smax(bend(m, vec3(0.0, 0.0, -0.1), vec3(0.0, 0.02, 0.22), vec3(0.0, -0.36, 0.14), 0.2, 0.15).x, -(length(vec2(m.x, m.z - 0.32)) - 0.02), 0.03), 3.0), 0.01); }
	best.x += chisel(p * 1.3);
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return mat(rock_color(p, n) * vec3(1.15, 0.6, 0.55), 0.6); }
	if (id > 1.5) {
		Skin s = mat(vec3(0.03), 0.3);
		s.glow = ember_eye(vec2(abs(p.x) - 0.37, p.y - 0.13), 0.115, vec3(4.0, 1.3, 0.12), vec3(0.8, 0.12, 0.0));
		return s;
	}
	vec3 c = rock_color(p, n);
	c = mix(c, c * vec3(0.7, 0.95, 0.55), smoothstep(0.1, 0.6, n.y + 0.5 * vnoise(p * 4.0) - 0.2) * 0.7);
	return mat(c, 0.88);
}
#endif

#ifdef STATUE
// A tall stone head, as on old islands. variant 0 sleeps, 1 looks. Height 3, width 2.
vec2 map(vec3 p) {
	float open = float(variant);
	float t = p.y / 3.0;
	float wide = mix(0.92, 0.84, smoothstep(0.0, 1.0, t)) + 0.06 * sin(t * 6.0);
	float d = box(p - vec3(0.0, 1.45, 0.0), vec3(wide, 1.55, 0.72 - 0.1 * t), 0.3);
	vec3 s = vec3(abs(p.x), p.y, p.z - 0.62);
	d = smin(d, rod(s, vec3(0.0, 2.2, 0.06), vec3(0.72, 2.24, -0.04), 0.17, 0.15), 0.12);
	float nose = rod(s, vec3(0.0, 2.1, 0.05), vec3(0.0, 1.28, 0.32), 0.12, 0.17);
	nose = smin(nose, ball(s - vec3(0.15, 1.24, 0.16), 0.13), 0.06);
	d = smin(d, nose, 0.1);
	d = smax(d, -egg(s - vec3(0.42, 1.93, 0.06), vec3(0.3, 0.17, 0.2)), 0.08);
	d = smin(d, egg(s - vec3(0.5, 1.3, -0.12), vec3(0.3, 0.42, 0.18)), 0.15);
	d = smin(d, rod(s, vec3(0.0, 0.86, 0.12), vec3(0.36, 0.8, 0.02), 0.085, 0.06), 0.05);
	d = smin(d, rod(s, vec3(0.0, 0.68, 0.12), vec3(0.32, 0.72, 0.02), 0.085, 0.06), 0.05);
	d = smax(d, -egg(s - vec3(0.0, 0.77, 0.16), vec3(0.4, 0.02 + 0.03 * open, 0.12)), 0.02);
	d = smin(d, egg(s - vec3(0.0, 0.32, 0.02), vec3(0.5, 0.26, 0.24)), 0.12);
	vec3 ear = vec3(abs(p.x) - wide - 0.02, p.y - 1.65, p.z - 0.05);
	d = smin(d, box(ear, vec3(0.09, 0.55, 0.2), 0.08), 0.06);
	vec2 best = vec2(d + chisel(p * 0.9) * 1.3, 1.0);
	vec3 e = s - vec3(0.42, 1.9, 0.0);
	if (variant == 0) { best.x = smin(best.x, smax(egg(e, vec3(0.22, 0.12, 0.13)), -(abs(e.y + 0.05) - 0.012), 0.02), 0.03); } else { best = join(best, vec2(ball(e, 0.13), 2.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 1.5) {
		Skin s = mat(vec3(0.03), 0.25);
		s.glow = ember_eye(vec2(abs(p.x) - 0.42, p.y - 1.9), 0.14, vec3(4.4, 0.8, 0.06), vec3(0.8, 0.07, 0.0));
		return s;
	}
	vec3 c = rock_color(p, n) * (0.75 + 0.3 * smoothstep(0.0, 2.4, p.y));
	float moss = smoothstep(0.05, 0.6, 0.7 * n.y + 0.7 * vnoise(p * 2.6) + 0.35 * smoothstep(0.9, 0.0, p.y));
	c = mix(c, vec3(0.16, 0.24, 0.07) * (0.8 + 0.5 * vnoise(p * 18.0)), moss * 0.75);
	return mat(c, 0.92);
}
#endif

#ifdef GIANT
// What the sleeping ground is made of. variant 0: closed eyes, 1: open eyes, 2: a leg of piled rocks.
vec2 map(vec3 p) {
	if (variant == 2) {
		float d = 1e5;
		for (int i = 0; i < 6; i++) {
			vec3 q = p - vec3(0.09 * sin(float(i) * 2.7), 3.0 - float(i) * 1.2, 0.0);
			q = turn_y(turn_z(q, 0.16 * sin(float(i) * 4.1)), float(i));
			d = smin(d, egg(q, vec3(0.62 + 0.05 * sin(float(i) * 3.0), 0.74, 0.6)) + 0.1 * smoothstep(0.25, 0.0, cells(q * 1.6 + float(i)).y - cells(q * 1.6 + float(i)).x), 0.06);
		}
		return vec2((d + chisel(p)) * 0.75, 1.0);
	}
	vec3 s = vec3(abs(p.x), p.yz);
	float open = float(variant);
	float brow = rod(s, vec3(0.32, 0.36 - 0.08 * open, 0.0), vec3(1.22, 0.42 + 0.1 * open, -0.05), 0.2, 0.12) + chisel(p) * 1.5;
	float d = brow;
	d = smin(d, rod(s, vec3(0.42, -0.16, -0.12), vec3(1.1, -0.1, -0.12), 0.1, 0.08) + chisel(p), 0.05);
	d = smin(d, rod(s, vec3(0.0, -0.74 - 0.02 * open, -0.05), vec3(0.62, -0.62 - 0.12 * open, -0.12), 0.11, 0.07) + chisel(p), 0.02);
	d = smin(d, rod(s, vec3(0.0, -0.94 - 0.08 * open, -0.05), vec3(0.5, -0.86 - 0.14 * open, -0.12), 0.11, 0.07) + chisel(p), 0.02);
	vec2 best = vec2(d * 0.85, 1.0);
	vec3 e = s - vec3(0.76, 0.1, -0.18);
	best = join(best, vec2(egg(e, vec3(0.42, 0.24, 0.12)), 3.0));
	best = join(best, vec2(egg(s - vec3(0.0, -0.84 - 0.06 * open, -0.2), vec3(0.5, 0.1, 0.1)), 3.0));
	if (variant == 1) { best = join(best, vec2(ball(e - vec3(-0.02, 0.0, 0.02), 0.17), 2.0)); }
	return best;
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return mat(vec3(0.02), 1.0); }
	if (id > 1.5) {
		Skin s = mat(vec3(0.05), 0.2);
		s.glow = ember_eye(vec2(abs(p.x) - 0.74, p.y - 0.1), 0.18, vec3(3.6, 1.3, 0.12), vec3(0.8, 0.14, 0.0));
		return s;
	}
	return mat(rock_color(p, n), 0.9);
}
#endif

#ifdef STONES
// Four loose paving stones, 1.0 wide and `pose.x` high. variant chooses the shape.
vec2 map(vec3 p) {
	float k = float(variant);
	float d = box(p, vec3(0.485, pose.x * 0.5 - 0.02 - 0.03 * fract(k * 0.37), 0.4), 0.07);
	d += 0.05 * smoothstep(0.1, 0.0, abs(p.x - 0.1 * sin(k * 5.0) - 0.16 * vnoise(vec3(p.y * 3.0, k, 1.0)))) * step(0.0, p.z);
	d += 0.05 * fbm(p * 2.4 + k * 9.0) * smoothstep(0.35, -0.2, p.y) + chisel(p * 1.6 + k) * 0.9;
	return vec2(d * 0.8, 1.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	float k = float(variant);
	vec3 c = rock_color(p * 1.5 + k * 4.0, n) * 1.2;
	c *= 0.25 + 0.75 * smoothstep(0.0, 0.05, abs(p.x - 0.1 * sin(k * 5.0) - 0.16 * vnoise(vec3(p.y * 3.0, k, 1.0))));
	return mat(c, 0.85);
}
#endif

#ifdef BLOCK
// A square stone block with a carved sun: it was hidden in the air.
vec2 map(vec3 p) {
	float d = box(p, vec3(0.97, 0.97, 0.5), 0.1);
	float edge = max(abs(p.x), abs(p.y));
	d += 0.05 * smoothstep(0.0, 0.03, 0.04 - abs(edge - 0.78)) * step(0.0, p.z);
	vec2 q = p.xy;
	float r = length(q);
	float rays = 0.3 + 0.24 * pow(0.5 + 0.5 * cos(atan(q.y, q.x) * 8.0), 2.0);
	d += 0.055 * (smoothstep(0.03, 0.0, abs(r - 0.24) - 0.02) + smoothstep(0.02, -0.02, r - rays) * smoothstep(0.28, 0.32, r)) * step(0.0, p.z);
	d += 0.12 * smoothstep(1.66, 1.9, abs(p.x) + abs(p.y) + 0.2 * vnoise(p * 3.0));
	return vec2((d + chisel(p * 1.2)) * 0.85, 1.0);
}
Skin skin(vec3 p, vec3 n, float id) { return mat(rock_color(p, n) * 1.15, 0.85); }
#endif

#ifdef METEOR
vec2 map(vec3 p) {
	float d = egg(p, vec3(1.32, 1.0, 1.0));
	vec3 c = cells(p * 1.5 + 4.0);
	d += 0.16 * smoothstep(0.22, 0.0, c.y - c.x) + 0.1 * fbm(p * 2.0) + chisel(p);
	d += 0.1 * smoothstep(0.35, 0.1, cells(p * 1.1 + 9.0).x);
	return vec2(d * 0.7, 1.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	vec3 c = cells(p * 1.5 + 4.0);
	Skin s = mat(rock_color(p, n) * vec3(0.4, 0.33, 0.32), 0.8);
	float crack = smoothstep(0.17, 0.0, c.y - c.x + 0.05 * vnoise(p * 9.0));
	s.glow = vec3(4.5, 1.1, 0.12) * pow(crack, 2.0) + vec3(0.6, 0.07, 0.0) * smoothstep(0.3, -0.9, p.y) * crack;
	return s;
}
#endif

#ifdef ARCH
// A doorway. The opening is 50 wide and 92 high, in units of 50. variant 0: two trees grown together (grey wood), 1: its leaves,
// 2: the ring of a portal (grey stone).
vec2 opening(vec2 p) {
	// Distance to the edge of the arch, and the place along it.
	float top = 1.34;
	float d = p.y > top ? length(vec2(p.x, p.y - top)) - 0.5 : abs(p.x) - 0.5;
	float s = p.y > top ? top + atan(p.y - top, abs(p.x)) * 0.62 : p.y;
	return vec2(d, s);
}
vec2 map(vec3 p) {
	if (variant == 2) {
		vec2 q = vec2(p.x, p.y - 1.02);
		float e = (length(q / vec2(0.54, 0.94)) - 1.0) * 0.62;
		float a = atan(q.y / 0.94, q.x / 0.54);
		float d = length(vec2(max(abs(e - 0.12) - 0.1, 0.0), max(abs(p.z) - 0.1, 0.0))) - 0.04;
		d += 0.035 * smoothstep(0.93, 1.0, abs(cos(a * 9.0))) + chisel(p * 1.6) * 0.8;
		d = min(d, box(p - vec3(0.0, 0.03, 0.0), vec3(0.72, 0.08, 0.26), 0.03) + chisel(p * 1.6) * 0.6);
		vec2 best = vec2(d * 0.8, 1.0);
		for (int i = 0; i < 10; i++) { float b = 6.2831853 * float(i) / 10.0; best = join(best, vec2(egg(p - vec3(cos(b) * 0.655, 1.02 + sin(b) * 1.06, 0.13), vec3(0.055, 0.055, 0.05)), 2.0)); }
		return best;
	}
	vec2 o = opening(p.xy);
	float side = p.x > 0.0 ? 1.0 : -1.0;
	float d = 1e5;
	if (variant == 0) {
		for (int i = 0; i < 4; i++) {
			float k = float(i);
			float twist = o.y * (2.1 + 0.4 * k) * side + k * 1.7 + (side > 0.0 ? 0.0 : 1.3);
			float away = 0.15 + 0.075 * cos(twist);
			float thick = (0.1 - 0.012 * k) * (1.0 + 0.7 * smoothstep(0.4, 0.0, p.y)) * (1.0 - 0.18 * smoothstep(1.3, 2.1, o.y));
			d = smin(d, (length(vec2(o.x - away, p.z - 0.1 * sin(twist))) - thick) * 0.8, 0.035);
		}
		for (int k = 0; k < 2; k++) {
			float w = k == 0 ? 1.0 : -1.0;
			d = smin(d, bend(p, vec3(w * 0.64, 0.42, 0.05), vec3(w * 0.72, 0.08, 0.1), vec3(w * (k == 0 ? 1.2 : 1.12), 0.0, 0.12), 0.11, 0.03).x, 0.08);
			d = smin(d, bend(p, vec3(w * 0.66, 0.36, 0.1), vec3(w * 0.7, 0.04, 0.25), vec3(w * 0.9, 0.0, 0.4), 0.09, 0.03).x, 0.06);
			d = smin(d, bend(p, vec3(w * 0.32, 1.98, 0.0), vec3(w * 0.5, 2.3, 0.02), vec3(w * (k == 0 ? 0.42 : 0.72), 2.46, 0.0), 0.07, 0.015).x, 0.05);
		}
		d = smin(d, egg(p - vec3(0.02, 1.99, 0.02), vec3(0.2, 0.15, 0.17)), 0.08);
		d += 0.018 * ridged(vec3(o.x * 9.0, o.y * 2.4, p.z * 9.0)) - 0.01;
		return vec2(d * 0.75, 1.0);
	}
	// Leaves along the upper half of the arch.
	for (int i = 0; i < 26; i++) {
		float k = float(i);
		float a = 3.1416 * (0.02 + 0.96 * fract(k * 0.618));
		vec3 at = vec3(cos(a) * 0.68, 1.34 + sin(a) * 0.68, 0.1 + 0.08 * hash11(k));
		if (i % 5 == 0) { at = vec3((i % 2 == 0 ? 1.0 : -1.0) * 0.68, 0.5 + 0.7 * hash11(k + 3.0), 0.14); }
		vec3 q = turn_z(p - at, a - 0.9 + 1.8 * hash11(k + 7.0));
		q = turn_x(q, 0.7 * hash11(k + 2.0) - 0.1);
		float size = 0.13 + 0.07 * hash11(k + 5.0);
		float t = q.x / size;
		float leaf_ = max(abs(q.z + 0.4 * q.y * q.y / size - 0.25 * q.x * q.x) - 0.008, abs(q.y) - size * 0.42 * sqrt(max(sin(clamp(t * 0.5, 0.0, 1.0) * 3.1416), 0.0)) * (1.15 - 0.3 * t));
		leaf_ = max(leaf_, max(-q.x, q.x - size * 2.0));
		d = min(d, leaf_ * 0.7);
	}
	return vec2(d, 3.0);
}
Skin skin(vec3 p, vec3 n, float id) {
	if (id > 2.5) { return flesh(vec3(0.5 + 0.22 * vnoise(p * 7.0)), 0.5, 0.6); }
	if (id > 1.5) { Skin s = mat(vec3(0.7), 0.1); s.glow = vec3(0.25); return s; }
	if (variant == 2) { return mat(rock_color(p * 1.4, n) * 1.2, 0.7); }
	vec2 o = opening(p.xy);
	float bark = ridged(vec3(o.x * 9.0, o.y * 2.4, p.z * 9.0));
	return mat(vec3(0.28 + 0.3 * smoothstep(0.7, 0.1, bark) + 0.1 * vnoise(p * 24.0)), 0.85);
}
#endif
