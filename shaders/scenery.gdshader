shader_type canvas_item;
render_mode unshaded;
// Drawn shapes of the scenery, in the grade of their world.
#include "res://shaders/include/grade.gdshaderinc"

uniform float depth = 0.5;

void fragment() {
	COLOR = vec4(grade_scene(COLOR.rgb * mix(0.6, 1.0, depth), depth), COLOR.a);
}
