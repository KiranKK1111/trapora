shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Turns a bright world into night or storm. One pass darkens everything behind it and adds stars, or rain and lightning.

uniform vec4 shade : source_color = vec4(0.04, 0.05, 0.2, 0.6);
uniform float star_light = 0.0;
uniform float rain = 0.0;
// A second layer of rain, farther away.
uniform bool is_rich = true;

varying vec2 place;
// From 0 at the top of the screen to 1 at the bottom.
varying float depth;

void vertex() {
	place = VERTEX;
	depth = UV.y;
}

float hash(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float stars() {
	vec2 grid = place / 62.0;
	vec2 cell = floor(grid);
	float chance = hash(cell);
	if (chance < 0.45 || depth > 0.5) {
		return 0.0;
	}
	vec2 center = vec2(hash(cell + 7.0), hash(cell + 19.0)) * 0.7 + 0.15;
	float size = mix(0.018, 0.045, hash(cell + 3.0));
	float point = 1.0 - smoothstep(size * 0.3, size, distance(fract(grid), center));
	float twinkle = 0.6 + 0.4 * sin(TIME * (0.6 + chance * 2.0) + chance * 40.0);
	return point * twinkle * (1.0 - smoothstep(0.1, 0.5, depth));
}

float drops(float width, float speed, float seed) {
	vec2 at = vec2(place.x + place.y * 0.16, place.y) / vec2(width, width * 9.0);
	float column = floor(at.x);
	float line = 1.0 - smoothstep(0.02, 0.1, abs(fract(at.x) - 0.5));
	// Most of the picture lies between the drops and costs nothing more.
	if (line <= 0.0) {
		return 0.0;
	}
	float along = at.y - TIME * speed + hash(vec2(column, seed)) * 7.0;
	float chance = step(0.62, hash(vec2(column, floor(along) + seed)));
	return chance * line * smoothstep(0.0, 0.3, fract(along)) * (1.0 - smoothstep(0.3, 0.42, fract(along)));
}

void fragment() {
	vec3 light = shade.rgb * shade.a;
	float dark = shade.a;
	if (star_light > 0.0) {
		light += vec3(0.86, 0.92, 1.0) * stars() * star_light;
	}
	if (rain > 0.0) {
		float wet = 0.5 * drops(26.0, 3.2, 1.0);
		if (is_rich) {
			wet += 0.3 * drops(15.0, 3.9, 5.0);
		}
		light += vec3(0.6, 0.72, 0.9) * wet * rain;
		// A distant flash every few seconds, twice in quick succession.
		float beat = fract(TIME / 6.7);
		float flash = max(1.0 - beat * 40.0, 0.0) + 0.7 * step(0.05, beat) * max(1.0 - (beat - 0.05) * 30.0, 0.0);
		light += vec3(0.5, 0.55, 0.7) * flash * 0.5 * rain * (1.0 - depth * 0.6);
	}
	COLOR = vec4(light, dark);
}
