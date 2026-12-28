// Light for the sculpted pictures: the same sun as in bake.gd, from above and the right.

const vec3 SUN = vec3(0.436, 0.673, 0.594);
const vec3 FILL = vec3(-0.75, 0.12, 0.65);
// Things that turn in the game get their light from the front, and the game adds light and shade that stay in place.
uniform bool is_turning = false;
const vec3 BACK = vec3(0.45, 0.32, -0.83);

vec3 normal_at(vec3 p, float e) {
	vec2 k = vec2(1.0, -1.0);
	return normalize(k.xyy * map(p + k.xyy * e).x + k.yyx * map(p + k.yyx * e).x + k.yxy * map(p + k.yxy * e).x + k.xxx * map(p + k.xxx * e).x);
}

float shadow_at(vec3 p, vec3 way) {
	float light = 1.0;
	float t = tall * 0.006;
	for (int i = 0; i < 44; i++) {
		float d = map(p + way * t).x;
		light = min(light, 0.5 + 0.5 * d / (0.075 * t));
		if (light < 0.0 || t > tall) { break; }
		t += clamp(d * step_share, tall * 0.004, tall * 0.08);
	}
	light = clamp(light, 0.0, 1.0);
	return light * light * (3.0 - 2.0 * light);
}

float hollow_at(vec3 p, vec3 n) {
	float dark = 0.0;
	float weight = 1.0;
	for (int i = 1; i <= 6; i++) {
		float h = tall * 0.011 * float(i) * float(i) * 0.6;
		dark += (h - map(p + n * h).x) / h * weight;
		weight *= 0.72;
	}
	return clamp(1.0 - 0.36 * dark, 0.0, 1.0);
}

// What a shiny thing mirrors: bright sky, a softer horizon, dark ground, and a window of light.
vec3 around(vec3 way, float rough) {
	float up = way.y;
	vec3 sky = mix(vec3(0.62, 0.7, 0.8), vec3(0.3, 0.46, 0.78), smoothstep(0.0, 0.9, up));
	vec3 ground = mix(vec3(0.34, 0.27, 0.2), vec3(0.09, 0.075, 0.07), smoothstep(0.0, -0.7, up));
	vec3 c = mix(ground, sky, smoothstep(-0.08 - rough, 0.1 + rough, up));
	float window = smoothstep(0.93 - rough * 0.8, 0.99 - rough * 0.2, dot(way, normalize(vec3(-0.45, 0.62, 0.64))));
	return c + vec3(1.9, 1.8, 1.65) * window * (1.0 - rough * 0.75);
}

vec4 shade(vec2 at) {
	mat3 view = mat3(vec3(1, 0, 0), vec3(0, 1, 0), vec3(0, 0, 1));
	vec3 o = vec3(at, depth);
	vec3 way = vec3(0.0, 0.0, -1.0);
	o = turn_x(o - vec3(0.0, middle.y, 0.0), yaw_pitch.y) + vec3(0.0, middle.y, 0.0);
	way = turn_x(way, yaw_pitch.y);
	o = turn_y(o, yaw_pitch.x);
	way = turn_y(way, yaw_pitch.x);
	float t = 0.0;
	vec2 hit = vec2(1.0, 0.0);
	float nearest = 1e5;
	bool is_hit = false;
	float fine = tall / picture_size.y * 0.35;
	for (int i = 0; i < 220; i++) {
		hit = map(o + way * t);
		if (hit.x < fine) { is_hit = true; break; }
		t += hit.x * step_share;
		if (t > depth * 2.0) { break; }
	}
	if (!is_hit) { return vec4(0.0); }
	vec3 p = o + way * t;
	vec3 n = normal_at(p, fine * 1.6);
	Skin s = skin(p, n, hit.y);
	vec3 sun_way = turn_y(is_turning ? normalize(vec3(0.02, 0.03, 1.0)) : SUN, yaw_pitch.x);
	vec3 fill_way = turn_y(FILL, yaw_pitch.x);
	vec3 back_way = turn_y(BACK, yaw_pitch.x);
	if (is_turning) { fill_way = sun_way; back_way = vec3(0.0, 0.0, -1.0); }
	vec3 eye = -way;
	float open = hollow_at(p, n);
	float clear = shadow_at(p + n * fine * 3.0, sun_way);
	float facing = dot(n, sun_way);
	float lit = max(mix(facing, facing * 0.6 + 0.4, s.soft), 0.0) * mix(clear, 1.0, s.soft * 0.45);
	vec3 base = s.color * (1.0 - s.metal);
	vec3 light = vec3(1.95, 1.82, 1.6) * sun * lit;
	light += mix(vec3(0.3, 0.25, 0.22), vec3(0.62, 0.72, 0.9), is_turning ? 0.5 : 0.5 + 0.5 * n.y) * open * ambient * 0.62;
	light += vec3(0.3, 0.36, 0.5) * max(dot(n, fill_way), 0.0) * open;
	light += vec3(0.9, 0.85, 0.75) * max(dot(n, back_way), 0.0) * 0.55 * open;
	// Light that comes through from behind.
	light += s.color * s.soft * 0.55 * pow(1.0 - max(dot(n, eye), 0.0), 2.0) * open;
	vec3 c = base * light;
	vec3 f0 = mix(vec3(0.04), s.color, s.metal);
	float edge = pow(1.0 - max(dot(n, eye), 0.0), 5.0);
	vec3 fresnel = f0 + (max(vec3(1.0 - s.rough), f0) - f0) * edge;
	vec3 h = normalize(sun_way + eye);
	float a = max(s.rough * s.rough, 0.002);
	float nh = max(dot(n, h), 0.0);
	float d = nh * nh * (a * a - 1.0) + 1.0;
	float shine = min(a * a / (3.14159 * d * d), 40.0) / (4.0 * max(mix(max(facing, 0.0), 1.0, 0.35), 0.1));
	c += fresnel * shine * max(facing, 0.0) * clear * 2.6 * sun;
	c += fresnel * (is_turning ? vec3(0.45) : around(reflect(way, n), s.rough)) * open * mix(0.55, 1.15, s.metal) * (1.0 - s.rough * 0.45);
	c += vec3(0.55, 0.65, 0.85) * pow(1.0 - max(dot(n, eye), 0.0), 3.0) * 0.22 * open * (is_turning ? 0.4 : smoothstep(-0.4, 0.8, n.y)) * (0.25 + s.color);
	c += s.glow;
	if (is_tinted) {
		float bright = dot(c, vec3(0.3, 0.55, 0.15));
		bright = pow(bright / (bright + 0.62) * 1.25, 1.0 / 1.5);
		return vec4(clamp(vec3(bright, s.tint), 0.0, 1.0), s.alpha);
	}
	// Natural colours are never quite pure. Bright places fade to white softly.
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.8);
	c = (c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14);
	return vec4(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2)), s.alpha);
}

void fragment() {
	vec2 pixel = FRAGCOORD.xy + tile_from;
	vec2 at = vec2(pixel.x - picture_size.x * 0.5, picture_size.y * 0.5 - pixel.y) * tall / picture_size.y + middle;
	vec4 c = shade(at);
	COLOR = vec4(c.rgb * c.a, c.a);
}
