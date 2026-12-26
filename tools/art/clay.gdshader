shader_type spatial;
render_mode cull_disabled;
// The surface of everything that is baked. Light falls on it here once, so the game only has to show a picture.

uniform bool is_tinted = true;
uniform float gloss = 0.35;
uniform float roughness = 0.72;
uniform float shine_through = 0.35;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	if (is_tinted) {
		float rough = mix(1.0, 0.72 + 0.56 * grain(UV * 9.0) * (0.6 + 0.4 * grain(UV * 23.0)), COLOR.a);
		ALBEDO = vec3(COLOR.g * rough * 0.62);
		BACKLIGHT = vec3(COLOR.r * shine_through * COLOR.g);
	} else {
		ALBEDO = COLOR.rgb;
		BACKLIGHT = COLOR.rgb * shine_through * 0.5;
	}
	ROUGHNESS = roughness;
	SPECULAR = gloss;
}
