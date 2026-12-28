shader_type canvas_item;
render_mode unshaded;
// Fish that swim to and fro without any work for the processor. All four corners of a fish lie on its home.
// COLOR.r is where it is on its way, COLOR.g how fast it is, COLOR.b its size, COLOR.a how clear the water before it is.

uniform vec2 grid = vec2(2.0, 4.0);
uniform vec4 water : source_color;
uniform float range = 260.0;
uniform float shape = 1.714;

#include "res://shaders/include/grade.gdshaderinc"

varying vec4 own;
varying float beat;

void vertex() {
	vec2 corner = step(0.5, fract(UV * grid)) - 0.5;
	float t = TIME * mix(0.12, 0.34, COLOR.g) + COLOR.r * 40.0;
	float turn = clamp(cos(t) * 7.0, -1.0, 1.0);
	float size = COLOR.b * 200.0;
	VERTEX += vec2(sin(t) * range, sin(t * 3.7) * 9.0);
	VERTEX += corner * size * vec2(shape * (abs(turn) < 0.12 ? 0.12 : turn), 1.0);
	beat = TIME * (5.0 + COLOR.g * 5.0) + COLOR.r * 90.0;
	own = COLOR;
}

void fragment() {
	vec2 cell = floor(UV * grid);
	vec2 at = fract(UV * grid);
	// The tail is on the left and swings most.
	at.y += sin(at.x * 4.5 + beat) * 0.075 * pow(1.0 - at.x, 1.6);
	vec4 t = texture(TEXTURE, (cell + clamp(at, 0.004, 0.996)) / grid);
	COLOR = vec4(grade_scene(mix(water.rgb, t.rgb, own.a), 0.0), t.a);
}
