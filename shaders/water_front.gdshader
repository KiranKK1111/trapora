shader_type canvas_item;
render_mode unshaded;
// The water between the viewer and everything in it: a thin veil, moving light, and the bright line of the surface.

uniform vec4 shallow : source_color;
uniform vec4 deep : source_color;

#include "res://shaders/include/grade.gdshaderinc"

varying vec2 at;
varying float world_x;

float net(vec2 p) {
	float a = sin(p.x + 1.7 * sin(p.y * 1.3 + TIME * 0.9));
	float b = sin(p.y * 1.2 + 1.5 * sin(p.x * 0.9 - TIME * 0.7));
	return pow(1.0 - abs(a * b), 7.0);
}

void vertex() {
	at = VERTEX;
	world_x = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x;
}

void fragment() {
	float wave = 4.0 * sin(world_x * 0.019 + TIME * 1.5) + 2.5 * sin(world_x * 0.043 - TIME * 2.1);
	float down = at.y - wave;
	vec3 color = mix(shallow.rgb, deep.rgb, clamp(down / 600.0, 0.0, 1.0));
	float veil = 0.1 + 0.12 * clamp(down / 600.0, 0.0, 1.0);
	// The net of light is broken up and fades with the depth, as sunlight does.
	float patches = 0.35 + 0.65 * smoothstep(-0.5, 0.8, sin(world_x * 0.0057 + TIME * 0.21) + sin(at.y * 0.012 + world_x * 0.0021 - TIME * 0.17));
	float light = net(vec2(world_x * 0.026 + 0.3 * sin(at.y * 0.021), at.y * 0.047)) * 0.17 * patches * exp(-max(down, 0.0) / 230.0);
	float crest = smoothstep(5.5, 1.0, abs(down - 2.0));
	float second = 0.4 * smoothstep(3.0, 0.5, abs(down - 13.0 - 3.0 * sin(world_x * 0.03 - TIME * 1.2)));
	float foam = max(crest * 0.9, second * (0.5 + 0.5 * sin(world_x * 0.05 + TIME)));
	vec3 bright = mix(shallow.rgb, vec3(1.0), 0.75);
	float alpha = clamp(veil + light + foam, 0.0, 1.0);
	COLOR = vec4(grade_scene(mix(color, bright, clamp((light + foam) / alpha, 0.0, 1.0)), 0.0), alpha * smoothstep(-2.5, 0.5, down));
}
