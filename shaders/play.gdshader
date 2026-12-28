shader_type canvas_item;
render_mode unshaded;
// Everything on the playing plane that has no paint of its own: lit by the lantern, dim in the dusk.
#include "res://shaders/include/light.gdshaderinc"

/// For ground: it takes the dusk even where its colours are bright.
uniform bool is_ground = false;

varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 own = COLOR;
	vec3 color = is_ground ? light_ground(own.rgb, place) : light_play(own.rgb, place);
	// The light on the edges needs a second look at the picture. Slow devices do without it.
	if (rim_light.a > 0.001) {
		color += rim_glow(texture(TEXTURE, UV).a, texture(TEXTURE, UV + rim_step(UV)).a, place);
	}
	COLOR = vec4(color, own.a);
}
