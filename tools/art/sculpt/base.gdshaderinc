// Shapes and noise for the sculpted pictures, see tools/art/sculpt.gd. Everything is a distance: negative inside.
// A model defines `vec2 map(vec3 p)`, the distance and a number for the material, and `Skin skin(vec3 p, vec3 n, float id)`.
// x is to the right, y up, z towards the eye.

uniform vec4 pose = vec4(0.0);
uniform int variant = 0;
uniform vec2 middle = vec2(0.0);
uniform float tall = 2.0;
uniform vec2 yaw_pitch = vec2(0.0);
uniform vec2 picture_size = vec2(1024.0);
uniform vec2 tile_from = vec2(0.0);
uniform bool is_tinted = false;
uniform float depth = 6.0;
uniform float sun = 1.0;
uniform float ambient = 1.0;
uniform float step_share = 0.72;

struct Skin {
	vec3 color;
	float rough;
	float metal;
	float soft; // Light that wanders through: leaves, wax, skin.
	vec3 glow;
	vec2 tint; // Only for tinted pictures: share of the second colour and of the accent.
	float alpha;
};

Skin mat(vec3 color, float rough) { return Skin(color, rough, 0.0, 0.0, vec3(0.0), vec2(0.0), 1.0); }
Skin metal(vec3 color, float rough) { return Skin(color, rough, 1.0, 0.0, vec3(0.0), vec2(0.0), 1.0); }
Skin flesh(vec3 color, float rough, float soft) { return Skin(color, rough, 0.0, soft, vec3(0.0), vec2(0.0), 1.0); }
// The colours of pictures that the game does not tint.
uniform vec4 first_color = vec4(0.3, 0.2, 0.1, 1.0);
uniform vec4 second_color = vec4(0.6, 0.1, 0.05, 1.0);
uniform vec4 accent_color = vec4(0.9, 0.8, 0.6, 1.0);
Skin tinted(float light, float second, float accent, float rough) {
	if (is_tinted) { return Skin(vec3(light), rough, 0.0, 0.0, vec3(0.0), vec2(second, accent), 1.0); }
	return Skin(mix(mix(first_color.rgb, second_color.rgb, second), accent_color.rgb, accent) * light * 1.7, rough, 0.0, 0.15, vec3(0.0), vec2(0.0), 1.0);
}

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}
vec3 hash33(vec3 p) { return vec3(hash13(p), hash13(p + 17.3), hash13(p + 41.7)); }
float hash11(float p) { return fract(sin(p * 127.1) * 43758.5453); }

float slope(vec3 i, vec3 f) { vec3 g = hash33(i) * 2.0 - 1.0; return dot(g, f); }
// Smooth noise from about -1 to 1.
float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return 1.5 * mix(mix(mix(slope(i, f), slope(i + vec3(1, 0, 0), f - vec3(1, 0, 0)), u.x), mix(slope(i + vec3(0, 1, 0), f - vec3(0, 1, 0)), slope(i + vec3(1, 1, 0), f - vec3(1, 1, 0)), u.x), u.y),
			mix(mix(slope(i + vec3(0, 0, 1), f - vec3(0, 0, 1)), slope(i + vec3(1, 0, 1), f - vec3(1, 0, 1)), u.x), mix(slope(i + vec3(0, 1, 1), f - vec3(0, 1, 1)), slope(i + vec3(1), f - vec3(1)), u.x), u.y), u.z);
}
float fbm(vec3 p) {
	float sum = 0.0;
	float size = 0.5;
	for (int i = 0; i < 5; i++) {
		sum += size * vnoise(p);
		p = p * 2.03 + vec3(7.1, 3.3, 5.7);
		size *= 0.5;
	}
	return sum;
}
float fbm2(vec3 p) { return 0.65 * vnoise(p) + 0.35 * vnoise(p * 2.1 + 5.0); }
float ridged(vec3 p) {
	float sum = 0.0;
	float size = 0.5;
	for (int i = 0; i < 4; i++) {
		sum += size * (1.0 - abs(vnoise(p)) * 2.0);
		p = p * 2.1 + vec3(3.7);
		size *= 0.5;
	}
	return sum;
}
// Distance to the nearest and to the second nearest point of a loose grid. y - x is small at the borders of the cells.
vec3 cells(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	float a = 9.0;
	float b = 9.0;
	float own = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			for (int z = -1; z <= 1; z++) {
				vec3 g = vec3(float(x), float(y), float(z));
				vec3 r = g + hash33(i + g) * 0.86 - f;
				float d = dot(r, r);
				if (d < a) { b = a; a = d; own = hash13(i + g + 9.0); } else if (d < b) { b = d; }
			}
		}
	}
	return vec3(sqrt(a), sqrt(b), own);
}

