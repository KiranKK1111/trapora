shader_type canvas_item;
render_mode unshaded;
// A band of drifting mist, thickest in the middle of its height.

uniform vec4 mist_color : source_color;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float speed = 0.006;
uniform float density = 0.7;

#include "res://shaders/include/grade.gdshaderinc"

void fragment() {
	vec2 at = UV * vec2(2.2, 0.35);
	float cloud = texture(noise, at + vec2(TIME * speed, 0.0)).r * 0.6
			+ texture(noise, at * 1.9 - vec2(TIME * speed * 1.4, 0.3)).r * 0.4;
	float band = smoothstep(0.0, 0.55, UV.y) * (1.0 - smoothstep(0.7, 1.0, UV.y));
	COLOR = vec4(grade_scene(mist_color.rgb, 0.0), mist_color.a * density * band * smoothstep(0.25, 0.75, cloud));
}
