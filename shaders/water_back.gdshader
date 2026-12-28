shader_type canvas_item;
render_mode unshaded;
// The inside of a lake or a sea, cut open: light from above, darkness below, and rocks far away.

uniform vec4 shallow : source_color;
uniform vec4 deep : source_color;
uniform vec2 area;
uniform float depth_scale = 700.0;

#include "res://shaders/include/grade.gdshaderinc"

varying vec2 at;
varying float world_x;
varying float eye_x;

// With whole numbers, because the usual sine differs between neighbours on some chips.
float hash(float n) {
	uint h = uint(int(n)) * 1597334677u;
	h ^= h >> 15u;
	h *= 2246822519u;
	h ^= h >> 13u;
	return float(h & 65535u) / 65535.0;
}

float bumps(float x) {
	float i = floor(x);
	float f = smoothstep(0.0, 1.0, fract(x));
	return mix(hash(i), hash(i + 1.0), f);
}

float ridge(float x) {
	return 0.55 * bumps(x) + 0.3 * bumps(x * 2.7 + 9.0) + 0.15 * bumps(x * 7.1 + 31.0);
}

void vertex() {
	at = VERTEX;
	mat4 to_screen = SCREEN_MATRIX * CANVAS_MATRIX;
	world_x = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x;
	eye_x = world_x - (to_screen * MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x / to_screen[0][0];
}

void fragment() {
	float wave = 4.0 * sin(world_x * 0.019 + TIME * 1.5) + 2.5 * sin(world_x * 0.043 - TIME * 2.1);
	float down = at.y - wave;
	float share = clamp(down / depth_scale, 0.0, 1.0);
	vec3 color = mix(shallow.rgb, deep.rgb, pow(share, 0.7));
	// Two rows of rocks in the blue distance, each slower than the ground.
	for (int row = 0; row < 2; row++) {
		float r = float(row);
		float x = world_x - eye_x * (0.75 - r * 0.25) + r * 517.0;
		float top = area.y * (0.42 + r * 0.16) + 40.0 - ridge(x * (0.0042 + r * 0.0012)) * min(area.y * 0.34, 260.0);
		float solid = smoothstep(top - 5.0, top + 5.0, down);
		float light = 0.5 + 0.5 * bumps(x * 0.03 + down * 0.012);
		vec3 rock = mix(color, deep.rgb * (0.75 + 0.35 * light), 0.28 + 0.22 * r);
		color = mix(color, rock, solid);
	}
	// Shafts of light that lean and wander.
	float ray = world_x * 0.011 - down * 0.0042;
	float shafts = pow(0.5 + 0.5 * sin(ray * 1.7 + TIME * 0.32), 3.0) * 0.6 + pow(0.5 + 0.5 * sin(ray * 4.3 - TIME * 0.47 + 1.7), 4.0) * 0.45;
	color += shallow.rgb * shafts * 0.34 * exp(-down / 420.0);
	color += vec3(0.75, 0.95, 1.0) * 0.32 * exp(-down / 26.0);
	COLOR = vec4(grade_scene(color, 0.0), smoothstep(-1.0, 1.5, down));
}