mat2 rot(float a) { float c = cos(a); float s = sin(a); return mat2(vec2(c, s), vec2(-s, c)); }
vec3 turn_x(vec3 p, float a) { p.yz = rot(-a) * p.yz; return p; }
vec3 turn_y(vec3 p, float a) { p.xz = rot(-a) * p.xz; return p; }
vec3 turn_z(vec3 p, float a) { p.xy = rot(-a) * p.xy; return p; }

float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float smax(float a, float b, float k) { return -smin(-a, -b, k); }
vec2 join(vec2 a, vec2 b) { return a.x < b.x ? a : b; }
vec2 blend(vec2 a, vec2 b, float k) { return vec2(smin(a.x, b.x, k), a.x < b.x ? a.y : b.y); }

float ball(vec3 p, float r) { return length(p) - r; }
float egg(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 1e-5); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float rod(vec3 p, vec3 a, vec3 b, float ra, float rb) {
	vec3 pa = p - a;
	vec3 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - mix(ra, rb, h);
}
float along(vec3 p, vec3 a, vec3 b) { return clamp(dot(p - a, b - a) / dot(b - a, b - a), 0.0, 1.0); }
// A round column along y.
float drum(vec3 p, float r, float h, float edge) { vec2 d = abs(vec2(length(p.xz), p.y)) - vec2(r, h) + edge; return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - edge; }
float ring(vec3 p, float r, float t) { return length(vec2(length(p.xz) - r, p.y)) - t; }
// A cone along y, from radius ra at y = 0 to rb at y = h.
float cone(vec3 p, float ra, float rb, float h) {
	vec2 q = vec2(length(p.xz), p.y);
	vec2 k1 = vec2(rb, h);
	vec2 k2 = vec2(rb - ra, h);
	vec2 ca = vec2(q.x - min(q.x, q.y < h * 0.5 ? ra : rb), abs(q.y - h * 0.5) - h * 0.5);
	vec2 cb = q - k1 + k2 * clamp(dot(k1 - q, k2) / dot(k2, k2), 0.0, 1.0);
	float s = cb.x < 0.0 && ca.y < 0.0 ? -1.0 : 1.0;
	return s * sqrt(min(dot(ca, ca), dot(cb, cb)));
}
// A bent rod through three points. y of the result is how far along.
vec2 bend(vec3 p, vec3 a, vec3 b, vec3 c, float ra, float rc) {
	float best = 1e5;
	float at = 0.0;
	vec3 last = a;
	for (int i = 1; i <= 9; i++) {
		float t = float(i) / 9.0;
		vec3 here = mix(mix(a, b, t), mix(b, c, t), t);
		vec3 pa = p - last;
		vec3 ba = here - last;
		float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
		float share = (float(i) - 1.0 + h) / 9.0;
		float d = length(pa - ba * h) - mix(ra, rc, share);
		if (d < best) { best = d; at = share; }
		last = here;
	}
	return vec2(best, at);
}
float spike(vec3 p, vec3 a, vec3 b, float r) { return rod(p, a, b, r, 0.004); }
// Repeats a sector around the z axis. Returns the turned point; the first sector points to the right.
vec3 fan(vec3 p, float count) { float s = 6.2831853 / count; float a = atan(p.y, p.x); a = mod(a + s * 0.5, s) - s * 0.5; float r = length(p.xy); return vec3(cos(a) * r, sin(a) * r, p.z); }
vec3 fan_y(vec3 p, float count) { vec3 q = fan(p.xzy, count); return q.xzy; }

// Fur and feathers: thin strands that lie along `way`.
float strands(vec3 p, vec3 way, float fine, float longer) {
	vec3 q = p - way * dot(p, way) * (1.0 - 1.0 / longer);
	return 0.6 * vnoise(q * fine) + 0.4 * vnoise(q * fine * 2.3 + 4.0);
}
vec3 wood_color(vec3 p, vec3 light, vec3 dark) {
	float ring_line = 0.5 + 0.5 * sin(p.y * 38.0 + 5.0 * fbm2(vec3(p.x * 0.7, p.y * 4.0, p.z * 2.0)));
	float grain = 0.5 + 0.5 * vnoise(vec3(p.x * 3.0, p.y * 60.0, p.z * 30.0));
	return mix(dark, light, clamp(0.25 + 0.45 * ring_line + 0.35 * grain, 0.0, 1.0));
}
vec3 rgb(int hex) { return pow(vec3(float((hex >> 16) & 255), float((hex >> 8) & 255), float(hex & 255)) / 255.0, vec3(2.2)); }
