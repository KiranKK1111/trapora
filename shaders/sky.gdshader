shader_type canvas_item;
render_mode unshaded;
// Sky with a moon or sun, twinkling stars and northern lights. Works in playfield coordinates, so it fills any screen shape.

uniform vec4 top_color : source_color;
uniform vec4 middle_color : source_color;
uniform vec4 horizon_color : source_color;
uniform vec4 moon_color : source_color;
uniform vec2 moon_position = vec2(1330.0, 235.0);
uniform float moon_radius = 74.0;
uniform float horizon_y = 800.0;
uniform float star_light = 0.8;
uniform float crater_depth = 1.0;
uniform float halo = 0.3;
// How strong a rainbow is.
uniform float rainbow = 0.0;
uniform vec4 aurora_color : source_color = vec4(0.0);

varying vec2 place;

void vertex() {
	place = VERTEX;
}

float hash(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float stars() {
	vec2 grid = place / 74.0;
	vec2 cell = floor(grid);
	float chance = hash(cell);
	vec2 center = vec2(hash(cell + 7.0), hash(cell + 19.0)) * 0.7 + 0.15;
	float size = mix(0.012, 0.032, hash(cell + 3.0));
	float point = 1.0 - smoothstep(size * 0.4, size, distance(fract(grid), center));
	float twinkle = 0.65 + 0.35 * sin(TIME * (0.6 + chance * 1.6) + chance * 40.0);
	return step(0.5, chance) * point * twinkle * (1.0 - smoothstep(80.0, 520.0, place.y));
}

vec3 aurora() {
	float light = 0.0;
	for (int band = 0; band < 2; band++) {
		float shift = float(band) * 2.3;
		float curtain = 250.0 + float(band) * 90.0 + 60.0 * sin(place.x * 0.0021 + TIME * 0.11 + shift) + 28.0 * sin(place.x * 0.0057 - TIME * 0.17 + shift);
		float below = curtain - place.y;
		float rays = 0.65 + 0.35 * sin(place.x * 0.031 + 3.0 * sin(place.x * 0.006 + TIME * 0.2 + shift));
		light += rays * smoothstep(-14.0, 6.0, below) * exp(-max(below, 0.0) / 130.0) * (1.0 - 0.4 * float(band));
	}
	return mix(aurora_color.rgb, aurora_color.brg, 0.35 * smoothstep(300.0, 60.0, place.y)) * light * aurora_color.a;
}

vec3 bow() {
	float ring = (distance(place, vec2(1050.0, 1010.0)) - 640.0) / 110.0;
	vec3 hue = clamp(abs(fract(vec3(0.83 - ring * 0.83) + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
	return hue * smoothstep(0.0, 0.16, ring) * (1.0 - smoothstep(0.84, 1.0, ring)) * smoothstep(900.0, 560.0, place.y);
}

vec3 moon() {
	vec2 on_moon = (place - moon_position) / moon_radius;
	float craters = 1.0 - smoothstep(0.16, 0.24, distance(on_moon, vec2(-0.34, -0.2)));
	craters += 1.0 - smoothstep(0.1, 0.16, distance(on_moon, vec2(0.3, 0.32)));
	craters += 1.0 - smoothstep(0.07, 0.12, distance(on_moon, vec2(0.14, -0.46)));
	float shade = 1.0 - craters * 0.06 * crater_depth - 0.12 * mix(0.2, 1.0, crater_depth) * smoothstep(0.3, 1.3, distance(on_moon, vec2(-0.4, -0.4)));
	return moon_color.rgb * shade;
}

void fragment() {
	float height = clamp(place.y / horizon_y, 0.0, 1.0);
	vec3 color = mix(top_color.rgb, middle_color.rgb, smoothstep(0.0, 0.62, height));
	color = mix(color, horizon_color.rgb, smoothstep(0.42, 1.0, height));
	// Most worlds need only some of these, and the sky covers the whole screen.
	if (star_light > 0.0) {
		color += stars() * star_light;
	}
	if (aurora_color.a > 0.0) {
		color += aurora();
	}
	if (rainbow > 0.0) {
		color += bow() * rainbow;
	}
	float away = distance(place, moon_position);
	color += moon_color.rgb * halo * exp(-away / 170.0);
	if (away < moon_radius + 2.0) {
		color = mix(color, moon(), 1.0 - smoothstep(moon_radius - 1.5, moon_radius + 1.5, away));
	}
	COLOR = vec4(color, 1.0);
}
