shader_type canvas_item;
render_mode unshaded;
// Gives the baked pictures the colours of a world. In a tinted picture red is light, green the second tint and blue
// the accent. COLOR.r bends the top in the wind, COLOR.g is brightness, COLOR.b is extra haze.

uniform bool is_natural = false;
// Light of the world on pictures that keep their own colours.
uniform vec4 cast : source_color = vec4(1.0);
uniform vec4 wood : source_color = vec4(0.5, 0.4, 0.3, 1.0);
uniform vec4 leaf : source_color = vec4(0.4, 0.6, 0.3, 1.0);
uniform vec4 accent : source_color = vec4(1.0);
// Colour of the air in between: it covers what is far away, and what is low, where mist gathers.
uniform vec4 haze : source_color = vec4(0.7, 0.8, 0.9, 0.0);
uniform float haze_everywhere = 0.0;
uniform float haze_from = 0.0;
uniform float haze_to = 1000.0;
// Shadows take the colour of the sky.
uniform vec4 shade : source_color = vec4(0.1, 0.12, 0.3, 0.25);
uniform float glow = 0.0;
uniform float light = 1.18;
// How much slower than the camera the pictures move, without a parallax node.
uniform float drag = 0.0;
// 1 on the playing plane, where the lantern and the dusk decide the light. 0 in the scenery behind.
uniform float play = 0.0;
// In the scenery: 0 just behind the level, 1 at the sky.
uniform float depth = 0.0;

#include "res://shaders/include/light.gdshaderinc"
#include "res://shaders/include/grade.gdshaderinc"

varying float height;
varying vec4 own_color;
varying vec2 place;

void vertex() {
	float phase = VERTEX.x * 0.004;
	VERTEX.x += (sin(TIME * 1.1 + phase) + 0.4 * sin(TIME * 2.7 + phase * 3.0)) * COLOR.r * 30.0;
	if (drag > 0.0) {
		mat4 to_screen = SCREEN_MATRIX * CANVAS_MATRIX;
		VERTEX.x -= (to_screen * MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x / to_screen[0][0] * drag;
	}
	height = VERTEX.y;
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	own_color = COLOR;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 rgb;
	if (is_natural) {
		rgb = t.rgb * cast.rgb * own_color.g * light;
	} else {
		vec3 own = mix(mix(wood.rgb, leaf.rgb, t.g), accent.rgb, t.b);
		float bright = t.r * light * own_color.g;
		rgb = own * bright + shade.rgb * shade.a * (1.0 - t.r) + own * t.b * glow;
		rgb += max(t.r - 0.72, 0.0) * 0.35 * mix(own, vec3(1.0), 0.4);
	}
	float far = clamp(haze_everywhere + own_color.b + (1.0 - haze_everywhere) * smoothstep(haze_from, haze_to, height) * haze.a, 0.0, 1.0);
	rgb = mix(rgb, haze.rgb, far);
	if (play > 0.0) {
		rgb = light_play(rgb, place);
		if (rim_light.a > 0.001) {
			rgb += rim_glow(t.a, texture(TEXTURE, UV + rim_step(UV)).a, place);
		}
	} else {
		rgb = grade_scene(rgb * mix(0.6, 1.0, depth), depth);
	}
	COLOR = vec4(rgb, t.a * own_color.a);
}
