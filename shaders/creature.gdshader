shader_type canvas_item;
render_mode unshaded;
// One picture of a creature that bends like something alive. The head is on the right and stays calm.

uniform vec2 grid = vec2(1.0);
uniform float wiggle = 0.0;
uniform float pace = 7.0;
uniform float waves = 4.5;

#include "res://shaders/include/light.gdshaderinc"

varying vec4 own;
varying vec2 place;

void vertex() {
	own = COLOR;
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 cell = floor(UV * grid);
	vec2 at = fract(UV * grid);
	at.y += sin(at.x * waves + TIME * pace) * wiggle * pow(1.0 - at.x, 1.4);
	vec4 t = texture(TEXTURE, (cell + clamp(at, 0.003, 0.997)) / grid);
	vec2 spot = (cell + clamp(at, 0.003, 0.997)) / grid;
	vec3 color = light_play(t.rgb * own.rgb, place);
	if (rim_light.a > 0.001) {
		color += rim_glow(t.a, texture(TEXTURE, spot + rim_step(spot)).a, place);
	}
	COLOR = vec4(color, t.a * own.a);
}
